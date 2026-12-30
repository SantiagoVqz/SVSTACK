# SV-SKILLS design

Skills for my work as a software developer, usable in any agent (Claude Code, Codex, Gemini, Cursor). Ideas are borrowed from Matt Pocock, Addy Osmani, PSTACK and Level8; the process is my own.

## Goals

1. **Understand the work and the skills.** I can open any skill and know what it does in 30 seconds, and every reply says what shaped its decisions.
2. **Builds go smoothly and quickly.** I hand over work and get back PRs that are ready to check, with questions only when they matter. It behaves the same whoever asks.
3. **Planning clarifies purpose, without planning the "how" for others.** Whoever builds a piece decides how.
4. **The project stays consistent over time.**
5. **Efficient, and each skill works on its own.** Not small for its own sake. Development never depends on the skills.
6. **Improves from real use.**
7. **Review is the new bottleneck.** Agents write code faster than people can review it, so every change is shaped to be cheap to review.

## Ideas borrowed

| Goal | Idea | From |
|---|---|---|
| 1 | Restate the goal in plain words before acting | PSTACK |
| 1 | Replies name the rule that changed a decision | PSTACK |
| 2 | Every task states its goal, a pass/fail done check, and the proof wanted | PSTACK |
| 2 | Proof means running the real thing, not "it compiles" | PSTACK, Level8 |
| 2 | Test first | Matt |
| 2 | A bug's cause is proven with runs, never guessed | PSTACK |
| 2 | Each build gets its own worktree, so several can run at once | PSTACK |
| 3 | Interview in rounds, each question with a recommended answer | Matt |
| 3 | Settle open questions with a quick prototype, not a debate | PSTACK |
| 3 | Planning depth set by risk (migrations, auth, payments, personal data) | Level8 |
| 3 | Spec and tickets exist to keep conversations small | Matt |
| 4 | Agent docs, such as an app map, that make every task start faster | PSTACK |
| 4 | Don't hide a bug behind a check; look for the same mistake elsewhere | PSTACK |
| 6 | A mistake seen twice becomes a check or a skill edit | PSTACK, Matt |
| 7 | The agent proves its own work; reviewers check evidence, not every line | PSTACK |
| 7 | A different agent than the author reviews, and keeps only findings it can show failing | PSTACK, Addy |
| 7 | Small PRs with a one-minute briefing | PSTACK |
| 7 | Review comments that repeat become checks | PSTACK, Matt |

Left out on purpose: lifecycle textbooks, multi-model panels, ticket graphs, scripts and hooks everywhere. Add one only when a goal needs it.

## Skills

| Skill | Does | How |
|---|---|---|
| **setup** | Makes a repo easy for any agent to work in. Run once per repo. | Reads the repo and writes the agent docs: commands, app map (including how to run a second copy of the app), decision records folder, risky areas, code rules particular to the repo, and the skills repo URL. Asks only about what it can't find. |
| **interview** | Settles a feature's purpose before building. | Starts from an idea or an issue. Walks the design tree: rounds of questions with recommended answers, following each answer's follow-ups until no branch is open. Settles what can be tried with a throwaway prototype. Drafts a decision record in the issue whenever a real alternative was rejected. Always ends with GitHub issues, so the build starts in a fresh session: one issue if the feature fits one build session, otherwise a parent issue with sub-issues, each sized to one fresh session (goal, done, proof; not the how). |
| **diagnose** | Finds why a bug happens and proves it. | Reproduces it in a separate worktree, rules out causes with checks until one is left, then makes the bug come and go. Goes on to build only if I asked for a fix and the cause is proven; otherwise stops at the diagnosis. Production is read-only, and a database there needs my yes. |
| **build** | Turns one issue, several related items or a description into PRs that are ready to check. The same whoever asks. | States goal, done check and proof. Works in its own worktree, with its own ports and, when the change alters the data, its own database, so I can run several builds side by side: one sub-issue per session, at most three at once. Splits work that's too big to review comfortably into PRs that each work alone; only the last closes the issue. Tests first, runs diagnose when a bug's cause isn't clear, verifies in the running app using the app map. Hands wide reading and hard parts that stand alone to subagents, so its own session stays small. Keeps the agent docs current, and commits the plan's decision record with the code. Decides reversible choices and lists them in the PR. Asks only when the answer changes the goal, before a risky area the request hasn't named, or after three approaches fail the same check, and keeps working on what the answer can't affect. Opens each PR once review is clean, as a draft if it couldn't be proven, with its screenshots stored by GitHub and not in the repo, then fixes CI failures it caused. It never merges. Later becomes a hub that picks a building style (TDD, prototype-first, …), each its own skill; TDD stays inside until a second style exists. |
| **review** | Makes any change cheap to review: my agent's work or a teammate's PR. | A fresh agent re-runs the proof, checks the diff against the code principles and decision records, and returns a review packet: one-minute summary, proof, the few spots worth a careful look, and only problems it can show failing. PRs that build on each other go one at a time, waiting for my go in between, because a merge or fix changes the next one. Unrelated PRs can run in parallel. If I say "one by one" or "in parallel", that wins. |
| **principles** | Holds the code standards the other skills build and review by. | Eight principles, each with what breaking it looks like. Applies whenever an agent touches code, even with no other skill running. One skill, not one per principle. |
| **reflect** | Turns something that went wrong, or took too long, into a change that stops it from happening again. Runs only when I type it. | Finds the lessons in a session, handoff or PR, and checks past review packets for repeats. Picks the strongest fix: a lint rule or type, then a test, then the agent docs, then a skill edit. After a repo fix, also proposes the skill rule that would have stopped it in any repo. A check needs the mistake twice; a skill edit needs it to be likely in most repos. I approve each change, and each new check is shown failing on the original mistake. On a laptop it finds the skills repo with `readlink` and leaves repo changes uncommitted. In a cloud agent it takes the skills repo URL from the project docs or an argument, opens one PR on the project repo for checks, lint, tests and docs, and one PR on the skills repo for skill edits. |
| **write-skill** | Creates or changes a skill. Runs only when I type it. | I approve the skill card; it writes the rest, installs it and updates this file; I judge it by using it. |

