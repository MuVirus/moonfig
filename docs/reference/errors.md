# Error reference

> **Conclusion**: `ConfigError` has nine variants. Every message names the key and, where it applies, the expected and actual values.
> **Authority**: Normative — variant fields and `Show` text follow this document; the enum and its implementation are in `core/error.mbt`.
> **Out of scope**: How extraction maps standard-library JSON errors is in [extract.md](../design/extract.md#error-messages); validation rules are in [validate.md](../design/validate.md).

`ConfigError` is the only error type that crosses the library boundary. Getters, extraction, sources, formats and validation all raise it, so callers catch one type.

`to_string()` / `Show` is the only supported message format. The table is the index; the sections below give the exact fields, trigger conditions and message text.

The message does not include the origin. To find the file, environment variable or command-line argument behind an error, call `origin_of_error(cfg, error)`; to find where the offending value sits in that source's text, call `position_of_error(cfg, error)`; see [sources.md](../design/sources.md#display-and-reverse-lookup).

| Variant | Fields | Raised when |
|---|---|---|
| [`MissingKey`](#missingkey) | `path` | No source provides the path |
| [`TypeMismatch`](#typemismatch) | `path`, `expected`, `actual` | The value exists but its shape differs from the requested type |
| [`ParseError`](#parseerror) | `message`, `position` | A format cannot parse the bytes, or a literal is invalid |
| [`IoError`](#ioerror) | `message` | External data cannot be read |
| [`MergeConflict`](#mergeconflict) | `path`, `left`, `right` | A declared list key met non-array values on both sides |
| [`InvalidValue`](#invalidvalue) | `path`, `expected`, `actual` | A validation rule fails |
| [`UnknownKey`](#unknownkey) | `path` | Validation finds a key outside the allowed list |
| [`UnknownFormat`](#unknownformat) | `name`, `suffixes` | Format detection recognizes neither the suffix nor the content |
| [`Interpolation`](#interpolation) | `message` | A `${...}` reference cannot be resolved, cycles, or cannot be embedded |

## MissingKey

Fields: `path` (the dotted key path).

No source provides the path. `get_*`, the `FromConfig` getters, validation rules and extraction all report it; none of them substitutes a default. Defaults belong to a `MemorySource`.

```text
missing key 'db.host': no source provides it
```

## TypeMismatch

Fields: `path`, `expected`, `actual`.

The path exists, but the value's shape differs from the requested type. `expected` and `actual` are shape names: `Str`, `Int`, `Bool`, `Float`, `Bytes`, `Array` or `Table`. The library never converts a string to a number or the reverse.

```text
key 'db.port': expected Int, got Str
```

## ParseError

Fields: `message` (the underlying detail, already formatted) and `position` ([`SourcePosition`](#sourceposition), `None` when the format gave no position).

A format cannot parse the bytes, type inference fails, an integer exceeds its range, or a command-line / environment literal is invalid. Catch reads the position field directly — no message parsing.

**`Show` has four shapes.** The position is rendered between `parse error` and the message; when it is `None` nothing is inserted:

```text
parse error: integer 99999999999999999999 exceeds Int64 range
parse error at line 2: host is missing '=' or ':'
parse error at line 1, column 2: Invalid character 'o'
parse error at byte 15: unexpected end of data
```

**Where a position exists.** Only errors raised by a format's parser carry one: JSON, INI, `.env`, YAML and XML report a line (and a column when the parser tracks one); CBOR byte offsets wait for upstream `CborError` to carry a position. Errors found after parsing — integer range, literal inference, extraction — have no span and report `None`. Lines and columns are 1-based; CBOR byte offsets, when they land, are 0-based. `SourcePosition` is `Text(line, column?)` for text formats and `Bytes(offset)` for binary ones.

Sources may prefix the message with the argument or file they were reading; `ParseError` stays the variant. `FileSource` uses `file '<path>': `, and the position field passes through untouched.

```text
parse error at line 2: file 'config/app.ini': host is missing '=' or ':'
```

## SourcePosition

Where a parse error happened. `Text(line, column?)` for text formats — `line` is 1-based, `column` is 1-based when the parser tracks one and `None` when the error is line-granular; `Bytes(offset)` for binary formats, 0-based. JSON's column is normalized to 1-based here (`@json` reports 0-based).

`Eq` and `Debug` are derived, so tests can compare positions directly. Where positions come from and which formats have them: see [ParseError](#parseerror).

## IoError

Fields: `message` (the path and the underlying reason).

External data cannot be read: a missing file, a permission problem, or a failed environment read. A read that succeeds but whose bytes cannot be parsed is a `ParseError`, not an `IoError`. The `read error:` prefix and the quoted path are the library's; the reason after the path comes from the platform's IO error.

```text
read error: file 'config/app.json': No such file or directory
```

## MergeConflict

Fields: `path`, `left`, `right` (the two type names).

Raised when a key declared with a list merge strategy (`Config::with_strategy(path, Append | Union)`) meets values that are not arrays on both sides; a `null` on either side counts as absent and the other side stands. Keys without a declared strategy keep overwriting without type checks.

```text
merge conflict at key 'db': Table vs Str
```

## InvalidValue

Fields: `path`, `expected` (the constraint), `actual` (the supplied value or shape).

A validation rule fails. Built-in rules supply `1..65535`, `1..64 characters`, `debug / info / warn / error`, or a shape name on type mismatch. A custom rule supplies its own `actual`; password-like fields should return a length or shape, never the original value.

```text
invalid value for key 'db.port': expected 1..65535, got 70000
invalid value for key 'db.user': expected 1..64 characters, got 0 characters
invalid value for key 'log.level': expected debug / info / warn / error, got verbose
```

## UnknownKey

Fields: `path` (the full path of the unexpected key).

Validation finds a key that is not in the list passed to `Rule::allowed_keys`. The check is per path, not a global scan; nested tables need one rule per level.

```text
key 'db.extra' is not allowed
```

## UnknownFormat

Fields: `name` (the file name or source label), `suffixes` (the suffixes declared by the candidates).

Format detection finds neither a recognized suffix nor content that matches a candidate. The message always names the input and lists the supported suffixes; detection never guesses a parser and forces a parse.

```text
unknown format for config/notes.txt: suffix not recognized and content matches no candidate; supported suffixes: .json / .toml / .yaml / .yml
```

When no candidate declares suffixes, the list is empty and the message stops after `no candidate`.

## Interpolation

Fields: `message` (which reference failed and why).

`Config::expand` / `expand_with` cannot resolve a `${...}` reference: the path does not exist, a cycle forms, an `${env:NAME}` has no value (or no resolver is supplied), or the referenced value cannot be embedded in a substring. The message names the reference and the key that holds it.

```text
interpolation error: unresolved reference 'db.host' in 'db.url'
interpolation error: interpolation cycle at 'a'
interpolation error: cannot embed Table from 'db' in a string
```

## Secrets module

The optional `moonfig-secrets` module maps its failures onto existing `ConfigError` variants and never echoes key material, plaintext or token payloads.

| Variant | Message | Raised when |
|---|---|---|
| `ParseError` | `secret key must be 32 bytes` | `SecretKey::from_bytes` / decoded key is not 32 bytes |
| `ParseError` | `secret key is not valid base64` | `SecretKey::from_base64` / `from_env` cannot decode |
| `IoError` | `secret key env '<name>' is not set` | `SecretKey::from_env` finds no variable |
| `IoError` | `secure random source is unavailable` | random key or nonce generation fails |
| `IoError` | `secret encryption failed` | ChaCha20 setup or transform fails |
| `InvalidValue` | `invalid value for key '<path>': expected a valid encrypted secret, got <detail>` | token is `malformed token`, decrypt/auth fails (`decryption failed`), or plaintext is `invalid plaintext` |

`<path>` is the dotted key path (or `<root>` for a top-level value). Secrets module errors carry no plaintext, ciphertext, or key bytes.
