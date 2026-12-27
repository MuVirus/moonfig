# 运行时能力

> 运行时、质量与平台相关的永久对齐视图。状态：`full` / `partial` / `planned`。
> 当前状态视图另见 [capabilities.md](capabilities.zh.md)。

## 重载与并发

- **热更新轮询**
  - 状态：partial
  - 通行做法：轮询可重读来源；成功才换快照
  - 目标：补原生文件事件
  - 验收：[roadmap](../plan/roadmap.zh.md#热更新轮询)
- **原生文件事件**
  - 状态：planned
  - 通行做法：inotify / kqueue / ReadDirectoryChangesW
  - 目标：事件驱动重载
  - 验收：[roadmap](../plan/roadmap.zh.md#热更新轮询)
- **异步 / 并发读取**
  - 状态：planned
  - 通行做法：异步运行时或线程安全快照
  - 目标：文档化的并发模型
  - 验收：[roadmap](../plan/roadmap.zh.md#后续方向)
- **线程安全快照交换**
  - 状态：planned
  - 通行做法：原子指针 / 读写锁
  - 目标：安全的多线程读取
  - 验收：[roadmap](../plan/roadmap.zh.md#后续方向)

## 数据处理

- **加密 / 密钥**
  - 状态：full
  - 通行做法：加密值、密钥服务
  - 目标：保持
  - 验收：[secrets-api](secrets-api.zh.md)
- **预处理**
  - 状态：planned
  - 通行做法：解析前加工文本
  - 目标：预处理层
  - 验收：[roadmap](../plan/roadmap.zh.md#后续方向)

## 诊断与质量

- **错误诊断 + 位置**
  - 状态：full
  - 通行做法：带键与位置的结构化错误
  - 目标：保持
  - 验收：[capabilities](capabilities.zh.md)
- **可观测性（diagnose / snapshot / 打印）**
  - 状态：partial
  - 通行做法：诊断、快照、打印配置
  - 目标：一个 print-config 入口
  - 验收：[capabilities](capabilities.zh.md)
- **嵌入式 / 跨 target**
  - 状态：full
  - 通行做法：平台无关的 core，全 target 可用
  - 目标：保持
  - 验收：[capabilities](capabilities.zh.md)
- **文档 / 示例 / 基准**
  - 状态：full
  - 通行做法：指南、参考、可运行示例、基准
  - 目标：保持
  - 验收：[capabilities](capabilities.zh.md)
- **覆盖率 / 质量门槛**
  - 状态：full
  - 通行做法：CI 覆盖率下限
  - 目标：保持
  - 验收：[scripts/check-coverage](../../scripts/check-coverage.mbtx)
- **脚本 / quick API**
  - 状态：full
  - 通行做法：脚本一键配置
  - 目标：保持
  - 验收：[quick-api](quick-api.zh.md)
