# 功能面 —— 热更新

> 运行时重载功能面。状态：`full` / `partial` / `planned`。

## 功能面

| 项 | 状态 | 说明 |
|---|---|---|
| 轮询任何可重读来源 | full | `raw_locator().is_some()` |
| 按字节检测变化 | full | 与上次快照比对 |
| 变化即重载 | full | 重建 + 合并（+ 校验） |
| 失败保留旧值 | full | 出错时 `current` 不变 |
| 调用方驱动轮询 | full | `Watcher::poll` |
| 文件 + 远程来源 | full | 两者都有 locator |
| 原生 OS 文件事件 | planned | inotify / kqueue / ReadDirectoryChangesW |
| 异步 / watch 通知 | planned | — |
| 线程安全快照交换 | planned | — |
