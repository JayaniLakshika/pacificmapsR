# pacificmapsR [![pacificmapsR website](reference/figures/pacificmapsR-hexsticker.svg)](https://jayanilakshika.github.io/pacificmapsR/)

Quickly generating a map of a country is often an easy task. However in
the wider Pacific region there are many complications. Having a simple
package that implements best practice in storing and displaying map and
spatial data for the Pacific will lower the barrier for others to make
compelling analyses and visualisations of Pacific issues.

## Installation

You can install the development version of pacificmapsR from
[GitHub](https://github.com/) with:

``` r

# install.packages("pak")
pak::pak("JayaniLakshika/pacificmapsR")
```

## Issues mainly we addressed

## Getting boundary data

Admin boundaries are downloaded from the [Pacific Data
Hub](https://pacificdata.org/data/) with
[`pac_download_admin()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_download_admin.md).
See which admin levels and years exist for a country with
[`pac_admin_resources()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_admin_resources.md).

``` r

pac_admin_resources("Kiribati")

# Most recent enumeration areas, thinned and returned as an sf object
kir <- pac_download_admin("Kiribati", admin = "eaid")
```

## Issues mainly we addressed

``` r

library(pacificmapsR)
library(patchwork)

cache <- file.path(tempdir(), "pacificmapsR")
```

- To shift objects on the oneside of the dateline

``` r

## Problem
kir_raw <- pac_download_admin("Kiribati", admin = "eaid", year = 2010, dest = cache)
plot_pr1 <- plot_ejson_map(kir_raw) +
  ggplot2::ggtitle("Issue")
```

``` r

## Fixed
kir <- read_ejson(kir_raw)
plot_sol1 <- plot_ejson_map(kir) +
  ggplot2::ggtitle("Solution")
```

``` r

plot_pr1 + plot_sol1 +
  plot_layout(nrow = 2)
```

![](reference/figures/README-unnamed-chunk-5-1.png)

- Changes the coordinate reference system which solves the axis label
  problem

``` r

## Problem
fji_raw <- pac_download_admin("Fiji", admin = "eaid", year = 2007, dest = cache) |>
  sf::st_shift_longitude() ## To shift objects on the oneside of the dateline

plot_pr2 <- plot_ejson_map(fji_raw) +
  ggplot2::ggtitle("Issue")
```

``` r

## Fixed
fji <- read_ejson(fji_raw)
plot_sol2 <- plot_ejson_map(fji) +
  ggplot2::ggtitle("Solution")
```

``` r

plot_pr2 + plot_sol2 +
  plot_layout(ncol = 2)
```

![](reference/figures/README-unnamed-chunk-8-1.png)
