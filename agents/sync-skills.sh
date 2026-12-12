#!/usr/bin/env bash
# Put every skill in this repo on both agents (Claude Code and Codex).
#   agents/skills/<name>/      vendored skills, copied as they are
#   EXTERNAL entries below     cloned at a pinned commit, then copied
# Usage: agents/sync-skills.sh [--dry-run]
# Claude Code reads ~/.claude/skills. Codex reads ~/.codex/skills and ~/.agents/skills;
# ui-ux-pro-max already lives in ~/.agents/skills (its installer put it there), so it is only added for Claude.
set -euo pipefail

root="$(cd "$(dirname "$0")" && pwd)"
dry=0; [ "${1:-}" = "--dry-run" ] && dry=1
claude="$HOME/.claude/skills"; codex="$HOME/.codex/skills"
run() { if [ $dry = 1 ]; then echo "[dry-run] $*"; else "$@"; fi; }

# install_dir <source dir> <install name> <target...>
install_dir() {
  local src="$1" name="$2"; shift 2
  for t in "$@"; do
    run mkdir -p "$t"
    run rsync -a --delete --exclude .git "$src/" "$t/$name/"
    echo "$name -> $t"
  done
}

# 1. Vendored skills
for d in "$root"/skills/*/; do
  name="$(basename "$d")"
  if [ "$name" = "ui-ux-pro-max" ]; then install_dir "$d" "$name" "$claude"; else install_dir "$d" "$name" "$claude" "$codex"; fi
done

# 2. External skills pinned in EXTERNAL.md: name | repo | commit | path inside repo
externals=(
  "hallmark|https://github.com/Nutlope/hallmark|04977e15f3dfd6ee4b74c887dac3eb52665d6c92|skills/hallmark"
  "design-taste-frontend|https://github.com/Leonxlnx/taste-skill|952435f63acece7d2fcb4b4d3c1786c1c43603e0|skills/taste-skill"
  "diagram-design|https://github.com/cathrynlavery/diagram-design|f2013f5efdaedc65706aaf4fecedce7687c1223e|skills/diagram-design"
)
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
for e in "${externals[@]}"; do
  IFS='|' read -r name repo sha sub <<<"$e"
  if [ $dry = 1 ]; then echo "[dry-run] clone $repo @ $sha -> $name"; continue; fi
  git init -q "$tmp/$name" && git -C "$tmp/$name" fetch -q --depth 1 "$repo" "$sha"
  git -C "$tmp/$name" checkout -q FETCH_HEAD
  install_dir "$tmp/$name/$sub" "$name" "$claude" "$codex"
done

echo "Impeccable is a plugin: see agents/skills/EXTERNAL.md"
