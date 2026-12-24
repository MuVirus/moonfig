# Quick config

一张 `Spec` 同时决定 CLI 形状、默认值和校验：`-p/--db.port`、`--debug`、`--tag` 数组，加上 `db.host` 的短/长选项，用一句 `@quick.build` 读进来。

运行：

```sh
moon run examples/quick_config
```

真实脚本里用 `@quick.load(spec)` 直接读进程 argv 并自动处理 `--help`（见 [quick-api](../../docs/reference/quick-api.md)）。

## 输出

<!-- example-output -->
```text
db.host = example
db.port = 6543
debug = true
tags = 2
```

`db.port` 走 `-p=6543`，`db.host` 走 `--db.host=example`，`debug` 是布尔开关，`tag` 收了两次成为数组。
