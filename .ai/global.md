---
px-visibility: public
---
<!-- Polinom.io shared AI context v2.3.0. Managed centrally; don't edit it here. -->

# Polinom.io — global defaults

## 1. Scope

1.1 Loaded on every Polinom.io laptop by `scripts/setup-ai-context.sh`. Keep it under 40 lines.

## 2. Defaults

2.1 **Brand:** always write "Polinom.io", never "Polinom". Short form: "px".

2.2 **Language:** code, commits, docs and context files in English. Customer-facing text in the customer's language (usually Spanish, Chile).

2.3 **Currency and locale:** CLP; dates as YYYY-MM-DD in files, DD-MM-YYYY in Spanish customer text.

2.4 **Commits:** Conventional Commits; the PR title becomes the squash commit (see context/engineering/engineering.md). Agents end every commit, PR body and GitHub comment they write with the lines `Agent: <harness>/<model>`, `Agent-Session: <link or id, or none>` and `Autonomy: <level>` (context/engineering/ai-agents.md section 10); drafts made in chat carry them too.

2.5 **Secrets:** never read, print or commit `.env*`, keys or tokens. Point to where a secret lives; don't copy it.

2.6 **Personal data (Ley 21.719):** never put real personal data (names with RUT, emails, phones, customer records) into prompts, fixtures or logs. Use synthetic data. If a task needs real personal data, stop and ask.

2.7 **Stop and ask a human before:** deleting data, running migrations against shared environments, `npm publish`, changing DNS or email records, force-pushing.

2.8 **Public repos:** never copy internal context (accounts, people, infrastructure, risks, data rules) into a public repo, issue or PR. Files marked `visibility=internal` stay in private repos.

2.9 **Accounts:** use Polinom.io-approved accounts only; the list is in the internal context. No other personal AI accounts for Polinom.io work.

2.10 **Models:** Sonnet is the default. Use Opus only for planning, architecture or security review, when the user asks. Use Haiku for subagents that search, summarise or make mechanical edits.

2.11 **Numbered docs:** in docs and context files, number every section (`## 4. Title`) and every item under it as `x.y`, with nested items and notes as `x.y.z`, so items can be cited ("data-and-security.md 3.19.1"). Add sections and items only at the end; never renumber or reuse a number. Never use unnumbered (bullet) lists; tables are fine.

2.12 **Secrets in the shell:** never type or suggest a secret as a command argument, inline variable or `echo`, and never print one to the terminal: shell history, scrollback and agent logs keep it. Read it from a prompt that doesn't echo (`read -rs VAR`, pinentry, `gh auth login`), the macOS Keychain (`security find-generic-password -w -s <service>`) or a secret manager, inside `$(…)` or a pipe, e.g. `security find-generic-password -w -s <service> | tool --password-stdin`. Copy secrets with `| pbcopy`. A secret that reached history or a log is leaked: rotate it.
