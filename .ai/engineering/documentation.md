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
