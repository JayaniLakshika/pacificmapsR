fake_resources <- tibble::tibble(
  dataset = c("2010_kir_phc_admin_boundaries", "2010_kir_phc_admin_boundaries",
              "2018_kir_hhl_admin_boundaries", "2018_kir_hhl_admin_boundaries"),
  year = c(2010L, 2010L, 2018L, 2018L),
  iso3c = "KIR",
  admin = c("eaid", "vid", "eaid", "iid"),
  epsg = 4326L,
  format = "GeoJSON",
  url = c(
    "https://example.org/2010_phc_kir_eaid_4326.geojson",
    "https://example.org/2010_phc_kir_vid_4326.geojson",
    "https://example.org/2018_hhl_kir_eaid_4326.geojson",
    "https://example.org/2018_hhl_kir_iid_4326.geojson"
  )
)

# Pre-populate the cache dir so no download is attempted
local_fake_cache <- function(res, env = parent.frame()) {
  dest <- withr::local_tempdir(.local_envir = env)
  square <- sf::st_sfc(
    sf::st_polygon(list(rbind(c(0, 0), c(1, 0), c(1, 1), c(0, 1), c(0, 0)))),
    crs = 4326
  )
  for (u in res$url) {
    sf::write_sf(sf::st_sf(id = 1, geometry = square), file.path(dest, basename(u)))
  }
  dest
}

test_that("latest year is chosen by default", {
  testthat::local_mocked_bindings(pac_admin_resources = function(country = NULL) fake_resources)
  dest <- local_fake_cache(fake_resources)

  out <- pac_download_admin("KIR", admin = "eaid", keep = 1, dest = dest)
  expect_s3_class(out, "sf")
  expect_equal(unique(out$year), 2018L)
  expect_equal(unique(out$admin), "eaid")
  expect_equal(unique(out$iso3c), "KIR")
})

test_that("a specific year can be requested", {
  testthat::local_mocked_bindings(pac_admin_resources = function(country = NULL) fake_resources)
  dest <- local_fake_cache(fake_resources)

  out <- pac_download_admin("KIR", admin = "eaid", year = 2010, keep = 1, dest = dest)
  expect_equal(unique(out$year), 2010L)
})

test_that("latest year is per admin level, not global", {
  testthat::local_mocked_bindings(pac_admin_resources = function(country = NULL) fake_resources)
  dest <- local_fake_cache(fake_resources)

  # vid only exists in 2010, even though 2018 exists for other levels
  out <- pac_download_admin("KIR", admin = "vid", keep = 1, dest = dest)
  expect_equal(unique(out$year), 2010L)
})

test_that("admin matching is case-insensitive", {
  testthat::local_mocked_bindings(pac_admin_resources = function(country = NULL) fake_resources)
  dest <- local_fake_cache(fake_resources)

  out <- pac_download_admin("KIR", admin = "VID", keep = 1, dest = dest)
  expect_equal(unique(out$admin), "vid")
})

test_that("missing admin lists available codes and years", {
  testthat::local_mocked_bindings(pac_admin_resources = function(country = NULL) fake_resources)

  expect_error(pac_download_admin("KIR"), "eaid: 2010, 2018")
  expect_error(pac_download_admin("KIR"), "vid: 2010")
})

test_that("unknown admin level or year errors", {
  testthat::local_mocked_bindings(pac_admin_resources = function(country = NULL) fake_resources)

  expect_error(pac_download_admin("KIR", admin = "zzz"), "No admin level")
  expect_error(pac_download_admin("KIR", admin = "vid", year = 2018), "year 2018")
})

test_that("no resources in requested format errors", {
  testthat::local_mocked_bindings(pac_admin_resources = function(country = NULL) fake_resources)

  expect_error(pac_download_admin("KIR", admin = "vid", format = "GPKG"), "No GPKG")
})

test_that("country must be a single value", {
  expect_error(pac_download_admin(c("KIR", "FJI"), admin = "vid"), "single value")
})

test_that("pac_admin_resources parses API responses", {
  body <- list(result = list(results = list(
    list(
      name = "2017_fji_phc_admin_boundaries",
      resources = list(
        list(format = "GeoJSON", url = "https://example.org/2017_phc_fji_eaid_4326.geojson"),
        list(format = "GeoJSON", url = "https://example.org/2017_phc_fji_pid_4326.geojson")
      )
    ),
    list(
      name = "coastal-population-dataset-kir",
      resources = list(list(format = "GeoJSON", url = "https://example.org/x.geojson"))
    )
  )))

  httr2::local_mocked_responses(function(req) {
    httr2::response_json(body = body)
  })

  out <- pac_admin_resources("Fiji")
  expect_equal(nrow(out), 2)
  expect_equal(out$admin, c("eaid", "pid"))
  expect_equal(unique(out$year), 2017L)
  expect_equal(unique(out$iso3c), "FJI")
  expect_equal(unique(out$epsg), 4326L)
})
