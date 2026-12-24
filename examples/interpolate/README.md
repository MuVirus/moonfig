# 值插值

`url` 里引用了同层的 `host` 和 `port`，`Config::expand()` 把它们解析进去；整串引用保留类型，这里拼成字符串。

运行：

```sh
moon run examples/interpolate
```

## 输出

<!-- example-output -->
```text
url = http://localhost:80
```

`${host}` 与 `${port}` 解析自同一次合并后的配置。
