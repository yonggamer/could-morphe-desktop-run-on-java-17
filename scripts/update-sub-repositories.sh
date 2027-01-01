#!/usr/bin/env bash

set -euo pipefail

root="$(git rev-parse --show-toplevel)"

update_repository() {
  local marker="$1"
  local repository="${marker%/.git}"
  local branch upstream relative index_entry is_submodule=false

  repository="$(git -C "$repository" rev-parse --show-toplevel)"
  relative="${repository#"$root"/}"
  index_entry="$(git -C "$root" ls-files --stage -- "$relative" 2>/dev/null || true)"
  if [[ "$index_entry" == 160000* ]]; then
    is_submodule=true
  fi

  branch="$(git -C "$repository" branch --show-current)"

  if [[ -z "$branch" ]]; then
    if [[ "$is_submodule" == true ]]; then
      echo "Updating detached submodule $repository to its remote branch tip"
      git -C "$root" submodule update --init --remote -- "$relative"
      git -C "$root" add -- "$relative"
      echo "Staged submodule pointer $repository at $(git -C "$repository" rev-parse --short HEAD)"
      return
    fi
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

  if [[ "$is_submodule" == true ]]; then
    git -C "$root" add -- "$relative"
    echo "Staged submodule pointer $repository at $(git -C "$repository" rev-parse --short HEAD)"
  fi
}

find "$root" -mindepth 2 -name .git -prune -print0 |
  while IFS= read -r -d '' marker; do
    update_repository "$marker"
  done
