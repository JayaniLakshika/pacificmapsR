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

#' Pacific country outlines
#'
#' One outline per country for the 14 countries in [pacific_hex], made by
#' dissolving the admin units used there. The geometry is thinned, so it is
#' suitable for small-scale maps. Longitudes are on a 0-360 scale. Built by
#' `data-raw/pacific_hex.R`.
#'
#' @format An sf data frame with 14 rows and 3 columns:
#' \describe{
#'   \item{iso3c}{ISO 3166-1 alpha-3 country code.}
#'   \item{country}{Country name.}
#'   \item{geometry}{Country outline, EPSG:4326 with longitude 0-360.}
#' }
#' @source Boundaries from the Pacific Data Hub, <https://pacificdata.org/data/>.
#' @seealso [pacific_hex_country] for a hexagon version.
#' @examples
#' library(ggplot2)
#' ggplot(pacific_countries) +
#'   geom_sf(aes(fill = iso3c, colour = iso3c))
"pacific_countries"

#' Hexagon tile map with one hexagon per country
#'
#' One hexagon for each of the 14 countries in [pacific_countries], placed with
#' the sugarbag package near the middle of the country's units. The hexagons
#' are larger than those in [pacific_hex] and do not need to adjoin. Longitudes
#' are on a 0-360 scale. Built by `data-raw/pacific_hex.R`.
#'
#' @format An sf data frame with 14 rows and 5 columns:
#' \describe{
#'   \item{iso3c}{ISO 3166-1 alpha-3 country code.}
#'   \item{country}{Country name.}
#'   \item{hex_long, hex_lat}{Centre of the hexagon, in degrees (longitude
#'     0-360).}
#'   \item{geometry}{Hexagon polygon, EPSG:4326 with longitude 0-360.}
#' }
#' @source Boundaries from the Pacific Data Hub, <https://pacificdata.org/data/>.
#' @seealso [pac_plot_hex()] to plot it.
#' @examples
#' pac_plot_hex(pacific_hex_country)
"pacific_hex_country"
