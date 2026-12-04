<!-- Polinom.io shared AI context v1.40.0. Managed centrally; don't edit it here. -->

# Engineering standards

## Repository Structure

1. Every repository should always contain the following files: 

   1.1 README.md

   1.2 .gitignore

   1.3 CODEOWNERS

   1.4 .ai folder with

   1.4.1 project-overview.md (repo-owned, not synced: what the product does, users, architecture)

   1.4.2 business-rules.md (repo-owned, not synced: domain rules the code must keep)
2. Community health files (`SECURITY.md`, `CODE_OF_CONDUCT.md`, `CONTRIBUTING.md`, issue and PR templates) come from the org `.github` repo, which GitHub applies to every repo without its own. Templates don't copy them; a repo adds its own only when it needs a different policy.

3. `.gitignore` = the template's generic part + one block per declared `stack-*` topic, pasted from the template's `gitignore/<stack>.gitignore` above the secrets block, which stays last. No `!` lines, except in the secrets block a re-include ending in `.example`, placed right after the pattern it overrides (`.env.*` then `!.env.example`; `*.tfvars` then `!*.tfvars.example`). Never one `!*.example` at the end: patterns added later would win. Existing repos add their block when next touched.

4. Load `.ai/` context lazily. CLAUDE.md @-imports only `.ai/global.md`, `.ai/engineering/engineering.md` (commit, signing and branch rules apply to almost every session) and, in private repos, `.ai/data-and-security.md`. AGENTS.md lists the other `.ai/` files, each with a "read when" trigger, and you read a file when its trigger applies:

   4.1 `project-overview.md`: before planning, scoping or explaining work in this repo.

   4.2 `business-rules.md`: before changing domain logic, data models or validations.

   4.3 `engineering/security-rules.md` (private repos): before touching auth, secrets, dependencies, CI permissions or personal data.

   4.4 `engineering/tech-stacks/tech-stacks.md`, then the stack files present: before writing or reviewing code.

   4.5 `engineering/ux-ui.md`: before designing or changing screens, flows, UI copy, accessibility or analytics events.

   4.6 `engineering/authentication.md`: before building sign-in, account recovery, passwords, sessions or admin access.

   4.7 `engineering/ai-delegation.md` (private repos): before choosing a model, spawning subagents or handing work to another model or harness.

   4.8 `engineering/testing-guidelines.md` (private repos): before writing tests or a PR test plan.

   4.9 `engineering/cloud-providers/aws.md` (private repos): before AWS work.

   4.10 `glossary.md`: before translating or writing Spanish and English text with legal, tax or product terms.

   4.11 `brand-internal.md` (private repos): before customer-facing text or documents.

   4.12 `company-internal.md` (private repos): before invoices, contracts or account questions.

   4.13 `company-public.md` (public repos): before describing Polinom.io publicly.

## Commits and PRs

1. Conventional Commits 1.0.0: `<type>(<scope>)!: <subject>`; subject imperative, lowercase, no period, ≤ 72 chars, English.
2. Types: feat, fix, perf, refactor, docs, test, build, ci, chore, style, revert. `!` or `BREAKING CHANGE:` = major.
3. Squash-merge only. The PR title must be a valid conventional commit; branch commits are free-form.
4. One logical change per PR. If the title needs "and", split it.
5. The PR body follows the org pull request template: `## Summary`, `## Test plan` (never empty; say what was not tested), `## Checklist` with every item, and `## After merge` when someone must act manually, then `Refs #N` / `Closes #N` when an issue tracks the work. Tick a checklist item only when true and link its evidence when one exists (CI run, scan, screenshot); mark one that doesn't apply "n/a" with a reason. `gh pr create --body` skips the template: fetch it first (`gh api repos/polinom-io/.github/contents/.github/pull_request_template.md`) and copy its sections and checklist items word for word; the pr-standard check matches the exact item text. Write the body to a file and pass `--body-file` (gh api: `-F body=@<file>`); on laptops set up with the shared Polinom.io AI context, a Claude Code hook runs the pr-standard checks first and blocks a non-compliant title or body. Where that hook is not installed (cloud sessions, other agents), run the same checks yourself before creating or editing the PR: `title_problems()` and `body_problems()` from the shared context's `scripts/hooks/check-pr-standard.py` must both return nothing. Bots (release-please, context sync, Dependabot) are exempt.
6. Build every link in a PR, issue or message from `git remote -v`, `gh` output or verified IDs, never from names seen in the chat.

