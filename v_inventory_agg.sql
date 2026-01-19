SELECT
  DATE(`Date`) AS Date,
  CAST(`Store` AS INT64) AS Store,
  CAST(`Item No` AS STRING) AS ItemNo,
  CAST(`Item` AS STRING) AS Item,
  SAFE_CAST(`Q Actual Use` AS FLOAT64) AS Q_Actual_Use,
  SAFE_CAST(`Variance Amt` AS FLOAT64) AS USD_Variance,
  -- keep the rest if you want (optional):
  * EXCEPT(`Date`, `Store`, `Item No`, `Item`, `Q Actual Use`, `Variance Amt`)
FROM `round-centaur-482016-n1.vw_Wendys_RTI_Xenial_API_Aggregations_Inventory.RTI_Xenial_API_Aggregations_Inventory`