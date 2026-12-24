///|
/// 脚本 / CLI 的一键入口：一张 `Spec` 同时驱动 CLI 形状、默认值、校验和
/// `--help`，不用再单独维护一份 `CliSource` 注册表。
///
/// 目标用法（在 moonx 脚本里）：
///
/// ```text
/// let app = @quick.load(spec)        // 读 argv、补默认值、校验
/// let port = app.get_int("db.port")  // --db.port=6543 生效
/// ```

///|
/// 命中 `-h` / `--help` 时打印帮助并退出（退出码 0）。
fn maybe_help(spec : @config.Spec, args : Array[String]) -> Unit {
  let mut i = 1
  while i < args.length() {
    let arg = args[i]
    if arg == "--help" || arg == "-h" {
      println(spec.to_cli_help())
      @env.exit(0)
    }
    i += 1
  }
}

///|
/// 可测试入口：用给定 argv 构建配置，不读进程参数、不退出。
/// `program_name=true` 时跳过第 0 个元素（可执行文件名 / 脚本名）。
pub fn build(
  spec : @config.Spec,
  args : Array[String],
  program_name : Bool,
) -> @config.Config raise @config.ConfigError {
  let cfg = @config.Config::new()
    .add(@config.MemorySource::new(spec.defaults()))
    .add(@cli.CliSource::from_spec_args(spec, args, program_name))
    .build()
  cfg.validate(spec.rules())
  cfg
}

///|
/// 同 `build`，额外把带 `prefix` 的环境变量作为一层（低于 CLI、高于默认值）。
pub fn build_with_env(
  spec : @config.Spec,
  args : Array[String],
  program_name : Bool,
  prefix : String,
) -> @config.Config raise @config.ConfigError {
  let cfg = @config.Config::new()
    .add(@config.MemorySource::new(spec.defaults()))
    .add(@envsrc.EnvSource::new(prefix))
    .add(@cli.CliSource::from_spec_args(spec, args, program_name))
    .build()
  cfg.validate(spec.rules())
  cfg
}

///|
/// 读进程 argv 构建配置；命中 `--help` / `-h` 打印帮助并退出。
pub fn load(spec : @config.Spec) -> @config.Config raise @config.ConfigError {
  let args = @env.args()
  maybe_help(spec, args)
  build(spec, args, true)
}

///|
/// 同 `load`，并叠加带 `prefix` 的环境变量层。
pub fn load_with_env(
  spec : @config.Spec,
  prefix : String,
) -> @config.Config raise @config.ConfigError {
  let args = @env.args()
  maybe_help(spec, args)
  build_with_env(spec, args, true, prefix)
}

///|
/// 同 `load`，但额外处理 `--version` / `-V`：打印 `version` 并退出 0。
pub fn load_versioned(
  spec : @config.Spec,
  version : String,
) -> @config.Config raise @config.ConfigError {
  let args = @env.args()
  let mut i = 1
  while i < args.length() {
    let arg = args[i]
    if arg == "--version" || arg == "-V" {
      println(version)
      @env.exit(0)
    }
    i += 1
  }
  maybe_help(spec, args)
  build(spec, args, true)
}
