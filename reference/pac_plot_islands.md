# Plot each island separately in a patchwork grid

Every island gets its own panel and its own extent, so small islands are
visible alongside large ones. Panel scales are therefore not comparable;
the area is given in each panel title and axes are omitted.

## Usage

``` r
pac_plot_islands(
  x,
  min_area = 0,
  max_islands = 20,
  ncol = NULL,
  crs = 8859,
  fill = "#4a90b8"
)
```

## Arguments

- x:

  An sf object, for example from
  [`pac_download_admin()`](https://jayanilakshika.github.io/pacificmapsR/reference/pac_download_admin.md).

- min_area:

  Islands smaller than this area (km^2) are dropped.

- max_islands:

  Maximum number of islands to plot (the largest are kept).

- ncol:

  Number of columns in the grid. `NULL` chooses a roughly square layout.

- crs:

  Coordinate reference system for the panels. The default is Equal Earth
  Asia-Pacific (EPSG:8859).

- fill:

  Fill and outline colour.

## Value

A patchwork object.

## Examples

``` r
if (FALSE) { # \dontrun{
tonga <- pac_download_admin("Tonga", admin = "did")
pac_plot_islands(tonga, min_area = 1)
pac_plot_islands(tonga, max_islands = 6, ncol = 3)
} # }
```
