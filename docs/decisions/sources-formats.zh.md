# 来源、格式与打包决策

## 1. 包名不能和 MoonBit 标准库的包重名

状态：生效｜影响：design/sources.md

> **2026-09 实测：包名不能和 MoonBit 标准库的包重名，换别名也救不回来。**
> 格式 package 原本叫 `json/`，后来挪进 `core/source/` 时又试过叫 `json/`，两次都失败。
> 包名本身占一个全局名字：自己的包叫 `json`，`moonbitlang/core/json` 就根本加载不进来
> （`Package "json" not found in the loaded packages`），它的 `.mbti` 里 `@json.JsonPath`
> 这类自引用随之失效。把标准库那边的 import 写成 `@corejson` 也没用——冲突发生在包名，
> 不在别名上。结论：包名一律带后缀，避免撞名（`env` 会和 `moonbitlang/core/env` 撞，
> `file` 迟早也会撞上什么）。后缀写清包里提供什么：格式包 `_format`，Source 包 `_source`。
> 2026-10 格式包改成只提供 `Format` 后，后缀从 `_source` 改成 `_format`，撞名这个结论不变。

## 2. 方法不能跨包

状态：生效｜影响：design/sources.md、design/extract.md

> **2026-09 实测：方法不能跨包。**
> 跨包给别的包的类型加方法会报 `4059: Cannot define method for foreign type`。
> 所以 `Value::to_json` → `to_json(v)`，`Config::extract` → `extract_from(cfg, path)`。
> 自由函数不受影响（`extract(v)` 本来就是自由函数）。设计新 API 时要提前想清楚
> 哪些函数将来可能需要跨包——**能用自由函数就别用方法**。

## 5. CBOR 库的选择

状态：生效｜影响：design/sources.md

| 实测 | 结果 | 影响 |
|---|---|---|
| registry 上的 CBOR 库 | `mizchi/cbor`（下载量最高）用的是旧的 `moon.mod.json`，当前工具链拒绝安装 | 只能从 `2515050242/cbor`（纯 MoonBit、零传递依赖、完整 RFC 8949）和 `f4ah6o/simple-webauthn/cbor`（同样零依赖，但是子集：不支持半精度/单精度浮点、不支持不定长容器、而且**静默忽略尾随字节**）里选 |

## 7. 文件、环境变量、命令行三个 source

状态：部分被取代（#18 改了环境变量的默认分隔符）｜影响：design/sources.md、design/cli-args.md、guides/layer-sources.md

> **2026-10 实现时定的细节**
>
> - 新增 `ConfigError::IoError(String)`：读不到外部数据（文件、环境变量）和「读到了但解析失败」是两回事，混进 `ParseError` 会让用户去查格式。消息以 `read error:` 开头，带路径或变量名。
> - `FileSource` 的路径就是 `String`，和 `moonbitlang/x/fs` 的接口一致；`FileSource` 同时实现 `OriginSite` 和 `Locator`：`describe` 给文件路径，`locator` 就是它自己，`origin_of` 拿到的 `locator` 调 `read()` 就能重新读出同一份字节。没有另外拍一个平台 `Path` 类型——那会把平台类型带进 core。
> - `@path` 技术上能进 core（试过 `moon test` 和 `js` / `wasm-gc` 都能过），但 `x/path` 自带 native stub 和 platform cfg，会把平台分派拖进 core；`Path` 也只是 `String` 的包装，`@fs` 只收 `String`。所以 core 里保持 `String`；`FileSource` 以后真要做 `join` / `normalize` 再在包内用 `Path`。
> - 环境变量和命令行都不是「字节 + 格式」，类型推断没法交给 `Format`。推断规则放进 core 的 `Value::from_literal`，两个包共用一份：`true` / `false` → `Bool`，整数 → `Int64`（超出范围报错），带小数点或指数 → `Float`，其余 → 字符串。dotenv 的推断没并过来，因为它要按行号报错，合并会丢掉行号。
> - `Config::attach_origin` 只补没有 site 的节点。`EnvSite` / `CliSite` 在 `collect()` 里建好「路径 → 原始名字」索引，整层共用一个 site；表节点也落在这个 site 上，`describe` 查不到时退回 `env:前缀*` / `cli:args`。
> - `EnvSource` 只读指定前缀；`_` 和 `.` 都算层级，名字转小写。标量占了层级名、或两个变量落到同一个路径时报 `ParseError` 并点名两个变量——按 Map 遍历顺序猜赢家会让结果随平台变。变量名排序后才处理，保证同一份环境每次结果一致。
> - 环境变量的大小写冲突在 Windows 上测不出来：系统本身不区分大小写，`set_env_var` 会直接覆盖同名变量。碰撞检测仍在代码里，用白盒测试直接喂 `assign` 验证。
> - `CliSource` 的取值风格必须二选一：`Equals` 只认 `--key=value`，`Separate` 只认 `--key value`，不在一个来源里混用——混着支持会让 `--flag positional` 这种写法没法解释。短选项必须先登记，重复参数用 `with_array` 显式声明，位置参数用 `with_positional` 按「非选项参数」的顺序映射；解析规则和错误边界见 [cli-args.zh.md](../design/cli-args.zh.md)。
> - 命令行标签只写参数名（`cli:--db-password`），不写值：密码不该因为来源追踪漏进日志。
> - 新增的依赖 `moonbitlang/x` 手写进 `moon.mod`，没用 `moon add`（本仓库的约定）。
>
> 2026-11 #18 改了环境变量的默认行为：只有 `.` 分层，其它分隔符要 `with_separator`
> 显式开启。

