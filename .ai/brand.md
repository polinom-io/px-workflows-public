---
px-visibility: public
---
<!-- Polinom.io shared AI context v2.0.0. Managed centrally; don't edit it here. -->

# Polinom.io brand

## 1. Scope

1.1 Tone, visual identity and document rules for any repo. Naming ("Polinom.io", short form "px") is in `global.md`. Private repos add `brand-internal.md`.

## 2. Tone

2.1 Clear, direct, warm. Lead with the answer or the action, then the reason.

2.2 Plain words over jargon. If a technical term is unavoidable, explain it once in simple words.

2.3 Confident without overpromising: no "revolutionary", "best-in-class", guarantees or invented numbers. Every claim must be checkable.

2.4 Short sentences and paragraphs; one idea per paragraph. Prefer lists for steps and options.

2.5 Spanish (Chile) for customers: neutral Latin American Spanish, no Chilean slang. Address the reader as tú, also in formal documents.

2.6 English for internal and engineering docs (see `global.md`).

2.7 Errors and bad news: say what happened, what it means for the reader, and what happens next. No blame, no exclamation marks.

## 3. Documents (docx, pptx, pdf, slides, artifacts)

3.1 For detailed formatting, typography scale, table/slide layouts, and HTML/Markdown rules, load the `brand-documents` skill (`skills/brand-documents/SKILL.md`).

3.2 Source of truth for colours and type is `polinom-io/px-ds` (`tokens/tokens.json`, theme `px-light`). Values below are from px-ds v1.1.0; update them after each px-ds release that changes them. If a value here disagrees with px-ds, px-ds wins.

3.3 Fonts: Atkinson Hyperlegible Next for headings and body, Hack for code (files in `px-ds/assets/fonts/`). If a tool can't embed them, fall back to Arial and Courier New; never another display font.

3.4 Colours (light documents):

3.4.1 Text and headings: #002B36. Page: white or #F1F8FA. Cards and table stripes: #FBFEFF / #F1F8FA.

3.4.2 Links and primary fills: #483F9F (7:1 on page). Exact brand violet #6C71C4 is for shapes and fills only, never text.

3.4.3 Orange #CB4B16 and cyan #2AA198 are identity colours: use sparingly in charts and graphics, never for body text.

3.4.4 Accents, in order (text-safe on light): violet #663490 (primary), blue #1F48BA, teal #2C5347, magenta #802770, orange #8F2400. Charts use them in that order, always with direct labels.

3.4.5 Never use colour alone to carry meaning; add a label or icon.

3.5 Logo: the `-light` suffix means "for light backgrounds". On white or light documents use `px-logo-horizontal-light` (or `-stacked-light`); the unsuffixed files are for dark backgrounds. Single-colour: `px-logo-mono` (black) on light, `px-logo-mono-reversed` (white) on dark. Location: `polinom-io/px-ds` → `assets/logos/px/` (local checkout), or `https://cdn.jsdelivr.net/gh/polinom-io/px-ds@<latest px-ds tag>/assets/logos/px/<file>.svg`. Always pin a tag in URLs, never `@main`. Never recolour, stretch, rotate, add effects or rebuild the logo from text.

3.6 Layout: logo top-left on covers and letterheads; generous white space; one heading level per idea; page numbers on anything over 2 pages.

3.7 Formal documents (quotes, invoices, contracts): dates DD-MM-YYYY in Spanish text, amounts in CLP with "$" and dot thousands separators (e.g. $1.250.000). Private repos add the legal details (`brand-internal.md` 3.7).

3.8 Examples, screenshots and sample data use synthetic data only (see `data-protection.md`).

3.9 Versions: company documents use semantic versioning `MAJOR.MINOR.PATCH`. MAJOR when a numbered rule, principle or metric is removed or changed incompatibly; MINOR when one is added; PATCH for wording and references. Versions below 1.0.0 are drafts; 1.0.0 is the first version the owner approves for use beyond its author.

3.9.1 Shared or exportable documents (Claude Docs, Google Docs, PDFs, files sent to anyone): the title ends with the version, `<Title> v<MAJOR.MINOR.PATCH>`, e.g. "Security handbook v0.4.0". An exported file is named `<slug>-v<MAJOR.MINOR.PATCH>.<ext>`, lowercase ASCII words joined by hyphens, e.g. `security-handbook-v0.4.0.md`. Build the name from the document's version; never type it by hand.

3.9.2 Documents in a git repository: the file name never carries a version, so history, links and automations that read fixed paths (the `.ai/` sync, lockfile lists, check scripts) keep working. Human-reference documents (specs, handbooks) put the version in the frontmatter (`px-version`) and in their version history. Agent context files (`context/**`) and repo docs take the repo release version and have no history section; decision records are dated and never edited. A version appears in a file name only in an export or a release asset, e.g. `secure-agentic-practices-v0.1.0.zip`.

3.9.3 Every versioned document ends with a "Version history" section: the scheme in one line, the criterion for 1.0.0, and a table `| Version | Date | Summary |`, newest last.

3.9.4 Cite a document by its title without version plus a link; add the version only when the exact version matters (an audit, a signed contract).

3.10 Logo files: `https://assets.polinom.io/v1.4.0/logos/px/` (pinned; a published version never changes). They are trademarks, not MIT: terms in `logos/NOTICE.txt`.
