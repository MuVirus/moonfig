# Hot reload

> Runtime reload surface. Status: `full` / `partial` / `planned`. Acceptance:
> [hot-reload](../../design/hot-reload.md).

## Polling

- **Poll any re-readable source**
  - Status: full
  - `raw_locator().is_some()`
- **Change detection by bytes**
  - Status: full
  - Compare against the last snapshot.
- **Reload on change**
  - Status: full
  - Rebuild + merge (+ validate).
- **Caller-driven polling**
  - Status: full
  - `Watcher::poll`

## Sources and safety

- **Keep last-good on failure**
  - Status: full
  - `current` unchanged on error.
- **File + remote sources**
  - Status: full
  - Both carry a locator.
- **Native OS file events**
  - Status: planned
  - inotify / kqueue / ReadDirectoryChangesW.
- **Async / watch notifications**
  - Status: planned
  - Not implemented.
- **Thread-safe snapshot swap**
  - Status: planned
  - Not implemented.
