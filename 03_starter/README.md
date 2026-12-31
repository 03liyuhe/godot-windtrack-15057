# 03_starter — 起始工程（未完成的骨架）

用 Godot 4.4.stable 打开本目录即可运行（能看到 3 条赛道的地形、玩家方块与 HUD），
但核心机制全部是 TODO：

- scripts/runner_model.gd：setup / step / respawn / body_height / coins_taken 均为空壳。
- 其余文件（game.gd、track_library.gd、input_setup.gd、ghost_recorder.gd、data/tracks/*.json、tests/run_tests.gd）与参考成品一致。

验收：在此目录跑

    godot --headless --path 03_starter --script res://tests/run_tests.gd

期望 **FAIL**（实测 RESULT: 5 PASS / 13 FAIL，退出码 1）。

待实现清单即 01_request/README_zh.md 的 US-01..US-14。

