# Public species and dataset functions for rffdb

ffdb_records_to_df <- function(records) {
  if (length(records) == 0L) {
    return(data.frame(
      public_id = integer(0),
      scientific_name = character(0),
      english_name = character(0),
      bengali_name = character(0),
      category = character(0),
      conservation_status = character(0),
      stringsAsFactors = FALSE
    ))
  }

  get_chr <- function(r, key) {
    val <- r[[key]]
    if (is.null(val) || length(val) == 0L) NA_character_ else as.character(val[[1L]])
  }
  get_int <- function(r, key) {
    val <- r[[key]]
    if (is.null(val) || length(val) == 0L) NA_integer_ else as.integer(val[[1L]])
  }
  get_tax <- function(r, key) {
    tax <- r$taxonomy
    if (!is.list(tax)) return(NA_character_)
    val <- tax[[key]]
    if (is.null(val) || length(val) == 0L) NA_character_ else as.character(val[[1L]])
  }
  get_primary_img <- function(r) {
    if (!is.null(r$primary_image)) return(as.character(r$primary_image[[1L]]))
    if (is.list(r$images) && length(r$images) > 0L) {
      for (img in r$images) {
        if (isTRUE(img$is_primary) && !is.null(img$image_url)) return(as.character(img$image_url[[1L]]))
      }
      if (!is.null(r$images[[1L]]$image_url)) return(as.character(r$images[[1L]]$image_url[[1L]]))
    }
    NA_character_
  }

  df <- data.frame(
    public_id = vapply(records, get_int, integer(1), key = "public_id"),
    scientific_name = vapply(records, get_chr, character(1), key = "scientific_name"),
    english_name = vapply(records, get_chr, character(1), key = "english_name"),
    bengali_name = vapply(records, get_chr, character(1), key = "bengali_name"),
    category = vapply(records, get_chr, character(1), key = "category"),
    origin = vapply(records, get_chr, character(1), key = "origin"),
    conservation_status = vapply(records, get_chr, character(1), key = "conservation_status"),
    bd_conservation_status = vapply(records, get_chr, character(1), key = "bd_conservation_status"),
    taxonomy_family = vapply(records, get_tax, character(1), key = "family"),
    taxonomy_genus = vapply(records, get_tax, character(1), key = "genus"),
    primary_image = vapply(records, get_primary_img, character(1)),
    stringsAsFactors = FALSE
  )
  df$images <- I(lapply(records, function(r) r$images %||% list()))
  df$location_coordinates <- I(lapply(records, function(r) r$location_coordinates %||% list()))
  df
}

`%||%` <- function(x, y) if (is.null(x)) y else x

#' Download and cache the full published FFDB dataset
#'
#' @param as_data_frame Logical; if TRUE (default), returns a data.frame.
#' @param category Optional filter ("flora" or "fauna").
#' @param conservation_status Optional IUCN status filter (e.g., "EN").
#' @param refresh Logical; bypass local disk cache if TRUE.
#' @param base_url API base URL.
#' @param cache_dir Optional custom cache directory.
#' @return A data.frame or list of species records.
#' @export
ffdb_load_dataset <- function(
  as_data_frame = TRUE,
  category = NULL,
  conservation_status = NULL,
  refresh = FALSE,
  base_url = .ffdb_default_base_url,
  cache_dir = NULL
) {
  payload <- ffdb_request_json(
    "/public/data-dump",
    query = list(format = "json"),
    base_url = base_url,
    ttl_seconds = 86400,
    refresh = refresh,
    cache_dir = cache_dir
  )
  records <- lapply(payload$data %||% list(), ffdb_normalize_media)

  if (!is.null(category) && nzchar(category)) {
    target_cat <- tolower(trimws(category))
    records <- Filter(function(r) identical(tolower(r$category %||% ""), target_cat), records)
  }
  if (!is.null(conservation_status) && nzchar(conservation_status)) {
    target_st <- toupper(trimws(conservation_status))
    records <- Filter(function(r) identical(toupper(r$conservation_status %||% ""), target_st), records)
  }

  if (isTRUE(as_data_frame)) ffdb_records_to_df(records) else records
}

