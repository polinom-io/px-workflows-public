---
px-visibility: public
px-managed: true
---
# Development workflow

## 1. Repository Structure

1.1 Every repository contains these files:

| # | File | Purpose |
| --- | --- | --- |
| 1.1.1 | `README.md` | What the repo is, how to set it up and how to use it |
| 1.1.2 | `.gitignore` | Files git must not track, built as in 1.3 |
| 1.1.3 | `CODEOWNERS` | Who must review each path |
| 1.1.4 | `.ai/` | Context for agents: the synced files (1.4) and the two below |
| 1.1.5 | `.ai/project-overview.md` | Repo-owned, not synced: what the product does, users, architecture |
| 1.1.6 | `.ai/business-rules.md` | Repo-owned, not synced: domain rules the code must keep |

1.2 Community health files (`SECURITY.md`, `CODE_OF_CONDUCT.md`, `CONTRIBUTING.md`, issue and PR templates) come from the org `.github` repo, which GitHub applies to every repo without its own. Templates don't copy them; a repo adds its own only when it needs a different policy.

1.3 `.gitignore` = the template's generic part + one block per declared `stack-*` topic, pasted from the template's `gitignore/<stack>.gitignore` above the secrets block, which stays last. No `!` lines, except in the secrets block a re-include ending in `.example`, placed right after the pattern it overrides (`.env.*` then `!.env.example`; `*.tfvars` then `!*.tfvars.example`). Never one `!*.example` at the end: patterns added later would win. Existing repos add their block when next touched.

1.4 Load `.ai/` context lazily. CLAUDE.md @-imports only `.ai/global.md`, `.ai/engineering/development-workflow.md` (commit, signing and branch rules apply to almost every session) and, in private repos, `.ai/data-and-security.md`. AGENTS.md lists the other `.ai/` files, each with a "read when" trigger, and you read a file when its trigger applies:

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
| 1.4.15 | `engineering/architecture.md` | all | before designing or reviewing the structure of a product, API, mobile app or AI feature, (AI agents: `ai-agents.md`). |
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

1.4.25 AGENTS.md holds this list in a block between `px-ai-index` markers that the context sync rewrites on every run from the files it copied and the triggers above. Don't edit inside the block; a file the sync sends needs a 1.4.N trigger here first (CI checks it). Repo-owned `.ai/` files with no item here are listed as "no trigger yet": add one here or describe them outside the block. Synced `.ai/` files carry `px-managed: true` in their frontmatter, and `.ai/global.md` also carries `px-ai-context: <version>`, the one place that says which context release the repo has (Biome formats AGENTS.md but skips `.ai/`, so the version can't live in AGENTS.md's frontmatter). Report that version when a session seems to miss a rule.

1.5 Required structure: the repo standard (`standard/repo-standard.json` in the org `.github` repo) says which files and sections every repo must have. The templates only give a new repo its start, and must meet the standard like any other repo. To add, change or remove a required file or section, follow this order:

1.5.1 Change the standard first, with severity `report`.

1.5.2 Update both templates.

1.5.3 Run the standard audit and fix each repo it lists, with a PR in that repo that keeps the repo's own content.

1.5.4 Raise the severity to `required` when every repo passes.

1.5.5 Never deliver structure through the context sync: it only sends content that is the same in every repo, and would overwrite what each repo wrote.

## 2. Commits and PRs

2.1 Conventional Commits 1.0.0: `<type>(<scope>)!: <subject>`; subject imperative, lowercase, no period, ≤ 72 chars, English.

2.2 Types: feat, fix, perf, refactor, docs, test, build, ci, chore, style, revert. `!` or `BREAKING CHANGE:` = major.

2.3 Squash-merge only. The PR title must be a valid conventional commit; branch commits are free-form.

2.4 One logical change per PR. If the title needs "and", split it.

