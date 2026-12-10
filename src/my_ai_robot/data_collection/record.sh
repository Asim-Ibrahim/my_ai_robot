#!/usr/bin/env bash
set -eu

# shellcheck source=/dev/null
source "$(cd "$(dirname "$0")/../../.." && pwd)/scripts/_common.sh"
require_cameras

mkdir -p "$DATASET_ROOT_ABS"

uv run lerobot-record \
  --robot.type=widowxai_follower_robot \
  --robot.ip_address="$FOLLOWER_IP" \
  --robot.id=follower \
  --robot.cameras="$(follower_cameras)" \
  --teleop.type=widowxai_leader_teleop \
  --teleop.ip_address="$LEADER_IP" \
  --teleop.id=leader \
  --display_data=true \
  --dataset.repo_id="$REPO_ID" \
  --dataset.root="$DATASET_ROOT_ABS" \
  --dataset.fps="$FPS" \
  --dataset.episode_time_s="$EPISODE_TIME_S" \
  --dataset.reset_time_s="$RESET_TIME_S" \
  --dataset.num_episodes="$NUM_EPISODES" \
  --dataset.push_to_hub="$PUSH_TO_HUB" \
  --dataset.single_task="$TASK" \
  --dataset.streaming_encoding=true \
  --dataset.encoder_threads=2
