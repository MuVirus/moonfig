# 错误参考

> **结论**：`ConfigError` 有九个变体。每条消息都写清键名；适用时还写清期望值和实际值。
> **权威边界**：规范——变体字段和 `Show` 文案以本文为准；枚举和实现以 `core/error.mbt` 为准。
> **不覆盖**：提取时怎么把标准库的 JSON 错误翻译过来见 [extract.md](../design/extract.zh.md#错误消息)；校验规则见 [validate.md](../design/validate.zh.md)。

`ConfigError` 是唯一跨库边界的错误类型。取值、提取、来源、格式和校验都抛它，调用方只捕一种类型。

`to_string()` / `Show` 是唯一支持的消息格式。上表是索引；下面每节给出具体字段、触发条件和消息示例。

消息里不含来源。要查错误背后的文件、环境变量或命令行参数，调 `origin_of_error(cfg, error)`；要查出错的值在那层文本里的位置，调 `position_of_error(cfg, error)`；见 [sources.zh.md](../design/sources.zh.md#展示与反推)。

| 变体 | 字段 | 何时抛出 |
|---|---|---|
| [`MissingKey`](#missingkey) | `path` | 没有任何来源提供这个路径 |
| [`TypeMismatch`](#typemismatch) | `path`、`expected`、`actual` | 值存在，但形状和请求的类型不一致 |
| [`ParseError`](#parseerror) | `message`、`position` | 格式无法解析字节，或字面量非法 |
| [`IoError`](#ioerror) | `message` | 外部数据读取失败 |
| [`MergeConflict`](#mergeconflict) | `path`、`left`、`right` | 声明的列表键两侧出现了非数组值 |
| [`InvalidValue`](#invalidvalue) | `path`、`expected`、`actual` | 校验规则失败 |
| [`UnknownKey`](#unknownkey) | `path` | 校验发现允许列表之外的键 |
| [`UnknownFormat`](#unknownformat) | `name`、`suffixes` | 格式发现既认不出后缀，也认不出内容 |
| [`Interpolation`](#interpolation) | `message` | `${...}` 引用无法解析、成环，或无法内嵌 |

## MissingKey

字段：`path`（点号键路径）。

没有任何来源提供这个路径。`get_*`、`FromConfig` 的 getter、校验规则和提取都会报它；它们都不补默认值，默认值是 `MemorySource` 的职责。

```text
missing key 'db.host': no source provides it
```

## TypeMismatch

字段：`path`、`expected`、`actual`。

路径存在，但值的形状和请求的类型不一致。`expected` 和 `actual` 是形状名：`Str`、`Int`、`Bool`、`Float`、`Bytes`、`Array` 或 `Table`。库不会把字符串转成数字，也不会反向转换。

```text
key 'db.port': expected Int, got Str
```

## ParseError

字段：`message`（已经格式化好的底层细节）、`position`（[`SourcePosition`](#sourceposition)，格式没给位置时是 `None`）。

格式无法解析字节、类型推断失败、整数超出范围，或命令行 / 环境变量的字面量非法。`catch` 直接读位置字段，不用解析消息。

**`Show` 有四种形态。** 位置渲染在 `parse error` 和消息之间；位置是 `None` 时什么都不插：

```text
parse error: integer 99999999999999999999 exceeds Int64 range
parse error at line 2: host is missing '=' or ':'
parse error at line 1, column 2: Invalid character 'o'
parse error at byte 15: unexpected end of data
```

**位置从哪来。** 只有格式解析器抛的错误带位置：JSON、INI、`.env`、YAML、XML 都报行号（解析器追踪得到时还给列号）；CBOR 的字节偏移等上游 `CborError` 带上位置后跟进。解析之后才发现的错误——整数超范围、字面量推断、提取——没有 span，位置是 `None`。行号列号从 1 起；CBOR 字节偏移落地后从 0 起。`SourcePosition` 对文本格式是 `Text(line, column?)`，对二进制格式是 `Bytes(offset)`。

来源可以在消息前加上正在读取的参数或文件；变体仍然是 `ParseError`。`FileSource` 用 `file '<路径>': `，位置字段原样透传。

```text
parse error at line 2: file 'config/app.ini': host is missing '=' or ':'
```

## SourcePosition

解析错误发生的位置。文本格式是 `Text(line, column?)`——`line` 从 1 起，解析器追踪得到列号时 `column` 从 1 起，错误是行粒度时是 `None`；二进制格式是 `Bytes(offset)`，从 0 起。JSON 的列号在这里归一成从 1 起（`@json` 报的是从 0 起）。

`Eq` 和 `Debug` 都派生了，测试里可以直接比较。位置从哪来、哪些格式有：见 [ParseError](#parseerror)。

## IoError

字段：`message`（路径和底层原因）。

外部数据读取失败：文件不存在、权限问题、环境变量读取失败。读到了但字节解析不了属于 `ParseError`，不是 `IoError`。`read error:` 前缀和带引号的路径是库加的；路径后面的原因来自平台的 IO 错误。

```text
read error: file 'config/app.json': No such file or directory
```

## MergeConflict

字段：`path`、`left`、`right`（两个类型名）。

用 `Config::with_strategy(path, Append | Union)` 声明了列表合并策略的键，两侧出现非数组值时抛出；任一侧是 `null` 时算缺席，另一侧保留。没声明策略的键仍然直接覆盖，不检测类型冲突。

```text
merge conflict at key 'db': Table vs Str
```

## InvalidValue

字段：`path`、`expected`（约束）、`actual`（规则提供的值或形状）。

校验规则失败。内置规则提供 `1..65535`、`1..64 characters`、`debug / info / warn / error`，类型不符时提供形状名。自定义规则自己决定 `actual`；密码类字段应返回长度或形状，不要返回原值。

```text
invalid value for key 'db.port': expected 1..65535, got 70000
invalid value for key 'db.user': expected 1..64 characters, got 0 characters
invalid value for key 'log.level': expected debug / info / warn / error, got verbose
```

## UnknownKey

字段：`path`（意外键的完整路径）。

校验发现一个不在 `Rule::allowed_keys` 列表里的键。检查按路径进行，不做全局扫描；嵌套表要逐层写规则。

```text
key 'db.extra' is not allowed
```

## UnknownFormat

字段：`name`（文件名或来源标签）、`suffixes`（候选格式声明的后缀）。

格式发现既没有认出后缀，也没有内容匹配候选。消息总会写出输入名并列出支持的后缀；发现过程不会猜一个解析器硬解。

```text
unknown format for config/notes.txt: suffix not recognized and content matches no candidate; supported suffixes: .json / .toml / .yaml / .yml
```

候选格式都没有声明后缀时，列表为空，消息在 `no candidate` 后结束。

## Interpolation

字段：`message`（哪个引用失败、为什么）。

`Config::expand` / `expand_with` 无法解析 `${...}` 引用：路径不存在、成环、`${env:NAME}` 没有值（或没给 resolver），或被引用的值无法内嵌进子串。消息写出引用名和持有它的键。

```text
interpolation error: unresolved reference 'db.host' in 'db.url'
interpolation error: interpolation cycle at 'a'
interpolation error: cannot embed Table from 'db' in a string
```

## 密钥模块

可选模块 `moonfig-secrets` 把失败映射为已有的 `ConfigError` 变体，不回显密钥、明文或令牌正文。

| 变体 | 消息 | 触发条件 |
|---|---|---|
| `ParseError` | `secret key must be 32 bytes` | `SecretKey::from_bytes` / 解码后的密钥不是 32 字节 |
| `ParseError` | `secret key is not valid base64` | `SecretKey::from_base64` / `from_env` 解码失败 |
| `IoError` | `secret key env '<name>' is not set` | `SecretKey::from_env` 找不到变量 |
| `IoError` | `secure random source is unavailable` | 随机密钥或 nonce 生成失败 |
| `IoError` | `secret encryption failed` | ChaCha20 初始化或变换失败 |
| `InvalidValue` | `invalid value for key '<path>': expected a valid encrypted secret, got <detail>` | 令牌 `malformed token`、解密/认证失败（`decryption failed`）或明文 `invalid plaintext` |

`<path>` 是点分键路径（顶层值记作 `<root>`）。密钥模块的错误不含明文、密文或密钥字节。
