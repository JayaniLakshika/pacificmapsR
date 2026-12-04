# Read an EJSON file or prepare an sf object for plotting

Shifts longitudes so objects on either side of the dateline are
together, and reprojects to EPSG:3994.

## Usage

``` r
read_ejson(path)
```

## Arguments

- path:

  Path to the EJSON file, or an sf object (for example from
  [`pac_download_admin()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_download_admin.md)).

## Value

A list or sf object
