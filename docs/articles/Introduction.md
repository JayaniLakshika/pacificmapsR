# Introduction

``` r

library(pacificmapsR)
```

Boundaries come from the Pacific Data Hub, so the chunks below need an
internet connection and only run when `NOT_CRAN=true`.

## Finding data

[`pac_admin_resources()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_admin_resources.md)
lists the admin levels (the `admin` code) and years available for a
country.

``` r

pac_admin_resources("Kiribati")
```

## Kiribati

[`pac_download_admin()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_download_admin.md)
downloads one admin level for one country, using the most recent year by
default, thins the geometry and returns an sf object.

``` r

kir <- pac_download_admin("Kiribati", admin = "eaid", dest = cache)
kir
```

[`read_ejson()`](https://jayanilakshika.github.io/pacificmapsR/reference/read_ejson.md)
also accepts an sf object. It shifts across the dateline and reprojects
before plotting.

``` r

kir |>
  read_ejson() |>
  plot_ejson_map()
```

## Fiji

A specific year and thinning amount can be requested.

``` r

fji <- pac_download_admin("Fiji", admin = "eaid", year = 2007, keep = 0.05, dest = cache)
```

``` r

fji |>
  read_ejson() |>
  plot_ejson_map()
```

## Hexagon tile map

Small units can be hard to see on a real map. The `pacific_hex` data set
has one equal-sized hexagon per admin unit for 14 Pacific countries,
placed with the sugarbag package so units sit roughly where they really
are. Its longitudes are on a 0-360 scale, so countries either side of
the dateline stay together on one map.

Here Samoa’s districts are shown as real boundaries and as hexagons.
Both are filled by district area, which ranges from about 5 to 290
square kilometres. On the real map the larger districts take up most of
the space, while in the hexagon map every district gets the same space.
Axes are omitted because hexagon positions are only approximate.

``` r

library(ggplot2)
library(patchwork)

samoa <- pac_download_admin("Samoa", admin = "did", dest = cache)
samoa$area_km2 <- as.numeric(sf::st_area(samoa)) / 1e6

samoa_hex <- merge(
  subset(pacific_hex, iso3c == "WSM"),
  sf::st_drop_geometry(samoa)[, c("did", "area_km2")],
  by.x = "unit_id", by.y = "did"
)

scale_area <- scale_fill_viridis_c(name = "Area (km\u00b2)", trans = "log10")

real_map <- ggplot(samoa) +
  geom_sf(aes(fill = area_km2), colour = "white", linewidth = 0.2) +
  scale_area +
  theme_void() +
  ggtitle("Real boundaries")

# pac_plot_hex() shifts the 0-360 longitudes back to -180 to 180 where needed
hex_map <- pac_plot_hex(samoa_hex, fill = "area_km2") +
  scale_area +
  ggtitle("Hexagon tile map")

real_map + hex_map + plot_layout(guides = "collect")
```

The hexagon map is not to scale, and the layout comes from the sugarbag
allocation, so hexagons can be shifted from their real position,
especially where countries are close together. It is best for comparing
units rather than measuring distance.
