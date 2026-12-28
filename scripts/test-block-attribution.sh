#!/bin/sh
# Tests for plugins/dev-methodology/hooks/block-attribution.sh.
# Feeds a PreToolUse payload on stdin and checks the exit code:
# 2 = blocked, 0 = allowed.
set -u

root=$(cd "$(dirname "$0")/.." && pwd)
hook="$root/plugins/dev-methodology/hooks/block-attribution.sh"
failures=0

run_hook() {
  jq -n --arg cmd "$1" --arg desc "$2" \
    '{tool_name: "Bash", tool_input: {command: $cmd, description: $desc}}' |
    sh "$hook" 2>/dev/null
}

expect() {
  expected=$1 name=$2 cmd=$3 desc=${4:-}
  run_hook "$cmd" "$desc"
  actual=$?
  if [ "$actual" -eq "$expected" ]; then
    echo "ok   $name"
  else
    echo "FAIL $name (expected exit $expected, got $actual)"
    failures=$((failures + 1))
  fi
}

nl='
'

# CA01: commit with attribution is blocked
expect 2 "CA01: blocks commit with Co-Authored-By" \
  "git commit -m \"chore: test${nl}${nl}Co-Authored-By: Claude <noreply@anthropic.com>\""
expect 2 "CA01: blocks commit with Claude-Session" \
  "git commit -m 'chore: test' -m 'Claude-Session: https://claude.ai/code/session_x'"
expect 2 "CA01: blocks commit with Generated with Claude Code" \
  "git commit -m \"chore: test${nl}${nl}🤖 Generated with [Claude Code](https://claude.com/claude-code)\""
expect 2 "CA01: blocks lowercase trailer" \
  "git commit -m 'chore: test' -m 'co-authored-by: X <x@x.com>'"
expect 2 "CA01: blocks amend with attribution" \
  "git commit --amend -m 'chore: test' -m 'Co-Authored-By: X <x@x.com>'"
expect 2 "CA01: blocks heredoc commit after cd" \
  "cd /tmp/repo && git commit -m \"\$(cat <<'EOF'${nl}fix: x${nl}${nl}Co-Authored-By: X <x@x.com>${nl}EOF${nl})\""
expect 2 "CA01: blocks git -C commit" \
  "git -C /tmp/repo commit -m 'fix: x' -m 'Co-Authored-By: X <x@x.com>'"

# CA02: PR/MR with attribution is blocked
expect 2 "CA02: blocks gh pr create" \
  "gh pr create --title 'x' --body 'Resumo${nl}${nl}🤖 Generated with [Claude Code](https://claude.com/claude-code)'"
expect 2 "CA02: blocks gh pr edit" \
  "gh pr edit 12 --body 'Co-Authored-By: X <x@x.com>'"
expect 2 "CA02: blocks glab mr create" \
  "glab mr create --title x --description 'Generated with Claude Code'"
expect 2 "CA02: blocks glab mr update" \
  "glab mr update 3 --description 'Claude-Session: https://claude.ai/code/session_x'"

# CA03: allowed commands
expect 0 "CA03: allows commit without attribution" \
  "git commit -m 'chore(x): 🔧 ajusta config' -m 'Explica o porquê.'"
expect 0 "CA03: allows PR without attribution" \
  "gh pr create --title x --body 'Resumo da mudança'"
expect 0 "CA03: allows git log --grep" \
  "git log --grep Co-Authored-By"
expect 0 "CA03: allows grep in repo" \
  "grep -r 'Generated with Claude Code' ."
expect 0 "CA03: allows non-Bash payload" ""
expect 0 "CA03: ignores attribution mentioned only in the description" \
  "git commit -m 'chore(x): 🔧 ajusta config'" \
  "Cria o commit sem Co-Authored-By: nem Generated with Claude Code"
expect 0 "CA03: ignores git commit mentioned only in the description" \
  "echo 'Co-Authored-By: X'" \
  "Mostra a trailer antes do git commit"
expect 2 "CA01: blocks commit with escaped quotes before the trailer" \
  "git commit -m \"fix: \\\"x\\\"\" -m 'Co-Authored-By: X <x@x.com>'"

if [ "$failures" -gt 0 ]; then
  echo "$failures test(s) failed"
  exit 1
fi

agy_hook="$root/plugins/dev-methodology/hooks/block-attribution-agy.sh"

run_agy_hook() {
  jq -n --arg cmd "$1" --arg prompt "$2" \
    '{hookEventName: "PreToolUse", lastUserInput: $prompt, toolCall: {id: "t1", name: "run_command", args: {CommandLine: $cmd}}}' |
    sh "$agy_hook"
}

expect_agy() {
  expected_decision=$1 name=$2 cmd=$3 prompt=${4:-}
  out=$(run_agy_hook "$cmd" "$prompt")
  code=$?
  decision=$(printf '%s' "$out" | jq -r '.decision // "allow"' 2>/dev/null)
  reason=$(printf '%s' "$out" | jq -r '.reason // ""' 2>/dev/null)
  if [ "$code" -ne 0 ] || [ -z "$decision" ]; then
    echo "FAIL [AGY] $name (exit=$code, out=$out)"
    failures=$((failures + 1))
  elif [ "$decision" != "$expected_decision" ]; then
    echo "FAIL [AGY] $name (expected decision=$expected_decision, got $decision)"
    failures=$((failures + 1))
  elif [ "$expected_decision" = "deny" ] && [ -z "$reason" ]; then
    echo "FAIL [AGY] $name (deny without reason)"
    failures=$((failures + 1))
  else
    echo "ok   [AGY] $name"
  fi
}

expect_agy deny "CA01: blocks commit with Co-Authored-By" \
  "git commit -m \"chore: test${nl}${nl}Co-Authored-By: Antigravity <noreply@google.com>\""
expect_agy deny "CA01: blocks commit with Generated with Antigravity" \
  "git commit -m \"chore: test${nl}${nl}Generated with Antigravity\""
expect_agy deny "CA01: blocks commit with Generated with Gemini" \
  "git commit -m \"chore: test${nl}${nl}Generated with Gemini\""
expect_agy deny "CA01: blocks commit with Generated with Claude Code" \
  "git commit -m \"chore: test${nl}${nl}🤖 Generated with [Claude Code](https://claude.com/claude-code)\""
expect_agy deny "CA01: blocks commit with escaped quotes before trailer" \
  "git commit -m \"fix: \\\"x\\\"\" -m 'Co-Authored-By: X <x@x.com>'"
expect_agy deny "CA02: blocks gh pr create with attribution" \
  "gh pr create --title 'x' --body 'Resumo${nl}${nl}Co-Authored-By: X <x@x.com>'"
expect_agy deny "CA02: blocks glab mr update with attribution" \
  "glab mr update 3 --description 'Generated with Antigravity'"

expect_agy allow "CA03: allows commit without attribution" \
  "git commit -m 'chore(x): 🔧 ajusta config' -m 'Explica o porquê.'"
expect_agy allow "CA03: allows PR without attribution" \
  "gh pr create --title x --body 'Resumo da mudança'"
expect_agy allow "CA03: ignores attribution mentioned only in lastUserInput" \
  "git commit -m 'chore(x): 🔧 ajusta config'" \
  "Cria o commit sem Co-Authored-By: nem Generated with Antigravity"
expect_agy allow "CA03: ignores git commit mentioned only in lastUserInput" \
  "echo 'Co-Authored-By: X'" \
  "Mostra a trailer antes do git commit"

if [ "$failures" -gt 0 ]; then
  echo "$failures test(s) failed"
  exit 1
fi
echo "All block-attribution tests passed"
