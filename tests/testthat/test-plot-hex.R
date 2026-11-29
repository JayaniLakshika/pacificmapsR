test_that("pac_plot_hex returns a ggplot for all countries", {
  p <- pac_plot_hex()
  expect_s3_class(p, "ggplot")
  expect_equal(nrow(p$data), nrow(pacific_hex))
})

test_that("country filter accepts names and codes", {
  expect_equal(unique(pac_plot_hex(country = "Samoa")$data$iso3c), "WSM")
  expect_setequal(unique(pac_plot_hex(country = c("TON", "Samoa"))$data$iso3c),
                  c("TON", "WSM"))
})

test_that("countries entirely east of the dateline are shifted to -180..180", {
  bb <- sf::st_bbox(pac_plot_hex(country = "Samoa")$data)
  expect_lt(bb[["xmax"]], 0)
  # Straddling the dateline is left on the 0-360 scale
  bb2 <- sf::st_bbox(pac_plot_hex(country = "Fiji")$data)
  expect_gt(bb2[["xmin"]], 0)
})

test_that("fill defaults to country only when several are shown", {
  expect_true("fill" %in% names(pac_plot_hex()$layers[[1]]$mapping))
  expect_false("fill" %in% names(pac_plot_hex(country = "Samoa")$layers[[1]]$mapping))
})

test_that("fill by a column and error cases", {
  samoa <- subset(pacific_hex, iso3c == "WSM")
  samoa$x <- seq_len(nrow(samoa))
  expect_s3_class(pac_plot_hex(samoa, fill = "x"), "ggplot")
  expect_error(pac_plot_hex(samoa, fill = "nope"), "not found")
  expect_error(pac_plot_hex(country = "Atlantis"), "Unrecognised")
  expect_error(pac_plot_hex(country = "Fiji", data = subset(pacific_hex, iso3c == "TON")), "No hexagons")
  expect_error(pac_plot_hex(data = data.frame(a = 1)), "sf object")
})

test_that("every country plots without error", {
  for (iso in unique(pacific_hex$iso3c)) {
    expect_no_error(ggplot2::ggplot_build(pac_plot_hex(country = iso)))
  }
})
