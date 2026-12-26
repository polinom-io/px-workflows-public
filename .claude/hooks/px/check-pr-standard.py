#!/usr/bin/env python3
"""check-pr-standard.py — Claude Code PreToolUse hook (Bash) installed by
scripts/setup-ai-context.sh. Runs the org `pr-standard / check` rules on a pull
request's title and body before `gh pr create`, `gh pr edit` or `gh api .../pulls`
sends them, so an agent fixes them locally instead of failing CI.

Rules and messages come from pr-standard.json beside this script: a copy of
polinom-io/px-workflows-public schemas/pr-standard.json at the tag in PR_STANDARD_REF,
the same file the pr-standard / check workflow uses, so the hook and CI report the
same text. To update, copy the file from a newer tag and bump PR_STANDARD_REF.
The body must come from a file
(--body-file / -F <file>, or -F body=@<file> for gh api) so it can be read here.
The path may use ~, $VAR or ${VAR} (from the environment or assigned earlier in the
same command); relative paths resolve against the session's cwd.

It also checks the provenance lines of context/engineering/ai-agents.md 10.1, which CI
can't: it doesn't know which harness wrote the PR. Claude Code sends the session id
with every event, so `Agent-Session: none` is refused there, and a new PR must carry that id.

It refuses a claude.ai session link in a PR, issue, comment or commit message unless the repo is
private (ai-agents.md 10.2 and 10.7). gh is asked for the visibility only when a link is found.

A guardrail, not a security boundary: CI stays the real check.
Exit 2 blocks the tool call and shows stderr to the agent; exit 0 allows it.
"""
import json
import os
import re
import subprocess
import sys

sys.dont_write_bytecode = True  # synced repos run this script: leave no __pycache__ in them
from shell_commands import ASSIGNMENT, split_commands  # noqa: E402

TEMPLATE = "gh api repos/polinom-io/.github/contents/.github/pull_request_template.md --jq .content | base64 -d"
PR_STANDARD_REF = "polinom-io/px-workflows-public@v0.18.1 (ca58b7cd6adc7546a4172079829ab75447f75f75)"
with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "pr-standard.json"), encoding="utf-8") as _f:
    STANDARD = json.load(_f)
TITLE, BODY, MESSAGES = STANDARD["title"], STANDARD["body"], STANDARD["messages"]
TYPES = "|".join(TITLE["types"])
TITLE_PATTERN = TITLE["pattern"].replace("{types}", TYPES)


def title_problems(title):
    problems = []
    if not re.fullmatch(TITLE_PATTERN, title):
        problems.append(MESSAGES["title_format"].format(types=", ".join(TITLE["types"])))
    if len(title) > TITLE["max_length"]:
        problems.append(MESSAGES["title_length"].format(length=len(title), max_length=TITLE["max_length"]))
    return problems


def body_problems(body):
    text = re.sub(r"<!--.*?-->", "", body, flags=re.S) if BODY["strip_html_comments"] else body
    sections, current = {}, None
    for line in text.split("\n"):
        m = re.match(r"^##\s+(.+?)\s*$", line)
        if m:
            current = m.group(1).strip().lower()
            sections.setdefault(current, [])
        elif current is not None:
            sections[current].append(line)
    problems = []
    for name in BODY["required_sections"]:
        key = name.lower()
        if key not in sections:
            problems.append(MESSAGES["section_missing"].format(name=name))
        elif not "\n".join(sections[key]).strip():
            problems.append(MESSAGES["section_empty"].format(name=name))
    items = [l.lower() for l in sections.get("checklist", []) if re.match(BODY["checklist_item_pattern"], l)]
    for entry in BODY["checklist_keywords"]:
        if not any(entry["keyword"] in l for l in items):
            problems.append(MESSAGES["checklist_missing"].format(label=entry["label"]))
    return problems