2.5 The PR body follows the org pull request template: `## Summary`, `## Test plan` (never empty; say what was not tested), `## Checklist` with every item, and the optional `## After merge` (when someone must act manually), `## Notes` and `## Not in this PR`, then `Refs #N` / `Closes #N` when an issue tracks the work. Tick a checklist item only when true and link its evidence when one exists (CI run, scan, screenshot); mark one that doesn't apply "n/a" with a reason. `gh pr create --body` skips the template: fetch it first (`gh api repos/polinom-io/.github/contents/.github/pull_request_template.md`) and copy its sections and checklist items word for word; the pr-standard check matches each item by keyword. Write the body to a file and pass `--body-file` (gh api: `-F body=@<file>`); a Claude Code hook runs the pr-standard checks first and blocks a non-compliant title or body: on laptops set up with the shared Polinom.io AI context, and in every synced repo through `.claude/settings.json` and `.claude/hooks/px/`, so cloud sessions get it too. Where no hook runs (other agents, repos not synced), run the same checks yourself before creating or editing the PR: `title_problems()` and `body_problems()` from the shared context's `scripts/hooks/check-pr-standard.py` must both return nothing. Bots (release-please, context sync, Dependabot) are exempt.

2.6 Build every link in a PR, issue or message from `git remote -v`, `gh` output or verified IDs, never from names seen in the chat.

2.7 The checked rules (types, title pattern and length, required and optional sections, checklist keywords and messages) live in one file, px-workflows-public `schemas/pr-standard.json`; the `pr-standard / check` workflow and the laptop hook (a pinned copy in `scripts/hooks/pr-standard.json`) both read it. Change a rule there, never in this file or the hook.

## 3. Branches

3.1 `main` is the only long-lived branch. Never create `develop`, `qa`, `staging` or `release` branches, or merge one branch into another to promote changes.

3.2 Work branches are short-lived (days, not weeks), named `<type>/<slug>` with a Conventional Commits type, and deleted on merge. The org blocks branch names with other prefixes.

3.3 Releases are release-please tags cut from `main`; environments deploy from `main` through GitHub environments, never from a branch per environment.

3.4 Repos allow squash merge only (merge commits and rebase merges off), with the PR title as the squash commit title.

## 4. Parallel agent sessions

4.1 One agent session per working folder. A second session on the same repo runs in its own git worktree (Claude Code: `claude --worktree <slug>`, created under `.claude/worktrees/`, which must be gitignored). Never a second clone, and never switch branches in a folder another session is using.

4.2 A branch is checked out in one worktree at a time (git enforces it). Before pushing, rename the worktree branch to `<type>/<slug>` (`git branch -m`): the org blocks other prefixes, including Claude Code's default `worktree-<name>`.

4.3 Disk: worktrees share the repo's object store, so each costs only its checkout plus dependencies. Install with pnpm (shared store, hard links) and fvm's shared SDK cache; never copy `node_modules` or build output between worktrees.

4.4 Never list secrets in `.worktreeinclude`; set up each worktree's environment the same way as the main checkout.

4.5 Start each session in the root folder of the repo the work belongs to (a worktree of it under `.claude/worktrees/` counts; in a monorepo, the root, not a subfolder), so that repo's AGENTS.md, `.ai/` rules and settings load. Read-only queries across repos are fine from any session; to change another repo, hand off a prompt to a session in that repo, or for a one-line mechanical change use a worktree of it after reading its AGENTS.md. Org-wide work runs from the infrastructure repo.

4.6 Remove a worktree when its PR merges (`git worktree remove <path>`, then `git worktree prune`); keep at most 3 per repo.

4.7 Clean up only what this session created: list the branches and worktrees you will delete by name first. Any other ref belongs to another session: report it and ask; never run `git branch -D` or `git worktree remove` on it.

4.8 Before every commit or push, check where you are (`pwd`, `git branch --show-current`) and pass explicit paths (`git -C <path>`). A session's working directory may not be the checkout you think, and `git add -A` there commits other sessions' files.

4.9 Each work branch has one owner: the session that created it, named by `Agent-Session` in the PR body. Only the owner pushes to it. Any other session, event agent or reviewer comments on the PR, messages the owner, or opens a PR against that branch from its own.

4.10 Ownership moves only through a PR comment by the current owner after its last push: `handoff to <session id>`. The new owner fetches before its first commit. Treat an owner you can't reach as active, and ask the human.

4.11 Update a branch from `main` only when GitHub shows a conflict; a PR that is merely behind `main` stays as it is, because the squash-merge applies its diff to the current `main`. On a conflict the owner runs `git fetch origin && git merge origin/main`, resolves, tests, commits signed and pushes. When that merge would bring in a lot, or the PR has no review yet, recreate instead: a new branch from `origin/main` with the same diff, a new PR, and the old one closed with "Superseded by #N".

