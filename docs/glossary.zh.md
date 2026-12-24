# 术语表

> `docs/` 里各处用到术语的一句话定义。术语链到拥有它的页面；本页不重复行为或签名。

## 术语

| 术语 | 含义 |
|---|---|
| **Source** | 配置从哪里读（内存、文件、环境变量、命令行）。产出一层 `Layer`。 |
| **Format** | 一段文本或字节怎么解析成 `Value`（JSON、INI、`.env`、TOML、YAML、XML、CBOR）。 |
| **Value** | 所有格式和来源最终产出的同一棵内存树。 |
| **ValueKind** | `Value` 能装的八种形状：Null、Bool、Int、Float、Str、Bytes、Array、Table。 |
| **Layer** | 一个来源的贡献：一个 `Value` 加上它的 `OriginSite`。 |
| **OriginSite** | 来源自己的对象，回答「这个值从哪来」「在文本哪里」。 |
| **Locator** | 来源返回的可重读句柄，热更新用它重读同一份字节。 |
| **SourceKind** | 来源的档位：Memory、File、Env、Cli、Custom。 |
| **MergeRule** | 整份配置的来源排序：LastWins、FirstWins、ByKind、Custom。 |
| **MergeStrategy** | 按键的列表合并：Replace、Append、Union。 |
| **KeyPath** | 结构化的键路径（`["db", "port"]`）；点号串在 API 边界解析成它。 |
| **Origin** | site 加路径；来源查询返回它。 |
| **Entry** | `Config::snapshot()` 的一行：路径、值、来源。 |
| **FromConfig** | 把子树读进结构体的默认方式；`Getter` 直接读 `Value`。 |
| **Getter** | `FromConfig` 内部用的字段读取器；严格，带默认值和可选。 |
| **Validate** | 结构体在提取后检查自身字段实现的 trait。 |
| **Rule** | 以数据形式挂在某个键上的校验约束（范围、长度、取值集合、允许键、自定义）。 |
| **OptionSpec / Spec** | 一张声明式选项表，派生规则、未知键检查、默认值和文档。 |
| **Diagnostic** | 错误加级别；只由 `diagnose` 产出。 |
| **LiveConfig** | 按需重读、重新合并的配置，失败时保留旧快照。 |
| **Watcher** | 驱动 `LiveConfig` 重载的轮询句柄。 |
| **SourcePosition** | 格式记录的结构化位置（文本行列或字节偏移）。 |
| **ConfigError** | 唯一跨库边界的错误类型；消息见 [errors.md](reference/errors.zh.md)。 |
| **Interpolation（插值）** | 解析字符串里的 `${path}` / `${env:VAR}` 引用（`Config::expand`）。 |
| **Profile（环境档）** | `profiles.<name>` 下的命名覆盖层，由 `with_profile` 盖到根上。 |
| **Write-back（写回）** | 把 `Value` 渲染回文本（目前是 JSON，`Value::to_json_text`）。 |
| **Quick API** | `@quick.load(spec)`：一次解析 argv、补默认值、校验，并由 `Spec` 生成 `--help`。 |
