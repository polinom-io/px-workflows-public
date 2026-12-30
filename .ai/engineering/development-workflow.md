---
px-visibility: public
px-managed: true
---
# Development workflow

## 1. Repository Structure

Moved to `setup.md` with the same numbers. Read a file of `.ai/` when its trigger in AGENTS.md applies, before you start that work.

## 2. Commits and PRs

2.1 Conventional Commits 1.0.0: `<type>(<scope>)!: <subject>`; subject imperative, lowercase, no period, ≤ 72 chars, English.

2.2 Types: feat, fix, perf, refactor, docs, test, build, ci, chore, style, revert. `!` or `BREAKING CHANGE:` = major.

2.3 Squash-merge only. The PR title must be a valid conventional commit; branch commits are free-form.

2.4 One logical change per PR. If the title needs "and", split it.

2.5 The PR body follows the org pull request template: `## Summary`, `## Test plan` (never empty; say what was not tested), `## Checklist` with every item, and the optional `## After merge` (when someone must act manually), `## Notes` and `## Not in this PR`, then `Refs #N` / `Closes #N` when an issue tracks the work. Tick a checklist item only when true and link its evidence when one exists (CI run, scan, screenshot); mark one that doesn't apply "n/a" with a reason. `gh pr create --body` skips the template: fetch it first (`gh api repos/polinom-io/.github/contents/.github/pull_request_template.md`) and copy its sections and checklist items word for word; the pr-standard check matches each item by keyword. Write the body to a file and pass `--body-file` (gh api: `-F body=@<file>`); a Claude Code hook runs the pr-standard checks first and blocks a non-compliant title or body: on laptops set up with the shared Polinom.io AI context, and in every synced repo through `.claude/settings.json` and `.claude/hooks/px/`, so cloud sessions get it too. Where no hook runs (other agents, repos not synced), run the same checks yourself before creating or editing the PR: `title_problems()` and `body_problems()` from the shared context's `scripts/hooks/check-pr-standard.py` must both return nothing. Bots (release-please, context sync, Dependabot) are exempt.

2.6 Build every link in a PR, issue or message from `git remote -v`, `gh` output or verified IDs, never from names seen in the chat.

2.7 The checked rules (types, title pattern and length, required and optional sections, checklist keywords and messages) live in one file, px-workflows-public `schemas/pr-standard.json`; the `pr-standard / check` workflow and the laptop hook (a pinned copy in `scripts/hooks/pr-standard.json`) both read it. Change a rule there, never in this file or the hook.

## 3. Branches

3.1 `main` is the only long-lived branch. Never create `develop`, `qa`, `staging` or `release` branches, or merge one branch into another to promote changes.

3.2 Work branches are short-lived (days, not weeks), named `<type>/<slug>` with a Conventional Commits type, and deleted on merge. The org blocks branch names with other prefixes.

3.3 Releases are release-please tags cut from `main`; environments deploy from `main` through GitHub environments, never from a branch per environment.

3.4 Repos allow squash merge only (merge commits and rebase merges off), with the PR title as the squash commit title.

## 4. Parallel agent sessions

4.1 One agent session per working folder. A second session on the same repo runs in its own git worktree (Claude Code: `claude --worktree <slug>`, created under `.claude/worktrees/`, which must be gitignored). Never a second clone, and never switch branches in a folder another session is using.

4.2 A branch is checked out in one worktree at a time (git enforces it). Before pushing, rename the worktree branch to `<type>/<slug>` (`git branch -m`): the org blocks other prefixes, including Claude Code's default `worktree-<name>`.

4.3 Disk: worktrees share the repo's object store, so each costs only its checkout plus dependencies. Install with pnpm (shared store, hard links) and fvm's shared SDK cache; never copy `node_modules` or build output between worktrees.

4.4 Never list secrets in `.worktreeinclude`; set up each worktree's environment the same way as the main checkout.

4.5 Start each session in the root folder of the repo the work belongs to (a worktree of it under `.claude/worktrees/` counts; in a monorepo, the root, not a subfolder), so that repo's AGENTS.md, `.ai/` rules and settings load. Read-only queries across repos are fine from any session; to change another repo, hand off a prompt to a session in that repo, or for a one-line mechanical change use a worktree of it after reading its AGENTS.md. Org-wide work runs from the infrastructure repo.

4.6 Remove a worktree when its PR merges (`git worktree remove <path>`, then `git worktree prune`); keep at most 3 per repo.

4.7 Clean up only what this session created: list the branches and worktrees you will delete by name first. Any other ref belongs to another session: report it and ask; never run `git branch -D` or `git worktree remove` on it.

