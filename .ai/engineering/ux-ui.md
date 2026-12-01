<!-- Polinom.io shared AI context v1.38.1. Managed centrally; don't edit it here. -->

# UX/UI rules

Apply to every Polinom.io product (web, mobile, design system). The full bilingual policy lives in the company Drive; rule IDs match it. Stack files add platform detail.

## Principles
- UX-01 One primary action per screen; plain language.
- UX-02 Use px-ds components and tokens only; no ad hoc styles. A deviation needs an issue with its reason.
- UX-03 Accessibility is designed in, not added at the end.
- UX-04 No dark patterns: no false urgency, hidden rejection or hard cancellation. Accept and reject controls on consent get equal prominence.
- UX-06 Confirm destructive actions; offer undo when possible. Ask only for data the task needs.

## Usability
- UX-11 Every flow defines its empty, loading, error, success and (mobile) offline states.
- UX-12 Forms: visible labels, validation when leaving a field, errors that say what happened and how to fix it, never clear what the user typed.
- UX-13 Show feedback within 100 ms; show progress when a wait exceeds 1 s.
- UX-14 Customer text in Chilean Spanish; dates DD-MM-YYYY, amounts in CLP.
- UX-16 Core Web Vitals at p75: LCP ≤ 2.5 s, INP ≤ 200 ms, CLS ≤ 0.1.

## Accessibility
- UX-20 Floor: WCAG 2.2 AA on web and its mobile equivalents. Go to AAA where viable: 7:1 text contrast, 44 px targets, plain reading level. Where AAA isn't viable, record why in the PR.
- UX-21 Every colour pair is in px-ds `contrast-pairs.json` and passes in all 4 themes. Never rely on colour alone.
- UX-23 Full keyboard and screen-reader access; visible focus; logical order; semantic HTML first, ARIA only when needed; Flutter `Semantics` on interactive elements.
- UX-25 Text scales to 200% (web reflows at 400% zoom); mobile follows the system font size.
- UX-26 Honour reduced-motion settings; nothing flashes more than 3 times a second.
- UX-28 Video has captions and a transcript.

## Interaction analytics
- UX-30 No events before consent (web GA4, mobile Firebase Analytics; see `tech-stacks.md`).
- UX-31 Events are `<object>_<action>` in snake_case, listed in the repo's event catalogue with the decision they inform and an owner. Parameters come from closed lists; no free text.
- UX-32 Never send personal data, health data, identifying IDs, form content or URLs with identifiers. Health products send navigation and performance events only.
- UX-33 Pseudonymous IDs; shortest practical retention (14 months at most). Remove unused events every 6 months.
- UX-35 Heatmaps and session recording only on the public website and the px-ds site, never in apps: mask every input and text field, ask separate consent, and review the tool (data location, masking, retention) before adding it. Adding it is a dependency, so ask first.

## Health products (extra)
- UX-50 Text at least 16 px/pt, targets at least 48 px, 7:1 contrast on doses, alerts and medicines.
- UX-51 Critical data (dose, schedule, allergy) never relies on colour, icon or sound alone; confirm explicitly before recording or changing it.
- UX-52 Notifications and lock-screen text never reveal a condition or treatment.
- UX-54 Safety flows (dosing, reminders, data deletion) are usability-tested, with older and low-vision users, before release. Use synthetic data.

## Verification
- UX-60 Web CI runs an automated accessibility audit; Flutter tests use `meetsGuideline`; px-ds keeps its contrast and CVD checks. Adding an audit tool is a dependency: ask first.
- UX-61 A UI PR states: states covered, keyboard and screen-reader check, contrast, analytics events added or removed.
- UX-63 An exception to a rule needs an issue with reason, scope, owner and expiry. No exceptions for health contrast or consent.
