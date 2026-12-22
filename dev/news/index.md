# Changelog

## hubData (development version)

## hubData 2.3.0

- [`collect_zoltar()`](https://hubverse-org.github.io/hubData/dev/reference/collect_zoltar.md)
  is now defunct and errors when called, because Zoltar (zoltardata.com)
  has been retired. hubData no longer depends on the `zoltr` package,
  which has been archived on CRAN
  ([\#173](https://github.com/hubverse-org/hubData/issues/173)).

## hubData 2.2.3

- [`create_hub_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_hub_schema.md)
  now includes task ID columns from every model task in a round, not
  only the first
  ([\#157](https://github.com/hubverse-org/hubData/issues/157)).
  Requires hubUtils \>= 1.3.0.

## hubData 2.2.2

- Fixed bug where
  [`connect_hub()`](https://hubverse-org.github.io/hubData/dev/reference/connect_hub.md)
  returned an empty connection (with only a “No files of file format
  found” warning) for cloud (S3) hubs whose `admin.json` declares a
  non-parquet submission format such as `csv`
  ([\#148](https://github.com/hubverse-org/hubData/issues/148)). The
  hubverse cloud sync always writes `model-output/` to parquet on S3,
  regardless of the declared submission format, so
  [`connect_hub()`](https://hubverse-org.github.io/hubData/dev/reference/connect_hub.md)
  now also accepts parquet on S3 when `file_format` is not supplied.
  Local hubs are unaffected, and hubs that genuinely store the declared
  format on S3 continue to read exactly as before.

## hubData 2.2.1

- Fixed bug in
  [`collect_hub()`](https://hubverse-org.github.io/hubData/dev/reference/collect_hub.md)
  that caused returned tibbles to contain arrow-ALTREP-backed columns
  rather than plain materialised R vectors
  ([\#141](https://github.com/hubverse-org/hubData/issues/141)). The
  ALTREP views could not be safely
  [`save()`](https://rdrr.io/r/base/save.html)d,
  [`serialize()`](https://rdrr.io/r/base/serialize.html)d, or sent to
  parallel workers in R sessions without `arrow` installed, silently
  corrupting columns (most came back length-0).
  [`collect_hub()`](https://hubverse-org.github.io/hubData/dev/reference/collect_hub.md)
  now sets `arrow.use_altrep = FALSE` for the duration of the call,
  restoring the long-standing
  [`dplyr::collect()`](https://dplyr.tidyverse.org/reference/compute.html)
  contract of materialising into plain in-memory R vectors. Users who
  want lazy / ALTREP-friendly access can continue to use
  [`connect_hub()`](https://hubverse-org.github.io/hubData/dev/reference/connect_hub.md)
  and work with the arrow dataset directly.

## hubData 2.2.0

- Fixed bug in
  [`load_model_metadata()`](https://hubverse-org.github.io/hubData/dev/reference/load_model_metadata.md)
  that caused array-valued top-level fields in model metadata YAML files
  to parse incorrectly or fail to parse at all
  ([\#137](https://github.com/hubverse-org/hubData/issues/137)).
  Array-valued top-level fields are now translated into list columns,
  per the function specification. **Note**: The bug also meant that
  length-1 top-level arrays parsed equivalently to top-level scalars,
  e.g. both `y: "x"` and `y: ["x"]` parsed as a character column `y`
  with value `x`. With the fix, those entries parse differently:
  `y: "x"` parses as a character column; `y: ["x"]` parses as a list
  column. Thanks [@dylanhmorris](https://github.com/dylanhmorris).

## hubData 2.1.0

### New features and improvements

- Added `date_col` parameter to
  [`create_oracle_output_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_oracle_output_schema.md)
  and
  [`connect_target_oracle_output()`](https://hubverse-org.github.io/hubData/dev/reference/connect_target_oracle_output.md)
  to match time-series functionality
  ([\#121](https://github.com/hubverse-org/hubData/issues/121)). In
  inference mode (when `target-data.json` is not present), users can now
  specify which column contains date information to ensure it’s typed as
  [`date32()`](https://arrow.apache.org/docs/r/reference/data-type.html).
  The parameter is ignored in v6+ config mode where date columns are
  defined in the configuration.

### Bug fixes and minor improvements

- [`create_timeseries_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_timeseries_schema.md)
  and
  [`create_oracle_output_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_oracle_output_schema.md)
  now issue a warning instead of an error when no date column is
  detected during schema inference (when `target-data.json` config is
  not present)
  ([\#119](https://github.com/hubverse-org/hubData/issues/119)). This
  allows schema creation to succeed and enables validation tools to
  properly catch and report missing date columns with better error
  messages.

## hubData 2.0.0

### Breaking changes

- **BREAKING:** Changed default value of `skip_checks` parameter from
  `FALSE` to `TRUE` in
  [`connect_hub()`](https://hubverse-org.github.io/hubData/dev/reference/connect_hub.md)
  ([\#114](https://github.com/hubverse-org/hubData/issues/114)). This
  significantly improves performance, especially for large cloud hubs
  (AWS S3, GCS), by skipping file validation checks that require high
  I/O operations. The previous default behavior of detecting and
  excluding invalid files can still be accessed by explicitly setting
  `skip_checks = FALSE`. This change aligns with the Python hubdata
  package default and reflects that hubs validated through
  hubValidations should not require additional file checks. Users with
  model output directories containing invalid files should either:
  - Use the `ignore_files` argument to exclude specific files, or
  - Set `skip_checks = FALSE` explicitly, or
  - Ensure their model-output directories contain only valid model
    output files
- Note:
  [`connect_model_output()`](https://hubverse-org.github.io/hubData/dev/reference/connect_hub.md)
  retains its default of `skip_checks = FALSE` as it is designed for
  working with model output directories that may be in draft form.

### New features and improvements

- Added comprehensive “Accessing Target Data” vignette demonstrating how
  to use
  [`connect_target_timeseries()`](https://hubverse-org.github.io/hubData/dev/reference/connect_target_timeseries.md)
  and
  [`connect_target_oracle_output()`](https://hubverse-org.github.io/hubData/dev/reference/connect_target_oracle_output.md)
  to access target data, including filtering, joining with model
  outputs, and working with cloud-based hubs
  ([\#108](https://github.com/hubverse-org/hubData/issues/108)).
- Added
  [`r_to_arrow_datatypes()`](https://hubverse-org.github.io/hubData/dev/reference/r_to_arrow_datatypes.md)
  function providing an inverse mapping from R data types to Arrow data
  types, enabling vectorized type conversion when processing
  `target-data.json` configurations
  ([\#107](https://github.com/hubverse-org/hubData/issues/107)).
- Enhanced
  [`create_timeseries_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_timeseries_schema.md)
  and
  [`create_oracle_output_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_oracle_output_schema.md)
  to support config-based schema creation when `target-data.json`
  (v6.0.0+) is present
  ([\#107](https://github.com/hubverse-org/hubData/issues/107)). This
  enables fast, deterministic schema creation without filesystem I/O,
  especially beneficial for cloud storage. Functions automatically fall
  back to inference-based schema creation for pre-v6 hubs or hubs
  without `target-data.json`, maintaining backward compatibility. This
  functionality is propagated to
  [`connect_target_timeseries()`](https://hubverse-org.github.io/hubData/dev/reference/connect_target_timeseries.md)
  and
  [`connect_target_oracle_output()`](https://hubverse-org.github.io/hubData/dev/reference/connect_target_oracle_output.md),
  which use these schema creation functions internally.
- Enhanced documentation for
  [`connect_target_timeseries()`](https://hubverse-org.github.io/hubData/dev/reference/connect_target_timeseries.md)
  and
  [`connect_target_oracle_output()`](https://hubverse-org.github.io/hubData/dev/reference/connect_target_oracle_output.md)
  to clarify column ordering behavior: v6+ Parquet files are reordered
  to hubverse convention, while CSV files preserve original ordering to
  avoid column name/position mismatches during collection
  ([\#107](https://github.com/hubverse-org/hubData/issues/107)).
- Added
  [`get_target_data_colnames()`](https://hubverse-org.github.io/hubData/dev/reference/get_target_data_colnames.md)
  function for extracting and ordering expected column names for target
  data from target-data.json configuration files
  ([\#109](https://github.com/hubverse-org/hubData/issues/109)).

## hubData 1.5.0

- Added Arrow schema utilities for safely converting and validating
  column types from
  [`arrow::Schema`](https://arrow.apache.org/docs/r/reference/Schema-class.html)
  objects:
  - [`as_r_schema()`](https://hubverse-org.github.io/hubData/dev/reference/as_r_schema.md):
    Converts an Arrow schema to a named character vector of equivalent R
    types (e.g., `"int32"` → `"integer"`). Errors on unsupported types.
  - [`arrow_schema_to_string()`](https://hubverse-org.github.io/hubData/dev/reference/as_r_schema.md):
    Extracts the raw Arrow type strings for field in a schema.
  - [`is_supported_arrow_type()`](https://hubverse-org.github.io/hubData/dev/reference/as_r_schema.md):
    Returns a named logical vector indicating which schema fields have
    supported types.
  - [`validate_arrow_schema()`](https://hubverse-org.github.io/hubData/dev/reference/as_r_schema.md):
    Validates that all field types in an Arrow schema are supported.
    Throws a helpful error otherwise.
- Added `arrow_to_r_datatypes`, a named character vector defining the
  mapping of safe and portable Arrow types to their R equivalents.
- Added `r_schema` argument to
  [`create_timeseries_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_timeseries_schema.md)
  and
  [`create_oracle_output_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_oracle_output_schema.md)
  functions to enable returning the schema as a vector of R data types
  instead of an
  [`arrow::Schema`](https://arrow.apache.org/docs/r/reference/Schema-class.html)
  object ([\#95](https://github.com/hubverse-org/hubData/issues/95))
- Added `output_type_id_datatype` argument to
  [`create_oracle_output_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_oracle_output_schema.md)
  and
  [`connect_target_oracle_output()`](https://hubverse-org.github.io/hubData/dev/reference/connect_target_oracle_output.md)
  functions to allow users to explicitly specify the data type of the
  `output_type_id` column in the schema. This ensuring compatibility
  with
  [`create_hub_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_hub_schema.md)
  and
  [`connect_hub()`](https://hubverse-org.github.io/hubData/dev/reference/connect_hub.md)
  ([\#95](https://github.com/hubverse-org/hubData/issues/95)).
- (Internal) Refactored target data schema and connection tests to use
  embedded example hubs and reusable schema fixtures, improving
  reliability and making tests independent of dataset size and ordering.
- Added utilities for working with hive-partitioned data file paths:
  - [`extract_hive_partitions()`](https://hubverse-org.github.io/hubData/dev/reference/extract_hive_partitions.md)
    for extracting key value pairs from paths to hive-partitioned data
    files.
  - [`is_hive_partitioned_path()`](https://hubverse-org.github.io/hubData/dev/reference/is_hive_partitioned_path.md)
    for checking if a path is hive-partitioned.
- [`create_oracle_output_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_oracle_output_schema.md)
  and
  [`create_timeseries_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_timeseries_schema.md)
  now define a schema for hive-partitions whose data types are defined
  in the `tasks.json config`
  ([\#89](https://github.com/hubverse-org/hubData/issues/89)).

## hubData 1.4.0

- Added
  [`connect_target_timeseries()`](https://hubverse-org.github.io/hubData/dev/reference/connect_target_timeseries.md)
  function (experimental) for accessing time-series target data from a
  hub ([\#71](https://github.com/hubverse-org/hubData/issues/71)). This
  includes accessing target data from cloud hubs
  ([\#75](https://github.com/hubverse-org/hubData/issues/75)).
- Added
  [`create_timeseries_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_timeseries_schema.md)
  function for creating a schema for time-series target data
  ([\#71](https://github.com/hubverse-org/hubData/issues/71)).
- Added
  [`connect_target_oracle_output()`](https://hubverse-org.github.io/hubData/dev/reference/connect_target_oracle_output.md)
  function (experimental) for accessing oracle-output target data from a
  hub ([\#72](https://github.com/hubverse-org/hubData/issues/72)). This
  includes accessing target data from cloud hubs
  ([\#76](https://github.com/hubverse-org/hubData/issues/76)).
- Added
  [`create_oracle_output_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_oracle_output_schema.md)
  function for creating a schema for oracle-output target data
  ([\#72](https://github.com/hubverse-org/hubData/issues/72)).
- Added
  [`get_target_path()`](https://hubverse-org.github.io/hubData/dev/reference/get_target_path.md)
  function for retrieving the path to the appropriate target data file
  or directory in a hub.
- Added
  [`get_target_file_ext()`](https://hubverse-org.github.io/hubData/dev/reference/get_target_file_ext.md)
  function for retrieving the file extensions of target data file(s) in
  a hub.
- Added
  [`get_s3_bucket_name()`](https://hubverse-org.github.io/hubData/dev/reference/get_s3_bucket_name.md)
  for extracting the bucket name of a cloud enabled hub from a hub’s
  config ([\#75](https://github.com/hubverse-org/hubData/issues/75)).
- Added `na` argument to
  [`connect_hub()`](https://hubverse-org.github.io/hubData/dev/reference/connect_hub.md),
  [`connect_model_output()`](https://hubverse-org.github.io/hubData/dev/reference/connect_hub.md),
  [`connect_target_timeseries()`](https://hubverse-org.github.io/hubData/dev/reference/connect_target_timeseries.md),
  [`connect_target_oracle_output()`](https://hubverse-org.github.io/hubData/dev/reference/connect_target_oracle_output.md),
  [`create_timeseries_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_timeseries_schema.md),
  and
  [`create_oracle_output_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_oracle_output_schema.md)
  to allow for the specification of how to handle missing values in CSV
  files. The default is to use `NA` or `""`, but users can restrict this
  to `""` (empty string) when needing to include character `"NA"` values
  in their CSV data
  ([\#80](https://github.com/hubverse-org/hubData/issues/80)). Note this
  approach only works if `NA` values are written to the CSV file as `""`
  (empty string) and not as `NA` or `"NA"`.
- Added `ignore_files` argument to
  [`connect_hub()`](https://hubverse-org.github.io/hubData/dev/reference/connect_hub.md)
  and
  [`connect_model_output()`](https://hubverse-org.github.io/hubData/dev/reference/connect_hub.md)
  to allow users to specify a vector of file name prefixes to ignore
  when scanning the hub’s model output directory for files. This is
  useful for excluding files that are not relevant to the hub’s model
  output, such as README files or other documentation as well as
  potentially invalid files
  ([\#87](https://github.com/hubverse-org/hubData/issues/87)). The
  feature is also used internally in
  [`connect_hub()`](https://hubverse-org.github.io/hubData/dev/reference/connect_hub.md)
  to enable skipping expensive file validity checks when connecting to
  cloud-based hubs with multiple file formats using
  `skip_checks = TRUE`.
- Refactored
  [`connect_hub()`](https://hubverse-org.github.io/hubData/dev/reference/connect_hub.md)
  and
  [`connect_model_output()`](https://hubverse-org.github.io/hubData/dev/reference/connect_hub.md)
  internally to reduce the number of calls to cloud hubs, improving
  performance when connecting to cloud-based hubs.
- Added `ignore_files` argument to
  [`connect_target_oracle_output()`](https://hubverse-org.github.io/hubData/dev/reference/connect_target_oracle_output.md),
  [`connect_target_timeseries()`](https://hubverse-org.github.io/hubData/dev/reference/connect_target_timeseries.md),
  [`create_timeseries_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_timeseries_schema.md),
  and
  [`create_oracle_output_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_oracle_output_schema.md)
  to allow users to specify a vector of file name prefixes to ignore
  when scanning the hub’s target data directory for files
  ([\#87](https://github.com/hubverse-org/hubData/issues/87)).

## hubData 1.3.0

- Support the determination of hub schema from v4 configuration files
  ([\#63](https://github.com/hubverse-org/hubData/issues/63)). Also
  fixes bug in
  [`create_hub_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_hub_schema.md)
  where `output_type_id` data type was being incorrectly auto-determined
  as `logical` when only point estimate output types where being
  collected by a hub. Now `character` data type is returned for the
  `output_type_id` for all schema versions in such situations when
  auto-determined.

## hubData 1.2.3

- Fix bug in
  [`create_hub_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_hub_schema.md)
  where `output_type_id` data type was being incorrectly determined as
  `Date` instead of `character` (Reported in
  <https://github.com/reichlab/variant-nowcast-hub/pull/87#issuecomment-2387372238>).

## hubData 1.2.2

- Remove dependency on development version of `arrow` package and bump
  required version to 17.0.0.

## hubData 1.2.1

- Removed dependency on development version of `zoltr` package.
- Fixed minor error in
  [`connect_hub()`](https://hubverse-org.github.io/hubData/dev/reference/connect_hub.md)
  article.

## hubData 1.2.0

- Adds a `skip_checks` parameter to the `connect_hub` and
  `connect_model_output` functions. When `skip_checks` is set to `TRUE`,
  these functions will bypass the default behavior of scanning the hub’s
  model output directory for invalid files. Omitting these checks
  results in better performance when connecting to cloud-based hubs but
  can result in errors when querying the data. This option is only valid
  when connecting to hubs that meet the following criteria:
  - the model output directory contains only model output data (no
    `README.md`, for example)
  - the model output files use a single file format.

## hubData 1.1.1

- Fix {tidyselect} warnings by converting internal syntax
- Bump required dplyr version to 1.1.0

## hubData 1.1.0

- Add `"from_config"` option to the `output_type_id_datatype` argument
  in
  [`create_hub_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_hub_schema.md),
  [`coerce_to_hub_schema()`](https://hubverse-org.github.io/hubData/dev/reference/coerce_to_hub_schema.md)
  and
  [`connect_hub()`](https://hubverse-org.github.io/hubData/dev/reference/connect_hub.md).
  This allows users to set the hub level `output_type_id` column data
  type through the `tasks.json` `output_type_id_datatype` property
  introduced in schema version v3.0.1.
  ([\#44](https://github.com/hubverse-org/hubData/issues/44))

## hubData 1.0.0

- Breaking change:
  [`expand_model_out_val_grid()`](https://hubverse-org.github.io/hubData/dev/reference/expand_model_out_val_grid.md)
  and
  [`create_model_out_submit_tmpl()`](https://hubverse-org.github.io/hubData/dev/reference/create_model_out_submit_tmpl.md)
  are now defunct. These functions have been moved to `hubValidations`
  and replaced by `hubValidations::expand_model_out_grid()` and
  `hubValidations::submission_tmpl()`, respectively. The old functions
  will now fail if called and will be removed in a future release.

## hubData 0.2.0

- Adds back-compatible support in
  [`create_hub_schema()`](https://hubverse-org.github.io/hubData/dev/reference/create_hub_schema.md)
  for determining a hub’s schema from v3.0.0 sample output type
  configurations in `tasks.json` files
  ([\#27](https://github.com/hubverse-org/hubData/issues/27)).
- Adds back-compatible support for v3.0.0 sample output type
  configuration in `tasks.json` files. The primary change is how
  `output_type_id` values for sample output types are handled in
  [`expand_model_out_val_grid()`](https://hubverse-org.github.io/hubData/dev/reference/expand_model_out_val_grid.md).
  By default, all valid task ID value combinations are expanded, as per
  any other output type, but `NA`s are returned in the `output_type_id`
  column. However, if new argument `include_sample_ids` is set to
  `TRUE`, example sample IDs are included in the `output_type_id`
  column, demonstrating how compound tasks IDs group rows of task ID
  combinations into samples. These are unique across modeling tasks. In
  [`create_model_out_submit_tmpl()`](https://hubverse-org.github.io/hubData/dev/reference/create_model_out_submit_tmpl.md),
  example sample IDs are included in the `output_type_id` column by
  default ([\#30](https://github.com/hubverse-org/hubData/issues/30)).

## hubData 0.1.1

- Add
  [`collect_zoltar()`](https://hubverse-org.github.io/hubData/dev/reference/collect_zoltar.md),
  which retrieves data from a [zoltardata.com](https://zoltardata.com/)
  project and transforms it from Zoltar’s native download format into a
  hubverse one. Zoltar (documentation
  [here](https://docs.zoltardata.com/)) is a pre-hubverse research
  project that implements a repository of model forecast results,
  including tools to administer, query, and visualize uploaded data,
  along with R and Python APIs to access data programmatically
  ([zoltr](https://github.com/reichlab/zoltr/) and
  [zoltpy](https://github.com/reichlab/zoltpy/), respectively.)

## hubData 0.1.0

- Add
  [`collect_hub()`](https://hubverse-org.github.io/hubData/dev/reference/collect_hub.md)
  which wraps
  [`dplyr::collect()`](https://dplyr.tidyverse.org/reference/compute.html)
  and, where possible, converts the output to a `model_out_tbl` class
  object by default. The function also accepts additional arguments that
  can be passed to
  [`as_model_out_tbl()`](https://hubverse-org.github.io/hubUtils/reference/as_model_out_tbl.html).
- Allow for parsing `tasks.json` config files where both `required` and
  `optional` properties of task IDs are set to `null`. This change
  facilitates the encoding of task IDs in modeling tasks where no value
  is expected for a given task ID. In model output files, the value in
  such modeling task task IDs will be `NA`.

## hubData 0.0.1

- Initial package release resulting from split of `hubUtils` package.
  See [`hubUtils`
  NEWS.md](https://github.com/hubverse-org/hubUtils/blob/main/NEWS.md)
  for details including previous release notes.
