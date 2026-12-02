WITH
 counts as (SELECT id, COUNT(*) c FROM day01 GROUP BY id),
 sums AS (
  SELECT SUM(LN(id)) OVER (ORDER BY c ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
  AS sumLogs 
  FROM counts
 ),
 products AS (SELECT ROUND(EXP(sumLogs)) AS result FROM sums)
SELECT 
 LAST_VALUE(result) OVER () AS most_common,
 NTH_VALUE(result, 3) OVER () AS least_common
FROM products LIMIT 1;
