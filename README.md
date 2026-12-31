# px-workflows-public

Polinom.io reusable GitHub Actions workflows.

**Contents**

1. [Runners](#runners)
2. [Security scans](#security-scans)
3. [PR standard check](#pr-standard-check)
4. [CI gate](#ci-gate)
5. [Skip repeat runs on main](#skip-repeat-runs-on-main)
6. [Skip checks on release pull requests](#skip-checks-on-release-pull-requests)
7. [Short checks in one job](#short-checks-in-one-job)
8. [iOS signing check](#ios-signing-check)
9. [Lockfile coverage](#lockfile-coverage)
10. [Schemas](#schemas)
11. [Mermaid check](#mermaid-check)

Releases are tagged `vX.Y.Z` (see [CHANGELOG.md](CHANGELOG.md)). On 0.x, breaking changes bump the minor version; 1.0.0 is cut deliberately with a `Release-As: 1.0.0` commit. Call them pinned by the full commit SHA of a release tag, with the version as a comment so Dependabot can update it:

```yaml
jobs:
  ci:
    permissions:
      contents: read
      packages: read   # ci-node requires it; set github-packages: true to install @polinom-io packages
    uses: polinom-io/px-workflows-public/.github/workflows/ci-node.yml@<sha> # vX.Y.Z
```

| Workflow | Purpose |
|---|---|
| [`ci-node.yml`](.github/workflows/ci-node.yml) | pnpm + Node CI: typecheck, lint, test, build (each optional), `pnpm audit --audit-level high`. Skips draft PRs; optional `paths` skips the build on PRs with no relevant change; the caller cancels superseded PR runs (see the file header). In a pnpm workspace, `root-directory` points at the workspace root |
| [`ci-swift.yml`](.github/workflows/ci-swift.yml) | iOS/Xcode CI built around macOS cost: an ubuntu gate (drafts, `paths`, the `macos` label, no schedules, optional swift format lint), then build + unit tests on PRs that carry the `macos` label and build + unit + UI tests on main when `paths` match, on one simulator; require `<caller job> / ci` |
| [`ci-flutter.yml`](.github/workflows/ci-flutter.yml) | Flutter CI: `pub get --enforce-lockfile`, `dart format`, `flutter analyze`, `flutter test --coverage` and an optional line-coverage floor (`coverage-min`), with the Flutter version pinned in `.fvmrc` or pubspec.yaml (`build` job). Skips draft PRs. Git dependencies in private repos are not supported yet; see the file header |
| [`release-please.yml`](.github/workflows/release-please.yml) | Release PRs and tags with a GitHub App token |
| [`publish-node.yml`](.github/workflows/publish-node.yml) | Publish a release tag to GitHub Packages after the CI gates, an optional `check-script` and with `access` |
| [`publish-node-dry-run.yml`](.github/workflows/publish-node-dry-run.yml) | The same gates and `pnpm publish --dry-run` for pull requests, with `packages: read` only |
| [`security.yml`](.github/workflows/security.yml) | Betterleaks (successor of gitleaks) for secrets (pull requests and pushes scan the full history of the checked-out ref, so an old finding in main fails pull requests too; the weekly schedule scans every branch) and OSV-Scanner on lockfiles, failing at CVSS >= 7, on malicious packages and on unscored HIGH/CRITICAL advisories, and on a lockfile it reads no packages from, as two steps of one `scan` job |
| [`pr-standard.yml`](.github/workflows/pr-standard.yml) | PR title (Conventional Commit, ≤ 72 chars, all PRs) and body sections Summary, Test plan and Checklist (human and agent PRs); no PR or commit by the shared admin account and no web-UI merge commit (all PRs); no claude.ai session link in a public repo's PR body (warning in commits) |
| [`gitignore-check.yml`](.github/workflows/gitignore-check.yml) | `.gitignore` keeps the secrets block last; stack snippets in `gitignore/` have no `!` lines (`check` job) |
| [`ios-signing-check.yml`](.github/workflows/ios-signing-check.yml) | iOS signing identities stay out of git: team and profile come from xcconfig files, never from a target's build settings, and `Signing.local.xcconfig` is never tracked; reads `project.pbxproj` and the Xcode 27 `project.xcproj` (`check` job). See "iOS signing check" |
| [`gate.yml`](.github/workflows/gate.yml) | Final `ci / gate` check: fails if any job it is given failed, was cancelled or was skipped (`gate` job) |
| [`docs-numbering.yml`](.github/workflows/docs-numbering.yml) | Docs use section-numbered x.y.z items with no bullet lists (`check` job); `files` takes glob patterns. Caller example in the file header |
| [`agent-trigger-gate.yml`](.github/workflows/agent-trigger-gate.yml) | Trust gate for workflows that run an AI agent: output `trusted` is true only for OWNER, MEMBER or COLLABORATOR authors with write access, or allowed bots; untrusted authors are skipped, never a failure (`gate` job). Caller example in the file header |
| [`tree-tested.yml`](.github/workflows/tree-tested.yml) | On a push to main, output `tested=true` when the pushed tree already passed in the merged pull request, so the caller skips its quality jobs and the gate accepts it (`tree` job, `tree-tested-job` in gate.yml). See "Skip repeat runs on main" |
| [`lockfiles-check.yml`](.github/workflows/lockfiles-check.yml) | Every dependency manifest is covered by a committed lockfile, listed in `.lockfiles.json` and updated by Dependabot (`check` job) |
| [`repo-checks.yml`](.github/workflows/repo-checks.yml) | gitignore-check, docs-numbering, lockfiles-check, ios-signing-check and the caller's lint script as steps of one job, each turned on by its input (`check` job). See "Short checks in one job" |
| [`mermaid-check.yml`](.github/workflows/mermaid-check.yml) | Every Mermaid diagram in the given Markdown files renders (`check` job); `files` takes glob patterns. See "Mermaid check" |

Inputs, required permissions and caller examples are in each file's header.

## Runners

Jobs that run a caller's scripts, or this repo's scripts and tests, use a pinned image version, never `ubuntu-latest`, which moves to a new bash and shellcheck without notice. Jobs that only run pinned tools and the workflow's own steps use `ubuntu-slim` (1 vCPU, no Docker, 15-minute job limit, about a third of the standard Linux rate):

| Image | Used by | Shell tools |
|---|---|---|
| `ubuntu-slim` | Tool-only jobs: security, pr-standard, gitignore, ios-signing, gate, tree-tested, release-please | bash 5.2 today (Ubuntu 24.04); not pinned, so these jobs run no caller scripts |
| `ubuntu-24.04` | lockfiles, docs-numbering, repo-checks, agent gate, ci-swift's decision job, mermaid (it needs the image's Chrome), and every script test in this repo | bash 5.2 (the shell floor; `ubuntu-slim` runs on the same base) |
| `ubuntu-26.04` | ci-node, ci-flutter, publish-node, publish-node-dry-run, ci-swift lint | bash 5.3 |
| `macos-26` | ci-swift build and test | |

Every job has a `timeout-minutes` limit a few times its usual duration (3 minutes for light jobs, 10 for security, publish, ci-node and mermaid, 15 for ci-flutter, 20 for ci-swift on macOS), because a hung job is billed up to it; reusable workflows take a `timeout-minutes` input to raise it. Every workflow has a `runner` input: pass a pinned label to override the default. `lint.yml` runs a pinned shellcheck (not the runner's) and prints the bash, shellcheck and actionlint versions in each run.

## Security scans

Call `security.yml` on pull requests, pushes to main and a weekly schedule. It needs no secrets. Both scans run as steps of one job, `scan`, on one runner; the dependency scan runs even when the secret scan fails. With the caller job `security`, the required check is `security / scan`. Before v0.17.0 there were two jobs and two checks, `security / secrets` and `security / dependencies`: replace them with `security / scan` in your required checks when you bump.

```yaml
on:
  pull_request:
  push:
    branches: [main]
  schedule:
    - cron: "0 6 * * 1"
permissions:
  contents: read
jobs:
  security:
    permissions:
      contents: read
    uses: polinom-io/px-workflows-public/.github/workflows/security.yml@<sha> # vX.Y.Z
    # with:
    #   osv-min-cvss: 7    # fail threshold
    #   osv-path: .        # directory scanned recursively
    #   osv-scan: false    # e.g. no dependencies at all
    #   osv-allow-empty: |  # lockfiles that may hold no packages (paths or globs)
    #     packages/empty/pnpm-lock.yaml
```

A pull request scans the full history of its merge commit, so a finding already in `main` fails every pull request until it is fixed: rotate the secret if it is real, then add the finding's fingerprint (from the job log or a local `--report-format json` run) to `.gitleaksignore` in a pull request, which then passes. Repos without a lockfile pass the dependency step with a skip message. A vulnerability group fails the scan when its highest CVSS score reaches `osv-min-cvss`, when any of its IDs is a malicious-package entry (`MAL-*`, whatever its score), or when it has no CVSS score and its advisory rates it HIGH or CRITICAL; the rest are listed in the job summary. A lockfile the scanner finds but reads 0 packages from (an unsupported format version, a broken file) fails the scan too, so it can't pass as clean; list a legitimately empty one in `osv-allow-empty`. With these rules the weekly schedule covers the same ground as a weekly `pnpm audit --audit-level high`. Outputs `osv-result` (`none`, `skipped`, `empty`, `found`), `osv-findings` and `osv-high` report what the scan saw. `osv-enforce: false` reports without failing; this repo's tests use it against `test/fixtures/` so the gate is proven to fire.

## PR standard check

Call `pr-standard.yml` on `pull_request` with `edited` included, so fixing the title or body re-runs it. Make `pr-standard / check` a required check only after the caller is on main:

```yaml
on:
  pull_request:
    types: [opened, edited, synchronize, reopened]
permissions:
  contents: read
jobs:
  pr-standard:
    permissions:
      contents: read
    uses: polinom-io/px-workflows-public/.github/workflows/pr-standard.yml@<sha> # vX.Y.Z
```

The title is checked on every PR, bots included: a Conventional Commit with a lowercase description, no final period, at most 72 characters. Human and agent PRs also need the org template's `## Summary`, `## Test plan` and `## Checklist` (five items, ticked or not) with text. For bot authors (user type Bot) only the body is skipped; the branch name never skips anything. The `test-*` inputs exist only for this repo's tests.

The same job also checks who made the pull request (step `identity`, every PR, bots included):

1. It fails when the PR author, or the author or committer of any commit in the PR, is the shared admin account. The account is given by the organization variable `PX_ADMIN_LOGIN_SHA256`: the sha256 of its login in lowercase (`printf '%s' '<login>' | tr '[:upper:]' '[:lower:]' | shasum -a 256`), several separated by commas or spaces. Never put the login itself in a variable: variables are not masked, and a public repository's logs are public. The variable must be visible to public repositories too. While it is empty, this rule is skipped with a notice and the output `identity` is `unconfigured`.
2. It fails on a merge commit made in the GitHub web UI ("Update branch", "Resolve conflicts": two parents, committer `web-flow`), with or without the variable. A merge the branch owner makes locally, signed, passes, and so does a one-parent web commit such as an accepted suggestion.
3. It reads the commits from the compare API, which needs only `contents: read`, so callers keep the permissions above. Logins come from GitHub's mapping of each commit's email; a commit whose email maps to no account is not attributed to anyone.

In public repositories the job also looks for claude.ai session links (step `session-links`); private and internal ones skip it:

1. A link in the PR body fails the check. For a bot author it only warns.
2. A link in a commit message only warns, because removing it from a pushed branch needs a new branch. Leave it out of the squash message when merging.
3. A bare session id passes. The log names the PR body or the commit, never the link. The output `session-links` is `pass`, `warn` or `fail`.

## CI gate

Add a final job with id `ci` that calls `gate.yml`, so every repo reports the same required check, `ci / gate`. It passes only when every job in its `needs` passed. A skipped job fails the gate unless its id is in `allow-skipped`.

```yaml
on:
  pull_request:          # no paths or paths-ignore on this workflow
  push:
    branches: [main]
permissions:
  contents: read
concurrency:             # a new commit on the PR cancels this run; main never cancels
  group: ${{ github.workflow }}-${{ github.event.pull_request.number || github.run_id }}
  cancel-in-progress: ${{ github.event_name == 'pull_request' && github.event.action == 'synchronize' }}
jobs:
  lint: ...
  test: ...
  ci:
    needs: [lint, test]
    if: always()         # required, or a failed need skips the gate
    permissions:
      contents: read
    uses: polinom-io/px-workflows-public/.github/workflows/gate.yml@<sha> # vX.Y.Z
    with:
      results: ${{ toJSON(needs) }}
      # allow-skipped: node
```

Rules for callers:

1. The gate must always report. Give the `ci` job `if: always()`, and put no `paths` or `paths-ignore` on the workflow's `pull_request` trigger: a required check that never runs stays "Expected" and blocks the PR.
2. List in `needs` every quality job the repo has (lint, typecheck, test, build, and so on). A job that calls a reusable workflow, such as `ci-node.yml`, counts as one entry.
3. `allow-skipped` is empty by default. Use it only for the documented cost skips below, naming the caller's job id that calls the workflow.

Documented cost skips (the only accepted `allow-skipped` uses):

| # | Workflow | `allow-skipped` value | Why |
|---|---|---|---|
| 1 | `ci-node.yml` | the caller's job id that calls it | On draft PRs its job is skipped and the call can report `skipped`. A PR whose files match none of `paths` reports `success`, so it needs no entry. |
| 2 | `ci-flutter.yml` | the caller's job id that calls it | On draft PRs its job is skipped and the call can report `skipped`. |

`ci-swift.yml` needs no entry: its `ci` job always runs, so the call reports `success` when macOS work is skipped by design.

Cancel superseded runs: give every workflow triggered by `pull_request` the `concurrency` block above, so a new commit on a pull request (`synchronize`) cancels its older run instead of billing it to the end. Only `synchronize` cancels: it always brings a new head, so a cancelled run is always on a superseded commit. Other events for the same head (`opened` and `edited` in the same second, as bot PRs send) queue instead; cancelling them would leave a cancelled required check on the current head and block the merge until someone re-runs it. Runs on main, tags and schedules are never cancelled: they get a group of their own (`github.run_id`), so they neither cancel each other nor wait as "pending", which a shared group would cancel. The block goes in the calling workflow: a reusable workflow cannot cancel its caller's runs. A cancelled run's checks are replaced by the new run's, so required checks are not affected.

A repo with no quality jobs yet doesn't call the gate with empty `needs` (that fails); it needs a recorded exception instead.

## Skip repeat runs on main

After a squash merge, the push to main usually carries the exact tree the pull request's last run already tested. `tree-tested.yml` finds that run and outputs `tested=true`; the caller's quality jobs skip, and `gate.yml` with `tree-tested-job` accepts the skips only when that job succeeded with `tested=true`. Any other case, a lookup error included, runs the jobs as usual.

```yaml
jobs:
  tree:
    permissions:
      actions: read          # the pull request's runs and jobs
      checks: read           # the tree recorded on its pull request run
      contents: read
      pull-requests: read    # the merged pull request of the pushed commit
    uses: polinom-io/px-workflows-public/.github/workflows/tree-tested.yml@<sha> # vX.Y.Z
  test:
    needs: tree
    if: ${{ !cancelled() && needs.tree.outputs.tested != 'true' }}
    # ...
  ci:
    needs: [tree, test]
    if: always()
    permissions:
      contents: read
    uses: polinom-io/px-workflows-public/.github/workflows/gate.yml@<sha> # vX.Y.Z
    with:
      results: ${{ toJSON(needs) }}
      tree-tested-job: tree
```

1. How it decides: on `pull_request` it records the merge commit's tree as a `tree-tested` annotation on its own check run. On a push to the default branch it takes the merged pull request of the pushed commit (a squash merge, one parent) and looks for a successful `pull_request` run of the same workflow on the PR's final head, with no skipped job, whose recorded tree equals the pushed tree.
2. Worth it only where the skipped jobs bill more than the lookup's one `ubuntu-slim` minute: a CI averaging over about 2 minutes per push. One-minute workflows gain nothing.
3. Never skip with it: `security.yml`, release or deploy jobs, jobs that only run on main (such as ci-swift's UI tests; see item 5), or jobs a `paths` filter may skip on pull requests (ci-node with `paths` reports success without building).
4. Repo-local CI can use it too; the caller job id must call `tree-tested.yml` directly, so its check reads `<id> / tree`.
5. With `ci-swift.yml` it saves the macOS run on main, but only while main tests nothing that the pull request didn't. A pull request run where macOS was skipped (no `macos` label, a draft, or no change in `paths`) has a skipped job, so it never counts and main builds as usual. With `ui-test-target` set, main also runs UI tests that pull requests skip by default: set `ui-tests: true` or don't use the skip. Put both jobs in the same workflow file:

   ```yaml
   jobs:
     tree:
       permissions:
         actions: read
         checks: read
         contents: read
         pull-requests: read
       uses: polinom-io/px-workflows-public/.github/workflows/tree-tested.yml@<sha> # vX.Y.Z
     ios:
       needs: tree
       if: ${{ !cancelled() && needs.tree.outputs.tested != 'true' }}
       permissions:
         contents: read
       uses: polinom-io/px-workflows-public/.github/workflows/ci-swift.yml@<sha> # vX.Y.Z
       with:
         # project, scheme, unit-test-target, paths: as in ci-swift.yml's example;
         # no ui-test-target unless ui-tests is true
   ```

   On pull requests `tested` is always `false`, so a required `ios / ci` still reports.

## Skip checks on release pull requests

A release-please pull request changes only the changelog, the manifest and version files on a tree the default branch already tested, and release-please updates it after every merge, which reruns every check. ci-node, ci-flutter, docs-numbering, gitignore-check, ios-signing-check, lockfiles-check, mermaid-check, pr-standard, repo-checks and security skip their job on it, and `gate.yml` accepts those skips, so callers get this by bumping the pinned version.

1. The skip needs all three: the head branch starts with `release-please--`, the pull request was opened by a GitHub App (`user.type == 'Bot'`) and the event was sent by a GitHub App. A human push or edit on the release branch runs every check; a branch name alone never skips anything.
2. A skipped job passes a required check, so the release PR stays mergeable; the calling job (for example `security / scan`) reports `skipped` or `success`, and `ci / gate` passes.
3. security still runs on push to the default branch and on the weekly schedule, so the merged release tree is scanned. On that push, `tree-tested` finds skipped jobs in the release PR run and returns `tested=false`, so the default branch runs every check before release-please tags.
4. Opt out per call with `skip-release-pr: false` (and the same input on `gate.yml` to drop its exception), for example where a release PR changes more than version files.

## Short checks in one job

GitHub bills private-repo minutes per job, rounded up. `repo-checks.yml` runs gitignore-check, docs-numbering, lockfiles-check, ios-signing-check and the caller's lint script as steps of one job, so a private caller of several short checks pays for one job per run instead of one per check. Public repos run free and gain only fewer jobs in the queue.

```yaml
jobs:
  checks:
    permissions:
      contents: read
    uses: polinom-io/px-workflows-public/.github/workflows/repo-checks.yml@<sha> # vX.Y.Z
    with:
      gitignore: true
      lockfiles: true
      numbering-files: |
        docs/**/*.md
      # Optional, off by default:
      ios-signing: true
      ios-signing-directory: apps/mobile
      lint-script: scripts/lint.sh
      timeout-minutes: 5
```

1. Every enabled check runs even when an earlier one fails, and the job's log and summary show each result. A call with no check on fails.
2. To migrate, replace the jobs that call the single workflows with this one, and in the same pull request replace their ids with `checks` in the `needs` of the `ci` job. A repo that requires only `ci / gate` changes nothing else.
3. A repo whose ruleset requires a single check by name (for example `gitignore / check`) must first require `ci / gate` or `checks / check` instead: a required check that no longer runs blocks every pull request.
4. The job runs on `ubuntu-24.04` by default. A caller can opt in with `runner: ubuntu-slim`, about a third of the rate: the image is not pinned (the log prints the tool versions) and its jobs end at 15 minutes, so keep the default for a `lint-script` that depends on the pinned image or runs long. A caller of gitignore-check alone keeps that workflow, which already runs on `ubuntu-slim`.
5. `pr-standard.yml` stays apart: it also runs when the title or body is edited, which must not rerun these checks.
6. `ios-signing: true` runs the same script as `ios-signing-check.yml` on `ios-signing-directory` (relative to `working-directory`). It never allows a committed team: a repo that needs `allow-committed-team` keeps calling that workflow.
7. `lint-script` is a command from the caller's repo, run with bash (`-euo pipefail`) in `working-directory`. It runs last, after the results of the other checks are recorded, so it can't change them, and it gets no token. `shellcheck` is installed with apt when the runner lacks it, so its version follows the runner image: pass the `runner` the script is written for, and raise `timeout-minutes` (default 3) if it needs longer. `zsh` is no longer installed: a script that needs it installs it itself.

## iOS signing check

`ios-signing-check.yml` keeps signing identities out of git in iOS projects (Swift or Flutter): the development team and provisioning profile are set in xcconfig files, a committed `Signing.xcconfig` leaves the team empty, and each developer's values live in a git-ignored `Signing.local.xcconfig` that it includes. It runs shell and python3 on Linux, no Xcode, and reads only tracked files.

```yaml
jobs:
  ios-signing:
    permissions:
      contents: read
    uses: polinom-io/px-workflows-public/.github/workflows/ios-signing-check.yml@<sha> # vX.Y.Z
    # with:
    #   working-directory: apps/mobile   # optional: check one folder of a monorepo
```

1. Fails when a tracked `*.xcodeproj/project.pbxproj` sets `DEVELOPMENT_TEAM` or `PROVISIONING_PROFILE_SPECIFIER` (including `[sdk=...]` variants) to a non-empty value in a target's build configurations, or a non-empty `DevelopmentTeam` in the project's `TargetAttributes`. The project's own build configurations fail on a non-empty `DEVELOPMENT_TEAM` too (Xcode writes it there when a team is picked for the project, and it is committed just the same); a provisioning profile there is allowed. An empty value (`""`, which Xcode writes for automatic signing) passes.
2. Fails when a file named `Signing.local.xcconfig` is tracked, in any folder.
3. Fails when a tracked `Signing.xcconfig` assigns `DEVELOPMENT_TEAM` anything other than empty or a single `$(VAR)` reference. `allow-committed-team: true` relaxes this rule and the project-level team in item 1, for a team ID the repo may publish; a team in a target's build configurations always fails.
4. Findings name the file, target, configuration and key, never the value. A repo with no tracked project file passes with a notice.
5. Add the caller's job (`ios-signing` above, check `ios-signing / check`) to the `needs` of its `ci` gate job.
6. Fails when a configuration of a signed target (app, app extension, unit tests or UI tests; frameworks and libraries are not checked) does not reach a tracked `Signing.xcconfig`: its base configuration, or else the base configuration of the project's configuration with the same name, must be `Signing.xcconfig` or include it through a chain of `#include` and `#include?` lines (paths relative to the including file). Untracked files in the chain, such as Flutter's `Generated.xcconfig` or CocoaPods files, are skipped, and so are paths outside the checked folder. The file reference is resolved through the project's groups (`<group>` and `SOURCE_ROOT` paths). This rule always applies, whatever `allow-committed-team` says.
7. Reads the Xcode 27 project format too: a tracked `*.xcodeproj/project.xcproj` (JSON with comments and trailing commas) gets the same rules as a `project.pbxproj`. Its build settings may carry conditions: a key with `[config=Name]` counts for that configuration, one without counts for every project configuration, and other conditions (`[sdk=...]`) are kept in the finding. Base configurations come from the project's `configurations` and the target's `specialized-configurations`; their `file` resolves through the project's `files` paths, by path or by a unique file name. A key named `development-team` or `DevelopmentTeam` outside the build settings fails like `TargetAttributes`.
8. Fails when a tracked `*.xcodeproj` folder has neither a `project.pbxproj` nor a `project.xcproj`, or when its project file cannot be parsed: a project the check cannot read never passes unchecked.

## Lockfile coverage

`lockfiles-check.yml` checks that every dependency manifest in a repo has a committed lockfile, a frozen install command and a Dependabot update. It is built for monorepos with several ecosystems and several lockfiles per ecosystem, and needs no network and no install.

### Why

Tools that read lockfiles, such as vulnerability scanners and pinned-dependency scorecards, find the lockfiles that exist. They do not report a manifest that has none, a lockfile CI ignores, or a package directory Dependabot never visits. In a monorepo those gaps appear as new apps and packages are added. As of 2026-12 we found no standard for this, only per-repo scripts that compare one manifest with one lockfile. This check makes coverage explicit and reviewable in one file.

### The file

`.lockfiles.json` at the repo root has one **unit** per lockfile. Each unit says which manifests that lockfile covers. Schema: [`schemas/lockfiles.schema.json`](schemas/lockfiles.schema.json); point `$schema` at a tagged copy for editor completion.

```json
{
  "$schema": "https://raw.githubusercontent.com/polinom-io/px-workflows-public/<tag>/schemas/lockfiles.schema.json",
  "version": 1,
  "units": [
    { "root": ".", "manager": "pnpm", "members": "workspace", "install": "pnpm install --frozen-lockfile" },
    { "root": "apps/admin", "manager": "npm", "install": "npm ci" },
    { "root": "apps/mobile", "manager": "flutter", "install": "flutter pub get --enforce-lockfile" },
    {
      "root": "android", "manager": "gradle", "members": ["**/build.gradle.kts"],
      "status": "planned", "reason": "Gradle dependency locking not enabled yet", "until": "2027-01-31"
    }
  ],
  "ignore": ["examples/*", "test/fixtures/*"]
}
```

`root` and `manager` set the defaults, which `manifest`, `lockfile` and `dependabot` can override:

| # | `manager` | Manifest | Lockfile | Dependabot `package-ecosystem` |
|---|---|---|---|---|
| 1 | pnpm | package.json | pnpm-lock.yaml | npm |
| 2 | npm | package.json | package-lock.json | npm |
| 3 | yarn | package.json | yarn.lock | npm |
| 4 | flutter, dart | pubspec.yaml | pubspec.lock | pub |
| 5 | gradle | build.gradle.kts (or build.gradle) | `**/gradle.lockfile` | gradle |
| 6 | swiftpm | Package.swift | Package.resolved | swift |
| 7 | uv | pyproject.toml | uv.lock | uv |
| 8 | poetry | pyproject.toml | poetry.lock | pip |

`members` says which other manifests the lockfile covers:

1. Omitted: only the manifest at `root`.
2. `"workspace"`: the manager's workspace list (`pnpm-workspace.yaml` with `!` exclusions, `workspaces` in package.json, `workspace:` in pubspec.yaml, `tool.uv.workspace.members`).
3. An array: globs under `root`. In every glob here, `*` matches across `/`.

### What fails

1. `.lockfiles.json` is missing, is not JSON, or breaks the schema rules.
2. A manifest (package.json, pubspec.yaml, build.gradle(.kts), Package.swift, pyproject.toml) outside `ignore`, `node_modules` and build folders is covered by no unit, or by more than one.
3. An active unit has no lockfile, or `.github/dependabot.yml` has no update for its ecosystem whose `directory` is `/<root>` or whose `directories` matches it.
4. A `planned` or `exempt` unit has no `reason`, or its `until` date has passed.

Whether a lockfile matches its manifest is not checked here. The unit's frozen `install` command in the repo's own CI does that.

### Call it

```yaml
on:
  pull_request:
  push:
    branches: [main]
permissions:
  contents: read
jobs:
  lockfiles:
    permissions:
      contents: read
    uses: polinom-io/px-workflows-public/.github/workflows/lockfiles-check.yml@<sha> # vX.Y.Z
```

It runs on `ubuntu-24.04` and needs bash 4+, jq and yq v4, all preinstalled there. `test/lockfiles/run.sh` tests it against mutated copies of `test/fixtures/lockfiles/valid-monorepo`.

The check applies the schema rules with jq, because no JSON Schema validator is preinstalled on the runners. `test/lockfiles/schema-parity.sh` keeps the two in step: every file in `test/fixtures/lockfiles/schema/` is named `valid-*` or `invalid-*`, and both the jq rules and the schema (through `check-jsonschema`, pinned by hash in `test/lockfiles/uv.lock` and installed with `uv sync --locked` in the test job only) must give that verdict. A rule change touches the schema, the jq rules and a fixture in the same PR. The `until` date check is jq-only, since JSON Schema cannot compare with today.

## Schemas

| Schema | What it validates |
|---|---|
| [`schemas/lockfiles.schema.json`](schemas/lockfiles.schema.json) | `.lockfiles.json`, read by `lockfiles-check.yml` |
| [`schemas/agent-action-log.schema.json`](schemas/agent-action-log.schema.json) | One event per tool call by an agent or harness, as flat OpenTelemetry log attributes (`gen_ai.*`, `service.*`, plus `px.*` org attributes). Executed sensitive actions need an approval id, author and time; blocked ones a reason. No personal data, secrets or file contents. |
| [`schemas/pr-standard.json`](schemas/pr-standard.json) | Not a schema but the PR standard rules themselves (title types, pattern and length, required sections, checklist keywords, messages), validated by [`schemas/pr-standard.schema.json`](schemas/pr-standard.schema.json). `pr-standard.yml` holds an identical copy; local pre-PR checks should pin this file by tag instead of repeating the rules. |

Pin a schema by tag: `https://raw.githubusercontent.com/polinom-io/px-workflows-public/<tag>/schemas/<file>`.

## Mermaid check

`mermaid-check.yml` renders every fenced `mermaid` block (backticks or tildes) in the Markdown files matched by `files` with mermaid-cli and headless Chrome, and fails on any block that does not render, with its file and line as an annotation.

```yaml
jobs:
  mermaid:
    permissions:
      contents: read
    uses: polinom-io/px-workflows-public/.github/workflows/mermaid-check.yml@<sha> # vX.Y.Z
    with:
      files: |
        docs/**/*.md
```

1. A pattern that matches no file fails, like `docs-numbering.yml`. When no matched file has a Mermaid block, the job ends before installing anything. Blocks nested inside a longer fence (examples of Markdown) are text, not diagrams.
2. mermaid-cli comes from this repo, never the caller's: the job checks out this workflow's own commit (`job.workflow_repository` at `job.workflow_sha`) and installs `tools/mermaid` with its lockfile, `--frozen-lockfile --ignore-scripts` and `PUPPETEER_SKIP_DOWNLOAD=1`. The versions are pinned exactly (`@mermaid-js/mermaid-cli` 12.2.0, `puppeteer` 25.x as mermaid-cli 12 requires), and Dependabot proposes updates as `fix(deps)` releases; a puppeteer major moves by hand together with mermaid-cli.
3. The binary is the installed `mmdc` of `@mermaid-js/mermaid-cli`. Never run `npx mmdc` or `pnpm dlx mmdc`: they fetch `mmdc`, a different, unscoped npm package.
4. Chrome is the runner's own (`google-chrome`, `google-chrome-stable`, `chromium` or `chromium-browser` on PATH), so the default runner is `ubuntu-24.04`, not `ubuntu-slim`, which has none. It runs with `--no-sandbox`, because Ubuntu 24.04 blocks the unprivileged user namespaces Chrome's sandbox needs; it renders only the caller's own diagrams, on a throwaway runner whose checkout token is not persisted.
5. Outputs: `result` (`pass` or `fail`) and `blocks` (the number of blocks found). Add the caller's job (`mermaid` above, check `mermaid / check`) to the `needs` of its `ci` gate job.