4.12 Never use "Update branch", "Resolve conflicts" or `gh pr update-branch`, never `git pull` from `main` into a work branch, and never rebase or force-push a pushed branch: a ruleset rejects the force-push. To clean its history, recreate the branch (4.11).

4.13 Subagents, local models and other delegates return diffs or drafts and never commit: the owner reviews, tests and commits. Delegates that write in parallel get one worktree each, on disjoint paths.

4.14 Before editing a file, check whether another open PR changes it; if so, wait for that PR or agree the order with its owner. On a conflict in a generated file, take `main`'s version and regenerate it, never merge it by hand.

4.15 No stacked PRs: every branch starts from `main`, and one that needs another waits for it to merge.

4.16 A PR without conflicts whose required check is missing because it was renamed on `main`, or fails only because of a defect already fixed on `main`: its owner closes and reopens it, and never merges `main` into it. For a failure, first confirm in the log that it is the only one and that the fix is on `main`, and name the PR with the fix in a comment; never do this to retry an unexplained failure. The new run uses the merge commit GitHub had before the reopen, so check its `main` parent first (`gh api repos/<owner>/<repo>/commits/refs/pull/<N>/merge --jq '.parents[0].sha'`): if it is older than the change, the first reopen only rebuilds it and a second one gets the fresh run. Never reopen a third time: ask the human. Never close a bot's PR for this: merge it as it is or wait for the bot's next run.

4.17 Local `main` is updated when a session starts and after `/clear`, never in the middle of the work. On company laptops a SessionStart hook does it, only by fast-forward and only when the folder is on `main` with no uncommitted changes or local commits. If it reports that `main` was not updated, tell the user why; if it reports that the agent rules changed, ask for a `/clear` before any other work. Where the hook doesn't run, do the same by hand: `git pull --ff-only`.

4.18 Start every branch and worktree from a fresh `origin/main`, never from local `main`: `git fetch origin && git worktree add <path> -b <type>/<slug> origin/main`.

4.19 When you learn that your PR merged, remove its worktree (4.6) and update `main` by fast-forward if no other session uses that folder. If the update brings a new context release and this session still has PRs to open, open them first: afterwards the PR check refuses them (`ai-agents.md` 10.10).

## 5. Claude Code in IDEs

5.1 Claude Code runs in the terminal and inside the IDEs Polinom.io uses: Xcode (iOS), Android Studio (Android), Visual Studio Code and Antigravity (web, Node, Flutter). The rules of this file, the data rules and each repo's AGENTS.md apply the same in every one.

5.2 Use only the official integration for each IDE (Anthropic's extension or plugin, or the IDE vendor's built-in Claude support), signed in with the approved company account (`data-and-security.md` 3.26); the IDE's own GitHub account (for example Xcode Settings → Accounts) is the developer's account, never an org-admin account, with a token that has an expiry and only the scopes it needs (no `admin:public_key` once the SSH key is uploaded); installing or updating one follows the dependency rule (registry, maintainer, install scripts, look-alike names).

5.3 An IDE session shares the open files, selection and diagnostics with Claude: close files holding data above the level the account allows before asking, and never open `.env*` or key files in an IDE with Claude attached.

5.4 Open the repo root (or its worktree) as the IDE project, so the same AGENTS.md, `.ai/` rules and `.claude/settings.json` load as in the terminal. One IDE window per worktree, as with terminal sessions.

5.5 Antigravity also runs its own Gemini agents: keep Claude Code and the Antigravity agent off the same worktree at the same time, and follow AG-01 to AG-08 for the Antigravity side.

5.6 Turn off any "share analytics or usage data with Anthropic" option in an IDE integration unless the owner decides otherwise for a stated reason (data minimisation); turn it back off after.

5.7 The model rule (`ai-delegation.md` 2.3–2.5) applies in IDEs: Sonnet is the default; switch to Opus for a planning, architecture or security-review task and back after. Never set Opus as an IDE's default model.

## 6. Tracking work

6.1 One issue per deliverable, small enough to close with one or a few PRs. The PR that finishes it says `Closes #N`.

6.2 Group related issues as sub-issues of a short parent issue. The parent body holds only the goal and the decision link; progress is its sub-issue list, which GitHub keeps current.

6.3 Never rewrite an issue body to report progress. Post a comment instead (date, what changed, links), so the history stays visible and parallel sessions don't overwrite each other.

