# 能力对齐矩阵 —— 核心

> 核心数据模型与读取路径的永久对齐矩阵：我们现状、通行做法（匿名，不点名）、
> 目标、验收来源。状态：`full` / `partial` / `planned`。当前状态视图另见
> [capabilities.md](capabilities.zh.md)。

## 矩阵

| 能力 | 现状 | 通行做法 | 目标 | 验收 |
|---|---|---|---|---|
| 跨格式单一值模型 | full | 每种格式归一成一棵值树 | 保持 | [capabilities](capabilities.zh.md) |
| 多来源分层合并 | full | 后加来源覆盖；按键合并 | 保持 | [capabilities](capabilities.zh.md) |
| 合并策略 | full | 按键 replace / append / union | 保持 | [capabilities](capabilities.zh.md) |
| 类型化结构体提取 | full | 手写读取器 + derive 适配器 | 保持 | [capabilities](capabilities.zh.md) |
| 校验 + 级别 + 诊断 | full | 规则表、级别、诊断列表 | 保持 | [capabilities](capabilities.zh.md) |
| 选项规格 → 规则 / 默认 / 文档 | full | 一张 schema 驱动校验、默认与文档 | 保持 | [capabilities](capabilities.zh.md) |
| 来源追踪 + 位置 | full | 来源证据与逐节点位置 | 保持 | [capabilities](capabilities.zh.md) |
| 值插值 | full | `${path}` / `${env:VAR}` 展开 | 保持 | [capabilities](capabilities.zh.md) |
| Profiles / 组合 | partial | 命名环境覆盖；include | 来自文件的 profile；递归 include | [roadmap](../plan/roadmap.zh.md#后续方向) |
| 从文件 include | full | include 列表作为主文件之下的一层 | 保持 | [capabilities](capabilities.zh.md) |
| 写回（JSON / TOML / YAML） | partial | 把值树序列化回文本 | 往返保留 `Bytes` 类型 | [roadmap](../plan/roadmap.zh.md#后续方向) |
