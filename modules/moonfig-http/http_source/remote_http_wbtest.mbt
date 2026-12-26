///|
fn headers_of(
  pairs : Array[(String, String)],
) -> Map[@http.CaseInsensitiveString, String] {
  let map : Map[@http.CaseInsensitiveString, String] = Map([], capacity=0)
  for pair in pairs {
    map[@http.CaseInsensitiveString(pair.0)] = pair.1
  }
  map
}

///|
test "classify maps a 200 with an etag" {
  let response = classify(
    "http://x/a.json",
    None,
    200,
    headers_of([("ETag", "v1")]),
    b"{\"a\": 1}",
  )
  assert_false(response.not_modified)
  assert_eq(response.etag, Some("v1"))
  assert_true(response.bytes.length() > 0)
}

///|
test "classify maps 304 to not-modified and keeps the sent etag" {
  let response = classify(
    "http://x/a.json",
    Some("v0"),
    304,
    headers_of([]),
    b"",
  )
  assert_true(response.not_modified)
  assert_eq(response.etag, Some("v0"))
}

///|
test "classify raises on a non-2xx status" {
  try {
    ignore(classify("http://x/a.json", None, 500, headers_of([]), b""))
    fail("expected an HTTP error")
  } catch {
    _ => ()
  }
}
