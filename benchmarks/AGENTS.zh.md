# benchmarks 指南

moonfig 的性能检查。一个领域一个包；结果只在同一次运行内比较路径。

## 文件

- [`README.zh.md`](README.zh.md) —— 领域索引、怎么运行、怎么读结果
- [`extract/`](extract/extract_bench_test.mbt) —— 结构体提取：`derive(FromJson)`、`FromConfig`、`serde_bridge`
- [`merge/`](merge/merge_bench_test.mbt) —— 合并成本：8 层来源构建一个配置

## 规则

- 一个领域一个包，按测量内容命名；在 `README.zh.md`（表格 + 运行命令）登记。
- benchmark 写成 `*_bench_test.mbt`；`moon test` 不得运行它们。
- 只在同一次运行内比较路径；不要把绝对值当成事实。
- 每条被比较的路径用同一份配置和字段类型，并读取每个字段（checksum），免得编译器把工作裁掉。
- `benchmarks/` 是独立 workspace 模块；`modules/` 不得依赖它。
- 新增文件或领域时在本文件和 `README.zh.md` 登记。
