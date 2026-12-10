#!/usr/bin/env bash
set -eu

# shellcheck source=/dev/null
source "$(cd "$(dirname "$0")/../../.." && pwd)/scripts/_common.sh"

EPISODE_INDEX="${EPISODE_INDEX:-0}"

uv run lerobot-dataset-viz \
  --repo-id "$REPO_ID" \
  --root "$DATASET_ROOT_ABS" \
  --mode local \
  --episode-index "$EPISODE_INDEX"
