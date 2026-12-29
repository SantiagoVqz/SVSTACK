---
name: sv-setup
description: Use once per repo when the user asks to set it up for agents ("set up this repo", "write the agent docs", "make an app map"). Reads the repo and writes AGENTS.md (commands, risky areas, the repo's own code rules) and docs/agents/app-map.md (how to launch and drive the app, and what proves each feature works). Not for updating docs after a change; that happens in the change itself.
---

# Setup

- **Does:** writes the agent docs for a repo, once, so any agent can run, test and check the app without searching.
- **How:** reads the repo, drafts the docs, asks one round of questions about what it couldn't find, then writes the files.
- **When:** the first time the user works in a repo with agents.
- **Settings:** docs live in `AGENTS.md` and `docs/agents/app-map.md`. The app map covers screens and main actions, not every button.
- **Reports:** the files written, and anything it couldn't find.

## 1. Check it hasn't run

If `AGENTS.md` already has a `## Commands` section and `docs/agents/app-map.md` exists, setup has run. Say so and stop: the docs are kept current by the changes that touch them. Fix only what the user points out.

If only one of them exists, setup is half done: write only the missing parts.

## 2. Read the repo

Look things up yourself; ask the user only what the repo can't answer.

- **Commands:** package scripts, Makefile, task runners, CI workflows, README. Find install, dev, test, how to run a single test file, lint, typecheck and build. Run the fast ones (lint, typecheck, unit tests) once to confirm they work; mark slow ones "not run".
- **App surface:** routes, pages, screens, CLI commands or API endpoints, from the router, the pages folder or the command definitions.
- **Launch and drive:** how the app starts locally (command, port, env vars, seed data, test user) and what can drive it (an existing e2e harness first, otherwise a browser tool, HTTP or the CLI itself).
- **Second copy:** whether another worktree's copy of the app can run at the same time, since builds run side by side. Find what sets each port, how a copy gets its own database and test database, and what stays shared. Try it if the app starts quickly; otherwise mark it "not tried".
- **Risky areas:** code touching migrations, auth and permissions, payments, personal data, public APIs, data deletion, infra and deploy config. Name the actual paths.
- **Code rules:** only what's particular to this repo, such as a required pattern or a banned library, found in its docs or lint config. General standards live in the `sv-principles` skill; don't copy them.
- **Existing docs:** `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `CONTRIBUTING.md`, and other docs for agents or developers. Keep what's there; don't repeat it.
- **Decision records:** the folder the repo already keeps them in, if any, such as `docs/adr/` or `docs/decisions/`. Use its path in the template.
- **Skills repo URL:** from the project's docs or the user. Cloud agents need it to open skill-edit PRs.

## 3. Ask once

One round of numbered questions, only about gaps and guesses. Give each a recommended answer, so "yes" accepts it. Typical gaps: which env var holds a test user's login (never ask for the login itself), a required env var, which test suite is fast, a risky area the code doesn't show.

## 4. Write the docs

Use [agents-template.md](agents-template.md) for `AGENTS.md` and [app-map-template.md](app-map-template.md) for `docs/agents/app-map.md`.

- If `AGENTS.md` exists, add the missing sections and leave the rest as it is.
- Write the skills repo URL under Skills when you found it.
- Leave out any command the repo doesn't have, and the code rules section if it has none, rather than writing "none".
- Each app map entry is short: where it is, what a user does there, and what proves it works.
- Make `CLAUDE.md` a symlink to `AGENTS.md` (`ln -s AGENTS.md CLAUDE.md`), since Claude Code reads only `CLAUDE.md`. If `CLAUDE.md` has its own content, fold it into `AGENTS.md` and ask before replacing the file.

Don't commit. The user reviews the diff.

## 5. Report

List the files written, the commands confirmed and those not run, and anything you couldn't find.
