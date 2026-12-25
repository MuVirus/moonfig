# 功能面矩阵指南

二级矩阵，一个功能一个文件，列出具体项及状态。一个具体项（格式、选项风格、
后端）一行。

## 文件

- [`index.md`](index.zh.md) —— 矩阵索引与状态说明
- [`feature-formats.md`](feature-formats.zh.md) —— 各格式的读/写/位置/字节
- [`feature-sources.md`](feature-sources.zh.md) —— 文件、环境变量、命令行、内存来源与检测
- [`feature-cli.md`](feature-cli.zh.md) —— 取值风格、长短选项、数组、位置、负值
- [`feature-extraction.md`](feature-extraction.zh.md) —— FromConfig、serde、derive(FromJson)
- [`feature-validation.md`](feature-validation.zh.md) —— 规则种类、级别、诊断、规格
- [`feature-remote.md`](feature-remote.zh.md) —— 协议、客户端、后端、鉴权、缓存、watch
- [`feature-interpolation.md`](feature-interpolation.zh.md) —— `${path}` / `${env:VAR}` 插值
- [`feature-profiles.md`](feature-profiles.zh.md) —— profile 与文件 include
- [`feature-writeback.md`](feature-writeback.zh.md) —— 把值写回文本
- [`feature-hot-reload.md`](feature-hot-reload.zh.md) —— 轮询重载功能面
- [`feature-errors.md`](feature-errors.zh.md) —— 错误变体与源码位置
- [`feature-quick.md`](feature-quick.zh.md) —— quick API 与 Spec 驱动 CLI

## 规则

- 一个具体项一行；状态只用 `full` / `partial` / `planned`。
- `full` 行要链验收来源（测试或文档）。
- 新增或拆分矩阵时同步更新 `index.md`。
- 只写匿名通行做法，不点名其它项目、不按名字做对比。
