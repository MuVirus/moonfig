// Blackbox tests for hot-reload snapshots.

///|
/// 测试用来源：内容放在一个共享array里，`poll` 能看到变化
struct MutableSource {
  bytes : Array[String]
}

///|
fn MutableSource::new(bytes : Array[String]) -> MutableSource {
  { bytes, }
}

///|
impl @config.Locator for MutableSource with fn read(self : MutableSource) -> Bytes raise @config.ConfigError {
  @utf8.encode(self.bytes[0])
}

///|
impl @config.OriginSite for MutableSource with fn kind(_ : MutableSource) -> @config.SourceKind {
  @config.SourceKind::File
}

///|
impl @config.OriginSite for MutableSource with fn describe(
  _ : MutableSource,
  _ : @config.KeyPath,
) -> String {
  "file:mutable"
}

///|
impl @config.OriginSite for MutableSource with fn locator(self : MutableSource) -> &@config.Locator? {
  Some(self as &@config.Locator)
}

///|
impl @config.Source for MutableSource with fn kind(_ : MutableSource) -> @config.SourceKind {
  @config.SourceKind::File
}

///|
impl @config.Source for MutableSource with fn raw_locator(self : MutableSource) -> &@config.Locator? {
  Some(self as &@config.Locator)
}

///|
impl @config.Source for MutableSource with fn collect(self : MutableSource) -> @config.Layer raise @config.ConfigError {
  let text = self.bytes[0]
  if text == "bad" {
    raise @config.ConfigError::ParseError("bad config", None)
  }
  @config.Layer::new(
    @config.Value::table({ "text": @config.Value::str(text) }),
    Some(self as &@config.OriginSite),
  )
}

///|
test "build_live keeps a snapshot and reload replaces it" {
  let state = ["one"]
  let live = @config.Config::new().add(MutableSource::new(state)).build_live()
  assert_eq(live.current().get_string("text"), "one")
  state[0] = "two"
  // current() 不会自己变，轮询才发现
  assert_eq(live.current().get_string("text"), "one")
  assert_true(live.poll())
  assert_eq(live.current().get_string("text"), "two")
  // 内容没变就不 reload
  assert_false(live.poll())
}

///|
test "declared strategies survive reload" {
  let file = @config.MemorySource::new(
    @config.Value::table({
      "set": @config.Value::array([@config.Value::str("a")]),
    }),
  )
  let cli = @config.MemorySource::new(
    @config.Value::table({
      "set": @config.Value::array([@config.Value::str("b")]),
    }),
  )
  let live = @config.Config::new()
    .add(file)
    .add(cli)
    .with_strategy("set", @config.MergeStrategy::Append)
    .build_live()
  assert_eq(
    live.current().get_value("set"),
    @config.Value::array([@config.Value::str("a"), @config.Value::str("b")]),
  )
  live.reload()
  assert_eq(
    live.current().get_value("set"),
    @config.Value::array([@config.Value::str("a"), @config.Value::str("b")]),
  )
}

///|
test "a failed reload keeps the old snapshot" {
  let state = ["one"]
  let live = @config.Config::new().add(MutableSource::new(state)).build_live()
  state[0] = "bad"
  let error = try {
    ignore(live.poll())
    None
  } catch {
    e => Some(e)
  }
  assert_true(error is Some(@config.ConfigError::ParseError(_)))
  assert_eq(live.current().get_string("text"), "one")
  // 修好以后再轮询一次，新值才进来
  state[0] = "two"
  assert_true(live.poll())
  assert_eq(live.current().get_string("text"), "two")
}

///|
test "poll tracks file sources even when their keys are overridden" {
  let base = MutableSource::new(["base"])
  let top = MutableSource::new(["top"])
  let live = @config.Config::new().add(base).add(top).build_live()
  assert_eq(live.current().get_string("text"), "top")
  base.bytes[0] = "base-changed"
  // base 的键被 top 覆盖了，来源树里看不到 base，但它仍然是文件来源
  assert_true(live.poll())
  assert_eq(live.current().get_string("text"), "top")
}

///|
/// 位置随重载重建：collect 重新跑，位置表跟新内容走
struct MutableTracedSource {
  cells : Array[String]
}

///|
impl @config.Locator for MutableTracedSource with fn read(
  self : MutableTracedSource,
) -> Bytes raise @config.ConfigError {
  @utf8.encode(self.cells[0])
}

///|
impl @config.Source for MutableTracedSource with fn collect(
  self : MutableTracedSource,
) -> @config.Layer {
  let text = self.cells[0]
  let positions : Map[String, @config.SourcePosition] = Map([])
  positions["text"] = @config.SourcePosition::Text(
    if text == "one" {
      7
    } else {
      9
    },
    None,
  )
  @config.Layer::new(
    @config.Value::table({ "text": @config.Value::str(text) }),
    Some(
      TracedSite::{ label: "file:mutable", positions, } as &@config.OriginSite,
    ),
  )
}

///|
impl @config.Source for MutableTracedSource with fn kind(
  _ : MutableTracedSource,
) -> @config.SourceKind {
  @config.SourceKind::File
}

///|
impl @config.Source for MutableTracedSource with fn raw_locator(
  self : MutableTracedSource,
) -> &@config.Locator? {
  Some(self as &@config.Locator)
}

///|
test "reload rebuilds positions" {
  let state = ["one"]
  let live = @config.Config::new()
    .add(MutableTracedSource::{ cells: state, })
    .build_live()
  assert_eq(
    live.current().position_of("text"),
    Some(@config.SourcePosition::Text(7, None)),
  )
  state[0] = "two"
  assert_true(live.poll())
  assert_eq(
    live.current().position_of("text"),
    Some(@config.SourcePosition::Text(9, None)),
  )
}

///|
test "reload applies validation before replacing the snapshot" {
  let live = @config.Config::new()
    .add(
      @config.MemorySource::new(
        @config.Value::table({ "port": @config.Value::int(70000L) }),
      ),
    )
    .build_live()
  let error = try {
    live.reload(rules=[@config.Rule::int_range("port", 1L, 65535L)])
    None
  } catch {
    e => Some(e)
  }
  assert_true(error is Some(@config.ConfigError::InvalidValue(_, _, _)))
  assert_eq(live.current().get_int("port"), 70000L)
}

///|
/// 警告级规则不阻塞重载，快照照常替换；错误级规则照旧拦
test "reload ignores warning-severity failures" {
  let live = @config.Config::new()
    .add(
      @config.MemorySource::new(
        @config.Value::table({
          "db": @config.Value::table({
            "port": @config.Value::int(5432L),
            "extra": @config.Value::bool(true),
          }),
        }),
      ),
    )
    .build_live()
  live.reload(rules=[
    @config.Rule::allowed_keys("db", ["port"]).with_severity(
      @config.Severity::Warning,
    ),
  ])
  assert_eq(live.current().get_int("db.port"), 5432L)
  let error = try {
    live.reload(rules=[@config.Rule::int_range("db.port", 1L, 100L)])
    None
  } catch {
    e => Some(e)
  }
  assert_true(error is Some(@config.ConfigError::InvalidValue(_, _, _)))
  assert_eq(live.current().get_int("db.port"), 5432L)
}
