# Capability matrix — core

> Permanent alignment matrix for the core data model and read path: what we have,
> the common practice (anonymized, no project names), the target, and the
> acceptance source. Status: `full` / `partial` / `planned`. See also
> [capabilities.md](capabilities.md) for the current-status view.

## Matrix

| Capability | Us | Common practice | Target | Acceptance |
|---|---|---|---|---|
| Single value model across formats | full | one normalized value tree per format | keep | [capabilities](capabilities.md) |
| Layered multi-source merge | full | later sources win; per-key merge | keep | [capabilities](capabilities.md) |
| Merge strategies | full | replace / append / union per key | keep | [capabilities](capabilities.md) |
| Typed struct extraction | full | hand-written readers and derive adapters | keep | [capabilities](capabilities.md) |
| Validation + severity + diagnostics | full | rule tables, severity, diagnostic listing | keep | [capabilities](capabilities.md) |
| Option spec → rules / defaults / docs | full | one schema drives checks, defaults and docs | keep | [capabilities](capabilities.md) |
| Origin tracking + source positions | full | provenance and per-node source location | keep | [capabilities](capabilities.md) |
| Value interpolation | full | `${path}` / `${env:VAR}` expansion | keep | [capabilities](capabilities.md) |
| Profiles / composition | partial | named environment overlays; includes | profiles from files; recursive include | [roadmap](../plan/roadmap.md#future-directions) |
| Include from file | full | merge an include list below the main file | keep | [capabilities](capabilities.md) |
| Write-back (JSON / TOML / YAML) | partial | serialize a value tree back to text | preserve `Bytes` type on round-trip | [roadmap](../plan/roadmap.md#future-directions) |
