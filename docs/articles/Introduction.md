# Introduction

``` r

library(pacificmapsR)
```

Boundaries come from the Pacific Data Hub, so the chunks below need an
internet connection. They are skipped during `R CMD check` unless
`NOT_CRAN=true`.

## Finding data

[`pac_admin_resources()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_admin_resources.md)
lists the admin levels (the `admin` code) and years available for a
country.

``` r

pac_admin_resources("Kiribati")
#> # A tibble: 6 × 7
#>   dataset                        year iso3c admin    epsg format  url           
#>   <chr>                         <int> <chr> <chr>   <int> <chr>   <chr>         
#> 1 2010_kir_phc_admin_boundaries  2010 KIR   eaid     3832 GeoJSON https://pacif…
#> 2 2010_kir_phc_admin_boundaries  2010 KIR   vid      3832 GeoJSON https://pacif…
#> 3 2010_kir_phc_admin_boundaries  2010 KIR   iidbuff  3832 GeoJSON https://pacif…
#> 4 2018_kir_hhl_admin_boundaries  2018 KIR   eaid     3832 GeoJSON https://pacif…
#> 5 2018_kir_hhl_admin_boundaries  2018 KIR   vid      3832 GeoJSON https://pacif…
#> 6 2018_kir_hhl_admin_boundaries  2018 KIR   iid      3832 GeoJSON https://pacif…
```

## Kiribati

[`pac_download_admin()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_download_admin.md)
downloads one admin level for one country, using the most recent year by
default, thins the geometry and returns an sf object.

``` r

kir <- pac_download_admin("Kiribati", admin = "eaid", dest = cache)
kir
#> Simple feature collection with 391 features and 7 fields
#> Geometry type: GEOMETRY
#> Dimension:     XY
#> Bounding box:  xmin: -171.7189 ymin: -2.808701 xmax: 176.8405 ymax: 4.699109
#> Geodetic CRS:  WGS 84
#> # A tibble: 391 × 8
#>    east    vid_2018 ea_2018 iid_2018                  geometry iso3c  year admin
#>  * <chr>      <int>   <int>    <int>             <POLYGON [°]> <chr> <int> <chr>
#>  1 220400…     2204  2.20e7       22 ((-157.5525 1.862138, -1… KIR    2018 eaid 
#>  2 010100…      101  1.01e6        1 ((169.5244 -0.857263, 16… KIR    2018 eaid 
#>  3 010200…      102  1.02e6        1 ((169.5244 -0.857263, 16… KIR    2018 eaid 
#>  4 010300…      103  1.03e6        1 ((169.5361 -0.866035, 16… KIR    2018 eaid 
#>  5 020100…      201  2.01e6        2 ((172.9794 3.369549, 172… KIR    2018 eaid 
#>  6 020100…      201  2.01e6        2 ((172.9825 3.365138, 172… KIR    2018 eaid 
#>  7 020100…      201  2.01e6        2 ((172.9868 3.365064, 172… KIR    2018 eaid 
#>  8 020200…      202  2.02e6        2 ((172.9719 3.318512, 172… KIR    2018 eaid 
#>  9 030100…      301  3.01e6        3 ((172.9559 3.169183, 172… KIR    2018 eaid 
#> 10 030200…      302  3.02e6        3 ((172.9129 3.13655, 172.… KIR    2018 eaid 
#> # ℹ 381 more rows
```

[`read_ejson()`](https://jayanilakshika.github.io/pacificmapsR/reference/read_ejson.md)
also accepts an sf object. It shifts across the dateline and reprojects
before plotting.

``` r

kir |>
  read_ejson() |>
  plot_ejson_map()
```

![](Introduction_files/figure-html/unnamed-chunk-5-1.png)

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

![](Introduction_files/figure-html/unnamed-chunk-7-1.png)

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

![](Introduction_files/figure-html/hex-samoa-1.png)

The hexagon map is not to scale, and the layout comes from the sugarbag
allocation, so hexagons can be shifted from their real position,
especially where countries are close together. It is best for comparing
units rather than measuring distance.

## One hexagon per country

The same idea works at country level, which needs no download.
`pacific_countries` holds one outline per country, and
`pacific_hex_country` holds one hexagon per country. The hexagons are
bigger than the unit-level ones and do not need to adjoin. Here both are
coloured by country, so the colours link each hexagon to its country.

``` r

library(ggplot2)
library(patchwork)

# Outline in the fill colour so very small islands remain visible
choropleth <- ggplot(pacific_countries) +
  geom_sf(aes(fill = iso3c, colour = iso3c), linewidth = 0.4) +
  theme_void() +
  theme(legend.position = "none") +
  ggtitle("Choropleth")

tile_map <- pac_plot_hex(pacific_hex_country, colour = "white") +
  geom_text(aes(x = hex_long, y = hex_lat, label = iso3c), size = 3) +
  theme(legend.position = "none") +
  ggtitle("Hexagon tile map")

choropleth / tile_map
```

![](Introduction_files/figure-html/hex-countries-1.png)

Colours match between the two maps, and each hexagon is labelled with
its ISO3 country code.

On the choropleth, the smallest countries are barely visible next to a
spread-out country such as Kiribati. Giving each country one hexagon
makes every country equally easy to see, at the cost of the true sizes
and positions.
