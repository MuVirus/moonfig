# Source, format and packaging decisions

## 1. Package names cannot collide with MoonBit standard library package names

Status: active | Affects: design/sources.md

> **Measured 2026-09: a package name cannot collide with a MoonBit standard
> library package, and changing the import alias does not save it.**
> The format package was originally called `json/`, and when it later moved into
> `core/source/` it was tried as `json/` again; both attempts failed. The package
> name itself occupies a global name: when your own package is called `json`,
> `moonbitlang/core/json` cannot be loaded at all
> (`Package "json" not found in the loaded packages`), and its self-references
> such as `@json.JsonPath` in its `.mbti` break with it. Writing the standard
> library import as `@corejson` does not help either — the conflict happens at
> the package name, not at the alias. Conclusion: always suffix package names to
> avoid collisions (`env` would collide with `moonbitlang/core/env`, and `file`
> will collide with something eventually). The suffix states what the package
> provides: `_format` for format packages, `_source` for Source packages.
> In 2026-10 the format packages changed to provide only `Format`, so the suffix
> moved from `_source` to `_format`; the collision conclusion is unchanged.

## 2. Methods cannot cross packages

Status: active | Affects: design/sources.md, design/extract.md

> **Measured 2026-09: methods cannot cross packages.**
> Adding a method for another package's type across a package boundary reports
> `4059: Cannot define method for foreign type`.
> So `Value::to_json` → `to_json(v)`, `Config::extract` → `extract_from(cfg, path)`.
> Free functions are unaffected (`extract(v)` was a free function all along).
> When designing new APIs, think ahead about which functions may need to cross
> packages later — **if a free function works, do not use a method**.

## 5. Choosing a CBOR library

Status: active | Affects: design/sources.md

| Measured | Result | Impact |
|---|---|---|
| CBOR library in the registry | `mizchi/cbor` (most downloads) uses the old `moon.mod.json`, and the current toolchain refuses to install it | the choice is limited to `2515050242/cbor` (pure MoonBit, zero transitive dependencies, complete RFC 8949) and `f4ah6o/simple-webauthn/cbor` (also zero dependencies, but a subset: no half or single precision floats, no indefinite-length containers, and it **silently ignores trailing bytes**) |

## 7. The three sources: file, environment variables, command line

