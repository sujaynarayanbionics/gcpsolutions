SELECT
  * EXCEPT(Date),
  DATE(Date) AS Date
FROM `round-centaur-482016-n1.vw_Wendys_RTI_Xenial_API_Aggregations_Inventory.RTI_Xenial_API_Aggregations_Inventory`