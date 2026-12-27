# Source capabilities

> Permanent alignment view for sources, formats and remote access. Status:
> `full` / `partial` / `planned`. See also [capabilities.md](capabilities.md).

## Local sources and formats

- **File source**
  - Status: full
  - Common practice: read a path, parse by format
  - Target: keep
  - Acceptance: [capabilities](capabilities.md)
- **Environment variables**
  - Status: full
  - Common practice: prefix, optional separators
  - Target: keep
  - Acceptance: [capabilities](capabilities.md)
- **Command line**
  - Status: full
  - Common practice: value styles, short/long, arrays, positionals
  - Target: keep
  - Acceptance: [capabilities](capabilities.md)
- **In-memory / string / bytes sources**
  - Status: full
  - Common practice: in-memory layers for defaults and tests
  - Target: keep
  - Acceptance: [capabilities](capabilities.md)
- **Format detection**
  - Status: full
  - Common practice: suffix first, then content sniffing
  - Target: keep
  - Acceptance: [capabilities](capabilities.md)
- **Third-party parser isolation**
  - Status: full
  - Common practice: one optional module per parser
  - Target: keep
  - Acceptance: [capabilities](capabilities.md)

## Remote access

- **Remote HTTP file source**
  - Status: full
  - Common practice: provider adapter + conditional cache + retries
  - Target: keep
  - Acceptance: [source-api](source-api.md#the-six-sources)
- **Remote KV / config centers**
  - Status: planned
  - Common practice: KV + watch providers
  - Target: Tier 2 providers
  - Acceptance: [roadmap](../plan/roadmap.md#remote-configuration)
- **Push / watch notifications**
  - Status: planned
  - Common practice: long-poll, SSE, native watch
  - Target: change notifications
  - Acceptance: [roadmap](../plan/roadmap.md#remote-configuration)
- **Auth / timeout**
  - Status: partial
  - Common practice: headers, tokens, mTLS, request timeout
  - Target: mTLS / IAM
  - Acceptance: [roadmap](../plan/roadmap.md#remote-configuration)
- **Conditional cache / TTL**
  - Status: partial
  - Common practice: ETag / If-None-Match, TTL cache
  - Target: add TTL and last-good reporting
  - Acceptance: [roadmap](../plan/roadmap.md#remote-configuration)
