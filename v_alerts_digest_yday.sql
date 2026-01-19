WITH y AS (
  SELECT *
  FROM `round-centaur-482016-n1.vw_Wendys_RTI_Xenial_API_Aggregations_Inventory.v_alerts_unusual_count`
),
ranked AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY Store
      ORDER BY (Severity = 'HIGH') DESC,
               ABS(USD_Variance) DESC,
               ABS(Q_Delta_DoD) DESC
    ) AS rn_store
  FROM y
)
SELECT * EXCEPT(rn_store)
FROM ranked
WHERE Severity = 'HIGH' OR rn_store <= 5