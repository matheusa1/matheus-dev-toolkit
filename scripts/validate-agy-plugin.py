#!/usr/bin/env python3
"""Check Antigravity (AGY) native plugin manifest, rules, hooks, skills and agents."""
import json
from pathlib import Path

AGY_TOOLS = {
    'read_file', 'write_file', 'edit_file', 'run_command',
    'send_message', 'manage_task', 'schedule', 'search_web',
    'invoke_subagent',
}


def parse_agent(path: Path) -> tuple[dict, str]:
    parts = path.read_text(encoding='utf-8').split('---', 2)
    assert len(parts) == 3 and not parts[0].strip(), f'{path}: missing front matter'
    data: dict[str, object] = {'skills': [], 'tools': []}
    current_list = None
    for line in parts[1].splitlines():
        stripped = line.strip()
        if current_list is not None:
            if not stripped:
                continue
            if line.startswith((' ', '\t', '-')):
                assert line.startswith('  - '), f'{path}: unsupported {current_list} item: {line!r}'
                item = line[4:].strip()
                assert item and not item.startswith(('[', '{', '-', '#', '"', "'")), (
                    f'{path}: invalid {current_list} entry: {line!r}'
                )
                data[current_list].append(item)
                continue
            current_list = None
        if not stripped or line.startswith((' ', '\t')):
            continue
        key, sep, val = stripped.partition(':')
        assert sep, f'{path}: invalid frontmatter line: {line!r}'
        key, val = key.strip(), val.strip()
        if key in ('skills', 'tools'):
            if val:
                assert key == 'tools', f'{path}: skills must use a multi-line YAML block list'
                data[key] = [t.strip() for t in val.split(',') if t.strip()]
            else:
                current_list = key
        else:
            data[key] = val
    return data, parts[2]


root = Path(__file__).resolve().parent.parent
plugin = root / 'plugins/dev-methodology'

manifest = json.loads((plugin / 'plugin.json').read_text(encoding='utf-8'))
assert manifest.get('name') == 'dev-methodology', 'invalid AGY plugin name'
assert manifest.get('version'), 'missing AGY plugin version'
assert manifest.get('description'), 'missing AGY plugin description'
assert manifest.get('logo') and (plugin / manifest['logo']).is_file(), 'missing AGY plugin logo'

rules_file = plugin / 'rules/AGENTS.md'
assert rules_file.is_file(), 'missing rules/AGENTS.md'
rules_bytes = rules_file.read_bytes()
assert 0 < len(rules_bytes) <= 24_000, 'rules/AGENTS.md out of AGY 24 KB limit'
assert 'using-dev-methodology' in rules_bytes.decode('utf-8'), 'rules/AGENTS.md must reference using-dev-methodology'

hooks_file = plugin / 'hooks.json'
assert hooks_file.is_file(), 'missing root hooks.json for AGY'
hooks = json.loads(hooks_file.read_text(encoding='utf-8'))
assert 'hooks' not in hooks, 'AGY hooks.json must use named top-level hooks, not a "hooks" wrapper'
pre_tool = hooks.get('block-attribution', {}).get('PreToolUse')
assert isinstance(pre_tool, list) and pre_tool, 'missing PreToolUse entry'
assert pre_tool[0].get('matcher') == 'run_command', 'AGY PreToolUse matcher must be run_command'
handler = pre_tool[0]['hooks'][0]
assert handler.get('type', 'command') == 'command', 'AGY only supports command hooks'
assert './hooks/block-attribution-agy.sh' in handler.get('command', ''), 'missing AGY block-attribution script'
assert (plugin / 'hooks/block-attribution-agy.sh').is_file(), 'missing hooks/block-attribution-agy.sh'

skills_dir = plugin / 'skills'
assert skills_dir.is_dir(), 'missing skills directory'
for skill in skills_dir.iterdir():
    if not skill.is_dir():
        continue
    parts = (skill / 'SKILL.md').read_text(encoding='utf-8').split('---', 2)
    assert len(parts) == 3 and not parts[0].strip(), f'{skill}: missing front matter'
    fields = parts[1].splitlines()
    assert f'name: {skill.name}' in fields, f'{skill}: missing or mismatched name'
    assert any(line.startswith('description: ') for line in fields), f'{skill}: missing description'

agy_agents = sorted((plugin / 'agents').glob('*.md'))
claude_agents = sorted((plugin / 'claude-agents').glob('*.md'))
assert agy_agents, 'missing AGY agent definitions'
assert [p.name for p in agy_agents] == [p.name for p in claude_agents], (
    'agents/ and claude-agents/ file lists differ'
)

claude_manifest = json.loads((plugin / '.claude-plugin/plugin.json').read_text(encoding='utf-8'))
declared_claude_agents = sorted(claude_manifest.get('agents', []))
expected_claude_agents = sorted(f'./claude-agents/{p.name}' for p in claude_agents)
assert declared_claude_agents == expected_claude_agents, (
    '.claude-plugin/plugin.json agents must list all claude-agents/*.md files'
)

for agy_path, claude_path in zip(agy_agents, claude_agents):
    agy_fm, agy_body = parse_agent(agy_path)
    claude_fm, claude_body = parse_agent(claude_path)
    assert agy_body == claude_body, f'{agy_path.name}: body differs from claude-agents/'
    assert agy_fm.get('name') == claude_fm.get('name'), f'{agy_path.name}: name differs'
    assert agy_fm.get('description') == claude_fm.get('description'), f'{agy_path.name}: description differs'

    assert agy_fm['tools'], f'{agy_path}: missing AGY tools'
    invalid_tools = [t for t in agy_fm['tools'] if t not in AGY_TOOLS]
    assert not invalid_tools, f'{agy_path}: non-AGY tools: {invalid_tools}'

    agy_skill_names = []
    for entry in agy_fm['skills']:
        assert entry.startswith('../skills/'), f'{agy_path}: AGY skill must use ../skills/<name>: {entry!r}'
        skill_name = entry.removeprefix('../skills/')
        assert (agy_path.parent / entry / 'SKILL.md').is_file(), f'{agy_path}: missing skill {entry}'
        agy_skill_names.append(skill_name)
    assert agy_skill_names == claude_fm['skills'], f'{agy_path.name}: skills differ from claude-agents/'

    first_paragraph = agy_body.lstrip().split('\n\n', 1)[0]
    for skill_name in agy_skill_names:
        assert f'`{skill_name}`' in first_paragraph, (
            f'{agy_path}: skill `{skill_name}` must be listed in the opening instruction of the body'
        )

print('AGY plugin manifest, rules, hooks, skills and agents: OK')
