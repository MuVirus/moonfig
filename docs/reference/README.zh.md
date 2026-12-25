# reference

具体形状的查阅表。每页对它描述的对象是规范，也是该形状唯一写下之处；别的页面
链到这里，而不是各抄一份。

## 放什么

- 错误变体与准确消息——[errors.md](errors.zh.md)。
- 按模块拆的 API 签名与入口——[core-api.md](core-api.zh.md)、[source-api.md](source-api.zh.md)、[extract-api.md](extract-api.zh.md)、[validate-api.md](validate-api.zh.md)、[runtime-api.md](runtime-api.zh.md)。

## 不放什么

- 为什么这样设计——`design/`。
- 完成某件事的步骤——`guides/`。

## 模板

```markdown
# <对象>

> <一句话范围；链到取舍>

## <分组>

| 名称 | 形状 / 行为 |
|---|---|
| `<名字>` | <字段、触发、输出> |
```

## 参见

- [AGENTS.md](AGENTS.zh.md) —— 本目录的规则
- [matrix/](matrix/index.zh.md) —— 各功能面矩阵
- [../glossary.md](../glossary.zh.md) —— 一句话术语定义
