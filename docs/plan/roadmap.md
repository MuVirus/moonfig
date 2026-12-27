# moonfig roadmap

Permanent roadmap: direction, phase outcomes and acceptance only. Field- and
implementation-level work goes in a temporary plan. Current focus is in
[priority.md](priority.md).

Status: ✅ done (in maintenance), 🚧 in progress, ⬜ not started. Each item states
its acceptance and links its matrix; once done it also links its source.

## Core　✅

Direction: one in-memory representation, merge by key, read by key or into a
struct, plus validation, on every target.

- [x] **Data model**: one `Value` tree covers every format's values
  - Acceptance: `get_*` reads a value by path from the merged tree.
  - Matrix: [core capability](../reference/capability-matrix-core.md)
  - Source: [core-api](../reference/core-api.md)
- [x] **Merge**: merge by key, arrays replaced wholesale, per-key list strategy
  - Acceptance: `MergeRule` orders sources, `with_strategy` applies, and non-array pairs raise `MergeConflict`.
  - Matrix: [core capability](../reference/capability-matrix-core.md)
  - Source: [design §2](../design/README.md#2-merge)
- [x] **Getters**: `get_*` / `get_opt_*` / `get_struct`
  - Acceptance: a missing key raises `MissingKey`; a wrong type raises `TypeMismatch`.
  - Matrix: [core capability](../reference/capability-matrix-core.md)
  - Source: [design §3](../design/README.md#3-config-object-and-getters)
- [x] **Origin tracking**: `origin_of` / `origins` / `origin_of_error`
  - Acceptance: the winning layer behind a value or an error is reported.
  - Matrix: [core capability](../reference/capability-matrix-core.md)
  - Source: [sources](../design/sources.md#origin-tracking)
- [x] **Struct extraction**: `FromConfig` default; `derive(FromJson)` and serde adapters
  - Acceptance: all three paths extract; the default is `FromConfig`.
  - Matrix: [extraction surface](../reference/matrix/feature-extraction.md)
  - Source: [extract-api](../reference/extract-api.md)
- [x] **Errors and positions**: structured `ParseError` position and `position_of_error`
  - Acceptance: parse errors carry a position; value errors resolve one by lookup.
  - Matrix: [errors surface](../reference/matrix/feature-errors.md)
  - Source: [errors](../reference/errors.md), [source-map](../design/source-map.md)
- [x] **Script / quick API**: one call builds a config from args (+ optional env) with `--help`
  - Acceptance: a moonx script reads the config in one call; help lists options from a `Spec`.
  - Matrix: [quick surface](../reference/matrix/feature-quick.md)
  - Source: [quick-api](../reference/quick-api.md)
- [x] **Value interpolation**: `${path}` / `${env:VAR}` resolved by `Config::expand` / `expand_with`
  - Acceptance: references resolve to other keys, or env via a resolver; a cycle or missing reference raises `Interpolation`.
  - Matrix: [interpolation surface](../reference/matrix/feature-interpolation.md)
  - Source: [core-api](../reference/core-api.md#interpolation)
- [x] **Profiles and composition**: select `profiles.<name>` over the root; compose sources as layers
  - Acceptance: `with_profile(name)` overlays the named profile and drops `profiles`; adding sources composes layers.
  - Matrix: [profiles surface](../reference/matrix/feature-profiles.md)
  - Source: [core-api](../reference/core-api.md#config-and-getters)
- [x] **Include from file**: `include_config` merges a file's `include` list as a lower layer
  - Acceptance: includes merge below the main file; the main file overrides same keys; origin names the file.
  - Matrix: [profiles surface](../reference/matrix/feature-profiles.md)
  - Source: [source-api](../reference/source-api.md)
- [x] **Write-back**: render a `Value` as JSON / TOML / YAML text
  - Acceptance: scalars, arrays and tables render per format; bytes render as an integer array (data kept, not type-reversible).
  - Matrix: [write-back surface](../reference/matrix/feature-writeback.md)
  - Source: [core-api](../reference/core-api.md#value)

## Many formats　✅

Direction: every format parses into the same `Value`; swapping formats changes no
declarations.

- [x] **Built-in formats**: JSON / INI / `.env`, hand-written
  - Acceptance: the three parse into `Value` with no third-party dependency.
  - Matrix: [formats surface](../reference/matrix/feature-formats.md)
  - Source: [sources](../design/sources.md)
- [x] **Third-party formats**: TOML / YAML / XML / CBOR, one module each
  - Acceptance: `moon add` pulls a parser only for the module you use; core depends on `moonbitlang/x` only.
  - Matrix: [formats surface](../reference/matrix/feature-formats.md)
  - Source: [decision #15](../decisions/sources-formats.md#15-third-party-parsers-live-in-separate-modules-not-packages)

## External Source　✅

Direction: read the outside world (files, environment, argv) into config; core
sees no IO.

- [x] **File**: `FileSource`
  - Acceptance: reads a file through a `Format`; failures report `IoError`.
  - Matrix: [sources surface](../reference/matrix/feature-sources.md)
  - Source: [source-api](../reference/source-api.md)
- [x] **Environment**: `EnvSource`
  - Acceptance: only `.` splits by default; `with_separator` opts into more.
  - Matrix: [sources surface](../reference/matrix/feature-sources.md)
  - Source: [sources](../design/sources.md)
- [x] **Command line**: `CliSource`
  - Acceptance: one value style per source; short options are registered.
  - Matrix: [cli surface](../reference/matrix/feature-cli.md)
  - Source: [cli-args](../design/cli-args.md)
- [x] **Layering**: any combination of sources, ordered by insertion
  - Acceptance: later sources win by default; `MergeRule` changes that.
  - Matrix: [sources surface](../reference/matrix/feature-sources.md)
  - Source: [source-api](../reference/source-api.md)

## Validation　✅

Direction: validate at startup — per-key `Rule`, struct `Validate`, severity and
`diagnose`, and a declarative option spec.

- [x] **Rules and struct validation**
  - Acceptance: a missing path raises `MissingKey`; violations raise `InvalidValue` / `UnknownKey`.
  - Matrix: [validation surface](../reference/matrix/feature-validation.md)
  - Source: [validate-api](../reference/validate-api.md)
- [x] **Severity and diagnostics**
  - Acceptance: warnings never fail `validate`; `diagnose` lists both levels.
  - Matrix: [validation surface](../reference/matrix/feature-validation.md)
  - Source: [validate](../design/validate.md)
- [x] **Option spec `Spec`**
  - Acceptance: one table derives rules, unknown keys, defaults and docs.
  - Matrix: [validation surface](../reference/matrix/feature-validation.md), [quick surface](../reference/matrix/feature-quick.md)
  - Source: [spec](../design/spec.md)

## Format detection　✅

Direction: suffix first, then content in candidate order, otherwise
`UnknownFormat`.

- [x] **Suffix first, content sniffing**
  - Acceptance: a known suffix wins; without one, candidates are tried in order; nothing matches raises `UnknownFormat`.
  - Matrix: [sources surface](../reference/matrix/feature-sources.md)
  - Source: [format-detect](../design/format-detect.md)

## Hot reload (polling)　✅

Direction: a changed file is reread and re-merged; a failed reload keeps the old
config.

- [x] **Snapshot replacement and polling**
  - Acceptance: `poll` replaces the snapshot only on success; a failure keeps the old one.
  - Matrix: [hot reload surface](../reference/matrix/feature-hot-reload.md)
  - Source: [hot-reload](../design/hot-reload.md)
- [ ] **Native OS file events**: inotify / kqueue / ReadDirectoryChangesW
  - Acceptance: file changes trigger without polling; `watch` usage is unchanged.
  - Matrix: [hot reload surface](../reference/matrix/feature-hot-reload.md)

## Remote configuration　⬜

Direction: treat a remote endpoint as a `Source` (bytes or key/value); reuse
parse, merge, validate, origin and hot reload.

- [x] **Tier 1 — generic HTTP(S) file source**: URL + optional format, auth, timeout/retry, conditional requests, local cache
  - Acceptance: a remote file works end to end; a failed refresh keeps the old snapshot; `origin` names URL and revision.
  - Matrix: [remote surface](../reference/matrix/feature-remote.md)
  - Source: [source-api](../reference/source-api.md#the-six-sources)
- [ ] **Tier 2 — KV / configuration centers**: etcd, Consul, Nacos, Apollo, ... plus watch
  - Acceptance: a shared KV + watch abstraction works with at least one KV and one configuration center.
  - Matrix: [remote surface](../reference/matrix/feature-remote.md)
- [ ] **Tier 3 — cloud parameter and secret services**: AWS / Azure / GCP / Vault
  - Acceptance: one cloud service reads a parameter and a secret through native auth, with redaction in errors and `origin`.
  - Matrix: [remote surface](../reference/matrix/feature-remote.md)
- [ ] **Tier 4 — storage-backed and feature-flag sources**
  - Acceptance: decided only after tiers 1–3.
  - Matrix: [remote surface](../reference/matrix/feature-remote.md)

## Encrypted storage　✅

Direction: an optional secrets layer seals sensitive values at rest, decrypts them
for getters, and keeps keys, values and ciphertext out of errors and origins.

- [x] **Sensitive value encryption and redaction**: encrypt sensitive fields, decrypt for getters, redact origins and errors
  - Acceptance: sensitive fields are stored encrypted and still readable by getters; errors and origins never echo keys, plaintext or ciphertext.
  - Matrix: [sensitive value surface](../reference/matrix/feature-secrets.md)
  - Source: [secrets-api](../reference/secrets-api.md)

## Future directions　⬜

Direction: larger directions not yet scheduled.

- [ ] **Preprocessing**: transform existing config text or data without changing the source
  - Acceptance: a preprocessing layer runs before parsing; origin still points at the source.
  - Matrix: [runtime capability](../reference/capability-matrix-runtime.md)
- [ ] **Async / concurrent reads**: share a config across tasks without data races
  - Acceptance: a documented thread / async model with a test.
  - Matrix: [runtime capability](../reference/capability-matrix-runtime.md)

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
