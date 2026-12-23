# 位置表：每个值在原文里的哪里

> **结论**：每一层都能回答「这个路径的值在原文的哪里」。位置表挂在层的
> `OriginSite` 上，格式在解析时填表，`position_of_error(cfg, error)` /
> `Config::position_of(path)` 沿 `origin_of_error` 同一套路径表查询。
> **权威边界**：规范——查询 API、键的形态和各格式覆盖以本文为准；签名以
> `.mbti` 为准。
> **不覆盖**：解析错误的位置随 `ConfigError::ParseError` 自带，见
> [errors.zh.md](../reference/errors.zh.md#parseerror)；决策记录见
> [#22](../decisions/errors-positions.zh.md#22-位置表挂在-site-上格式能填多少填多少)。

## 表为什么挂在 site 上

- 合并后赢家的 origin 就是活下来的 site——通过 site 查表自动回答「赢的那层」，
  合并逻辑完全不用碰表。
- 沿用现成先例：环境变量、命令行的 site 本来就持有按 `KeyPath::to_string()`
  索引的「路径 → 变量名」表（见 [sources.zh.md](sources.zh.md#来源追踪)）。
- `Layer` 是过渡对象——`Config::merged()` 消费掉它的值就丢。site 是唯一能
  活进构建好的 `Config` 的按层对象，而 `LiveConfig::rebuild` 会重跑每个
  `collect()`，重载时位置表自动重建。

查询复用 origin 链路而不是另起一套：`Config::position_of(path)` 先经
`origin_at(path)` 找到所属层，再问那层的 site。`position_of_error(cfg, error)`
用和 `origin_of_error` 相同的变体表取路径——`TypeMismatch`、`InvalidValue`、
`UnknownKey`、`MergeConflict` 去查；`MissingKey`、`IoError`、`UnknownFormat`
给 `None`；`ParseError` 在这里也给 `None`，因为它的位置本来就在错误字段里。
手上有 `Origin` 时用 `Origin::position()`。

## 位置怎么产出来

`Format` 加了两个带默认实现的方法，镜像 `decode` / `decode_path`：
`positions(bytes)` 和 `positions_path(path, bytes)` 返回
`Map[String, SourcePosition]`，给不了的格式返回空表。来源在 `collect()` 里
和 `decode` 并排调一次，把表交给自己的 site；文件来源每次 collect 现建一个
site（和环境变量、命令行的 site 一个做法），不在自己身上改状态。探测器选出
候选后委托。因为 `decode` 已把同一份字节解析过一遍，实现 positions 的格式会
解析两次——在启动和重载的量级下可接受，这是不改 `decode` 签名的代价。

## 键的形态

键是 `KeyPath::to_string()`——点号拼接，数组元素用数字段（`servers.0.host`），
和 `Getter::list` 在错误里合成路径（`tags.0`）的口径一致。`Value::get_at`
穿不了数组不影响查表——查表是纯字符串匹配，元素位置照样可达。原始键里带
`.` 的，点留在段内、点号形态有歧义——和环境变量名同样的既有限制。

## 覆盖范围

| 格式 | 位置 | 说明 |
|---|---|---|
| JSON | 行 + 列 | 对（已验证合法的）文本旁路扫描一遍，标准库的 `Json` 树不带位置；键的转义解码成和树一致的键，重复键后写者赢 |
| INI / `.env` | 仅行号 | 解析器是行粒度，不编造列号 |
| XML | 行 + 列 | 上游 span：元素记在标签起点，标量记在第一个非空白字符，属性记在值的起点；重复的兄弟元素用下标段 |
| TOML / YAML / CBOR | 无 | 上游不暴露逐节点位置，暴露之前保持为空 |
| env / cli / memory | 无 | 没有文本，没有位置 |

## 边界

- 位置只存在于「格式的解析器看到文本」的地方。解析之后才发现的错误——整数
  超范围、字面量推断——自己没有 span；错误不带路径（`ParseError`）时查询给
  `None`。
- 合并只保留赢层的位置；输层的覆盖键随之消失，和 origin 一个口径。
- 查询要求路径能解析：路径穿过标量给 `None`，和 `origin_of_error` 同一
  边界。
- `Show` 文本不变——位置是查询，不是取值错误上的字段（见决策
  [#19](../decisions/errors-positions.zh.md#19-错误的来源是查询不进错误变体)）。
