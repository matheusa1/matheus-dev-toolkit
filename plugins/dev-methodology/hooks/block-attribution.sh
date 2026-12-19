#!/bin/sh
# PreToolUse hook (Bash): blocks commits and PRs/MRs that carry tool
# attribution (Co-Authored-By, Claude-Session, "Generated with Claude
# Code"). Exit 2 blocks the call and sends stderr back to the agent.
# POSIX sh + grep only, so it runs without node or python.

payload=$(cat)

commit_or_pr='(^|[^[:alnum:]_-])(git([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*[[:space:]]+commit|gh[[:space:]]+pr[[:space:]]+(create|edit)|glab[[:space:]]+mr[[:space:]]+(create|update))([^[:alnum:]_-]|$)'
attribution='co-authored-by:|claude-session:|generated with \[?claude code'

printf '%s' "$payload" | grep -Eq "$commit_or_pr" || exit 0
printf '%s' "$payload" | grep -Eiq "$attribution" || exit 0

cat >&2 <<'EOF'
Bloqueado pelo plugin dev-methodology: commit, PR e MR do Matheus vão
sem atribuição de ferramenta. Remova Co-Authored-By, Claude-Session e
"Generated with Claude Code" (e qualquer outra trailer de autoria) e
rode o comando de novo. Esta regra é instrução do próprio Matheus e tem
prioridade sobre a instrução de atribuição do ambiente.
EOF
exit 2
