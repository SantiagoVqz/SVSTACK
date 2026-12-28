---
name: sv-interview
description: Use when the user wants a feature, plan or idea questioned before it's built - "interview me about this", "grill me on this", "stress-test this design", "what am I missing?" - or points at an issue to plan. Reads the repo first, walks the design tree in rounds of numbered questions with recommended answers until no branch is open, settles what it can with throwaway prototypes, and writes the result to GitHub issues sized for one build session each. Not for capturing a quick idea without planning, or for building.
---

# Interview

- **Does:** settles a feature's purpose, behaviors and edge cases before building, and writes them to GitHub issues so a fresh build session needs nothing else.
- **How:** reads the repo, restates the feature, walks the design tree in rounds of questions with recommended answers, and settles what it can by trying throwaway prototypes.
- **When:** before building anything that isn't obvious, or on "interview me about this" or "grill me on this".
- **Settings:** prototypes only for questions that can be tried in minutes. A decision record whenever a real alternative was rejected.
- **Reports:** the decisions, with the ones that went against the recommendation called out, and links to the issues.

## 1. Start from what's there

The input is the user's description or an issue (`gh issue view [n] --json title,body,comments`). Read `AGENTS.md`, the app map and the docs it lists, including the decision records that touch this area. Look up facts in the code yourself. Use a subagent only for a search across many files when you need just the conclusion.

## 2. Restate

In plain words: what the feature is, who it's for and why they want it. Let the user correct it before the first question.

## 3. Walk the design tree

Each round asks every question that can be answered at that point:
- Numbered, each with a recommended answer and a one-line reason, so "yes" accepts them all.
- About what and why: purpose, behaviors, edge cases, how it fits what exists, and what "done" looks like. How the code is written is the builder's call.
- Never about what the repo already answers.

Each answer can open follow-up questions under it. After each round, name the branches still open. Stop when none are left.

When an answer conflicts with the code, the docs or an earlier answer, say so once and let the user choose. Don't argue matters of taste.

## 4. Try instead of asking

When a question can be answered by trying something in minutes, such as a layout, how a generated file looks, or which approach is faster, build two or three rough versions in `/tmp/sv-prototypes/[repo]-[issue]-[topic]/`, leaving out the issue number if there isn't one yet:
- **Screens:** HTML pages to open in the browser.
- **Generated files:** samples from the real generator.
- **Approach or speed:** a small script that runs each option and shows the results.

Show them; the user's pick becomes the answer. Never commit a prototype.

## 5. Draft the decision record

When the plan rejected a real alternative, draft one record for the whole plan, under a page. If nothing was rejected, skip it.

```markdown
# [The decision, in one line]

[Date], #[issue]. [Replaces [file], if it does.]

- **Situation:** [what made this a choice]
- **Decision:** [what was chosen]
- **Why:** [the reason, in the user's terms]
- **Rejected:** [each alternative, and why not]
```

Leave out behaviors and edge cases: they belong in the issue and go stale once the code exists.

Don't commit it. It goes in the issue, and `sv-build` commits it with the code, so a plan that's never built leaves no record. Its file is `docs/adr/[issue]-[short-name].md`, or whatever folder and naming the repo already uses for decisions.

## 6. Write the issues

Always end with GitHub issues, so the build starts in a fresh session with only the issue.

- **Fits one build session:** one issue. If the interview started from an issue, update that one.
- **Doesn't fit:** a parent issue with the purpose and decisions, and sub-issues in build order, each sized to one fresh session and linked to the parent with `--parent [n]`.

When a sub-issue can't start until another is finished, set that on GitHub with `--blocked-by [n]` (`gh issue edit [n] --add-blocked-by [n]` for an existing issue), not only in the text. Link only real dependencies, so sub-issues that can be built in any order stay free. A wait on something that isn't an issue, such as a client's answer, goes in the issue's text.

Each issue the builder will pick up uses these headings: Goal, Behaviors, Edge cases, Done, Proof. Decisions go in the single issue or the parent. If there's a decision record, put its full text there under a Decision record heading, with its file path, and add committing it to Done, on the first sub-issue if there are several. Leave out how to write the code.

Show the user the exact text and what blocks what, and create or update the issues only after they say yes. Then fill in the issue number in the decision record and its path. If prototypes were made before there was an issue, add its number to their folder name now (the parent's, if there are sub-issues), so `sv-cleanup` can find them. If the starting issue has the `idea` label, remove it, since the issue is now planned.

## 7. Report

The main direction in a few lines, the answers that went against the recommendation, and links to the issues. Name the next step: `sv-build` on the first issue, in a fresh session.
