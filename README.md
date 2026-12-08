# rffdb

Official R client for the **Flora and Fauna Database of Bangladesh (FFDB)** public API (`https://ffdb.bd/api`).

Built with **low-server-load defaults**:
- **Local disk caching** via `tools::R_user_dir("rffdb", "cache")` so re-running R Markdown chunks hits local disk.
- **Offline-first bulk helper (`ffdb_load_dataset()`)** powered by `/api/public/data-dump?format=json` (24h cache TTL).
- **Polite client-side throttling** (~2.8 req/s) and automatic `429 Retry-After` backoff via `httr2`.
- **Direct external image URLs** (never routes bulk downloads through `/api/image-proxy`).
- **Distinct User-Agent** (`rffdb/0.1.0 (+https://ffdb.bd)`).

## Installation

```r
# Install from GitHub
install.packages("remotes")
remotes::install_github("ffdbproject/rffdb")
```

## Quick Start

```r
library(rffdb)

# 1. Recommended: download bulk dataset once and filter locally
df <- ffdb_load_dataset()
endangered_fauna <- subset(df, category == "fauna" & conservation_status == "EN")
head(endangered_fauna[, c("public_id", "scientific_name", "english_name")])

# 2. Search species
hits <- ffdb_search("Panthera")
hits$data[, c("public_id", "scientific_name", "english_name")]

# 3. Single species details
tiger <- ffdb_species(1)
str(tiger$taxonomy)
```

## Example Notebook

See [`examples/ffdb_biodiversity_analysis.Rmd`](examples/ffdb_biodiversity_analysis.Rmd).

## License

- **Software (`rffdb`):** MIT License — see [LICENSE](LICENSE).
- **Species Data (FFDB):** [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
