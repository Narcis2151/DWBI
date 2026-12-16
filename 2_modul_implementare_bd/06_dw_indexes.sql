CREATE BITMAP INDEX treasure_dw.bix_fact_answers_difficulty
    ON treasure_dw.fact_answers (difficulty_key)
    LOCAL;

CREATE BITMAP INDEX treasure_dw.bix_fact_answers_correct
    ON treasure_dw.fact_answers (is_correct)
    LOCAL;


EXPLAIN PLAN FOR
SELECT e.event_name,
       COUNT(*)          AS correct_answers,
       SUM(f.net_points) AS net_points
  FROM treasure_dw.fact_answers f
  JOIN treasure_dw.dim_event e ON e.event_key = f.event_key
  JOIN treasure_dw.dim_difficulty d ON d.difficulty_key = f.difficulty_key
 WHERE d.level_name = 'Legend'
   AND f.is_correct = 1
 GROUP BY e.event_name
 ORDER BY correct_answers DESC;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