## 15. 第三方解析器放进独立模块，不只是独立包

状态：生效（取代 #12 的包放置）｜影响：design/sources.md、design/extract.md、plan/roadmap.md

> **2026-11：TOML、YAML、XML、CBOR 和 serde 移进 `MuVirus/moonfig-*` 模块，
> 根模块只剩 `moonbitlang/x`。**
>
> - MoonBit 的模块依赖是这个模块所有 package 依赖的并集，没有可选依赖或特性
>   开关。适配器只作为 `MuVirus/moonfig` 下的包时，所有用户都会下载所有解析器，
>   无论用不用。拆分后 `moon tree` 实测：根模块只解析到 `moonbitlang/x`，
>   `MuVirus/moonfig-toml` 才拉 `moonbit-community/toml` 和 `bobzhang/lexer`
>   ——隔离是真的，不是改个包名。
> - 目录形状照 `Milky2018/wasmoon`：仓库根是纯 `moon.work` workspace，本身不是
>   模块，所有模块都在 `modules/` 下——`modules/moonfig`（`MuVirus/moonfig`），
>   每个适配器一个 `modules/moonfig-<name>/`（`-toml`、`-yaml`、`-xml`、
>   `-cbor`、`-serde`），`examples/`、`benchmarks/` 作为放可运行代码的 workspace
>   成员。根目录没有模块，成员源码不会混进主模块的发布包，也不需要
>   `.moonignore`；package 路径相对模块根，把模块挪进 `modules/` 不改变任何 import。
> - serde 不是格式——它消费 `Value` 而不产出 `Value`——所以 `serde_bridge` 在
>   `modules/moonfig-serde/`，和四个格式模块平级，不放在它们里面。根 README 仍
>   留在仓库根做 GitHub 首页；主模块另外带自己的 `README.mbt.md` 供 mooncakes
>   页面使用。
> - 代价：import 路径变了。`MuVirus/moonfig/core/format/toml_format` 变成
>   `MuVirus/moonfig-toml/toml_format`（yaml、xml、cbor 同理），
>   `MuVirus/moonfig/serde_bridge` 变成 `MuVirus/moonfig-serde/serde_bridge`，
>   用户需要 `moon add` 对应模块。CI 对 `examples/serde_extract` 跑 serde
>   生成器的路径不变。

## 18. 环境变量分隔符改为显式开启

状态：生效（取代 #7 的环境变量分隔符）｜影响：design/sources.md、guides/layer-sources.md

> **2026-11：`EnvSource` 原来默认把 `_` 和 `.` 都当层级。** 这让
> `APP_DB_PORT` → `db.port`，但也让键名里没法出现字面 `_`，并且把
> `APP_LOG_LEVEL` 这类平铺名字都变成了嵌套路径。config-rs 和 figment 默认都不
> 拆（config-rs 的 `separator` 默认不做替换；figment 不调 `.split(...)` 就不
> 拆），下划线嵌套在两边都是显式开启。
>
> 结论：`.` 始终分层；`with_separator` 再加一个字面分隔符，默认 `""`。
> `with_separator("_")` 得到旧的 `APP_DB_PORT` → `db.port`；
> `with_separator("__")` 按双下划线分层、单个 `_` 留在键名里
> （`APP_DB__HOST_NAME` → `db.host_name`）。多字符分隔符按字面从左到右、
> 不重叠地匹配。冲突检测、`EnvSite` 来源标签和严格的 `from_literal` 解析都不变。
>
> 代价：不开 `with_separator` 时，`APP_DB_PORT` 是平铺的 `db_port`。依赖 `_`
> 嵌套的代码要补 `.with_separator("_")`。这是破坏性的默认改动，需要写进发布
> 说明；键名本身含下划线时，推荐用 `with_separator("__")`。
