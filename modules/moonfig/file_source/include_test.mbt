///|
test "include_config merges includes below the main file" {
  let main = "tmp_moonfig_include_main.json"
  let base_path = "tmp_moonfig_include_base.json"
  @fs.write_string_to_file(base_path, "{\"a\": 1, \"b\": 2}") catch {
    _ => fail("write base file failed")
  }
  @fs.write_string_to_file(main, "{\"include\": \"\{base_path}\", \"b\": 3}") catch {
    _ => fail("write main file failed")
  }
  let cfg = @file_source.include_config(main, @json_format.JsonFormat::new())
  assert_eq(cfg.get_int("a"), 1L)
  assert_eq(cfg.get_int("b"), 3L)
  @fs.remove_file(main) catch {
    _ => ()
  }
  @fs.remove_file(base_path) catch {
    _ => ()
  }
}

///|
test "include_config accepts an include array" {
  let main = "tmp_moonfig_inc_arr_main.json"
  let base1 = "tmp_moonfig_inc_arr_b1.json"
  let base2 = "tmp_moonfig_inc_arr_b2.json"
  @fs.write_string_to_file(base1, "{\"a\": 1}") catch {
    _ => fail("write b1 failed")
  }
  @fs.write_string_to_file(base2, "{\"b\": 2}") catch {
    _ => fail("write b2 failed")
  }
  @fs.write_string_to_file(
    main,
    "{\"include\": [\"\{base1}\", \"\{base2}\"], \"b\": 3}",
  ) catch {
    _ => fail("write main failed")
  }
  let cfg = @file_source.include_config(main, @json_format.JsonFormat::new())
  assert_eq(cfg.get_int("a"), 1L)
  assert_eq(cfg.get_int("b"), 3L)
  @fs.remove_file(main) catch {
    _ => ()
  }
  @fs.remove_file(base1) catch {
    _ => ()
  }
  @fs.remove_file(base2) catch {
    _ => ()
  }
}

///|
test "include_config works without an include key" {
  let main = "tmp_moonfig_inc_none.json"
  @fs.write_string_to_file(main, "{\"a\": 1}") catch {
    _ => fail("write failed")
  }
  let cfg = @file_source.include_config(main, @json_format.JsonFormat::new())
  assert_eq(cfg.get_int("a"), 1L)
  @fs.remove_file(main) catch {
    _ => ()
  }
}

///|
test "include_config rejects a non-string include entry" {
  let main = "tmp_moonfig_inc_bad.json"
  @fs.write_string_to_file(main, "{\"include\": [1]}") catch {
    _ => fail("write failed")
  }
  try {
    ignore(@file_source.include_config(main, @json_format.JsonFormat::new()))
    fail("expected a type error")
  } catch {
    _ => ()
  }
  @fs.remove_file(main) catch {
    _ => ()
  }
}
