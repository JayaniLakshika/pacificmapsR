# Introduction

``` r

library(pacificmapsR)
library(ggplot2)
library(patchwork)
```

Mapping the Pacific has some awkward problems. Many countries straddle
the 180 degree meridian, so a map drawn in longitude and latitude is
split in two, and small islands are hard to see next to larger ones.
pacificmapsR downloads boundaries from the Pacific Data Hub and includes
ready-to-use data sets and plot functions that deal with these problems.

This vignette shows the code to download boundaries without running it,
then uses the data sets that come with the package to show what can be
made.

## Downloading boundaries

The code in this section is not run, because it needs an internet
connection.
[`pac_admin_resources()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_admin_resources.md)
lists the admin levels (the `admin` code) and years available for a
country.

``` r

pac_admin_resources("Kiribati")
```

[`pac_download_admin()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_download_admin.md)
downloads one admin level for one country. It uses the most recent year
by default, thins the geometry and returns an sf object in EPSG:4326.

``` r

kir <- pac_download_admin("Kiribati", admin = "eaid")
```

A specific year and amount of thinning can be requested. `keep` is the
proportion of vertices retained, so larger values keep more detail.

``` r

fji <- pac_download_admin("Fiji", admin = "eaid", year = 2007, keep = 0.05)
```

[`read_ejson()`](https://jayanilakshika.github.io/pacificmapsR/reference/read_ejson.md)
accepts a file path or an sf object. It shifts longitudes across the
dateline and reprojects, so the result can be passed straight to
[`plot_ejson_map()`](https://jayanilakshika.github.io/pacificmapsR/reference/plot_ejson_map.md).

``` r

kir |>
  read_ejson() |>
  plot_ejson_map()
```

## Country outlines

The package includes `pacific_countries`, one thinned outline for each
of 14 countries, with longitudes on a 0 to 360 scale so that nothing is
split at the dateline. Colour shows the country.

``` r

ggplot(pacific_countries) +
  geom_sf(aes(fill = iso3c, colour = iso3c), linewidth = 0.4) +
  labs(fill = NULL) +
  guides(colour = "none") +
  theme_minimal()
```

![](Introduction_files/figure-html/countries-choropleth-1.png)

The same outlines can be drawn in a different projection by giving
[`coord_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html) a CRS.
Equal Earth Asia-Pacific (EPSG:8859) is an equal-area projection centred
on 150 degrees east. The [Samoa and Tonga
vignette](https://jayanilakshika.github.io/pacificmapsR/articles/projections.md)
compares projections in more detail.

``` r

ggplot(pacific_countries) +
  geom_sf(aes(fill = iso3c, colour = iso3c), linewidth = 0.4) +
  coord_sf(crs = 8859) +
  labs(fill = NULL) +
  guides(colour = "none") +
  theme_minimal()
```

![](Introduction_files/figure-html/countries-equal-earth-1.png)

## One country

Any one country can be pulled out and passed through
[`read_ejson()`](https://jayanilakshika.github.io/pacificmapsR/reference/read_ejson.md)
and
[`plot_ejson_map()`](https://jayanilakshika.github.io/pacificmapsR/reference/plot_ejson_map.md).

``` r

subset(pacific_countries, iso3c == "FJI") |>
  read_ejson() |>
  plot_ejson_map()
```

![](Introduction_files/figure-html/plot-fiji-1.png)

[`pac_plot_islands()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_plot_islands.md)
splits a country into its islands and draws each one in its own panel,
largest first. Each panel has its own extent and the area is in the
title, so small islands are visible.

``` r

subset(pacific_countries, iso3c == "WSM") |>
  pac_plot_islands()
```

![](Introduction_files/figure-html/islands-samoa-1.png)

## Hexagon tile maps

Small countries and units are hard to see on a real map. The package
includes hexagon tile maps in which every unit is given the same size
hexagon, placed roughly where it really is. They were made with the
sugarbag package.

`pacific_hex` has one hexagon per admin unit for 14 countries, and
[`pac_plot_hex()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_plot_hex.md)
draws it.

``` r

pac_plot_hex()
```

![](Introduction_files/figure-html/hex-all-1.png)

Particular countries can be selected by name or ISO3 code. Samoa is east
of the dateline in the 0 to 360 longitudes, and
[`pac_plot_hex()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_plot_hex.md)
shifts it back so that it plots normally.

``` r

pac_plot_hex(country = c("Samoa", "Tonga"))
```

![](Introduction_files/figure-html/hex-samoa-tonga-1.png)

Hexagons can be filled by any column. Here each unit is filled by its
latitude, as a stand-in for a variable of your own, which can be joined
onto `pacific_hex` and passed as `data`.

``` r

pac_plot_hex(country = "Vanuatu", fill = "hex_lat") +
  scale_fill_viridis_c(name = "Hexagon\nlatitude")
```

![](Introduction_files/figure-html/hex-fill-1.png)

`pacific_hex_country` has one hexagon per country, which does not need
to adjoin its neighbours. Here it is next to the choropleth of the same
countries, with matching colours. Each hexagon is labelled with its ISO3
country code.

``` r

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

On the choropleth, the smallest countries are barely visible next to a
spread-out country such as Kiribati. Giving each country one hexagon
makes every country equally easy to see, at the cost of the true sizes
and positions.