## Branches

1. `main` is the only long-lived branch. Never create `develop`, `qa`, `staging` or `release` branches, or merge one branch into another to promote changes.
2. Work branches are short-lived (days, not weeks), named `<type>/<slug>` with a Conventional Commits type, and deleted on merge. The org blocks branch names with other prefixes.
3. Releases are release-please tags cut from `main`; environments deploy from `main` through GitHub environments, never from a branch per environment.
4. Repos allow squash merge only (merge commits and rebase merges off), with the PR title as the squash commit title.

## Parallel agent sessions

1. One agent session per working folder. A second session on the same repo runs in its own git worktree (Claude Code: `claude --worktree <slug>`, created under `.claude/worktrees/`, which must be gitignored). Never a second clone, and never switch branches in a folder another session is using.
2. A branch is checked out in one worktree at a time (git enforces it). Before pushing, rename the worktree branch to `<type>/<slug>` (`git branch -m`): the org blocks other prefixes, including Claude Code's default `worktree-<name>`.
3. Disk: worktrees share the repo's object store, so each costs only its checkout plus dependencies. Install with pnpm (shared store, hard links) and fvm's shared SDK cache; never copy `node_modules` or build output between worktrees.
4. Never list secrets in `.worktreeinclude`; set up each worktree's environment the same way as the main checkout.
5. Start each session in the root folder of the repo the work belongs to (a worktree of it under `.claude/worktrees/` counts; in a monorepo, the root, not a subfolder), so that repo's AGENTS.md, `.ai/` rules and settings load. Read-only queries across repos are fine from any session; to change another repo, hand off a prompt to a session in that repo, or for a one-line mechanical change use a worktree of it after reading its AGENTS.md. Org-wide work runs from the infrastructure repo.
6. Remove a worktree when its PR merges (`git worktree remove <path>`, then `git worktree prune`); keep at most 3 per repo.
7. Clean up only what this session created: list the branches and worktrees you will delete by name first. Any other ref belongs to another session: report it and ask; never run `git branch -D` or `git worktree remove` on it.
8. Before every commit or push, check where you are (`pwd`, `git branch --show-current`) and pass explicit paths (`git -C <path>`). A session's working directory may not be the checkout you think, and `git add -A` there commits other sessions' files.

## Claude Code in IDEs

1. Claude Code runs in the terminal and inside the IDEs Polinom.io uses: Xcode (iOS), Android Studio (Android), Visual Studio Code and Antigravity (web, Node, Flutter). The rules of this file, the data rules and each repo's AGENTS.md apply the same in every one.
2. Use only the official integration for each IDE (Anthropic's extension or plugin, or the IDE vendor's built-in Claude support), signed in with the approved company account (global rule 9); the IDE's own GitHub account (for example Xcode Settings → Accounts) is the developer's account, never an org-admin account, with a token that has an expiry and only the scopes it needs (no `admin:public_key` once the SSH key is uploaded); installing or updating one follows the dependency rule (registry, maintainer, install scripts, look-alike names).
3. An IDE session shares the open files, selection and diagnostics with Claude: close files holding data above the level the account allows before asking, and never open `.env*` or key files in an IDE with Claude attached.
4. Open the repo root (or its worktree) as the IDE project, so the same AGENTS.md, `.ai/` rules and `.claude/settings.json` load as in the terminal. One IDE window per worktree, as with terminal sessions.
5. Antigravity also runs its own Gemini agents: keep Claude Code and the Antigravity agent off the same worktree at the same time, and follow AG-01 to AG-08 for the Antigravity side.
6. Turn off any "share analytics or usage data with Anthropic" option in an IDE integration unless the owner decides otherwise for a stated reason (data minimisation); turn it back off after.
7. The model rule (global rule 10) applies in IDEs: Sonnet is the default; switch to Opus for a planning, architecture or security-review task and back after. Never set Opus as an IDE's default model.