## Tools I run myself

Skills I type when I need them; no other skill calls them.

| Tool | Does |
|---|---|
| **sv-issue-clerk** | Captures an idea as a GitHub issue in a minute, even mid-build: the concept, why I want it, and the code it likely touches. No interview or planning; whoever picks it up runs interview. |
| **handoff** | Saves what a fresh session needs to a dated file in the branch's artifacts folder, and gives me a prompt to paste. Never commits or posts anything. |
| **sv-check-issue** | Tells me whether an issue is still worth doing, before I plan or build it. Compares it with today's code, later commits, PRs and similar issues, and tries to reproduce a bug. Read-only; updates or closes the issue only after I approve the text. |
| **cleanup** | Removes everything a finished piece of work left behind: local and remote branches, worktrees, containers, databases, and every temporary file from its ticket, branch or conversation. Finished means the PR is merged and the issue is closed. Covers this conversation's work unless I name another, or `all` for the repo. Shows one list with sizes, then deletes the finished work without asking. Keeps anything unmerged, unsaved, in use or shared. |

## Install

`./install.sh` links every skill into `~/.claude/skills` (Claude Code) and `~/.agents/skills` (Codex). Cursor also loads those two user folders: `~/.agents/skills/` as a primary location, and `~/.claude/skills/` for compatibility ([Agent skills](https://cursor.com/docs/skills)). Run it on a new computer, or after adding a skill.

## Sync into a project

Projects that commit the skills, instead of linking them from a laptop, copy them with:

```
./sync.sh /path/to/project
```

From the project repo, after cloning or updating this skills repo:

```
/path/to/skills-repo/sync.sh .
```

The script copies every folder in `skills/` into the project's `.claude/skills/` and `.agents/skills/`, replaces those copies on the next run, and writes the skills-repo commit to `.sv-skills-version` in each of those folders. It leaves any other skill already in the project alone. It refuses to copy into the skills repo, or into a project skills folder that points inside it. Commit the copied folders and the version markers in the project repo.

Cursor already loads project skills from `.agents/skills/`, and for compatibility from `.claude/skills/` ([Agent skills](https://cursor.com/docs/skills)). Those are the folders `sync.sh` writes, so it does not also copy into `.cursor/skills/`.

Put the skills repo URL in the project's `AGENTS.md` under Skills, so a cloud agent can find this repo.

Check: `./tests/run.sh`

## Later

- **Cross-agent review:** what one agent builds, another reviews automatically (Claude builds, Codex reviews).
- **Cleanups become lint rules:** when review keeps flagging the same kind of cleanup, reflect turns it into a lint rule or check, so it can't come back.

## Code principles

The code every skill writes or reviews follows [sv-principles](skills/sv-principles/SKILL.md), the only copy. A repo's `AGENTS.md` holds only the rules particular to it, and wins when they disagree. The cost: someone without the skills doesn't see the general principles.

## Agent docs stay current without re-running setup

Setup runs once. After that:
- A change that adds or alters a screen, route, command or risky area updates the agent docs in the same commit.
- An agent that finds a doc wrong while working fixes it in the same change. The exception is a "Proof it works" line: when the app fails one, the app is wrong.

## Decision records

Decisions live in the repo, in `docs/adr/`, because an agent sees the repo on every task and an issue only when someone points to it.

- **When:** a plan rejected a real alternative. If nothing was rejected, there's no history to keep.
- **What:** one short file per plan: the situation, the decision, why, and what was rejected. Behaviors stay in the issue, since they go stale.
- **Who:** interview drafts it in the issue and build commits it with the code, so a plan that's never built leaves no record.
- **When a decision changes:** a new record replaces the old one, which stays, marked as replaced.

## Skill card

Every skill opens with five lines, and I approve these before the rest is written:

- **Does:** the outcome.
- **How:** the approach, in one or two sentences.
- **When:** what triggers it.
- **Settings:** the choices that control its speed or depth, with current values.
- **Reports:** what it says at the end.

## Lessons from claude-skills

- Co-writing every outline and sentence with me was the wrong level. I approve what a skill does and how; the wording is the agent's job.
- Plumbing came before value: a project profile, a three-backend tracker layer, chained commands. Build one skill end to end, use it, then add.
- A seven-step build process with evals for every skill was too heavy. Evals only for a skill that keeps misbehaving.
