\name{ffdb_clear_cache}
\alias{ffdb_clear_cache}
\title{Clear the local rffdb disk cache}
\usage{
ffdb_clear_cache(cache_dir = NULL)
}
\arguments{
\item{cache_dir}{Optional custom cache directory.}
}
\value{Integer count of removed cache files.}
\description{Removes cached RDS files created by rffdb.}
