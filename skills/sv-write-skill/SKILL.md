---
name: sv-write-skill
description: Creates or changes a skill in the SV-SKILLS set. Type /sv-write-skill [what it should do]. Drafts a five-line card for the user to approve, then writes the skill, installs it for Claude Code and Codex, and updates DESIGN.md.
argument-hint: "[what the skill should do, or the skill to change]"
disable-model-invocation: true
---

# Write skill

- **Does:** creates or changes a skill in this set.
- **How:** drafts the card and the decisions that are the user's, writes the skill once they approve, installs it and updates `DESIGN.md`.
- **When:** only when the user types it.
- **Settings:** no evals, except for a skill that keeps misbehaving.
- **Reports:** what it wrote, what's untested, and a real task to try it on.

## 1. Read the set

Find the skills repo by following this skill's installed link, with `readlink ~/.agents/skills/sv-write-skill` or `readlink ~/.claude/skills/sv-write-skill`. Work there, whatever project is open.

Read `DESIGN.md` and the skills closest to the request. If an existing skill already covers most of it, propose changing that one instead of adding another.

## 2. Draft the card

Show the five lines from "Skill card" in `DESIGN.md`: Does, How, When, Settings, Reports. For a change to an existing skill, show only the lines that change, or one sentence if none do.

Under it, ask only the decisions that are the user's, numbered, each with a recommended answer. What the skill does, when it runs and what it may touch are theirs. Outline, wording and file layout are yours; don't ask about them.

Wait for a yes.

## 3. Write it

Create `skills/sv-[name]/SKILL.md`, shaped like the others: frontmatter, the card, then numbered steps.

- **Description:** it's all an agent sees when choosing a skill, so say what triggers it, in words the user would type, and what it's not for. Avoid ` #` and `: ` in it: YAML cuts the text off at the first and fails on the second.
- **Only when typed:** add `disable-model-invocation: true` to the frontmatter for Claude Code, and `agents/openai.yaml` with `allow_implicit_invocation: false` under `policy` for Codex.
- **Any agent:** name the outcome, not one agent's tool. Where a step needs something an agent may lack, such as subagents, say what to do without it.
- **Any repo:** include a rule only if it's likely to matter in most repos, not because of one incident. The repo may be public, so leave out names and data from other projects.
- **Short:** cut anything a capable agent would do anyway. Move long templates to their own file and link them.
- **Safe:** ask before anything other people will see, such as an issue, comment or PR.

## 4. Install and record

Run `./install.sh` from the skills repo. Update the skill's row in `DESIGN.md`, or add one. Read the finished skill once as an agent that knows nothing about this conversation, and fix what it couldn't follow.

Commit the skill and `DESIGN.md` together. Don't push.

## 5. Report

What you wrote, with a link to the file; what's untested; and one real task from the user's current work to try it on. If the installed skill doesn't show up, a new session will load it.
