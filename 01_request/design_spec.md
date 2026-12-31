# 风驰 WINDTRACK — 设计与数值规格

## 1. 画面与坐标
- 视口 1280×720，stretch=canvas_items；世界坐标 x 向右、y 向下；地面顶面 y = 360。
- 色值：背景 #0b1026，平台 #2de2e6，玩家 #ffd166，金币 #f9c74f，终点 #7bff00，幽灵 rgba(255,255,255,0.35)。
- 玩家为 28×44 矩形（滑铲高 24）；金币 12×12（拾取判定半径 16）；终点线 8×160；摄像机跟随玩家 x。

## 2. 数值表（runner_model.gd 常量）

| 常量 | 值 | 说明 |
|---|---|---|
| GRAVITY | 1800.0 | 重力加速度 px/s² |
| JUMP_VELOCITY | -540.0 | 地面起跳初速（理论跳高 v²/2g = 81 px） |
| DOUBLE_JUMP_VELOCITY | -460.0 | 二段跳初速 |
| MOVE_ACCEL | 1800.0 | 水平加速度 |
| MOVE_MAX | 300.0 | 最大水平速度 |
| FRICTION | 2200.0 | 无输入时的水平减速 |
| DASH_SPEED / DASH_DURATION / DASH_COOLDOWN | 640 / 0.18 / 1.2 | 冲刺速度、时长、冷却 |
| SLIDE_DURATION | 0.45 | 滑铲时长 |
| BODY_W / BODY_H / SLIDE_H | 28 / 44 / 24 | 身体尺寸 |
| COIN_RADIUS | 16 | 金币拾取判定外扩 |
| FALL_LIMIT | 560 | 掉出此 y 值即重生 |

## 3. 状态机
idle → run（|vx|>5）→ jump（离地）→ dash（冲刺中）→ slide（滑铲中）→ finish（完赛）。
跳跃逻辑：地面跳后 jumps_left=1；空中可再用 1 次（-460），用后 jumps_left=0；落地重置为 2。
冲刺：期间 vx=±640、vy=0；结束后 dash_cd 从 1.2 倒数，倒数期间不能再冲。
滑铲：落地且不在滑铲中才可触发；期间 body_height()=24；结束回 44。
重生：y>560 或 respawn() → 回到 respawn_point，速度清零。
检查点：x >= 检查点 x 即把 respawn_point 设为该点（已触发标记 done）。

## 4. 输入动作（input_setup.gd · InputMap）

| 动作 | 键 |
|---|---|
| move_left | A / ← |
| move_right | D / → |
| jump | Space / W / ↑ |
| dash | Shift |
| slide | S / ↓ |
| restart | R |
| pause | P |
| ghost | G |
| track_1 / track_2 / track_3 | 1 / 2 / 3 |

## 5. 关卡数据（data/tracks/track_N.json）

    {"id": "track_1", "name": "晨雾栈道", "start": {"x": 60, "y": 360},
     "goal_x": 2400, "par_time": 22.0,
     "platforms": [{"x":0,"y":360,"w":420,"h":60}, ...],
     "coins": [{"x":300,"y":322}, ...],
     "checkpoints": [{"x":900,"y":360}, ...]}

三条赛道：track_1 晨雾栈道（par 22s）、track_2 霓虹坡道（par 26s）、track_3 云顶风塔（par 30s）。

## 6. 工程结构（参考成品）
    project.godot / main.tscn
    scripts/runner_model.gd    确定性运动逻辑（纯 RefCounted，可 headless 测）
    scripts/track_library.gd   读取并校验 3 条 JSON 赛道
    scripts/input_setup.gd     InputMap 动作注册
    scripts/ghost_recorder.gd  0.1s 采样幽灵记录与回放
    scripts/game.gd            主场景：HUD、镜头、切换、存档、幽灵显示
    tests/run_tests.gd         18 项 headless 断言
    data/tracks/*.json         关卡数据
    screenshots/gameplay_1280.png  实机截图

