# 运行时（热更新）API

> 让配置在文件变化后保持可用的查找表。取舍见 [hot-reload.md](../design/hot-reload.zh.md)；
> 签名以 `.mbti` 为准。完整代码见 [`examples/hot_reload`](../../examples/hot_reload/README.md)。

## build_live 与 LiveConfig

| 项 | 形状 |
|---|---|
| `Config::build_live()` | 保留来源清单和规则，返回 `LiveConfig` |
| `LiveConfig::current()` | 当前完整快照 |
| `LiveConfig::reload(rules?)` | 重读、重新合并、可选校验；只有成功才替换快照 |

## watch 与 Watcher

| 项 | 形状 |
|---|---|
| `watch(live, on_change, on_error, interval)` | 注册回调，返回 `Watcher`；`interval` 只是建议值 |
| `Watcher::poll()` | `Bool`——检测到变化并尝试重载时为 `true` |
| `Watcher::stop()` | 停止检测和回调 |
| 边界 | 轮询任何带可重读 `Locator` 的来源（文件、远程）；环境变量 / 命令行 / 内存没有 locator |
