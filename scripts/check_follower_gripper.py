#!/usr/bin/env python3
"""Diagnose follower Joint 6 (gripper) against Trossen position limits.

Connects with clear_error=True, prints Joint 6 position vs [-0.004, 0.044],
and exits non-zero if out of range. Does not command large motions.
"""

from __future__ import annotations

import os
import sys
from pathlib import Path

import trossen_arm

# Official soft range from the Joint 6 limit-exceeded error message.
JOINT6_POS_MIN = -0.004
JOINT6_POS_MAX = 0.044
JOINT_INDEX = 6


def load_follower_ip() -> str:
    repo_root = Path(__file__).resolve().parents[1]
    env_files = [repo_root / "config" / "solo.env", repo_root / "config" / "solo.local.env"]
    values: dict[str, str] = {}
    for path in env_files:
        if not path.is_file():
            continue
        for line in path.read_text().splitlines():
            line = line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            key, raw = line.split("=", 1)
            values[key.strip()] = raw.strip().strip('"').strip("'")
    ip = os.environ.get("FOLLOWER_IP") or values.get("FOLLOWER_IP") or "192.168.1.2"
    # solo.env uses ${FOLLOWER_IP:-...}; prefer local override / env over that form.
    if ip.startswith("${"):
        ip = "192.168.1.2"
    return ip


def main() -> int:
    ip = load_follower_ip()
    print(f"Connecting to follower at {ip} (clear_error=True)...")
    driver = trossen_arm.TrossenArmDriver()
    try:
        driver.configure(
            model=trossen_arm.Model.wxai_v0,
            end_effector=trossen_arm.StandardEndEffector.wxai_v0_follower,
            serv_ip=ip,
            clear_error=True,
        )
    except Exception as exc:  # noqa: BLE001 — surface controller errors to the operator
        print(f"configure() failed: {exc}", file=sys.stderr)
        print(
            "Power-cycle the follower, then retry. If Joint 6 keeps faulting, run the "
            "Trossen Encoder Test / Arm Homing scripts under tools/trossen_service/.",
            file=sys.stderr,
        )
        return 2

    try:
        positions = list(driver.get_all_positions())
        gripper_pos = float(driver.get_gripper_position())
        n = driver.get_num_joints()
        print(f"num_joints={n}")
        print(f"all_positions={positions}")
        print(f"gripper_position (Joint {JOINT_INDEX})={gripper_pos:.6f} m")
        print(f"allowed_range=[{JOINT6_POS_MIN:.6f}, {JOINT6_POS_MAX:.6f}] m")

        in_range = JOINT6_POS_MIN <= gripper_pos <= JOINT6_POS_MAX
        if in_range:
            print("RESULT: Joint 6 IN RANGE — safe to retry teleop.")
            return 0

        print("RESULT: Joint 6 OUT OF RANGE — do not run teleop yet.", file=sys.stderr)
        print(
            "Next steps (official Trossen service):\n"
            "  1) tools/trossen_service/encoder_test/  — Encoder Test Script\n"
            "  2) tools/trossen_service/homing/        — Arm Homing "
            "(needs homing jigs)\n"
            "Docs: https://docs.trossenrobotics.com/trossen_arm/main/service.html\n"
            "Support: https://www.trossenrobotics.com/support",
            file=sys.stderr,
        )
        return 1
    finally:
        if driver.get_is_configured():
            driver.cleanup()


if __name__ == "__main__":
    raise SystemExit(main())
