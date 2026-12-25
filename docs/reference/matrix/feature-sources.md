# Feature — sources

> Source and detection surface. Status: `full` / `partial` / `planned`.

## Surface

| Item | Status | Notes |
|---|---|---|
| File source | full | `FileSource` |
| Environment variables | full | `EnvSource`, prefix, separators |
| Command line | full | `CliSource` |
| Memory source | full | `MemorySource` |
| String source | full | `StringSource` |
| Bytes source | full | `BytesSource` |
| Format detection | full | suffix first, then content |
| Per-source origin | full | `origin_of` names the source |
| Per-source positions | partial | only formats that record positions |
| Re-readable locator | full | file + remote participate in polling |
| Remote source | partial | `RemoteSource` with injected `Fetcher` |
