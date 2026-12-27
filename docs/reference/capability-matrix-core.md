# Core capabilities

> Permanent alignment view for the core data model and read path: what we have,
> common practice (anonymized), the target and acceptance. Status: `full` /
> `partial` / `planned`. See also [capabilities.md](capabilities.md) for the
> current-status view.

## Data and read path

- **Single value model across formats**
  - Status: full
  - Common practice: one normalized value tree per format
  - Target: keep
  - Acceptance: [capabilities](capabilities.md)
- **Layered multi-source merge**
  - Status: full
  - Common practice: later sources win; per-key merge
  - Target: keep
  - Acceptance: [capabilities](capabilities.md)
- **Merge strategies**
  - Status: full
  - Common practice: replace / append / union per key
  - Target: keep
  - Acceptance: [capabilities](capabilities.md)
- **Origin tracking + source positions**
  - Status: full
  - Common practice: provenance and per-node source location
  - Target: keep
  - Acceptance: [capabilities](capabilities.md)
- **Value interpolation**
  - Status: full
  - Common practice: `${path}` / `${env:VAR}` expansion
  - Target: keep
  - Acceptance: [capabilities](capabilities.md)

## Extraction and validation

- **Typed struct extraction**
  - Status: full
  - Common practice: hand-written readers and derive adapters
  - Target: keep
  - Acceptance: [capabilities](capabilities.md)
- **Validation + severity + diagnostics**
  - Status: full
  - Common practice: rule tables, severity, diagnostic listing
  - Target: keep
  - Acceptance: [capabilities](capabilities.md)
- **Option spec → rules / defaults / docs**
  - Status: full
  - Common practice: one schema drives checks, defaults and docs
  - Target: keep
  - Acceptance: [capabilities](capabilities.md)

## Composition and write-back

- **Profiles / composition**
  - Status: partial
  - Common practice: named environment overlays; includes
  - Target: profiles from files; recursive include
  - Acceptance: [roadmap](../plan/roadmap.md#future-directions)
- **Include from file**
  - Status: full
  - Common practice: merge an include list below the main file
  - Target: keep
  - Acceptance: [capabilities](capabilities.md)
- **Write-back (JSON / TOML / YAML)**
  - Status: partial
  - Common practice: serialize a value tree back to text
  - Target: preserve `Bytes` type on round-trip
  - Acceptance: [roadmap](../plan/roadmap.md#future-directions)
