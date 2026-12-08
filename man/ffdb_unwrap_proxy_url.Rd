\name{ffdb_unwrap_proxy_url}
\alias{ffdb_unwrap_proxy_url}
\title{Unwrap any /api/image-proxy URL to return the direct source URL}
\usage{
ffdb_unwrap_proxy_url(url)
}
\arguments{
\item{url}{Character scalar URL.}
}
\value{Direct URL string.}
\description{Extracts the underlying external URL when given a proxy URL.}
