#!/usr/bin/env bash
# Shared helpers for data collection and training scripts.
# shellcheck disable=SC2034

set -eu

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

# shellcheck source=/dev/null
source "$REPO_ROOT/config/solo.env"

if [[ -f "$REPO_ROOT/config/solo.local.env" ]]; then
  # shellcheck source=/dev/null
  source "$REPO_ROOT/config/solo.local.env"
fi

require_cameras() {
  if [[ -z "${CAM_WRIST_SERIAL}" ]]; then
    echo "Set CAM_WRIST_SERIAL before running." >&2
    echo "Edit config/solo.env or create config/solo.local.env from the example." >&2
    exit 1
  fi
}

follower_cameras() {
  # Single RealSense for the current kit (cam_wrist only).
  printf '{ cam_wrist: {type: intelrealsense, serial_number_or_name: "%s", width: 640, height: 480, fps: %s} }' \
    "$CAM_WRIST_SERIAL" "$FPS"
}

DATASET_ROOT_ABS="$REPO_ROOT/$DATASET_ROOT"
OUTPUT_DIR_ABS="$REPO_ROOT/$OUTPUT_DIR"
if [[ "$POLICY_PATH" != /* ]]; then
  POLICY_PATH_ABS="$REPO_ROOT/$POLICY_PATH"
else
  POLICY_PATH_ABS="$POLICY_PATH"
fi
