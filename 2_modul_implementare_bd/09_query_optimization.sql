
-- For the answers given on weekends, show for every year, country and
--  difficulty level the number of answers, the number of correct answers,
--  the correct-answer rate, the total net points and the average number of
--  minutes from the start of the event until the answer was given.

EXPLAIN PLAN FOR
SELECT d.calendar_year,
       l.country_name,
       df.level_name,
       COUNT(*)                                     AS total_answers,
       SUM(f.is_correct)                            AS correct_answers,
       ROUND(100 * SUM(f.is_correct) / COUNT(*), 2) AS correct_rate,
       SUM(f.net_points)                            AS net_points
  FROM treasure_dw.fact_answers f
  JOIN treasure_dw.dim_date d ON d.date_key = f.date_key
  JOIN treasure_dw.dim_location l ON l.location_key = f.location_key
  JOIN treasure_dw.dim_difficulty df ON df.difficulty_key = f.difficulty_key
 WHERE d.is_weekend = 1
 GROUP BY d.calendar_year, l.country_name, df.level_name
 ORDER BY d.calendar_year, l.country_name, df.level_name;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);


CREATE MATERIALIZED VIEW treasure_dw.mv_weekend_performance
    BUILD IMMEDIATE
    REFRESH COMPLETE ON DEMAND
    ENABLE QUERY REWRITE
AS
SELECT d.calendar_year,
       l.country_name,
       df.level_name,
       COUNT(*)                    AS total_answers,
       SUM(f.is_correct)           AS correct_answers,
       SUM(f.net_points)           AS net_points
  FROM treasure_dw.fact_answers f
  JOIN treasure_dw.dim_date d ON d.date_key = f.date_key
  JOIN treasure_dw.dim_location l ON l.location_key = f.location_key
  JOIN treasure_dw.dim_difficulty df ON df.difficulty_key = f.difficulty_key
 WHERE d.is_weekend = 1
 GROUP BY d.calendar_year, l.country_name, df.level_name;

BEGIN
    DBMS_STATS.GATHER_TABLE_STATS(ownname => 'TREASURE_DW', tabname => 'MV_WEEKEND_PERFORMANCE');
END;
/

ALTER SESSION SET query_rewrite_enabled = TRUE;

EXPLAIN PLAN FOR
SELECT d.calendar_year,
       l.country_name,
       df.level_name,
       COUNT(*)                                     AS total_answers,
       SUM(f.is_correct)                            AS correct_answers,
       ROUND(100 * SUM(f.is_correct) / COUNT(*), 2) AS correct_rate,
       SUM(f.net_points)                            AS net_points
  FROM treasure_dw.fact_answers f
  JOIN treasure_dw.dim_date d ON d.date_key = f.date_key
  JOIN treasure_dw.dim_location l ON l.location_key = f.location_key
  JOIN treasure_dw.dim_difficulty df ON df.difficulty_key = f.difficulty_key
 WHERE d.is_weekend = 1
 GROUP BY d.calendar_year, l.country_name, df.level_name
 ORDER BY d.calendar_year, l.country_name, df.level_name;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
