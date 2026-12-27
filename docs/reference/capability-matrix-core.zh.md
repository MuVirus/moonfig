# 核心能力

> 核心数据模型与读取路径的永久对齐视图：我们现状、通行做法（匿名，不点名）、
> 目标与验收。状态：`full` / `partial` / `planned`。当前状态视图另见
> [capabilities.md](capabilities.zh.md)。

## 数据与读取路径

- **跨格式单一值模型**
  - 状态：full
  - 通行做法：每种格式归一成一棵值树
  - 目标：保持
  - 验收：[capabilities](capabilities.zh.md)
- **多来源分层合并**
  - 状态：full
  - 通行做法：后加来源覆盖；按键合并
  - 目标：保持
  - 验收：[capabilities](capabilities.zh.md)
- **合并策略**
  - 状态：full
  - 通行做法：按键 replace / append / union
  - 目标：保持
  - 验收：[capabilities](capabilities.zh.md)
- **来源追踪 + 位置**
  - 状态：full
  - 通行做法：来源证据与逐节点位置
  - 目标：保持
  - 验收：[capabilities](capabilities.zh.md)
- **值插值**
  - 状态：full
  - 通行做法：`${path}` / `${env:VAR}` 展开
  - 目标：保持
  - 验收：[capabilities](capabilities.zh.md)

## 提取与校验

- **类型化结构体提取**
  - 状态：full
  - 通行做法：手写读取器 + derive 适配器
  - 目标：保持
  - 验收：[capabilities](capabilities.zh.md)
- **校验 + 级别 + 诊断**
  - 状态：full
  - 通行做法：规则表、级别、诊断列表
  - 目标：保持
  - 验收：[capabilities](capabilities.zh.md)
- **选项规格 → 规则 / 默认 / 文档**
  - 状态：full
  - 通行做法：一张 schema 驱动校验、默认与文档
  - 目标：保持
  - 验收：[capabilities](capabilities.zh.md)

## 组合与写回

- **Profiles / 组合**
  - 状态：partial
  - 通行做法：命名环境覆盖；include
  - 目标：来自文件的 profile；递归 include
  - 验收：[roadmap](../plan/roadmap.zh.md#后续方向)
- **从文件 include**
  - 状态：full
  - 通行做法：include 列表作为主文件之下的一层
  - 目标：保持
  - 验收：[capabilities](capabilities.zh.md)
- **写回（JSON / TOML / YAML）**
  - 状态：partial
  - 通行做法：把值树序列化回文本
  - 目标：往返保留 `Bytes` 类型
  - 验收：[roadmap](../plan/roadmap.zh.md#后续方向)
