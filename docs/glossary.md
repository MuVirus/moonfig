# Glossary

> One-line definitions of the terms used across `docs/`. A term links to the page
> that owns it; this page does not repeat behaviour or signatures.

## Terms

| Term | Meaning |
|---|---|
| **Source** | Where configuration is read from (memory, file, environment, command line). Produces one `Layer`. |
| **Format** | How a piece of text or bytes is parsed into a `Value` (JSON, INI, `.env`, TOML, YAML, XML, CBOR). |
| **Value** | The single in-memory tree that every format and source produces. |
| **ValueKind** | The eight shapes a `Value` can hold: Null, Bool, Int, Float, Str, Bytes, Array, Table. |
| **Layer** | One source's contribution: a `Value` plus its `OriginSite`. |
| **OriginSite** | The source's own object that answers "where did this value come from" and "where in the text". |
| **Locator** | A re-readable handle a source returns so hot reload can reread the same bytes. |
| **SourceKind** | The origin tier of a source: Memory, File, Env, Cli, Custom. |
| **MergeRule** | Whole-config source ordering: LastWins, FirstWins, ByKind, Custom. |
| **MergeStrategy** | Per-key list merging: Replace, Append, Union. |
| **KeyPath** | A structured key path (`["db", "port"]`); dotted strings parse to it at the API boundary. |
| **Origin** | A site plus a path; what origin queries return. |
| **Entry** | One row of `Config::snapshot()`: path, value and origin. |
| **FromConfig** | The default way to read a subtree into a struct; the `Getter` reads `Value` directly. |
| **Getter** | The field reader used inside `FromConfig`; strict, with defaults and optionals. |
| **Validate** | The trait a struct implements to check its own fields after extraction. |
| **Rule** | A validation constraint carried as data on one key (range, length, one-of, allowed keys, custom). |
| **OptionSpec / Spec** | A declarative table of options that derives rules, unknown-key checks, defaults and docs. |
| **Diagnostic** | An error plus a severity; produced only by `diagnose`. |
| **LiveConfig** | A config that rereads and re-merges on demand, keeping the old snapshot on failure. |
| **Watcher** | The polling handle that drives `LiveConfig` reloads. |
| **SourcePosition** | A structured position (text line/column or byte offset) recorded by a format. |
| **ConfigError** | The single error type crossing the library boundary; messages are in [errors.md](reference/errors.md). |
| **Interpolation** | Resolving `${path}` / `${env:VAR}` references inside string values (`Config::expand`). |
| **Profile** | A named overlay under `profiles.<name>`, applied over the root by `with_profile`. |
| **Write-back** | Rendering a `Value` back to text (`Value::to_json_text`, JSON for now). |
| **Quick API** | `@quick.load(spec)`: one call parses argv, applies defaults, validates and builds `--help` from a `Spec`. |
