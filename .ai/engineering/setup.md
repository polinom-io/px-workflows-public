---
px-visibility: public
px-managed: true
---
# Repository and laptop setup

Items keep the numbers they had in `development-workflow.md`, so a citation of that file with one of these numbers means this text.

## 1. Repository Structure

1.1 Every repository contains these files:

| # | File | Purpose |
| --- | --- | --- |
| 1.1.1 | `README.md` | What the repo is, how to set it up and how to use it |
| 1.1.2 | `.gitignore` | Files git must not track, built as in 1.3 |
| 1.1.3 | `CODEOWNERS` | Who must review each path |
| 1.1.4 | `.ai/` | Context for agents: the synced files (1.4) and the two below |
| 1.1.5 | `.ai/project-overview.md` | Repo-owned, not synced: what the product does, users, and a short architecture summary that links to `docs/architecture.md` when it exists |
| 1.1.6 | `.ai/business-rules.md` | Repo-owned, not synced: domain rules the code must keep |

1.2 Community health files (`SECURITY.md`, `CODE_OF_CONDUCT.md`, `CONTRIBUTING.md`, issue and PR templates) come from the org `.github` repo, which GitHub applies to every repo without its own. Templates don't copy them; a repo adds its own only when it needs a different policy.

1.3 `.gitignore` = the template's generic part + one block per declared `stack-*` topic, pasted from the template's `gitignore/<stack>.gitignore` above the secrets block, which stays last. No `!` lines, except in the secrets block a re-include ending in `.example`, placed right after the pattern it overrides (`.env.*` then `!.env.example`; `*.tfvars` then `!*.tfvars.example`). Never one `!*.example` at the end: patterns added later would win. Existing repos add their block when next touched.

1.4 Load `.ai/` context lazily. CLAUDE.md @-imports only `.ai/global.md`, `.ai/engineering/development-workflow.md` (commit, branch, session and signing rules apply to almost every session) and, in private repos, `.ai/data-and-security.md`. AGENTS.md lists the other `.ai/` files, each with a "read when" trigger, and you read a file when its trigger applies:

| # | File in `.ai/` | Repos | Read it |
| --- | --- | --- | --- |
| 1.4.1 | `project-overview.md` | all | before planning, scoping or explaining work in this repo. |
| 1.4.2 | `business-rules.md` | all | before changing domain logic, data models or validations. |
| 1.4.3 | `engineering/security-rules.md` | private | before touching auth, secrets, dependencies, CI permissions or personal data. |
| 1.4.4 | `engineering/tech-stacks/tech-stacks.md`, then the stack files present | all | before writing or reviewing code. |
| 1.4.5 | `engineering/ux-ui.md` | all | before designing or changing screens, flows, UI copy, accessibility or analytics events. |
| 1.4.6 | `engineering/authentication.md` | all | before building sign-in, account recovery, passwords, sessions or admin access. |
| 1.4.7 | `engineering/ai-delegation.md` | all | before choosing a model, spawning subagents or handing work to another model or harness. |
| 1.4.8 | `engineering/testing-guidelines.md` | all | before writing tests or a PR test plan. |
| 1.4.9 | `engineering/cloud-providers/aws.md` | private | before AWS work. |
| 1.4.10 | `glossary.md` | all | before translating or writing Spanish and English text with legal, tax or product terms. |
| 1.4.11 | `brand-internal.md` | private | before customer-facing text or documents. |
| 1.4.12 | `company-internal.md` | private | before invoices, contracts or account questions. |
| 1.4.13 | `company-public.md` | public | before describing Polinom.io publicly. |
| 1.4.14 | `engineering/coding-standards.md` | all | before writing or reviewing code in any stack (secrets, dependencies, input and logging, design tokens, lint and format). |
| 1.4.15 | `engineering/architecture.md` | all | before designing or reviewing the structure of a product, API, mobile app or AI feature (AI agents: `ai-agents.md`), and before writing or changing an ADR. |
| 1.4.16 | `engineering/architecture-internal.md` | private | together with `architecture.md`, before designing anything that handles L3 or L4 data. |
| 1.4.17 | `engineering/ai-delegation-internal.md` | private | together with `ai-delegation.md`. |
| 1.4.18 | `engineering/testing-guidelines-internal.md` | private | together with `testing-guidelines.md`. |
| 1.4.19 | `data-protection.md` | all | before handling personal or client data, choosing what goes into a prompt, or automating a browser. In private repos `data-and-security.md` adds the approved tools. |
| 1.4.20 | `engineering/security-baseline.md` | all | before touching auth, secrets, dependencies, CI permissions or personal data; in private repos together with `security-rules.md`. |
| 1.4.21 | `brand.md` | all | before customer-facing text, documents or visual design; in private repos together with `brand-internal.md`. |
| 1.4.22 | `engineering/cloud-providers/aws-guidance.md` | all | before AWS work; in private repos together with `aws.md`. |
| 1.4.23 | `engineering/ai-agents.md` | all | before building, configuring or running an AI agent, adding a RAG index, proposing a learning for shared context, or running an agent above level 2 (section 6, autonomy). |
| 1.4.24 | `engineering/ai-agents-internal.md` | private | together with `ai-agents.md`. |
| 1.4.26 | `engineering/documentation.md` | all | before creating or restructuring a document, README or context file. |
| 1.4.27 | `engineering/setup.md` | all | before creating a repo, changing its standard files (README, `.gitignore`, CODEOWNERS, AGENTS.md, `.ai/`), setting up commit signing or using Claude Code in an IDE. |
| 1.4.28 | `engineering/ci-cd.md` | all | before adding or changing a workflow, a required check, a runner, a git hook, a release setup or a package. |
| 1.4.29 | `engineering/roadmap.md` | all | before adding or changing a roadmap item, a status, a priority or a `blocked` label, and before choosing the next task. |
| 1.4.30 | `tools-and-accounts.md` | private | before using a claude.ai connector, gwscli, gcloud, clasp, context7 or Obsidian, and before changing an account, a credential or its recovery. |

