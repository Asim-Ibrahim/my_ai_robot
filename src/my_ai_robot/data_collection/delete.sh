#!/usr/bin/env bash
set -eu

# shellcheck source=/dev/null
source "$(cd "$(dirname "$0")/../../.." && pwd)/scripts/_common.sh"

if [[ "$#" -lt 1 ]]; then
  echo "Usage: $0 <episode_index> [episode_index ...]" >&2
  exit 1
fi

EPISODE_INDICES=$(IFS=,; echo "$*")

EDIT_ARGS=(
  --repo_id="$REPO_ID"
  --root="$DATASET_ROOT_ABS"
  --operation.type=delete_episodes
  --operation.episode_indices="[$EPISODE_INDICES]"
)

if [[ -n "${NEW_REPO_ID:-}" ]]; then
  EDIT_ARGS+=(--new_repo_id="$NEW_REPO_ID")
fi
if [[ -n "${NEW_ROOT:-}" ]]; then
  EDIT_ARGS+=(--new_root="$NEW_ROOT")
fi

uv run lerobot-edit-dataset "${EDIT_ARGS[@]}"
