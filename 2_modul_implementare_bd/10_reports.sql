-- 1: Evolutia lunara a numarului de raspunsuri, a numarului de raspunsuri corecte si a ratei de raspunsuri corecte
SELECT d.month_key,
       COUNT(*)                          AS total_answers,
       SUM(f.is_correct)                 AS correct_answers,
       ROUND(100 * AVG(f.is_correct), 2) AS correct_rate
FROM treasure_dw.fact_answers f
         JOIN treasure_dw.dim_date d ON d.date_key = f.date_key
GROUP BY d.month_key
ORDER BY d.month_key;

-- 2: Numarul total de raspunsuri, rata de raspunsuri corecte si punctele medii oferite pentru fiecare categorie si nivel de dificultate
SELECT q.category_name,
       df.level_name,
       COUNT(*)                          AS total_answers,
       ROUND(100 * AVG(f.is_correct), 2) AS correct_rate,
       ROUND(AVG(f.net_points), 2)       AS avg_net_points
FROM treasure_dw.fact_answers f
         JOIN treasure_dw.dim_question q ON q.question_key = f.question_key
         JOIN treasure_dw.dim_difficulty df ON df.difficulty_key = f.difficulty_key
GROUP BY q.category_name, df.level_name, df.base_points
ORDER BY q.category_name, df.base_points;

-- 3: Pentru fiecare nivel de dificultate, cumparatia intre raspunsuri cu si fara indicii
SELECT df.level_name,
       CASE WHEN f.hints_used > 0 THEN 'WITH HINTS' ELSE 'NO HINTS' END AS hint_group,
       COUNT(*)                                                         AS total_answers,
       ROUND(100 * AVG(f.is_correct), 2)                                AS correct_rate,
       ROUND(AVG(f.points_deducted), 2)                                 AS avg_points_deducted,
       ROUND(AVG(f.net_points), 2)                                      AS avg_net_points
FROM treasure_dw.fact_answers f
         JOIN treasure_dw.dim_difficulty df ON df.difficulty_key = f.difficulty_key
GROUP BY df.level_name, df.base_points, CASE WHEN f.hints_used > 0 THEN 'WITH HINTS' ELSE 'NO HINTS' END
ORDER BY df.base_points, hint_group;

-- 4: Top 5 echipe in fiecare an, in functie de numarul de puncte obtinute si cu rank-ul lor
SELECT calendar_year, team_rank, team_name, size_band, net_points, correct_answers
FROM (SELECT d.calendar_year,
             t.team_name,
             t.size_band,
             SUM(f.net_points)                                                          AS net_points,
             SUM(f.is_correct)                                                          AS correct_answers,
             RANK() OVER (PARTITION BY d.calendar_year ORDER BY SUM(f.net_points) DESC) AS team_rank
      FROM treasure_dw.fact_answers f
               JOIN treasure_dw.dim_team t ON t.team_key = f.team_key
               JOIN treasure_dw.dim_date d ON d.date_key = f.date_key
      GROUP BY d.calendar_year, t.team_key, t.team_name, t.size_band)
WHERE team_rank <= 5
ORDER BY calendar_year, team_rank;


-- 5: Performanta (numar de participari, media punctelor si rata de raspunsuri corecte) in functie de marimea echipei pentru fiecare an
SELECT d.calendar_year,
       t.size_band,
       COUNT(DISTINCT f.team_key || '-' || f.event_key)                               AS participations,
       ROUND(SUM(f.net_points) / COUNT(DISTINCT f.team_key || '-' || f.event_key), 2) AS avg_points_per_participation,
       ROUND(100 * AVG(f.is_correct), 2)                                              AS correct_rate
FROM treasure_dw.fact_answers f
         JOIN treasure_dw.dim_team t ON t.team_key = f.team_key
         JOIN treasure_dw.dim_date d ON d.date_key = f.date_key
GROUP BY d.calendar_year, t.size_band
ORDER BY d.calendar_year,
         CASE t.size_band WHEN 'SOLO' THEN 1 WHEN 'SMALL' THEN 2 ELSE 3 END;
