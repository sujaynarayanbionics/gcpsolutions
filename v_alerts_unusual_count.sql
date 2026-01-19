WITH base AS (
  SELECT
    Date,
    Store,
    ItemNo,
    Item,
    Q_Actual_Use,
    USD_Variance
  FROM `round-centaur-482016-n1.vw_Wendys_RTI_Xenial_API_Aggregations_Inventory.v_inventory_agg`
  WHERE Date BETWEEN DATE_SUB(CURRENT_DATE('America/New_York'), INTERVAL 30 DAY)
                 AND CURRENT_DATE('America/New_York')
),

d1 AS (
  SELECT
    *,
    Q_Actual_Use - LAG(Q_Actual_Use) OVER (PARTITION BY Store, ItemNo ORDER BY Date) AS dq,
    USD_Variance - LAG(USD_Variance) OVER (PARTITION BY Store, ItemNo ORDER BY Date) AS dvar_usd
  FROM base
),

d2 AS (
  SELECT
    *,
    LEAD(dq) OVER (PARTITION BY Store, ItemNo ORDER BY Date) AS dq_next
  FROM d1
),

stats AS (
  SELECT
    *,
    AVG(ABS(dq)) OVER (PARTITION BY Store, ItemNo) AS avg_abs_dq,
    STDDEV(ABS(dq)) OVER (PARTITION BY Store, ItemNo) AS std_abs_dq,
    AVG(ABS(USD_Variance)) OVER (PARTITION BY Store, ItemNo) AS avg_abs_usdvar,
    STDDEV(ABS(USD_Variance)) OVER (PARTITION BY Store, ItemNo) AS std_abs_usdvar
  FROM d2
),

yday AS (
  SELECT *
  FROM stats
  WHERE Date = DATE_SUB(CURRENT_DATE('America/New_York'), INTERVAL 1 DAY)
)

SELECT
  CURRENT_TIMESTAMP() AS RunTs,
  Date,
  Store,
  ItemNo,
  Item,
  Q_Actual_Use,
  dq AS Q_Delta_DoD,
  USD_Variance,
  dvar_usd AS USDVar_Delta_DoD,
  CASE
    WHEN ABS(dq) > (avg_abs_dq + 3 * COALESCE(std_abs_dq, 0))
      OR ABS(USD_Variance) > (avg_abs_usdvar + 3 * COALESCE(std_abs_usdvar, 0))
      THEN 'HIGH'
    WHEN ABS(dq) > (avg_abs_dq + 2 * COALESCE(std_abs_dq, 0))
      OR ABS(USD_Variance) > (avg_abs_usdvar + 2 * COALESCE(std_abs_usdvar, 0))
      THEN 'MEDIUM'
    ELSE 'LOW'
  END AS Severity,
  CASE
    WHEN dq_next IS NOT NULL
      AND SIGN(dq) = -SIGN(dq_next)
      AND ABS(dq) > (avg_abs_dq + 2 * COALESCE(std_abs_dq, 0))
      THEN 'Miscount-corrected-next-day pattern'
    WHEN ABS(dq) > (avg_abs_dq + 3 * COALESCE(std_abs_dq, 0))
      THEN 'Large day-over-day swing in Q Actual Use'
    WHEN ABS(USD_Variance) > (avg_abs_usdvar + 3 * COALESCE(std_abs_usdvar, 0))
      THEN 'Large $ variance anomaly'
    ELSE 'Other anomaly'
  END AS Reason
FROM yday
WHERE
  ABS(dq) > (avg_abs_dq + 2 * COALESCE(std_abs_dq, 0))
  OR ABS(USD_Variance) > (avg_abs_usdvar + 2 * COALESCE(std_abs_usdvar, 0))
  OR (dq_next IS NOT NULL
      AND SIGN(dq) = -SIGN(dq_next)
      AND ABS(dq) > (avg_abs_dq + 2 * COALESCE(std_abs_dq, 0)))