#' Plot the Pacific hexagon tile map
#'
#' Draws [pacific_hex], optionally for some countries only and filled by a
#' variable. The 0-360 longitudes of `pacific_hex` are shifted back to
#' -180 to 180 when every selected hexagon lies east of the dateline, because
#' ggplot2 cannot label a graticule that is entirely above 180 degrees.
#' Axes are omitted since hexagon positions are only approximate.
#'
#' To fill by your own data, join it onto `pacific_hex` (for example by `id`)
#' and pass the result as `data`.
#'
#' @param data An sf object of hexagons with the columns of [pacific_hex].
#' @param country Optional country names or ISO3 codes to keep. `NULL` keeps
#'   all countries.
#' @param fill Name of a column in `data` to fill by. If `NULL`, hexagons are
#'   filled by country when more than one country is shown, and a single
#'   colour otherwise.
#' @param ... Passed to [ggplot2::geom_sf()], for example `colour` or
#'   `linewidth`.
#' @return A ggplot object.
#' @examples
#' pac_plot_hex()
#' pac_plot_hex(country = c("Samoa", "Tonga"))
#'
#' # Fill by a variable of your own
#' samoa <- subset(pacific_hex, iso3c == "WSM")
#' samoa$random <- seq_len(nrow(samoa))
#' pac_plot_hex(samoa, fill = "random")
#' @importFrom ggplot2 .data
#' @export
pac_plot_hex <- function(data = pacificmapsR::pacific_hex, country = NULL, fill = NULL, ...) {
  if (!inherits(data, "sf")) stop("`data` must be an sf object.", call. = FALSE)

  if (!is.null(country)) {
    iso <- to_iso3c(country)
    if (anyNA(iso)) {
      stop("Unrecognised country: ",
           paste(country[is.na(iso)], collapse = ", "), call. = FALSE)
    }
    data <- data[data$iso3c %in% iso, ]
    if (nrow(data) == 0) {
      stop("No hexagons for: ", paste(country, collapse = ", "), call. = FALSE)
    }
  }

  if (!is.null(fill) && !fill %in% names(data)) {
    stop("`fill` column '", fill, "' not found in `data`.", call. = FALSE)
  }
  if (is.null(fill) && length(unique(data$iso3c)) > 1) fill <- "iso3c"

  # Entirely east of the dateline: shift back to the usual -180 to 180 range
  if (sf::st_bbox(data)[["xmin"]] >= 180) {
    crs <- sf::st_crs(data)
    sf::st_geometry(data) <- sf::st_geometry(data) - c(360, 0)
    sf::st_crs(data) <- crs
  }

  mapping <- if (is.null(fill)) {
    ggplot2::aes()
  } else {
    ggplot2::aes(fill = .data[[fill]])
  }

  args <- list(...)
  if (is.null(args$colour) && is.null(args$color)) args$colour <- "white"
  if (is.null(args$linewidth)) args$linewidth <- 0.2
  if (is.null(fill) && is.null(args$fill)) args$fill <- "#4a90b8"

  ggplot2::ggplot(data) +
    do.call(ggplot2::geom_sf, c(list(mapping = mapping), args)) +
    ggplot2::theme_void()
}
