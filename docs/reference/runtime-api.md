# Runtime (hot reload) API

> Lookup for keeping a config live across file changes. Rationale is in
> [hot-reload.md](../design/hot-reload.md); signatures follow `.mbti`. Full code is
> in [`examples/hot_reload`](../../examples/hot_reload/README.md).

## build_live and LiveConfig

| Item | Shape |
|---|---|
| `Config::build_live()` | keeps the source list and rule, returns a `LiveConfig` |
| `LiveConfig::current()` | the current complete snapshot |
| `LiveConfig::reload(rules?)` | reread, re-merge, optionally validate; replaces the snapshot only on success |

## watch and Watcher

| Item | Shape |
|---|---|
| `watch(live, on_change, on_error, interval)` | registers callbacks, returns a `Watcher`; `interval` is a suggestion |
| `Watcher::poll()` | `Bool` — `true` when a change was detected and a reload attempted |
| `Watcher::stop()` | stops detection and callbacks |
| Boundary | polls any source with a re-readable `Locator` (file, remote); env / cli / memory have no locator |
