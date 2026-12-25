///|
test "file fetcher feeds a RemoteSource from a mirrored file" {
  let path = "tmp_moonfig_remote_mirror.json"
  @fs.write_string_to_file(path, "{\"a\": 7}") catch {
    _ => fail("write mirror failed")
  }
  let source = @remote_source.RemoteSource::new(
    "https://example/app.json",
    @json_format.JsonFormat::new(),
    @file_source.FileFetcher::new(path),
  )
  let cfg = @config.Config::new().add(source).build()
  assert_eq(cfg.get_int("a"), 7L)
  @fs.remove_file(path) catch {
    _ => ()
  }
}
