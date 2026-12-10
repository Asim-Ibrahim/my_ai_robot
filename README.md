# my-ai-robot

Solo WidowX AI kit (one follower + one leader) using the [Trossen LeRobot plugins](https://docs.trossenrobotics.com/trossen_arm/main/tutorials/lerobot_plugin.html) inside this project.

- Robot: `widowxai_follower_robot`
- Teleop: `widowxai_leader_teleop`
- Cameras: one Intel RealSense (`cam_wrist`) for current teleop tests
- First policy: LeRobot **ACT** (PyTorch) via `lerobot-train`

This workspace follows [Use in Your Own Project](https://docs.trossenrobotics.com/trossen_arm/main/tutorials/lerobot_plugin/use_in_your_project.html). Commands run from the **repo root** with `uv run`.

## Setup

```bash
uv sync
```

Copy and fill your RealSense serials (and IPs if they differ from the defaults):

```bash
cp config/solo.local.env.example config/solo.local.env
# edit CAM_MAIN_SERIAL, CAM_WRIST_SERIAL, FOLLOWER_IP, LEADER_IP
```

Shared defaults live in [`config/solo.env`](config/solo.env). Local overrides load from `config/solo.local.env` when present.

## Workflow

```mermaid
flowchart LR
  teleop[teleoperate] --> record[record]
  record --> viz[visualize]
  record --> replay[replay]
  record --> train[train ACT]
  train --> eval[rollout eval]
```

### Gripper Joint 6 fault

If teleop dies with `Joint 6 position limit exceeded`, this is a Trossen gripper encoder / homing issue (not LeRobot calibrate):

```bash
./scripts/check_follower_gripper.sh
./tools/trossen_service/run_encoder_test.sh   # interactive
./tools/trossen_service/run_homing.sh         # needs homing jigs
```

Details: [`tools/trossen_service/README.md`](tools/trossen_service/README.md) and [Trossen Service docs](https://docs.trossenrobotics.com/trossen_arm/main/service.html).

### 1. Teleoperate

```bash
./src/my_ai_robot/data_collection/teleoperate.sh
```

### 2. Record episodes

Defaults: 2 episodes, 45 s record / 15 s reset, local dataset `local/widowxai-solo` under `data/widowxai-solo`.

```bash
./src/my_ai_robot/data_collection/record.sh
NUM_EPISODES=25 TASK="Pick up the cube" ./src/my_ai_robot/data_collection/record.sh
```

### 3. Visualize / replay / delete

```bash
EPISODE_INDEX=0 ./src/my_ai_robot/data_collection/visualize.sh
EPISODE_INDEX=0 ./src/my_ai_robot/data_collection/replay.sh
./src/my_ai_robot/data_collection/delete.sh 0 2
```

### 4. Train ACT

```bash
./src/my_ai_robot/training/train.sh
RESUME=true ./src/my_ai_robot/training/train.sh
```

Checkpoints land in `outputs/train/act_widowxai_solo/checkpoints/`.

### 5. Evaluate on the robot

LeRobot **0.7** deploys policies with `lerobot-rollout` (not `lerobot-record --policy.path`).

```bash
./src/my_ai_robot/training/eval.sh
DURATION=30 TASK_PROMPT="Grab the cube" ./src/my_ai_robot/training/eval.sh
```

## Docs

- [LeRobot Plugin overview](https://docs.trossenrobotics.com/trossen_arm/main/tutorials/lerobot_plugin.html)
- [Teleoperation](https://docs.trossenrobotics.com/trossen_arm/main/tutorials/lerobot_plugin/teleoperation.html)
- [Record episodes](https://docs.trossenrobotics.com/trossen_arm/main/tutorials/lerobot_plugin/record_episode.html)
- [Train and evaluate](https://docs.trossenrobotics.com/trossen_arm/main/tutorials/lerobot_plugin/train_and_evaluate.html)
- [Use in your own project](https://docs.trossenrobotics.com/trossen_arm/main/tutorials/lerobot_plugin/use_in_your_project.html)

Later policies (π₀.₅ / SmolVLA) need `lerobot[pi]` or `lerobot[smolvla]` added to `pyproject.toml`; start with ACT until you have a solid dataset.
