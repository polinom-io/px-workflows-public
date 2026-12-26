# px-workflows-public roadmap

Planned initiatives and ideas for the shared GitHub Actions workflows of this repo.

## 0. About this roadmap

0.1 Scope: work that lands in this repo. This file holds the plan and the decision points; detailed progress lives in each tracking issue. Items are only added at the end and never renumbered.

0.2 Statuses. The list is closed: it changes only in the organization's shared engineering rules.

| Status | Meaning | Needs |
|---|---|---|
| `idea` | Written down; nobody has decided to do it | One line of scope |
| `planned` | The owner decided to do it; no work done yet | The owner's decision and a tracking issue |
| `active` | Work is under way | A merged PR or progress in the issue |
| `on-hold` | Work was done and then we chose to stop | The date, what is done and what it waits for |
| `done` | Finished | The date and a link to the result |
| `dropped` | Will not be done, or another item covers it | The date and the reason |

0.2.1 The tracking issue mirrors the status: `planned`, `active` and `on-hold` are open issues with the labels `roadmap` and `status: <status>`; `done` is closed as completed; `dropped` is closed as not planned. An `idea` needs no issue. When they differ, this file wins.

0.2.2 Blocked is a mark next to the status, for a `planned` or `active` item we want to go on with but someone must act first; if we chose to stop, it is `on-hold`, not blocked: a line `Blocked by: <action>, <who>, <YYYY-MM-DD>.` below the status line and the label `blocked` on the issue, always both.

0.3 External dependencies: none.

0.4 Delegation: an item belongs to the roadmap of the repo where the work lands, and its status is kept only there. This repo is public, so it never names a private repo: a dependency on one is recorded only on the private side.

## 1. Roadmap and label sync workflow

Status: idea. Tracking: none yet.

1.1 Scope: a reusable workflow that keeps the statuses in a repo's `ROADMAP.md` and the labels of its tracking issues aligned.

1.2 Steps:

1.2.1 On a pull request: fail on a status outside the closed list (0.2), on a `planned`, `active` or `on-hold` item without its tracking issue, and on an unknown `status:` label.

1.2.2 On merge to `main`: copy each status to the label of its issue.

1.2.3 When someone edits a label by hand: restore it from `ROADMAP.md`.

1.3 Known limits:

1.3.1 A private repo pays at least one billed minute per run.

1.3.2 The workflow token can't read issues in other repos, so each item's issue must be in the same repo as its roadmap.

1.4 Decision point: once the manual check has been in use for a while, decide whether the automation is worth its CI cost.
