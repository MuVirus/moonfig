# 热更新

> 运行时重载功能面。状态：`full` / `partial` / `planned`。验收：
> [hot-reload](../../design/hot-reload.zh.md)。

## 轮询

- **轮询任何可重读来源**
  - 状态：full
  - `raw_locator().is_some()`
- **按字节检测变化**
  - 状态：full
  - 与上一个快照比较。
- **变化后重载**
  - 状态：full
  - 重新构建 + 合并（+ 校验）。
- **调用方驱动轮询**
  - 状态：full
  - `Watcher::poll`

## 来源与安全

- **失败保留旧快照**
  - 状态：full
  - 出错时 `current` 不变。
- **文件 + 远程来源**
  - 状态：full
  - 两者都有 locator。
- **原生 OS 文件事件**
  - 状态：planned
  - inotify / kqueue / ReadDirectoryChangesW。
- **异步 / watch 通知**
  - 状态：planned
  - 未实现。
- **线程安全快照交换**
  - 状态：planned
  - 未实现。
