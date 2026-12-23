# Validation and spec API

> Lookup for validation rules, the struct `Validate` trait, diagnostics and the
> option spec. Rationale is in [validate.md](../design/validate.md) and
> [spec.md](../design/spec.md); signatures follow `.mbti`.

## Rule

| Item | Shape |
|---|---|
| Constructors | `Rule::int_range(path, lo, hi)`, `Rule::string_len(path, lo, hi)`, `Rule::one_of(path, [..])`, `Rule::allowed_keys(path, [..])`, `Rule::custom(path, expected, check)` |
| Severity | `.with_severity(Severity::Warning)` demotes any rule without changing its check |
| Execution | `Config::validate(rules)` (first error), `Config::validate_all(rules)` (`Array[ConfigError]`) |

## Validate (struct)

| Item | Shape |
|---|---|
| Trait | `pub(open) trait Validate { fn validate(Self, prefix : KeyPath) -> Unit raise ConfigError }` |
| Helpers | `check_int_range(path, value, lo, hi)`, `check_string_len(path, value, lo, hi)` |
| Entry | `Config::get_struct_validated(path)` / `extract_validated_from(cfg, path)` run extraction then the trait |

## Severity and diagnostics

| Item | Shape |
|---|---|
| `Severity` | `Error` (default), `Warning` |
| `Config::diagnose(rules)` | `Array[Diagnostic]` in rule-table order; the only place warnings surface |
| `Diagnostic` | `severity()`, `error()` |

## OptionSpec and Spec

| Item | Shape |
|---|---|
| `OptionSpec` | `OptionSpec::int(path)` / `::str(path)` / `::array(path, kind)`; `with_int_range`, `with_one_of`, `with_default`, `with_help` |
| `Spec::new(options)` | dedupes by path, later wins, positioned at first appearance |
| Derived | `rules()`, `unknown_keys(severity)`, `diagnose(cfg)`, `defaults()`, `to_markdown()`, `options()` |
