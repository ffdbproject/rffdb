\name{ffdb_list_species}
\alias{ffdb_list_species}
\title{List published species from GET /api/species}
\usage{
ffdb_list_species(
  page = 1,
  limit = 20,
  category = NULL,
  conservation_status = NULL,
  origin = NULL,
  as_data_frame = TRUE,
  refresh = FALSE,
  base_url = .ffdb_default_base_url,
  cache_dir = NULL
)
}
\arguments{
\item{page}{Page number (default 1).}
\item{limit}{Results per page (default 20).}
\item{category}{Optional filter ("flora" or "fauna").}
\item{conservation_status}{Optional IUCN status filter.}
\item{origin}{Optional origin filter.}
\item{as_data_frame}{Logical; if TRUE, converts \code{data} to a data.frame.}
\item{refresh}{Logical; bypass local disk cache if TRUE.}
\item{base_url}{API base URL.}
\item{cache_dir}{Optional custom cache directory.}
}
\value{A list with \code{data} and \code{pagination}.}
\description{Fetch a paginated list of published species.}
