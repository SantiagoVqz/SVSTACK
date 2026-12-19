---
name: sv-review
description: Use when the user asks to review a change - their branch, a diff or a teammate's PR ("review #123", "review this branch", "is this PR ok?") - and when sv-build reaches its review step. A fresh agent re-runs the proof, tries to break the change, and returns a review packet with only the problems it can show failing. Reports only; never edits the code under review.
---

# Review

- **Does:** turns a change into a review packet, so a person checks evidence instead of reading every line.
- **How:** a fresh agent re-runs the proof and checks, tries to break the changed behavior, reads the diff against the code principles and risky areas, and keeps only the problems it can show failing.
- **When:** at the end of every build, or on any branch or PR the user names.
- **Settings:** reports only, never fixes. Breaking attempts cover the changed behavior and the edge cases named in the goal.
- **Reports:** the review packet.

## 1. Use a fresh reviewer

Run steps 2 to 5 in a subagent that gets only the diff, the goal, `AGENTS.md` and the app map, never the author's reasoning. Without subagents, use a new session. If neither is possible, start the packet with "Reviewed by the author", so the reader trusts it less.

## 2. Gather the change and its goal

- **PR:** `gh pr view [n]` and `gh pr diff [n]`. To run it, check it out in a separate worktree so the user's own work isn't touched. Remove the worktree you created when done.
- **Branch:** the diff against the base branch.
- **Goal:** the linked issue, the PR description, or the restatement from `sv-build`. With no stated goal, infer one from the diff and say it was inferred.

## 3. Re-run the proof

Run the fast checks from `AGENTS.md`, then the proof the goal names, driving the app through the app map. Record each command and its result. Anything that couldn't run is listed as not re-run, with the reason. Files that show the result live in `/tmp/sv-artifacts/[repo]-[branch]/`, with any `/` in the branch name replaced by `-`. Keep your own files in a temporary folder. Add one to `review/` in the artifacts folder only if it shows a problem.

## 4. Try to break it

Attack the changed behavior and each edge case in the goal with real runs. Before testing anything that contacts real people or services, block it in the browser, and confirm the block works before the first click. A problem stays in the packet only when a run shows it breaking the goal. Drop suspicions you can't show; list them in one line under "Couldn't prove" if they seem worth a look.

## 5. Read the diff

- **Risky areas:** any change touching one from `AGENTS.md` becomes a spot to look at.
- **Code principles:** anything that breaks one, such as a narrating comment, dead code or a speculative option, goes under cleanups with its `file:line`. When an existing lint rule could catch that kind of issue, name the rule.

## 6. Write the packet

```markdown
## Open first
[One link to the file to look at first. Explain any report in a few words.]

## Summary
[One minute: what changed, for whom, and how it's done.]

## Proof
- `[command]`: [result]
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

Leave out an empty section, except Problems, which says "None proven".

## 7. Deliver it

From `sv-build`, return the packet to the build. For a teammate's PR, show the user the packet and post it as a PR comment with `gh pr comment` only after they say yes. Never approve, request changes or merge.
