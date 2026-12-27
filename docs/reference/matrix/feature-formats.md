# Formats

> Per-format read / write / positions / edge behavior. Status: `full` / `partial` /
> `planned`. Acceptance: [source-api](../source-api.md).

## JSON

- **Read**
  - Status: full
  - Built-in parser; parses JSON into `Value`.
  - Records source positions.
- **Write**
  - Status: full
  - `Value::to_json_text`.
  - Bytes are written as an integer array.

## TOML

- **Read**
  - Status: full
  - Through the `moonfig-toml` module.
- **Write**
  - Status: partial
  - `to_toml_text`.
  - Bytes are written as an integer array; null becomes an empty string.

## YAML

- **Read**
  - Status: full
  - Through the `moonfig-yaml` module.
- **Write**
  - Status: partial
  - `to_yaml_text`.
  - Bytes are written as an integer array.

## XML

- **Read**
  - Status: full
  - Attributes, CDATA and namespaces.
- **Write**
  - Status: planned
  - Not implemented.

## INI and `.env`

- **INI read**
  - Status: full
  - Parses INI into `Value`.
- **INI write**
  - Status: planned
  - Not implemented.
- **`.env` read**
  - Status: full
  - Parses dotenv keys and values into `Value`.
- **`.env` write**
  - Status: planned
  - Not implemented.

## CBOR

- **Read**
  - Status: full
  - Through the `moonfig-cbor` module.
- **Write**
  - Status: planned
  - Not implemented.

## Cross-format behavior

- **Source positions**
  - Status: partial
  - JSON records positions; other formats do not yet.
- **Large integers**
  - Status: partial
  - JSON keeps them exact via `Int64Text`.
- **Bytes values**
  - Status: partial
  - Write as an integer array; not type-reversible.
