---
px-visibility: public
---
<!-- Polinom.io shared AI context v2.1.0. Managed centrally; don't edit it here. -->

# Testing guidelines: security

## 1. Scope

1.1 What every change must verify before it merges. Stack-specific test commands live in the stack files. Private repos also read `testing-guidelines-internal.md`, which adds to this file and never relaxes it.

## 2. Always, in CI

2.1 `security / secrets` (gitleaks, full history) and `security / dependencies` (OSV-Scanner; `pnpm audit --audit-level high` in pnpm repos) are required checks. A high or critical finding fails the PR; never bypass or mute it without an issue that records the accepted risk and its expiry.

2.2 Lint and typecheck with the stack's security rules on.

## 3. Per change, written by the author or agent

3.1 Authorization: for every new or changed endpoint, screen or job, at least one negative test (wrong user, missing role, expired session) next to the happy path.

3.2 Input: tests for boundary, malformed and oversized input on anything that parses external data (forms, APIs, files, webhooks, deep links).

3.3 Personal data: fixtures are synthetic only; assert that logs, errors and telemetry don't contain personal data.

3.4 Abuse cases and threat-model mitigations each map to a test, or the PR test plan says why one can't be automated.

3.5 Secrets and config: no test reads real credentials; use fakes or the CI's OIDC role.

## 4. Test plan in the PR

4.1 List what ran (commands and results) and which security cases above apply. Say plainly what was not tested.
