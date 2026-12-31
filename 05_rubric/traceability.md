# 可追溯矩阵：需求（US）↔ 测试（tests）↔ rubric（V/F/Q）

| US | 需求摘要 | tests（run_tests.gd） | rubric |
|---|---|---|---|
| US-01 | 右移加速到 300，松手减速 | 06_no_penetration（脚本跑）、10_state_machine | V08, F01, F02 |
| US-02 | 地面起跳 -540 | 03_jump_height_formula | F03, Q01 |
| US-03 | 平台碰撞不穿模、掉出重生 | 06_no_penetration | V03, F09, F12, Q08 |
| US-04 | 到 goal_x 完赛并显示用时 | 11_deterministic_run, 17_goal_finish | V05, V10, F13, Q06 |
| US-05 | 三条赛道 1/2/3 切换 | 01_tracks_load | V03, F14, Q09 |
| US-06 | 二段跳一次，落地重置 | 04_double_jump_once | F04, F05, Q02 |
| US-07 | 冲刺 0.18s、冷却 1.2s | 05_dash_cooldown | F06, F07, Q03 |
| US-08 | 滑铲 0.45s、高度 24 | 13_slide_height | V02, F08, Q05 |
| US-09 | 金币收集计数 | 09_coin_count, 18_autopilot_coins | V04, F10, Q07 |
| US-10 | 检查点更新复活点 | 07_checkpoint_respawn | F11 |
| US-11 | 最佳成绩本地保存 | 08_timer_accumulates, 15_best_time_persist | V06, Q04 |
| US-12 | 幽灵 0.1s 采样与回放 | 14_ghost_replay | V09 |
| US-13 | 暂停冻结 / 重开 | 12_pause_stops_timer | F14 |
| US-14 | InputMap 动作注册 | 16_input_actions | F01..F03, F14 |

18 项测试：01 tracks_load / 02 initial_landing / 03 jump_height_formula / 04 double_jump_once /
05 dash_cooldown / 06 no_penetration / 07 checkpoint_respawn / 08 timer_accumulates / 09 coin_count /
10 state_machine / 11 deterministic_run / 12 pause_stops_timer / 13 slide_height / 14 ghost_replay /
15 best_time_persist / 16 input_actions / 17 goal_finish / 18 autopilot_coins。

