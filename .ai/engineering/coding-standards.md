---
px-visibility: public
px-managed: true
---
# Coding standards

## 1. Scope

1.1 Read before writing or reviewing code in any stack. Structure and boundaries are in `architecture.md`; platform detail is in the stack files, which win where they are more specific.

1.2 Sections are ordered by impact and by how often the task comes up: secrets first, formatting last.

## 2. Secrets and configuration

2.1 Secrets, tokens, keys and passwords never go in code, config files, fixtures, logs or prompts. Point to where a secret lives instead of copying it.

2.2 Configuration comes from the environment or a secret store, never hard-coded. Mobile apps never ship API keys in the bundle; signing keystores, certificates and their passwords live in CI secrets.

## 3. Dependencies

3.1 Before adding a dependency: it exists on the official registry under the expected name, it is maintained, and its install scripts are understood. Ask before adding one.

3.2 Stack files add the registry, pinning and verification rules of their platform.

3.3 Every package ecosystem in a repo has its lockfile committed on the default branch, libraries and published packages included. A PR that changes dependencies updates the lockfile, and CI installs in frozen mode so a stale lockfile fails the build. Dependabot covers every ecosystem, each pointing to its directory.

3.4 Every repo with a lockfile keeps a `.lockfiles.json` manifest at its root, valid against `schemas/lockfiles.schema.json` in px-workflows-public: one unit per lockfile, with its root, package manager, frozen install command and Dependabot update; manifests that need no lockfile (fixtures, examples) go in `ignore`. CI calls px-workflows-public `lockfiles-check.yml`, pinned by full SHA, so a manifest without its lockfile, a lockfile without its unit or a missing Dependabot entry fails the PR. A PR that adds, moves or removes a package fixes the manifest in the same PR.

3.5 Shell scripts run with one pinned bash `major.minor` per repo, stored in a root `.bash-version`; every script sources the repo's guard right after `set -euo pipefail`, which exits 2 with a clear message when the running bash differs (macOS `/bin/bash` is 3.2). Bootstrap scripts that run before that bash exists are exempt and listed in the repo's test that checks every script has the guard.

## 4. Input and data

4.1 Validate external input (HTTP bodies, environment variables, third-party responses, files, deep links) at the boundary with a schema, before it reaches business logic.

4.2 Never put personal data, health data, tokens or request bodies in logs, error messages, crash reports, traces or analytics events.

## 5. Design tokens

5.1 Colours, type, spacing and radii come from px-ds tokens, never hard-coded values. Stack files say how each platform consumes them.

## 6. Lint and format

6.1 Lint and format with Biome using the shared `@polinom-io/biome-config`; don't restate its rules. Never add ESLint or Prettier, or the archived `@polinom.io/eslint-config` and `@polinom.io/prettier-config`.

## 7. Feature flags

7.1 Flags are compile-time only: one committed config file per flavor or environment (Flutter: `--dart-define-from-file=config/<flavor>.json`), with no secrets (2.1), read through one typed class, never as scattered string lookups.

7.2 Every flag has an owner role and a removal date in that file; remove the flag and its dead branch by that date.

7.3 Remote flags, changed without a release, are not allowed until `data-and-security.md` allows them.

## 8. Scripts and hooks

8.1 Repo scripts and agent hooks use one of two languages, chosen by what the script does. Python, standard library only unless the repo already locks its Python dependencies: every agent hook, and any script that parses JSON, text or shell commands. Shell: scripts that only chain commands, up to about 100 lines, and bootstrap scripts that run before Python is installed.

8.2 Node only in repos whose product already uses it, for that repo's own tooling; never for a hook or script shared between repos.

8.3 Existing scripts move to the language 8.1 gives them when they are changed for another reason. A rewrite made only to save CI needs a measurement first: a job that already runs under a minute costs the same after it (`development-workflow.md` 9.11).
