# moonfig-secrets

Optional secrets module for [MuVirus/moonfig](https://github.com/MuVirus/moonfig).

It encrypts selected config values into token strings before write-back, decrypts
them when a source is read (so ordinary getters see plaintext), hides sensitive
origins, and never echoes secrets in errors.

This lives in its own module so that `moon add MuVirus/moonfig` keeps its
zero-dependency core.

[中文](README.zh.md)

## Install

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
// write stored.to_json_text() to disk
let sealed_source = @secrets.SecretSource::new(
  @config.StringSource::new(stored.to_json_text(), @jsonfmt.JsonFormat::new()),
  key,
  patterns,
)
let loaded = @config.Config::new().add(sealed_source).build()
```

`seal_value` replaces sensitive leaves with `moonfig:v1:` tokens; `unseal_value`
or `SecretSource` restores the original values (strings, bytes, numbers,
booleans). See [secrets-api](../../docs/reference/secrets-api.md) for the full
surface and error rules.

## Links

- [Documentation](https://github.com/MuVirus/moonfig/tree/main/docs)
- [Issues](https://github.com/MuVirus/moonfig/issues)
