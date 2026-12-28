---
px-visibility: public
px-managed: true
---
# Releases and CI/CD

Items keep the numbers they had in `development-workflow.md`, so a citation of that file with one of these numbers means this text. 8.2 and 8.5 stay there.

## 8. Releases

8.1 Every repo releases with release-please, by calling the shared `release-please.yml` of px-workflows-public (pinned by full commit SHA; the action's version is set there, never in the caller), using `release-please-config.json` and `.release-please-manifest.json`, with `include-component-in-tag: false` so tags are `vX.Y.Z`. It keeps a release PR open with the version bump and CHANGELOG; merging it tags, creates the GitHub release and triggers publishing. Only `feat`, `fix`, `perf`, `revert` and breaking changes produce a release; `docs`, `chore`, `ci` and the rest don't. New repos start with `"initial-version": "0.1.0"` and `"bump-minor-pre-major": true` in `release-please-config.json`; without them the first release, or the first `feat!:` on 0.x, is 1.0.0. Going to 1.0.0 is a deliberate `Release-As: 1.0.0` commit.

8.3 Template repos release like any other repo, but keep their own version apart, so new repos start clean. Their root files never change: manifest `{}`, `version.txt` at `0.0.0`, no `CHANGELOG.md`. The template's version lives in `.template-release/` (`config.json`, `manifest.json`, `version.txt`), with `"version-file": ".template-release/version.txt"` and `"skip-changelog": true`: the notes are in its GitHub releases. Its `release.yml` passes `config-file` and `manifest-file` to the shared workflow, choosing the `.template-release/` files when `github.event.repository.is_template` is true and the root files when not. A repo created from the template therefore uses its root files from the first run; it deletes `.template-release/`, which has no effect there.

8.4 release-please authenticates with the org's GitHub App installation token (`actions/create-github-app-token`), never `GITHUB_TOKEN` or a personal token. Its `release-please--**` branches are the only ones it may force-push; never force-push them by hand.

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

9.10 Jobs pin the runner image (for example `ubuntu-26.04`) or use `ubuntu-slim` under 9.10.3 and 9.10.5. Never use `ubuntu-latest`, which moves silently to a new bash and shellcheck; the repo states in its README which runner runs its scripts.

9.10.1 Review the pinned runner image every 6 months, as part of the quarterly roadmap review (`roadmap.md` 13.6), and on any GitHub deprecation notice. Move to a new LTS image 2 to 4 months after it is generally available, with CI as the test. Keep the image name in the shared reusable workflows where possible, so the change lands there first and callers only bump the workflow version.

9.10.2 `ubuntu-slim` costs a third per minute, but it is a container on a shared VM, its Ubuntu version can't be pinned and a job ends at 15 minutes. Choose by what the job can reach:

9.10.3 Use it for short jobs, the repo's bash scripts included (its bash meets the minimum of `coding-standards.md` 3.5), when the job has no secret and only read permissions, pins the version of every tool its result depends on, and prints those versions in the log. If a job takes so much longer there that it costs the same, keep the pinned image.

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
