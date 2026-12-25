# 能力对齐矩阵 —— 运行时

> 运行时、质量与平台相关的永久对齐矩阵。状态：`full` / `partial` / `planned`。
> 当前状态视图另见 [capabilities.md](capabilities.zh.md)。

## 矩阵

| 能力 | 现状 | 通行做法 | 目标 | 验收 |
|---|---|---|---|---|
| 热更新轮询 | partial | 轮询可重读来源；成功才换快照 | 补原生文件事件 | [roadmap](../plan/roadmap.zh.md#热更新轮询) |
| 原生文件事件 | planned | inotify / kqueue / ReadDirectoryChangesW | 事件驱动重载 | [roadmap](../plan/roadmap.zh.md#热更新轮询) |
| 异步 / 并发读取 | planned | 异步运行时或线程安全快照 | 文档化的并发模型 | [roadmap](../plan/roadmap.zh.md#后续方向) |
| 线程安全快照交换 | planned | 原子指针 / 读写锁 | 安全的多线程读取 | [roadmap](../plan/roadmap.zh.md#后续方向) |
| 加密 / 密钥 | planned | 加密值、密钥服务 | 加密存储 | [roadmap](../plan/roadmap.zh.md#后续方向) |
| 预处理 | planned | 解析前加工文本 | 预处理层 | [roadmap](../plan/roadmap.zh.md#后续方向) |
| 错误诊断 + 位置 | full | 带键与位置的结构化错误 | 保持 | [capabilities](capabilities.zh.md) |
| 可观测性（diagnose / snapshot / 打印） | partial | 诊断、快照、打印配置 | 一个 print-config 入口 | [capabilities](capabilities.zh.md) |
| 嵌入式 / 跨 target | full | 平台无关的 core，全 target 可用 | 保持 | [capabilities](capabilities.zh.md) |
| 文档 / 示例 / 基准 | full | 指南、参考、可运行示例、基准 | 保持 | [capabilities](capabilities.zh.md) |
| 覆盖率 / 质量门槛 | full | CI 覆盖率下限 | 保持 | [scripts/check-coverage](../../scripts/check-coverage.mbtx) |
| 脚本 / quick API | full | 脚本一键配置 | 保持 | [quick-api](quick-api.zh.md) |