Status: partially superseded (#18 changes the environment variable default separator) | Affects: design/sources.md, design/cli-args.md, guides/layer-sources.md

> **Details settled during the 2026-10 implementation**
>
> - New `ConfigError::IoError(String)`: failing to read external data (files,
>   environment variables) is a different thing from "read it but failed to parse
>   it"; mixing the former into `ParseError` would send users to inspect the
>   format. The message starts with `read error:` and names the path or variable.
> - `FileSource`'s path is just `String`, matching the `moonbitlang/x/fs`
>   interface; `FileSource` implements both `OriginSite` and `Locator`:
>   `describe` gives the file path, `locator` is itself, and a `locator` obtained
>   from `origin_of` can call `read()` to read back the same bytes. No separate
>   platform `Path` type was invented — that would drag platform types into core.
> - `@path` can technically go into core (`moon test` and `js` / `wasm-gc` all
>   passed), but `x/path` ships a native stub and platform cfg, which would drag
>   platform dispatch into core; `Path` is only a wrapper around `String`, and
>   `@fs` accepts only `String`. So core keeps `String`; if `FileSource` later
>   really needs `join` / `normalize`, it can use `Path` inside its own package.
> - Environment variables and the command line are not "bytes + format", so type
>   inference cannot be delegated to `Format`. The inference rules live in core's
>   `Value::from_literal`, shared by both packages: `true` / `false` → `Bool`,
>   integers → `Int64` (error when out of range), decimal point or exponent →
>   `Float`, everything else → string. dotenv's inference was not folded in,
>   because it reports errors by line number and merging would lose the line
>   numbers.
> - `Config::attach_origin` only fills nodes without a site. `EnvSite` /
>   `CliSite` build the "path → original name" index in `collect()`, sharing one
>   site per layer; table nodes land on that site too, and `describe` falls back
>   to `env:<prefix>*` / `cli:args` when the lookup fails.
> - `EnvSource` reads only the given prefix; both `_` and `.` count as levels,
>   and names are lowercased. A scalar occupying a level name, or two variables
>   landing on the same path, reports `ParseError` naming both variables —
>   guessing the winner by Map iteration order would make the result depend on
>   the platform. Variables are sorted before processing, so the same environment
>   gives the same result every time.
> - Environment variable case collisions cannot be tested on Windows: the OS is
>   itself case-insensitive, and `set_env_var` simply overwrites the variable of
>   the same name. Collision detection stays in the code and is verified by
>   white-box tests that feed `assign` directly.
> - `CliSource`'s value style must be one of two: `Equals` only accepts
>   `--key=value`, `Separate` only accepts `--key value`, never mixed in one
>   source — supporting both would make `--flag positional` impossible to
>   interpret. Short options must be registered first, repeated arguments are
>   declared explicitly with `with_array`, and positional arguments are mapped
>   with `with_positional` in the order of "non-option arguments"; parsing rules
>   and error boundaries are in [cli-args.md](../design/cli-args.md).
> - Command-line labels contain only the argument name (`cli:--db-password`),
>   never the value: passwords should not leak into logs just because of origin
>   tracking.
> - The new dependency `moonbitlang/x` is written into `moon.mod` by hand rather
>   than via `moon add` (this repository's convention).
>
> 2026-11 #18 changes the environment variable default: only `.` splits unless
> `with_separator` adds another separator.

## 15. Third-party parsers live in separate modules, not packages

Status: active (supersedes #12's package placement) | Affects: design/sources.md, design/extract.md, plan/roadmap.md

> **2026-11: TOML, YAML, XML, CBOR and serde move to `MuVirus/moonfig-*`
> modules; the root module keeps only `moonbitlang/x`.**
>
> - A MoonBit module's dependencies are the union of the imports of all its
>   packages; there are no optional or feature-gated dependencies. Keeping the
>   adapters as packages under `MuVirus/moonfig` therefore made every consumer
>   download every parser, however little of it they used. Measured with
>   `moon tree` after the split: the root module resolves to `moonbitlang/x`
>   only, while `MuVirus/moonfig-toml` pulls `moonbit-community/toml` and
>   `bobzhang/lexer` — the isolation is real, not a package rename.
> - Layout follows `Milky2018/wasmoon`: the repository root is a pure
>   `moon.work` workspace with no module of its own, and every module lives in
>   `modules/` — `modules/moonfig` (`MuVirus/moonfig`), one
>   `modules/moonfig-<name>/` per adapter (`-toml`, `-yaml`, `-xml`, `-cbor`,
>   `-serde`), plus `examples/` and `benchmarks/` as workspace members for
>   runnable code. Because there is no root module, no member source can leak
>   into the main module's tarball, and no `.moonignore` is needed; package paths
>   are module-relative, so moving a module into `modules/` changes no import.
> - serde is not a format — it consumes `Value` instead of producing it — so
>   `serde_bridge` sits in `modules/moonfig-serde/` next to, not inside, the
>   four format modules. The root README stays at the repository root as the
>   GitHub landing page; the main module carries its own `README.mbt.md` for the
>   mooncakes page.
> - Cost: the import paths break. `MuVirus/moonfig/core/format/toml_format`
>   becomes `MuVirus/moonfig-toml/toml_format` (likewise yaml, xml, cbor), and
>   `MuVirus/moonfig/serde_bridge` becomes
>   `MuVirus/moonfig-serde/serde_bridge`; users must `moon add` the adapter
>   module. CI still runs the serde generator over `examples/serde_extract`
>   unchanged.

## 18. Environment variable separators are opt-in

Status: active (supersedes #7's environment variable separator) | Affects: design/sources.md, guides/layer-sources.md

> **2026-11: `EnvSource` used to split on both `_` and `.` by default.** That made
> `APP_DB_PORT` → `db.port`, but it also made a literal `_` impossible and turned
> every flat name such as `APP_LOG_LEVEL` into a nested path. config-rs and
> figment both default to no splitting (config-rs: `separator` defaults to no
> replacement; figment: no split unless `.split(...)`); `_` nesting is opt-in in
> both.
>
> Conclusion: `.` always splits; `with_separator` adds one literal separator,
> default `""`. `with_separator("_")` gives the old `APP_DB_PORT` → `db.port`;
> `with_separator("__")` splits on double underscores and keeps single `_` in the
> key (`APP_DB__HOST_NAME` → `db.host_name`). Multi-character separators match
> literally, left to right, non-overlapping. Conflict detection, `EnvSite` origin
> labels and strict `from_literal` parsing are unchanged.
>
> Cost: `APP_DB_PORT` is now the flat key `db_port` unless the source opts in.
> Code that relied on `_` nesting must add `.with_separator("_")`. This is a
> breaking default change, so it needs a release note; `with_separator("__")` is
> the recommended mode when keys contain underscores.
