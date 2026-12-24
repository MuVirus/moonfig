# design guide

Design documents explain "why it is defined this way": trade-offs, boundaries,
pitfalls. Operational steps go in `../guides/`; exact shapes and signatures go in
`../reference/`; runnable proof goes in `../../examples/`.

## Purpose

- [README.md](README.md) is the human-facing overview of the current architecture.
- One design per file, named by topic; add it to the Files list below.
- Describe the current architecture only. Target or future architecture goes in
  `../plan/` or a decision record; history stays in `../decisions/`.

## Files

- [`README.md`](README.md) — the main line and the core data model (overview)
- [`sources.md`](sources.md) — Source / Format interfaces, core boundary, package layout, origin tracking, trade-offs of third-party parsers
- [`source-map.md`](source-map.md) — per-node source positions: the map on the site, formats fill what they can, `position_of_error` lookup
- [`cli-args.md`](cli-args.md) — command-line arguments: value style, short option registration, array declaration, positional mapping, conflicts and origin labels
- [`extract.md`](extract.md) — extraction into a struct: the three paths (`FromConfig`, serde, experimental `derive(FromJson)`)
- [`from_config.md`](from_config.md) — the default extraction path: `FromConfig`, the `Getter` family and its strictness
- [`validate.md`](validate.md) — validation: per-key rule table, struct `Validate`, unknown keys, errors
- [`spec.md`](spec.md) — the declarative option spec: one table driving rules, unknown keys, defaults and docs
- [`format-detect.md`](format-detect.md) — automatic format detection: suffix first, content sniffing, candidate order
- [`hot-reload.md`](hot-reload.md) — hot reload: snapshot replacement, file polling, keep the old config on failure

## Template

```markdown
# <Topic>

> **Conclusion**: <the conclusion in one sentence>
> **Authority**: <normative or overview>
> **Out of scope**: <where the rest lives>

<intro paragraph>

## <Section>
<why it is designed this way>
```

## Rules

- Write "why it is defined this way": conclusion first, then trade-offs, boundaries and costs.
- The opening three lines always write `Conclusion`, `Authority` and `Out of scope`; the check script verifies them.
- Normative conclusions state who decides: signatures follow `.mbti`, behaviour follows this document.
- History stays only in `../decisions/`; use the present tense, never "it used to be... and later...".
- Design documents describe the current architecture, written for humans. A target or future architecture goes in `../plan/` or a decision record, not here.
- Draw diagrams with Mermaid (a `mermaid` fence), not ASCII art; the check script does not validate them, review covers correctness.
- API surfaces (signatures, enums, entry points) live in `../reference/*-api.md`; design docs stay prose and link there instead of embedding code.
- Register new files in the Files list above.
