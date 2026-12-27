# Runtime capabilities

> Permanent alignment view for runtime, quality and platform concerns. Status:
> `full` / `partial` / `planned`. See also [capabilities.md](capabilities.md).

## Reload and concurrency

- **Hot reload polling**
  - Status: partial
  - Common practice: poll re-readable sources; swap snapshot on success
  - Target: add native file events
  - Acceptance: [roadmap](../plan/roadmap.md#hot-reload-polling)
- **Native file events**
  - Status: planned
  - Common practice: inotify / kqueue / ReadDirectoryChangesW
  - Target: event-driven reload
  - Acceptance: [roadmap](../plan/roadmap.md#hot-reload-polling)
- **Async / concurrent reads**
  - Status: planned
  - Common practice: async runtime or thread-safe snapshot
  - Target: documented concurrency model
  - Acceptance: [roadmap](../plan/roadmap.md#future-directions)
- **Thread-safe snapshot swap**
  - Status: planned
  - Common practice: atomic pointer / RW lock
  - Target: safe multi-thread reads
  - Acceptance: [roadmap](../plan/roadmap.md#future-directions)

## Data handling

- **Encryption / secrets**
  - Status: full
  - Common practice: encrypted values, secret stores
  - Target: keep
  - Acceptance: [secrets-api](secrets-api.md)
- **Preprocessing**
  - Status: planned
  - Common practice: transform text before parsing
  - Target: preprocessing layer
  - Acceptance: [roadmap](../plan/roadmap.md#future-directions)

## Diagnostics and quality

- **Error diagnostics + positions**
  - Status: full
  - Common practice: structured errors with key and position
  - Target: keep
  - Acceptance: [capabilities](capabilities.md)
- **Observability (diagnose / snapshot / print)**
  - Status: partial
  - Common practice: diagnostics, snapshot, print-config
  - Target: a print-config entry point
  - Acceptance: [capabilities](capabilities.md)
- **Embedded / cross-target**
  - Status: full
  - Common practice: platform-free core on all targets
  - Target: keep
  - Acceptance: [capabilities](capabilities.md)
- **Docs / examples / benchmarks**
  - Status: full
  - Common practice: guides, reference, runnable examples, benches
  - Target: keep
  - Acceptance: [capabilities](capabilities.md)
- **Coverage / quality gate**
  - Status: full
  - Common practice: coverage floor in CI
  - Target: keep
  - Acceptance: [scripts/check-coverage](../../scripts/check-coverage.mbtx)
- **Script / quick API**
  - Status: full
  - Common practice: one-call config for scripts
  - Target: keep
  - Acceptance: [quick-api](quick-api.md)
