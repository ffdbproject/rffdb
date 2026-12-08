test_that("ffdb_unwrap_proxy_url extracts direct URLs", {
  proxied <- "https://ffdb.bd/api/image-proxy/tiger.jpg?url=https%3A%2F%2Fupload.wikimedia.org%2Ftiger.jpg"
  expect_equal(ffdb_unwrap_proxy_url(proxied), "https://upload.wikimedia.org/tiger.jpg")
  expect_equal(ffdb_unwrap_proxy_url("https://upload.wikimedia.org/tiger.jpg"), "https://upload.wikimedia.org/tiger.jpg")
})

test_that("ffdb_clear_cache handles empty or missing cache directory", {
  tmp <- tempfile("rffdb-cache-")
  expect_equal(ffdb_clear_cache(tmp), 0L)
})
