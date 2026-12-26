#!/bin/sh
# Copy every skill in this repo into a project's .claude/skills and .agents/skills.
# Usage: ./sync.sh [project-dir]
# project-dir defaults to the current directory.
set -eu

repo=$(cd "$(dirname "$0")" && pwd -P)
project=${1:-.}

if [ ! -d "$project" ]; then
  echo "No such project directory: $project" >&2
  exit 1
fi

project=$(cd "$project" && pwd -P)

inside_repo() {
  path=$1
  case "$path" in
    "$repo"|"$repo"/*) return 0 ;;
    *) return 1 ;;
  esac
}

if inside_repo "$project"; then
  echo "Refusing to copy skills into the skills repo itself" >&2
  exit 1
fi

version=$(git -C "$repo" rev-parse HEAD 2>/dev/null || echo unknown)

for target in "$project/.claude/skills" "$project/.agents/skills"; do
  mkdir -p "$target"
  real_target=$(cd "$target" && pwd -P)
  if inside_repo "$real_target"; then
    echo "Refusing to copy skills into $target: it points inside the skills repo" >&2
    exit 1
  fi
  for skill in "$repo"/skills/*; do
    [ -d "$skill" ] || continue
    name=$(basename "$skill")
    dest="$target/$name"
    if [ -e "$dest" ]; then
      real_dest=$(cd "$dest" && pwd -P)
      if inside_repo "$real_dest"; then
        echo "Refusing to replace $dest: it points inside the skills repo" >&2
        exit 1
      fi
    fi
    rm -rf "$dest"
    cp -R "$skill" "$dest"
    echo "Copied $name to $dest"
  done
  printf '%s\n' "$version" > "$target/.sv-skills-version"
  echo "Wrote $target/.sv-skills-version"
done