4.8 Before every commit or push, check where you are (`pwd`, `git branch --show-current`) and pass explicit paths (`git -C <path>`). A session's working directory may not be the checkout you think, and `git add -A` there commits other sessions' files.

4.9 Each work branch has one owner: the session that created it, named by `Agent-Session` in the PR body. Only the owner pushes to it. Any other session, event agent or reviewer comments on the PR, messages the owner, or opens a PR against that branch from its own.

4.10 Ownership moves only through a PR comment by the current owner after its last push: `handoff to <session id>`. The new owner fetches before its first commit. Treat an owner you can't reach as active, and ask the human.

4.11 Update a branch from `main` only when GitHub shows a conflict; a PR that is merely behind `main` stays as it is, because the squash-merge applies its diff to the current `main`. On a conflict the owner runs `git fetch origin && git merge origin/main`, resolves, tests, commits signed and pushes. When that merge would bring in a lot, or the PR has no review yet, recreate instead: a new branch from `origin/main` with the same diff, a new PR, and the old one closed with "Superseded by #N".

4.12 Never use "Update branch", "Resolve conflicts" or `gh pr update-branch`, never `git pull` from `main` into a work branch, and never rebase or force-push a pushed branch: a ruleset rejects the force-push. To clean its history, recreate the branch (4.11).

4.13 Subagents, local models and other delegates return diffs or drafts and never commit: the owner reviews, tests and commits. Delegates that write in parallel get one worktree each, on disjoint paths.

4.14 Before editing a file, check whether another open PR changes it; if so, wait for that PR or agree the order with its owner. On a conflict in a generated file, take `main`'s version and regenerate it, never merge it by hand.

4.15 No stacked PRs: every branch starts from `main`, and one that needs another waits for it to merge.

4.16 A PR without conflicts whose required check is missing because it was renamed on `main`, or fails only because of a defect already fixed on `main`: its owner closes and reopens it, and never merges `main` into it. For a failure, first confirm in the log that it is the only one and that the fix is on `main`, and name the PR with the fix in a comment; never do this to retry an unexplained failure. The new run uses the merge commit GitHub had before the reopen, so check its `main` parent first (`gh api repos/<owner>/<repo>/commits/refs/pull/<N>/merge --jq '.parents[0].sha'`): if it is older than the change, the first reopen only rebuilds it and a second one gets the fresh run. Never reopen a third time: ask the human. Never close a bot's PR for this: merge it as it is or wait for the bot's next run.

4.17 Local `main` is updated when a session starts and after `/clear`, never in the middle of the work. On company laptops a SessionStart hook does it, only by fast-forward and only when the folder is on `main` with no uncommitted changes or local commits. If it reports that `main` was not updated, tell the user why; if it reports that the agent rules changed, ask for a `/clear` before any other work. Where the hook doesn't run, do the same by hand: `git pull --ff-only`.

4.18 Start every branch and worktree from a fresh `origin/main`, never from local `main`: `git fetch origin && git worktree add <path> -b <type>/<slug> origin/main`.

4.19 When you learn that your PR merged, remove its worktree (4.6) and update `main` by fast-forward if no other session uses that folder. If the update brings a new context release and this session still has PRs to open, open them first: afterwards the PR check refuses them (`ai-agents.md` 10.10).

## 5. Claude Code in IDEs

The rest of this section moved to `setup.md` with the same numbers.

5.3 An IDE session shares the open files, selection and diagnostics with Claude: close files holding data above the level the account allows before asking, and never open `.env*` or key files in an IDE with Claude attached.

## 6. Tracking work

6.1 One issue per deliverable, small enough to close with one or a few PRs. The PR that finishes it says `Closes #N`.

6.2 Group related issues as sub-issues of a short parent issue. The parent body holds only the goal and the decision link; progress is its sub-issue list, which GitHub keeps current.

6.3 Never rewrite an issue body to report progress. Post a comment instead (date, what changed, links), so the history stays visible and parallel sessions don't overwrite each other.

6.4 Work in another repo gets its own issue there, linked as a sub-issue. Public repos never link back to a private repo's issues; the private issue links to the public work.

6.5 Every open issue has exactly one assignee: the person who answers for its result, even when an agent does the work. Set it when creating the issue (`gh issue create --assignee @me` assigns the person whose account the agent uses), or name someone else when they agreed to take it. Never assign the shared admin account. A parent issue has its own assignee. If you find an open issue without one, ask the user who takes it; don't guess.

6.6 Updating the issue is part of the work, not a step for later. Whoever does the work, person or agent, does this in the same session:

6.6.1 Start: check that the issue exists, is open and has an assignee. If it is assigned to someone else, ask before starting. If there is no issue for a deliverable, propose one first; a fix that fits in one small PR needs none.

