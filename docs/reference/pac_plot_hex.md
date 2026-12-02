# Plot the Pacific hexagon tile map

Draws
[pacific_hex](https://jayanilakshika.github.io/pacificmapsR/reference/pacific_hex.md),
optionally for some countries only and filled by a variable. The 0-360
longitudes of `pacific_hex` are shifted back to -180 to 180 when every
selected hexagon lies east of the dateline, because ggplot2 cannot label
a graticule that is entirely above 180 degrees. Axes are omitted since
hexagon positions are only approximate.

## Usage

``` r
pac_plot_hex(
  data = pacificmapsR::pacific_hex,
  country = NULL,
  fill = NULL,
  ...
)
```

## Arguments

- data:

  An sf object of hexagons with the columns of
  [pacific_hex](https://jayanilakshika.github.io/pacificmapsR/reference/pacific_hex.md).

- country:

  Optional country names or ISO3 codes to keep. `NULL` keeps all
  countries.

- fill:

  Name of a column in `data` to fill by. If `NULL`, hexagons are filled
  by country when more than one country is shown, and a single colour
  otherwise.

- ...:

  Passed to
  [`ggplot2::geom_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html),
  for example `colour` or `linewidth`.

## Value

A ggplot object.

## Details

To fill by your own data, join it onto `pacific_hex` (for example by
`id`) and pass the result as `data`.

## Examples

``` r
pac_plot_hex()

pac_plot_hex(country = c("Samoa", "Tonga"))


# Fill by a variable of your own
samoa <- subset(pacific_hex, iso3c == "WSM")
samoa$random <- seq_len(nrow(samoa))
pac_plot_hex(samoa, fill = "random")
```
