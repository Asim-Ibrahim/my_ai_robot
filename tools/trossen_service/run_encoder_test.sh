#!/usr/bin/env bash
# Official Trossen Gripper Encoder Test (interactive).
set -eu

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$REPO_ROOT"

FOLLOWER_IP="${FOLLOWER_IP:-}"
if [[ -z "$FOLLOWER_IP" && -f "$REPO_ROOT/config/solo.local.env" ]]; then
  # shellcheck disable=SC1091
  source "$REPO_ROOT/config/solo.local.env"
fi
FOLLOWER_IP="${FOLLOWER_IP:-192.168.1.3}"

SCRIPT="$REPO_ROOT/tools/trossen_service/encoder_test/encoder_test.py"
if [[ ! -f "$SCRIPT" ]]; then
  echo "Missing $SCRIPT — re-download encoder_test.zip from Trossen docs." >&2
  exit 1
fi

# Official script hardcodes IP_ADDRESS; patch a temp copy for this kit.
TMP="$(mktemp)"
sed "s/^IP_ADDRESS = \".*\"/IP_ADDRESS = \"${FOLLOWER_IP}\"/" "$SCRIPT" >"$TMP"

echo "Running Trossen Encoder Test against follower ${FOLLOWER_IP}"
echo "Follow every power / gripper prompt carefully."
echo "Keep only the follower arm powered on."
uv run python "$TMP"
rm -f "$TMP"