## Tracking work

1. One issue per deliverable, small enough to close with one or a few PRs. The PR that finishes it says `Closes #N`.
2. Group related issues as sub-issues of a short parent issue. The parent body holds only the goal and the decision link; progress is its sub-issue list, which GitHub keeps current.
3. Never rewrite an issue body to report progress. Post a comment instead (date, what changed, links), so the history stays visible and parallel sessions don't overwrite each other.
4. Work in another repo gets its own issue there, linked as a sub-issue. Public repos never link back to a private repo's issues; the private issue links to the public work.

## Commit signing

1. Every commit is signed, on every branch: `main` in every `polinom-io` repo rejects PRs with unsigned commits.
2. One-time laptop setup: on GitHub turn on "Keep my email addresses private" and "Block command line pushes that expose my email" (https://github.com/settings/emails), then use your GitHub noreply address (`<id>+<login>@users.noreply.github.com`, shown on that page) for both `git config --global user.email` and the signing key's identity. Generate the key with `gpg --full-generate-key` (ed25519). Then turn on vigilant mode and run the commands below, which never print the key or take the passphrase as an argument.

   2.1 Point git at the key without copying its ID: `git config --global user.signingkey "$(gpg --list-secret-keys --with-colons "$(git config user.email)" | awk -F: '/^sec/{print $5; exit}')"`, then `git config --global commit.gpgsign true` and `git config --global tag.gpgsign true`.

   2.2 Copy the public key to the clipboard without showing it: `gpg --armor --export "$(git config user.signingkey)" | pbcopy` (macOS; `wl-copy` or `xclip -selection clipboard` on Linux), and paste it at https://github.com/settings/keys.

   2.3 The passphrase is typed only into gpg's pinentry prompt (on macOS, `pinentry-mac` can keep it in the Keychain). Never pass it with `--passphrase`, a file, an environment variable or a script.
3. The key's email must match `git config user.email`, or commits show as Unverified. Never put a company or personal address in a commit, tag or signing key: they become public in public repos and in `https://github.com/<login>.gpg`.

   3.1 A key that already has a company address: add the noreply as a new UID (`gpg --edit-key <KEY_ID>` → `adduid`), revoke the old UID, and upload the key again.

4. Agents never sign with someone else's key or disable signing (`--no-gpg-sign`, `commit.gpgsign=false`). If signing fails, stop and ask.
5. If a PR is blocked by unsigned commits, recreate them as signed commits on a new branch; don't force-push without asking.
6. Private keys stay on the laptop or a hardware key, never in a repo, secret store or prompt. Lost or leaked key: revoke it on GitHub and generate a new one.
7. Code is committed, pushed and proposed in PRs only with the developer's own GitHub account, never with an org-admin or shared admin account, even when that account is logged in. Before committing, check `gh api user --jq .login` and `git config user.email`; if either is the admin account, stop and ask. The admin account only reviews, approves and merges PRs opened by someone else, and administers: it never opens a PR, never uses "Update branch" (which commits as that account) and never merges a PR it opened.
8. Daily `gh` tokens never carry the `workflow` scope, and agent tokens never get it or ask for it. `gh auth login` adds it by default: run `gh auth refresh -h github.com --remove-scopes workflow` right after. A push that changes `.github/workflows/` is made by the developer's own account: `gh auth refresh -h github.com -s workflow`, push, then remove the scope at once. Agents stop and ask the developer for that push.

## Releases

1. Every repo releases with release-please (`googleapis/release-please-action@v4`) using `release-please-config.json` and `.release-please-manifest.json`, with `include-component-in-tag: false` so tags are `vX.Y.Z`. It keeps a release PR open with the version bump and CHANGELOG; merging it tags, creates the GitHub release and triggers publishing. Only `feat`, `fix`, `perf`, `revert` and breaking changes produce a release; `docs`, `chore`, `ci` and the rest don't. New repos start with `"initial-version": "0.1.0"` and `"bump-minor-pre-major": true` in `release-please-config.json`; without them the first release, or the first `feat!:` on 0.x, is 1.0.0. Going to 1.0.0 is a deliberate `Release-As: 1.0.0` commit.
2. Never bump versions, edit `CHANGELOG.md`, push tags or create GitHub releases by hand. To force a version, put `Release-As: x.y.z` in a commit body.
3. Template repos never release: their release-please job carries `if: ${{ !github.event.repository.is_template }}`, and they keep an empty manifest (`{}`), `version.txt` at `0.0.0` and no `CHANGELOG.md`, so new repos start clean.
4. release-please authenticates with the org's GitHub App installation token (`actions/create-github-app-token`), never `GITHUB_TOKEN` or a personal token. Its `release-please--**` branches are the only ones it may force-push; never force-push them by hand.
5. Agents never approve workflow runs or re-run a workflow to get past an approval gate: ask a human with write access.
6. Publish jobs run in the release-please workflow, gated on its `release_created` output: tags and releases made with `GITHUB_TOKEN` don't trigger other workflows.
7. Packages: publish to **GitHub Packages** under the `@polinom-io` scope (`https://npm.pkg.github.com`), from GitHub Actions only, never from a laptop. Never publish to npmjs.org, and never create new `@polinom.io` packages.
8. Consumers map the scope once in `~/.npmrc`: `@polinom-io:registry=https://npm.pkg.github.com` plus `//npm.pkg.github.com/:_authToken=${NPM_TOKEN}`, with `NPM_TOKEN` exported from `gh auth token` after `gh auth refresh -s read:packages`. The org refuses classic personal access tokens (403); don't create one. CI uses `GITHUB_TOKEN` with `packages: read`. Never commit the token.
9. Legacy: `@polinom.io/*` on npmjs.org is frozen. When one of those packages next changes, republish it as `@polinom-io/<name>` on GitHub Packages and `npm deprecate` the old one.

## CI/CD
1. GitHub Actions only. Secrets in org/repo secrets, never in workflow files.
2. Workflows that commit or open PRs use `GITHUB_TOKEN` or a GitHub App token with signed commits (e.g. `sign-commits: true` in `peter-evans/create-pull-request`), never a personal access token: commits made with a personal token are unsigned and get blocked.
3. Cloud deploys use OIDC (`id-token: write`), not long-lived keys.
4. Reusable workflow first: before adding any workflow to a repo, decide whether it belongs in the org's shared workflow repos. If a shared workflow covers the job, call it pinned by full commit SHA with a `# vX.Y.Z` comment instead of copying it. If the job is generic (stack CI, release, audits, security scans) and none covers it yet, create it there first, then call it; never copy it into the repo "for now". A workflow that stays local says why in its PR (repo-specific logic). Pass each secret explicitly, never `secrets: inherit`.
5. Security scans: every repo calls the org's shared `security.yml` on pull requests, on push to `main` and on the org cadence, `cron: "0 6 * * 1"` (weekly, Monday 06:00 UTC). Don't pick another schedule.

## Human setup steps
1. When you ask a human to create a secret, token, key, account setting or cloud resource, ship a setup script in the repo that owns it, plus a README section, not bare console steps.
2. The script does everything the API allows. For each manual part it prints the exact console steps, the direct URL and the permission to set on each field.
3. The script reads secrets with hidden input (`read -s`) and passes them on stdin (e.g. `gh secret set NAME` reading stdin), never as arguments, files or output.
4. Exception: a one-off manual step the API can't do (a UI toggle) needs no script; give its direct URL and note it in the README.

## Tech stacks

1. Every repo declares its stacks as GitHub topics (`stack-<name>`); the sync copies only those stack files into `.ai/engineering/tech-stacks/`. Read the ones present before working in a repo, starting with `tech-stacks.md`.

## Code style
1. Lint/format with Biome using the shared `@polinom-io/biome-config`; don't restate its rules. Never add ESLint or Prettier, or the archived `@polinom.io/eslint-config` and `@polinom.io/prettier-config`.
2. Tests and fixtures use synthetic data only.
