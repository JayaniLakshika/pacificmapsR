# Changelog

## pacificmapsR 0.1.0

### New features

- [`pac_admin_resources()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_admin_resources.md)
  lists the admin boundary files on the Pacific Data Hub (via its CKAN
  API) for one or more countries, with the year, admin level code and
  CRS parsed from the file names.
- [`pac_download_admin()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_download_admin.md)
  downloads one admin level for one country, using the most recent year
  by default (or a given `year`), thins the geometry with rmapshaper
  (`keep`), and returns an sf object in EPSG:4326.
- [`pac_islands()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_islands.md)
  dissolves boundaries and splits them into islands, and
  [`pac_plot_islands()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_plot_islands.md)
  draws each island in its own panel of a patchwork grid.
- `pacific_hex` is a new data set: a hexagon tile map with one hexagon
  per admin unit for 14 Pacific countries (323 units), allocated on a
  single Pacific-wide grid with sugarbag. Longitudes are on a 0-360
  scale so that countries either side of the dateline are contiguous. It
  is built by `data-raw/pacific_hex.R`.
- `pacific_countries` (one dissolved, thinned outline per country) and
  `pacific_hex_country` (one hexagon per country, not adjoining) are new
  data sets for country-level maps, built by the same script as
  `pacific_hex`.
- [`pac_plot_hex()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_plot_hex.md)
  plots `pacific_hex`, with options to filter by country and fill by a
  variable, and it shifts longitudes back to -180 to 180 where needed.

### Changes

- [`read_ejson()`](https://jayanilakshika.github.io/pacificmapsR/reference/read_ejson.md)
  now also accepts an sf object, so the dateline shift and reprojection
  to EPSG:3994 are applied in one place.

### Documentation

- The README and the Introduction vignette now get their map data with
  [`pac_download_admin()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_download_admin.md)
  instead of local files.
- New vignette, “Samoa and Tonga in different projections”, showing maps
  of each country in plate carree, Mercator 41, PDC Mercator and Equal
  Earth Asia-Pacific (EPSG:8859), a comparison of areas under each
  projection, and per-island panels.
- The Introduction vignette has a new section comparing real boundaries
  with the hexagon tile map for Samoa, and another comparing a country
  choropleth with a one-hexagon-per-country tile map.
- Examples that need internet access are wrapped in `\dontrun{}`, and
  vignette code that downloads data runs whenever there is an internet
  connection, but is skipped during `R CMD check` unless
  `NOT_CRAN=true`.

### Package infrastructure

- New dependencies: countrycode, httr2, patchwork, purrr, rmapshaper and
  tibble in Imports, and curl and withr in Suggests. R (\>= 4.1.0) is
  now declared.
- New tests for admin and year selection (with mocked API responses),
  island splitting, `pacific_hex`,
  [`pac_plot_hex()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_plot_hex.md)
  and
  [`read_ejson()`](https://jayanilakshika.github.io/pacificmapsR/reference/read_ejson.md)
  with sf input.
- Fixed `R CMD check` problems: the `LICENSE` file is now the short
  `YEAR`/`COPYRIGHT HOLDER` stub, with the full MIT text in
  `LICENSE.md`, and `.Rbuildignore` no longer excludes the whole of
  `inst/` (which dropped the built vignettes) or the whole of `data/`.
