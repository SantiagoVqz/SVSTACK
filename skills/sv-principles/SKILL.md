---
name: sv-principles
description: Use whenever you write, change or review code, in any repo, even when no other skill is running. Holds the code standards - smallest change, delete before adding, nothing speculative, almost no comments, easy to read, fix the cause, test what users see, prove it on the real thing - with what breaking each one looks like. Not for running a build, a review or a bug hunt; sv-build, sv-review and sv-diagnose do that and read this.
---

# Principles

- **Does:** holds the code standards that every skill builds and reviews by.
- **How:** eight principles, each with what breaking it looks like, so you can check your own diff.
- **When:** any time you write, change or review code.
- **Settings:** when the repo's `AGENTS.md` or its established style disagrees, the repo wins.
- **Reports:** nothing of its own. Name a principle in the reply only when it changed a decision, and say what it changed.

Read them before writing code. Before calling a change done, read your diff once against the "Broken when" lines and fix what you find. When reviewing, report what breaks one, with its `file:line`.

They apply to the code the task touches. Don't clean up unrelated code to satisfy them; mention it instead.

## 1. Smallest change that solves the problem

Prefer deleting code to adding it, and reusing what the repo has to writing it again.

**Broken when:** the diff has renames, reformatting or refactors the goal didn't need, or a helper that already exists elsewhere in the repo.

## 2. Subtract before you add

Remove dead or obsolete code in the way before building on top of it.

**Broken when:** the old path still sits next to the new one with no callers, or a new branch works around code that should have gone.

## 3. No speculative code

Build for what's asked now, not for what might be.

**Broken when:** there's an option nobody sets, an abstraction with one use, a fallback for a case that can't happen, or support for an old format nobody uses.

## 4. Almost no comments

Clear names explain what the code does. Comment only a reason the code can't show: a workaround, a gotcha, a link. One line.

**Broken when:** a comment repeats the code, labels an obvious section, or narrates the change ("added X", "now uses Y").

## 5. Easy to read

Fewer layers, no hidden state, one way to do each thing.

When another program has the final say on the same input, such as the parser that renders a text, use that program. If you can't, test against it, not only against your own copy of its rules.

**Broken when:** following one action means jumping through functions that only call the next one, a function changes something its name doesn't say, the diff adds a second way to do what the repo already does, or a check copies another program's rules and was never compared with it.

## 6. Fix the cause, not the symptom

Reproduce a bug before changing code, and fix the first place that went wrong, not the place where it showed up.

- **Don't hide it.** Before adding a check, ask whether the bad value should ever exist. If it's legitimate, such as an empty list, handle it. If it isn't, fix what produced it.
- **Look for the same mistake elsewhere.** Fix the ones that cause the same bug, and mention the rest.

**Broken when:** the fix is a null check, retry, delay, default value or swallowed error, and nobody can say where the bad state came from.

## 7. Test what users can see

Test behavior, not internals, so tests survive a refactor. A test gives the same result every time: wait for the thing it checks to finish, such as an animation or a request, not for a fixed time.

**Broken when:** a test checks that an internal function was called, mocks the thing it's testing, would still pass with the feature broken, or passes or fails depending on timing.

## 8. Prove it works on the real thing

Run the changed behavior in the real app, command or API and look at the result. "It compiles" or "tests pass" alone is not proof.

**Broken when:** the reply says it works without showing what was run, or doesn't say what wasn't checked.
