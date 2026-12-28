#!/usr/bin/env python3
"""Check the shared skills and Codex marketplace wiring."""
import json
from pathlib import Path

root = Path(__file__).resolve().parent.parent
marketplace = json.loads((root / '.agents/plugins/marketplace.json').read_text(encoding='utf-8'))
entry = next(p for p in marketplace['plugins'] if p['name'] == 'dev-methodology')
plugin = (root / entry['source']['path']).resolve()
assert plugin == root / 'plugins/dev-methodology', 'invalid marketplace path'
manifest = json.loads((plugin / '.codex-plugin/plugin.json').read_text(encoding='utf-8'))
assert (plugin / manifest['hooks']).is_file(), 'missing Codex hooks'
hooks = json.loads((plugin / manifest['hooks']).read_text(encoding='utf-8'))
command = hooks['hooks']['SessionStart'][0]['hooks'][0]['command']
assert '${PLUGIN_ROOT}' in command and (plugin / 'hooks/session-start-note.md').is_file()
claude = json.loads((plugin / '.claude-plugin/plugin.json').read_text(encoding='utf-8'))
assert manifest['version'] == claude['version'], 'versions differ'
skills = plugin / manifest['skills']
assert skills.is_dir()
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
    in_skills = False
    declared_skills = []
    for line in frontmatter.splitlines():
        if line.strip() == 'skills:':
            in_skills = True
            continue
        if in_skills:
            if line.startswith('  - '):
                declared_skills.append(line[4:].strip())
            elif line.strip() and not line.startswith((' ', '\t')):
                in_skills = False
    first_paragraph = body.split('\n\n', 1)[0]
    for skill_name in declared_skills:
        assert (skills / skill_name / 'SKILL.md').is_file(), f'{agent}: missing skill {skill_name}'
        assert f'`{skill_name}`' in first_paragraph, (
            f'{agent}: skill `{skill_name}` must be listed in the opening instruction of the body'
        )

print('Codex marketplace, hooks, skills and agents: OK')
