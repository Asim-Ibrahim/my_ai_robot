#!/usr/bin/env bash
# Official Trossen Arm Homing (interactive — requires homing jigs).
set -eu

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$REPO_ROOT"

FOLLOWER_IP="${FOLLOWER_IP:-}"
if [[ -z "$FOLLOWER_IP" && -f "$REPO_ROOT/config/solo.local.env" ]]; then
  # shellcheck disable=SC1091
  source "$REPO_ROOT/config/solo.local.env"
fi
FOLLOWER_IP="${FOLLOWER_IP:-192.168.1.3}"

SCRIPT="$REPO_ROOT/tools/trossen_service/homing/trossen_arm_homing.py"
if [[ ! -f "$SCRIPT" ]]; then
  echo "Missing $SCRIPT — re-download trossen_arm_homing.zip from Trossen docs." >&2
  exit 1
fi

echo "Running Trossen Arm Homing against follower ${FOLLOWER_IP}"
echo "Install base + wrist homing jigs and close gripper carriages before continuing."
uv run python "$SCRIPT" --ip "$FOLLOWER_IP"
