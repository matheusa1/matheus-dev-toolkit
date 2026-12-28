#!/usr/bin/env python3
"""Check Antigravity (AGY) native plugin manifest, rules, hooks and skills."""
import json
from pathlib import Path

root = Path(__file__).resolve().parent.parent
plugin = root / 'plugins/dev-methodology'

manifest = json.loads((plugin / 'plugin.json').read_text(encoding='utf-8'))
assert manifest.get('name') == 'dev-methodology', 'invalid AGY plugin name'

rules_file = plugin / 'rules/AGENTS.md'
assert rules_file.is_file(), 'missing rules/AGENTS.md'
rules_bytes = rules_file.read_bytes()
assert 0 < len(rules_bytes) <= 24_000, 'rules/AGENTS.md out of AGY 24 KB limit'
assert 'using-dev-methodology' in rules_bytes.decode('utf-8'), 'rules/AGENTS.md must reference using-dev-methodology'

hooks_file = plugin / 'hooks.json'
assert hooks_file.is_file(), 'missing root hooks.json for AGY'
hooks = json.loads(hooks_file.read_text(encoding='utf-8'))
assert 'hooks' not in hooks, 'AGY hooks.json must use named top-level hooks, not a "hooks" wrapper'
block = hooks.get('block-attribution')
assert isinstance(block, dict), 'missing block-attribution hook'
pre_tool = block.get('PreToolUse')
assert isinstance(pre_tool, list) and pre_tool, 'missing PreToolUse entry'
assert pre_tool[0].get('matcher') == 'run_command', 'AGY PreToolUse matcher must be run_command'
handler = pre_tool[0]['hooks'][0]
assert handler.get('type', 'command') == 'command', 'AGY only supports command hooks'
assert './hooks/block-attribution-agy.sh' in handler.get('command', ''), 'missing AGY block-attribution script in command'
assert (plugin / 'hooks/block-attribution-agy.sh').is_file(), 'missing hooks/block-attribution-agy.sh'

skills = plugin / 'skills'
assert skills.is_dir(), 'missing skills directory'
for skill in skills.iterdir():
    if not skill.is_dir():
        continue
    content = (skill / 'SKILL.md').read_text(encoding='utf-8')
    parts = content.split('---', 2)
    assert len(parts) == 3 and not parts[0].strip(), f'{skill}: missing front matter'
    fields = parts[1].splitlines()
    assert f'name: {skill.name}' in fields, f'{skill}: missing or mismatched name'
    assert any(line.startswith('description: ') for line in fields), f'{skill}: missing description'

agents_dir = plugin / 'agents'
assert agents_dir.is_dir(), 'missing agents directory'
agents = sorted(agents_dir.glob('*.md'))
assert agents, 'missing agent definitions'
for agent in agents:
    content = agent.read_text(encoding='utf-8')
    parts = content.split('---', 2)
    assert len(parts) == 3 and not parts[0].strip(), f'{agent}: missing front matter'
    frontmatter, body = parts[1], parts[2].lstrip()
    has_skills = False
    in_skills = False
    declared_skills = []
    for line in frontmatter.splitlines():
        stripped = line.strip()
        if in_skills:
            if not stripped:
                continue
            if line.startswith((' ', '\t', '-')):
                assert line.startswith('  - '), (
                    f'{agent}: unsupported skills item format: {line!r}'
                )
                item = line[4:].strip()
                assert item and not item.startswith(('[', '{', '-', '#', '"', "'")), (
                    f'{agent}: invalid skill entry: {line!r}'
                )
                declared_skills.append(item)
                continue
            in_skills = False
        if not line.startswith((' ', '\t')) and (
            stripped.startswith('skills:')
            or (stripped.startswith('skills') and stripped[6:].lstrip().startswith(':'))
        ):
            assert not has_skills, f'{agent}: duplicate skills field'
            assert stripped == 'skills:', (
                f'{agent}: skills must use a multi-line YAML block list (skills:\\n  - <name>)'
            )
            has_skills = True
            in_skills = True
    if has_skills:
        assert declared_skills, f'{agent}: empty skills list'
    first_paragraph = body.split('\n\n', 1)[0]
    for skill_name in declared_skills:
        assert (skills / skill_name / 'SKILL.md').is_file(), f'{agent}: missing skill {skill_name}'
        assert f'`{skill_name}`' in first_paragraph, (
            f'{agent}: skill `{skill_name}` must be listed in the opening instruction of the body'
        )

print('AGY plugin manifest, rules, hooks, skills and agents: OK')