#' List published species from GET /api/species
#'
#' @param page Page number (default 1).
#' @param limit Results per page (default 20).
#' @param category Optional filter ("flora" or "fauna").
#' @param conservation_status Optional IUCN status filter.
#' @param origin Optional origin filter.
#' @param as_data_frame Logical; if TRUE, converts \code{data} to a data.frame.
#' @param refresh Logical; bypass local disk cache if TRUE.
#' @param base_url API base URL.
#' @param cache_dir Optional custom cache directory.
#' @return A list with \code{data} and \code{pagination}.
#' @export
ffdb_list_species <- function(
  page = 1,
  limit = 20,
  category = NULL,
  conservation_status = NULL,
  origin = NULL,
  as_data_frame = TRUE,
  refresh = FALSE,
  base_url = .ffdb_default_base_url,
  cache_dir = NULL
) {
  payload <- ffdb_request_json(
    "/species",
    query = list(
      page = page,
      limit = limit,
      category = category,
      conservation_status = conservation_status,
      origin = origin
    ),
    base_url = base_url,
    refresh = refresh,
    cache_dir = cache_dir
  )
  rows <- lapply(payload$data %||% list(), ffdb_normalize_media)
  list(
    data = if (isTRUE(as_data_frame)) ffdb_records_to_df(rows) else rows,
    pagination = payload$pagination %||% list()
  )
}

#' Fetch a single species record by public_id
#'
#' @param species_id Integer or string species public_id.
#' @param refresh Logical; bypass local disk cache if TRUE.
#' @param base_url API base URL.
#' @param cache_dir Optional custom cache directory.
#' @return A named list with full species details.
#' @export
ffdb_species <- function(
  species_id,
  refresh = FALSE,
  base_url = .ffdb_default_base_url,
  cache_dir = NULL
) {
  payload <- ffdb_request_json(
    paste0("/species/", species_id),
    base_url = base_url,
    refresh = refresh,
    cache_dir = cache_dir
  )
  ffdb_normalize_media(payload$data %||% list())
}

#' Search species by scientific, English, or Bengali name
#'
#' @param query Search text.
#' @param category Optional filter ("flora" or "fauna").
#' @param page Page number (default 1).
#' @param limit Results per page (default 20).
#' @param as_data_frame Logical; if TRUE, converts \code{data} to a data.frame.
#' @param refresh Logical; bypass local disk cache if TRUE.
#' @param base_url API base URL.
#' @param cache_dir Optional custom cache directory.
#' @return A list with \code{query}, \code{data}, and \code{pagination}.
#' @export
ffdb_search <- function(
  query,
  category = NULL,
  page = 1,
  limit = 20,
  as_data_frame = TRUE,
  refresh = FALSE,
  base_url = .ffdb_default_base_url,
  cache_dir = NULL
) {
  if (is.null(query) || !nzchar(trimws(query))) {
    stop("query must be a non-empty string", call. = FALSE)
  }
  payload <- ffdb_request_json(
    "/search",
    query = list(q = trimws(query), category = category, page = page, limit = limit),
    base_url = base_url,
    refresh = refresh,
    cache_dir = cache_dir
  )
  rows <- lapply(payload$data %||% list(), ffdb_normalize_media)
  list(
    query = payload$query %||% trimws(query),
    data = if (isTRUE(as_data_frame)) ffdb_records_to_df(rows) else rows,
    pagination = payload$pagination %||% list()
  )
}

#' Autocomplete suggestions from GET /api/search/suggest
#'
#' @param query Partial species name (minimum 2 characters).
#' @param refresh Logical; bypass local disk cache if TRUE.
#' @param base_url API base URL.
#' @param cache_dir Optional custom cache directory.
#' @return A list of matching species summaries.
#' @export
ffdb_suggest <- function(
  query,
  refresh = FALSE,
  base_url = .ffdb_default_base_url,
  cache_dir = NULL
) {
  if (is.null(query) || nchar(trimws(query)) < 2L) return(list())
  payload <- ffdb_request_json(
    "/search/suggest",
    query = list(q = trimws(query)),
    base_url = base_url,
    refresh = refresh,
    cache_dir = cache_dir
  )
  lapply(payload$data %||% list(), ffdb_normalize_media)
}
