---
px-visibility: public
---
<!-- Polinom.io shared AI context v3.0.2. Managed centrally; don't edit it here. -->

# Testing guidelines: security

## 1. Scope

1.1 What every change must verify before it merges. Stack-specific test commands live in the stack files. Private repos also read `testing-guidelines-internal.md`, which adds to this file and never relaxes it.

## 2. Always, in CI

2.1 `security / scan` is a required check: Betterleaks over the full git history and OSV-Scanner over every lockfile (fails at CVSS 7 or higher), as two steps of one job. pnpm repos also run `pnpm audit --audit-level high` in their stack CI (`ci-node.yml`), which `ci / gate` requires. A high or critical finding fails the PR; never bypass or mute it without an issue that records the accepted risk and its expiry.

2.2 Lint and typecheck with the stack's security rules on.

2.3 A secrets-scan false positive goes into `.gitleaksignore` only after a person has reviewed it: one fingerprint per entry, with a comment above it giving the date, the reason and who reviewed it (a role). Never ignore a whole path or rule, and never rewrite history for a false positive. A real secret is rotated first (`global.md` 2.2), then removed.

2.4 The secrets scan reads the full history of the checked-out ref on pull requests and pushes, and every ref on the weekly run. A finding in older history therefore turns every PR red, not only `main`: fix it the same day (2.3) rather than merging around it.

## 3. Per change, written by the author or agent

3.1 Authorization: for every new or changed endpoint, screen or job, at least one negative test (wrong user, missing role, expired session) next to the happy path.

3.2 Input: tests for boundary, malformed and oversized input on anything that parses external data (forms, APIs, files, webhooks, deep links).

3.3 Personal data: fixtures are synthetic only; assert that logs, errors and telemetry don't contain personal data.

3.4 Abuse cases and threat-model mitigations each map to a test, or the PR test plan says why one can't be automated.

3.5 Secrets and config: no test reads real credentials; use fakes or the CI's OIDC role.

## 4. Test plan in the PR

4.1 List what ran (commands and results) and which security cases above apply. Say plainly what was not tested.
