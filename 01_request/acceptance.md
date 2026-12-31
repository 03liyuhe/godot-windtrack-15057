# 验收标准对照（本单 5 条，逐字引用）

1. 「一道完整的「跑酷竞速·Godot」题：原始需求、起始工程/素材、运行环境、参考成品齐全。」
   → 01_request/（原始需求 + design_spec + acceptance）、02_assets/（三关 JSON）、03_starter/（起始工程）、04_reference/（参考成品 + 运行环境 README）。

2. 「参考工程能在所述环境运行，游戏可玩、任务可验收。」
   → Godot 4.4.stable 实测：主场景 headless 启动 rc=0（无脚本错误）；`godot --path 04_reference` 可玩；
   `godot --headless --path 04_reference --script res://tests/run_tests.gd` → RESULT: 18 PASS / 0 FAIL；
   实机截图 04_reference/screenshots/gameplay_1280.png。

3. 「至少一种验收材料（可执行测试或 Agent 试玩含 rubric），两种更佳。」
   → 两种都给：04_reference/tests/run_tests.gd（18 项可执行断言）＋ 05_rubric/PLAYTEST.md（操作说明/目标/10 条评分 rubric）
   ＋ 05_rubric/rubric.md（34 条是/否）。

4. 「每项验收对应原始需求，有明确达标条件。」
   → 05_rubric/traceability.md：US-01..US-14 ↔ 18 项测试 ↔ 34 条 rubric 双向映射。

5. 「附工程与素材来源及授权说明。」
   → 06_provenance/sources.md + LICENSES：全部自研，代码 MIT、素材/文档 CC-BY-4.0，可用于 AI 训练评测并允许改写。

附：测试矩阵（04_reference/tests/matrix/）：参考解 18/0；等价解 18/0；starter 5/13（FAIL）；
3 个单点变异分别 17/1、17/1、16/2（均 FAIL，证明测试不放水）。

