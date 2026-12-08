# Internal cache state and helpers for rffdb

.ffdb_env <- new.env(parent = emptyenv())
.ffdb_env$last_request_at <- 0

ffdb_cache_dir <- function(cache_dir = NULL) {
  if (!is.null(cache_dir) && nzchar(cache_dir)) {
    return(path.expand(cache_dir))
  }
  env_dir <- Sys.getenv("FFDB_CACHE_DIR", unset = "")
  if (nzchar(env_dir)) {
    return(path.expand(env_dir))
  }
  tools::R_user_dir("rffdb", "cache")
}

ffdb_cache_path <- function(key, cache_dir = NULL) {
  dir <- ffdb_cache_dir(cache_dir)
  hash <- digest::digest(key, algo = "sha256", serialize = FALSE)
  file.path(dir, paste0(hash, ".rds"))
}

ffdb_cache_get <- function(key, ttl_seconds, cache_dir = NULL) {
  if (is.null(ttl_seconds) || ttl_seconds <= 0) return(NULL)
  path <- ffdb_cache_path(key, cache_dir)
  if (!file.exists(path)) return(NULL)
  entry <- tryCatch(readRDS(path), error = function(e) NULL)
  if (is.null(entry) || is.null(entry$created_at)) return(NULL)
  age <- as.numeric(difftime(Sys.time(), entry$created_at, units = "secs"))
  if (is.na(age) || age > ttl_seconds) return(NULL)
  entry$payload
}

ffdb_cache_set <- function(key, payload, cache_dir = NULL) {
  dir <- ffdb_cache_dir(cache_dir)
  tryCatch({
    if (!dir.exists(dir)) dir.create(dir, recursive = TRUE, showWarnings = FALSE)
    path <- ffdb_cache_path(key, cache_dir)
    saveRDS(list(created_at = Sys.time(), payload = payload), path)
  }, error = function(e) NULL)
  invisible(TRUE)
}

#' Clear the local rffdb disk cache
#'
#' @param cache_dir Optional custom cache directory.
#' @return Integer count of removed cache files.
#' @export
ffdb_clear_cache <- function(cache_dir = NULL) {
  dir <- ffdb_cache_dir(cache_dir)
  if (!dir.exists(dir)) return(0L)
  files <- list.files(dir, pattern = "\\.rds$", full.names = TRUE)
  if (length(files) == 0L) return(0L)
  removed <- unlink(files)
  if (identical(removed, 0L)) length(files) else 0L
}
