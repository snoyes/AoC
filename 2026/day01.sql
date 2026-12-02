-- Simple as two queries:
SELECT ROUND(EXP(SUM(LN(id)))) part1 FROM (SELECT id FROM day01 GROUP BY id ORDER BY COUNT(*) DESC LIMIT 3) dt;
SELECT ROUND(EXP(SUM(LN(id)))) part2 FROM (SELECT id FROM day01 GROUP BY id ORDER BY COUNT(*) ASC LIMIT 3) dt;

-- Complicated to make both parts in one query
WITH
 counts as (SELECT id, COUNT(*) c FROM day01 GROUP BY id),
 sums AS (
  SELECT SUM(LN(id)) OVER (ORDER BY c ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
  AS sumLogs 
  FROM counts
 ),
 products AS (SELECT ROUND(EXP(sumLogs)) AS result FROM sums)
SELECT 
 LAST_VALUE(result) OVER () AS part1,
 NTH_VALUE(result, 3) OVER () AS part2
FROM products LIMIT 1;
