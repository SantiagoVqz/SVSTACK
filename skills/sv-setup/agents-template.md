# [Project name]

[One or two sentences: what the project is and who uses it.]

## Commands

- Install: `[command]`
- Dev: `[command]` (runs at [URL or port])
- Test: `[command]`
- One test file: `[command]`
- Lint: `[command]`
- Typecheck: `[command]`
- Build: `[command]`

## App map

[docs/agents/app-map.md](docs/agents/app-map.md): how to launch and drive the app, and what proves each feature works.

## Where to find things

- [`[path]`]([path]): [what it covers]

## Skills

- Skills repo URL: `[url]`. Cloud agents use this to open skill-edit PRs.

## Risky areas

Stop and ask before changing these:

- [Area]: `[path]`

## Code principles

1. **Smallest change that solves the problem.** Prefer deleting code to adding it.
2. **Subtract before you add.** Remove dead or obsolete code before building on top of it.
3. **No speculative code.** No options, guards or abstractions nobody needs yet.
4. **Almost no comments.** Only a reason the code can't show: a workaround, a gotcha, a link. One line.
5. **Easy to read.** Fewer layers, no hidden state, one way to do each thing.
6. **Fix the cause, not the symptom.** Reproduce a bug before changing code.
7. **Test what users can see,** not internals, so tests survive a refactor.
8. **Prove it works on the real thing.** "It compiles" or "tests pass" alone is not proof.

## Keeping these docs current

A change that adds or alters a command, screen, route or risky area updates this file or the app map in the same commit. If you find a doc wrong while working, fix it in the same change, except a "Proof it works" line: when the app fails one, the app is wrong.
