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

///|
async test "fetch_http works end to end against a local server" {
  @async.with_task_group <| group => {
    let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
    let port = server.addr.port()
    let seen_auth = Ref(false)
    let seen_etag = Ref(false)
    group.spawn_bg(no_wait=true) <| () => {
      defer server.close()
      server.run_forever() <| ((request, _, conn) => {
        if request.headers.get(@http.CaseInsensitiveString("Authorization")) ==
          Some("Bearer t0ken") {
          seen_auth.val = true
        }
        let headers : Map[@http.CaseInsensitiveString, String] = Map([])
        headers[@http.CaseInsensitiveString("ETag")] = "v1"
        if request.headers.get(@http.CaseInsensitiveString("If-None-Match")) ==
          Some("v1") {
          seen_etag.val = true
          conn.send_response(304, "Not Modified", extra_headers=headers)
        } else {
          conn.send_response(200, "OK", extra_headers=headers)
          conn.write_string("{\"a\": 1}")
        }
        conn.end_response()
      })
    }
    let url = "http://127.0.0.1:\{port}/a.json"
    let first = fetch_http(url, None, [("Authorization", "Bearer t0ken")])
    assert_false(first.not_modified)
    assert_eq(first.etag, Some("v1"))
    let second = fetch_http(url, Some("v1"), [("Authorization", "Bearer t0ken")])
    assert_true(second.not_modified)
    assert_eq(second.etag, Some("v1"))
    let value = load_http_value(url, @jsonfmt.JsonFormat::new(), None, [])
    assert_eq(value.to_json_text(), "{\"a\":1}")
    assert_true(seen_auth.val)
    assert_true(seen_etag.val)
  }
}

///|
async test "fetch_http times out against a slow server" {
  @async.with_task_group <| group => {
    let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
    let port = server.addr.port()
    group.spawn_bg(no_wait=true) <| () => {
      defer server.close()
      server.run_forever() <| ((_, _, conn) => {
        @async.sleep(2000)
        conn.send_response(200, "OK")
        conn.end_response()
      })
    }
    let message = try {
      ignore(
        fetch_http("http://127.0.0.1:\{port}/slow", None, [], timeout_ms=50),
      )
      "no error"
    } catch {
      error => error.to_string()
    }
    assert_true(message.contains("timed out"))
  }
}
