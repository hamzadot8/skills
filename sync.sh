#!/usr/bin/env bash
# Move new skills, agents and guides from ~/.claude into this repo, then link everything back.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
target="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"

# These must be real folders. If stow linked a whole folder, everything Claude writes there would land in this public repo.
mkdir -p "$target"/{skills,agents,guides}

for path in "$target"/{skills,agents,guides}/*; do
  item="${path#"$target"/}"
  case "$item" in skills/synced | skills/rex) continue ;; esac # written by claude.ai and by the rex CLI
  [[ -L "$path" || ! -e "$path" ]] && continue
  if [[ -e "claude/$item" ]]; then
    echo "$item exists in both places. Keep one copy, then run this again: $path" >&2
    exit 1
  fi
  mv "$path" "claude/$item"
  echo "added $item"
done

stow --dir="$PWD" --target="$target" claude
git status --short
