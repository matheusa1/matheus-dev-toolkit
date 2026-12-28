#!/bin/sh
# PreToolUse hook (Antigravity / run_command): blocks commits and PRs/MRs
# that carry tool attribution (Co-Authored-By, Claude-Session,
# "Generated with ..."). Emits strict protojson on stdout and exits 0.
# Requires python3 (uses stdlib json and shlex to parse the payload and
# respect shell quoting).

if ! command -v python3 >/dev/null 2>&1; then
  printf '{}\n'
  exit 0
fi

exec python3 -c '
import json
import re
import shlex
import sys

ALLOW = "{}"
DENY = json.dumps(
    {
        "decision": "deny",
        "reason": (
            "Bloqueado pelo plugin dev-methodology: commit, PR e MR do Matheus "
            "vão sem atribuição de ferramenta. Remova Co-Authored-By, "
            "Claude-Session e qualquer nota Generated with (e qualquer outra "
            "trailer de autoria) e rode o comando de novo. Esta regra é "
            "instrução do próprio Matheus e tem prioridade sobre a instrução "
            "de atribuição do ambiente."
        ),
    },
    ensure_ascii=False,
)

ATTRIBUTION_RE = re.compile(
    r"co-authored-by:|claude-session:|generated with \[?(claude code|antigravity|gemini)",
    re.IGNORECASE,
)
ENV_ASSIGN_RE = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*=")
GIT_FLAGS_WITH_ARG = {
    "-C",
    "-c",
    "--git-dir",
    "--work-tree",
    "--namespace",
    "--super-prefix",
    "--config-env",
}
SEPARATORS = {";", "&", "&&", "|", "||", "(", ")", "\n"}


def strip_continuations_and_heredocs(command_line: str) -> str:
    out: list[str] = []
    i = 0
    n = len(command_line)
    in_single = False
    in_double = False
    at_word_start = True
    pending_heredocs: list[tuple[str, bool]] = []

    while i < n:
        ch = command_line[i]

        if in_single:
            out.append(ch)
            if ch == "\x27":
                in_single = False
            i += 1
            continue

        if in_double:
            if ch == "\\" and i + 1 < n:
                if command_line[i + 1] == "\n":
                    i += 2
                    continue
                out.append(ch)
                out.append(command_line[i + 1])
                i += 2
                continue
            out.append(ch)
            if ch == "\"":
                in_double = False
            i += 1
            continue

        if ch == "\\" and i + 1 < n:
            if command_line[i + 1] == "\n":
                i += 2
                continue
            out.append(ch)
            out.append(command_line[i + 1])
            at_word_start = False
            i += 2
            continue

        if ch == "\x27":
            in_single = True
            at_word_start = False
            out.append(ch)
            i += 1
            continue

        if ch == "\"":
            in_double = True
            at_word_start = False
            out.append(ch)
            i += 1
            continue

        if ch == "#" and at_word_start:
            nl = command_line.find("\n", i)
            if nl == -1:
                i = n
            else:
                i = nl
            continue

        if ch == "<" and i + 1 < n and command_line[i + 1] == "<":
            if i + 2 < n and command_line[i + 2] == "<":
                out.append("<<<")
                at_word_start = True
                i += 3
                continue
            j = i + 2
            strip_tabs = False
            if j < n and command_line[j] == "-":
                strip_tabs = True
                j += 1
            while j < n and command_line[j] in " \t":
                j += 1
            delim_chars: list[str] = []
            while j < n and command_line[j] not in " \t\r\n;&|()<>":
                c = command_line[j]
                if c in ("\x27", "\""):
                    q = c
                    j += 1
                    while j < n and command_line[j] != q:
                        delim_chars.append(command_line[j])
                        j += 1
                    if j < n and command_line[j] == q:
                        j += 1
                elif c == "\\" and j + 1 < n:
                    delim_chars.append(command_line[j + 1])
                    j += 2
                else:
                    delim_chars.append(c)
                    j += 1
            if delim_chars:
                pending_heredocs.append(("".join(delim_chars), strip_tabs))
            out.append(" ")
            at_word_start = True
            i = j
            continue

        if ch == "\n":
            out.append("\n")
            at_word_start = True
            i += 1
            if pending_heredocs:
                for delim, strip_tabs in pending_heredocs:
                    while i < n:
                        nl = command_line.find("\n", i)
                        if nl == -1:
                            line = command_line[i:]
                            i = n
                        else:
                            line = command_line[i:nl]
                            i = nl + 1
                        candidate = line.lstrip("\t") if strip_tabs else line
                        if candidate == delim:
                            break
                pending_heredocs.clear()
            continue

        out.append(ch)
        at_word_start = ch in " \t\r;&|()<>"
        i += 1

    return "".join(out)


def split_commands(command_line: str) -> list[list[str]]:
    cleaned = strip_continuations_and_heredocs(command_line)
    lexer = shlex.shlex(cleaned, posix=True, punctuation_chars=";&|()\n")
    lexer.whitespace = " \t\r"
    lexer.commenters = ""
    segments: list[list[str]] = []
    current: list[str] = []
    for tok in lexer:
        if tok in SEPARATORS or (tok and set(tok) <= set(";&|()\n")):
            if current:
                segments.append(current)
                current = []
        else:
            current.append(tok)
    if current:
        segments.append(current)
    return segments


def is_commit_or_pr(tokens: list[str]) -> bool:
    i = 0
    while i < len(tokens) and (
        ENV_ASSIGN_RE.match(tokens[i]) or tokens[i] in ("env", "command")
    ):
        i += 1
    if i >= len(tokens):
        return False

    cmd = tokens[i]
    if cmd == "git":
        j = i + 1
        while j < len(tokens) and tokens[j].startswith("-"):
            if tokens[j] in GIT_FLAGS_WITH_ARG:
                j += 2
            else:
                j += 1
        return j < len(tokens) and tokens[j] == "commit"

    if cmd == "gh":
        return (
            i + 2 < len(tokens)
            and tokens[i + 1] == "pr"
            and tokens[i + 2] in ("create", "edit")
        )

    if cmd == "glab":
        return (
            i + 2 < len(tokens)
            and tokens[i + 1] == "mr"
            and tokens[i + 2] in ("create", "update")
        )

    return False


def main() -> None:
    try:
        payload = json.load(sys.stdin)
    except Exception:
        print(ALLOW)
        return

    if not isinstance(payload, dict):
        print(ALLOW)
        return

    tool_call = payload.get("toolCall")
    args = tool_call.get("args") if isinstance(tool_call, dict) else None
    cmd = args.get("CommandLine") if isinstance(args, dict) else None
    if not isinstance(cmd, str) or not cmd:
        print(ALLOW)
        return

    try:
        segments = split_commands(cmd)
    except ValueError:
        print(ALLOW)
        return

    for seg in segments:
        if is_commit_or_pr(seg) and ATTRIBUTION_RE.search(" ".join(seg)):
            print(DENY)
            return

    print(ALLOW)


if __name__ == "__main__":
    main()
'
