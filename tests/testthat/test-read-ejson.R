test_that("read_ejson works on missing file", {
  expect_error(read_ejson("data/2010_PHC_Kiribati_EnumArea_3832.geojson"))
})

test_that("read_ejson accepts an sf object", {
  square <- sf::st_sfc(
    sf::st_polygon(list(rbind(c(179, 0), c(-179, 0), c(-179, 1), c(179, 1), c(179, 0)))),
    crs = 4326
  )
  x <- sf::st_sf(id = 1, geometry = square)
  out <- read_ejson(x)
  expect_s3_class(out, "sf")
  expect_equal(sf::st_crs(out)$input, "EPSG:3994")
})
