# Decision records

Things already hit and settled. Measured data states its source; conclusions state
their cost.

## Index

There are only four statuses: **active**, **partially superseded**,
**superseded**, **withdrawn**. The supersession relation goes in parentheses in
the status, e.g. `active (supersedes #11)`; the body only records the reasoning
and cost at the time. `Affected docs` lists the documents that still cite this
conclusion, with paths relative to `docs/`; pure implementation conventions write
`none (implementation only)`.

| ID | Decision | Status | Affected docs |
|---|---|---|---|
| #1 | Package names cannot collide with MoonBit standard library package names | active | design/sources.md |
| #2 | Methods cannot cross packages | active | design/sources.md, design/extract.md |
| #3 | Add a `Bytes` branch to `Value` | active | design/design.md, design/sources.md |
| #4 | Boundaries of JSON numbers | active | design/extract.md |
| #5 | Choosing a CBOR library | active | design/sources.md |
| #6 | Origin tracking and merge rules | partially superseded (#19 resolves the origin-on-errors item; #20 gives MergeConflict a raise site) | design/design.md, design/sources.md, guides/layer-sources.md |
| #7 | The three sources: file, environment variables, command line | partially superseded (#18 changes the environment variable default separator) | design/sources.md, design/cli-args.md, guides/layer-sources.md |
| #8 | `String::compare` compares length first | active | none (implementation only) |
| #9 | Validation | active | design/validate.md |
| #10 | Float widening and snapshots with origins | active | design/design.md, design/sources.md |
| #11 | Hand-written `FromConfig` instead of derive labels | partially superseded (#13 changes the default extraction order) | design/from_config.md, design/extract.md, guides/choose-extraction.md |
| #12 | serde integration in its own package, not in core | partially superseded (#15 moves `serde_bridge` into its own module) | design/extract.md |
| #13 | Default order of extraction paths | active (supersedes #11's default order) | design/from_config.md, design/extract.md, guides/choose-extraction.md |
| #14 | `derive(FromJson)` extraction is experimental | active | design/extract.md, design/from_config.md, guides/choose-extraction.md |
| #15 | Third-party parsers live in separate modules, not packages | active (supersedes #12's package placement) | design/sources.md, design/extract.md, plan/roadmap.md |
| #16 | Long switches may be registered | partially superseded (#17 changes the value boundary) | design/cli-args.md, guides/layer-sources.md |
| #17 | `Separate` takes negative numbers as values | active (supersedes #16's value boundary) | design/cli-args.md, guides/layer-sources.md |
| #18 | Environment variable separators are opt-in | active (supersedes #7's environment variable separator) | design/sources.md, guides/layer-sources.md |
| #19 | Error origin is a lookup, not a field on the error | active (supersedes #6's plan to put origins into value-error variants) | design/sources.md, reference/errors.md, plan/roadmap.md |
| #20 | List merge strategies are a per-key dimension, not a rule variant | active (supersedes #6's claim that no code path raises MergeConflict) | design/design.md, reference/errors.md, guides/layer-sources.md, plan/roadmap.md |
| #21 | Parse error positions are a field, the file label stays in the message | active | reference/errors.md, design/sources.md, plan/roadmap.md |
| #22 | Positions live on the site, formats fill what they can | active | design/source-map.md, design/sources.md, reference/errors.md, plan/roadmap.md |
| #23 | Severity is a rule dimension; the full listing is a query | active | design/validate.md, plan/roadmap.md |
| #24 | The option spec is the single source of truth for keys | active | design/spec.md, design/validate.md, plan/roadmap.md |
