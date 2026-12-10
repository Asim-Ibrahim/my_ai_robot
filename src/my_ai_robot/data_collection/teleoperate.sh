#!/usr/bin/env bash
set -eu

# shellcheck source=/dev/null
source "$(cd "$(dirname "$0")/../../.." && pwd)/scripts/_common.sh"
require_cameras

uv run lerobot-teleoperate \
  --robot.type=widowxai_follower_robot \
  --robot.ip_address="$FOLLOWER_IP" \
  --robot.id=follower \
  --robot.cameras="$(follower_cameras)" \
  --teleop.type=widowxai_leader_teleop \
  --teleop.ip_address="$LEADER_IP" \
  --teleop.id=leader \
  --fps="$FPS" \
  --display_data=true
