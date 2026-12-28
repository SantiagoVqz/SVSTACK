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

## Decision records

`docs/adr/`: why things are the way they are, and what was rejected. Read the ones that touch your area before changing it. Skip any marked "Replaced by". To change a decision, add a new record and mark the old one; don't rewrite it.

## Where to find things

- [`[path]`]([path]): [what it covers]

## Skills

- Skills repo URL: `[url]`. Cloud agents use this to open skill-edit PRs.

## Risky areas

Stop and ask before changing these:

- [Area]: `[path]`

## Code rules

- [A rule particular to this repo that a lint rule doesn't already enforce]

## Keeping these docs current

A change that adds or alters a command, screen, route or risky area updates this file or the app map in the same commit. If you find a doc wrong while working, fix it in the same change, except a "Proof it works" line: when the app fails one, the app is wrong.
