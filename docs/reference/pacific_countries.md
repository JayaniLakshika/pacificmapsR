# Pacific country outlines

One outline per country for the 14 countries in
[pacific_hex](https://jayanilakshika.github.io/pacificmapsR/reference/pacific_hex.md),
made by dissolving the admin units used there. The geometry is thinned,
so it is suitable for small-scale maps. Longitudes are on a 0-360 scale.
Built by `data-raw/pacific_hex.R`.

## Usage

``` r
pacific_countries
```

## Format

An sf data frame with 14 rows and 3 columns:

- iso3c:

  ISO 3166-1 alpha-3 country code.

- country:

  Country name.

- geometry:

  Country outline, EPSG:4326 with longitude 0-360.

## Source

Boundaries from the Pacific Data Hub, <https://pacificdata.org/data/>.

## See also

[pacific_hex_country](https://jayanilakshika.github.io/pacificmapsR/reference/pacific_hex_country.md)
for a hexagon version.

## Examples

``` r
library(ggplot2)
ggplot(pacific_countries) +
  geom_sf(aes(fill = iso3c, colour = iso3c))
```
