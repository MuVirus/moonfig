///|
/// 合并性能：N 个 MemorySource 叠在一起再 build。
///
/// 运行：`moon bench --release benchmarks`

///|
fn layer() -> @config.Value {
  @config.Value::table({
    "db": @config.Value::table({
      "host": @config.Value::str("localhost"),
      "port": @config.Value::int(5432L),
    }),
    "debug": @config.Value::bool(false),
  })
}

///|
fn build_layers(count : Int32) -> @config.Config {
  let mut cfg = @config.Config::new()
  let mut i = 0
  while i < count {
    cfg = cfg.add(@config.MemorySource::new(layer()))
    i = i + 1
  }
  cfg.build() catch {
    _ => abort("bad merge benchmark fixture")
  }
}

///|
test "bench merge: 8 layers" (it : @bench.T) {
  it.bench(fn() {
    let cfg = build_layers(8)
    it.keep(cfg.get_int("db.port") catch { _ => 0L })
  })
}
