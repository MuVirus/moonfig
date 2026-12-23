# plan guide

Plan documents say "what to do next". They are not a contract and can change at
any time.

## Files

- [`README.md`](README.md) — what this directory is for and the plan template
- [`roadmap.md`](roadmap.md) — feature directions, progress, acceptance
- [`doc-system.md`](doc-system.md) — how the documentation system changes step by step

## Rules

- Status uses ✅ / 🚧 / ⬜; every plan states "what acceptance is possible when
  it is done".
- When the direction changes, change the plan; do not treat an outdated plan as
  a contract.
- A target or future architecture lives here (or in a decision record), not in
  `design/`; design documents describe only the current architecture.
- Follow-ups are a pending queue; the section's main checklist is the status
  record. In the same change that finishes a follow-up, move it up into the
  main checklist as a checked bullet (with a link to where it is documented);
  the follow-up list keeps only unfinished items and disappears once empty.
  History beyond the checklist stays in `decisions/`.
- Register new plan files in this file.
