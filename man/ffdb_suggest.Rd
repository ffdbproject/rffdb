\name{ffdb_suggest}
\alias{ffdb_suggest}
\title{Autocomplete suggestions from GET /api/search/suggest}
\usage{
ffdb_suggest(
  query,
  refresh = FALSE,
  base_url = .ffdb_default_base_url,
  cache_dir = NULL
)
}
\arguments{
\item{query}{Partial species name (minimum 2 characters).}
\item{refresh}{Logical; bypass local disk cache if TRUE.}
\item{base_url}{API base URL.}
\item{cache_dir}{Optional custom cache directory.}
}
\value{A list of matching species summaries.}
\description{Quick autocomplete suggestions for species names.}
