# px-workflows-public

Public, generic reusable GitHub Actions workflows (`workflow_call`) for Polinom.io repos.

## Shared context
Polinom.io rules are synced into `.ai/` and edited centrally, not here. Load them lazily:
1. `.ai/global.md`: always loaded; read it first if your harness has not.
2. `.ai/engineering/development-workflow.md`: always loaded; read it first if your harness has not.
3. `.ai/engineering/tech-stacks/tech-stacks.md`, then the stack files present in that folder: before writing or reviewing code.
4. `.ai/engineering/ux-ui.md`: before designing or changing screens, flows, UI copy, accessibility or analytics events.
5. `.ai/company-public.md`: before describing Polinom.io publicly.

## Architecture
- `.github/workflows/ci-node.yml`: pnpm install, typecheck, lint, test, build, `pnpm audit`; skips drafts and, with `paths`, PRs that change nothing relevant (cost pattern for future CI on expensive runners); `ci-node-check.yml` tests those decisions.
- `.github/workflows/ci-swift.yml`: iOS/Xcode CI on macOS (10x minutes): ubuntu `gate` (drafts, `paths`, label, schedule, swift format lint) before one macOS `build-test` job; PRs run macOS only with the `macos` label (input `macos-label`, `""` = every PR; callers add `labeled` to their PR types) and then unit tests, main runs unit and UI tests when `paths` match (a push that isn't one commit on the previous tip always runs); `ci` is the required check; `ci-swift-check.yml` tests the decisions without macOS and runs `test/ci-swift/run.sh` (extracts the step by id, real git history).
- `.github/workflows/ci-flutter.yml`: Flutter format, analyze, test and a line-coverage floor; skips drafts; version from `.fvmrc` or pubspec `environment.flutter` (exact only); `enforce: false` turns failures into outputs for tests; `ci-flutter-check.yml` runs it on `test/fixtures/flutter-app*` (pass, pubspec version, format, analyze, coverage below the floor, draft).
- `.github/workflows/release-please.yml`: release PR and tag with a GitHub App token; read-only GITHUB_TOKEN.
- `.github/workflows/publish-node.yml`: publish a release tag to GitHub Packages (`packages: write`, only in repos that publish).
- `.github/workflows/publish-node-dry-run.yml`: the same gates and `pnpm publish --dry-run` for PRs with `packages: read` only; keep its steps in sync with publish-node.yml; `publish-node-dry-run-check.yml` runs it on `test/fixtures/node-monorepo`.
- `.github/workflows/release.yml`: releases this repo with its own `release-please.yml`; tags are `vX.Y.Z`.
- `.github/workflows/security.yml`: Betterleaks (gitleaks successor) and OSV-Scanner (pinned binaries, sha256-verified); secret scan scope by event (schedule: --all; else HEAD, the full history of the checked-out ref, which for a pull request is its merge commit); OSV fails at the CVSS threshold, on `MAL-*` IDs and on unscored HIGH/CRITICAL advisories, and on a lockfile read as 0 packages (`osv-allow-empty` opts out); `security-check.yml` runs it on this repo, `test/security/secrets-scope.sh` tests the scope and `test/security/osv-gate.sh` the OSV gate (both extract the step by id).
- `.github/workflows/pr-standard.yml`: PR title and body against the org PR structure; its rules and messages are an inline copy of `schemas/pr-standard.json` (edit both together; `rules-parity` in `pr-standard-check.yml` runs `test/pr-standard/run.sh`); `pr-standard-check.yml` checks this repo's PRs and tests it with fixtures; `schemas-test.yml` validates the file against `schemas/pr-standard.schema.json`; step `identity` fails a PR or commit by the shared admin account (org variable `PX_ADMIN_LOGIN_SHA256`: sha256 of the login, never the login; empty = rule skipped) and a web-UI merge commit, reading commits from the compare API (`contents: read` only), tested by `test/pr-standard/identity.sh`; step `session-links` (public repos only) fails on a claude.ai session link in the PR body and warns on one in a commit, never printing it, tested by `test/pr-standard/session-links.sh`; the PR body is read from `GITHUB_EVENT_PATH`, never through `env` or an expression, because the runner prints each step's env in the log (`test/pr-standard/event-body.sh`).
- `.github/workflows/gitignore-check.yml`: `.gitignore` keeps the secrets block last and stack snippets have no `!` lines; `gitignore-check-test.yml` tests it with fixtures.
- `.github/workflows/ios-signing-check.yml`: iOS signing identities stay out of git (no team or profile in a target's build settings or TargetAttributes, no tracked `Signing.local.xcconfig`, empty team in the project's configurations and a tracked `Signing.xcconfig` unless `allow-committed-team`, every signed target's configurations reach `Signing.xcconfig` through their base xcconfig `#include` chain, every tracked `.xcodeproj` has a project file it can read); awk over tracked `project.pbxproj` and python3 over Xcode 27 `project.xcproj`, no Xcode; `ios-signing-check-test.yml` runs `test/ios-signing/run.sh` (temp git repos from `test/fixtures/ios-signing/`, extracts the step by id) and a live call.
- `.github/workflows/lint.yml`: actionlint, called by `ci.yml`; bump its pinned version and sha256 by hand.
- `.github/workflows/gate.yml`: final `ci / gate` check over the caller's `needs` (`toJSON(needs)`); skips fail unless in `allow-skipped` or on a release-please PR (`skip-release-pr`); `gate-check.yml` tests it; `ci.yml` is this repo's own gate.
- `.github/workflows/lockfiles-check.yml`: lockfile coverage from `.lockfiles.json` (schema `schemas/lockfiles.schema.json`; the jq rules in the workflow mirror it); `lockfiles-check-test.yml` runs `test/lockfiles/run.sh` (extracts the step script with yq) and `test/lockfiles/schema-parity.sh` (schema vs jq on `test/fixtures/lockfiles/schema/`, with check-jsonschema from `test/lockfiles/uv.lock`, test job only). This repo's own `.lockfiles.json` covers that uv unit and `tools/mermaid` (pnpm); `ci.yml` runs the check.
- `.github/workflows/mermaid-check.yml`: every fenced `mermaid` block in the `files` globs renders with mermaid-cli and the runner's Chrome (`ubuntu-24.04`, `--no-sandbox`); file and line on failure; exits early with no blocks; installs `tools/mermaid` (exact pins, pnpm lock, no install scripts, no browser download) from this workflow's own commit (`job.workflow_sha`); never `npx mmdc` (a different unscoped package); `mermaid-check-test.yml` runs `test/mermaid-check/run.sh` (extracts the steps by id) and a live call.
- `.github/workflows/agent-trigger-gate.yml`: trust gate for workflows that run an AI agent on issues, comments, reviews or PRs; output `trusted` (OWNER/MEMBER/COLLABORATOR confirmed by the collaborator permission API, or an allowed bot); never fails for untrusted authors; `agent-trigger-gate-test.yml` runs `test/agent-gate/run.sh` (fixtures, fake gh) and a live call.
- `.github/workflows/docs-numbering.yml`: section-numbered x.y.z docs (`## N.` headings ascending from 0 or more, item labels unique and in their section, at most three parts, no bullet lists) over `files` globs; a pattern matching nothing fails; `docs-numbering-test.yml` runs `test/docs-numbering/run.sh` (extracts the step by id) and a live call.
- `.github/workflows/repo-checks.yml`: gitignore-check, docs-numbering, lockfiles-check, ios-signing-check and the caller's `lint-script` as steps of one job (one billed job in private callers); every enabled check runs after a failed one; its scripts are copies of the ones in the single workflows (change both together); the lint script is caller code and stays the last step, after `report`, so it can't alter the other checks; `repo-checks-test.yml` runs `test/repo-checks/run.sh` (parity and the report step) and live calls on `test/fixtures/repo-checks/`.
- `.github/workflows/tree-tested.yml`: on push to the default branch, `tested=true` when the pushed tree already passed in the merged PR's last successful run (tree recorded as a `tree-tested` annotation on pull_request; no skipped job); never fails; `gate.yml` input `tree-tested-job` accepts the skips; `tree-tested-test.yml` runs `test/tree-tested/run.sh` (fake gh) and a live call; `ci.yml` uses it for lint and lockfiles.
- Release-please PRs: ci-node, ci-flutter, docs-numbering, gitignore-check, ios-signing-check, lockfiles-check, mermaid-check, pr-standard, repo-checks and security skip their job when the branch starts with `release-please--` and both the PR author and the event sender are GitHub Apps (input `skip-release-pr`, default true); the condition is identical everywhere (`release-pr-skip-test.yml` runs `test/release-pr/parity.sh`), and this repo's own tests pass `skip-release-pr: false`. `security-check.yml` asserts the skip live on this repo's release PRs.
- `schemas/agent-action-log.schema.json`: one event per agent tool call (OpenTelemetry `gen_ai.*`/`service.*` attributes plus `px.*` org attributes; approval required for executed sensitive actions); `schemas-test.yml` validates `test/fixtures/agent-action-log/` (valid-*/invalid-*) with check-jsonschema from `test/lockfiles/uv.lock`.
- `.github/dependabot.yml`: weekly updates of the pinned actions.

## Rules
- This repo is public: no internal detail (accounts, infrastructure, internal repo names, secret names).
- Pin every action by full commit SHA with a `# vX.Y.Z` comment.
- Least privilege: top-level `permissions: contents: read`; each job asks only for what it needs.
- Runners: jobs that run a caller's scripts, or this repo's scripts and tests, pin the image version, never `ubuntu-latest` (it moves silently to a new bash and shellcheck): light jobs default to `ubuntu-24.04`, build, test and publish jobs to `ubuntu-26.04`. Tool-only jobs (security, pr-standard, gitignore, ios-signing, gate, tree-tested, release-please: pinned tools and the workflow's own steps, never caller scripts) default to `ubuntu-slim` for cost. Every reusable workflow keeps a `runner` input. Change a default only in a PR that says so, and update the README "Runners" section.
- Timeouts: every job sets `timeout-minutes` (a hung job is billed up to it), a few times its usual duration: 3 for light jobs, 5 for release-please, 10 for security, publish and ci-node, 15 for ci-flutter, 20 for ci-swift's macOS job. Reusable workflows expose it as a `timeout-minutes` input so a caller with longer jobs can raise it.
- Superseded runs: every workflow here triggered by `pull_request` has the `concurrency` block of the README "CI gate" section (cancel only on `synchronize`, so a cancelled run is never on the current head; never on main, tags or schedules).
- Secrets are declared explicitly under `workflow_call.secrets`; callers never use `secrets: inherit`.
- Shell floor: inline `run:` steps and scripts must work on bash 5.2 (`ubuntu-24.04`), and their tests run on `ubuntu-24.04`, not only locally or on a newer image (`ubuntu-26.04` has bash 5.3). This repo has no local-only scripts; every `test/**` script also runs in CI on `ubuntu-24.04`.
- Bash: scripts in `test/**` and `scripts/` need at least the bash in `.bash-version` (5.2): each sources `scripts/require-bash.sh` after its `set` line (`test/require-bash/run.sh` checks it, job `bash-guard` in `ci.yml`).
- Shellcheck: `lint.yml` runs actionlint with a pinned shellcheck release binary (`SHELLCHECK_VERSION`, sha256-verified, printed in the log), not the runner's. Use the same version locally so both report the same findings; bump it by hand like actionlint.

<!-- px-ai-index:start. Managed by the Polinom.io context sync from each file's trigger; don't edit inside. -->
Always loaded (read them first if your harness has not):

1. `.ai/global.md`
2. `.ai/engineering/development-workflow.md`

Read on demand, when the trigger applies:

1. `.ai/engineering/tech-stacks/tech-stacks.md`: before writing or reviewing code.
2. `.ai/engineering/ux-ui.md`: before designing or changing screens, flows, UI copy, accessibility or analytics events.
3. `.ai/engineering/authentication.md`: before building sign-in, account recovery, passwords, sessions or admin access.
4. `.ai/engineering/ai-delegation.md`: before choosing a model, spawning subagents or handing work to another model or harness.
5. `.ai/engineering/testing-guidelines.md`: before writing tests or a PR test plan.
6. `.ai/glossary.md`: before translating or writing Spanish and English text with legal, tax or product terms.
7. `.ai/company-public.md`: before describing Polinom.io publicly.
8. `.ai/engineering/coding-standards.md`: before writing or reviewing code in any stack (secrets, dependencies, input and logging, design tokens, lint and format).
9. `.ai/engineering/architecture.md`: before designing or reviewing the structure of a product, API, mobile app or AI feature (AI agents: `ai-agents.md`), and before writing or changing an ADR.
10. `.ai/data-protection.md`: before handling personal or client data, choosing what goes into a prompt, or automating a browser. In private repos `data-and-security.md` adds the approved tools.
11. `.ai/engineering/security-baseline.md`: before touching auth, secrets, dependencies, CI permissions or personal data; in private repos together with `security-rules.md`.
12. `.ai/brand.md`: before customer-facing text, documents or visual design; in private repos together with `brand-internal.md`.
13. `.ai/engineering/cloud-providers/aws-guidance.md`: before AWS work; in private repos together with `aws.md`.
14. `.ai/engineering/ai-agents.md`: before building, configuring or running an AI agent, adding a RAG index, proposing a learning for shared context, or running an agent above level 2 (section 6, autonomy).
15. `.ai/engineering/documentation.md`: before creating or restructuring a document, README or context file.
16. `.ai/engineering/setup.md`: before creating a repo, changing its standard files (README, `.gitignore`, CODEOWNERS, AGENTS.md, `.ai/`), setting up commit signing or using Claude Code in an IDE.
17. `.ai/engineering/ci-cd.md`: before adding or changing a workflow, a required check, a runner, a git hook, a release setup or a package.
18. `.ai/engineering/roadmap.md`: before adding or changing a roadmap item, a status, a priority or a `blocked` label, and before choosing the next task.
<!-- px-ai-index:end -->
