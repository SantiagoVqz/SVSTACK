---
name: sv-build
description: Use when the user asks to build, implement or fix something while they're present - a GitHub issue ("build issue 42", "implement this issue"), or a feature or bug described in chat. Bots use it the same way, and their caller answers the questions; it runs unattended only when passed `unattended`. Builds it test first, proves it works in the running app, runs sv-review, and opens one PR with the review packet as its description. Not for planning a feature before it's built, finding out why something is broken, or reviewing someone else's change.
argument-hint: "[issue or description, or unattended]"
---

# Build

- **Does:** builds one GitHub issue, or a description, into one PR that's ready for review.
- **How:** restates the goal, writes a failing test, then the code, proves it in the running app, runs review, and opens the PR.
- **When:** the user has an issue, feature or bug to build and is there to answer questions. A bot asks the same questions, and its caller answers them. Unattended only when the caller passes `unattended`.
- **Settings:** test first: on. Wait for a yes before coding: only when the approach touches a risky area. Unattended: off by default; attended behavior is unchanged when it is off.
- **Reports:** the review packet, whether merging closes the issue, and one line on where the time went. Unattended also lists the reversible choices it made.

Read the `sv-principles` skill (`../sv-principles/SKILL.md` from this folder) and follow it, along with any code rules in `AGENTS.md`. When a principle changes a decision, say which one and what it changed.

Unattended is on only when the caller passes `unattended`. Otherwise stay attended: ask and wait, even if no human seems to be there.

## 1. Restate

Read the issue with `gh issue view [n] --json title,body,comments,blockedBy`, or the user's description. If an open issue blocks it, or its text says it's waiting on something, say so and ask before starting. Read `AGENTS.md` and `docs/agents/app-map.md` if they exist.

Restate in plain words:
- **Goal:** what changes for the user.
- **Done:** a check that passes or fails. If the issue has none, propose one.
- **Proof:** what you'll show at the end: test output, a screenshot, a stored value, a command's output.

A small choice that's easy to reverse, decide yourself and state it in the restatement, so the user can redirect it. Ask anything else now, in one round, each with a recommended answer. Don't ask what the repo can answer.

Unattended: don't ask. Decide reversible choices yourself and list them in the PR description. If a blocked issue or a missing fact would change the goal, stop and report; don't open a PR.

## 2. Approach

In a few lines: the files you'll change, what you'll delete, and the data shape if there is one. Prefer the smallest change and removing code before adding it.

If the approach touches a risky area from `AGENTS.md`, wait for the user's yes. Otherwise, start.

Unattended: if the work touches a risky area listed in the project's `AGENTS.md`, stop and report. Don't open a PR and don't push those changes.

Branch from the base branch, following the repo's branch naming if it has one, otherwise `[issue number]-[short-name]`.

## 3. Test first

- **Bug:** reproduce it first, with a test or command that fails the way the user sees it. If that doesn't show the cause, run `sv-diagnose` before changing code. If `sv-diagnose` already ran, start from its reproduction and cause.
- **Feature:** write the smallest test of behavior a user can observe.

Any edge case you already suspect gets its own test here; don't leave it for the reviewer to find.

Run the tests and confirm they fail for the intended reason, not an import or setup error. Then write the code until it passes, and run the fast checks from `AGENTS.md`.

When a test would need heavy setup or fakes for half the app, say so and use the closest real check from step 4 instead.

## 4. Prove it in the running app

Use the app map to launch the app, drive the changed flow and capture the proof.

