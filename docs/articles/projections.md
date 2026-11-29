# Samoa and Tonga in different projections

``` r

library(pacificmapsR)
library(ggplot2)
library(sf)

cache <- file.path(tempdir(), "pacificmapsR")
```

Boundaries come from the Pacific Data Hub, so the chunks below need an
internet connection and only run when `NOT_CRAN=true`.

## Pulling Samoa and Tonga

Admin level codes differ by country, so first check what exists. Both
countries have a district level, `did`.

``` r

pac_admin_resources(c("Samoa", "Tonga")) |>
  subset(format == "GeoJSON", select = c(iso3c, year, admin))
```

[`pac_download_admin()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_download_admin.md)
returns the most recent year for the chosen level, thinned and in
EPSG:4326.

``` r

samoa <- pac_download_admin("Samoa", admin = "did", dest = cache)
tonga <- pac_download_admin("Tonga", admin = "did", dest = cache)

pacific <- rbind(
  transform(samoa[, "geometry"], country = "Samoa"),
  transform(tonga[, "geometry"], country = "Tonga")
)
pacific
```

## One map, several projections

`coord_sf(crs = )` projects the data at plot time, so the same sf object
can be drawn in any coordinate reference system. The projections used
here are:

| Projection | CRS | Notes |
|:---|:---|:---|
| Plate carree | EPSG:4326 | Longitude and latitude drawn as a grid. Neither area nor shape is preserved. |
| Mercator 41 | EPSG:3994 | The Mercator used by [`read_ejson()`](https://jayanilakshika.github.io/pacificmapsR/reference/read_ejson.md), with true scale at 41 degrees south. Preserves shape locally. |
| PDC Mercator | EPSG:3832 | Pacific Disaster Center Mercator, centred on 150E, with true scale at the equator. |
| Equal Earth Asia-Pacific | EPSG:8859 | Equal-area, centred on 150E. |

``` r

crs_list <- c(
  "Plate carree (EPSG:4326)" = 4326,
  "Mercator 41 (EPSG:3994)" = 3994,
  "PDC Mercator (EPSG:3832)" = 3832,
  "Equal Earth Asia-Pacific (EPSG:8859)" = 8859
)

map_country <- function(x, country, crs_name) {
  ggplot(x) +
    # Outline in the fill colour so very small islands remain visible
    geom_sf(fill = "#4a90b8", colour = "#4a90b8", linewidth = 0.3) +
    coord_sf(crs = crs_list[[crs_name]]) +
    scale_x_continuous(n.breaks = 3) +
    labs(title = paste(country, "-", crs_name)) +
    theme_minimal()
}
```

### Samoa

``` r

for (nm in names(crs_list)) print(map_country(samoa, "Samoa", nm))
```

### Tonga

``` r

for (nm in names(crs_list)) print(map_country(tonga, "Tonga", nm))
```

The Equal Earth projection is intended for small-scale maps, such as the
whole Pacific. At the scale of a single country, the differences between
projections are small, but they matter when comparing the areas of
places far apart.

## Each island separately

[`pac_plot_islands()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_plot_islands.md)
dissolves the boundaries, splits them into islands and draws each in its
own panel, largest first. Every panel has its own extent, so small
islands are visible, but the panels are not drawn to a common scale. The
area is in each title. Admin files carry no island identifier, so
islands are found from the geometry, and `min_area` (km^2) drops islets.

Thinning is aggressive by default, which makes small islands look crude,
so a larger `keep` helps here.

``` r

pac_plot_islands(samoa)
```

``` r

tonga_detail <- pac_download_admin("Tonga", admin = "did", keep = 0.3, dest = cache)
pac_plot_islands(tonga_detail, min_area = 1, ncol = 4)
```

## What equal area changes

Compare the area of each country (in square kilometres) computed from
each CRS.
[`st_area()`](https://r-spatial.github.io/sf/reference/geos_measures.html)
on longitude and latitude data uses spherical geometry, which is a good
reference. In a projected CRS it measures on the flat map.

``` r

areas <- vapply(
  crs_list,
  \(crs) {
    p <- st_transform(pacific, crs)
    tapply(as.numeric(st_area(p)), p$country, sum) / 1e6
  },
  numeric(2)
)
reference <- tapply(as.numeric(st_area(pacific)), pacific$country, sum) / 1e6

round(cbind(`Spherical` = reference, areas), 0)
```

The plate carree row matches the spherical reference because `sf`
measures longitude and latitude data on the sphere, not on the flat
grid.

The two Mercator projections distort area in opposite directions here.
PDC Mercator has true scale at the equator, so areas at 13 to 21 degrees
south are inflated, by about 6 to 13 per cent. Mercator 41 has true
scale at 41 degrees south, so these islands are much closer to the
equator than its standard parallel and are shrunk by roughly 35 to 40
per cent. Equal Earth stays within about half a per cent of the
spherical reference, with the remainder due to the sphere versus the WGS
84 ellipsoid and to the thinning of the geometry.

Equal-area projections trade away shape, so use Equal Earth when the
area of places is being compared, for example in choropleths, and a
conformal projection such as Mercator when local shape and direction
matter.
