# reference

Lookup tables for concrete shapes. Each page is normative for what it describes
and is the single place that shape is written down; other pages link here
instead of copying it.

## What belongs here

- Error variants and their exact messages — [errors.md](errors.md).
- API signatures and entry points per module — [core-api.md](core-api.md), [source-api.md](source-api.md), [extract-api.md](extract-api.md), [validate-api.md](validate-api.md), [runtime-api.md](runtime-api.md).

## What does not

- Why it is designed this way — `design/`.
- Steps to accomplish a task — `guides/`.

## Template

```markdown
# <Object>

> <one-line scope; link to the rationale>

## <Group>

| Name | Shape / behaviour |
|---|---|
| `<name>` | <fields, trigger, output> |
```

## See also

- [AGENTS.md](AGENTS.md) — the rules for this directory
- [matrix/](matrix/index.md) — per-feature surface matrices
- [../glossary.md](../glossary.md) — one-line term definitions
