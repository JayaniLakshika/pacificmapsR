#' Read an EJSON file or prepare an sf object for plotting
#'
#' Shifts longitudes so objects on either side of the dateline are together,
#' and reprojects to EPSG:3994.
#'
#' @param path Path to the EJSON file, or an sf object (for example from
#'   [pac_download_admin()]).
#' @return A list or sf object
#' @export
read_ejson <- function(path) {
  if (inherits(path, "sf")) {
    return(prepare_sf(path))
  }

  if (!is.character(path) || length(path) != 1 || !file.exists(path)) {
    stop("File not found: ", path, call. = FALSE)
  }

  raw <- jsonlite::read_json(path, simplifyVector = FALSE)

  # If GeoJSON-like structure:
  if (!is.null(raw$type) && raw$type %in% c("FeatureCollection", "Feature")) {
    raw <- prepare_sf(sf::st_read(path, quiet = TRUE))
  }

  # Otherwise return raw list for custom parsing
  raw
}

prepare_sf <- function(x) {
  x |>
    sf::st_shift_longitude() |> ## To shift objects on the oneside of the dateline
    sf::st_transform("EPSG:3994") ## Changes the coordinate reference system which solves the axis label problem
}
