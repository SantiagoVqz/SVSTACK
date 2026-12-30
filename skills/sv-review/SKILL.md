---
name: sv-review
description: Use when the user asks to review a change - their branch, a diff or a teammate's PR ("review PR 123", "review this branch", "is this PR ok?") - and when sv-build reaches its review step. A fresh agent re-runs the proof, tries to break the change, and returns a review packet with only the problems it can show failing. PRs that build on each other, or that the user wants "one by one", are reviewed one at a time, waiting for the user's go before the next; unrelated PRs can be reviewed in parallel. Reports only; never edits the code under review.
---

# Review

- **Does:** turns a change into a review packet, so a person checks evidence instead of reading every line.
- **How:** a fresh agent re-runs the proof and checks, tries to break the changed behavior, reads the diff against the code principles and risky areas, and keeps only the problems it can show failing.
- **When:** at the end of every build, or on any branch or PR the user names.
- **Settings:** reports only, never fixes. Breaking attempts cover the changed behavior and the edge cases named in the goal. Several PRs: one at a time when they build on each other, in parallel when unrelated, unless the user says otherwise.
- **Reports:** the review packet.

## 1. Use a fresh reviewer

Run steps 2 to 6 in a subagent that gets only the diff, the goal, `AGENTS.md`, the app map, the decision records that touch the changed area and the `sv-principles` skill (`../sv-principles/SKILL.md` from this folder), never the author's reasoning. Without subagents, use a new session. If neither is possible, start the packet with "Reviewed by the author", so the reader trusts it less.

**Several PRs:** first check whether any of them builds on another: its base is the other PR's branch, or it needs the other's changes.

- **One builds on another:** review them in order, lowest first. Deliver the packet (step 7), name the next PR and wait for the user's go, since merging or fixing this one changes what the next review looks at.
- **Unrelated:** they can be reviewed in parallel, each in its own worktree.
- **The user's words win:** "one by one" means waiting for their go after each PR, even when they're unrelated. "In parallel" means parallel, even for a stack.

When a review ends, stop every session, server and container it started.

## 2. Gather the change and its goal

- **PR:** `gh pr view [n]` and `gh pr diff [n]`. To run it, check it out in a separate worktree so the user's own work isn't touched. Remove the worktree you created when done.
- **Branch:** the diff against the base branch.
- **Goal:** the linked issue, the PR description, or the restatement from `sv-build`. With no stated goal, infer one from the diff and say it was inferred.

## 3. Re-run the proof

Run the fast checks from `AGENTS.md`, then the proof the goal names, driving the app through the app map. Record each command, its result and the commit it ran on. Anything that couldn't run is listed as not re-run, with the reason.

- **Right app:** before driving it, confirm the running server is the one for the code under review: it runs from that folder, on the port you're opening, with its migrations applied.
- **Errors:** on every page you drive, record console errors and failed requests (4xx and 5xx).
- **Text before images:** check page text, structure or stored values first. Look at an image only when the question is visual, since each one you open is sent again on every later step.
- **"Proof it works" lines:** when the app fails one in the app map, the app is wrong, unless the goal changes that behavior. A diff that edits one to match a broken app is a problem.

Files that show the result live in `/tmp/sv-artifacts/[repo]-[branch]/`, with any `/` in the branch name replaced by `-`. Keep your own files in `scratch/` inside that folder, never loose in `/tmp`, so `sv-cleanup` can find them. Add one to `review/` only if it shows a problem.

## 4. Try to break it

Attack the changed behavior and each edge case in the goal with real runs. Before testing anything that contacts real people or services, block it in the browser, and confirm the block works before the first click. Start any attack that waits on a clock first, and do the other checks while it runs. A problem stays in the packet only when a run shows it breaking the goal. Drop suspicions you can't show; list them in one line under "Couldn't prove" if they seem worth a look.

## 5. Read the diff

- **Risky areas:** any change touching one from `AGENTS.md` becomes a spot to look at.
- **Decision records:** so does a change that goes against one without replacing it, or a new record that doesn't match the code. Name the record.
- **Code principles:** anything that breaks one from `sv-principles` or a code rule in `AGENTS.md`, such as a narrating comment, dead code or a speculative option, goes under cleanups with its `file:line`. When an existing lint rule could catch that kind of issue, name the rule.

## 6. Write the packet

```markdown
## Open first
[The one screenshot or file to look at first. Explain any report in a few words.]

## Summary
[One minute: what changed, for whom, and how it's done.]

## Proof
- `[command]` at `[short commit]`: [result]
- Console errors and failed requests at `[short commit]`: [none, or each one]
- Not re-run: [what, and why]

## Look closely at
- `[file:line]`: [why it deserves a careful look]

## Problems
- [What breaks]: `[command]` → [output that shows it]

## Cleanups
- `[file:line]`: [which principle; lint rule that would catch it, if any]

## Size
[N files, +X/-Y lines, not counting tests and generated files]
```

Leave out an empty section, except Problems, which says "None proven". Leave out the console line when no page was driven. A line that wasn't re-run after a fix keeps its older commit, so the reader can see it.

## 7. Deliver it

From `sv-build`, return the packet to the build. For a teammate's PR, show the user the packet and post it as a PR comment with `gh pr comment` only after they say yes. Teammates can't open files on this computer, so embed any screenshot that shows a problem and upload it with `--attach [file]`. Never approve, request changes or merge.
