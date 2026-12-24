# moonfig roadmap

Permanent roadmap: direction, phase outcomes and acceptance only. Field- and
implementation-level work goes in a temporary plan. Current focus is in
[priority.md](priority.md).

Status: ✅ done (in maintenance), 🚧 in progress, ⬜ not started. Each item states
its acceptance and, once done, links its source.

## Core　✅

Direction: one in-memory representation, merge by key, read by key or into a
struct, plus validation, on every target.

- [x] **Data model**: one `Value` tree covers every format's values
  - Acceptance: `get_*` reads a value by path from the merged tree.
  - Source: [core-api](../reference/core-api.md)
- [x] **Merge**: merge by key, arrays replaced wholesale, per-key list strategy
  - Acceptance: `MergeRule` orders sources, `with_strategy` applies, and non-array pairs raise `MergeConflict`.
  - Source: [design §2](../design/README.md#2-merge)
- [x] **Getters**: `get_*` / `get_opt_*` / `get_struct`
  - Acceptance: a missing key raises `MissingKey`; a wrong type raises `TypeMismatch`.
  - Source: [design §3](../design/README.md#3-config-object-and-getters)
- [x] **Origin tracking**: `origin_of` / `origins` / `origin_of_error`
  - Acceptance: the winning layer behind a value or an error is reported.
  - Source: [sources](../design/sources.md#origin-tracking)
- [x] **Struct extraction**: `FromConfig` default; `derive(FromJson)` and serde adapters
  - Acceptance: all three paths extract; the default is `FromConfig`.
  - Source: [extract-api](../reference/extract-api.md)
- [x] **Errors and positions**: structured `ParseError` position and `position_of_error`
  - Acceptance: parse errors carry a position; value errors resolve one by lookup.
  - Source: [errors](../reference/errors.md), [source-map](../design/source-map.md)
- [x] **Script / quick API**: one call builds a config from args (+ optional env) with `--help`
  - Acceptance: a moonx script reads the config in one call; help lists options from a `Spec`.
  - Source: [quick-api](../reference/quick-api.md)
- [x] **Value interpolation**: `${path}` / `${env:VAR}` resolved by `Config::expand` / `expand_with`
  - Acceptance: references resolve to other keys, or env via a resolver; a cycle or missing reference raises `Interpolation`.
  - Source: [core-api](../reference/core-api.md#interpolation)
- [x] **Profiles and composition**: select `profiles.<name>` over the root; compose sources as layers
  - Acceptance: `with_profile(name)` overlays the named profile and drops `profiles`; adding sources composes layers.
  - Source: [core-api](../reference/core-api.md#config-and-getters)
- [x] **Include from file**: `include_config` merges a file's `include` list as a lower layer
  - Acceptance: includes merge below the main file; the main file overrides same keys; origin names the file.
  - Source: [source-api](../reference/source-api.md)
- [x] **Write-back**: render a `Value` as JSON / TOML / YAML text
  - Acceptance: scalars, arrays and tables render per format; bytes render as an integer array (data kept, not type-reversible).
  - Source: [core-api](../reference/core-api.md#value)

## Many formats　✅

Direction: every format parses into the same `Value`; swapping formats changes no
declarations.

- [x] **Built-in formats**: JSON / INI / `.env`, hand-written
  - Acceptance: the three parse into `Value` with no third-party dependency.
  - Source: [sources](../design/sources.md)
- [x] **Third-party formats**: TOML / YAML / XML / CBOR, one module each
  - Acceptance: `moon add` pulls a parser only for the module you use; core depends on `moonbitlang/x` only.
  - Source: [decision #15](../decisions/sources-formats.md#15-third-party-parsers-live-in-separate-modules-not-packages)

## External Source　✅

Direction: read the outside world (files, environment, argv) into config; core
sees no IO.

- [x] **File**: `FileSource`
  - Acceptance: reads a file through a `Format`; failures report `IoError`.
  - Source: [source-api](../reference/source-api.md)
- [x] **Environment**: `EnvSource`
  - Acceptance: only `.` splits by default; `with_separator` opts into more.
  - Source: [sources](../design/sources.md)
- [x] **Command line**: `CliSource`
  - Acceptance: one value style per source; short options are registered.
  - Source: [cli-args](../design/cli-args.md)
- [x] **Layering**: any combination of sources, ordered by insertion
  - Acceptance: later sources win by default; `MergeRule` changes that.
  - Source: [source-api](../reference/source-api.md)

## Validation　✅

Direction: validate at startup — per-key `Rule`, struct `Validate`, severity and
`diagnose`, and a declarative option spec.

- [x] **Rules and struct validation**
  - Acceptance: a missing path raises `MissingKey`; violations raise `InvalidValue` / `UnknownKey`.
  - Source: [validate-api](../reference/validate-api.md)
- [x] **Severity and diagnostics**
  - Acceptance: warnings never fail `validate`; `diagnose` lists both levels.
  - Source: [validate](../design/validate.md)
- [x] **Option spec `Spec`**
  - Acceptance: one table derives rules, unknown keys, defaults and docs.
  - Source: [spec](../design/spec.md)

## Format detection　✅

Direction: suffix first, then content in candidate order, otherwise
`UnknownFormat`.

- [x] **Suffix first, content sniffing**
  - Acceptance: a known suffix wins; without one, candidates are tried in order; nothing matches raises `UnknownFormat`.
  - Source: [format-detect](../design/format-detect.md)

## Hot reload (polling)　✅

Direction: a changed file is reread and re-merged; a failed reload keeps the old
config.

- [x] **Snapshot replacement and polling**
  - Acceptance: `poll` replaces the snapshot only on success; a failure keeps the old one.
  - Source: [hot-reload](../design/hot-reload.md)
- [ ] **Native OS file events**: inotify / kqueue / ReadDirectoryChangesW
  - Acceptance: file changes trigger without polling; `watch` usage is unchanged.

## Remote configuration　⬜

Direction: treat a remote endpoint as a `Source` (bytes or key/value); reuse
parse, merge, validate, origin and hot reload.

- [ ] **Tier 1 — generic HTTP(S) file source**: URL + optional format, auth, timeout/retry, conditional requests, local cache
  - Acceptance: a remote file works end to end; a failed refresh keeps the old snapshot; `origin` names URL and revision.
- [ ] **Tier 2 — KV / configuration centers**: etcd, Consul, Nacos, Apollo, ... plus watch
  - Acceptance: a shared KV + watch abstraction works with at least one KV and one configuration center.
- [ ] **Tier 3 — cloud parameter and secret services**: AWS / Azure / GCP / Vault
  - Acceptance: one cloud service reads a parameter and a secret through native auth, with redaction in errors and `origin`.
- [ ] **Tier 4 — storage-backed and feature-flag sources**
  - Acceptance: decided only after tiers 1–3.

## Future directions　⬜

Direction: larger directions not yet scheduled.

- [ ] **Encrypted storage**: encrypted parsing and secure storage of sensitive values
  - Acceptance: sensitive fields are parsed and stored encrypted, still readable by getters.
- [ ] **Preprocessing**: transform existing config text or data without changing the source
  - Acceptance: a preprocessing layer runs before parsing; origin still points at the source.
- [ ] **Async / concurrent reads**: share a config across tasks without data races
  - Acceptance: a documented thread / async model with a test.

## Dependencies

```mermaid
graph LR
  core[Core] --> formats[Many formats]
  core --> validation[Validation]
  formats --> sources[External Source]
  sources --> detect[Format detection]
  detect --> reload[Hot reload]
```

Validation and Many formats do not block each other; Format detection needs more
than one format; Remote configuration builds on External Source and Format
detection and reuses Hot reload.