PROVENANCE = ("Agent", "Agent-Session", "Autonomy")
# Model id as the harness gives it (ai-agents.md 10.1): (shape for the message, pattern) per harness.
CLAUDE_ID = ("claude-...", re.compile(r"claude-[a-z0-9-]+"))
GEMINI_ID = ("gemini-...", re.compile(r"gemini-[a-z0-9.-]+"))
MODEL_IDS = {
    "claude-code": CLAUDE_ID,
    "claude-ai": CLAUDE_ID,
    "antigravity": GEMINI_ID,
    "gemini-gem": GEMINI_ID,
    # OpenCode's own <provider>/<model>:<tag>, with a pinned tag: `latest` moves under the same name.
    "opencode": ("<provider>/<model>:<tag>, tag not latest",
                 re.compile(r"[a-z0-9-]+/[a-z0-9._-]+:(?!latest$)[A-Za-z0-9._-]+")),
}


def provenance_problems(body, session_id, create=False):
    """ai-agents.md 10.1: Agent, Agent-Session and Autonomy lines, the last of each counting."""
    found = {}
    for line in body.split("\n"):
        m = re.match(r"^(Agent|Agent-Session|Autonomy):\s*(.*?)\s*$", line)
        if m:
            found[m.group(1)] = m.group(2)
    missing = [k for k in PROVENANCE if not found.get(k)]
    if missing:
        return [f"Provenance line(s) missing: {', '.join(missing)}. End the body with Agent:, "
                "Agent-Session: and Autonomy: (context/engineering/ai-agents.md 10.1)"]
    problems = []
    harness, _, model = found["Agent"].partition("/")
    if harness in MODEL_IDS and not MODEL_IDS[harness][1].fullmatch(model):
        problems.append(f"Agent model '{model}' must be the model id as {harness} gives it "
                        f"({MODEL_IDS[harness][0]}; e.g. claude-code/claude-opus-5-5, "
                        "opencode/ollama/gemma4:e4b-it-q4_K_M), never a short or display name (ai-agents.md 10.1)")
    if harness == "claude-code" and found["Agent-Session"].lower() == "none" and session_id:
        problems.append(f"Agent-Session is none, but this Claude Code session's id is {session_id}: "
                        f"write 'Agent-Session: {session_id}' (ai-agents.md 10.1; id only in public repos, 10.2)")
    elif harness == "claude-code" and session_id and not SESSION_LINK.search(found["Agent-Session"]):
        # An edit may keep the id of the session that opened the PR; a claude.ai id is never it.
        value = found["Agent-Session"]
        if value != session_id and (create or value.startswith("session_")):
            problems.append(f"Agent-Session is {value}, not this session's id: "
                            f"write 'Agent-Session: {session_id}' (ai-agents.md 10.1)")
    return problems


SESSION_LINK = re.compile(r"claude\.ai/code/session_")
LINK_MESSAGE = ("claude.ai session link in a repo that is public, or whose visibility gh can't read: remove it, "
                "also as a Claude-Session trailer, and write the bare session id in Agent-Session "
                "(ai-agents.md 10.2 and 10.7)")
GH_WRITES = {"create", "new", "edit", "comment", "review", "merge", "close"}
FILE_FLAGS = ("-F", "--file", "--body-file", "--field", "--input")


def is_private(repo, cwd):
    """Whether gh says the repo (owner/name, or the one at cwd) is private; False when it can't tell."""
    command = ["gh", "repo", "view", *([repo] if repo else []), "--json", "visibility", "--jq", ".visibility"]
    try:
        out = subprocess.run(command, cwd=cwd or None, capture_output=True, text=True, timeout=10, check=True).stdout
    except (OSError, subprocess.SubprocessError):
        return False
    return out.strip() in ("PRIVATE", "INTERNAL")


