# 来源

> 来源与检测功能面。状态：`full` / `partial` / `planned`。验收：
> [source-api](../source-api.zh.md)。

## 来源

- **文件来源**
  - 状态：full
  - `FileSource`
- **环境变量**
  - 状态：full
  - `EnvSource`；前缀与可选分隔符。
- **命令行**
  - 状态：full
  - `CliSource`
- **内存来源**
  - 状态：full
  - `MemorySource`
- **字符串来源**
  - 状态：full
  - `StringSource`
- **字节来源**
  - 状态：full
  - `BytesSource`

## 检测与追踪

- **格式检测**
  - 状态：full
  - 后缀优先，其次看内容。
- **逐来源追踪**
  - 状态：full
  - `origin_of` 报出来源。
- **逐来源位置**
  - 状态：partial
  - 只有记录位置的格式才有。
- **可重读 locator**
  - 状态：full
  - 文件与远程来源参与轮询。
- **远程来源**
  - 状态：partial
  - `RemoteSource` + 注入的 `Fetcher`。
