# The `mean` row of the simple test hub, the only row whose `output_type_id`
# is `NA`.
mean_row <- list(
  model_id = "hub-baseline",
  origin_date = as.Date("2022-10-01"),
  target = "wk inc flu hosp",
  horizon = 1L,
  location = "US",
  age_group = NA_character_,
  output_type = "mean",
  output_type_id = NA_real_,
  value = 150L
)

test_that("collect_hub works on local simple forecasting hub", {
  # Simple forecasting Hub example ----

  hub_path <- system.file("testhubs/simple", package = "hubUtils")
  hub_con <- connect_hub(hub_path)

  # Collect whole hub
  out <- collect_hub(hub_con)
  expect_s3_class(
    out,
    c("model_out_tbl", "tbl_df", "tbl", "data.frame"),
    exact = TRUE
  )
  expect_identical(
    names(out),
    c(
      "model_id",
      "origin_date",
      "target",
      "horizon",
      "location",
      "age_group",
      "output_type",
      "output_type_id",
      "value"
    )
  )
  expect_identical(nrow(out), 599L)
  expect_identical(
    vapply(out, function(col) class(col)[1], character(1)),
    c(
      model_id = "character",
      origin_date = "Date",
      target = "character",
      horizon = "integer",
      location = "character",
      age_group = "character",
      output_type = "character",
      output_type_id = "numeric",
      value = "integer"
    )
  )

  # Collect after filtering
  out <- dplyr::filter(hub_con, is.na(output_type_id)) |>
    collect_hub()
  expect_s3_class(
    out,
    c("model_out_tbl", "tbl_df", "tbl", "data.frame"),
    exact = TRUE
  )
  expect_identical(as.list(out), mean_row)

  # Pass arguments to as_model_out_tbl
  out <- dplyr::filter(hub_con, is.na(output_type_id)) |>
    collect_hub(remove_empty = TRUE)
  expect_s3_class(
    out,
    c("model_out_tbl", "tbl_df", "tbl", "data.frame"),
    exact = TRUE
  )
  expect_identical(as.list(out), mean_row[names(mean_row) != "age_group"])

  # Check that tibble returned and message issued when coercion to
  # model_out_tbl not possible
  expect_snapshot(
    out <- dplyr::filter(hub_con, is.na(output_type_id)) |>
      dplyr::select(target) |>
      collect_hub()
  )
  expect_s3_class(out, c("tbl_df", "tbl", "data.frame"), exact = TRUE)
  expect_identical(as.list(out), list(target = "wk inc flu hosp"))

  # Check that silencing works when coercion not possible
  expect_silent(
    out <- dplyr::filter(hub_con, is.na(output_type_id)) |>
      dplyr::select(target) |>
      collect_hub(silent = TRUE)
  )
  expect_s3_class(out, c("tbl_df", "tbl", "data.frame"), exact = TRUE)
  expect_identical(as.list(out), list(target = "wk inc flu hosp"))
})

test_that("collect_hub() returns plain (non-ALTREP) R vectors", {
  # Guard against arrow returning ALTREP-backed columns from dplyr::collect(),
  # which silently corrupt save() / serialize() in R sessions without arrow
  # installed (hubverse-org/hubData#141). arrow's own is_arrow_altrep()
  # detector is unexported in recent arrow versions, so we use the SEXP-level
  # inspect output (the canonical verification noted in the issue): ALTREP
  # views are tagged with an "arrow::array_*" class identifier.
  is_arrow_altrep <- function(x) {
    any(grepl(
      "arrow::array_",
      utils::capture.output(.Internal(inspect(x))),
      fixed = TRUE
    ))
  }

  hub_path <- system.file("testhubs/simple", package = "hubUtils")
  hub_con <- connect_hub(hub_path)
  out <- collect_hub(hub_con)

  for (col in names(out)) {
    expect_false(
      is_arrow_altrep(out[[col]]),
      info = sprintf("column %s is arrow-ALTREP", col)
    )
  }
})

test_that("collect_hub() does not leak arrow.use_altrep option", {
  hub_path <- system.file("testhubs/simple", package = "hubUtils")
  hub_con <- connect_hub(hub_path)

  before <- getOption("arrow.use_altrep")
  collect_hub(hub_con)
  expect_identical(getOption("arrow.use_altrep"), before)
})

test_that("collect_hub returns NULL with warning when model output folder is empty", {
  hub_path <- system.file("testhubs/empty", package = "hubUtils")
  hub_con <- suppressWarnings(connect_hub(hub_path))
  # Collect whole hub
  expect_snapshot(collect_hub(hub_con))
})


test_that("collect_hub works on model output directories", {
  mod_out_path <- system.file(
    "testhubs/simple/model-output",
    package = "hubUtils"
  )
  mod_out_con <- connect_model_output(mod_out_path)

  expect_s3_class(
    collect_hub(mod_out_con),
    c("model_out_tbl", "tbl_df", "tbl", "data.frame"),
    exact = TRUE
  )

  # Without a hub config, the schema comes from the model output files, and
  # it has no `age_group` column.
  out <- dplyr::filter(mod_out_con, is.na(output_type_id)) |>
    collect_hub()
  expect_s3_class(
    out,
    c("model_out_tbl", "tbl_df", "tbl", "data.frame"),
    exact = TRUE
  )
  expect_identical(as.list(out), mean_row[names(mean_row) != "age_group"])

  # Check behaviour when coercion to model_out_tbl not possible
  expect_snapshot(
    out <- dplyr::filter(mod_out_con, is.na(output_type_id)) |>
      dplyr::select(target) |>
      collect_hub()
  )
  expect_s3_class(out, c("tbl_df", "tbl", "data.frame"), exact = TRUE)
  expect_identical(as.list(out), list(target = "wk inc flu hosp"))

  expect_silent(
    out <- dplyr::filter(mod_out_con, is.na(output_type_id)) |>
      dplyr::select(target) |>
      collect_hub(silent = TRUE)
  )
  expect_s3_class(out, c("tbl_df", "tbl", "data.frame"), exact = TRUE)
  expect_identical(as.list(out), list(target = "wk inc flu hosp"))
})
