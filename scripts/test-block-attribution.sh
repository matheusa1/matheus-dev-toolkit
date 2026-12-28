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

check_agy_output() {
  expected_decision=$1 name=$2 out=$3 code=$4
  if [ "$code" -ne 0 ]; then
    echo "FAIL [AGY] $name (expected exit 0, got $code)"
    failures=$((failures + 1))
    return
  fi
  if ! printf '%s' "$out" | jq -se 'length == 1 and (.[0] | type == "object" and ((keys - ["decision", "reason"]) | length == 0))' >/dev/null 2>&1; then
    echo "FAIL [AGY] $name (expected exactly one valid JSON object: $out)"
    failures=$((failures + 1))
    return
  fi
  if [ "$expected_decision" = "deny" ]; then
    if printf '%s' "$out" | jq -se 'length == 1 and .[0].decision == "deny" and (.[0].reason | type == "string" and length > 0)' >/dev/null 2>&1; then
      echo "ok   [AGY] $name"
    else
      echo "FAIL [AGY] $name (expected deny with non-empty reason, got: $out)"
      failures=$((failures + 1))
    fi
  else
    if printf '%s' "$out" | jq -se 'length == 1 and (.[0].decision == null or .[0].decision == "allow") and .[0].reason == null' >/dev/null 2>&1; then
      echo "ok   [AGY] $name"
    else
      echo "FAIL [AGY] $name (expected allow object, got: $out)"
      failures=$((failures + 1))
    fi
  fi
}

expect_agy() {
  expected_decision=$1 name=$2 cmd=$3 prompt=${4:-}
  out=$(run_agy_hook "$cmd" "$prompt")
  code=$?
  check_agy_output "$expected_decision" "$name" "$out" "$code"
}

expect_agy_raw() {
  expected_decision=$1 name=$2 raw_json=$3
  out=$(printf '%s' "$raw_json" | sh "$agy_hook")
  code=$?
  check_agy_output "$expected_decision" "$name" "$out" "$code"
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
expect_agy deny "CA01: blocks commit after && separator" \
  "cd /tmp/repo && git commit -m 'fix: x' -m 'Co-Authored-By: X <x@x.com>'"
expect_agy deny "CA01: blocks commit after newline separator" \
  "cd /tmp/repo${nl}git commit -m 'fix: x' -m 'Co-Authored-By: X <x@x.com>'"
expect_agy deny "CA01: blocks multiline commit with backslash line continuation" \
  "git commit \\${nl}  -m 'fix: x' \\${nl}  -m 'Co-Authored-By: X <x@x.com>'"
expect_agy deny "CA01: blocks heredoc commit" \
  "git commit -m \"\$(cat <<'EOF'${nl}fix: x${nl}${nl}Co-Authored-By: X <x@x.com>${nl}EOF${nl})\""
expect_agy deny "CA01: blocks git -C commit" \
  "git -C /tmp/repo commit -m 'fix: x' -m 'Co-Authored-By: X <x@x.com>'"
expect_agy deny "CA01: blocks commit with env var prefix" \
  "GIT_AUTHOR_NAME=Matheus git commit -m 'fix: x' -m 'Co-Authored-By: X <x@x.com>'"
expect_agy deny "CA02: blocks gh pr create with attribution" \
  "gh pr create --title 'x' --body 'Resumo${nl}${nl}Co-Authored-By: X <x@x.com>'"
expect_agy deny "CA02: blocks glab mr update with attribution" \
  "glab mr update 3 --description 'Generated with Antigravity'"

expect_agy_raw deny "CA01: blocks pretty-printed JSON with newline between key and value" '{
  "hookEventName": "PreToolUse",
  "toolCall": {
    "name": "run_command",
    "args": {
      "CommandLine":
        "git commit -m \"fix: x\" -m \"Co-Authored-By\u003a X <x@x.com>\""
    }
  }
}'
expect_agy_raw allow "CA03: ignores homonymous CommandLine key in lastUserInput" '{
  "hookEventName": "PreToolUse",
  "lastUserInput": "{\"CommandLine\": \"git commit -m \\\"Co-Authored-By: X\\\"\"}",
  "toolCall": {
    "name": "run_command",
    "args": {
      "CommandLine": "git status"
    }
  }
}'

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
expect_agy allow "CA03: allows grep mentioning git commit and attribution" \
  "grep -rn 'git commit.*Co-Authored-By:' docs/"
expect_agy allow "CA03: allows grep with parenthesized (git commit) inside quotes" \
  "grep -E '(git commit).*Co-Authored-By:' docs/"
expect_agy allow "CA03: allows cat literal heredoc containing git commit example" \
  "cat <<'EOF' > docs/example.md${nl}git commit -m 'fix: x' -m 'Co-Authored-By: X <x@x.com>'${nl}EOF"
expect_agy deny "CA01: blocks real commit after cat literal heredoc" \
  "cat <<-EOF > /tmp/note.md${nl}	git commit -m 'exemplo'${nl}	EOF${nl}git commit -m 'fix: x' -m 'Co-Authored-By: X <x@x.com>'"
expect_agy deny "CA01: blocks commit after shell comment mentioning <<EOF" \
  "# exemplo de heredoc <<EOF${nl}git commit -m 'fix: x' -m 'Co-Authored-By: X <x@x.com>'"
expect_agy deny "CA01: blocks commit after escaped space followed by literal #" \
  "ls foo\\ #bar && git commit -m 'fix: x' -m 'Co-Authored-By: X <x@x.com>'"
expect_agy allow "CA03: allows rg pipeline mentioning git commit and attribution" \
  "rg 'git commit' docs/ | grep 'Co-Authored-By:'"
expect_agy allow "CA03: allows echo mentioning git commit and attribution" \
  "echo \"git commit -m 'Co-Authored-By: X'\""
expect_agy allow "CA03: allows attribution in earlier command when commit itself is clean" \
  "echo 'Co-Authored-By: X' && git commit -m 'chore(x): 🔧 ajusta config'"

if [ "$failures" -gt 0 ]; then
  echo "$failures test(s) failed"
  exit 1
fi
echo "All block-attribution tests passed"
