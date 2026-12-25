# benchmarks guide

Performance checks for moonfig. One benchmark package per area; results only
compare paths within a single run.

## Files

- [`README.md`](README.md) — the index of benchmark areas, how to run, how to read results
- [`extract/`](extract/extract_bench_test.mbt) — struct extraction: `derive(FromJson)`, `FromConfig`, `serde_bridge`
- [`merge/`](merge/merge_bench_test.mbt) — merge cost: build a config from eight layers

## Rules

- One area per package, named after what it measures; register it in `README.md` (table + run note).
- Benchmarks live in `*_bench_test.mbt`; `moon test` must not run them.
- Compare paths within one run; do not present absolute numbers as facts.
- Give every compared path the same config and field types, and read every field (a checksum) so the compiler cannot drop work.
- `benchmarks/` is a separate workspace module; `modules/` must not depend on it.
- Register new files and areas in this file and in `README.md`.
