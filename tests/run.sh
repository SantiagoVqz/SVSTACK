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

# Attended sv-build stays the default and keeps its waits.
need "$root/skills/sv-build/SKILL.md" "while they're present"
need "$root/skills/sv-build/SKILL.md" "Ask anything else now, in one round"
need "$root/skills/sv-build/SKILL.md" "wait for the user's yes"
need "$root/skills/sv-build/SKILL.md" "ask to push and open the PR"
need "$root/skills/sv-build/SKILL.md" "On yes, run"

# Unattended sv-build is opt-in only.
need "$root/skills/sv-build/SKILL.md" "Unattended is on only when the caller passes \`unattended\`"
need "$root/skills/sv-build/SKILL.md" "Don't open a PR and don't push those changes"
need "$root/skills/sv-build/SKILL.md" "Never merge"

# Local sv-reflect stays readlink + uncommitted.
need "$root/skills/sv-reflect/SKILL.md" "readlink ~/.claude/skills/sv-reflect"
need "$root/skills/sv-reflect/SKILL.md" "leave it uncommitted"
need "$root/skills/sv-reflect/SKILL.md" "Don't push"

# Cloud sv-reflect finds the skills repo and opens PRs.
need "$root/skills/sv-reflect/SKILL.md" "skills repo URL"
need "$root/skills/sv-reflect/SKILL.md" "one PR on the project repo"
need "$root/skills/sv-reflect/SKILL.md" "one PR on the skills repo"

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
