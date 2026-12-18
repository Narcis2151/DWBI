CREATE OR REPLACE PROCEDURE treasure_dw.run_etl AS
    v_last_run TIMESTAMP;
    v_now      TIMESTAMP := SYSTIMESTAMP;
    v_start_date DATE := DATE '2024-01-01';
    v_end_date DATE := DATE '2027-12-31';
BEGIN
    delete from treasure_dw.dim_date;
    FOR i IN 0 .. (v_end_date - v_start_date) LOOP
        INSERT INTO treasure_dw.dim_date (date_key, full_date, day_of_month, day_of_week, is_weekend,
                                          month_number, month_key,
                                          quarter_number, quarter_key, calendar_year)
        VALUES (TO_NUMBER(TO_CHAR(v_start_date + i, 'YYYYMMDD')),
                v_start_date + i,
                EXTRACT(DAY FROM v_start_date + i),
                v_start_date + i - TRUNC(v_start_date + i, 'IW') + 1,
                CASE WHEN v_start_date + i - TRUNC(v_start_date + i, 'IW') >= 5 THEN 1 ELSE 0 END,
                EXTRACT(MONTH FROM v_start_date + i),
                TO_CHAR(v_start_date + i, 'YYYY-MM'),
                TO_NUMBER(TO_CHAR(v_start_date + i, 'Q')),
                TO_CHAR(v_start_date + i, 'YYYY') || '-Q' || TO_CHAR(v_start_date + i, 'Q'),
                EXTRACT(YEAR FROM v_start_date + i));
    END LOOP;

    SELECT NVL(MAX(started_at), TIMESTAMP '1900-01-01 00:00:00')
    INTO v_last_run
    FROM treasure_dw.etl_runs
    WHERE status = 'SUCCESS';

    DELETE FROM treasure_dw.dim_location;
    INSERT INTO treasure_dw.dim_location (location_oltp_id, location_name, address, latitude, longitude, city_oltp_id,
                                          city_name, country_name, country_iso_code)
    SELECT l.location_id,
           l.location_name,
           l.address,
           l.latitude,
           l.longitude,
           ci.city_id,
           ci.city_name,
           co.country_name,
           co.iso_code
    FROM treasure_oltp.locations l
             JOIN treasure_oltp.cities ci ON ci.city_id = l.city_id
             JOIN treasure_oltp.countries co ON co.country_id = ci.country_id;

    DELETE FROM treasure_dw.dim_team;
    INSERT INTO treasure_dw.dim_team (team_oltp_id, team_name, member_count, size_band, created_date)
    SELECT t.team_id,
           t.team_name,
           COUNT(u.user_id)           AS member_count,
           CASE
               WHEN COUNT(u.user_id) <= 1 THEN 'SOLO'
               WHEN COUNT(u.user_id) <= 3 THEN 'SMALL'
               ELSE 'LARGE'
               END                    AS size_band,
           CAST(t.created_at AS DATE) AS created_date
    FROM treasure_oltp.teams t
             LEFT JOIN treasure_oltp.users u ON u.team_id = t.team_id
    GROUP BY t.team_id, t.team_name, t.created_at;

    DELETE FROM treasure_dw.dim_event;
    INSERT INTO treasure_dw.dim_event (event_oltp_id, event_name, start_time, end_time, duration_hours,
                                       is_night_event, registered_teams, question_count)
    SELECT e.event_id,
           e.event_name,
           e.start_time,
           e.end_time,
           ROUND((CAST(e.end_time AS DATE) - CAST(e.start_time AS DATE)) * 24, 2)              AS duration_hours,
           CASE
               WHEN EXTRACT(HOUR FROM e.start_time) >= 20 OR TRUNC(e.end_time) > TRUNC(e.start_time) THEN 1
               ELSE 0
               END                                                                             AS is_night_event,
           (SELECT COUNT(*) FROM treasure_oltp.participations p WHERE p.event_id = e.event_id) AS registered_teams,
           (SELECT COUNT(*) FROM treasure_oltp.questions q WHERE q.event_id = e.event_id)      AS question_count
    FROM treasure_oltp.events e;

    DELETE FROM treasure_dw.dim_question;
    INSERT INTO treasure_dw.dim_question (question_oltp_id, question_text, category_name, hint_count, is_chained)
    SELECT q.question_id,
           q.question_text,
           c.category_name,
           (SELECT COUNT(*) FROM treasure_oltp.hints h WHERE h.question_id = q.question_id) AS hint_count,
           CASE WHEN q.parent_question_id IS NULL THEN 0 ELSE 1 END                         AS is_chained
    FROM treasure_oltp.questions q
             JOIN treasure_oltp.categories c ON c.category_id = q.category_id;

    DELETE FROM treasure_dw.dim_difficulty;
    INSERT INTO treasure_dw.dim_difficulty (difficulty_oltp_id, level_name, base_points)
    SELECT d.difficulty_id,
           d.level_name,
           d.base_points
    FROM treasure_oltp.difficulty_levels d;


    MERGE INTO treasure_dw.fact_answers f
    USING (SELECT a.answer_id,
                  TO_NUMBER(TO_CHAR(a.answered_at, 'YYYYMMDD')) AS date_key,
                  dt.team_key,
                  de.event_key,
                  dq.question_key,
                  dl.location_key,
                  dd.difficulty_key,
                  EXTRACT(HOUR FROM a.answered_at)              AS answer_hour,
                  CASE a.is_correct WHEN 'Y' THEN 1 ELSE 0 END  AS is_correct,
                  a.points_awarded,
                  NVL(hs.hints_used, 0)                         AS hints_used,
                  NVL(hs.points_deducted, 0)                    AS points_deducted
           FROM treasure_oltp.team_answers a
                    JOIN treasure_oltp.questions q ON q.question_id = a.question_id
                    JOIN treasure_oltp.events e ON e.event_id = q.event_id
                    LEFT JOIN (SELECT hu.team_id,
                                      h.question_id,
                                      COUNT(*)                AS hints_used,
                                      SUM(hu.points_deducted) AS points_deducted,
                                      MAX(hu.updated_at)      AS last_update
                               FROM treasure_oltp.hint_usages hu
                                        JOIN treasure_oltp.hints h ON h.hint_id = hu.hint_id
                               GROUP BY hu.team_id, h.question_id) hs
                              ON hs.team_id = a.team_id AND hs.question_id = a.question_id
                    JOIN treasure_dw.dim_team dt ON dt.team_oltp_id = a.team_id
                    JOIN treasure_dw.dim_event de ON de.event_oltp_id = q.event_id
                    JOIN treasure_dw.dim_question dq ON dq.question_oltp_id = q.question_id
                    JOIN treasure_dw.dim_location dl ON dl.location_oltp_id = q.location_id
                    JOIN treasure_dw.dim_difficulty dd ON dd.difficulty_oltp_id = q.difficulty_id
           WHERE a.updated_at > v_last_run
              OR q.updated_at > v_last_run
              OR hs.last_update > v_last_run) s
    ON (f.answer_oltp_id = s.answer_id)
    WHEN MATCHED THEN
        UPDATE
        SET f.date_key           = s.date_key,
            f.team_key           = s.team_key,
            f.event_key          = s.event_key,
            f.question_key       = s.question_key,
            f.location_key       = s.location_key,
            f.difficulty_key     = s.difficulty_key,
            f.is_correct         = s.is_correct,
            f.points_awarded     = s.points_awarded,
            f.hints_used         = s.hints_used,
            f.points_deducted    = s.points_deducted,
            f.net_points         = s.points_awarded - s.points_deducted,
            f.loaded_at          = SYSTIMESTAMP
    WHEN NOT MATCHED THEN
        INSERT (answer_oltp_id, date_key, team_key, event_key, question_key, location_key,
                difficulty_key, is_correct, points_awarded,
                hints_used, points_deducted, net_points)
        VALUES (s.answer_id, s.date_key, s.team_key, s.event_key, s.question_key, s.location_key,
                s.difficulty_key, s.is_correct, s.points_awarded,
                s.hints_used, s.points_deducted, s.points_awarded - s.points_deducted);


    INSERT INTO treasure_dw.etl_runs (started_at, finished_at, status)
    VALUES (v_now, SYSTIMESTAMP, 'SUCCESS');

    COMMIT;
END run_etl;
/