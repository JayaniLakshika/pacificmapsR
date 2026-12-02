#' Split boundaries into islands
#'
#' Dissolves all features and splits the result into its connected polygons,
#' which is a proxy for islands. Admin boundary files do not usually carry an
#' island identifier, so islands are found geometrically.
#'
#' @param x An sf object, for example from [pac_download_admin()].
#' @param min_area Islands smaller than this area (km^2) are dropped. Use `0`
#'   to keep everything.
#' @return An sf object with one row per island, ordered from largest to
#'   smallest, with columns `island` (rank) and `area_km2`.
#' @export
pac_islands <- function(x, min_area = 0) {
  geom <- sf::st_geometry(sf::st_make_valid(x))
  parts <- geom |>
    sf::st_union() |>
    sf::st_cast("POLYGON")

  out <- sf::st_sf(geometry = parts)
  out$area_km2 <- as.numeric(sf::st_area(out)) / 1e6
  out <- out[out$area_km2 >= min_area, ]
  out <- out[order(out$area_km2, decreasing = TRUE), ]
  out$island <- seq_len(nrow(out))
  out[, c("island", "area_km2", "geometry")]
}

#' Plot each island separately in a patchwork grid
#'
#' Every island gets its own panel and its own extent, so small islands are
#' visible alongside large ones. Panel scales are therefore not comparable;
#' the area is given in each panel title and axes are omitted.
#'
#' @param x An sf object, for example from [pac_download_admin()].
#' @param min_area Islands smaller than this area (km^2) are dropped.
#' @param max_islands Maximum number of islands to plot (the largest are kept).
#' @param ncol Number of columns in the grid. `NULL` chooses a roughly square
#'   layout.
#' @param crs Coordinate reference system for the panels. The default is
#'   Equal Earth Asia-Pacific (EPSG:8859).
#' @param fill Fill and outline colour.
#' @return A patchwork object.
#' @examples
#' \dontrun{
#' tonga <- pac_download_admin("Tonga", admin = "did")
#' pac_plot_islands(tonga, min_area = 1)
#' pac_plot_islands(tonga, max_islands = 6, ncol = 3)
#' }
#' @export
pac_plot_islands <- function(x, min_area = 0, max_islands = 20, ncol = NULL,
                             crs = 8859, fill = "#4a90b8") {
  islands <- pac_islands(x, min_area = min_area)
  if (nrow(islands) == 0) {
    stop("No islands larger than `min_area` (", min_area, " km2).", call. = FALSE)
  }
  islands <- islands[seq_len(min(nrow(islands), max_islands)), ]
  if (is.null(ncol)) ncol <- ceiling(sqrt(nrow(islands)))

  plots <- lapply(seq_len(nrow(islands)), \(i) {
    ggplot2::ggplot(islands[i, ]) +
      ggplot2::geom_sf(fill = fill, colour = fill, linewidth = 0.3) +
      ggplot2::coord_sf(crs = crs) +
      ggplot2::labs(
        title = sprintf("Island %d\n%s km\u00b2", islands$island[i],
                        format(round(islands$area_km2[i], 1), big.mark = ","))
      ) +
      ggplot2::theme_void(base_size = 9) +
      ggplot2::theme(
        plot.title = ggplot2::element_text(size = 7, hjust = 0.5),
        panel.border = ggplot2::element_rect(colour = "grey80", fill = NA),
        plot.margin = ggplot2::margin(4, 4, 4, 4)
      )
  })

  patchwork::wrap_plots(plots, ncol = ncol)
}
