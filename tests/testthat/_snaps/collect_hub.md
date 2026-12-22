# collect_hub works on local simple forecasting hub

    Code
      out <- collect_hub(dplyr::select(dplyr::filter(hub_con, is.na(output_type_id)),
      target))
    Message
      ! `model_id` column missing. Attempting to create automatically.
      Cannot coerce to <model_out_tbl>
      ! Cannot create `model_id` column.

# collect_hub returns NULL with warning when model output folder is empty

    Code
      collect_hub(hub_con)
    Condition
      Warning:
      Hub is empty. No data to collect. Returning `NULL`
    Output
      NULL

# collect_hub works on model output directories

    Code
      out <- collect_hub(dplyr::select(dplyr::filter(mod_out_con, is.na(
        output_type_id)), target))
    Message
      ! `model_id` column missing. Attempting to create automatically.
      Cannot coerce to <model_out_tbl>
      ! Cannot create `model_id` column.

