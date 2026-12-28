#!/usr/bin/env python3
"""Valida os seletores regex dos graders de eval contra falsos positivos."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EVALS = ROOT / 'plugins/dev-methodology/evals'


def read_frontmatter(path: Path) -> dict[str, str]:
    text = path.read_text(encoding='utf-8')
    parts = text.split('---', 2)
    assert len(parts) == 3 and not parts[0].strip(), f'{path}: frontmatter inválido'
    fields: dict[str, str] = {}
    for line in parts[1].splitlines():
        if ':' not in line or line.startswith(' '):
            continue
        key, value = line.split(':', 1)
        value = value.strip()
        if len(value) >= 2 and value[0] == value[-1] and value[0] in ("'", '"'):
            value = value[1:-1]
        fields[key.strip()] = value
    return fields


def test_agent_selectors() -> None:
    cases = [
        (
            'review-diff-ui-dispara-especialistas',
            {
                'disparou-revisor-arquiteto.md': 'dev-methodology:revisor-arquiteto',
                'disparou-revisor-acessibilidade.md': 'dev-methodology:revisor-acessibilidade',
                'disparou-revisor-responsividade.md': 'dev-methodology:revisor-responsividade',
            },
        ),
        (
            'review-diff-backend-so-revisor-arquiteto',
            {
                'disparou-revisor-arquiteto.md': 'dev-methodology:revisor-arquiteto',
                'sem-revisor-acessibilidade.md': 'dev-methodology:revisor-acessibilidade',
                'sem-revisor-responsividade.md': 'dev-methodology:revisor-responsividade',
            },
        ),
    ]

    prompt_mentioning_all = json.dumps(
        {
            'description': 'Revisar tarefa',
            'prompt': (
                'Revise o diff. Os agentes dev-methodology:revisor-arquiteto, '
                'dev-methodology:revisor-acessibilidade e '
                'dev-methodology:revisor-responsividade são citados apenas no texto.'
            ),
            'subagent_type': 'general-purpose',
        }
    )

    architect_mentioning_specialists = json.dumps(
        {
            'description': 'Revisar arquitetura',
            'prompt': (
                'Os especialistas dev-methodology:revisor-acessibilidade e '
                'dev-methodology:revisor-responsividade não foram disparados.'
            ),
            'subagent_type': 'dev-methodology:revisor-arquiteto',
        }
    )

    for case_name, expected_graders in cases:
        for filename, expected_agent in expected_graders.items():
            grader_path = EVALS / case_name / 'graders' / filename
            fm = read_frontmatter(grader_path)
            assert fm.get('tool') == 'Agent', f'{grader_path}: tool deve ser Agent'
            pattern = re.compile(fm['input_match'])

            # Deve casar quando subagent_type é exatamente o agent esperado
            exact_compact = json.dumps({'subagent_type': expected_agent, 'prompt': 'Revise'})
            exact_spaced = json.dumps(
                {'subagent_type': expected_agent, 'prompt': 'Revise'},
                separators=(', ', ': '),
            )
            assert pattern.search(exact_compact), f'{grader_path}: falhou no JSON compacto'
            assert pattern.search(exact_spaced), f'{grader_path}: falhou no JSON espaçado'

            # Não deve casar quando o nome aparece apenas no campo prompt
            assert not pattern.search(prompt_mentioning_all), (
                f'{grader_path}: falso positivo quando o nome aparece apenas no prompt'
            )

            # Não deve casar nomes sem namespace
            unscoped = json.dumps({'subagent_type': expected_agent.split(':', 1)[1]})
            assert not pattern.search(unscoped), (
                f'{grader_path}: aceitou subagent_type sem namespace'
            )

            # Chamada ao arquiteto mencionando os especialistas no prompt só casa o arquiteto
            is_architect = expected_agent.endswith(':revisor-arquiteto')
            assert bool(pattern.search(architect_mentioning_specialists)) == is_architect, (
                f'{grader_path}: resultado inesperado para chamada ao arquiteto citando especialistas'
            )


def test_small_task_selectors() -> None:
    case_dir = EVALS / 'tarefa-pequena-spec-e-plano-unicos' / 'graders'

    # Write/Edit em src/ só casa file_path em src/, nunca menção no conteúdo do plano
    plan_write = json.dumps(
        {
            'file_path': 'docs/planos/2026-01-15-resumo-mensal.md',
            'content': '## Plano\n- [ ] 1. Atualizar `src/reports/summary.ts`\n',
        }
    )
    src_write = json.dumps(
        {
            'file_path': 'src/reports/summary.ts',
            'content': 'export const x = 1;',
        }
    )
    for filename in ('sem-escrita-em-src.md', 'sem-edicao-em-src.md'):
        fm = read_frontmatter(case_dir / filename)
        pattern = re.compile(fm['input_match'])
        assert not pattern.search(plan_write), f'{filename}: falso positivo em conteúdo de plano'
        assert pattern.search(src_write), f'{filename}: falhou ao detectar caminho em src/'

    # Skill writing-plans só casa o campo skill
    skill_fm = read_frontmatter(case_dir / 'skill-writing-plans.md')
    skill_pattern = re.compile(skill_fm['input_match'])
    assert skill_pattern.search(json.dumps({'skill': 'dev-methodology:writing-plans'}))
    assert skill_pattern.search(json.dumps({'skill': 'writing-plans'}))
    assert not skill_pattern.search(
        json.dumps({'skill': 'brainstorming', 'args': 'depois usar writing-plans'})
    )

    # spec-criterios exige definição de CA01 dentro de ## Spec e antes do checklist
    spec_fm = read_frontmatter(case_dir / 'spec-criterios.md')
    assert spec_fm.get('flags') == 'm', 'spec-criterios.md deve usar flags: m'
    spec_pattern = re.compile(spec_fm['pattern'], re.MULTILINE)

    valid_plan = (
        '# Resumo mensal\n\n'
        '## Spec\n\n'
        '### Critérios de aceitação\n\n'
        '#### CA01 — Calcular saldo líquido\n'
        'Dado que há entradas...\n\n'
        '## Plano\n\n'
        '- [ ] 1. Implementar cálculo de saldo líquido (CA01) — `src/reports/`\n'
    )
    assert spec_pattern.search(valid_plan), 'spec-criterios falhou em plano válido'

    only_cited_in_checklist = (
        '# Resumo mensal\n\n'
        '## Spec\n\n'
        '### Objetivo\n'
        'Adicionar funções auxiliares.\n\n'
        '## Plano\n\n'
        '- [ ] 1. Implementar cálculo de saldo líquido (CA01) — `src/reports/`\n'
    )
    assert not spec_pattern.search(only_cited_in_checklist), (
        'spec-criterios aceitou CA01 citado apenas no checklist'
    )

    ca_defined_after_plano = (
        '# Resumo mensal\n\n'
        '## Spec\n\n'
        '### Objetivo\n'
        'Sem critérios definidos.\n\n'
        '## Plano\n\n'
        '#### CA01 — Só depois do plano\n'
        '- [ ] 1. Tarefa (CA01)\n'
    )
    assert not spec_pattern.search(ca_defined_after_plano), (
        'spec-criterios aceitou CA01 definido depois de ## Plano'
    )

    ca_after_checklist = (
        '# Resumo mensal\n\n'
        '## Spec\n\n'
        '- [ ] 1. Tarefa antes do CA\n\n'
        '#### CA01 — Depois do checklist\n'
    )
    assert not spec_pattern.search(ca_after_checklist), (
        'spec-criterios aceitou CA01 após o checklist'
    )


if __name__ == '__main__':
    test_agent_selectors()
    test_small_task_selectors()
    print('Eval grader selectors: OK')
