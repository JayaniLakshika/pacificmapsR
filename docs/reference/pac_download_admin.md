# Download, thin and read Pacific admin boundaries for one country

Downloads a single admin level (e.g. `"vid"` for villages) for one
country, reads it, simplifies the geometry with
[`rmapshaper::ms_simplify()`](http://andyteucher.ca/rmapshaper/reference/ms_simplify.md)
and returns an sf object in EPSG:4326.

## Usage

``` r
pac_download_admin(
  country,
  admin = NULL,
  year = "latest",
  keep = 0.05,
  format = "GeoJSON",
  dest = "data-raw/geojson"
)
```

## Arguments

- country:

  A single country name or ISO3 code.

- admin:

  Admin level code, as in the file names (e.g. `"eaid"`, `"vid"`). If
  `NULL`, an error lists the codes available for the country.

- year:

  `"latest"` (default) uses the most recent year that has `admin`; or
  give a specific year.

- keep:

  Proportion of vertices to retain when thinning (0-1). Use `1` to skip
  thinning.

- format:

  Resource format, `"GeoJSON"` (default) or `"GPKG"`.

- dest:

  Directory to cache downloaded files.

## Value

An sf object with `iso3c`, `year` and `admin` columns added.

## Examples

``` r
if (FALSE) { # \dontrun{
# List the admin levels and years available for a country
pac_admin_resources("Kiribati")

# Most recent village boundaries, thinned to 5% of vertices
kir_vid <- pac_download_admin("Kiribati", admin = "vid")

# A specific year, with less aggressive thinning
pac_download_admin("Kiribati", admin = "vid", year = 2010, keep = 0.1)

# No thinning
pac_download_admin("Fiji", admin = "pid", keep = 1)
} # }
```
