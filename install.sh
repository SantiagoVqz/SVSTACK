#!/bin/sh
set -eu

repo=$(cd "$(dirname "$0")" && pwd -P)
status=0

for target in "$HOME/.claude/skills" "$HOME/.agents/skills"; do
  mkdir -p "$target"
  for skill in "$repo"/skills/*; do
    link="$target/$(basename "$skill")"
    if [ -e "$link" ] && [ ! -L "$link" ]; then
      echo "Skipped $link: it exists and isn't a link" >&2
      status=1
      continue
    fi
    ln -sfn "$skill" "$link"
    echo "Linked $link"
  done
done

exit $status
