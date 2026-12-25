# scripts

Repository checks that do not fit a package or a test.

## What is here

| Script | What it does | Runs on |
|---|---|---|
| [`check-docs.mbtx`](check-docs.mbtx) | Documentation structure: links/anchors, per-directory `AGENTS.md` indexes, decision numbering, English/`.zh.md` pairing, fence languages, examples/CI consistency, README roadmap vs `plan/roadmap.md` | any OS via `moonx` (Wasm) |
| [`check-examples.sh`](check-examples.sh) | Run every example and diff its stdout against the `<!-- example-output -->` block in its README | bash + GNU tools; CI on ubuntu |
| [`check-examples.ps1`](check-examples.ps1) | Windows counterpart of `check-examples.sh`, same behaviour | Windows PowerShell |
| [`check-coverage.mbtx`](check-coverage.mbtx) | Library coverage gate: sums `moon coverage analyze -- -f full_summary` for `modules/` and fails under a threshold | any OS via `moonx` (Wasm) |

## Running

```sh
moonx scripts/check-docs.mbtx                 # docs structure (any OS)
bash scripts/check-examples.sh                # examples (Linux/macOS, CI)
powershell -File scripts/check-examples.ps1   # examples (Windows)
```

- `check-docs.mbtx` is cross-platform (Wasm via `moonx`) and runs in the
  pre-commit hook.
- `check-examples.*` must spawn `moon run` and capture stdout, which the Wasm
  `moonx` runtime cannot do — that is why they are shell / PowerShell and run
  outside `moonx`. They are not in the pre-commit hook; CI runs the `.sh`.
- Change the `.sh` and the `.ps1` together so they stay in parity. Rules:
  [AGENTS.md](AGENTS.md).
