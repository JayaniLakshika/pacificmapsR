# Get the data into an rda file, to read in the different geojson files
library(httr2)
library(purrr)
library(dplyr)
library(tibble)

res <- request("https://pacificdata.org/data/api/3/action/package_search") |>
  req_url_query(q = "Admin_Boundaries", rows = 100) |>
  req_perform() |>
  resp_body_json()

admin_resources <- res$result$results |>
  map(\(d) {
    map(d$resources, \(r) tibble(dataset = d$name, format = r$format, url = r$url))
  }) |>
  list_flatten() |>
  list_rbind()

# Download the GeoJSON files
dir.create("data-raw/geojson", recursive = TRUE, showWarnings = FALSE)
admin_resources |>
  filter(tolower(format) == "geojson") |>
  mutate(path = file.path("data-raw/geojson", basename(url))) |>
  mutate(walk2(url, path, \(u, p) download.file(u, p, mode = "wb")))

# First attempt
library(tibble)
library(countrycode)
library(readr)
library(dplyr)
pac_filenames <- tribble(~country, ~iso3c, ~path,
  Kiribati, , )