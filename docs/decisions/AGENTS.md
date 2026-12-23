# decisions guide

Decision records explain "why it was decided this way at the time". They record
things already hit and settled; long-lived design narrative goes in `design/`.

## Files

Records are grouped by topic; the global numbering `#N` runs across all of them.

- [`README.md`](README.md) — what this directory is for and the entry template
- [`index.md`](index.md) — the status index (ID / decision / status / affected
  docs) and the numbering overview; the single entry point.
- [`core-model.md`](core-model.md) — `Value`, merge rules, float widening, origin
  tracking.
- [`sources-formats.md`](sources-formats.md) — package naming, cross-package
  limits, the three sources, third-party parsers, environment separators.
- [`extraction.md`](extraction.md) — JSON number boundaries, `FromConfig`, serde,
  `derive(FromJson)`.
- [`validation-spec.md`](validation-spec.md) — validation, severity, the option
  spec.
- [`errors-positions.md`](errors-positions.md) — error origins, parse-error
  positions, per-node positions.
- [`cli.md`](cli.md) — command-line value style, switches, negative numbers.

Numbering, status and affected docs follow the index in [`index.md`](index.md);
this file does not keep a second copy.

## Rules

- Under each numbered heading write one `Status: <status> | Affects: <paths>`
  line; the same row in the index must match.
- Status is only `active` / `partially superseded` / `superseded` / `withdrawn`;
  the supersession relation goes in parentheses, e.g. `active (supersedes #11)`.
- When a decision is superseded, write `#N` on both sides: the old entry says
  `partially superseded (#N ...)`, the new one says `active (supersedes #N ...)`.
- `Affects` writes paths relative to `docs/`, separated by `,`; pure
  implementation conventions write `none (implementation only)`.
- State the date, the measurement or evidence, and the cost of the conclusion;
  preferences without evidence do not belong here.
- One decision per entry; put it in the topic file that fits and update the index
  in [`index.md`](index.md). The global `#N` numbering must stay consecutive.
