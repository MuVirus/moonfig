# moonfig-http

[MuVirus/moonfig](https://github.com/MuVirus/moonfig) 的 HTTP(S) 远程来源适配器。

可选模块：依赖 `moonbitlang/async`，只在 native 上构建。用 `moonbitlang/async/http`
取远程字节，并把响应映射成 `moonfig/remote_source` 用的 `FetchResponse`
（ETag / 304 / 状态码）。
