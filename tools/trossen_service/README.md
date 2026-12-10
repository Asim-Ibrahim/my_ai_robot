# Trossen service tools (Joint 6 / gripper)

Official Trossen scripts downloaded from
[Service and Maintenance](https://docs.trossenrobotics.com/trossen_arm/main/service.html).
Use these when teleop fails with:

`Joint 6 position limit exceeded: expected in range [-0.004000, 0.044000]`

Follower IP in this project: `192.168.1.2` (see `config/solo.local.env`).

## 0. Quick Joint 6 check

From the repo root (arm powered, reachable):

```bash
./scripts/check_follower_gripper.sh
```

## 1. Encoder Test (interactive — physical power cycles)

Requires **only the follower** powered. You must open/close the gripper and power-cycle when prompted.

```bash
./tools/trossen_service/run_encoder_test.sh
```

- **PASS** → encoder OK; proceed to Arm Homing if Joint 6 is still out of range.
- **FAIL** → contact https://www.trossenrobotics.com/support (do not widen joint limits).

## 2. Arm Homing (interactive — needs homing jigs)

Print/use the official jigs from the docs Downloads page (`homing_jigs.zip`).

```bash
./tools/trossen_service/run_homing.sh
```

Or:

```bash
cd /home/admin1/my_ai_robot
uv run python tools/trossen_service/homing/trossen_arm_homing.py --ip 192.168.1.2
```

## 3. Retest teleop

```bash
./scripts/check_follower_gripper.sh
./src/my_ai_robot/data_collection/teleoperate.sh
```

Only when the diagnostic reports Joint 6 **IN RANGE**.
