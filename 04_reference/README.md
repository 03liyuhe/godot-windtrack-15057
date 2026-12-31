# 04_reference — 参考成品（完整可玩）

## 运行环境
- Godot 4.4.stable（官方 win64 / linux 均可），GDScript，2D。
- 无需联网、无第三方插件/素材；视口 1280×720。

## 游玩（有显示器的环境）

    godot --path 04_reference

操作：A/D 或 ←/→ 移动 · Space/W/↑ 跳（可二段）· Shift 冲刺 · S/↓ 滑铲 ·
R 重开 · P 暂停 · G 幽灵开关 · 1/2/3 换赛道。

## 自动验收（headless，无需显示器）

    godot --headless --path 04_reference --script res://tests/run_tests.gd

期望输出末尾：RESULT: 18 PASS / 0 FAIL

## 对照矩阵（tests/matrix/，实测输出原文）
| 提交 | 结果 | 退出码 |
|---|---|---|
| 04_reference | 18 PASS / 0 FAIL | 0 |
| 等价解 equiv_solution | 18 PASS / 0 FAIL | 0 |
| 03_starter | 5 PASS / 13 FAIL | 1 |
| 变异 mut_no_double_jump | 17 PASS / 1 FAIL | 1 |
| 变异 mut_short_dash_cooldown | 17 PASS / 1 FAIL | 1 |
| 变异 mut_no_coin_collection | 16 PASS / 2 FAIL | 1 |

## 结构
- scripts/runner_model.gd — 确定性运动内核（重力/跑/跳/二段跳/冲刺/滑铲/碰撞/金币/检查点/终点/状态机）
- scripts/track_library.gd — 读取校验 3 条赛道 JSON
- scripts/input_setup.gd — InputMap 动作注册
- scripts/ghost_recorder.gd — 0.1s 采样幽灵记录/回放
- scripts/game.gd — 主场景（HUD/镜头/切换/最佳成绩/幽灵/截图参数）
- tests/run_tests.gd — 18 项 headless 断言
- data/tracks/*.json — 关卡数据（与 02_assets 一致）
- screenshots/gameplay_1280.png — 实机截图（`-- --shot=<png>` 生成）

## 确定性基线
固定脚本输入（自动玩家：持续右移，落地且前方 16..46px 内无同高地面时起跳）跑 track_1：
完赛时间 7.8833 s，金币 14/14，deaths 0，无穿透；重复两次结果一致。

