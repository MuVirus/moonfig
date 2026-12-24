# scripts guide

Repository checks that need file IO or process spawning, not a package.

## Files

- [`README.md`](README.md) — what each script does and how to run it
- [`check-docs.mbtx`](check-docs.mbtx) — documentation structure check (Wasm, `moonx`, cross-platform, pre-commit)
- [`check-examples.sh`](check-examples.sh) — run examples and diff README output (bash, CI ubuntu)
- [`check-examples.ps1`](check-examples.ps1) — Windows counterpart of the `.sh` (PowerShell)
- [`check-coverage.mbtx`](check-coverage.mbtx) — library coverage gate (`moonx`, Wasm)

## Rules

- One script, one job; document it in `README.md` with what it does and where it runs.
- `check-docs.mbtx` stays Wasm-only: it may do file IO, never spawn processes.
- `check-examples.sh` and `check-examples.ps1` must behave identically; change both in the same commit.
- These checks are not `moon test`; keep them out of package sources and out of the pre-commit hook when they spawn processes.
- Register new files here and in `README.md`.
