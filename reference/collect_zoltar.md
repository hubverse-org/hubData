# Load forecasts from zoltardata.com in hubverse format

**\[defunct\]** Zoltar (zoltardata.com) has been retired, so there is no
longer a service for `collect_zoltar()` to retrieve data from.

## Usage

``` r
collect_zoltar(
  project_name,
  models = NULL,
  timezeros = NULL,
  units = NULL,
  targets = NULL,
  types = NULL,
  as_of = NULL,
  point_output_type = "median"
)
```

## Arguments

- project_name:

  A string naming the Zoltar project to load forecasts from.

- models:

  A character vector of model abbreviations to query.

- timezeros:

  A character vector of timezeros to query, in yyyy-mm-dd format.

- units:

  A character vector of unit abbreviations to query.

- targets:

  A character vector of target names to query.

- types:

  A character vector of forecast types to query.

- as_of:

  A datetime string that specifies the forecast version.

- point_output_type:

  A string that specifies how to convert Zoltar `point` forecast data to
  a hubverse output type.
