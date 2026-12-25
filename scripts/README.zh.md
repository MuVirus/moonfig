# scripts

放不进某个 package 或测试里的仓库检查。

## 这里有什么

| 脚本 | 做什么 | 在哪跑 |
|---|---|---|
| [`check-docs.mbtx`](check-docs.mbtx) | 文档结构：链接/锚点、各目录 `AGENTS.md` 索引、决策编号、英文/`.zh.md` 配对、代码块语言、examples/CI 一致、根 README 路线图与 `plan/roadmap.md` | 任意系统，`moonx`（Wasm） |
| [`check-examples.sh`](check-examples.sh) | 跑每个示例，把 stdout 和 README 里 `<!-- example-output -->` 输出块做 diff | bash + GNU 工具；CI 的 ubuntu |
| [`check-examples.ps1`](check-examples.ps1) | `check-examples.sh` 的 Windows 版，行为一致 | Windows PowerShell |
| [`check-coverage.mbtx`](check-coverage.mbtx) | 库覆盖率门槛：汇总 `moon coverage analyze -- -f full_summary` 里 `modules/` 的行，低于阈值失败 | 任意系统，`moonx`（Wasm） |

## 运行

```sh
moonx scripts/check-docs.mbtx                 # 文档结构（任意系统）
bash scripts/check-examples.sh                # 示例（Linux/macOS、CI）
powershell -File scripts/check-examples.ps1   # 示例（Windows）
```

- `check-docs.mbtx` 跨平台（`moonx` 跑 Wasm），在 pre-commit 里跑。
- `check-examples.*` 必须 spawn `moon run` 并捕获 stdout，只跑 Wasm 的 `moonx`
  做不到——所以它们是 shell / PowerShell，在 `moonx` 之外跑，也不在 pre-commit 里；
  CI 用 `.sh`。
- 改 `.sh` 时同一次改动里同步 `.ps1`，保持两者一致。规则见 [AGENTS.md](AGENTS.zh.md)。
