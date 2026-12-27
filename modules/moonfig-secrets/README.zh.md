# moonfig-secrets

[MuVirus/moonfig](https://github.com/MuVirus/moonfig) 的可选密钥模块。

它把指定的配置值在写回前加密成令牌字符串，在来源读取时解密（普通 getter 读到的
是明文），敏感路径的来源标签脱敏，并保证错误信息不回显密钥或密文。

独立成模块，让 `moon add MuVirus/moonfig` 的核心仍然保持零依赖。

[English](README.md)

## 安装

```sh
moon add MuVirus/moonfig-secrets
```

```moonbit
import {
  "MuVirus/moonfig/core" @config,
  "MuVirus/moonfig/core/format/json_format" @jsonfmt,
  "MuVirus/moonfig-secrets/secrets" @secrets,
}

let key = @secrets.SecretKey::from_env("APP_CONFIG_KEY")
let patterns = ["db.password", "api.*"]
let plain = @config.Config::new().add(plain_source).build()
let stored = @secrets.seal_value(plain.value, key, patterns)
// 把 stored.to_json_text() 写到磁盘
let sealed_source = @secrets.SecretSource::new(
  @config.StringSource::new(stored.to_json_text(), @jsonfmt.JsonFormat::new()),
  key,
  patterns,
)
let loaded = @config.Config::new().add(sealed_source).build()
```

`seal_value` 把敏感叶子替换成 `moonfig:v1:` 令牌；`unseal_value` 或
`SecretSource` 还原原值（字符串、字节、数字、布尔）。完整接口与错误规则见
[secrets-api](../../docs/reference/secrets-api.zh.md)。

## 链接

- [文档](https://github.com/MuVirus/moonfig/tree/main/docs)
- [问题反馈](https://github.com/MuVirus/moonfig/issues)
