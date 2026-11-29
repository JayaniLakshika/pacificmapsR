# List Pacific Data Hub admin boundary resources

Queries the Pacific Data Hub CKAN API for `Admin_Boundaries` datasets
and returns one row per downloadable resource.

## Usage

``` r
pac_admin_resources(country = NULL)
```

## Arguments

- country:

  Optional country name or ISO3 code (e.g. "Fiji", "FJI"). If `NULL`,
  all countries are returned.

## Value

A tibble with columns `dataset`, `year`, `iso3c`, `admin` (level code
parsed from the file name), `epsg`, `format`, `url`.

## Examples

``` r
if (FALSE) { # \dontrun{
pac_admin_resources()
pac_admin_resources("Fiji")
pac_admin_resources(c("TON", "Vanuatu"))
} # }
```
