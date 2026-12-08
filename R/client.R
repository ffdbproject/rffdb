# HTTP client, throttling, and media URL normalization for rffdb

.ffdb_default_base_url <- "https://ffdb.bd/api"
.ffdb_user_agent <- "rffdb/0.1.0 (+https://ffdb.bd)"

#' Unwrap any /api/image-proxy URL to return the direct external source URL
#'
#' @param url Character scalar URL.
#' @return Direct URL string.
#' @export
ffdb_unwrap_proxy_url <- function(url) {
  if (is.null(url) || !is.character(url) || length(url) == 0L || is.na(url)) {
    return(url)
  }
  if (!grepl("/image-proxy", url, fixed = TRUE)) {
    return(url)
  }
  m <- regmatches(url, regexpr("[?&]url=([^&]+)", url))
  if (length(m) == 1L && nzchar(m)) {
    encoded <- sub("^[?&]url=", "", m)
    return(utils::URLdecode(encoded))
  }
  url
}

ffdb_normalize_media <- function(record) {
  if (!is.list(record)) return(record)
  if (!is.null(record$primary_image)) {
    record$primary_image <- ffdb_unwrap_proxy_url(record$primary_image)
  }
  if (is.list(record$images)) {
    record$images <- lapply(record$images, function(img) {
      if (is.list(img)) {
        if (!is.null(img$image_url)) img$image_url <- ffdb_unwrap_proxy_url(img$image_url)
        if (!is.null(img$thumbnail_url)) img$thumbnail_url <- ffdb_unwrap_proxy_url(img$thumbnail_url)
      }
      img
    })
  }
  record
}

ffdb_throttle <- function(min_interval = 0.35) {
  if (is.null(min_interval) || min_interval <= 0) return(invisible(NULL))
  now <- as.numeric(proc.time()[["elapsed"]])
  elapsed <- now - .ffdb_env$last_request_at
  if (elapsed < min_interval) {
    Sys.sleep(min_interval - elapsed)
  }
  .ffdb_env$last_request_at <- as.numeric(proc.time()[["elapsed"]])
  invisible(NULL)
}

ffdb_request_json <- function(
  path,
  query = list(),
  base_url = .ffdb_default_base_url,
  ttl_seconds = 3600,
  refresh = FALSE,
  cache_dir = NULL,
  min_interval = 0.35
) {
  clean_base <- sub("/+$", "", base_url)
  clean_path <- sub("^/+", "", path)
  url <- paste0(clean_base, "/", clean_path)

  query <- query[!vapply(query, function(x) is.null(x) || (is.character(x) && !nzchar(x)), logical(1))]
  cache_key <- if (length(query) > 0L) {
    qs <- paste(names(query), vapply(query, as.character, character(1)), sep = "=", collapse = "&")
    paste0(url, "?", qs)
  } else {
    url
  }

  if (!isTRUE(refresh)) {
    cached <- ffdb_cache_get(cache_key, ttl_seconds = ttl_seconds, cache_dir = cache_dir)
    if (!is.null(cached)) return(cached)
  }

  ffdb_throttle(min_interval = min_interval)

  req <- httr2::request(url)
  if (length(query) > 0L) {
    req <- do.call(httr2::req_url_query, c(list(.req = req), query))
  }
  req <- httr2::req_headers(
    req,
    `User-Agent` = .ffdb_user_agent,
    Accept = "application/json"
  )
  req <- httr2::req_retry(
    req,
    max_tries = 3,
    is_transient = function(resp) httr2::resp_status(resp) %in% c(429L, 502L, 503L, 504L)
  )

  resp <- httr2::req_perform(req)
  txt <- httr2::resp_body_string(resp, encoding = "UTF-8")
  payload <- jsonlite::fromJSON(txt, simplifyVector = FALSE)
  ffdb_cache_set(cache_key, payload, cache_dir = cache_dir)
  payload
}
