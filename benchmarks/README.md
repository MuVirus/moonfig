# Benchmarks

> Performance checks for moonfig. Each area gets its own package under
> `benchmarks/`; results are only comparable within a single run. How to add one:
> [AGENTS.md](AGENTS.md).

`benchmarks/` is a separate workspace module. `moon test` does not run it; only
`moon bench` compiles and runs these.

## Current benchmarks

| Area | Package | What it measures |
|---|---|---|
| Struct extraction | [`extract/`](extract/extract_bench_test.mbt) | The three "read config into a struct" paths — `derive(FromJson)`, hand-written `FromConfig`, and `serde_bridge` — over the same config and field types. |
| Merge cost | [`merge/`](merge/merge_bench_test.mbt) | Building one config from eight layered `MemorySource`s. |

## Running

```sh
moon bench --release benchmarks
```

## Reading results

- Compare paths **within one run**; absolute numbers move with CPU, load and temperature.
- Two profiles: "extract only" (the `Config` is built outside the closure) and
  "e2e" (parse + build + extract). A single extraction at startup barely differs;
  the gap shows only when you extract repeatedly or already hold a `Config`.
- These measure runtime only — not compile time, code size or binary size.

## Reference numbers

Windows / native release / MoonBit 0.1.20261104, median of three runs:

| Path | extract only | e2e (parse + build + extract) |
|---|---:|---:|
| `derive(FromJson)` | 58.9 µs | 69.6 µs |
| hand-written `FromConfig` | **8.6 µs** | **28.7 µs** |
| `serde_bridge` | 23.1 µs | 41.0 µs |

Numbers are illustrative only; re-run on your machine.

## Adding a benchmark

1. Create `benchmarks/<area>/` with its own `moon.pkg`.
2. Put the benchmarks in `*_bench_test.mbt` (`moon bench` only).
3. Register the area and the run command in [AGENTS.md](AGENTS.md) and the table above.

## Files

- [`extract/extract_bench_test.mbt`](extract/extract_bench_test.mbt) — the three struct types and six benchmarks
- [`extract/serde_types.mbt`](extract/serde_types.mbt) — serde types; `serde_types_derive.mbt` is generated
- [`extract/moon.pkg`](extract/moon.pkg) — dependencies and the `dev_build` generation rule
