# A small polygon crossing the 180° meridian, like Fiji or Kiribati
dateline_sf <- function() {
  square <- sf::st_sfc(
    sf::st_polygon(list(rbind(
      c(179, -17), c(-179, -17), c(-179, -16), c(179, -16), c(179, -17)
    ))),
    crs = 4326
  )
  sf::st_sf(id = 1, name = "test", geometry = square)
}

test_that("read_ejson errors on missing file", {
  expect_error(read_ejson("does-not-exist.geojson"), "File not found")
})

test_that("read_ejson accepts an sf object and reprojects to EPSG:3994", {
  out <- read_ejson(dateline_sf())
  expect_s3_class(out, "sf")
  expect_equal(sf::st_crs(out)$input, "EPSG:3994")
})

test_that("read_ejson keeps features and attributes", {
  x <- dateline_sf()
  out <- read_ejson(x)
  expect_equal(nrow(out), nrow(x))
  expect_equal(out$id, x$id)
  expect_equal(out$name, x$name)
})

test_that("read_ejson gives the same result for raw and already-shifted input", {
  # README Fiji example: user shifts longitudes by hand before read_ejson()
  raw <- dateline_sf()
  shifted <- sf::st_shift_longitude(raw)

  out_raw <- read_ejson(raw)
  out_shifted <- read_ejson(shifted)

  expect_equal(
    sf::st_coordinates(out_raw),
    sf::st_coordinates(out_shifted),
    tolerance = 1e-6
  )
})

test_that("read_ejson keeps dateline-crossing shapes compact", {
  out <- read_ejson(dateline_sf())
  bb <- sf::st_bbox(out)
  # 2° of longitude near Fiji is about 210 km; a split shape would span the globe
  expect_lt(unname(bb["xmax"] - bb["xmin"]), 500000)
})

test_that("read_ejson reads a GeoJSON file", {
  path <- withr::local_tempfile(fileext = ".geojson")
  sf::st_write(dateline_sf(), path, quiet = TRUE)

  out <- read_ejson(path)
  expect_s3_class(out, "sf")
  expect_equal(sf::st_crs(out)$input, "EPSG:3994")
})

test_that("plot_ejson_map returns a ggplot for raw and prepared data", {
  x <- dateline_sf()
  expect_s3_class(plot_ejson_map(x), "ggplot")
  expect_s3_class(plot_ejson_map(read_ejson(x)), "ggplot")
})
