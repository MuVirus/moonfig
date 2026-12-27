# Sources

> Source and detection surface. Status: `full` / `partial` / `planned`.
> Acceptance: [source-api](../source-api.md).

## Sources

- **File source**
  - Status: full
  - `FileSource`
- **Environment variables**
  - Status: full
  - `EnvSource`; prefix and optional separators.
- **Command line**
  - Status: full
  - `CliSource`
- **Memory source**
  - Status: full
  - `MemorySource`
- **String source**
  - Status: full
  - `StringSource`
- **Bytes source**
  - Status: full
  - `BytesSource`

## Detection and tracking

- **Format detection**
  - Status: full
  - Suffix first, then content.
- **Per-source origin**
  - Status: full
  - `origin_of` names the source.
- **Per-source positions**
  - Status: partial
  - Only formats that record positions.
- **Re-readable locator**
  - Status: full
  - File and remote sources participate in polling.
- **Remote source**
  - Status: partial
  - `RemoteSource` with an injected `Fetcher`.
