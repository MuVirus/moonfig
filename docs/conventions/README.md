# conventions

How contributors do things: short, repeatable practices, usually backed by a
script or CI so they do not drift.

## What belongs here

- A practice used repeatedly, with the rule stated plainly.
- How the rule is enforced (check script, CI, pre-commit).

## What does not

- One-off operations — `guides/`.
- Design rationale — `design/`.

## Template

```markdown
# <Practice>

<what the practice is and why>

## Rules
- <do>
- <do not>

## Enforced by
<the script / CI / hook>
```

## See also

- [docs.md](docs.md) — documentation checks
- [testing.md](testing.md) — how to write tests
- [AGENTS.md](AGENTS.md) — the rules for this directory
