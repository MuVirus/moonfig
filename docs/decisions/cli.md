# Command-line decisions

## 16. Long switches may be registered

Status: partially superseded (#17 changes the value boundary) | Affects: design/cli-args.md, guides/layer-sources.md

> **Measured 2026-11: under `Separate`, `--debug simulate` sets
> `debug = "simulate"` and `simulate` never reaches the positional table.**
> The style decides how a long option is split, and `Separate` always takes the
> next argument as the value, so a boolean followed by a positional must be
> distinguishable before parsing. `with_long_flag` records that a long option
> is a switch: in both styles it takes no value, and it may land on another key
> (`--verbose` → `log.verbose`). A registered switch rejects `--key=value` the
> same way `with_short_flag` rejects `-v=false`, so false has one spelling,
> `--no-key`.
>
> Cost: two spellings of a boolean now exist — an unregistered `--key` still
> takes the next argument under `Separate`, while a registered one never does.
> Only switches are registrable; long options that take a value still need no
> registry, because each style already says where the value is. Registration
> matches the whole name before the `no-` prefix, so a flag literally named
> `no-cache` shadows the negation of `cache`.
>
> 2026-11 #17 narrows the boundary: under `Separate`, an argument starting with
> `-` is a value only when it looks like a negative number.

## 17. `Separate` takes negative numbers as values

Status: active (supersedes #16's value boundary) | Affects: design/cli-args.md, guides/layer-sources.md

> **Measured 2026-11: under `Separate`, `--port -1` used to give
> `port = true` and drop `-1` without an error.** The next argument counted as a
> value only when it did not start with `-`, so every negative number looked like
> another option; `-1` then went down the short-option path and vanished because
> `1` was not registered. That is silent, and worse than a `ParseError`.
>
> Other parsers hit the same ambiguity. clap exposes it per argument as
> `allow_negative_numbers` / `allow_hyphen_values`; Python `argparse` treats `-1`
> as a positional when it looks like a negative number; Go `flag` takes the next
> token unconditionally. The common default is "negative numbers are values,
> other hyphen strings are options".
>
> Conclusion: `CliHyphenValues::{Never, NegativeNumbers, Always}`, default
> `NegativeNumbers`, switched with `with_hyphen_values`. A lone `-` is always a
> value and `--` is always the terminator, whatever the policy. `Always` restores
> "the value is the next token" for `--pattern -x`, at the documented cost of
> swallowing the next option; `Never` restores the old boundary.
>
> Cost: the check is the shape "`-` followed by a digit", not a full number
> parse, so `-1abc` is also taken as a value. A registered flag still leaves a
> following `-1` to the short-option path, where unregistered names stay ignored;
> this does not turn unknown short options into errors.
