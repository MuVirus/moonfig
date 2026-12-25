# Feature — hot reload

> Runtime reload surface. Status: `full` / `partial` / `planned`.

## Surface

| Item | Status | Notes |
|---|---|---|
| Poll any re-readable source | full | `raw_locator().is_some()` |
| Change detection by bytes | full | compare against the last snapshot |
| Reload on change | full | rebuild + merge (+ validate) |
| Keep last-good on failure | full | `current` unchanged on error |
| Caller-driven polling | full | `Watcher::poll` |
| File + remote sources | full | both carry a locator |
| Native OS file events | planned | inotify / kqueue / ReadDirectoryChangesW |
| Async / watch notifications | planned | — |
| Thread-safe snapshot swap | planned | — |
