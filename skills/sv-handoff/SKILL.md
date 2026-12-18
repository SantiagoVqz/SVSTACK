---
name: sv-handoff
description: Saves what a fresh session needs to continue this work, and gives a one-line prompt to paste into it. Type /sv-handoff [what the next session is for] when the context is getting long.
argument-hint: "[what the next session is for]"
disable-model-invocation: true
---

# Handoff

- **Does:** saves what a fresh session needs to continue this work, and gives the user a prompt to paste into it.
- **How:** writes one dated file outside the repo that links to issues, commits and files instead of copying them.
- **When:** only when the user types it.
- **Settings:** none.
- **Reports:** the file path and the prompt.

## 1. Check the current state

Run `git status` and `git log` for the branch, so the file describes what's there now and not what you remember.

## 2. Write the file

Save it as `/tmp/sv-artifacts/[repo]-[branch]/handoff-[YYYY-MM-DD-HHMM].md`, with any `/` in the branch name replaced by `-`. Outside a git repo, use the folder name and no branch.

Start with the date and time, and a line saying that things may have changed since, so check the branch, the working tree and any issues or PRs before acting. Then cover:

- **Goal:** what this work is for, with a link to its issue.
- **Where things stand:** what's done, half done and not started. Name the branch, list uncommitted files, and say whether the tests passed when last run.
- **Decisions:** each with its reason, so the next agent doesn't reopen it.
- **What failed:** approaches tried and dropped, and why.
- **Next step:** the first concrete thing to do.
- **Skills to load:** by name.

If the user said what the next session is for, build the next step around that and keep only what it needs.

Leave out passwords, keys, tokens and clients' personal data. Don't commit, push or post anything.

## 3. Report

The file's full path and a prompt to paste, such as `Read [full path] and continue from its next step.` Don't repeat the document in the reply.
