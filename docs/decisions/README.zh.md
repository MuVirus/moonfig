# decisions

为什么**当时**这样定。记录按主题分组，共用一个全局 `#N` 编号；唯一索引在
[index.md](index.zh.md)。

## 放什么

- 一条已经定下的决策，带日期、证据和代价。
- 一次一条，放进匹配的主题文件。

## 不放什么

- 当前的设计叙述——`design/`。
- 接下来做什么——`plan/`。
- 没有证据的偏好。

## 模板

```markdown
## <N>. <简短标题>

Status: <active | partially superseded | superseded | withdrawn> | Affects: <docs 路径>

> **<日期>：<一句话结论>。**
> <证据、原因和代价>
```

再到 [index.md](index.zh.md) 补同一行。

## 参见

- [index.md](index.zh.md) —— ID / 状态 / 影响文档索引
- [AGENTS.md](AGENTS.zh.md) —— 编号与状态规则
