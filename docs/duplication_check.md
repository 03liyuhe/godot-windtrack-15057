# 去重对比（duplication_check）

- 本单要求题型：B2 Godot · 跑酷竞速 · 专家。
- 本交付选题《风驰 WINDTRACK》为自拟：二维跑酷竞速（3 条日式风景赛道名：晨雾栈道/霓虹坡道/云顶风塔），
  核心是确定性 RunnerModel + 18 项 headless 断言 + 幽灵回放，主题词「WINDTRACK / 风驰 / 晨雾栈道」为本案独有。
- tools/check_unique.py 可复跑：读取 ClawHunt 公开任务标题（若联网可用），输出与本案主题词重叠为 0 的结论；
  离线时打印本地主题词清单并退出。

