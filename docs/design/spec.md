# Option spec

> **Conclusion**: a `Spec` is one table that describes every option — key path, expected kind, default, value domain, help text — and rules, unknown-key rules, the defaults layer and a Markdown table are all derived from it. Other layouts (CLI usage, help text) read the same table via `Spec::options`.
> **Authority**: Normative — what the spec derives, and what it deliberately skips, follow this document; signatures follow `.mbti`.
> **Out of scope**: severity and the diagnostic listing are in [validate.md](validate.md); a runnable example is in [examples/option_spec](../../examples/option_spec/README.md).

Past a handful of options, the same facts end up in four places: a rule table for validation, `allowed_keys` for unknown keys, a `MemorySource` of default values, and whatever prints the help. They drift — a new option lands in the rules but not in the help, or the documented default disagrees with the coded one. `Spec` collapses the four into one table.

## One table, five derivations

An `OptionSpec` states one option: the kind decides the constructor (`OptionSpec::int("db.port")`), and `with_*` attaches the rest. A `Spec` holds them in order:

```moonbit
let spec = Spec::new([
  OptionSpec::int("db.port")
    .with_int_range(1L, 65535L)
    .with_default(Value::int(5432L))
    .with_help("listen port"),
  OptionSpec::str("log.level").with_one_of(["debug", "info", "warn", "error"]),
  OptionSpec::array("tags", OptionKind::Str).with_help("extra labels"),
])
```

Everything else is computed from the table, nothing is stored twice:

- **Rules** — `spec.rules()` builds one rule per option, type check first, then domain. Messages are the rule messages byte for byte, because the checks are the rule checks.
- **Unknown keys** — `spec.unknown_keys(severity)` builds one rule per level the spec covers; the allowed set at each level is what the spec lists under it, and the root level automatically contains the intermediate table names. `Severity::Warning` is the common posture, `Severity::Error` makes them strict.
- **Diagnosis** — `spec.diagnose(cfg)` runs both: errors from the rules, warnings from unknown keys, one ordered list. This is the one-call startup check.
- **Defaults** — `spec.defaults()` folds every `with_default` into a value tree for `MemorySource::new(spec.defaults())`, the lowest-priority layer; later sources fill gaps without repeating a default. Defaults are validated like any other value, so a bad default fails at startup.
- **Docs** — `spec.to_markdown()` renders the table (key, type, default, description); `spec.options()` hands out the data for any other layout.

## What the spec does not do

- **Missing keys are not errors.** A spec rule on an absent path — or an explicit `null` — is skipped. Requiredness stays where "reading is not checking" put it: `get_int("db.host")` raises `MissingKey` when you actually read. Optional options belong in the table too, so unknown-key rules know them.
- **No struct mapping.** MoonBit has no reflection and moonfig no derive; the spec describes keys, not fields. Extraction stays `FromConfig` ([from_config.md](from_config.md)) — write the spec next to the `FromConfig` impl and let the shared key names keep each other honest.
- **No element-level domains.** A constraint lands on the option's value; array elements are kind-checked (`tags.1` in the message) but not range-checked. Put element constraints in `Validate` or a custom rule.
- **Duplicates resolve late.** The same path twice: the later `OptionSpec` wins, positioned at first appearance — the same convention as `with_strategy`.

`Float` is the one widening: an integer satisfies a `Float` option, matching `get_float`. Every other kind matches exactly.

Cost: a renamed key is a two-place edit — spec and getter — because the spec does not extract. The payoff is that rules, unknown keys, defaults and docs need zero edits. Where that trade is not worth it, write rules by hand ([validate.md](validate.md)).
