#' Hexagon tile map of Pacific admin units
#'
#' One hexagon for each admin unit of 14 Pacific countries, placed on a single
#' Pacific-wide grid with the sugarbag package. The grid keeps units roughly
#' where they are geographically, while giving every unit the same visual size.
#' Longitudes are on a 0-360 scale so that countries either side of the
#' dateline (Fiji, Kiribati, Tuvalu, Samoa, Tonga and others) are contiguous.
#'
#' Admin level codes are not comparable across countries, so a mid-level unit
#' was chosen for each: provinces, districts, islands or municipalities (see
#' the `admin` column). Each country uses the most recent year available for
#' that level. The data set is built by `data-raw/pacific_hex.R`.
#'
#' @format An sf data frame with 323 rows and 9 columns:
#' \describe{
#'   \item{id}{Unique unit identifier, `iso3c` and `unit_id` joined by `_`.}
#'   \item{iso3c}{ISO 3166-1 alpha-3 country code.}
#'   \item{unit_id}{Unit code from the source file.}
#'   \item{unit_name}{Unit name from the source file.}
#'   \item{admin}{Admin level code in the Pacific Data Hub file names.}
#'   \item{year}{Year of the source boundaries.}
#'   \item{hex_long, hex_lat}{Centre of the hexagon, in degrees (longitude
#'     0-360).}
#'   \item{geometry}{Hexagon polygon, EPSG:4326 with longitude 0-360.}
#' }
#' @source Boundaries from the Pacific Data Hub, <https://pacificdata.org/data/>.
#' @examples
#' library(ggplot2)
#' ggplot(pacific_hex) +
#'   geom_sf(aes(fill = iso3c), colour = "white", linewidth = 0.2)
"pacific_hex"
