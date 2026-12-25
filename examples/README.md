# 示例

每个目录都是一个独立的 MoonBit 可执行包，在仓库根目录运行。首次运行前先拉依赖：

```sh
moon update
```

| 示例 | 展示什么 | 运行 |
|---|---|---|
| [quick_start](quick_start/README.md) | 两层来源叠加，后加的只覆盖同名键 | `moon run examples/quick_start` |
| [multi_source](multi_source/README.md) | 默认值、文件、环境变量、命令行四层叠加，以及每个值的来源 | `moon run examples/multi_source -- --log-level=debug` |
| [validate](validate/README.md) | 按键规则表、结构体 `Validate`、未知键和自定义规则 | `moon run examples/validate` |
| [option_spec](option_spec/README.md) | 一张规格表派生校验、未知键、默认值和文档表格 | `moon run examples/option_spec` |
| [format_detect](format_detect/README.md) | 后缀优先、内容兜底的格式发现，以及 `UnknownFormat` | `moon run examples/format_detect` |
| [hot_reload](hot_reload/README.md) | 轮询文件变化、坏配置保留旧快照、修好后继续更新 | `moon run examples/hot_reload` |
| [from_config](from_config/README.md) | 手写 `FromConfig`：字段改名、默认值、可选字段、嵌套 | `moon run examples/from_config` |
| [serde_extract](serde_extract/README.md) | serde 类型不改动，直接从配置提取 | `moon run examples/serde_extract` |
| [from_json_extract](from_json_extract/README.md) | 用 `derive(FromJson)` 把配置子树提取成结构体 | `moon run examples/from_json_extract` |
| [quick_config](quick_config/README.md) | 一张 Spec 驱动 CLI、默认值和校验 | `moon run examples/quick_config` |
| [interpolate](interpolate/README.md) | `${path}` 值插值 | `moon run examples/interpolate` |
| [profile](profile/README.md) | 命名 profile 覆盖配置 | `moon run examples/profile` |
| [writeback](writeback/README.md) | `Value` 写回 JSON 文本 | `moon run examples/writeback` |

所有示例都能直接运行到结束，不依赖交互输入；输出写在各目录的 `README.md` 里，方便对照。CI 会跑每个示例，并用 `scripts/check-examples.sh` 对比 README 里的输出块；Windows 上用等价的 `scripts/check-examples.ps1`。
