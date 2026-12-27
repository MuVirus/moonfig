# 值插值

> 值插值功能面（`Config::expand`）。状态：`full` / `partial` / `planned`。
> 验收：[core-api](../core-api.zh.md#插值)。

## 引用

- **`${path}` 引用**
  - 状态：full
  - 对合并后的配置解析。
- **经 resolver 的 `${env:VAR}`**
  - 状态：full
  - core 不依赖环境变量。
- **`${env:VAR:-default}`**
  - 状态：full
  - 未设置或没 resolver 时用默认值。

## 展开规则

- **整串类型保留**
  - 状态：full
  - `${n}` 保留 Int / Bool。
- **子串拼接**
  - 状态：full
  - `"a-${x}-b"` → 字符串。
- **成环检测**
  - 状态：full
  - 抛 `Interpolation`。
- **缺失引用**
  - 状态：full
  - 抛 `Interpolation`。
- **内嵌表 / 数组**
  - 状态：full
  - 子串里拒绝。
