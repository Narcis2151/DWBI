ALTER TABLE treasure_dw.dim_date
    ADD CONSTRAINT uq_dim_date_full_date UNIQUE (full_date);
ALTER TABLE treasure_dw.dim_team
    ADD CONSTRAINT uq_dim_team_oltp UNIQUE (team_oltp_id);
ALTER TABLE treasure_dw.dim_event
    ADD CONSTRAINT uq_dim_event_oltp UNIQUE (event_oltp_id);
ALTER TABLE treasure_dw.dim_question
    ADD CONSTRAINT uq_dim_question_oltp UNIQUE (question_oltp_id);
ALTER TABLE treasure_dw.dim_difficulty
    ADD CONSTRAINT uq_dim_difficulty_oltp UNIQUE (difficulty_oltp_id);
ALTER TABLE treasure_dw.dim_location
    ADD CONSTRAINT uq_dim_location_oltp UNIQUE (location_oltp_id);
ALTER TABLE treasure_dw.fact_answers
    ADD CONSTRAINT uq_fact_answers_oltp UNIQUE (answer_oltp_id);

ALTER TABLE treasure_dw.dim_date
    ADD CONSTRAINT chk_dim_date_weekend CHECK (is_weekend IN (0, 1));
ALTER TABLE treasure_dw.dim_date
    ADD CONSTRAINT chk_dim_date_dow CHECK (day_of_week BETWEEN 1 AND 7);
ALTER TABLE treasure_dw.dim_date
    ADD CONSTRAINT chk_dim_date_month CHECK (month_number BETWEEN 1 AND 12);
ALTER TABLE treasure_dw.dim_date
    ADD CONSTRAINT chk_dim_date_quarter CHECK (quarter_number BETWEEN 1 AND 4);
ALTER TABLE treasure_dw.dim_team
    ADD CONSTRAINT chk_dim_team_size_band CHECK (size_band IN ('SOLO', 'SMALL', 'LARGE'));
ALTER TABLE treasure_dw.dim_event
    ADD CONSTRAINT chk_dim_event_night CHECK (is_night_event IN (0, 1));
ALTER TABLE treasure_dw.dim_event
    ADD CONSTRAINT chk_dim_event_dates CHECK (end_time > start_time);

ALTER TABLE treasure_dw.fact_answers
    ADD CONSTRAINT chk_fact_correct CHECK (is_correct IN (0, 1));
ALTER TABLE treasure_dw.fact_answers
    ADD CONSTRAINT chk_fact_net_points CHECK (net_points = points_awarded - points_deducted);


ALTER TABLE treasure_dw.fact_answers
    ADD CONSTRAINT fk_fact_date
        FOREIGN KEY (date_key) REFERENCES treasure_dw.dim_date (date_key) RELY ENABLE NOVALIDATE;
ALTER TABLE treasure_dw.fact_answers
    ADD CONSTRAINT fk_fact_team
        FOREIGN KEY (team_key) REFERENCES treasure_dw.dim_team (team_key) RELY ENABLE NOVALIDATE;
ALTER TABLE treasure_dw.fact_answers
    ADD CONSTRAINT fk_fact_event
        FOREIGN KEY (event_key) REFERENCES treasure_dw.dim_event (event_key) RELY ENABLE NOVALIDATE;
ALTER TABLE treasure_dw.fact_answers
    ADD CONSTRAINT fk_fact_question
        FOREIGN KEY (question_key) REFERENCES treasure_dw.dim_question (question_key) RELY ENABLE NOVALIDATE;
ALTER TABLE treasure_dw.fact_answers
    ADD CONSTRAINT fk_fact_location
        FOREIGN KEY (location_key) REFERENCES treasure_dw.dim_location (location_key) RELY ENABLE NOVALIDATE;
ALTER TABLE treasure_dw.fact_answers
    ADD CONSTRAINT fk_fact_difficulty
        FOREIGN KEY (difficulty_key) REFERENCES treasure_dw.dim_difficulty (difficulty_key) RELY ENABLE NOVALIDATE;