def link_problems(words, command, shell):
    """A session link in the text one git commit or gh write sends. words: one simple command of
    the Bash call; command: the whole call, which holds heredoc bodies that words leave out."""
    directory, repo = shell["dir"], None
    if words[:1] == ["git"] and "commit" in words:
        for i, word in enumerate(words[:words.index("commit")]):
            if word == "-C":
                directory = resolve_path(words[i + 1], {**shell, "cwd": directory})[0] or directory
    elif words[:2] in (["gh", "pr"], ["gh", "issue"]) and words[2:3] and words[2] in GH_WRITES:
        for i, word in enumerate(words):
            if word in ("-R", "--repo") or word.startswith("--repo="):
                repo = flag_value(words, i)[0]
    elif words[:2] == ["gh", "api"] and any(w in ("-f", "-F", "--field", "--raw-field", "--input") for w in words):
        repo = next((m[1] for w in words if (m := re.match(r"/?repos/([^/]+/[^/]+)", w))), None)
    else:
        return []
    texts = [command]
    for i, word in enumerate(words):
        if word in FILE_FLAGS or word.startswith(("--file=", "--body-file=")):
            path = (flag_value(words, i)[0] or "").removeprefix("body=@")
            texts.append(read_file(path, {**shell, "cwd": directory})[0] or "")
    if any(SESSION_LINK.search(text) for text in texts) and not is_private(repo, directory):
        return [LINK_MESSAGE]
    return []


def repo_context_version(cwd):
    """The context release the repo carries (ai-agents.md 10.10), or None when unknown.

    Walks up from cwd to the repo root (a .git entry). A synced repo states it as px-ai-context in
    .ai/global.md's frontmatter; the context source repo itself (context/global.md present) uses version.txt.
    """
    d = os.path.abspath(cwd) if cwd else ""
    while d and not os.path.exists(os.path.join(d, ".git")):
        parent = os.path.dirname(d)
        d = "" if parent == d else parent
    if not d:
        return None
    try:
        with open(os.path.join(d, ".ai", "global.md"), encoding="utf-8") as fh:
            text = fh.read()
        if text.startswith("---\n") and "\n---\n" in text[3:]:
            for line in text[4:text.index("\n---\n", 3)].split("\n"):
                m = re.match(r"^px-ai-context:\s*v?([0-9]+\.[0-9]+\.[0-9]+)\s*$", line)
                if m:
                    return m.group(1)
    except OSError:
        pass
    if os.path.isfile(os.path.join(d, "context", "global.md")):
        try:
            with open(os.path.join(d, "version.txt"), encoding="utf-8") as fh:
                return fh.read().strip().lstrip("v") or None
        except OSError:
            return None
    return None


STATE_DIR = os.path.join("~", ".claude", "px-session-context")
SAFE_ID = re.compile(r"^[A-Za-z0-9_-]{1,128}$")


def state_file(session_id):
    """Where the version a session loaded is kept; None for an id that is not a plain token."""
    if not session_id or not SAFE_ID.match(session_id):
        return None
    return os.path.join(os.path.expanduser(STATE_DIR), session_id)


def start_version(session_id):
    path = state_file(session_id)
    try:
        with open(path, encoding="utf-8") as fh:
            return fh.read().strip() or None
    except (OSError, TypeError):
        return None


def session_start(event):
    """SessionStart: record the context version the session loads and tell the agent what to write.

    startup and clear load the context afresh, so they (re)record it; resume and compact keep the
    version recorded when the session first loaded its rules.
    """
    version = repo_context_version(event.get("cwd") or "")
    path = state_file(event.get("session_id") or "")
    if version is None or path is None:
        return 0
    source = event.get("source") or "startup"
    recorded = start_version(event.get("session_id"))
    if recorded is None or source in ("startup", "clear"):
        try:
            os.makedirs(os.path.dirname(path), exist_ok=True)
            with open(path, "w", encoding="utf-8") as fh:
                fh.write(version + "\n")
            recorded = version
        except OSError:
            return 0
    print(f"Organization context {recorded} loaded at session start. End PR bodies with "
          f"'Context: {recorded}' (ai-agents.md 10.10).")
    return 0


