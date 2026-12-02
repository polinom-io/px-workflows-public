# px-workflows-public

Polinom.io reusable GitHub Actions workflows. Releases are tagged `vX.Y.Z` (see [CHANGELOG.md](CHANGELOG.md)). On 0.x, breaking changes bump the minor version; 1.0.0 is cut deliberately with a `Release-As: 1.0.0` commit. Call them pinned by the full commit SHA of a release tag, with the version as a comment so Dependabot can update it:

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
| [`ci-swift.yml`](.github/workflows/ci-swift.yml) | iOS/Xcode CI built around macOS cost: an ubuntu gate (drafts, `paths`, no schedules, optional swift format lint), then build + unit tests on PRs and build + UI tests on main on one simulator; require `<caller job> / ci` |
| [`release-please.yml`](.github/workflows/release-please.yml) | Release PRs and tags with a GitHub App token |
| [`publish-node.yml`](.github/workflows/publish-node.yml) | Publish a release tag to GitHub Packages after the CI gates, an optional `check-script` and with `access` |
| [`publish-node-dry-run.yml`](.github/workflows/publish-node-dry-run.yml) | The same gates and `pnpm publish --dry-run` for pull requests, with `packages: read` only |
| [`security.yml`](.github/workflows/security.yml) | gitleaks over the full git history (`secrets` job) and OSV-Scanner on lockfiles, failing at CVSS >= 7 (`dependencies` job) |
| [`pr-standard.yml`](.github/workflows/pr-standard.yml) | PR title (Conventional Commit, ≤ 72 chars, all PRs) and body sections Summary, Test plan and Checklist (human and agent PRs) |
| [`gitignore-check.yml`](.github/workflows/gitignore-check.yml) | `.gitignore` keeps the secrets block last; stack snippets in `gitignore/` have no `!` lines (`check` job) |

Inputs, required permissions and caller examples are in each file's header.

## Security scans

Call `security.yml` on pull requests, pushes to main and a weekly schedule. It needs no secrets. The job names `secrets` and `dependencies` are stable, so you can make them required checks:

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
```

Repos without a lockfile pass the `dependencies` job with a skip message. Outputs `osv-result` (`none`, `skipped`, `found`), `osv-findings` and `osv-high` report what the scan saw. `osv-enforce: false` reports without failing; this repo's tests use it against `test/fixtures/` so the gate is proven to fire.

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
