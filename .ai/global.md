---
px-visibility: public
px-managed: true
px-ai-context: 5.3.0
---
# Polinom.io — global defaults

## 1. Scope

1.1 Loaded on every Polinom.io laptop by `scripts/setup-ai-context.sh`. Keep it under 40 lines.

## 2. Defaults

2.1 **Secrets:** never read, print or commit `.env*`, keys or tokens. Point to where a secret lives; don't copy it.

2.2 **Secrets in the shell:** never type or suggest a secret as a command argument, inline variable or `echo`, and never print one to the terminal: shell history, scrollback and agent logs keep it. Read it from a prompt that doesn't echo (`read -rs VAR`, pinentry, `gh auth login`), the macOS Keychain (`security find-generic-password -w -s <service>`) or a secret manager, inside `$(…)` or a pipe, e.g. `security find-generic-password -w -s <service> | tool --password-stdin`. Copy secrets with `| pbcopy`. A secret that reached history or a log is leaked: rotate it.

2.3 **Personal data (Ley 21.719):** never put real personal data (names with RUT, emails, phones, customer records) into prompts, fixtures or logs. Use synthetic data. If a task needs real personal data, stop and ask.

2.4 **Stop and ask a human before:** deleting data, running migrations against shared environments, `npm publish`, changing DNS or email records, force-pushing.

2.5 **Temporary privileges:** a step that needs a privilege the session lacks (token scope, cloud role, `sudo`) is a stop-and-ask: give the human one command that requests the narrowest privilege, runs the step and revokes it even if the step fails, `<request> && <step>; <revoke> || <revoke>` (context/engineering/ai-agents.md 6.7). The daily `gh` token has a permanent baseline: `gist`, `read:org`, `read:packages`, `read:project`, `repo`. Never ask to remove one of these. All sessions share the token: an extra scope you did not request belongs to another session, so don't use it and don't raise it with the human (ai-agents.md 6.8).

2.6 **Public repos:** never copy internal context (accounts, people, infrastructure, risks, data rules) into a public repo, issue or PR. Files marked `px-visibility: internal` stay in private repos.

2.7 **Commits:** Conventional Commits; the PR title becomes the squash commit (see context/engineering/development-workflow.md). Agents end every commit, PR body and GitHub comment they write with the lines `Agent: <harness>/<model>`, `Agent-Session: <link or id, or none>`, `Autonomy: <level>` and, in PRs, `Context: <version>` (the context release the session loaded; context/engineering/ai-agents.md section 10); drafts made in chat carry them too.

2.8 **Numbered docs:** in docs and context files, number every section (`## 4. Title`) and every item under it as `x.y`, with nested items and notes as `x.y.z`, so items can be cited ("data-and-security.md 3.19.1"). Add sections and items only at the end; never reuse a number, and renumber only in a major release that updates every live citation. Never use unnumbered (bullet) lists; tables are fine.

2.9 **Language:** code, commits, docs and context files in English. Customer-facing text in the customer's language (usually Spanish, Chile). Dates in files as YYYY-MM-DD.

2.10 **Brand:** always write "Polinom.io", never "Polinom". Short form: "px".

2.11 **Numbered replies:** in chat replies, number sections (`1`, `2`) and their items as `x.y` (`1.1`, `2.1`). Numbering starts at 1 in each reply and never repeats inside it. When the user still has to answer or do something, end with one section that lists all of it, including what earlier replies left open, so no action is lost.
