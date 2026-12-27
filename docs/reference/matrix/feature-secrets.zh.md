# 敏感值加密与脱敏

> 敏感值功能面：算法、令牌格式、密钥来源、敏感规则、值覆盖、来源集成、来源与
> 错误脱敏。状态：`full` / `partial` / `planned`。核心是可选模块
> `moonfig-secrets`。验收：[secrets-api](../secrets-api.zh.md)、
> [测试](../../../modules/moonfig-secrets/secrets/secrets_test.mbt)。

## 加密套件

- **ChaCha20**
  - 状态：full
  - RFC 8439 流加密算法，用来加密敏感值。
- **HMAC-SHA256 认证**
  - 状态：full
  - 先加密后 MAC；标签常量时间比较。
- **HMAC-SHA256 子密钥派生**
  - 状态：full
  - 从主密钥派生独立的加密子密钥与认证子密钥。
- **每次加密新 nonce**
  - 状态：full
  - 12 字节系统随机；失败报错，不退回弱随机。
- **运行时算法选择**
  - 状态：planned
  - 只有一个套件；多算法之间选择未做。

## 令牌格式

- **`moonfig:v1:` 前缀**
  - 状态：full
  - 当前令牌格式版本；以后换算法会起新前缀，旧令牌仍可读。
  - 载荷是 URL-safe base64（无填充）的 nonce ‖ tag ‖ 密文。
- **类型标记**
  - 状态：full
  - 加密首字节：`s` 字符串、`b` 字节、`j` JSON 标量。

## 密钥

- **`SecretKey::from_bytes`**
  - 状态：full
  - 原始密钥，必须 32 字节。
- **`SecretKey::from_base64`**
  - 状态：full
  - URL-safe base64。
- **`SecretKey::from_env`**
  - 状态：full
  - 读环境变量；错误只写变量名。
- **`SecretKey::random`**
  - 状态：full
  - 系统随机源。
- **`Show` 脱敏**
  - 状态：full
  - 恒打印 `SecretKey(<redacted>)`。
- **密钥轮换**
  - 状态：planned
  - 每个来源单密钥；多密钥解密 / 重加密未做。
- **外部 KMS / Vault 提供方**
  - 状态：planned
  - 属于远程 Tier 3。

## 敏感规则

- **精确路径**
  - 状态：full
  - `db.password`。
- **通配符 `*` / `a.*`**
  - 状态：full
  - `*` 命中全部；`a.*` 命中 `a.` 下所有路径。
- **容器命中**
  - 状态：full
  - 精确命中表/数组时其下所有叶子都加密。

## 值覆盖

- **字符串**
  - 状态：full
  - 直接加密。
- **字节**
  - 状态：full
  - 直接加密。
- **整数 / 浮点 / 布尔 / null**
  - 状态：full
  - 按 JSON 文本加密，解密时还原。
- **表/数组结构**
  - 状态：full
  - 表键与普通字段保持明文。

## 写回

- **JSON / TOML / YAML**
  - 状态：full
  - 令牌是普通字符串值，原样写出。

## 来源集成

- **`SecretSource` 透明解密**
  - 状态：full
  - 在 `collect` 中解密令牌。
- **getter 读明文**
  - 状态：full
  - 用 `SecretSource` 构建的 `Config` 返回明文。
- **热更新轮询**
  - 状态：full
  - `kind` / `raw_locator` 透传内层来源。

## 脱敏

- **敏感路径来源标签**
  - 状态：full
  - 标签 `secret:redacted`；位置透传；locator 隐藏。
- **普通路径来源标签**
  - 状态：full
  - 保留内层来源标签。
- **错密钥 / 篡改 / 坏令牌错误**
  - 状态：full
  - `InvalidValue(path, "a valid encrypted secret", detail)`；不含密钥、明文或密文。
- **内层来源错误**
  - 状态：full
  - 重新抛出前脱敏令牌正文。
- **令牌遮蔽**
  - 状态：full
  - `redact_text` 把令牌正文替换成 `[REDACTED]`。
- **已知敏感串遮蔽**
  - 状态：full
  - `redact_text` 替换字面敏感字符串。
