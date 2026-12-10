#!/usr/bin/env bash
set -eu

# shellcheck source=/dev/null
source "$(cd "$(dirname "$0")/../../.." && pwd)/scripts/_common.sh"
require_cameras

DURATION="${DURATION:-60}"
TASK_PROMPT="${TASK_PROMPT:-$TASK}"

uv run lerobot-rollout \
  --strategy.type=base \
  --inference.type=sync \
  --policy.path="$POLICY_PATH_ABS" \
  --robot.type=widowxai_follower_robot \
  --robot.ip_address="$FOLLOWER_IP" \
  --robot.id=follower \
  --robot.cameras="$(follower_cameras)" \
  --task="$TASK_PROMPT" \
  --duration="$DURATION" \
  --display_data=true
