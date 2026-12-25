# Profile

`profiles.prod` 覆盖根上的 `db.host`，`port` 保留原值；`with_profile` 之后 `profiles` 被删掉。

运行：

```sh
moon run examples/profile
```

## 输出

<!-- example-output -->
```text
host = prod.example
port = 5432
```
