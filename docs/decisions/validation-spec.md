# Validation and option-spec decisions

## 9. Validation

Status: active | Affects: design/validate.md

> **Details settled during the 2026-10 implementation**
>
> - Two paths: a `Rule` table for keys, a `Validate` trait for structs. Both
>   share `ConfigError` and `check_int_range` / `check_string_len`, instead of
>   each writing its own set.
> - `validate` stops at the first error, consistent with `get_*`; `validate_all`
>   returns `Array[ConfigError]` in the same order as the rule table.
> - Required fields get no separate rule: any rule that cannot get a path reports
>   `MissingKey`, and `get_*` / `extract_from` report it as well.
> - Unknown keys can only be checked by key. `derive(FromJson)` ignores fields the
>   struct does not have and offers no hook, because the struct does not know what
>   is extra outside; `Rule::allowed_keys` checks only when written, so the switch
>   defaults to off. Recursive strict schemas are out of scope for now.
> - New `InvalidValue(path, expected constraint, actual)` and `UnknownKey(path)`.
>   `actual` is supplied by the rule: a type mismatch writes the shape name, a
>   length mismatch writes the length, and custom rules decide for themselves.
>   Rules are responsible for redacting password-like fields; error types do not
>   print the original value.
> - No range variants are added to `get_*`, and no automatic validation via
>   `derive(FromJson)`: the former bloats the API, the latter cannot get field
>   names, constraints and unknown keys. Validation is an explicit step, and the
>   caller decides when to run it and what to do on failure.
> - `Rule` internally stores `(KeyPath, Value) -> ConfigError?`: composite rules
>   (`allowed_keys`) need to append another segment below the path, and returning
>   only a string would not locate the specific key. `Rule::custom` still only
>   lets users return `String?`.

## 23. Severity is a rule dimension; the full listing is a query

Status: active | Affects: design/validate.md, plan/roadmap.md

> **2026-11: The MoonFMI integration needed unknown keys to warn instead of
> fail, and a general notion of "report it, but keep going". Error text is the
> wrong place: per #19 the library returns data, not a sentence, and putting
> severity on the error would fork `ConfigError` into error/warning copies of
> every variant.**
>
> - Severity lives on the `Rule`: `Rule::with_severity(Warning)` demotes any
>   rule without touching its check. The check still produces the same
>   `ConfigError`; `Diagnostic` pairs it with the level at the listing
>   boundary, not inside the error.
> - `validate` / `validate_all` keep their meaning by staying error-only: a
>   warning is by definition not something that fails them, and hot reload —
>   which validates through `validate` — is not blocked by one either.
>   `Config::diagnose` is the only place warnings surface, in rule-table
>   order.
> - No new variant and no message change, so errors.md is untouched. A
>   downstream maps exit codes off `Diagnostic::severity`, never off message
>   text.
>
> Cost: two listing entry points to explain (`validate_all` vs `diagnose`);
> a caller that wants every failure switches APIs instead of filtering one
> list.

## 24. The option spec is the single source of truth for keys

Status: active | Affects: design/spec.md, design/validate.md, plan/roadmap.md

> **2026-11: The MoonFMI integration kept a hand-rolled option table to drive
> help text, unknown-key warnings and defaults, and moonfig had no answer —
> rules, `allowed_keys` and defaults were three hand-maintained lists that
> drift apart. The G-06 ask: one declarative table that drives validation and
> documentation.**
>
> - `OptionSpec` states one option (path, kind, default, domain, help);
>   `Spec::new` dedupes by path, later wins, positioned at first appearance —
>   the same convention as `with_strategy`. Domains reuse the rule
>   constructors' checks, so messages stay byte-identical and errors.md gains
>   no entries.
> - Derived, not stored: `rules()`, `unknown_keys(severity)`, `diagnose(cfg)`,
>   `defaults()` and `to_markdown()` are all computed from the table. Unknown
>   keys derive per level from the paths themselves; the root level's allowed
>   set automatically contains the intermediate table names.
> - Missing paths and explicit `null` skip, on purpose: requiredness belongs
>   to extraction (`MissingKey` at `get_*` time, per "reading is not
>   checking"), and optional sections must not fail unknown-key rules. With
>   the defaults layer attached, defaults themselves get validated.
> - No struct mapping, no derive: MoonBit has no reflection, and the spec
>   describes keys, not fields. `Float` accepts integers, matching
>   `get_float`'s widening — the one divergence from strict kind matching.
>
> Cost: a renamed key is a two-place edit (spec and getter) instead of one;
> the spec does not extract, so it cannot make the getter honest by itself.
> Element-level domains are not expressible — constrain via `Validate` or a
> custom rule.
