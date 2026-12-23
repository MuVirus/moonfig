# 命令行决策

## 16. 长选项布尔开关可以登记

状态：部分被取代（#17 改了取值边界）｜影响：design/cli-args.md、guides/layer-sources.md

> **2026-11 实测：`Separate` 下 `--debug simulate` 得到 `debug = "simulate"`，
> `simulate` 根本进不了位置参数表。**
> 风格决定长选项怎么切分，`Separate` 永远拿下一个参数当值，所以「布尔后面跟着
> 位置参数」必须在解析前就能区分。`with_long_flag` 记录某个长选项是开关：两种
> 风格下都不取值，还可以落到别的路径（`--verbose` → `log.verbose`）。登记过的
> 开关写 `--key=value` 报错，和 `with_short_flag` 拒绝 `-v=false` 同理，false 只有
> `--no-key` 一种写法。
>
> 代价：布尔从此有两种写法——没登记的 `--key` 在 `Separate` 下仍会吃掉下一个
> 参数，登记过的不会。只有开关可以登记；收值的长选项仍然不用登记，因为每种风格
> 本来就说清了值在哪。匹配时整名优先于 `no-` 前缀，所以叫 `no-cache` 的开关会
> 盖住 `cache` 的取反写法。
>
> 2026-11 #17 收窄了边界：`Separate` 下以 `-` 开头的参数，只有像负数时才算值。

## 17. `Separate` 下负数当值

状态：生效（取代 #16 的取值边界）｜影响：design/cli-args.md、guides/layer-sources.md

> **2026-11 实测：`Separate` 下 `--port -1` 曾经得到 `port = true`，`-1` 被
> 无声丢掉。** 下一个参数只有不以 `-` 开头才算值，负数看起来都像另一个选项；
> `-1` 随后走进短选项解析，因为没登记过 `1` 而被忽略。静默丢值比报
> `ParseError` 更糟。
>
> 其他解析器也碰到同样的歧义。clap 把它做成 per-argument 的
> `allow_negative_numbers` / `allow_hyphen_values`；Python `argparse` 在参数
> 像负数时把它当位置参数；Go `flag` 无条件取下一个 token。共同的安全默认是
> 「负数是值，其它 `-` 开头的是选项」。
>
> 结论：`CliHyphenValues::{Never, NegativeNumbers, Always}`，默认
> `NegativeNumbers`，用 `with_hyphen_values` 切换。单独一个 `-` 始终是值，
> `--` 始终是终止符，任何策略下都不变。`Always` 恢复「下一个 token 就是值」，
> 支持 `--pattern -x`，代价是文档里写明的吞掉下一个选项；`Never` 恢复旧边界。
>
> 代价：判断只看形状「`-` 后面紧跟数字」，不完整解析数字，所以 `-1abc` 也会
> 被当成值。登记成开关后，后面的 `-1` 仍会落到短选项解析，未登记的名字继续
> 忽略；这次不把未知短选项改成报错。
