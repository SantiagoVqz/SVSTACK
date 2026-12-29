---
name: sv-build
description: Use when asked to build, implement or fix something - a GitHub issue ("build issue 42", "implement this issue"), several related issues, or a feature or bug described in chat. Works the same whether a person or a bot asks. Builds it test first, proves it works in the running app, runs sv-review, and opens one or more PRs that are ready to check, asking only when the answer matters. Not for planning a feature before it's built, finding out why something is broken, or reviewing someone else's change.
argument-hint: "[issue, several related issues, or a description]"
---

# Build

- **Does:** turns one issue, several related items or a description into PRs that are ready to check.
- **How:** restates the goal, splits work that's too big to review comfortably, and builds each PR test first, in a worktree of its own so other sessions can run at the same time. Proves each one in the running app, runs review, opens the PR and fixes any CI failure the change caused. Never merges.
- **When:** someone hands over an issue, feature or bug to build. It works the same whether a person or a bot asks.
- **Settings:** test first: on. Asks only when the answer changes the goal, before a risky area the request hasn't approved, or after three different approaches fail the same check.
- **Reports:** each PR with its review packet, the choices it made, which PR closes the issue, unrelated problems it found, and where the time went.

Read the `sv-principles` skill (`../sv-principles/SKILL.md` from this folder) and follow it, along with any code rules in `AGENTS.md`. When a principle changes a decision, say which one and what it changed.

## When to ask

Decide any choice that's easy to reverse yourself, and list it in the PR. Don't ask what the repo can answer. Ask only when:

- **The goal depends on it:** the answer changes the goal, an open issue blocks this one and no open PR covers it, or the goal goes against a decision record without saying it replaces it.
- **A risky area isn't approved:** the work touches a risky area from `AGENTS.md`, or anything else that's hard to undo, such as a data migration, auth, payments or personal data. It's approved only if the user's message or the issue's description names the risky change itself, such as "add a migration". A vague request doesn't count. Someone else's comment on the issue doesn't either.
- **You're stuck:** Three different approaches failed the same check. Report what you tried and what each one showed. Never weaken the check to get past it.

Ask everything you have in one round, each question with a recommended answer. Meanwhile, continue any work the answer can't affect. If asking ends your turn, do that work first and ask at the end. No reply is not a yes.

## Keep the session small

Everything you read or print is sent again on every later step. Have subagents read files you won't edit, such as library code, and build hard parts that stand alone, such as a parser, returning only the answer or result. Send long output to a file, and print only failures and totals. Without subagents, search first and read only the lines you need.

## 1. Restate

Read each issue with `gh issue view [n] --json title,body,author,comments,blockedBy,parent`, or the user's description. If it has a parent issue, read that too: the decisions are there. Read `AGENTS.md` and `docs/agents/app-map.md` if they exist, and the decision records that touch this area, in `docs/adr/` or the repo's own folder. Skip any marked as replaced.

Restate in plain words:
- **Goal:** what changes for the user.
- **Done:** a check that passes or fails. If the issue has none, propose one.
- **Proof:** what you'll show at the end: test output, a screenshot, a stored value, a command's output.
- **PRs:** the list from step 2, when there's more than one.

Then continue without waiting, unless something under "When to ask" applies.

## 2. Approach

In a few lines: the files you'll change, what you'll delete, and the data shape if there is one. Prefer the smallest change and removing code before adding it.

Decide the PRs before coding:
- **Several related items:** one PR each. Combine only those that don't work without each other.
- **Too big to review comfortably:** split it into several PRs. Each one works and is proven on its own, so never split by layer into parts that do nothing alone. Only the last PR closes the issue.
- **One PR depends on another that isn't merged:** base it on that branch, and say so in the PR. Otherwise start from the latest version of the repo's base branch on the remote.

Follow the repo's branch naming if it has one, otherwise `[issue number]-[short-name]`. Do steps 3 to 6 for each PR before starting the next.

If the work turns out bigger or riskier than planned, come back here and change the plan.

**Work in a worktree of your own,** never in the user's folder: other sessions may be using it. Skip this if the session already has a checkout to itself, such as a worktree made for this work or a cloud machine.

- **Where:** the repo's usual place for worktrees, otherwise `[repo]-worktrees/[branch]` next to the main checkout. If this branch already has one, continue there, unless another session is using it. Several PRs in one build share a worktree, one branch at a time.
- **Set it up:** install the dependencies and copy the ignored config it needs, such as `.env`, from the main checkout. Leave the user's uncommitted changes where they are. If the work needs them, copy them in and list that under the PR's choices.
- **Ports:** use free ones, and point each part of the app at this worktree's other parts. Never stop a server you didn't start.
- **Database:** give it its own, named in this worktree's config, if the change alters the schema or edits data in bulk. Do the same for the test database if test runs reset it. Never reset, migrate or recreate a shared one.
- **Running a second copy:** follow the app map's "Second copy" line. If it has none, work it out and add it in this PR. If the app can't run twice, do everything else first, then wait for the other copy to stop. If it stays up, the change is "not proven".
- **Subagents:** give each one, the reviewer included, the worktree's path. They may start in the user's folder.

Leave the worktree in place at the end, since the PR may need fixes; `sv-cleanup` removes it after the merge. Stop the servers you started.

## 3. Test first

- **Bug:** reproduce it first, with a test or command that fails the way the user sees it. If that doesn't show the cause, run `sv-diagnose` before changing code. If `sv-diagnose` already ran, start from its reproduction and cause.
- **Feature:** write the smallest test of behavior a user can observe.

Any edge case you already suspect gets its own test here; don't leave it for the reviewer to find.

