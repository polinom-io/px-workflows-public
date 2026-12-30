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

3.5 Every versioned shell script is bash and runs on bash 5.2 or newer, the minimum for the whole company. zsh is only for interactive use, never for a script.

3.5.1 Scripts start with `#!/usr/bin/env bash` and `set -euo pipefail`, then source the repo's guard, which exits 2 with a clear message when the running bash is older than the version in the root `.bash-version`. A newer bash passes, so nobody updates a bash that already meets the minimum. Don't use syntax or options newer than the minimum.

3.5.2 Only the laptop setup script may start on the bash 3.2 that macOS ships (`/bin/bash`): when no bash meets the minimum, it installs the current one with Homebrew, then runs itself again with it. That first part uses only bash 3.2 syntax. It is the one script without the guard at the top, listed as exempt in the repo's test that checks every script has it.

3.5.3 CI jobs that run the repo's bash scripts use an image that meets the minimum: `ubuntu-slim` and `ubuntu-24.04` have 5.2, `ubuntu-26.04` has 5.3. At least one job that runs them on pull requests uses an image with 5.2, so CI catches newer syntax. Which image fits each job: `ci-cd.md` 9.10.

3.5.4 The minimum is the bash of `ubuntu-slim`, the cheapest runner. When that image moves to a newer bash, raise the minimum here first, then in every `.bash-version`.

## 4. Input and data

4.1 Validate external input (HTTP bodies, environment variables, third-party responses, files, deep links) at the boundary with a schema, before it reaches business logic.

4.2 Never put personal data, health data, tokens or request bodies in logs, error messages, crash reports, traces or analytics events.

4.3 Dates and times are ISO 8601 everywhere a machine reads them: APIs, events, queues, logs, files, exports and database text columns. A person sees them in their own locale, formatted only in the UI (`ux-ui.md` UX-66).

4.3.1 A moment that happened (created, paid, signed) is in UTC with its offset, in the RFC 3339 form: `2026-12-30T03:46:45Z`. In a database use the native type with time zone. Never a local time without an offset, or an epoch number in a contract.

4.3.2 A date without a time (birth date, due date) is `YYYY-MM-DD` and stays a date type. Never turn it into midnight in UTC: in Chile that shows the day before.

4.3.3 A future event at a local time (reminder, dose, appointment) keeps the local date and time plus the IANA zone (`America/Santiago`), and the UTC moment is calculated from them. Storing only UTC moves the event when the clock changes. Decide in the spec what happens when the person travels.

4.3.4 A duration is ISO 8601 too (`PT8H`, `P7D`), or a number with the unit in its name (`timeoutMs`).

4.3.5 Parse and format with the platform's date library, never by cutting strings. Validate at the boundary (4.1) and reject ambiguous dates such as `03-04-2026`.

4.3.6 Tests fix the clock and the zone, and cover a clock change in Chile, a day boundary and a zone other than the server's.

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

8.3 Existing scripts move to the language 8.1 gives them when they are changed for another reason. A rewrite made only to save CI needs a measurement first: a job that already runs under a minute costs the same after it (`ci-cd.md` 9.11).
