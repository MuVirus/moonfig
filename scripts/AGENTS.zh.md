# scripts 指南

需要文件 IO 或 spawn 进程、但不属于某个 package 的仓库检查。

## 文件

- [`README.zh.md`](README.zh.md) —— 每个脚本做什么、在哪跑
- [`check-docs.mbtx`](check-docs.mbtx) —— 文档结构检查（Wasm、`moonx`、跨平台、pre-commit）
- [`check-examples.sh`](check-examples.sh) —— 跑示例并 diff README 输出（bash，CI ubuntu）
- [`check-examples.ps1`](check-examples.ps1) —— `.sh` 的 Windows 版（PowerShell）
- [`check-coverage.mbtx`](check-coverage.mbtx) —— 库覆盖率门槛（`moonx`，Wasm）

## 规则

- 一个脚本一个职责；在 `README.zh.md` 里写清做什么、在哪跑。
- `check-docs.mbtx` 只跑 Wasm：可以做文件 IO，绝不 spawn 进程。
- `check-examples.sh` 与 `check-examples.ps1` 行为必须一致；同一次提交里一起改。
- 这些检查不是 `moon test`；不要放进 package 源码；会 spawn 进程的不要进 pre-commit。
- 新增文件时在本文件和 `README.zh.md` 登记。
