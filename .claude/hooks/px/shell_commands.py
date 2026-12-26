"""shell_commands.py — splits the text of a Bash tool call into the commands it runs, for the
Claude Code hooks beside this file.

A reading aid for guardrails, not a shell: it does not expand variables, aliases or $(...).
Each function raises ValueError on a command it can't split (an unclosed quote); each hook
decides whether that blocks.
"""
import os
import re
import shlex
from collections.abc import Iterator

SEPARATORS = ";&|()"
HEREDOC = re.compile(r"<<-?\s*(['\"]?)([A-Za-z_][A-Za-z0-9_]*)\1")
ASSIGNMENT = re.compile(r"([A-Za-z_][A-Za-z0-9_]*)=(.*)", re.S)
PREFIXES = {"command", "env", "exec", "time", "if", "then", "else", "do", "!", "{"}
SHELLS = {"bash", "sh", "zsh"}


def split_commands(command: str) -> list[list[str]]:
    """The words of each simple command, without heredoc bodies and comment lines."""
    lines: list[str] = []
    pending: list[str] = []  # heredoc terminators still to come
    for line in command.split("\n"):
        if pending:
            if line.strip() == pending[0]:
                pending.pop(0)
        elif not line.lstrip().startswith("#"):
            lines.append(HEREDOC.sub("", line))
            pending = [m.group(2) for m in HEREDOC.finditer(line)]
    text = "\n".join(lines).replace("\\\n", " ").replace("\n", " ; ")
    lexer = shlex.shlex(text, posix=True, punctuation_chars=SEPARATORS)
    lexer.whitespace_split = True
    lexer.commenters = ""  # '#' in ${#var} or a URL must not hide the rest of the command
    commands: list[list[str]] = [[]]
    for word in lexer:
        if word and set(word) <= set(SEPARATORS):
            commands.append([])
        else:
            commands[-1].append(word)
    return [c for c in commands if c]


def programs(command: str) -> Iterator[list[str]]:
    """Each program run, as [name, *arguments]: assignments and prefixes such as `env` or `then`
    are dropped, a path is reduced to its name, and the script of `bash -c` is expanded."""
    for words in split_commands(command):
        while words and (words[0] in PREFIXES or ASSIGNMENT.fullmatch(words[0])):
            words = words[1:]
        if not words:
            continue
        name, args = os.path.basename(words[0]), words[1:]
        script = None
        if name in SHELLS:
            script = next((args[i + 1] for i, a in enumerate(args[:-1]) if re.fullmatch(r"-[a-z]*c", a)), None)
        if script is None:
            yield [name, *args]
        else:
            yield from programs(script)
