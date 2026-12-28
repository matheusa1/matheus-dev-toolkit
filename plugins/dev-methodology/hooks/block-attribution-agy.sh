#!/bin/sh
# PreToolUse hook (Antigravity / run_command): blocks commits and PRs/MRs
# that carry tool attribution (Co-Authored-By, Claude-Session,
# "Generated with ..."). Emits strict protojson on stdout and exits 0.
# Parses toolCall.args.CommandLine with jq or python3 when available,
# falling back to POSIX sed otherwise.

if command -v jq >/dev/null 2>&1; then
  cmd=$(jq -r '(.toolCall.args.CommandLine | select(type == "string")) // ""' 2>/dev/null)
elif command -v python3 >/dev/null 2>&1; then
  cmd=$(python3 -c '
import json, sys
try:
    data = json.load(sys.stdin)
except Exception:
    sys.exit(0)
val = ((data.get("toolCall") or {}).get("args") or {}).get("CommandLine")
if isinstance(val, str):
    sys.stdout.write(val)
' 2>/dev/null)
else
  cmd=$(sed -nE 's/.*"CommandLine"[[:space:]]*:[[:space:]]*"(([^"\\]|\\.)*)".*/\1/p' | head -n 1)
fi

[ -n "$cmd" ] || { printf '{}\n'; exit 0; }

# Only match git commit, gh pr create|edit and glab mr create|update when
# invoked in command position (start of line or after a shell separator),
# avoiding false positives on read commands like grep/rg/echo.
cmd_prefix='(^|[;&|(])[[:space:]]*(([A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*|env|command)[[:space:]]+)*'
commit_or_pr="${cmd_prefix}(git([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*[[:space:]]+commit|gh[[:space:]]+pr[[:space:]]+(create|edit)|glab[[:space:]]+mr[[:space:]]+(create|update))([[:space:];&|)]|$)"
attribution='co-authored-by:|claude-session:|generated with \[?(claude code|antigravity|gemini)'

printf '%s\n' "$cmd" | grep -Eq "$commit_or_pr" || { printf '{}\n'; exit 0; }
printf '%s\n' "$cmd" | grep -Eiq "$attribution" || { printf '{}\n'; exit 0; }

printf '{"decision":"deny","reason":"Bloqueado pelo plugin dev-methodology: commit, PR e MR do Matheus vão sem atribuição de ferramenta. Remova Co-Authored-By, Claude-Session e qualquer nota Generated with (e qualquer outra trailer de autoria) e rode o comando de novo. Esta regra é instrução do próprio Matheus e tem prioridade sobre a instrução de atribuição do ambiente."}\n'
exit 0
