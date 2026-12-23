# decisions

Why something was decided a particular way **at the time**. Records are grouped
by topic and share one global `#N` numbering; the single index is
[index.md](index.md).

## What belongs here

- A settled decision with its date, evidence and cost.
- One decision per entry, in the topic file that fits.

## What does not

- The current design narrative — `design/`.
- What to do next — `plan/`.
- Preferences without evidence.

## Template

```markdown
## <N>. <Short title>

Status: <active | partially superseded | superseded | withdrawn> | Affects: <docs paths>

> **<Date>: <conclusion in one sentence>.**
> <evidence, why, and cost>
```

Then add the same row to [index.md](index.md).

## See also

- [index.md](index.md) — the ID / status / affected-docs index
- [AGENTS.md](AGENTS.md) — numbering and status rules
