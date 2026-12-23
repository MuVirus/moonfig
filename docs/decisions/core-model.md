# Core model and merge decisions

## 3. Add a `Bytes` branch to `Value`

Status: active | Affects: design/design.md, design/sources.md

> **Decided 2026-10: add a `Bytes` branch to `Value`.**
> CBOR is the first format that produces byte strings, and `Value` had nowhere to
> put a byte string. The mechanical cost of adding the branch is low: only two
> places in the whole library match exhaustively on `ValueKind`
> (`ValueKind::name` and `to_json`); `merge` / `get_path` / the various `get_*`
> only match the shapes they care about and need no change. Only with it does
> `Value` really cover the values of every format, and the main line "extract
> into a struct" is not broken — a `Bytes` field in a struct can be extracted
> as-is.

## 6. Origin tracking and merge rules

Status: partially superseded (#19 resolves the origin-on-errors item; #20 gives MergeConflict a raise site) | Affects: design/design.md, design/sources.md, guides/layer-sources.md

> **Finalized 2026-10: store origin objects, not label strings**
>
> - `Value.origin` has type `&OriginSite?`: each node carries one extra reference
>   and no label. `Value`'s `Eq` / `Debug` only look at `kind`, otherwise values
>   with the same content but different origins would not be equal.
> - `OriginSite` is a core `pub(open) trait`: `kind`, `describe(KeyPath)`,
>   `locator` (default None). `label` is generated on demand only in
>   `Origin::label()`; nothing is parsed back.
> - `KeyPath` is a structured array of segments (`["db", "port"]`); a dotted
>   string is parsed once, only at the API boundary of `origin_of` / `get_path`;
>   `origins()` joins paths directly while traversing.
> - `Source::collect` returns `Layer { value, origin }`, so a layer's value and
>   its site are produced together; `Source::kind` feeds `ByKind` ordering
>   without needing `collect` first.
> - Environment variables and the command line share one site per layer, and the
>   site holds an index "path → original variable/argument name"; `describe(path)`
>   looks it up. `Value` no longer stores a string per leaf.
> - `MemorySource` returns a separate `MemorySite` rather than itself: native's
>   default reference counting (`MOONBIT_TRIAL_DELETION=0`) does not collect
>   cycles, so `MemorySource → Value → &MemorySource` would leak. JS / wasm-gc
>   tracing GC is unaffected.
> - `Value::with_origin(&OriginSite)` is for composite sources (one source reading
>   several files), labelling subtrees with different sites; `attach_origin` only
>   fills in `None` and never overwrites an existing origin.
> - `&T` in MoonBit is a trait object and can only be used for traits; it is not
>   a Rust borrow: there is no lifetime checking, and trait objects are kept alive
>   by GC/RC. `&Path` does not work, since `Path` is a struct.
> - The `SourceId` enum option was not adopted: each variant would still have to
>   store a String, and Env/Cli would still look names up by path; a trait-object
>   site solves both at once.
> - `ConfigError::MergeConflict` currently has no code path that throws it: all
>   three merge rules overwrite and do no type-conflict detection. The variant is
>   kept for validation work later. (#20 later gave it a raise site for declared
>   list keys.)
> - `StringSource` / `BytesSource` map to `SourceKind::Custom` with labels
>   `string` / `bytes`. They are neither files nor environment variables; giving
>   `ByKind` an explicit tier is clearer than forcing them into `Memory`.
> - `ByKind(order)` arrays list kinds from highest to lowest priority; unlisted
>   kinds come last. The implementation processes sources from **lowest to
>   highest** priority and then merges with `LastWins` — within one tier, later
>   still wins.
> - `Custom(fn)` receives "the already merged part" and "the next layer" and
>   returns a new part. Origins are already attached to values, and a custom
>   function is responsible for keeping them.
> - `Config::origin_of` / `origins` keep `raise ConfigError`: without `build()`
>   they merge on the spot, and a source resolution failure must be reported, not
>   swallowed. A missing path returns `None`.
> - Value errors do not carry origins yet (`TypeMismatch` still has three fields);
>   #19 resolves this with a lookup instead of extending the variants.

## 8. `String::compare` compares length first

Status: active | Affects: none (implementation only)

> **Measured 2026-10: MoonBit's `String::compare` is not lexicographic; strings
> of different lengths are compared by length first.**
> `String::compare("z", "aa") < 0` is true; `["db.host", "log.level",
> "feature.debug"].sort()` yields increasing length order, not alphabetical.
> Impact: any display that "sorts by name" cannot rely on `sort()` directly and
> must compare character by character when lexicographic order is needed. The
> environment variable processing order uses it only to guarantee determinism,
> not as a display order.

## 10. Float widening and snapshots with origins

Status: active | Affects: design/design.md, design/sources.md

> **Finalized 2026-10: widen integers by default, offer strict mode separately;
> snapshots and `origins()` share the same leaf definition.**
>
> - `get_float` accepts `Int` and calls `to_double()`: an integer can widen to
>   the numeric value of a float field, approximated at float precision beyond
>   2^53. The reverse direction (`Float` → integer) still reports `TypeMismatch`
>   and does not truncate.
> - Callers that need "`Float` only" use `get_float_strict`. Strictness is not
>   the default because `1` in JSON is a legitimate integer, and rejecting it by
>   default would be surprising; widening happens only in the `Int → Float`
>   direction.
> - `Config::snapshot()` returns `Array[Entry]`, each with `path` / `value` /
>   `origin`. Table nodes recurse, arrays count as leaves, using the same
>   traversal as `origins()`, so there are not two definitions of "what counts as
>   a leaf".
> - `origin` is `Origin?`: layers from `Layer::untracked` have no reportable
>   object, so the export keeps `None` instead of faking a label. `origins()`
>   still returns only leaves that have an origin.

## 20. List merge strategies are a per-key dimension, not a rule variant

Status: active (supersedes #6's claim that no code path raises MergeConflict) | Affects: design/design.md, reference/errors.md, guides/layer-sources.md, plan/roadmap.md

> **2026-11: MoonFMI needs list keys to accumulate across layers (file defaults
> plus CLI extras); replacing them wholesale forces every downstream to bypass
> the merge engine.**
>
> - The strategy lives beside the rule, not inside it:
>   `Config::with_strategy(path, MergeStrategy)` with `Replace` / `Append` /
>   `Union`. `MergeRule` keeps owning source ordering only; a
>   `MergeRule::WithStrategies(...)` variant would have to nest the fallback rule
>   and tangle two orthogonal axes into one enum.
> - Strategy matching is by full dotted path, no wildcards yet (`path.mbt`
>   reserves them). A strategy only acts when both sides at that path are arrays;
>   two tables still recurse key by key.
> - Under `Append` / `Union`, a `null` on either side counts as absent and the
>   other side stands; any other non-array pair raises
>   `MergeConflict(path, left, right)` — the variant kept since #6 finally has a
>   raise site, with the shape the error reference reserved.
> - `Union` dedups by `Value`'s `Eq` (structural, origin-blind) keeping the first
>   occurrence, so the result order is deterministic: accumulated layers first,
>   the merging layer's new elements after.
> - The merged array node takes `over`'s origin like merged tables do; elements
>   keep their own layer's origin.
> - `Custom(fn)` takes over merging entirely and ignores strategies; `LiveConfig`
>   captures the strategy map the way it captures the rule, so hot reload keeps
>   it.
>
> Cost: one extra `Map[String, MergeStrategy]` on `Config` / `LiveConfig`; a
> declared path with mismatched types now fails the build where it used to
> overwrite silently.
