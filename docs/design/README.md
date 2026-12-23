# design

Human-facing design notes on the **current** architecture: why it is built this
way, where its boundaries are, and what it costs. Prose first — exact signatures
live in `reference/`, runnable proof in `examples/`.

## What belongs here

- The reasoning behind a part of the current architecture: trade-offs, boundaries, pitfalls.
- A design choice that shapes the code but is not obvious from reading it.
- A diagram (Mermaid) when a picture says it faster than prose.

## What does not

- Signatures, enums and entry points — `reference/*-api.md`.
- Step-by-step tasks — `guides/`.
- History ("it used to be ...") — `decisions/`.
- Target or future architecture — `plan/`.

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

## See also

- [AGENTS.md](AGENTS.md) — the strict rules for this directory
- [../reference/](../reference/README.md) — exact shapes and signatures
