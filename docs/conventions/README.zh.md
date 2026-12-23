# conventions

贡献者怎么做：短小、可重复的做法，通常由脚本或 CI 兜底，免得漂移。

## 放什么

- 会反复用到的做法，规则写清楚。
- 这条规则怎么被强制（检查脚本、CI、pre-commit）。

## 不放什么

- 一次性操作——`guides/`。
- 设计理由——`design/`。

## 模板

```markdown
# <做法>

<这个做法是什么、为什么>

## 规则
- <要>
- <不要>

## 由谁强制
<脚本 / CI / hook>
```

## 参见

- [docs.md](docs.zh.md) —— 文档检查
- [testing.md](testing.zh.md) —— 测试写法
- [AGENTS.md](AGENTS.zh.md) —— 本目录的规则
