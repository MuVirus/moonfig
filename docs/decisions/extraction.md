# Struct extraction decisions

## 4. Boundaries of JSON numbers

Status: active | Affects: design/extract.md

| Measured | Result | Impact |
|---|---|---|
| `@json.parse("9007199254740993")` | `Number(9007199254740992, repr=Some(9007199254740993))` | outside the exact integer range, `repr` keeps the original text, and large integers are restored from it |
| `@json.parse("30")` / `@json.parse("1.5")` (default) | `repr` is `None` for both | by default the original text is not kept, so integer and float cannot be told apart by spelling |
| `@json.parse("1.0", preserve_number_repr=true)` | `Number(1.0, repr=Some("1.0"))` | with the option on, every number has its original text, so routing by spelling works |
| `@json.from_json(@json.parse("\"1.5\""))` to `Double` | fails with `Double::from_json: expected number` | the Json layer cannot convert strings to numbers automatically |
| `@json.from_json(@json.parse("\"true\""))` to `Bool` | fails with `Bool::from_json: expected boolean` | same as above |
| `@json.from_json(@json.parse("5432.7"))` to `Int` | the standard library succeeds, yielding `5432` | **the standard library truncates silently**; `extract` uses a `"NaN"` probe to turn this into `TypeMismatch` |

> **Correction 2026-10: use `preserve_number_repr=true` to keep the spelling of
> every number**
>
> The core library used to fill `repr` only when a value went beyond `Double`'s
> exact range, so numbers such as `1.0` and `1e2` — integer in value, float in
> spelling — had no original text and could only be inferred back as `Int` from
> the value. `@json.parse` now supports `preserve_number_repr=true`, and
> `JsonFormat::decode` turns it on directly, so the original text of every number
> is in `repr`:
>
> - `repr` has integer shape (no decimal point, no `e` / `E`) → parse exactly as `Int64`
> - any other shape → `Float`, including `1.0`, `1e2`, `-0.0`
> - `repr` missing (only possible for a hand-built `Json`) → treat as `Float`
>
> This way float sources no longer leak into `Int` / `Int64Text` fields, at the
> cost of storing the original text of every number while parsing. `5432` is
> still `Int`, and `get_int` is unaffected.

## 11. Hand-written `FromConfig` instead of derive labels

