test_that("pacific_hex is a well-formed hexagon tile map", {
  expect_s3_class(pacific_hex, "sf")
  expect_equal(nrow(pacific_hex), 323)
  expect_equal(length(unique(pacific_hex$iso3c)), 14)
  expect_false(anyDuplicated(pacific_hex$id) > 0)
  expect_false(anyNA(pacific_hex$unit_name))
  expect_true(all(sf::st_geometry_type(pacific_hex) == "POLYGON"))
  expect_true(all(lengths(sf::st_geometry(pacific_hex) |> lapply(\(g) g[[1]][, 1])) == 7))
})

test_that("each hexagon sits on its own grid cell", {
  expect_false(anyDuplicated(paste(pacific_hex$hex_long, pacific_hex$hex_lat)) > 0)
})

test_that("longitudes are on a 0-360 scale across the dateline", {
  bb <- sf::st_bbox(pacific_hex)
  expect_gte(bb[["xmin"]], 0)
  expect_lte(bb[["xmax"]], 360)
  expect_gt(bb[["xmax"]], 180)
})