6.6.2 PR: the body says `Closes #N` when the PR finishes the issue and `Refs #N` when it doesn't (public repos follow 6.4).

6.6.3 Merge, block or end of session with work left: post a comment (6.3) with what changed, what is left and who acts next. For a block, also follow `roadmap.md` 13.10.

6.6.4 End: close the issue only when its deliverable is done, with a link to the result. If the work changes hands, change the assignee and say so in a comment.

## 7. Commit signing

The one-time laptop setup (7.2 and 7.3.1) moved to `setup.md` with the same numbers.

7.1 Every commit is signed, on every branch: `main` in every `polinom-io` repo rejects PRs with unsigned commits.

7.3 The key's email must match `git config user.email`, or commits show as Unverified. Never put a company or personal address in a commit, tag or signing key: they become public in public repos and in `https://github.com/<login>.gpg`.

7.4 Agents never sign with someone else's key or disable signing (`--no-gpg-sign`, `commit.gpgsign=false`). If signing fails, stop and ask.

7.5 If a PR is blocked by unsigned commits, recreate them as signed commits on a new branch and open a new PR; never force-push (4.12).

7.6 People sign with a GPG key used only for signing (`setup.md` 7.2). The private key never leaves the laptop: not in a repo, secret store, prompt, CI job or cloud session. Lost or leaked key: revoke it on GitHub and generate a new one.

7.7 Code is committed, pushed and proposed in PRs only with the developer's own GitHub account, never with an org-admin or shared admin account, even when that account is logged in. Before committing, check `gh api user --jq .login` and `git config user.email`; if either is the admin account, stop and ask. The admin account only reviews, approves and merges PRs opened by someone else, and administers: it never opens a PR, never uses "Update branch" (which commits as that account) and never merges a PR it opened.

7.8 Daily `gh` tokens never carry the `workflow` scope, and agent tokens never get it or ask for it. `gh auth login` adds it by default: run `gh auth refresh -h github.com --remove-scopes workflow` right after. A push that changes `.github/workflows/` is made by the developer's own account: `gh auth refresh -h github.com -s workflow`, push, then remove the scope at once. Agents stop and ask the developer for that push.

7.9 A cloud agent session pushes only if GitHub shows its commits as Verified, tested once per harness. Until that test passes it hands over a diff, and a local session reviews, commits and signs it.

## 8. Releases

The rest of this section moved to `ci-cd.md` with the same numbers. Read it before you change a release setup or publish a package.

8.2 Never bump versions, edit `CHANGELOG.md`, push tags or create GitHub releases by hand. To force a version, put `Release-As: x.y.z` in a commit body.

8.5 Agents never approve workflow runs or re-run a workflow to get past an approval gate: ask a human with write access.

## 9. CI/CD

Moved to `ci-cd.md` with the same numbers. Read it before you add or change a workflow.

## 10. Human setup steps

10.1 When you ask a human to create a secret, token, key, account setting or cloud resource, ship a setup script in the repo that owns it, plus a README section, not bare console steps.

10.2 The script does everything the API allows. For each manual part it prints the exact console steps, the direct URL and the permission to set on each field.

10.3 The script reads secrets with hidden input (`read -s`) and passes them on stdin (e.g. `gh secret set NAME` reading stdin), never as arguments, files or output.

10.4 Exception: a one-off manual step the API can't do (a UI toggle) needs no script; give its direct URL and note it in the README.

10.5 A command you give a human must work where they will run it. Before giving one that depends on a file, script or branch, check it exists in that checkout (default: the main checkout after merge) with `git ls-files` or `git branch --contains`. If it exists only in a worktree or an unmerged branch, give the worktree's absolute path or say "after merge of PR #N" and give the command then. Always say which folder it runs from.

## 11. Tech stacks

11.1 Every repo declares its stacks as GitHub topics (`stack-<name>`); the sync copies only those stack files into `.ai/engineering/tech-stacks/`. Read the ones present before working in a repo, starting with `tech-stacks.md`.

## 12. Code style

12.1 Moved to `coding-standards.md` section 6.

12.2 Tests and fixtures use synthetic data only (`global.md` rule 2.3).

## 13. Roadmap

The rest of this section moved to `roadmap.md` with the same numbers. Read it before you add or change a roadmap item, a status or a priority, or choose the next task.

13.4 Capture: when the user voices a new request or idea that is not done in the current task, ask in one line whether to add it to the roadmap. Add it only on a yes, as an `idea` item with one line of scope, in the current PR or in a `docs: add roadmap item` PR. No answer means it is not recorded.
