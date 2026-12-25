# Capability matrix — sources

> Permanent alignment matrix for sources, formats and remote access. Status:
> `full` / `partial` / `planned`. See also [capabilities.md](capabilities.md).

## Matrix

| Capability | Us | Common practice | Target | Acceptance |
|---|---|---|---|---|
| File source | full | read a path, parse by format | keep | [capabilities](capabilities.md) |
| Environment variables | full | prefix, optional separators | keep | [capabilities](capabilities.md) |
| Command line | full | value styles, short/long, arrays, positionals | keep | [capabilities](capabilities.md) |
| In-memory / string / bytes sources | full | in-memory layers for defaults and tests | keep | [capabilities](capabilities.md) |
| Format detection | full | suffix first, then content sniffing | keep | [capabilities](capabilities.md) |
| Third-party parser isolation | full | one optional module per parser | keep | [capabilities](capabilities.md) |
| Remote HTTP file source | partial | provider adapter + conditional cache + retries | real HTTP transport adapter | [roadmap](../plan/roadmap.md#remote-configuration) |
| Remote KV / config centers | planned | KV + watch providers | Tier 2 providers | [roadmap](../plan/roadmap.md#remote-configuration) |
| Push / watch notifications | planned | long-poll, SSE, native watch | change notifications | [roadmap](../plan/roadmap.md#remote-configuration) |
| Auth / timeout | partial | headers, tokens, mTLS, request timeout | in the transport adapter | [roadmap](../plan/roadmap.md#remote-configuration) |
| Conditional cache / TTL | partial | ETag / If-None-Match, TTL cache | add TTL and last-good reporting | [roadmap](../plan/roadmap.md#remote-configuration) |
