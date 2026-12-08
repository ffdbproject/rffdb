\name{ffdb_species}
\alias{ffdb_species}
\title{Fetch a single species record by public_id}
\usage{
ffdb_species(
  species_id,
  refresh = FALSE,
  base_url = .ffdb_default_base_url,
  cache_dir = NULL
)
}
\arguments{
\item{species_id}{Integer or string species public_id.}
\item{refresh}{Logical; bypass local disk cache if TRUE.}
\item{base_url}{API base URL.}
\item{cache_dir}{Optional custom cache directory.}
}
\value{A named list with full species details.}
\description{Fetch full details for a single published species.}
