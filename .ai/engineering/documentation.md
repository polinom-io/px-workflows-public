---
px-visibility: public
px-managed: true
---
# Documentation

## 1. Scope

1.1 Before writing, decide who reads the document: a person, an agent on demand, or an agent in every session. The reader decides the index: section 2 for people, section 3 for agents. When both read it, follow section 2.

1.2 Numbering follows `global.md` 2.8.

## 2. Documents people read

2.1 README, handbook, guide, spec or roadmap with four or more `##` sections: right after the introduction, a line `**Contents**` and a numbered list with one link per `##` section, in order, with the section's number and title (`1. [Setup](#1-setup)`).

2.2 With more than 12 sections, group the links by topic: a table with one row per topic (topic, links), at most seven topics. The sections keep their numbers and order.

2.3 Describe files and folders in a table (path, purpose), not a list. Use a tree in a code block only when the hierarchy is the point and each note fits on one line.

## 3. Documents agents load

3.1 Read on demand and over 100 lines: one line after the title, `Sections: 1 Scope; 2 Secrets; 3 Dependencies`, without links, so an agent that reads only part of the file knows what else it holds.

3.2 Loaded in every session (`AGENTS.md`, `CLAUDE.md`, and what they import): no index. When one grows, move what only some tasks need to a file read on demand, with its trigger.

3.3 Headings name their content, so a search finds them: "Commit signing", not "Notes".

## 4. Maintenance

4.1 A PR that adds, renames or removes a section updates the index in the same change, and you check that every link opens its section.

4.2 Existing documents get their index when next changed. Generated files (`CHANGELOG.md`) and dated decision records never get one.

## 5. Links

5.1 In a roadmap, and in any document you deliver (repo file, Drive, artifact or temporary file), every issue, PR, file or document you cite is a link, in tables too: `[#12](https://github.com/<org>/<repo>/issues/12)`. GitHub turns a bare `#12` into a link in issues, PRs and comments, but not in files.

5.2 Issues, PRs and other repos: full URL, and the repo in the text when it is not the document's own (`[<repo>#12](…)`; in a roadmap's `Tracking:`, `[<org>/<repo>#12](…)`). Files of the same repo: relative link. In a document that lives outside the repo, use the full URL for files too.

5.3 A public document never links to or names a private repo, issue or document (`global.md` 2.6): leave the reference out.

5.4 Existing documents get their links when next changed. Generated files and dated decision records stay as they are.

## 6. Where each document lives in `docs/`

6.1 Choose the folder by the question the document answers. Create a folder only with its first document. Every product or platform repo aims for the first two rows; the rest are optional.

| Path | Answers | File name |
| --- | --- | --- |
| `docs/architecture.md` | How the system is today, in full; `.ai/project-overview.md` keeps only a summary and a link | One file |
| `docs/adr/` | Why it is built that way (`architecture.md` section 10) | `NNNN-title.md` |
| `docs/specs/` | What each part does, and how | `NNNN-title.md`, or the repo's own ids (component, service) |
| `docs/diagrams/` | How something works, for several documents at once | `title.md` |
| `docs/policies/` | Which controls are required | `title.md` |
| `docs/decisions/` | What was decided, when it is not architecture: exceptions, processes, product | `YYYY-MM-DD-title.md` |
| `docs/runbooks/` | Which steps to follow | `title.md` |
| `docs/records/` | What we keep on record: registers, inventories | `title.md` |

6.2 When a subject fits in one file, use the file instead of the folder (`docs/specs.md`, `docs/security.md`).

6.3 A diagram that explains one document stays inside it. Use `docs/diagrams/` when several documents need it or it stands on its own, always as Mermaid with a short explanation.

6.4 Keep existing names and ids that code, scripts or other repos use; don't rename a document only to fit the table. When you move one, update its links in the same PR.

6.5 AI-DLC repos: `aidlc/` holds work in progress and the framework manages its paths, so never move or edit them to fit this rule. What stays true after an intent goes to `docs/`; its ADRs follow `architecture.md` 10.10.