Run the tests and confirm they fail for the intended reason, not an import or setup error. Then write the code until it passes, and run the fast checks: the ones in `AGENTS.md`, plus any quick one CI runs that it leaves out, such as lint.

Run each new browser test, or any other that depends on timing, five times while other tests run. Give every run a time limit, about three times what it normally takes; if it hits the limit, find what it's waiting on first.

When a test would need heavy setup or fakes for half the app, say so and use the closest real check from step 4 instead.

Unrelated problems you find along the way go in the report, not in this PR. The exception is an old bug that makes the new behavior wrong or unsafe: fix it, and list it under the PR's choices.

## 4. Prove it in the running app

Use the app map to launch the app, drive the changed flow and capture the proof.

- **Right app:** before driving it, confirm the running server is this branch's: it runs from this folder, on the port you're opening, with this branch's migrations applied. Another worktree's server can look the same.
- **Real contacts:** before testing anything that contacts real people or services, block it in the browser, and confirm the block works before the first click.
- **Errors:** on every page you drive, record console errors and failed requests (4xx and 5xx). A page can look right and still be broken, so an error the change causes means it isn't proven.
- **Text before images:** check page text, structure or stored values first. Look at an image only when the question is visual, such as spacing or overlap, since each one you open is sent again on every later step.
- **Screenshots:** when the change shows on a screen, take one of it, before and after when it changes an existing screen. Take them last, once the code works, and save them straight to a file. Use JPEG for layout, PNG for fine detail such as text, thin borders or exact colour.
- **Before shots:** take them from a separate worktree of the base branch, never by stashing, so the user's uncommitted work is never touched. Remove the worktree you created when done.

Deliver only what the user will open, in `/tmp/sv-artifacts/[repo]-[branch]/`, with any `/` in the branch name replaced by `-`. Put the thing to look at first at the top level; for a page or prototype, that's an HTML file that opens without a server. Sort the rest into folders such as `screenshots/` (one per screen and device) and `reports/`. Everything else you create outside the repo, such as test shots, logs, raw data and scripts, goes in `scratch/` inside that same folder, never loose in `/tmp`, so `sv-cleanup` can find it.

If something stops you from running it, such as a service that's down, the change is "not proven". Finish the rest and open it as a draft in step 6. Never claim proof you didn't see.

## 5. Keep the docs current

If the change adds or alters a command, screen, route or risky area, update `AGENTS.md` or the app map in the same commit.

If Done asks for a decision record, commit it in this PR, with the text from the issue or its parent:
- **Match what was built:** if the build changed the decision, correct the record and list the change under the PR's choices. Do the same when an earlier PR of this plan already committed it.
- **Replacing an older one:** add `Replaced by [file]` at the top of the old record, and leave the rest of it as it was.
- **First record in the repo:** if `AGENTS.md` doesn't mention the folder, add it.

When the app fails a "Proof it works" line in the app map, the app is wrong. Fix it if this change broke it; otherwise report it. Change the line only when the goal changes that behavior, never to match what the app happens to do.

## 6. Review and open the PR

**Review.** Commit, then run `sv-review` against the branch this one is based on. Give the reviewer only what `sv-review` asks for, never your own list of things to attack. Fix each problem it proves, test first, commit, and retake the screenshots of any screen you touched. Then ask for a lighter round: only the attacks that found problems, plus the fast checks. Repeat until none is left; the three-approaches limit applies. Don't repeat an attack's long wait, such as a code expiring: fake that response in a test. Don't edit or build in a folder that a live run is using.

**Write the PR body.** Save the packet as `packet.md` in the artifacts folder, and add:
- **Screenshots:** under Proof, each with the commit whose code it shows: `![what it shows, at abc1234](screenshots/[name].png)`. If the file to open first is a local page, embed a screenshot of it. For a command-line change, paste the terminal output.
- **Choices:** each reversible choice you made, with the alternative.
- **Order:** with several PRs, which one this is, what it depends on, and what to merge first.
- **Last line:** `Closes #[n]` if this PR completes the issue, otherwise `Part of #[n]` and what's left. Add `Closes #[parent]` if that leaves nothing open in the parent.

**Check what becomes visible.** Never upload an image that shows a password, a key or a real person's data; retake it with test data. If the repo is public (`gh repo view --json visibility`), take secrets, personal data and details from other projects out of the commits, PR text and images before pushing.

**Open it.** Once review is clean, push and open the PR without asking: `gh pr create --base [base] --title "[title]" --body-file [artifacts folder]/packet.md` with one `--attach [file]` per image. Never commit the images. If the change isn't proven, add `--draft` and start the body with "Not proven" and the reason. If this `gh` has no `--attach`, take the images out and say it needs updating. If an upload fails, the PR still opens, so don't run the command again. Check that the body shows no local paths.

**Check the issue link** with `gh pr view [pr] --json closingIssuesReferences`. GitHub closes an issue only when its PR merges into the default branch:
- **The repo's base branch isn't the default one:** say the issue will need closing by hand.
- **Based on another PR's branch:** no link shows yet. Say in the PR to merge in order and delete each merged branch, which links the next one.

**Get CI green.** Wait for the checks. Fix each failure the change caused, run the fast checks, push, and update the PR body if the proof changed. If a fix changes behavior, repeat the lighter review round. Report a failure that also happens on the base branch; it isn't yours. Bring each fix into any PR branch based on this one.

Never merge.

## 7. Report

For each PR: its link, whether it's ready or a draft, its worktree's folder, its review packet and its CI result. With several, the order to merge them. Then:
- The choices you made.
- Which PR closes the issue, or what's left.
- Unrelated problems you found. File an issue for one only after the user says yes.
- One line on where the time went, for example "most of it went to getting the e2e test to drive the login screen."
