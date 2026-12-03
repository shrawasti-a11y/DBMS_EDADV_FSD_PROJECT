-- schema.sql : HealthLens - NFHS district health database (MySQL 8.0.16 or later)
-- Run first:  mysql -u root -p < schema.sql      then:  mysql -u root -p < data.sql

DROP DATABASE IF EXISTS healthlens;
CREATE DATABASE healthlens CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE healthlens;

-- 1. STATE : one row per state / union territory
CREATE TABLE state (
    state_code  CHAR(2)      NOT NULL,
    state_name  VARCHAR(60)  NOT NULL,
    CONSTRAINT pk_state       PRIMARY KEY (state_code),
    CONSTRAINT uq_state_name  UNIQUE (state_name),
    CONSTRAINT ck_state_code  CHECK (REGEXP_LIKE(state_code, '^[A-Z]{2}$', 'c'))
) ENGINE=InnoDB;

-- 2. DISTRICT : a district belongs to exactly one state
--    (district_id is needed because a name such as 'Aurangabad' exists in two states)
CREATE TABLE district (
    district_id    SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
    district_name  VARCHAR(100)      NOT NULL,
    state_code     CHAR(2)           NOT NULL,
    CONSTRAINT pk_district        PRIMARY KEY (district_id),
    CONSTRAINT uq_district_state  UNIQUE (state_code, district_name),
    CONSTRAINT fk_district_state  FOREIGN KEY (state_code)
        REFERENCES state (state_code) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 3. SURVEY_ROUND : NFHS-4, NFHS-5
CREATE TABLE survey_round (
    round_name     VARCHAR(10)  NOT NULL,
    survey_period  VARCHAR(9)   NOT NULL,
    start_year     SMALLINT     NOT NULL,
    end_year       SMALLINT     NOT NULL,
    source_name    VARCHAR(100) NOT NULL DEFAULT 'IIPS and MoHFW, National Family Health Survey',
    CONSTRAINT pk_round         PRIMARY KEY (round_name),
    CONSTRAINT uq_round_period  UNIQUE (survey_period),
    CONSTRAINT ck_round_years   CHECK (start_year >= 2000 AND end_year >= start_year)
) ENGINE=InnoDB;

-- 4. UNIT : unit of measurement of an indicator
CREATE TABLE unit (
    unit_id      TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    unit_name    VARCHAR(20)      NOT NULL,
    unit_symbol  VARCHAR(20)      NOT NULL,
    CONSTRAINT pk_unit       PRIMARY KEY (unit_id),
    CONSTRAINT uq_unit_name  UNIQUE (unit_name)
) ENGINE=InnoDB;

-- 5. INDICATOR : the 104 NFHS indicators
--    (indicator_name is NOT unique: e.g. nos. 86 and 89 have the same text, one for women and one for men)
CREATE TABLE indicator (
    indicator_no    SMALLINT UNSIGNED NOT NULL,
    indicator_name  VARCHAR(200)      NOT NULL,
    unit_id         TINYINT UNSIGNED  NOT NULL DEFAULT 1,
    CONSTRAINT pk_indicator       PRIMARY KEY (indicator_no),
    CONSTRAINT ck_indicator_no    CHECK (indicator_no BETWEEN 1 AND 999),
    CONSTRAINT fk_indicator_unit  FOREIGN KEY (unit_id)
        REFERENCES unit (unit_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 6. INDICATOR_VALUE : value of one indicator, for one district, in one survey round
CREATE TABLE indicator_value (
    district_id   SMALLINT UNSIGNED NOT NULL,
    indicator_no  SMALLINT UNSIGNED NOT NULL,
    round_name    VARCHAR(10)       NOT NULL,
    value         DECIMAL(8,1)      NOT NULL,
    created_at    TIMESTAMP         NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_indicator_value  PRIMARY KEY (district_id, indicator_no, round_name),
    CONSTRAINT ck_value_nonneg     CHECK (value >= 0),
    CONSTRAINT fk_iv_district  FOREIGN KEY (district_id)
        REFERENCES district (district_id)      ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_iv_indicator FOREIGN KEY (indicator_no)
        REFERENCES indicator (indicator_no)    ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_iv_round     FOREIGN KEY (round_name)
        REFERENCES survey_round (round_name)   ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_iv_indicator_round ON indicator_value (indicator_no, round_name);
