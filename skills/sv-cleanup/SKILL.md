---
name: sv-cleanup
description: Removes what finished work left behind - local and remote branches, worktrees, and the containers, databases and files created for them - and reports the space freed. Type /sv-cleanup in the conversation that did the work once its PR is merged and its issue closed, /sv-cleanup [branch, issue or PR] for another piece of work, or /sv-cleanup all for the whole repo. Not for tidying code or for clearing Docker in general.
argument-hint: "[branch, issue or PR, or all]"
disable-model-invocation: true
---

# Cleanup

- **Does:** removes everything a finished piece of work left behind: local and remote branches, worktrees, containers, databases, and every temporary file made for its ticket, branch or conversation.
- **How:** finds branches whose PR is merged and issue is closed, matches each one to its leftovers, and shows one list with sizes. Deletes the finished work without asking, then checks that everything is gone.
- **When:** only when the user types it. Alone, it covers this conversation's work; with a branch, issue or PR, that work; with `all`, the whole repo.
- **Settings:** never asks before deleting finished work. Never forces past a failed check, and leaves anything unclear for the user to pick.
- **Reports:** what was removed, the space freed, and what was kept and why.

Change nothing before the list in step 4 is shown, except fetching. If `gh` or the remote can't be reached, stop: without them you can't tell what's finished.

## 1. Find the finished branches

Settle the scope first:

- **No argument:** the work this conversation did: its issue, branch and PR. Leave other work alone, since other conversations may be using it. If this conversation did no such work, use the whole repo.
- **A branch, issue or PR:** only that work.
- **`all`:** the whole repo.

Run `git fetch origin` and `git worktree list --porcelain`. List the local branches and the ones on the remote (`git ls-remote --heads origin`).

Look only at branches in scope. For an issue, find its PRs through their text (`Closes #[n]`, `Part of #[n]`) and branch names as well as GitHub's links, which are missing when the PR went into a branch other than the default.

For each branch, read its PRs: `gh pr list --head [branch] --state all --json number,state,author,headRefOid,baseRefName,isCrossRepository`. Sort it into one group:

- **Finished:** its latest PR is merged, into any base, its issue is closed, and every check in step 2 passes. Work that never had an issue needs only the merged PR.
- **User's pick:** no PR, or its PR was closed without merging. Say whether its commits exist anywhere else.
- **Kept:** everything else, with the reason.

Find the branch's issue the same way, from the PR's links and text, the branch name and this conversation, and read its state with `gh issue view [n] --json state`. If the PR is merged but the issue is still open, keep everything and say so: work may be left, or the PR went into a branch that doesn't close issues. If the issue is in a tracker you can't read, make it the user's pick.

Never offer a long-lived branch for deletion, even when a PR from it was merged: the default branch, one GitHub protects, or one that works as a base for others, such as `develop` or `staging`.

## 2. Check each one

Keep the branch and everything tied to it if any of these is true:

- **Open PR:** it has one, or another open PR uses it as its base.
- **Extra commits:** its local or remote tip has commits that weren't in the merged PR. Fetch `refs/pull/[n]/head` and check each tip with `git merge-base --is-ancestor [tip] [headRefOid]`. `git branch --merged` isn't enough, since it misses squash merges.
- **Unsaved work:** its worktree has uncommitted or untracked files, or is locked.
- **In use:** another agent session is running in its worktree. This conversation's own worktree can go: run the commands from the main checkout, and say that this conversation can't continue in that folder.

A remote branch is deleted only if the user opened its PR (`gh api user --jq .login`) from this repo, not from a fork. List a teammate's remote branch as kept; a local copy or worktree of it, such as one made for a review, can still go.

## 3. Match the leftovers

Tie each item to one finished branch by evidence you can name, not by a similar name alone:

