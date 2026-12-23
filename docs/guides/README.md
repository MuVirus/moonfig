# guides

Task-oriented steps: each article walks one concrete job from start to finish.
For the reasoning behind a design read `design/`; for a runnable program read
`examples/`.

## What belongs here

- A single task, stated with completion criteria ("when this is done, you can ...").
- Prerequisites, ordered steps, and the pitfalls that actually break the task.
- A link to at least one runnable example.

## What does not

- API signatures and error tables — those live in `reference/`.
- Design trade-offs and history — `design/` and `decisions/`.
- More than one task per article.

## Template

```markdown
# <Task name>

> **When to use**: <the situation>
> **Prerequisites**: <what you need first>

## Steps
1. <step>
2. <step>

## Done when
<observable success signal>

## Pitfalls and next steps
- <pitfall> → <fix>
- Next: <link>
```

## See also

- [AGENTS.md](AGENTS.md) — the strict rules for this directory
- [../glossary.md](../glossary.md) — one-line term definitions
