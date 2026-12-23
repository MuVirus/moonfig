# 性能测试

> moonfig 的性能检查。每个领域在 `benchmarks/` 下各有自己的包；结果只在同一次运行内可比较。
> 怎么加一项：[AGENTS.md](AGENTS.zh.md)。

`benchmarks/` 是独立的 workspace 模块。`moon test` 不会跑它；只有 `moon bench`
会编译运行。

## 当前项

| 领域 | 包 | 测什么 |
|---|---|---|
| 结构体提取 | [`extract/`](extract/extract_bench_test.mbt) | 三条「把配置读进结构体」的路径——`derive(FromJson)`、手写 `FromConfig`、`serde_bridge`——同一份配置、同样的字段类型。 |

## 运行

```sh
moon bench --release benchmarks
```

## 怎么读

- 只在**同一次运行内**比较路径；绝对值会随 CPU、负载和温度波动。
- 两组口径：「只提取」（`Config` 在闭包外构建好）和「e2e」（解析 + 构建 + 提取）。
  启动时只提取一次差别很小；只有反复提取或已经持有 `Config` 时差距才明显。
- 只测运行时间——不测编译时间、代码体积或二进制大小。

## 参考数值

Windows / native release / MoonBit 0.1.20261104，三次运行的中位数：

| 路径 | 只提取 | e2e（解析 + 构建 + 提取） |
|---|---:|---:|
| `derive(FromJson)` | 58.9 µs | 69.6 µs |
| 手写 `FromConfig` | **8.6 µs** | **28.7 µs** |
| `serde_bridge` | 23.1 µs | 41.0 µs |

数值只作示意；以你本机重跑为准。

## 加一项

1. 建 `benchmarks/<领域>/`，带自己的 `moon.pkg`。
2. benchmark 写成 `*_bench_test.mbt`（只给 `moon bench` 用）。
3. 在 [AGENTS.md](AGENTS.zh.md) 和上面的表格里登记该领域与运行命令。

## 文件

- [`extract/extract_bench_test.mbt`](extract/extract_bench_test.mbt) —— 三套结构体和 6 个 benchmark
- [`extract/serde_types.mbt`](extract/serde_types.mbt) —— serde 类型；`serde_types_derive.mbt` 由生成器产出
- [`extract/moon.pkg`](extract/moon.pkg) —— 依赖与 `dev_build` 生成规则
