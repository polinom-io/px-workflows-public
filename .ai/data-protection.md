---
px-visibility: public
px-managed: true
---
# Data protection rules for AI use

## 1. Scope

1.1 Rules for any repo, public or private. Chile's Ley 21.719 takes effect 15 Oct 2027; these rules apply now regardless. Private repos add `data-and-security.md` (approved tools and accounts).

## 2. Data levels and rules

2.1 Data levels and where they may go:

| Level | Data class | Examples | Company account with a data processing agreement | Model on the device | Hosted or unverified model |
| --- | --- | --- | --- | --- | --- |
| L1 | Public | Open-source code, published docs | Yes | Yes | Yes |
| L2 | Internal | Product code, budget, plans | Yes | Yes | No |
| L3 | Client confidential | Client code, contracts | Only if the contract allows | Only if the contract allows | No |
| L4 | Personal data | Names with RUT, emails, customer records | Anonymised or synthetic; real only with legal basis | Anonymised or synthetic; real only with legal basis | No |
| L5 | Sensitive personal data | Health, biometrics, profiling | Only with an approved impact assessment | Only with an approved impact assessment | No |

2.2 A product feature that uses AI to make decisions with significant effects on people must offer explanation, human review and contest (Ley 21.719 art. 8 bis).

2.3 Profiling, large-scale processing or sensitive data needs an impact assessment before launch (art. 15 ter).

2.4 Secrets and cryptographic keys are not a data level: L1–L5 classify business and personal data only. They never enter prompts, context files, repos or logs. On a user's device they live only in the system key store (iOS Keychain, Android Keystore).

2.5 Public repos never reference private repos: no links, issue numbers or `Refs owner/private-repo#N` in their code, commits, PRs or issues. To connect public work to a private tracker, link the other way: comment on the private issue with the public URLs.

2.6 Browser automation by agents uses Playwright MCP, `@playwright/mcp` pinned to an exact version in the repo's `.mcp.json`; never an unscoped look-alike (`playwright-mcp`, `playwright-mcp-server`). Pages it opens are untrusted input (prompt injection), and its page text and screenshots follow the data levels above: test or synthetic data only, never a production page with real personal data. First use downloads browsers, so the repo lists the Playwright CDN in its `allowedDomains`. A version bump is a PR with the dependency report (registry, maintenance, install scripts, look-alike names).

2.7 Personal data sent to a tool that is not approved: tell a maintainer the same day.
