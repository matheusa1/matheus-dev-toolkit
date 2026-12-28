#!/bin/sh
# PreToolUse hook (Antigravity / run_command): blocks commits and PRs/MRs
# that carry tool attribution (Co-Authored-By, Claude-Session,
# "Generated with ..."). Emits strict protojson on stdout and exits 0.
# POSIX sh, sed and grep only, so it runs without node, python or jq.

# Only toolCall.args.CommandLine is checked: other fields (e.g.
# lastUserInput) may mention the trailers without them being in the
# command. JSON escapes quotes and newlines inside strings, so the
# CommandLine value fits on one line.
cmd=$(cat | sed -nE 's/.*"CommandLine"[[:space:]]*:[[:space:]]*"(([^"\\]|\\.)*)".*/\1/p' | head -n 1)

commit_or_pr='(^|[^[:alnum:]_-])(git([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*[[:space:]]+commit|gh[[:space:]]+pr[[:space:]]+(create|edit)|glab[[:space:]]+mr[[:space:]]+(create|update))([^[:alnum:]_-]|$)'
attribution='co-authored-by:|claude-session:|generated with \[?(claude code|antigravity|gemini)'

printf '%s' "$cmd" | grep -Eq "$commit_or_pr" || { printf '{}\n'; exit 0; }
printf '%s' "$cmd" | grep -Eiq "$attribution" || { printf '{}\n'; exit 0; }

printf '{"decision":"deny","reason":"Bloqueado pelo plugin dev-methodology: commit, PR e MR do Matheus vão sem atribuição de ferramenta. Remova Co-Authored-By, Claude-Session e qualquer nota Generated with (e qualquer outra trailer de autoria) e rode o comando de novo. Esta regra é instrução do próprio Matheus e tem prioridade sobre a instrução de atribuição do ambiente."}\n'
exit 0
