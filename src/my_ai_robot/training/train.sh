#!/usr/bin/env bash
set -eu

# shellcheck source=/dev/null
source "$(cd "$(dirname "$0")/../../.." && pwd)/scripts/_common.sh"

mkdir -p "$OUTPUT_DIR_ABS"

RESUME="${RESUME:-false}"

if [[ "$RESUME" == "true" ]]; then
  CONFIG_PATH="$OUTPUT_DIR_ABS/checkpoints/last/pretrained_model/train_config.json"
  if [[ ! -f "$CONFIG_PATH" ]]; then
    echo "No checkpoint config at $CONFIG_PATH" >&2
    exit 1
  fi
  uv run lerobot-train \
    --config_path="$CONFIG_PATH" \
    --resume=true
else
  uv run lerobot-train \
    --dataset.repo_id="$REPO_ID" \
    --dataset.root="$DATASET_ROOT_ABS" \
    --policy.type=act \
    --policy.device="$POLICY_DEVICE" \
    --output_dir="$OUTPUT_DIR_ABS" \
    --job_name="$JOB_NAME" \
    --trackio.enable=false
fi
