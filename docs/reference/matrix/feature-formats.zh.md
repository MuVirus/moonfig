# 格式

> 各格式的读 / 写 / 位置 / 边角行为。状态：`full` / `partial` / `planned`。
> 验收：[source-api](../source-api.zh.md)。

## JSON

- **读**
  - 状态：full
  - 内置解析器，把 JSON 解析成 `Value`。
  - 记录原文位置。
- **写**
  - 状态：full
  - `Value::to_json_text`。
  - 字节写成整数数组。

## TOML

- **读**
  - 状态：full
  - 通过 `moonfig-toml` 模块。
- **写**
  - 状态：partial
  - `to_toml_text`。
  - 字节写成整数数组；null 写成空字符串。

## YAML

- **读**
  - 状态：full
  - 通过 `moonfig-yaml` 模块。
- **写**
  - 状态：partial
  - `to_yaml_text`。
  - 字节写成整数数组。

## XML

- **读**
  - 状态：full
  - 支持属性、CDATA 与命名空间。
- **写**
  - 状态：planned
  - 未实现。

## INI 与 `.env`

- **INI 读**
  - 状态：full
  - 把 INI 解析成 `Value`。
- **INI 写**
  - 状态：planned
  - 未实现。
- **`.env` 读**
  - 状态：full
  - 把 dotenv 键值解析成 `Value`。
- **`.env` 写**
  - 状态：planned
  - 未实现。

## CBOR

- **读**
  - 状态：full
  - 通过 `moonfig-cbor` 模块。
- **写**
  - 状态：planned
  - 未实现。

## 跨格式行为

- **原文位置**
  - 状态：partial
  - JSON 记录位置；其它格式还没有。
- **大整数**
  - 状态：partial
  - JSON 通过 `Int64Text` 精确保留。
- **字节值**
  - 状态：partial
  - 写成整数数组；不能还原类型。
