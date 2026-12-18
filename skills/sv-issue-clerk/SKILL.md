---
name: sv-issue-clerk
description: Captures an idea as a GitHub issue in about a minute, without planning it. Type /sv-issue-clerk [idea], mid-build or any time. Writes the idea and why, checks for a similar open issue, links the code it likely touches, and creates the issue with an idea label after the user approves the text.
disable-model-invocation: true
---

# Issue clerk

- **Does:** turns an idea into a GitHub issue in about a minute, without stopping what the user is doing.
- **How:** writes the idea and why, checks for a similar open issue, links the code it likely touches, shows the text and creates the issue on yes.
- **When:** only when the user types it, mid-build or any time. Planning comes later, with `sv-interview`.
- **Settings:** the issue gets an `idea` label. The code lookup stays short and runs in a subagent.
- **Reports:** the issue link.

## 1. Understand the idea

Take the idea from the user's words. Ask at most one question, and only if the idea is too unclear to write down. Don't plan, design or question it further.

## 2. Check for a similar issue

Search open issues with `gh issue list --search "[key words]" --state open`. If one covers the same idea, show it and offer to add the new thought as a comment instead.

## 3. Find the code it likely touches

Have a subagent look up the files or areas the idea would likely touch, and return only paths with a few words each. Without subagents, keep the search to a minute. Skip this step if nothing obvious turns up.

## 4. Write and create the issue

```markdown
## Idea
[What the user wants, in their words.]

## Why
[The reason they gave, or "Not stated".]

## Likely touches
- `[path]`: [why]

## Open questions
- [Only questions that came up; leave the section out if none.]
```

Give it a short title that names the idea. Show the user the exact title and body, and create it only after they say yes, with `gh issue create --label idea`. If the repo has no `idea` label, create it first with `gh label create idea --description "Not planned yet; run sv-interview"`.

## 5. Report

The issue link, and nothing else, so the user can go back to what they were doing.
