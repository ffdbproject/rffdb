\name{ffdb_search}
\alias{ffdb_search}
\title{Search species by scientific, English, or Bengali name}
\usage{
ffdb_search(
  query,
  category = NULL,
  page = 1,
  limit = 20,
  as_data_frame = TRUE,
  refresh = FALSE,
  base_url = .ffdb_default_base_url,
  cache_dir = NULL
)
}
\arguments{
\item{query}{Search text.}
\item{category}{Optional filter ("flora" or "fauna").}
\item{page}{Page number (default 1).}
\item{limit}{Results per page (default 20).}
\item{as_data_frame}{Logical; if TRUE, converts \code{data} to a data.frame.}
\item{refresh}{Logical; bypass local disk cache if TRUE.}
\item{base_url}{API base URL.}
\item{cache_dir}{Optional custom cache directory.}
}
\value{A list with \code{query}, \code{data}, and \code{pagination}.}
\description{Search published species across scientific, English, and Bengali names.}
