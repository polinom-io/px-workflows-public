---
px-visibility: public
---
<!-- Polinom.io shared AI context v2.1.0. Managed centrally; don't edit it here. -->

# Authentication rules for products

Baseline for every Polinom.io product (web, mobile, API) that signs users in. Decided 2026-12-03. A product that needs to deviate records an owner decision on its tracking issue first.

## 1. Sign-in

1.1 WebAuthn (passkeys) is the standard sign-in method, from day 1.

1.2 Users without WebAuthn support sign in with a one-time code sent to their verified email, or with a password under section 3.

1.3 Never SMS or phone calls as a factor or a recovery method.

## 2. Account recovery

2.1 Lost passkey: a one-time code to the verified email, valid 10 minutes and single use, that only allows registering a new passkey.

2.2 After a recovery, revoke every session and refresh token and notify the email address.

2.3 Rate-limit code requests and attempts per account and per IP.

## 3. Passwords (fallback only)

Rules on top of NIST SP 800-63B rev. 4.

3.1 User-chosen passwords:

3.1.1 Minimum 16 characters, even with MFA; accept at least 128 characters and any Unicode.

3.1.2 No composition rules and no periodic rotation; force a change only on evidence of compromise.

3.1.3 Reject passwords found in breach lists (Have I Been Pwned range API, k-anonymity: only the first 5 hash characters leave the server) and passwords below zxcvbn score 4.

3.1.4 Hash with Argon2id, m=64 MiB, t=3, p=1, plus a pepper kept in the cloud provider's KMS, never in the database or the repo.

3.1.5 Rate-limit attempts with growing backoff; never reveal whether the account exists.

3.2 Generated passwords (service accounts, internal tools): random, 24 or more characters, from the password vault.

3.3 Post-quantum: Grover's algorithm at most halves the effective strength of an offline guess and does not run well against memory-hard hashes, so length plus Argon2id is the defence; composition rules add nothing. Guessing aided by AI targets human patterns, which the length, breach-list and zxcvbn checks address.

3.4 Target: remove passwords from a product once WebAuthn covers 95% or more of its active users.

## 4. Sessions

4.1 Web: cookie `HttpOnly`, `Secure`, `SameSite=Lax`; 30 minutes of inactivity and 12 hours at most.

4.2 Mobile: access token of 15 minutes or less; rotating refresh token with reuse detection (a reused token revokes the whole family); 30 days at most.

4.3 Re-authenticate with WebAuthn before sensitive actions: changing email or authenticators, payments, exporting personal data, deleting the account.

## 5. Administrative accounts

Staff, backoffice and customer accounts with an admin role.

5.1 Phishing-resistant only: WebAuthn with a hardware key or a synced passkey; never email codes or passwords as a factor.

5.2 Two authenticators registered per admin.

5.3 Polinom.io staff sign in through Google Workspace SSO, whose 2-Step Verification uses security keys.

5.4 Sessions of 8 hours at most.

5.5 Every admin action goes to an audit log.