def context_problems(body, cwd, session_id=None):
    """ai-agents.md 10.10: a Context line equal to the version the session loaded, which must
    still be the repo's version; without a SessionStart record, the repo's version."""
    current = repo_context_version(cwd)
    if current is None:
        return []
    loaded = start_version(session_id)
    if loaded is not None and loaded != current:
        return [f"This session loaded context {loaded} but the repo now carries {current}: its rules are "
                "out of date. Start a new session (or /clear) and retry (ai-agents.md 10.10)"]
    expected = loaded or current
    found = None
    for line in body.split("\n"):
        m = re.match(r"^Context:\s*v?(\S+)\s*$", line)
        if m:
            found = m.group(1)
    if found is None:
        return [f"Context line missing: add 'Context: {expected}', the context release your session loaded "
                "(px-ai-context in .ai/global.md; ai-agents.md 10.10)"]
    if found != expected:
        return [f"Context is {found} but this repo now carries {expected}: your session loaded older rules. "
                "Restart the session, or re-read AGENTS.md and the .ai/ files, then write "
                f"'Context: {expected}' (ai-agents.md 10.10)"]
    return []


VARIABLE = re.compile(r"\$(?:\{([A-Za-z_][A-Za-z0-9_]*)\}|([A-Za-z_][A-Za-z0-9_]*))")


def resolve_path(path, shell):
    """Expand ~, $VAR and ${VAR} the way the shell will, and anchor relative paths to its cwd.

    shell = {"vars": assignments made earlier in the command, "cwd": the session's cwd}.
    Returns (path, None), or (None, problem) when a variable has no value here.
    """
    unset = []

    def value(m):
        name = m.group(1) or m.group(2)
        if name in shell["vars"]:
            return shell["vars"][name]
        if name in os.environ:
            return os.environ[name]
        unset.append(name)
        return m.group(0)

    expanded = VARIABLE.sub(value, path)
    if unset:
        return None, (f"Body file path {path} uses ${unset[0]}, which this hook can't see; "
                      "assign it in the same command or pass the full path")
    expanded = os.path.expanduser(expanded)
    if not os.path.isabs(expanded) and shell["cwd"]:
        expanded = os.path.join(shell["cwd"], expanded)
    return expanded, None


def read_file(path, shell):
    resolved, err = resolve_path(path, shell)
    if err:
        return None, err
    try:
        with open(resolved, encoding="utf-8") as f:
            return f.read(), None
    except OSError as e:
        return None, (f"Cannot read body file {resolved}: {e.strerror}. The hook runs before the "
                      "command, so write the file in an earlier command")


def flag_value(args, i):
    """Value of the flag at args[i], supporting --flag value and --flag=value."""
    if "=" in args[i] and args[i].startswith("--"):
        return args[i].split("=", 1)[1], i
    return (args[i + 1], i + 1) if i + 1 < len(args) else (None, i)


def check_pr_cli(args, create, shell):
    """args: tokens after `gh pr create|edit`."""
    problems, title, body_file, inline = [], None, None, False
    i = 0
    while i < len(args):
        a = args[i]
        if a in ("--title", "-t") or a.startswith("--title="):
            title, i = flag_value(args, i)
        elif a in ("--body-file", "-F") or a.startswith("--body-file="):
            body_file, i = flag_value(args, i)
        elif a in ("--body", "-b") or a.startswith("--body="):
            inline = True
            _, i = flag_value(args, i)
        elif create and a in ("--fill", "-f", "--fill-first", "--fill-verbose"):
            problems.append(f"{a} builds the PR from commits and skips the org template; pass --title and --body-file")
        i += 1
    return finish(problems, title, body_file, inline, create, shell)


