# Hexagon tile map with one hexagon per country

One hexagon for each of the 14 countries in
[pacific_countries](https://jayanilakshika.github.io/pacificmapsR/reference/pacific_countries.md),
placed with the sugarbag package near the middle of the country's units.
The hexagons are larger than those in
[pacific_hex](https://jayanilakshika.github.io/pacificmapsR/reference/pacific_hex.md)
and do not need to adjoin. Longitudes are on a 0-360 scale. Built by
`data-raw/pacific_hex.R`.

## Usage

``` r
pacific_hex_country
```

## Format

An sf data frame with 14 rows and 5 columns:

- iso3c:

  ISO 3166-1 alpha-3 country code.

- country:

  Country name.

- hex_long, hex_lat:

  Centre of the hexagon, in degrees (longitude 0-360).

- geometry:

  Hexagon polygon, EPSG:4326 with longitude 0-360.

## Source

Boundaries from the Pacific Data Hub, <https://pacificdata.org/data/>.

## See also

[`pac_plot_hex()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_plot_hex.md)
to plot it.

## Examples

``` r
pac_plot_hex(pacific_hex_country)
```