- **Worktree:** the one on that branch. Git deletes ignored files with it without warning, so name any that can't be rebuilt, such as a changed `.env` or a local database file.
- **Processes:** dev servers and watchers running from that worktree's folder.
- **Containers, volumes, networks and images:** their Docker Compose project name belongs to that worktree alone. Get the main checkout's name by running `docker compose config --format json` there, and keep everything under that name. The `working_dir` label isn't proof: it only says which folder last started a container, so a shared database can carry a finished worktree's path. Without Compose, the worktree's own config must name the item and nothing else may use it.
- **Databases:** one the worktree's config names, on a local server, that the main checkout's config and other branches don't use. A hosted one is only reported.
- **Artifacts:** `/tmp/sv-artifacts/[repo]-[branch]/`, with any `/` in the branch name replaced by `-`. Keep it if a branch you're keeping maps to the same folder. Name any handoff in it.
- **Prototypes:** `/tmp/sv-prototypes/[repo]-[issue]-*`. With sub-issues the number is the parent's, so they go once the parent is closed.
- **Other temporary files:** agents also leave files outside those folders, so always look. List what the user owns at the top of `/tmp/` and `$TMPDIR`, inside any `sv-*` folder there, and in the agents' own scratch folders, which often hold the most. A file or folder belongs to the work if one of these is true:
  - This conversation created it for this work, whatever its name is. Go back through the conversation for every path written outside the repo, including files it put in the agent's own scratch folder. Leave that folder's other contents, which the running agent still uses.
  - Its name has the repo's name followed by the finished branch or issue number, such as `[repo]-[issue]-*`, and it doesn't also match a branch or issue you're keeping.
  - It's the scratch folder of another conversation whose saved transcript shows it worked only on this, and no running agent or process is using it.

Anything without clear evidence stays, and is listed as "not matched". That includes worktrees on no branch, which build, review and reflect can leave behind, and temporary files that only look related, such as ones with just the repo's name. The user can pick those two kinds by number, if the worktree passes the "Unsaved work" and "In use" checks and its commits exist on a branch or PR.

Never touch the main development database, its container or its volume.

## 4. Show the list

One numbered list, grouped by branch, with the size of each item. Count installed packages, such as `node_modules`, apart from the total: some package managers share them between projects, so deleting them may free little.

- **To delete:** finished branches, local and remote, and their leftovers. Mark every database and volume "data is lost", by exact name.
- **Your pick:** not deleted in this run. The user can reply with its number afterwards.
- **Kept:** each with its reason.

Add the size of shared Docker leftovers from `docker system df` for information. Don't clear them: other projects may use them.

Then go straight to step 5 with everything under "To delete": typing the command was the approval, so don't ask for a yes. If nothing is there, say so, show the rest of the list and stop.

## 5. Delete

Delete only what's under "To delete", or the numbers the user picked after the report. Repeat the checks from step 2 for each item first, since things may have changed. Then, one branch at a time, in this order, so a failure leaves the code recoverable:

1. Stop its processes.
2. Remove its containers, then its databases, volumes, networks and images, each by the name on the list. Never use a `prune` command, or `docker compose down`, which can reach things that aren't on the list.
3. Remove the worktree with `git worktree remove [path]`, without `--force`.
4. Delete the local branch with `git branch -D [branch]`, which squash merges need. If the main checkout is on it and clean, switch to the PR's base branch first; if it isn't clean, keep the branch.
5. Delete the remote branch only if it's still at the commit you checked: `git push --force-with-lease=refs/heads/[branch]:[commit] origin :refs/heads/[branch]`. If GitHub already deleted it, move on.
6. Delete its artifacts folder, prototypes and other temporary files, each by the exact path on the list, never by a wildcard.

If a step fails or refuses, leave the rest of that branch alone, report the exact message and go on to the next branch. Never retry with force.

Finish with `git fetch --prune origin`.

## 6. Check and report

List the branches, worktrees, Docker items, databases and temporary files again, repeating the search from step 3, and confirm each deleted item is gone. Report:

- **Removed:** by branch, with the commit each branch was at, so it can be restored.
- **Space freed:** the difference in free disk space before and after. Docker's share separately, since Docker on a Mac may give it back later.
- **Kept or failed:** each with its reason.
- **Your pick:** the numbered items again, if any, saying a reply with the numbers deletes them. Don't open a question for it.
