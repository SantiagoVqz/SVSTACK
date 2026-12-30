#!/bin/sh
# Checks skill text a user or agent relies on, then runs the sync script against a scratch project.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd -P)
fail=0

need() {
  file=$1
  pattern=$2
  if ! grep -F -q -- "$pattern" "$file"; then
    echo "missing in $file: $pattern" >&2
    fail=1
  fi
}

build="$root/skills/sv-build/SKILL.md"
reflect="$root/skills/sv-reflect/SKILL.md"
interview="$root/skills/sv-interview/SKILL.md"
review="$root/skills/sv-review/SKILL.md"
setup="$root/skills/sv-setup/SKILL.md"
setup_template="$root/skills/sv-setup/agents-template.md"
app_map_template="$root/skills/sv-setup/app-map-template.md"

# sv-build and sv-reflect have no modes.
if grep -rniE "(un)?attended" "$root/skills" "$root/DESIGN.md"; then
  echo "a skill or DESIGN.md still mentions attended or unattended" >&2
  fail=1
fi

# sv-build asks only when it matters, and keeps working meanwhile.
need "$build" "Several related items"
need "$build" "changes the goal"
need "$build" "names the risky change itself"
need "$build" "Someone else's comment"
need "$build" "Three different approaches"
need "$build" "Never weaken the check"
need "$build" "the answer can't affect"

# sv-build splits big work and opens PRs that are ready to check.
need "$build" "Only the last PR closes the issue"
need "$build" "base it on that branch"
need "$build" "without asking"
need "$build" "open it as a draft"
need "$build" "CI failure the change caused"
need "$build" "Never merge"
need "$build" "details from other projects"
need "$build" "Unrelated problems"

# Builds run side by side, each in its own worktree.
need "$build" "Work in a worktree of your own"
need "$build" "Never stop a server you didn't start"
need "$build" "Never reset, migrate or recreate a shared one"
need "$build" '"Second copy" line'
need "$setup" "Second copy"
need "$app_map_template" "Second copy"

# Interview drafts the decision record, build commits it, and later agents read it.
need "$interview" "rejected a real alternative"
need "$interview" "Don't commit it"
need "$build" "If Done asks for a decision record"
need "$build" "Replaced by"
need "$build" "goes against a decision record"
need "$review" "Decision records"
need "$setup_template" "## Decision records"

# sv-review waits for the user between PRs that build on each other, and lets unrelated ones run in parallel.
need "$review" "wait for the user's go"
need "$review" "review them in parallel if you can, otherwise one after another"
need "$review" 'One builds on another, or the user says "one by one"'

# sv-reflect always waits for approval.
need "$reflect" "Wait for the user's answer, and apply only the numbers they approve"

# Local sv-reflect stays readlink + uncommitted.
need "$reflect" "readlink ~/.claude/skills/sv-reflect"
need "$reflect" "leave it uncommitted"
need "$reflect" "Don't push"

# Cloud sv-reflect finds the skills repo and opens PRs.
need "$reflect" "skills repo URL"
need "$reflect" "one PR on the project repo"
need "$reflect" "one PR on the skills repo"

if [ ! -x "$root/sync.sh" ]; then
  echo "missing executable $root/sync.sh" >&2
  fail=1
else
  scratch=$(mktemp -d)
  trap 'rm -rf "$scratch"' EXIT
  "$root/sync.sh" "$scratch"
  for name in sv-build sv-reflect sv-review; do
    if [ ! -f "$scratch/.claude/skills/$name/SKILL.md" ]; then
      echo "sync did not copy $name into .claude/skills" >&2
      fail=1
    fi
    if [ ! -f "$scratch/.agents/skills/$name/SKILL.md" ]; then
      echo "sync did not copy $name into .agents/skills" >&2
      fail=1
    fi
  done
  if [ ! -f "$scratch/.claude/skills/.sv-skills-version" ]; then
    echo "sync did not write .claude/skills/.sv-skills-version" >&2
    fail=1
  fi
  if [ ! -f "$scratch/.agents/skills/.sv-skills-version" ]; then
    echo "sync did not write .agents/skills/.sv-skills-version" >&2
    fail=1
  fi
  version=$(cat "$scratch/.claude/skills/.sv-skills-version")
  expected=$(git -C "$root" rev-parse HEAD)
  if [ "$version" != "$expected" ]; then
    echo "version marker is '$version', expected $expected" >&2
    fail=1
  fi
  # A second run replaces the copies and leaves other project skills alone.
  mkdir -p "$scratch/.claude/skills/other-skill"
  echo keep > "$scratch/.claude/skills/other-skill/SKILL.md"
  echo stale > "$scratch/.claude/skills/sv-build/SKILL.md"
  "$root/sync.sh" "$scratch"
  if ! grep -F -q "name: sv-build" "$scratch/.claude/skills/sv-build/SKILL.md"; then
    echo "second sync did not refresh sv-build" >&2
    fail=1
  fi
  if [ ! -f "$scratch/.claude/skills/other-skill/SKILL.md" ]; then
    echo "sync removed a skill that is not from this repo" >&2
    fail=1
  fi
  # A project skills folder that points at this repo must not delete the source skills.
  clone=$(mktemp -d)
  linked=$(mktemp -d)
  git clone --local "$root" "$clone" >/dev/null
  cp "$root/sync.sh" "$clone/sync.sh"
  mkdir -p "$linked/.claude"
  ln -s "$clone/skills" "$linked/.claude/skills"
  if "$clone/sync.sh" "$linked"; then
    echo "sync should refuse a project skills folder that points into the skills repo" >&2
    fail=1
  fi
  if [ ! -f "$clone/skills/sv-build/SKILL.md" ]; then
    echo "sync deleted source skills when the project folder pointed at them" >&2
    fail=1
  fi
  rm -rf "$clone" "$linked"
fi

if [ "$fail" -ne 0 ]; then
  echo "FAIL" >&2
  exit 1
fi
echo "PASS"