- **Right app:** before driving it, confirm the running server is this branch's: it runs from this folder, on the port you're opening, with this branch's migrations applied. Another worktree's server can look the same.
- **Real contacts:** before testing anything that contacts real people or services, block it in the browser, and confirm the block works before the first click.
- **Errors:** on every page you drive, record console errors and failed requests (4xx and 5xx). A page can look right and still be broken, so an error the change causes means it isn't proven.
- **Text before images:** check page text, structure or stored values first. Look at an image only when the question is visual, such as spacing or overlap, since each one you open is sent again on every later step.
- **Screenshots:** when the change is visible to a user, take one of it, before and after when it changes an existing screen. Take them last, once the code works, and save them straight to a file. Use JPEG for layout, PNG for fine detail such as text, thin borders or exact colour.
- **Before shots:** take them from a separate worktree of the base branch, never by stashing, so the user's uncommitted work is never touched. Remove the worktree you created when done.

Deliver only what the user will open, in `/tmp/sv-artifacts/[repo]-[branch]/`, with any `/` in the branch name replaced by `-`. Put the thing to look at first at the top level; for a page or prototype, that's an HTML file that opens without a server. Sort the rest into folders such as `screenshots/` (one per screen and device) and `reports/`. Everything else you create outside the repo, such as test shots, logs, raw data and scripts, goes in `scratch/` inside that same folder, never loose in `/tmp`, so `sv-cleanup` can find it.

If something stops you from running it, such as a service that's down, report the change as "not proven" and why. Never claim proof you didn't see.

## 5. Keep the docs current

If the change adds or alters a command, screen, route or risky area, update `AGENTS.md` or the app map in the same commit.

When the app fails a "Proof it works" line in the app map, the app is wrong. Fix it if this change broke it; otherwise report it. Change the line only when the goal changes that behavior, never to match what the app happens to do.

## 6. Review and open the PR

Commit, then run `sv-review` on the branch. Give the reviewer only what `sv-review` asks for, never your own list of things to attack. Fix the problems it proves, test first, commit, and retake the screenshots of any screen the fixes touched. Then ask for a lighter second round: re-run only the attacks that found problems, plus the fast checks. If an attack waits on a clock, such as a code expiring, don't repeat the wait after a fix: fake the same response in a test. Don't edit or build in a folder that a live run is using.

Save the packet as `packet.md` in the artifacts folder. Under Proof, embed the screenshots that show the change, each with the commit whose code it shows: `![what it shows, at abc1234](screenshots/[name].png)`. Teammates can't open files on this computer, so if the file to open first is a local page, embed a screenshot of it instead.

Show the user the packet and the images it will upload, and ask to push and open the PR. If the repo is public, say that anyone will see them. Never upload an image that shows a password, a key or a real person's data; retake it with test data.

On yes, run `gh pr create --title "[title]" --body-file [artifacts folder]/packet.md` with one `--attach [file]` per image. GitHub stores the images outside the repo, so never commit them. If this `gh` has no `--attach`, say it needs updating and take the images out of the body. If an upload fails, the PR still opens, so don't run the command again. Check that the PR body shows no local paths. Never merge.

Unattended: once `sv-review` is clean, push and open the PR yourself with the packet as the body, including the reversible choices. Don't wait for a yes. If the repo is public, keep other projects' names, code and data out of the PR. If review is not clean after the lighter second round, stop and report without opening the PR. Never merge.

When there's an issue, the PR's last line decides what merging does to it:
- **All of Done is met:** `Closes #[n]`, so merging closes the issue. If it's the last open sub-issue and the parent has nothing else left, add `Closes #[parent]`.
- **Part of Done is missing:** say what's missing before asking to open the PR, and let the user choose: finish it now, or open the PR with `Part of #[n]` and comment on the issue with what's left.

Unattended, when part of Done is missing: finish it if the rest is still this same piece of work; otherwise open the PR with `Part of #[n]` and comment on the issue with what's left.

After opening a PR that should close an issue, check the link with `gh pr view [pr] --json closingIssuesReferences`. GitHub only closes issues when the PR merges into the default branch, so if the base is another branch, tell the user the issue will need closing by hand.

## 7. Report

The review packet, whether merging closes the issue, then one line on where the time went, for example "most of it went to getting the e2e test to drive the login screen." Unattended: also the PR URL and the reversible choices listed in it.