6.4 Work in another repo gets its own issue there, linked as a sub-issue. Public repos never link back to a private repo's issues; the private issue links to the public work.

6.5 Every open issue has exactly one assignee: the person who answers for its result, even when an agent does the work. Set it when creating the issue (`gh issue create --assignee @me` assigns the person whose account the agent uses), or name someone else when they agreed to take it. Never assign the shared admin account. A parent issue has its own assignee. If you find an open issue without one, ask the user who takes it; don't guess.

6.6 Updating the issue is part of the work, not a step for later. Whoever does the work, person or agent, does this in the same session:

6.6.1 Start: check that the issue exists, is open and has an assignee. If it is assigned to someone else, ask before starting. If there is no issue for a deliverable, propose one first; a fix that fits in one small PR needs none.

6.6.2 PR: the body says `Closes #N` when the PR finishes the issue and `Refs #N` when it doesn't (public repos follow 6.4).

6.6.3 Merge, block or end of session with work left: post a comment (6.3) with what changed, what is left and who acts next. For a block, also follow 13.10.

6.6.4 End: close the issue only when its deliverable is done, with a link to the result. If the work changes hands, change the assignee and say so in a comment.

## 7. Commit signing

7.1 Every commit is signed, on every branch: `main` in every `polinom-io` repo rejects PRs with unsigned commits.

