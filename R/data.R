pdh_api <- "https://pacificdata.org/data/api/3/action/package_search"

#' List Pacific Data Hub admin boundary resources
#'
#' Queries the Pacific Data Hub CKAN API for `Admin_Boundaries` datasets and
#' returns one row per downloadable resource.
#'
#' @param country Optional country name or ISO3 code (e.g. "Fiji", "FJI").
#'   If `NULL`, all countries are returned.
#' @return A tibble with columns `dataset`, `year`, `iso3c`, `admin` (level code parsed from the file name), `epsg`, `format`, `url`.
#' @examples
#' \dontrun{
#' pac_admin_resources()
#' pac_admin_resources("Fiji")
#' pac_admin_resources(c("TON", "Vanuatu"))
#' }
#' @export
pac_admin_resources <- function(country = NULL) {
  res <- httr2::request(pdh_api) |>
    httr2::req_url_query(q = "Admin_Boundaries", rows = 1000) |>
    httr2::req_perform() |>
    httr2::resp_body_json()

  out <- res$result$results |>
    purrr::map(\(d) {
      purrr::map(d$resources, \(r) {
        tibble::tibble(
          dataset = d$name,
          format = if (is.null(r$format)) NA_character_ else r$format,
          url = r$url
        )
      })
    }) |>
    purrr::list_flatten() |>
    purrr::list_rbind()

  # Keep only datasets named like <year>_<country>_..._admin_boundaries
  out <- out[grepl("^\\d{4}_[a-z]+_.*admin_boundaries$", out$dataset), ]
  out$year <- as.integer(substr(out$dataset, 1, 4))
  tok <- sub("^\\d{4}_([a-z]+)_.*", "\\1", out$dataset)
  out$iso3c <- ifelse(
    nchar(tok) == 3,
    toupper(tok),
    suppressWarnings(countrycode::countrycode(tok, "country.name", "iso3c"))
  )
  # countrycode does not know the combined Wallis and Futuna token
  out$iso3c[tok == "wallisfutuna"] <- "WLF"

  if (!is.null(country)) {
    iso <- to_iso3c(country)
    out <- out[!is.na(out$iso3c) & out$iso3c %in% iso, ]
  }
  # File names look like <year>_<source>_<iso3>_<admin code>_<epsg>.<ext>
  stem <- sub("\\.[A-Za-z]+$", "", basename(out$url))
  parts <- strsplit(stem, "_")
  out$epsg <- as.integer(vapply(parts, \(p) p[length(p)], ""))
  out$admin <- vapply(parts, \(p) {
    # Drop leading year, source, iso3 and trailing epsg
    paste(p[-c(1:3, length(p))], collapse = "_")
  }, "")
  out[, c("dataset", "year", "iso3c", "admin", "epsg", "format", "url")]
}

#' Download, thin and read Pacific admin boundaries for one country
#'
#' Downloads a single admin level (e.g. `"vid"` for villages) for one country,
#' reads it, simplifies the geometry with [rmapshaper::ms_simplify()] and
#' returns an sf object in EPSG:4326.
#'
#' @param country A single country name or ISO3 code.
#' @param admin Admin level code, as in the file names (e.g. `"eaid"`, `"vid"`).
#'   If `NULL`, an error lists the codes available for the country.
#' @param year `"latest"` (default) uses the most recent year that has `admin`;
#'   or give a specific year.
#' @param keep Proportion of vertices to retain when thinning (0-1). Use `1`
#'   to skip thinning.
#' @param format Resource format, `"GeoJSON"` (default) or `"GPKG"`.
#' @param dest Directory to cache downloaded files.
#' @return An sf object with `iso3c`, `year` and `admin` columns added.
#' @examples
#' \dontrun{
#' # List the admin levels and years available for a country
#' pac_admin_resources("Kiribati")
#'
#' # Most recent village boundaries, thinned to 5% of vertices
#' kir_vid <- pac_download_admin("Kiribati", admin = "vid")
#'
#' # A specific year, with less aggressive thinning
#' pac_download_admin("Kiribati", admin = "vid", year = 2010, keep = 0.1)
#'
#' # No thinning
#' pac_download_admin("Fiji", admin = "pid", keep = 1)
#' }
#' @export
pac_download_admin <- function(country, admin = NULL, year = "latest",
                               keep = 0.05, format = "GeoJSON",
                               dest = "data-raw/geojson") {
  if (length(country) != 1) stop("`country` must be a single value.", call. = FALSE)
  res <- pac_admin_resources(country)
  res <- res[!is.na(res$format) & tolower(res$format) == tolower(format), ]
  res <- res[!duplicated(res$url), ]
  if (nrow(res) == 0) {
    stop("No ", format, " admin boundary resources found for: ", country,
         call. = FALSE)
  }

  if (is.null(admin)) {
    avail <- stats::aggregate(year ~ admin, res,
                              \(y) paste(sort(unique(y)), collapse = ", "))
    stop("Choose `admin` from (code: years): ",
         paste0(avail$admin, ": ", avail$year, collapse = "; "), call. = FALSE)
  }
  res <- res[tolower(res$admin) == tolower(admin), ]
  if (nrow(res) == 0) stop("No admin level '", admin, "' for ", country, call. = FALSE)

  yr <- if (identical(year, "latest")) max(res$year) else as.integer(year)
  res <- res[res$year == yr, ]
  if (nrow(res) == 0) stop("No '", admin, "' data for year ", year, call. = FALSE)
  res <- res[1, ]

  dir.create(dest, recursive = TRUE, showWarnings = FALSE)
  path <- file.path(dest, basename(res$url))
  if (!file.exists(path)) utils::download.file(res$url, path, mode = "wb", quiet = TRUE)

  out <- sf::read_sf(path)
  if (is.na(sf::st_crs(out))) sf::st_crs(out) <- res$epsg
  out <- sf::st_make_valid(out)
  if (keep < 1) {
    out <- rmapshaper::ms_simplify(out, keep = keep, keep_shapes = TRUE)
  }
  out <- sf::st_transform(out, 4326)
  out$iso3c <- res$iso3c
  out$year <- res$year
  out$admin <- res$admin
  out
}

to_iso3c <- function(x) {
  is_code <- nchar(x) == 3 & x == toupper(x)
  ifelse(
    is_code, x,
    suppressWarnings(countrycode::countrycode(x, "country.name", "iso3c"))
  )
}
