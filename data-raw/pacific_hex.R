# Build the `pacific_hex` data set: one hexagon per admin unit for 14 Pacific
# countries, allocated with sugarbag on a single Pacific-wide grid.
#
# Run from the package root: source("data-raw/pacific_hex.R")
# Needs an internet connection (Pacific Data Hub) and the sugarbag package.

devtools::load_all()
library(dplyr)
library(sf)

# Admin level per country (latest year at each level) -------------------------
# Codes are not comparable across countries, so a mid-level unit was chosen for
# each: provinces, districts, islands or municipalities.
# id_col/name_col are the attribute columns holding the unit code and name.
units_spec <- tibble::tribble(
  ~iso3c, ~admin,      ~id_col, ~name_col,
  "COK",  "cd",        "cdid",  "cd_name",
  "FJI",  "pid",       "pid",   "Province",
  "FSM",  "mid",       "mid",   "m_name",
  "KIR",  "iid",       "iid",   "i_name",
  "MHL",  "aid_buff",  "aid",   "aname",
  "NIU",  "vid",       "vid",   "vname",
  "NRU",  "did",       "did",   "d_name",
  "PLW",  "sid",       "sid",   "sname",
  "SLB",  "pid",       "PID",   "PName",
  "TON",  "did",       "did",   "libgeo",
  "TUV",  "iid",       "iid",   "i_name",
  "VUT",  "pid",       "pid",   "pname",
  "WLF",  "did",       "did",   "dname",
  "WSM",  "did",       "did",   "d_name"
)

units <- purrr::pmap(units_spec, \(iso3c, admin, id_col, name_col) {
  x <- pac_download_admin(iso3c, admin = admin)
  sf::st_sf(
    iso3c = iso3c,
    admin = admin,
    year = x$year[1],
    unit_id = as.character(x[[id_col]]),
    unit_name = as.character(x[[name_col]]),
    geometry = sf::st_geometry(x)
  )
}) |>
  bind_rows() |>
  mutate(id = paste(iso3c, unit_id, sep = "_"))

stopifnot(!anyDuplicated(units$id), !anyNA(units$unit_name))

# Centroids ----------------------------------------------------------------
# Planar centroids of each unit's largest polygon, computed in an Asia-Pacific
# centred projection (EPSG:8859) so units either side of the dateline are
# treated as contiguous. Longitudes are then given on a 0-360 scale.
largest <- units |>
  sf::st_make_valid() |>
  sf::st_transform(8859) |>
  sf::st_cast("POLYGON", warn = FALSE) |>
  group_by(id) |>
  slice_max(as.numeric(sf::st_area(geometry)), n = 1, with_ties = FALSE) |>
  ungroup()

pts <- largest |>
  sf::st_geometry() |>
  sf::st_centroid() |>
  sf::st_transform(4326) |>
  sf::st_coordinates()

centroids <- tibble::tibble(
  id = largest$id,
  longitude = ifelse(pts[, 1] < 0, pts[, 1] + 360, pts[, 1]),
  latitude = pts[, 2]
)

# One focal point per country: allocation starts near these
focal <- centroids |>
  mutate(iso3c = sub("_.*", "", id)) |>
  group_by(iso3c) |>
  summarise(longitude = mean(longitude), latitude = mean(latitude))

# Allocate hexagons ----------------------------------------------------------
# sugarbag measures distances with geosphere, which rejects longitude > 180.
# Rotating longitude is distance-preserving, so work in a frame centred near
# the middle of the region and rotate back afterwards.
rot <- 170
hex_size <- 0.6 # degrees
buffer_dist <- 14 # degrees

centroids_rot <- mutate(centroids, longitude = longitude - rot)
focal_rot <- mutate(focal, longitude = longitude - rot)

hex_grid <- sugarbag::create_grid(centroids_rot, hex_size = hex_size, buffer_dist = buffer_dist)
alloc <- sugarbag::allocate(
  centroids = centroids_rot,
  sf_id = "id",
  hex_grid = hex_grid,
  hex_size = hex_size,
  hex_filter = hex_size * 10,
  width = 30,
  focal_points = focal_rot,
  verbose = FALSE
)

# Hexagon polygons (pointy-top, as in sugarbag::fortify_hexagon) ---------------
hex_polygon <- function(x, y, size) {
  dx <- c(0, 0.5, 0.5, 0, -0.5, -0.5) * size
  dy <- c(-1 / sqrt(3), -1 / (2 * sqrt(3)), 1 / (2 * sqrt(3)), 1 / sqrt(3),
          1 / (2 * sqrt(3)), -1 / (2 * sqrt(3))) * size
  ring <- cbind(x + dx, y + dy)
  sf::st_polygon(list(rbind(ring, ring[1, ])))
}

alloc <- alloc |>
  mutate(hex_long = hex_long + rot) |>
  arrange(match(id, units$id))

pacific_hex <- units |>
  sf::st_drop_geometry() |>
  inner_join(
    transmute(alloc, id = as.character(id), hex_long, hex_lat),
    by = "id"
  ) |>
  mutate(
    geometry = sf::st_sfc(
      purrr::map2(hex_long, hex_lat, hex_polygon, size = hex_size),
      crs = 4326
    )
  ) |>
  sf::st_as_sf() |>
  select(id, iso3c, unit_id, unit_name, admin, year, hex_long, hex_lat, geometry)

stopifnot(nrow(pacific_hex) == nrow(units), !anyDuplicated(paste(pacific_hex$hex_long, pacific_hex$hex_lat)))

usethis::use_data(pacific_hex, overwrite = TRUE)

# Country level: outlines and one hexagon per country --------------------------
# `pacific_countries`: the admin units above dissolved to one (thinned) outline
# per country, with longitude on a 0-360 scale.
pacific_countries <- units |>
  sf::st_make_valid() |>
  group_by(iso3c) |>
  summarise(geometry = sf::st_union(geometry)) |>
  mutate(
    country = countrycode::countrycode(iso3c, "iso3c", "country.name"),
    .after = iso3c
  ) |>
  sf::st_make_valid() |>
  sf::st_shift_longitude()

# `pacific_hex_country`: one hexagon per country, not adjoining. Each country
# is placed near the mean of its unit centroids, using the same longitude
# rotation as above, with a bigger hexagon so that they do not overlap.
country_hex_size <- 3 # degrees

country_pts <- focal |>
  rename(id = iso3c) |>
  mutate(longitude = longitude - rot)

country_alloc <- sugarbag::allocate(
  centroids = country_pts,
  sf_id = "id",
  hex_grid = sugarbag::create_grid(country_pts, hex_size = country_hex_size, buffer_dist = 25),
  hex_size = country_hex_size,
  hex_filter = country_hex_size * 10,
  width = 30,
  focal_points = focal_rot,
  verbose = FALSE
)

pacific_hex_country <- country_alloc |>
  transmute(
    iso3c = as.character(id),
    country = countrycode::countrycode(iso3c, "iso3c", "country.name"),
    hex_long = hex_long + rot,
    hex_lat
  ) |>
  mutate(
    geometry = sf::st_sfc(
      purrr::map2(hex_long, hex_lat, hex_polygon, size = country_hex_size),
      crs = 4326
    )
  ) |>
  sf::st_as_sf() |>
  arrange(iso3c)

stopifnot(nrow(pacific_hex_country) == 14, !anyNA(pacific_hex_country$country))

usethis::use_data(pacific_countries, pacific_hex_country, overwrite = TRUE)
