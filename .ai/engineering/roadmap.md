---
px-visibility: public
px-managed: true
---
# Roadmap, priorities and statuses

Items keep the numbers they had in `development-workflow.md`, so a citation of that file with one of these numbers means this text. 13.4 stays there.

## 13. Roadmap

13.1 Every repo has a `ROADMAP.md` at its root with its planned initiatives, pilots and ideas. Org-wide or cross-repo items go in the `ROADMAP.md` of the shared AI context repository.

13.2 Item format: `## N. Title`, then a line `Status: <status>. Tracking: [#<issue>](<url>).`, adding only the fields that apply: `Priority:` (high, medium, low), `Owner:` (a role), `Depends on:` (items or issues), `Delegated to:` (repo and item), `Source:` (link and read date). Then numbered `N.k` and `N.k.j` steps: scope, steps, guardrails, decision point. Items are only added at the end and never renumbered (global rule 2.8).

13.3 Status is one of: `idea` (nobody has decided to do it), `planned` (the owner decided; no work done), `active` (work under way), `on-hold` (started, but nobody works on it now: give the date, what is done and what it waits for, such as a decision, a date or a free slot under 13.12.2), `done` (date and link to the result), `dropped` (date and reason). Update it when the item starts, stops, ends or is dropped. An old `proposed` reads as `planned` if the owner decided it and as `idea` if not; correct it when you next edit the item. The list is closed: a status is added, renamed or removed only by a PR to the shared AI context repository that changes this rule, its check script and the labels together, never by creating a label or writing a new word in a `ROADMAP.md`.

13.5 `planned`, `active` and `on-hold` need a tracking issue, and only the owner moves an `idea` to `planned`. Never use `planned` when part of the work is done: that is `active` or `on-hold`. Detailed progress lives in the issue; the roadmap holds the plan and the decision points.

13.6 Quarterly review: the repo owner reviews every `idea`, `planned` and `on-hold` item each quarter and moves it on, or to `dropped` with a reason. Record the review as a dated comment on the repo's tracking issue.

13.7 File layout, in this order: `# <repo> roadmap`; one line on what the file plans; the contents list (`documentation.md` 2.1 and 2.2); `## 0. About this roadmap` with 0.1 scope, 0.2 the status table, 0.3 external dependencies (item, repo, what it waits for) and 0.4 delegation; then the items from `## 1.` on. Section 0 is only for the roadmap itself, so items keep their numbers.

13.8 Delegation: an item belongs to the roadmap of the repo where the work lands, and its status is kept only there; the item that hands it over says `Delegated to:`. Work across several repos keeps one parent item in the shared AI context repository, with the decision point. A public repo never names a private one: record that dependency only on the private side.

13.9 Roadmap and labels must match. The tracking issue of a `planned`, `active` or `on-hold` item is open with the labels `roadmap` and `status: <status>`; `done` closes it as completed and `dropped` as not planned; an `idea` has no `status:` label. A PR that changes a status changes the label in the same session and is not ready to merge until both match: run the shared AI context repository's `scripts/check-roadmap-labels.py` from the repo root and put its result in the test plan. When they differ, `ROADMAP.md` wins. The organization's roadmap Project shows these issues with one view per label; never edit its Status field.

13.10 Blocked is not a status. When we want to go on with a `planned` or `active` item but someone must act first, keep its status, add the label `blocked` to its tracking issue and add a line of its own below the status line: `Blocked by: <action>, <who>, <YYYY-MM-DD>.`, with a role as who and the day it got blocked as the date. Remove both when the action is done. The check of 13.9 fails when only one of them is there. An issue outside the roadmap can carry the label too, with the same line in a comment; no check covers that one. If nobody works on it now, the item is `on-hold` and never `blocked`. Waiting for a date or for work already under way is a dependency (section 0.3 of the roadmap), not a block.

13.11 Repos that use AI-DLC keep its files as the source of truth, and the roadmap connects to them at one point, the intent:

13.11.1 Each intent has one issue, labelled `aidlc-intent`, created by the repo's AI-DLC issue sync, never by hand. The sync gives it an assignee when it creates it (`development-workflow.md` 6.5). When the intent is done the sync only says so in a comment; a person closes the issue with the PR that moves the roadmap item to `done` (13.9). The issues of its stages, approvals, units and bolts are its sub-issues.

13.11.2 The roadmap item's `Tracking:` names the intent issue, and only that issue carries `roadmap`, `priority:` and `status:`. The other synced issues inherit from it: never label them by hand, and never use one as the tracking issue.

13.11.3 The sync never removes a label and never sets `roadmap`, `priority:`, `status:` or `blocked`: people change them as 13.9 and 13.10 say. Progress comments go on the intent issue.

13.11.4 When an AI-DLC flow and a rule of this section conflict, stop and propose the change to the rule or to the sync. Don't work around it with extra issues or labels.

13.12 Priority and focus. Every open issue without a parent, in the roadmap or not, has one `priority:` label (`high`, `medium` or `low`) and one `status:` label; the tracking issue of an `idea` has only the priority. A sub-issue takes both from its parent unless it has its own. A permanent tracker, which only collects unrelated follow-ups, has neither, and its sub-issues have their own.

13.12.1 At most 5 open issues in the organization have `priority: high`. To raise one, lower another.

13.12.2 `status: active` has two limits: at most 10 issues per collaborator, counted by assignee across the organization, and at most 3 per repo. A shared admin account is not a collaborator: never assign it an `active` issue. Two kinds don't count: issues with `blocked`, and AI-DLC intents (13.11), at most one active per repo. A started issue without a slot under both limits is `on-hold`, waiting for a free slot. Worktrees have their own limit (`development-workflow.md` 4.6): they count PRs in progress, not initiatives.

13.12.3 Choose the next task in this order: what is `active` and not `blocked`, then the oldest `high` that is not `blocked`. Before making an issue `active`, count the ones its assignee has and the ones in its repo (13.12.2); if either limit is reached, ask the user which one stops.

13.12.4 Weekly review: a `high` issue with no progress comment in 14 days is taken, lowered or closed.