7.2 One-time laptop setup: on GitHub turn on "Keep my email addresses private" and "Block command line pushes that expose my email" (https://github.com/settings/emails), then use your GitHub noreply address (`<id>+<login>@users.noreply.github.com`, shown on that page) for both `git config --global user.email` and the signing key's identity. Generate the key with `gpg --full-generate-key` (ed25519). Then turn on vigilant mode and run the commands below, which never print the key or take the passphrase as an argument.

7.2.1 Point git at the key without copying its ID: `git config --global user.signingkey "$(gpg --list-secret-keys --with-colons "$(git config user.email)" | awk -F: '/^sec/{print $5; exit}')"`, then `git config --global commit.gpgsign true` and `git config --global tag.gpgsign true`.

7.2.2 Copy the public key to the clipboard without showing it: `gpg --armor --export "$(git config user.signingkey)" | pbcopy` (macOS; `wl-copy` or `xclip -selection clipboard` on Linux), and paste it at https://github.com/settings/keys.

7.2.3 The passphrase is typed only into gpg's pinentry prompt (on macOS, `pinentry-mac` can keep it in the Keychain). Never pass it with `--passphrase`, a file, an environment variable or a script.

7.3 The key's email must match `git config user.email`, or commits show as Unverified. Never put a company or personal address in a commit, tag or signing key: they become public in public repos and in `https://github.com/<login>.gpg`.

7.3.1 A key that already has a company address: add the noreply as a new UID (`gpg --edit-key <KEY_ID>` → `adduid`), revoke the old UID, and upload the key again.

7.4 Agents never sign with someone else's key or disable signing (`--no-gpg-sign`, `commit.gpgsign=false`). If signing fails, stop and ask.

7.5 If a PR is blocked by unsigned commits, recreate them as signed commits on a new branch; don't force-push without asking.

7.6 Private keys stay on the laptop or a hardware key, never in a repo, secret store or prompt. Lost or leaked key: revoke it on GitHub and generate a new one.

7.7 Code is committed, pushed and proposed in PRs only with the developer's own GitHub account, never with an org-admin or shared admin account, even when that account is logged in. Before committing, check `gh api user --jq .login` and `git config user.email`; if either is the admin account, stop and ask. The admin account only reviews, approves and merges PRs opened by someone else, and administers: it never opens a PR, never uses "Update branch" (which commits as that account) and never merges a PR it opened.

7.8 Daily `gh` tokens never carry the `workflow` scope, and agent tokens never get it or ask for it. `gh auth login` adds it by default: run `gh auth refresh -h github.com --remove-scopes workflow` right after. A push that changes `.github/workflows/` is made by the developer's own account: `gh auth refresh -h github.com -s workflow`, push, then remove the scope at once. Agents stop and ask the developer for that push.

## 8. Releases

8.1 Every repo releases with release-please, by calling the shared `release-please.yml` of px-workflows-public (pinned by full commit SHA; the action's version is set there, never in the caller), using `release-please-config.json` and `.release-please-manifest.json`, with `include-component-in-tag: false` so tags are `vX.Y.Z`. It keeps a release PR open with the version bump and CHANGELOG; merging it tags, creates the GitHub release and triggers publishing. Only `feat`, `fix`, `perf`, `revert` and breaking changes produce a release; `docs`, `chore`, `ci` and the rest don't. New repos start with `"initial-version": "0.1.0"` and `"bump-minor-pre-major": true` in `release-please-config.json`; without them the first release, or the first `feat!:` on 0.x, is 1.0.0. Going to 1.0.0 is a deliberate `Release-As: 1.0.0` commit.

8.2 Never bump versions, edit `CHANGELOG.md`, push tags or create GitHub releases by hand. To force a version, put `Release-As: x.y.z` in a commit body.

8.3 Template repos release like any other repo, but keep their own version apart, so new repos start clean. Their root files never change: manifest `{}`, `version.txt` at `0.0.0`, no `CHANGELOG.md`. The template's version lives in `.template-release/` (`config.json`, `manifest.json`, `version.txt`), with `"version-file": ".template-release/version.txt"` and `"skip-changelog": true`: the notes are in its GitHub releases. Its `release.yml` passes `config-file` and `manifest-file` to the shared workflow, choosing the `.template-release/` files when `github.event.repository.is_template` is true and the root files when not. A repo created from the template therefore uses its root files from the first run; it deletes `.template-release/`, which has no effect there.

8.4 release-please authenticates with the org's GitHub App installation token (`actions/create-github-app-token`), never `GITHUB_TOKEN` or a personal token. Its `release-please--**` branches are the only ones it may force-push; never force-push them by hand.

8.5 Agents never approve workflow runs or re-run a workflow to get past an approval gate: ask a human with write access.

8.6 Publish jobs run in the release-please workflow, gated on its `release_created` output: tags and releases made with `GITHUB_TOKEN` don't trigger other workflows.

8.7 Packages: publish to **GitHub Packages** under the `@polinom-io` scope (`https://npm.pkg.github.com`), from GitHub Actions only, never from a laptop. Never publish to npmjs.org, and never create new `@polinom.io` packages.

8.8 Consumers map the scope once in `~/.npmrc`: `@polinom-io:registry=https://npm.pkg.github.com` plus `//npm.pkg.github.com/:_authToken=${NPM_TOKEN}`, with `NPM_TOKEN` exported from `gh auth token` after `gh auth refresh -s read:packages`. The org refuses classic personal access tokens (403); don't create one. CI uses `GITHUB_TOKEN` with `packages: read`. Never commit the token.

8.9 Legacy: `@polinom.io/*` on npmjs.org is frozen. When one of those packages next changes, republish it as `@polinom-io/<name>` on GitHub Packages and `npm deprecate` the old one.

8.10 Withdrawn (2026-12-27): the org's `.github` repo releases like any other repo (8.3).

8.11 Exception to 8.1: a repo that deploys only on a release (8.6) may make `build` commits produce a patch release, so dependency and build-tooling changes reach production without waiting for an unrelated `feat` or `fix`. List `build` as a visible section in `changelog-sections` of `release-please-config.json` (`{ "type": "build", "section": "Build and Dependencies" }`) and keep the other non-releasing types `"hidden": true`. Other repos keep 8.1; there, a dependency change that must ship is a `fix(deps):`.

## 9. CI/CD

9.1 GitHub Actions only. Secrets in org/repo secrets, never in workflow files.

9.2 Workflows that commit or open PRs use `GITHUB_TOKEN` or a GitHub App token with signed commits (e.g. `sign-commits: true` in `peter-evans/create-pull-request`), never a personal access token: commits made with a personal token are unsigned and get blocked.

9.3 Cloud deploys use OIDC (`id-token: write`), not long-lived keys.

9.4 Reusable workflow first: before adding any workflow to a repo, decide whether it belongs in the org's shared workflow repos. If a shared workflow covers the job, call it pinned by full commit SHA with a `# vX.Y.Z` comment instead of copying it. If the job is generic (stack CI, release, audits, security scans) and none covers it yet, create it there first, then call it; never copy it into the repo "for now". A workflow that stays local says why in its PR (repo-specific logic). Pass each secret explicitly, never `secrets: inherit`.

9.5 Security scans: every repo calls the org's shared `security.yml` on pull requests, on push to `main` and on the org cadence, `cron: "0 6 * * 1"` (weekly, Monday 06:00 UTC). Don't pick another schedule.

9.6 Required checks: an org ruleset requires `security / scan`, `pr-standard / check` and `ci / gate` on the default branch of every repo; there are no exemptions. Exceptions (a gate with no stack CI yet) are listed in px-infra with an issue and an expiry date.

9.7 `ci / gate`: every repo's CI ends with a job `ci` that calls the shared `gate.yml` with `needs` on all its quality jobs, `if: always()`, `permissions: contents: read` and `results: ${{ toJSON(needs) }}`; the calling workflow has no `paths` filter. The gate fails on a failed or cancelled job, a skipped job not listed in `allow-skipped`, or an `allow-skipped` entry that is not in `needs`. Use `allow-skipped` only for deliberate skips (ci-node on draft PRs); the shared workflows' README "CI gate" section is the reference. What the gate covers is the repo's choice (lint, typecheck, test, build, `gitignore / check` where there is a `.gitignore`); when a job is added or renamed, add it to the gate's `needs` in the same PR.

9.8 Repo standard: every repo has the elements defined in `polinom-io/.github` and the repo templates (README, CODEOWNERS, SECURITY, PR template, `.gitignore`, and the security, pr-standard and gate callers). The templates and onboarding set them up; a px-infra check verifies every repo against the same list.

9.9 Local pre-push hook: every repo keeps a `pre-push` hook in `.githooks/`, enabled with `git config core.hooksPath .githooks` by the repo's setup step, that runs the repo's single lint entry point (`scripts/lint.sh` or the stack's lint target), the same one CI calls, with tool versions pinned to CI's (changed files when the tool supports it, under about 30 seconds; no tests or builds). It saves runner time and never replaces a required check: CI stays the gate, and `--no-verify` is only for a push the owner asks for.

9.10 Jobs that run the repo's scripts pin the runner image (for example `ubuntu-26.04`) or use `ubuntu-slim` under 9.10.3 and 9.10.5, never `ubuntu-latest`, which moves silently to a new bash and shellcheck; the repo states in its README which runner runs its scripts.

9.10.1 Review the pinned runner image every 6 months, as part of the quarterly roadmap review (13.6), and on any GitHub deprecation notice. Move to a new LTS image 2 to 4 months after it is generally available, with CI as the test. Keep the image name in the shared reusable workflows where possible, so the change lands there first and callers only bump the workflow version.

9.10.2 `ubuntu-slim` costs a third per minute, but it is a container on a shared VM, its Ubuntu version can't be pinned and a job ends at 15 minutes. Choose by what the job can reach:

9.10.3 Use it for short jobs, the repo's scripts included, when the job has no secret and only read permissions, pins the version of every tool its result depends on, and prints those versions in the log. If a job takes so much longer there that it costs the same, keep the pinned image.

9.10.4 A job with a secret, a key, a cloud credential or a write permission (`id-token: write` included) uses the pinned image of 9.10, a VM of its own: sync, deploy, signing, Terraform with credentials.

9.10.5 Exception to 9.10.4: a job whose every step is an action pinned by full commit SHA, with no `run:` step and no repo script, may use `ubuntu-slim` even with a key, such as the shared release-please workflow. Its code is fixed by the SHA, so the image matters little.

9.11 CI cost: GitHub bills private-repo minutes per job, each rounded up to the minute, with Windows at 2× and macOS at 10×; public repos run free but share the org's concurrent-job limit. Every new or changed workflow follows 9.11.N. The shared workflows apply these rules first, so callers inherit them by bumping the pinned version.

9.11.1 Concurrency: every workflow triggered by `pull_request` sets `concurrency.group: ${{ github.workflow }}-${{ github.event.pull_request.number || github.run_id }}` and cancels in progress only for `pull_request` with action `synchronize`, so a new commit cancels the PR's outdated run. Cancelling on any PR event leaves bot PRs with cancelled required checks. Release, deploy and push-to-`main` runs never cancel in progress.

9.11.2 Timeouts: every job sets `timeout-minutes`, about 2 to 3 times its usual duration; GitHub's default of 360 minutes lets a stuck job burn 6 hours. Shared workflows expose it as a `timeout-minutes` input with a default (3 for light checks, 10 for security, publish and Node CI, 15 for Flutter CI, 20 for Swift CI on macOS); callers set the input, never a job-level value of their own.

9.11.3 Bundling: short checks that need the same runner and permissions run as steps of one job, not as separate jobs, because each job pays its own setup and a rounded-up minute. Split a job only when the parallel time saved, a different runner or a different permission set justifies it.

9.11.4 Triggers: `pull_request` for PRs and `push` only on `main`, never both on feature branches, which runs everything twice. The only schedule is the security cron in 9.5. Heavy jobs skip draft PRs, and their workflow lists `ready_for_review` among its triggers.

9.11.5 Caching: use the cache built into the setup actions (`setup-node` with `cache: pnpm`, `setup-uv` with `enable-cache`, the Flutter/fvm cache) instead of reinstalling on each run. Never add a separate cache action without the dependency review.

9.11.6 Checkout and artifacts: `actions/checkout` keeps `fetch-depth: 1` unless the job needs history (secret scanning, release-please). Uploaded artifacts set `retention-days` (7 for PR builds) instead of the 90-day default.

9.11.7 Expensive runners: macOS and Windows jobs (iOS builds, signing) don't run on every PR; they run on release, on `main` or with a label the owner sets. PRs run Linux checks only.

9.11.8 Tree reuse: on push to `main`, a CI job longer than about 2 minutes skips its quality checks when the same tree already passed in the merged PR (the shared workflows' `tree-tested`). Security, release and deploy jobs, and jobs that run only on `main`, always run.

## 10. Human setup steps

10.1 When you ask a human to create a secret, token, key, account setting or cloud resource, ship a setup script in the repo that owns it, plus a README section, not bare console steps.

10.2 The script does everything the API allows. For each manual part it prints the exact console steps, the direct URL and the permission to set on each field.

10.3 The script reads secrets with hidden input (`read -s`) and passes them on stdin (e.g. `gh secret set NAME` reading stdin), never as arguments, files or output.

10.4 Exception: a one-off manual step the API can't do (a UI toggle) needs no script; give its direct URL and note it in the README.

10.5 A command you give a human must work where they will run it. Before giving one that depends on a file, script or branch, check it exists in that checkout (default: the main checkout after merge) with `git ls-files` or `git branch --contains`. If it exists only in a worktree or an unmerged branch, give the worktree's absolute path or say "after merge of PR #N" and give the command then. Always say which folder it runs from.

## 11. Tech stacks

11.1 Every repo declares its stacks as GitHub topics (`stack-<name>`); the sync copies only those stack files into `.ai/engineering/tech-stacks/`. Read the ones present before working in a repo, starting with `tech-stacks.md`.

## 12. Code style

12.1 Moved to `coding-standards.md` section 6.

12.2 Tests and fixtures use synthetic data only (`global.md` rule 2.3).

## 13. Roadmap

13.1 Every repo has a `ROADMAP.md` at its root with its planned initiatives, pilots and ideas. Org-wide or cross-repo items go in the `ROADMAP.md` of the shared AI context repository.

13.2 Item format: `## N. Title`, then a line `Status: <status>. Tracking: [#<issue>](<url>).`, adding only the fields that apply: `Priority:` (high, medium, low), `Owner:` (a role), `Depends on:` (items or issues), `Delegated to:` (repo and item), `Source:` (link and read date). Then numbered `N.k` and `N.k.j` steps: scope, steps, guardrails, decision point. Items are only added at the end and never renumbered (global rule 2.8).

13.3 Status is one of: `idea` (nobody has decided to do it), `planned` (the owner decided; no work done), `active` (work under way), `on-hold` (started, but nobody works on it now: give the date, what is done and what it waits for, such as a decision, a date or a free slot under 13.12.2), `done` (date and link to the result), `dropped` (date and reason). Update it when the item starts, stops, ends or is dropped. An old `proposed` reads as `planned` if the owner decided it and as `idea` if not; correct it when you next edit the item. The list is closed: a status is added, renamed or removed only by a PR to the shared AI context repository that changes this rule, its check script and the labels together, never by creating a label or writing a new word in a `ROADMAP.md`.

13.4 Capture: when the user voices a new request or idea that is not done in the current task, ask in one line whether to add it to the roadmap. Add it only on a yes, as an `idea` item with one line of scope, in the current PR or in a `docs: add roadmap item` PR. No answer means it is not recorded.

13.5 `planned`, `active` and `on-hold` need a tracking issue, and only the owner moves an `idea` to `planned`. Never use `planned` when part of the work is done: that is `active` or `on-hold`. Detailed progress lives in the issue; the roadmap holds the plan and the decision points.

13.6 Quarterly review: the repo owner reviews every `idea`, `planned` and `on-hold` item each quarter and moves it on, or to `dropped` with a reason. Record the review as a dated comment on the repo's tracking issue.

13.7 File layout, in this order: `# <repo> roadmap`; one line on what the file plans; the contents list (`documentation.md` 2.1 and 2.2); `## 0. About this roadmap` with 0.1 scope, 0.2 the status table, 0.3 external dependencies (item, repo, what it waits for) and 0.4 delegation; then the items from `## 1.` on. Section 0 is only for the roadmap itself, so items keep their numbers.

13.8 Delegation: an item belongs to the roadmap of the repo where the work lands, and its status is kept only there; the item that hands it over says `Delegated to:`. Work across several repos keeps one parent item in the shared AI context repository, with the decision point. A public repo never names a private one: record that dependency only on the private side.

13.9 Roadmap and labels must match. The tracking issue of a `planned`, `active` or `on-hold` item is open with the labels `roadmap` and `status: <status>`; `done` closes it as completed and `dropped` as not planned; an `idea` has no `status:` label. A PR that changes a status changes the label in the same session and is not ready to merge until both match: run the shared AI context repository's `scripts/check-roadmap-labels.py` from the repo root and put its result in the test plan. When they differ, `ROADMAP.md` wins. The organization's roadmap Project shows these issues with one view per label; never edit its Status field.

13.10 Blocked is not a status. When we want to go on with a `planned` or `active` item but someone must act first, keep its status, add the label `blocked` to its tracking issue and add a line of its own below the status line: `Blocked by: <action>, <who>, <YYYY-MM-DD>.`, with a role as who and the day it got blocked as the date. Remove both when the action is done. The check of 13.9 fails when only one of them is there. An issue outside the roadmap can carry the label too, with the same line in a comment; no check covers that one. If nobody works on it now, the item is `on-hold` and never `blocked`. Waiting for a date or for work already under way is a dependency (section 0.3 of the roadmap), not a block.

13.11 Repos that use AI-DLC keep its files as the source of truth, and the roadmap connects to them at one point, the intent:

13.11.1 Each intent has one issue, labelled `aidlc-intent`, created by the repo's AI-DLC issue sync, never by hand. The sync gives it an assignee when it creates it (6.5). When the intent is done the sync only says so in a comment; a person closes the issue with the PR that moves the roadmap item to `done` (13.9). The issues of its stages, approvals, units and bolts are its sub-issues.

13.11.2 The roadmap item's `Tracking:` names the intent issue, and only that issue carries `roadmap`, `priority:` and `status:`. The other synced issues inherit from it: never label them by hand, and never use one as the tracking issue.

13.11.3 The sync never removes a label and never sets `roadmap`, `priority:`, `status:` or `blocked`: people change them as 13.9 and 13.10 say. Progress comments go on the intent issue.

13.11.4 When an AI-DLC flow and a rule of this section conflict, stop and propose the change to the rule or to the sync. Don't work around it with extra issues or labels.

13.12 Priority and focus. Every open issue without a parent, in the roadmap or not, has one `priority:` label (`high`, `medium` or `low`) and one `status:` label; the tracking issue of an `idea` has only the priority. A sub-issue takes both from its parent unless it has its own. A permanent tracker, which only collects unrelated follow-ups, has neither, and its sub-issues have their own.

13.12.1 At most 5 open issues in the organization have `priority: high`. To raise one, lower another.

13.12.2 At most 5 are `status: active`. Two kinds don't count: issues with `blocked`, and AI-DLC intents (13.11), at most one active per repo. A started issue without a slot is `on-hold`, waiting for a free slot. Worktrees have their own limit (4.6): they count PRs in progress, not initiatives.

13.12.3 Choose the next task in this order: what is `active` and not `blocked`, then the oldest `high` that is not `blocked`. Before making an issue `active`, count the ones that are; if there is no slot, ask the user which one stops.

13.12.4 Weekly review: a `high` issue with no progress comment in 14 days is taken, lowered or closed.
