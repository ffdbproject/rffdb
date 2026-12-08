\name{ffdb_load_dataset}
\alias{ffdb_load_dataset}
\title{Download and cache the full published FFDB dataset}
\usage{
ffdb_load_dataset(
  as_data_frame = TRUE,
  category = NULL,
  conservation_status = NULL,
  refresh = FALSE,
  base_url = .ffdb_default_base_url,
  cache_dir = NULL
)
}
\arguments{
\item{as_data_frame}{Logical; if TRUE (default), returns a data.frame.}
\item{category}{Optional filter ("flora" or "fauna").}
\item{conservation_status}{Optional IUCN status filter (e.g., "EN").}
\item{refresh}{Logical; bypass local disk cache if TRUE.}
\item{base_url}{API base URL.}
\item{cache_dir}{Optional custom cache directory.}
}
\value{A data.frame or list of species records.}
\description{Downloads \code{/api/public/data-dump?format=json} once and caches it locally.}