1.4.25 AGENTS.md holds this list in a block between `px-ai-index` markers that the context sync rewrites on every run from the files it copied and the triggers above. Don't edit inside the block; a file the sync sends needs a 1.4.N trigger here first (CI checks it). Repo-owned `.ai/` files with no item here are listed as "no trigger yet": add one here or describe them outside the block. Synced `.ai/` files carry `px-managed: true` in their frontmatter, and `.ai/global.md` also carries `px-ai-context: <version>`, the one place that says which context release the repo has (Biome formats AGENTS.md but skips `.ai/`, so the version can't live in AGENTS.md's frontmatter). Report that version when a session seems to miss a rule.

1.5 Required structure: the repo standard (`standard/repo-standard.json` in the org `.github` repo) says which files and sections every repo must have. The templates only give a new repo its start, and must meet the standard like any other repo. To add, change or remove a required file or section, follow this order:

1.5.1 Change the standard first, with severity `report`.

1.5.2 Update both templates.

1.5.3 Run the standard audit and fix each repo it lists, with a PR in that repo that keeps the repo's own content.

1.5.4 Raise the severity to `required` when every repo passes.

1.5.5 Never deliver structure through the context sync: it only sends content that is the same in every repo, and would overwrite what each repo wrote.

## 5. Claude Code in IDEs

5.1 Claude Code runs in the terminal and inside the IDEs Polinom.io uses: Xcode (iOS), Android Studio (Android), Visual Studio Code and Antigravity (web, Node, Flutter). The rules of this file, the data rules and each repo's AGENTS.md apply the same in every one.

5.2 Use only the official integration for each IDE (Anthropic's extension or plugin, or the IDE vendor's built-in Claude support), signed in with the approved company account (`data-and-security.md` 3.26); the IDE's own GitHub account (for example Xcode Settings → Accounts) is the developer's account, never an org-admin account, with a token that has an expiry and only the scopes it needs (no `admin:public_key` once the SSH key is uploaded); installing or updating one follows the dependency rule (registry, maintainer, install scripts, look-alike names).

5.4 Open the repo root (or its worktree) as the IDE project, so the same AGENTS.md, `.ai/` rules and `.claude/settings.json` load as in the terminal. One IDE window per worktree, as with terminal sessions.

5.5 Antigravity also runs its own Gemini agents: keep Claude Code and the Antigravity agent off the same worktree at the same time, and follow AG-01 to AG-08 for the Antigravity side.

5.6 Turn off any "share analytics or usage data with Anthropic" option in an IDE integration unless the owner decides otherwise for a stated reason (data minimisation); turn it back off after.

5.7 The model rule (`ai-delegation.md` 2.3–2.5) applies in IDEs: Sonnet is the default; switch to Opus for a planning, architecture or security-review task and back after. Never set Opus as an IDE's default model.

## 7. Commit signing

7.2 One-time laptop setup: on GitHub turn on "Keep my email addresses private" and "Block command line pushes that expose my email" (https://github.com/settings/emails), then use your GitHub noreply address (`<id>+<login>@users.noreply.github.com`, shown on that page) for both `git config --global user.email` and the signing key's identity. Generate the key with `gpg --full-generate-key` (ed25519). Then turn on vigilant mode and run the commands below, which never print the key or take the passphrase as an argument.

7.2.1 Point git at the key without copying its ID: `git config --global user.signingkey "$(gpg --list-secret-keys --with-colons "$(git config user.email)" | awk -F: '/^sec/{print $5; exit}')"`, then `git config --global commit.gpgsign true` and `git config --global tag.gpgsign true`.

7.2.2 Copy the public key to the clipboard without showing it: `gpg --armor --export "$(git config user.signingkey)" | pbcopy` (macOS; `wl-copy` or `xclip -selection clipboard` on Linux), and paste it at https://github.com/settings/keys.

7.2.3 The passphrase is typed only into gpg's pinentry prompt (on macOS, `pinentry-mac` can keep it in the Keychain). Never pass it with `--passphrase`, a file, an environment variable or a script.

7.3.1 A key that already has a company address: add the noreply as a new UID (`gpg --edit-key <KEY_ID>` → `adduid`), revoke the old UID, and upload the key again.
