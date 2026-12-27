# plan guide

Permanent planning for moonfig. It records direction, priorities and acceptance;
it is not a contract.

## What lives here

- [`roadmap.md`](roadmap.md) — permanent roadmap: direction, phase outcomes and
  acceptance only. Field-, interface- and implementation-level work belongs in a
  temporary plan, not here.
- [`priority.md`](priority.md) — permanent priority view: only the current focus,
  a subset of the roadmap; update it as things progress.
- [`README.md`](README.md) — the index of permanent files and the temporary-plan
  template.
- Any other `.md` — a temporary execution plan. Unless the file header says
  "permanent", delete it once its work is done.

## Writing rules

- Group with headings and subheadings; no dates or scheduling.
- Under each heading write one description sentence (what this part solves) before
  the items.
- Add the original English name only for proper nouns that have one (`Capability`,
  `Adapter`, `Transport`); do not invent English for Chinese concepts.
- `roadmap.md` holds direction, phase outcomes and acceptance boundaries only — no
  fields, interface details or implementation steps.
- Write each checklist item as `- [ ] **Focus**: content`; the focus is a short
  standard term. Keep English only for established names (`Schema`, `Adapter`).
- `- [x]` done, `- [ ]` not done; no other status symbols.
- Each item is a checkable outcome or action, not a vague goal.
- One matter lives in one place; when work domains overlap, keep a single owner and
  link from the others instead of repeating.
- Register settled design as a `[x]` item with a source link; every item has an
  acceptance line.
- When a plan changes a design, link the authority under `../design/`,
  `../reference/` or `../decisions/`.
- A roadmap checklist item is one coarse feature face; its acceptance line only
  states the boundary. Each item has a plain `Matrix:` (zh: `矩阵：`) line after
  its acceptance line (before the source link when done): link the
  feature-surface matrix under `../reference/matrix/` that expands that item
  into concrete rows; when no feature matrix exists yet, link the owning domain
  capability matrix. Do not put matrix links at the section level.
- `priority.md` selects only current items from `roadmap.md`, in order, linking to
  the section; it does not repeat task definition, status or acceptance.
- Sync `priority.md` whenever `roadmap.md` completes, changes or is downgraded: a
  finished item is removed only after the user confirms (ask first), then the next
  item moves in.
- When a temporary plan finishes, tick the matching roadmap item, then delete the
  temporary file; to keep it, mark the header "permanent" and register it in
  `README.md`.

## Item levels

- Main item: `- [ ] **Focus**: one sentence`.
- Explanation (optional): a plain list `- note` under the main item; no checkbox.
- Split: sub-checkboxes `- [ ] **Sub-focus**: content`, nested at most three levels.
- Indent explanations and sub-checkboxes two spaces under the parent; one line does
  one job (explanation or task).
- Tick a parent only after all its children are done.
- Acceptance: right after each item, a plain list line `- Acceptance: ...`; a main
  item's line indents two spaces, a sub-item's line indents under that sub-item.
- Source: every checked item (including sub-items) links its authority after the
  acceptance line with a normal markdown link; point at a heading, and keep the
  link out of the `- [x]` line.
- `roadmap.md` stays at direction level; detail goes in a temporary plan. Add a
  plain `-` explanation when needed, and sub-checkboxes only when truly splitting.

## Example

```markdown
- [ ] **State management**: authoritative state, version and message validation
  - Acceptance: state, version and message validation follow the rules and pass
    the unit tests.
  - Each `nodeId + endpointId` keeps its own authoritative state and version.
  - [ ] **Version**: authoritative version increments and stale messages are rejected
    - Acceptance: stale messages are rejected and the version increments correctly.
  - [ ] **Validation**: message fields and capability constraints are validated
    - Acceptance: illegal fields are rejected, legal messages pass.
```
