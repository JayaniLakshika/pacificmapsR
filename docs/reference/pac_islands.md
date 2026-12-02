# Split boundaries into islands

Dissolves all features and splits the result into its connected
polygons, which is a proxy for islands. Admin boundary files do not
usually carry an island identifier, so islands are found geometrically.

## Usage

``` r
pac_islands(x, min_area = 0)
```

## Arguments

- x:

  An sf object, for example from
  [`pac_download_admin()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_download_admin.md).

- min_area:

  Islands smaller than this area (km^2) are dropped. Use `0` to keep
  everything.

## Value

An sf object with one row per island, ordered from largest to smallest,
with columns `island` (rank) and `area_km2`.
