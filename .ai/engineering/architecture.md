---
px-visibility: public
px-managed: true
---
# Architecture rules

## 1. Scope

1.1 Read before designing or reviewing the structure of a product, API, agent or app. Style and tooling are in `coding-standards.md`; stack files add platform detail and win over this file where they are more specific.

## 2. Principles

2.1 Dependencies point inward: UI and frameworks, then use cases, then domain. Domain code (entities, value objects, business rules) imports no framework, database, HTTP or UI package.
2.2 Side effects (storage, network, clock, ids, model calls) sit behind interfaces the inner layer owns; implementations live at the edge and are assembled in one composition root.
2.3 One use case per user-visible action. A use case orchestrates and sets the transaction boundary; it holds no UI or storage detail.
2.4 Organise by feature, not by technical type. A feature exposes a small public surface; other features import only that.
2.5 Add a layer, abstraction or pattern only when a second consumer needs it. A second architecture in the same app needs a PR to this file or to the stack file.
2.6 When a structure, boundary or data flow changes, update `docs/architecture.md` in the same PR (while the repo doesn't have it, the architecture section of `.ai/project-overview.md`).

## 3. Repo roles

3.1 **Platform monorepos:** web, Flutter app and backend in one repo. Each part follows its stack file; shared code goes in a package, not copied between apps.
3.2 **Reference and showcase repos** (iOS reference architecture, serverless API showcase): they define the pattern other projects copy. Keep them minimal, current and fully documented; a change there is a change to the standard.
3.3 **Design system (px-ds):** the only source of design tokens for every platform (`web.md`, `flutter.md`).

## 4. Web apps and sites

4.1 Static output first. Server logic lives in endpoints or server routes; components never hold secrets or call third-party APIs that need them.
4.2 Components reach data through one client module, not through scattered `fetch` calls. Share the request and response types (schema) between client and server.
4.3 Sign-in state and authorization are decided on the server; the client only reflects them.

## 5. APIs and backends

5.1 Contract first: write or update the schema (OpenAPI or equivalent) before the handler. A breaking change is a new version, never an edit in place.
5.2 Handlers stay thin: parse and validate, call a use case, map the result to a response. Business rules never live in a handler.
5.3 One handler per function, infrastructure as code next to the code, least-privilege IAM per function.
5.4 Deploy from CI with OIDC, never from a laptop. Configuration and secrets follow `coding-standards.md` section 2.
5.5 Handlers are stateless. Any write a client or queue may retry takes an idempotency key. Every outbound call has a timeout and bounded retries with backoff.
5.6 Check authorization on every endpoint and on every object it touches, not only that the caller is signed in.
5.7 One error shape for the whole API, with no internals (stack traces, SQL, hostnames). List endpoints paginate and cap their page size.
5.8 Schema changes are backward compatible: expand first, migrate, then contract in a later release.

## 6. Mobile apps

6.1 Screens hold no business rules. State holders (BLoC, view model) call use cases; repositories hide network and storage; each stored field maps to a data level (`flutter.md`, auditable storage).
6.2 Every network call has a timeout and a typed failure the screen renders. Never block the main thread.
6.3 Old app versions stay in the field. Keep the API compatible with every supported app version and check a minimum version at start-up, so an unsafe version can be forced to update.

## 7. AI features and agents in products

7.1–7.9 Moved to `ai-agents.md` section 7 (same numbers).

## 8. Telemetry (OpenTelemetry)

8.1 Telemetry (how the system behaves) is separate from analytics (what people do); both follow the personal-data rules in `tech-stacks.md` section 5.
   8.1.1 Instrument with OpenTelemetry APIs and SDKs and export over OTLP, so the telemetry backend can change without touching code. Vendor agents or SDKs only as an exporter or collector, never as the instrumentation API.
   8.1.2 Backend first: traces and metrics for every request, with trace context propagated across services (W3C Trace Context). On AWS Lambda, use the OpenTelemetry Lambda layer or ADOT.
   8.1.3 Clients (web, Flutter, Android, iOS): use the OpenTelemetry SDK for that language where it is stable enough; check its maturity before adopting it and record the decision in the stack file.
   8.1.4 Follow OpenTelemetry semantic conventions for names and attributes. Never put personal data, health data, tokens or request bodies in spans, metrics, logs or attributes; set `service.name` and `deployment.environment` on every service.

## 9. Agent autonomy

9.1–9.6 Moved to `ai-agents.md` 6.1–6.6.

## 10. Architecture decision records (ADRs)

10.1 Write an ADR when a decision defines the structure of a system (components, boundaries, contracts, platform, or where data and identity live) and is costly to reverse. Policies, processes, temporary exceptions and routine changes are not ADRs.

10.2 Before proposing a change of that kind, read the ADRs in `docs/adr/` that apply. If your proposal conflicts with an accepted one, say so and stop; never work around it.

10.3 One decision per file, `docs/adr/NNNN-kebab-case-title.md`, in English. `docs/adr/README.md` is the index and the only place that assigns numbers (four digits, never reused): add the row in the same PR as the ADR, after checking open PRs. Create both with the first ADR.

10.4 Frontmatter: `number`, `title`, `status`, `date` (YYYY-MM-DD) and `decision-makers` (roles, never people). The H1 is `# ADR-NNNN: <title>`.

10.5 Sections, in the MADR order: 1 Context and problem statement; 2 Decision drivers; 3 Considered options (at least two, all real); 4 Decision outcome, with 4.2 Consequences (each one `Good:` or `Bad:`, at least one `Bad:`) and 4.3 Confirmation (the test or policy that verifies it, or `Pending: <unit>` or `None yet`; never invent one); then, optional, Pros and cons of the options and More information.

10.6 Statuses: `proposed`, `accepted`, `rejected`, `deprecated`, `superseded by ADR-NNNN`. Agents create ADRs as `proposed`; only a decision maker named in the ADR accepts it.

10.7 Once an ADR is accepted in `docs/adr/`, never rewrite the decision; fix only typos and links. To change it, write a new ADR and mark the old one as superseded, with links both ways.

10.8 It reads in about three minutes. ADRs say why and specs say what and how: link, don't copy. Mark unverified facts "to validate" and missing data as a TODO comment; never invent options, figures or sources.

10.9 In a public repo, an ADR holds nothing internal and never names a private repo or document.

10.10 AI-DLC repos: the framework keeps the ADRs of an intent in its `decisions.md`, which wins while the intent is open; never edit it to add pointers, because reviews cover its content. The index assigns its numbers too, so gaps in `decisions.md` are expected. When the intent closes, or before a second one starts, promote the ADRs that meet 10.1 to `docs/adr/` (never to `docs/decisions/`, whatever the framework suggests), each with a line `Formerly: <intent date>-ADR-NNN` (for example `Formerly: 261026-ADR-015`). From then on `docs/adr/` wins.
