CREATE USER treasure_dw IDENTIFIED BY dw_pass;
GRANT CONNECT, RESOURCE, CREATE VIEW, CREATE MATERIALIZED VIEW, CREATE DIMENSION, QUERY REWRITE TO treasure_dw;
ALTER USER treasure_dw QUOTA UNLIMITED ON USERS;

GRANT SELECT ON treasure_oltp.countries TO treasure_dw;
GRANT SELECT ON treasure_oltp.cities TO treasure_dw;
GRANT SELECT ON treasure_oltp.locations TO treasure_dw;
GRANT SELECT ON treasure_oltp.teams TO treasure_dw;
GRANT SELECT ON treasure_oltp.users TO treasure_dw;
GRANT SELECT ON treasure_oltp.events TO treasure_dw;
GRANT SELECT ON treasure_oltp.categories TO treasure_dw;
GRANT SELECT ON treasure_oltp.difficulty_levels TO treasure_dw;
GRANT SELECT ON treasure_oltp.questions TO treasure_dw;
GRANT SELECT ON treasure_oltp.hints TO treasure_dw;
GRANT SELECT ON treasure_oltp.participations TO treasure_dw;
GRANT SELECT ON treasure_oltp.team_answers TO treasure_dw;
GRANT SELECT ON treasure_oltp.hint_usages TO treasure_dw;

CREATE TABLE treasure_dw.dim_date
(
    date_key       NUMBER(8)    NOT NULL,
    full_date      DATE         NOT NULL,
    day_of_month   NUMBER(2)    NOT NULL,
    day_of_week    NUMBER(1)    NOT NULL,
    is_weekend     NUMBER(1)    NOT NULL,
    month_number   NUMBER(2)    NOT NULL,
    month_key      VARCHAR2(7)  NOT NULL,
    quarter_number NUMBER(1)    NOT NULL,
    quarter_key    VARCHAR2(7)  NOT NULL,
    calendar_year  NUMBER(4)    NOT NULL,
    CONSTRAINT pk_dim_date PRIMARY KEY (date_key)
);

CREATE TABLE treasure_dw.dim_team
(
    team_key     NUMBER GENERATED ALWAYS AS IDENTITY,
    team_oltp_id NUMBER       NOT NULL,
    team_name    VARCHAR2(50) NOT NULL,
    member_count NUMBER       NOT NULL,
    size_band    VARCHAR2(10) NOT NULL,
    created_date DATE         NOT NULL,
    CONSTRAINT pk_dim_team PRIMARY KEY (team_key)
);

CREATE TABLE treasure_dw.dim_event
(
    event_key        NUMBER GENERATED ALWAYS AS IDENTITY,
    event_oltp_id    NUMBER        NOT NULL,
    event_name       VARCHAR2(100) NOT NULL,
    start_time       TIMESTAMP     NOT NULL,
    end_time         TIMESTAMP     NOT NULL,
    duration_hours   NUMBER(5, 2)  NOT NULL,
    is_night_event   NUMBER(1)     NOT NULL,
    registered_teams NUMBER        NOT NULL,
    question_count   NUMBER        NOT NULL,
    CONSTRAINT pk_dim_event PRIMARY KEY (event_key)
);

CREATE TABLE treasure_dw.dim_question
(
    question_key     NUMBER GENERATED ALWAYS AS IDENTITY,
    question_oltp_id NUMBER         NOT NULL,
    question_text    VARCHAR2(1000) NOT NULL,
    category_name    VARCHAR2(50)   NOT NULL,
    hint_count       NUMBER         NOT NULL,
    is_chained       NUMBER(1)      NOT NULL,
    CONSTRAINT pk_dim_question PRIMARY KEY (question_key)
);

CREATE TABLE treasure_dw.dim_difficulty
(
    difficulty_key     NUMBER GENERATED ALWAYS AS IDENTITY,
    difficulty_oltp_id NUMBER       NOT NULL,
    level_name         VARCHAR2(20) NOT NULL,
    base_points        NUMBER       NOT NULL,
    CONSTRAINT pk_dim_difficulty PRIMARY KEY (difficulty_key)
);

CREATE TABLE treasure_dw.dim_location
(
    location_key     NUMBER GENERATED ALWAYS AS IDENTITY,
    location_oltp_id NUMBER        NOT NULL,
    location_name    VARCHAR2(100) NOT NULL,
    address          VARCHAR2(200),
    latitude         NUMBER(9, 6),
    longitude        NUMBER(9, 6),
    city_oltp_id     NUMBER        NOT NULL,
    city_name        VARCHAR2(60)  NOT NULL,
    country_name     VARCHAR2(60)  NOT NULL,
    country_iso_code CHAR(2)       NOT NULL,
    CONSTRAINT pk_dim_location PRIMARY KEY (location_key)
);

CREATE TABLE treasure_dw.fact_answers
(
    answer_oltp_id     NUMBER                         NOT NULL,
    date_key           NUMBER(8)                      NOT NULL,
    team_key           NUMBER                         NOT NULL,
    event_key          NUMBER                         NOT NULL,
    question_key       NUMBER                         NOT NULL,
    location_key       NUMBER                         NOT NULL,
    difficulty_key     NUMBER                         NOT NULL,
    is_correct         NUMBER(1)                      NOT NULL,
    points_awarded     NUMBER                         NOT NULL,
    hints_used         NUMBER                         NOT NULL,
    points_deducted    NUMBER                         NOT NULL,
    net_points         NUMBER                         NOT NULL,
    loaded_at          TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL
)
PARTITION BY RANGE (date_key) (
    PARTITION p_2024 VALUES LESS THAN (20250101),
    PARTITION p_2025 VALUES LESS THAN (20260101),
    PARTITION p_2026 VALUES LESS THAN (20270101),
    PARTITION p_future VALUES LESS THAN (MAXVALUE)
)
ENABLE ROW MOVEMENT;

CREATE TABLE treasure_dw.etl_runs
(
    run_id           NUMBER GENERATED ALWAYS AS IDENTITY,
    started_at       TIMESTAMP    NOT NULL,
    finished_at      TIMESTAMP,
    status           VARCHAR2(10) NOT NULL,
    CONSTRAINT pk_etl_runs PRIMARY KEY (run_id),
    CONSTRAINT chk_etl_runs_status CHECK (status IN ('SUCCESS', 'FAILED'))
);
