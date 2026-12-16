EXPLAIN PLAN FOR
SELECT TRUNC(f.date_key / 100) AS year_month,
       COUNT(*)                AS answers,
       SUM(f.is_correct)       AS correct_answers,
       SUM(f.net_points)       AS net_points
  FROM treasure_dw.fact_answers f
 WHERE f.date_key BETWEEN 20250101 AND 20251231
 GROUP BY TRUNC(f.date_key / 100)
 ORDER BY year_month;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

