#!/usr/bin/env bash
set -eu

# shellcheck source=/dev/null
source "$(cd "$(dirname "$0")/../../.." && pwd)/scripts/_common.sh"

EPISODE_INDEX="${EPISODE_INDEX:-0}"

uv run lerobot-replay \
  --robot.type=widowxai_follower_robot \
  --robot.ip_address="$FOLLOWER_IP" \
  --robot.id=follower \
  --dataset.repo_id="$REPO_ID" \
  --dataset.root="$DATASET_ROOT_ABS" \
  --dataset.fps="$FPS" \
  --dataset.episode="$EPISODE_INDEX"
