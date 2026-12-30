---
px-visibility: public
px-managed: true
---
# UX/UI rules

## 1. Scope

1.1 Apply to every Polinom.io product (web, mobile, design system). The full bilingual policy lives in the company Drive; rule IDs match it. Stack files add platform detail.

## 2. Principles

2.1 UX-01 One primary action per screen; plain language.

2.2 UX-02 Use px-ds components and tokens only; no ad hoc styles. A deviation needs an issue with its reason.

2.3 UX-03 Accessibility is designed in, not added at the end.

2.4 UX-04 No dark patterns: no false urgency, hidden rejection or hard cancellation. Accept and reject controls on consent get equal prominence.

2.5 UX-05 Follow a px-ds release tag, never a branch, pinned to an exact version; quote token values with their px-ds version; if px-ds and an artifact disagree, px-ds wins. Versioning rules: https://github.com/polinom-io/px-ds/blob/main/docs/versioning.md

2.6 UX-06 Confirm destructive actions; offer undo when possible. Ask only for data the task needs.

## 3. Usability

3.1 UX-11 Every flow defines its empty, loading, error, success and (mobile) offline states.

3.2 UX-12 Forms: visible labels, validation when leaving a field, errors that say what happened and how to fix it, never clear what the user typed.

3.3 UX-13 Show feedback within 100 ms; show progress when a wait exceeds 1 s.

3.4 UX-14 Customer text in Chilean Spanish; dates DD-MM-YYYY, amounts in CLP.

3.5 UX-16 Core Web Vitals at p75: LCP ≤ 2.5 s, INP ≤ 200 ms, CLS ≤ 0.1.

## 4. Accessibility

4.1 UX-20 Floor: WCAG 2.2 AAA on web and its mobile equivalents: 7:1 text contrast, 44 px targets, plain reading level. An exception needs an issue per UX-63 and the owner's confirmation.

4.2 UX-21 Every colour pair is in px-ds `contrast-pairs.json` and passes AAA thresholds (7:1) in all 4 themes. Never rely on colour alone.

4.3 UX-23 Full keyboard and screen-reader access; visible focus; logical order; semantic HTML first, ARIA only when needed; Flutter `Semantics` on interactive elements.

4.4 UX-25 Text scales to 200% (web reflows at 400% zoom); mobile follows the system font size.

4.5 UX-26 Honour reduced-motion settings; nothing flashes more than 3 times a second.

4.6 UX-28 Video has captions and a transcript.

4.7 UX-68 Every action works with a screen reader and with the keyboard. A gesture (swipe, drag, long press) is never the only way to do something. Every screen change defines which element receives the focus.

## 5. Interaction analytics

5.1 UX-30 No events before consent (web GA4, mobile Firebase Analytics; see `tech-stacks.md`).

5.2 UX-31 Events are `<object>_<action>` in snake_case, listed in the repo's event catalogue with the decision they inform and an owner. Parameters come from closed lists; no free text.

5.3 UX-32 Never send personal data, health data, identifying IDs, form content or URLs with identifiers. Health products send navigation and performance events only.

5.4 UX-33 Pseudonymous IDs; shortest practical retention (14 months at most). Remove unused events every 6 months.

5.5 UX-35 Heatmaps and session recording only on the public website and the px-ds site, never in apps: mask every input and text field, ask separate consent, and review the tool (data location, masking, retention) before adding it. Adding it is a dependency, so ask first.

## 6. Health products (extra)

6.1 UX-50 Text at least 16 px/pt, targets at least 48 px, 7:1 contrast on doses, alerts and medicines.

6.2 UX-51 Critical data (dose, schedule, allergy) never relies on colour, icon or sound alone; confirm explicitly before recording or changing it.

6.3 UX-52 Notifications and lock-screen text never reveal a condition or treatment.

6.4 UX-54 Safety flows (dosing, reminders, data deletion) are usability-tested, with older and low-vision users, before release. Use synthetic data.

## 7. Verification

7.1 UX-60 Web CI runs an automated accessibility audit; Flutter tests use `meetsGuideline`; px-ds keeps its contrast and CVD checks. Adding an audit tool is a dependency: ask first.

7.2 UX-61 A UI PR states: states covered, keyboard and screen-reader check, where the focus lands after each screen change (UX-68), contrast, analytics events added or removed.

7.3 UX-63 An exception to a rule needs an issue with reason, scope, owner and expiry. No exceptions for health contrast or consent.

7.4 UX-69 Check visual alignment on the drawn pixels, not only on text or widget boxes: render the real component, measure what is painted and look at the image before you say it is aligned. A test on boxes can pass while the glyphs sit off-centre.

7.5 UX-70 A proposal or PR with visual impact includes a reference image: the current design next to each alternative, with synthetic data only.

## 8. Language and localization

8.1 UX-64 Products ship in the customer's language by default. When the customer's language is not available, fall back to Latin American Spanish (`es-419`) for Spanish-speaking markets and to US English (`en-US`) for the rest. Internal tools may ship in one language.

8.2 UX-65 Every user-visible string lives in the stack's translation files from the first commit, never in code; adding a language adds files, never code changes.

8.3 UX-66 Numbers, currency, dates, times and plurals are formatted by the user's locale through the platform's formatting APIs, never by hand. The UI receives dates in ISO 8601 (`coding-standards.md` 4.3) and shows them in the user's time zone, naming the zone when another one applies. `company-public.md` 2.6 sets the defaults for Chile.

8.4 UX-67 Layouts allow text 40% longer than the source language without truncation or overlap, and never place text inside images. Check the longest supported language before merging a UI PR.
