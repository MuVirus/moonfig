# Capability matrix — runtime

> Permanent alignment matrix for runtime, quality and platform concerns. Status:
> `full` / `partial` / `planned`. See also [capabilities.md](capabilities.md).

## Matrix

| Capability | Us | Common practice | Target | Acceptance |
|---|---|---|---|---|
| Hot reload polling | partial | poll re-readable sources; swap snapshot on success | add native file events | [roadmap](../plan/roadmap.md#hot-reload-polling) |
| Native file events | planned | inotify / kqueue / ReadDirectoryChangesW | event-driven reload | [roadmap](../plan/roadmap.md#hot-reload-polling) |
| Async / concurrent reads | planned | async runtime or thread-safe snapshot | documented concurrency model | [roadmap](../plan/roadmap.md#future-directions) |
| Thread-safe snapshot swap | planned | atomic pointer / RW lock | safe multi-thread reads | [roadmap](../plan/roadmap.md#future-directions) |
| Encryption / secrets | planned | encrypted values, secret stores | encrypted storage | [roadmap](../plan/roadmap.md#future-directions) |
| Preprocessing | planned | transform text before parsing | preprocessing layer | [roadmap](../plan/roadmap.md#future-directions) |
| Error diagnostics + positions | full | structured errors with key and position | keep | [capabilities](capabilities.md) |
| Observability (diagnose / snapshot / print) | partial | diagnostics, snapshot, print-config | a print-config entry point | [capabilities](capabilities.md) |
| Embedded / cross-target | full | platform-free core on all targets | keep | [capabilities](capabilities.md) |
| Docs / examples / benchmarks | full | guides, reference, runnable examples, benches | keep | [capabilities](capabilities.md) |
| Coverage / quality gate | full | coverage floor in CI | keep | [scripts/check-coverage](../../scripts/check-coverage.mbtx) |
| Script / quick API | full | one-call config for scripts | keep | [quick-api](quick-api.md) |
