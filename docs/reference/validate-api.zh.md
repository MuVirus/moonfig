# 校验与规格 API

> 校验规则、结构体 `Validate` trait、诊断和选项规格的查找表。取舍见
> [validate.md](../design/validate.zh.md) 和 [spec.md](../design/spec.zh.md)；签名以 `.mbti` 为准。

## Rule

| 项 | 形状 |
|---|---|
| 构造器 | `Rule::int_range(path, lo, hi)`、`Rule::string_len(path, lo, hi)`、`Rule::one_of(path, [..])`、`Rule::allowed_keys(path, [..])`、`Rule::custom(path, expected, check)` |
| 级别 | `.with_severity(Severity::Warning)` 把任意规则降级，判定不变 |
| 执行 | `Config::validate(rules)`（遇错即停）、`Config::validate_all(rules)`（`Array[ConfigError]`） |

## Validate（结构体）

| 项 | 形状 |
|---|---|
| Trait | `pub(open) trait Validate { fn validate(Self, prefix : KeyPath) -> Unit raise ConfigError }` |
| 辅助 | `check_int_range(path, value, lo, hi)`、`check_string_len(path, value, lo, hi)` |
| 入口 | `Config::get_struct_validated(path)` / `extract_validated_from(cfg, path)` 先提取再跑 trait |

## 级别与诊断

| 项 | 形状 |
|---|---|
| `Severity` | `Error`（默认）、`Warning` |
| `Config::diagnose(rules)` | 按规则表顺序返回 `Array[Diagnostic]`；警告只在这里出现 |
| `Diagnostic` | `severity()`、`error()` |

## OptionSpec 与 Spec

| 项 | 形状 |
|---|---|
| `OptionSpec` | `OptionSpec::int(path)` / `::str(path)` / `::array(path, kind)`；`with_int_range`、`with_one_of`、`with_default`、`with_help` |
| `Spec::new(options)` | 按路径去重，后者生效，位置按首次出现 |
| 派生 | `rules()`、`unknown_keys(severity)`、`diagnose(cfg)`、`defaults()`、`to_markdown()`、`options()` |
