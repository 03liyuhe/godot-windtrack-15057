# 风驰 WINDTRACK — B1 类「跑酷竞速 · Godot」专家题（订单 #15057）

一道完整的 Godot 4.4 游戏开发题：原始需求（3 轮演进）、起始工程/素材、可复现运行环境、参考成品、
可执行测试（18 项 headless 断言）、Agent 试玩方案（PLAYTEST.md）与 34 条是/否 rubric。

## 目录

| 目录 | 内容 |
|---|---|
| 01_request/ | README_zh.md（原始需求 · 3 轮演进 · US-01..US-14）、design_spec.md、acceptance.md |
| 02_assets/ | data/tracks/track_1..3.json（关卡数据）、ASSETS.md（素材与数据说明） |
| 03_starter/ | 起始 Godot 工程（骨架；tests 预期 FAIL 5 PASS / 13 FAIL） |
| 04_reference/ | 参考成品（完整可玩 Godot 工程）+ tests/run_tests.gd + screenshots/ + tests/matrix/ |
| 05_rubric/ | rubric.md（34 条：视觉 10 / 功能 14 / 定量 10）、PLAYTEST.md、traceability.md |
| 06_provenance/ | sources.md、LICENSES |
| docs/ | duplication_check.md（去重对比）|
| tools/ | check_unique.py |

## 快速验证（Godot 4.4.stable）

    # 参考成品：18 项断言
    godot --headless --path 04_reference --script res://tests/run_tests.gd
    # 期望：RESULT: 18 PASS / 0 FAIL

    # 起始工程：未完成必须 FAIL
    godot --headless --path 03_starter --script res://tests/run_tests.gd
    # 期望：RESULT: 5 PASS / 13 FAIL

    # 直接游玩（有显示器环境）
    godot --path 04_reference

## 对照矩阵（tests/matrix/）

| 提交 | 结果 | 退出码 |
|---|---|---|
| 04_reference/ | 18 PASS / 0 FAIL | 0 |
| 等价解 equiv_solution | 18 PASS / 0 FAIL | 0 |
| 03_starter/ | 5 PASS / 13 FAIL | 1 |
| 变异 mut_no_double_jump | 17 PASS / 1 FAIL | 1 |
| 变异 mut_short_dash_cooldown | 17 PASS / 1 FAIL | 1 |
| 变异 mut_no_coin_collection | 16 PASS / 2 FAIL | 1 |

来源与授权：全部自研（代码 MIT、素材与文档 CC-BY-4.0），Godot 引擎仅作运行环境（MIT，不再分发）。详见 06_provenance/。

