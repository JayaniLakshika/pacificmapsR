# Samoa and Tonga in different projections

``` r

library(pacificmapsR)
library(ggplot2)
library(sf)
#> Linking to GEOS 3.13.0, GDAL 3.8.5, PROJ 9.5.1; sf_use_s2() is TRUE
```

This vignette compares map projections using Samoa and Tonga. It uses
`pacific_countries`, the country outlines that come with the package, so
it does not need to download anything. To use more detailed boundaries,
such as districts, download them with
[`pac_download_admin()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_download_admin.md),
for example `pac_download_admin("Samoa", admin = "did")`. See the
Introduction vignette.

## Samoa and Tonga

`pacific_countries` has longitudes on a 0 to 360 scale. Samoa and Tonga
are both just east of the dateline, which ggplot2 cannot label as a
graticule when the whole extent is above 180 degrees, so they are
shifted back to -180 to 180 first.

``` r

back_to_180 <- function(x) {
  geometry <- st_geometry(x) - c(360, 0)
  st_crs(geometry) <- st_crs(x)
  st_set_geometry(x, geometry)
}

samoa <- back_to_180(subset(pacific_countries, iso3c == "WSM"))
tonga <- back_to_180(subset(pacific_countries, iso3c == "TON"))

pacific <- rbind(samoa[, "country"], tonga[, "country"])
pacific
#> Simple feature collection with 2 features and 1 field
#> Geometry type: MULTIPOLYGON
#> Dimension:     XY
#> Bounding box:  xmin: -175.6252 ymin: -21.45648 xmax: -171.4245 ymax: -13.44034
#> Geodetic CRS:  WGS 84
#> # A tibble: 2 × 2
#>   country                                                               geometry
#> * <chr>                                                       <MULTIPOLYGON [°]>
#> 1 Samoa   (((-171.9189 -13.80482, -171.9224 -13.80416, -171.935 -13.81024, -171…
#> 2 Tonga   (((-174.411 -19.90508, -174.4152 -19.9112, -174.4103 -19.91434, -174.…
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

![](projections_files/figure-html/maps-samoa-1.png)![](projections_files/figure-html/maps-samoa-2.png)![](projections_files/figure-html/maps-samoa-3.png)![](projections_files/figure-html/maps-samoa-4.png)

### Tonga

``` r

for (nm in names(crs_list)) print(map_country(tonga, "Tonga", nm))
```

![](projections_files/figure-html/maps-tonga-1.png)![](projections_files/figure-html/maps-tonga-2.png)![](projections_files/figure-html/maps-tonga-3.png)![](projections_files/figure-html/maps-tonga-4.png)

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

The outlines in `pacific_countries` are thinned, so the smallest islands
look crude. Detailed boundaries from
[`pac_download_admin()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_download_admin.md)
with a larger `keep` give smoother shapes.

``` r

pac_plot_islands(samoa)
```

![](projections_files/figure-html/islands-samoa-1.png)

``` r

pac_plot_islands(tonga, min_area = 1, ncol = 4)
```

![](projections_files/figure-html/islands-tonga-1.png)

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
#>       Spherical Plate carree (EPSG:4326) Mercator 41 (EPSG:3994)
#> Samoa      2843                     2843                    1714
#> Tonga       503                      503                     326
#>       PDC Mercator (EPSG:3832) Equal Earth Asia-Pacific (EPSG:8859)
#> Samoa                     3001                                 2833
#> Tonga                      570                                  501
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
84 ellipsoid.

Equal-area projections trade away shape, so use Equal Earth when the
area of places is being compared, for example in choropleths, and a
conformal projection such as Mercator when local shape and direction
matter.
