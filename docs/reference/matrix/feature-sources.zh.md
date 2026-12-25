# 功能面 —— 来源

> 来源与检测。状态：`full` / `partial` / `planned`。

## 功能面

| 项 | 状态 | 说明 |
|---|---|---|
| 文件来源 | full | `FileSource` |
| 环境变量 | full | `EnvSource`，前缀、分隔符 |
| 命令行 | full | `CliSource` |
| 内存来源 | full | `MemorySource` |
| 字符串来源 | full | `StringSource` |
| 字节来源 | full | `BytesSource` |
| 格式检测 | full | 后缀优先，再按内容 |
| 逐来源 origin | full | `origin_of` 指出来源 |
| 逐来源位置 | partial | 仅记录位置的格式 |
| 可重读 locator | full | 文件、远程参与轮询 |
| 远程来源 | partial | `RemoteSource` + 注入 `Fetcher` |
