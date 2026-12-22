#' Load forecasts from zoltardata.com in hubverse format
#'
#' `r lifecycle::badge("defunct")` Zoltar (zoltardata.com) has been retired,
#' so there is no longer a service for `collect_zoltar()` to retrieve data from.
#'
#' @param project_name A string naming the Zoltar project to load forecasts from.
#' @param models A character vector of model abbreviations to query.
#' @param timezeros A character vector of timezeros to query, in yyyy-mm-dd
#'   format.
#' @param units A character vector of unit abbreviations to query.
#' @param targets A character vector of target names to query.
#' @param types A character vector of forecast types to query.
#' @param as_of A datetime string that specifies the forecast version.
#' @param point_output_type A string that specifies how to convert Zoltar
#'   `point` forecast data to a hubverse output type.
#' @export
collect_zoltar <- function(
  project_name,
  models = NULL,
  timezeros = NULL,
  units = NULL,
  targets = NULL,
  types = NULL,
  as_of = NULL,
  point_output_type = "median"
) {
  lifecycle::deprecate_stop(
    when = "2.3.0",
    what = "collect_zoltar()",
    details = "Zoltar (zoltardata.com) has been retired."
  )
}
