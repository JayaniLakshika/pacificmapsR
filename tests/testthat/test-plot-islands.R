two_islands <- function() {
  sq <- \(x, y, s) sf::st_polygon(list(rbind(
    c(x, y), c(x + s, y), c(x + s, y + s), c(x, y + s), c(x, y)
  )))
  # Two touching districts forming one island, plus one smaller separate island
  geom <- sf::st_sfc(sq(0, 0, 1), sq(1, 0, 1), sq(5, 5, 0.1), crs = 4326)
  sf::st_sf(id = 1:3, geometry = geom)
}

test_that("pac_islands dissolves features and splits into islands", {
  isl <- pac_islands(two_islands())
  expect_s3_class(isl, "sf")
  expect_equal(nrow(isl), 2)
  expect_equal(isl$island, 1:2)
  expect_true(isl$area_km2[1] > isl$area_km2[2])
})

test_that("pac_islands drops islands below min_area", {
  isl <- pac_islands(two_islands(), min_area = 1000)
  expect_equal(nrow(isl), 1)
})

test_that("pac_plot_islands returns a patchwork of one panel per island", {
  p <- pac_plot_islands(two_islands())
  expect_s3_class(p, "patchwork")
  expect_length(p$patches$plots, 1)
})

test_that("max_islands keeps the largest islands", {
  p <- pac_plot_islands(two_islands(), max_islands = 1)
  expect_length(p$patches$plots, 0)
})

test_that("pac_plot_islands errors when nothing is left", {
  expect_error(pac_plot_islands(two_islands(), min_area = 1e9), "No islands")
})
