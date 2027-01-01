#!/usr/bin/env bash

set -euo pipefail

root="$(git rev-parse --show-toplevel)"

update_repository() {
  local marker="$1"
  local repository="${marker%/.git}"
  local branch upstream

  repository="$(git -C "$repository" rev-parse --show-toplevel)"
  branch="$(git -C "$repository" branch --show-current)"

  if [[ -z "$branch" ]]; then
    echo "ERROR: $repository has a detached HEAD; refusing to update it." >&2
    return 1
  fi

  if ! upstream="$(git -C "$repository" rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' 2>/dev/null)"; then
    echo "ERROR: $repository branch '$branch' has no upstream; refusing to update it." >&2
    return 1
  fi

  echo "Updating $repository ($branch -> $upstream)"
  git -C "$repository" fetch --all --prune
  git -C "$repository" merge --ff-only "$upstream"
  echo "Updated $repository to $(git -C "$repository" rev-parse --short HEAD)"
}

find "$root" -mindepth 2 -name .git -prune -print0 |
  while IFS= read -r -d '' marker; do
    update_repository "$marker"
  done