Status: partially superseded (#13 changes the default extraction order) | Affects: design/from_config.md, design/extract.md, guides/choose-extraction.md

> **Finalized 2026-11: the second struct extraction path is a hand-written trait
> + `Getter`; neither derive nor external generation.**
>
> - derive(FromJson) has no field-level customization: key names are locked to
>   field names, there are no defaults, and 64-bit values must be wrapped in
>   `Int64Text`. MoonBit supports neither custom derive nor macros (`#derive` is
>   limited to built-in traits; user attributes `#tool.attr(...)` are ignored by
>   the compiler and only feed external code generators that parse the source),
>   and the built-in derive's `fields(x(rename="..."))` is officially marked
>   unstable and has no default values — none of these is a foundation to rely
>   on.
> - So it adopts the `Validate` pattern the repository already has: `pub(open)
>   trait FromConfig` (`from_config(Getter)`), with labels as ordinary string
>   arguments at the call site. Hand-written impls trade boilerplate for
>   per-field control; MoonBit has no reflection, so the field-to-label mapping
>   can only be established at the call site, and the label is written out even
>   when it equals the field name.
> - `Getter` uses the same rules as `get_*` (strict types, errors with the full
>   prefix, `MissingKey` / `TypeMismatch` / range `ParseError`). Defaults apply
>   only when the **key is missing**; an existing key of the wrong type still
>   errors — silently falling back to a default would hide configuration errors.
>   `opt_*` treats both missing and `null` as `None`.
> - `Getter` reads `Value` directly, with no Json round trip and no probe, so it
>   is faster than the derive path; 64-bit fields are natively readable, and
>   `Int64Text` belongs only to the derive path.
> - The two paths mix at the field level via `json_format.json_field`: one field
>   of a hand-written struct can delegate in one line to a sub-struct using
>   derive(FromJson), with the strict probe still in effect. According to the
>   plan at the time, derive(FromJson) was the default and hand-writing was for
>   control; that default order has been adjusted by #13.

## 12. serde integration in its own package, not in core

Status: partially superseded (#15 moves `serde_bridge` into its own module) | Affects: design/extract.md

> **Finalized 2026-11: `serde_bridge` is a root package, and moonfig core does
> not depend on serde.**
>
> - serde (`moonbit-community/serde.mbt@0.3.1`)'s `Deserializer` is a format
>   backend trait, and moonfig's `Value` tree is naturally a self-describing
>   format — write one backend for `Value` and any serde type can be extracted
>   from configuration with zero type-side changes (both hand-written and
>   serde-generator-produced `Deserialize` can be consumed).
> - It lives at the root package rather than `core/format/serde`: it is not a
>   text format (it does not produce `Value`) but an extraction backend; and it
>   avoids adding a third-party dependency to core — core stays dependency-free,
>   and users who do not use serde are not dragged in. Once serde is in
>   moon.mod, every moonfig consumer's dependency tree gains serde and its derive
>   generator's dependencies (parser/async), which is the inherent cost of the
>   feature.
> - Semantics align with serde's own `Value` backend plus moonfig strictness: no
>   string→number conversion at all, bytes accept only `Bytes` nodes, doubles
>   widen integers. Unknown fields are skipped (consistent with serde and the
>   derive path; for strict unknown keys use `Rule::allowed_keys`).
> - `DeError` → `ConfigError` is translated at the entry: `MissingField`→
>   `MissingKey`, `InvalidType`→`TypeMismatch`, `InvalidValue`→`InvalidValue`,
>   with key names prefixed; no new error variants are introduced.
> - serde's field protocol snapshots the Table by cursor: `skip_value` only
>   advances the cursor without parsing, so unknown keys are skipped at zero cost.

## 13. Default order of extraction paths

Status: active (supersedes #11's default order) | Affects: design/from_config.md, design/extract.md, guides/choose-extraction.md

> **Revised 2026-11: `FromConfig` is the default extraction path, and
> `derive(FromJson)` drops to an optional adapter.**
>
> - The core of a general configuration library is multiple sources, merging,
>   validation and origin tracking; extraction is only one exit on the output
>   side and should not let three parallel paths define the library's identity.
> - `FromConfig` lives in core, has zero dependencies, reads `Value` directly, and
>   shares the same semantics as `get_*`; the derive path goes through
>   `Value → Json` and the standard library's `FromJson`, with strictness
>   simulated by probes, so it is not the same set of rules as the other paths
>   and is therefore no longer the default recommendation.
> - The derive path is kept: for types that already implement `FromJson` it is a
>   zero-boilerplate entry, and its cost is isolated by the `json_format` package
>   boundary. Documentation no longer puts it on par with `FromConfig`.

## 14. `derive(FromJson)` extraction is experimental

Status: active | Affects: design/extract.md, design/from_config.md, guides/choose-extraction.md

> **2026-11: keep `derive(FromJson)` extraction, but mark it experimental.**
>
> - The path goes `Value → Json → FromJson`, so strictness has to be rebuilt with
>   probes: floats become `"NaN"` to catch truncation, strings become markers to
>   catch implicit number parsing, and `Bytes` needs a reverse probe. 64-bit
>   fields also need the `Int64Text` wrapper.
> - The probes and the type mapping are measured in
>   `core/format/json_format/extract.mbt` and `benchmarks/README.md`; they may
>   change while the rules settle. The entry points carry
>   `#alert(experimental, ...)`, so users see `alert_experimental` and can
>   disable it with `warnings = "-alert_experimental"` in `moon.pkg`.
> - The default stays `FromConfig` (#13); the experimental label does not remove
>   the path.
