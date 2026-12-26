# moonfig-http

HTTP(S) remote source adapter for [MuVirus/moonfig](https://github.com/MuVirus/moonfig).

Optional module: it depends on `moonbitlang/async` and only builds on native.
It fetches remote bytes with `moonbitlang/async/http` and maps the response to
the same `FetchResponse` (ETag / 304 / status) used by `moonfig/remote_source`.