def check_api(args, shell):
    """args: tokens after `gh api`; only pull request endpoints are checked."""
    if not any(re.search(r"(^|/)pulls(/\d+)?$", a) for a in args if not a.startswith("-")):
        return []
    method = "GET"
    fields = {}
    i = 0
    while i < len(args):
        a = args[i]
        if a in ("-X", "--method") and i + 1 < len(args):
            method = args[i + 1].upper(); i += 1
        elif a in ("-f", "--raw-field", "-F", "--field") and i + 1 < len(args):
            k, _, v = args[i + 1].partition("=")
            fields[k] = (a in ("-F", "--field"), v); i += 1
        i += 1
    if method not in ("POST", "PATCH"):
        return []
    create = method == "POST"
    title = fields["title"][1] if "title" in fields else None
    body_file, inline = None, False
    if "body" in fields:
        typed, v = fields["body"]
        if typed and v.startswith("@"):
            body_file = v[1:]
        else:
            inline = True
    return finish([], title, body_file, inline, create, shell)


def finish(problems, title, body_file, inline, create, shell):
    if title is not None:
        problems += title_problems(title)
    elif create:
        problems.append("No title given; pass --title (gh api: -f title=...)")
    if inline:
        problems.append("Inline body can't be checked; write it to a file and pass --body-file <file> (gh api: -F body=@<file>)")
    elif body_file is not None:
        body, err = read_file(body_file, shell)
        problems += [err] if err else (body_problems(body) + provenance_problems(body, shell.get("session_id"), create)
                                       + context_problems(body, shell.get("cwd"), shell.get("session_id")))
    elif create:
        problems.append("No body given; write it to a file and pass --body-file <file>")
    return problems


def main():
    try:
        event = json.load(sys.stdin)
        command = event.get("tool_input", {}).get("command", "")
        cwd = event.get("cwd") or ""
        session_id = event.get("session_id") or ""
    except (ValueError, AttributeError):
        return 0
    if event.get("hook_event_name") == "SessionStart":
        return session_start(event)
    checks_pr = re.search(r"\bgh\s+(pr\s+(create|edit)|api\b.*pulls)", command)
    if not checks_pr and not re.search(r"\bgit\b.*\bcommit\b|\bgh\s+(pr|issue|api)\b", command, re.S):
        return 0
    try:
        segs = split_commands(command)
    except ValueError:
        segs = None
    if segs is None and not checks_pr:
        problems = [LINK_MESSAGE] if SESSION_LINK.search(command) and not is_private(None, cwd) else []
    elif segs is None:
        problems = ["Command can't be parsed (heredoc or $(...) body?); write the body to a file and pass --body-file <file>"]
    else:
        problems, checked = [], False
        shell = {"vars": {}, "cwd": cwd, "session_id": session_id, "dir": cwd}
        for s in segs:
            # Leading NAME=value words: a bare assignment (B=...; gh ...) or a per-command prefix.
            while s and ASSIGNMENT.match(s[0]):
                name, val = ASSIGNMENT.match(s[0]).groups()
                resolved, err = resolve_path(val, {"vars": shell["vars"], "cwd": ""})
                shell["vars"][name] = resolved if resolved is not None else val
                s = s[1:]
            if s[:1] == ["cd"] and len(s) > 1:
                shell["dir"] = resolve_path(s[1], {**shell, "cwd": shell["dir"]})[0] or shell["dir"]
            problems += link_problems(s, command, shell)
            if s[:3] in (["gh", "pr", "create"], ["gh", "pr", "edit"]):
                problems += check_pr_cli(s[3:], s[2] == "create", shell)
                checked = True
            elif s[:2] == ["gh", "api"]:
                problems += check_api(s[2:], shell)
                checked = True
        # Fail closed: a PR command the parser did not reach (xargs, eval, sh -c ...) is not let through.
        if not checked and re.search(r"\bgh\s+pr\s+(create|edit)\b", command):
            problems.append("gh pr create/edit found but not as a plain command; run it on its own line "
                            "with --title and --body-file so it can be checked")
    if not problems:
        return 0
    print("Blocked by the PR standard (same rules as pr-standard / check):", file=sys.stderr)
    for p in dict.fromkeys(problems):
        print(f"  - {p}", file=sys.stderr)
    print(f"Org template: {TEMPLATE}", file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main())
