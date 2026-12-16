-- ============================================
-- Migration: 20261211100000_baseline
-- Description: Initial schema of the Le Mans Rollers Live database:
--              the favorites of the users, and the results of every
--              edition of the event, kept year by year. The API saves
--              the live results in these tables, and reads the results
--              of the past editions from them.
-- Author: Floris Robart
-- ============================================



-- migrate:up

-- ------------------------------------------
-- Table: favorites
-- ------------------------------------------

-- Favorite teams of the users. They are stored per event because the dossards
-- are assigned again to other teams from one event to the next.
-- The users live in the authentication server (FlorAccess): user_id has no foreign key.
CREATE TABLE favorites (
    user_id    INTEGER     NOT NULL,
    event_id   VARCHAR(64) NOT NULL,
    dossard    VARCHAR(32) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT favorites_pkey PRIMARY KEY (user_id, event_id, dossard)
);



-- ------------------------------------------
-- Table: editions
-- ------------------------------------------

-- Editions of the event. The event takes place once a year: an edition is identified by its year.
-- The results of each edition are stored in the races, teams and laps tables.
CREATE TABLE editions (
    year               INTEGER     NOT NULL,
    event_id           VARCHAR(64) NOT NULL, -- Identifier of the edition in the configuration of the API (EVENT_ID), under which the favorites are stored
    name               TEXT        NOT NULL,
    results_fetched_at TIMESTAMPTZ NULL,     -- Moment the stored results were read from the timing system, null while no result is stored
    created_at         TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT editions_pkey PRIMARY KEY (year)
);



-- ------------------------------------------
-- Table: races
-- ------------------------------------------

-- Races of each edition. Several races take place at the same time
-- (for example a 14 hours race and a 6 hours race), each one with its own ranking.
CREATE TABLE races (
    edition_year  INTEGER     NOT NULL,
    id            TEXT        NOT NULL, -- Label given by the timing system, for example "14H"
    display_order INTEGER     NOT NULL, -- Order of the race in the ranking of the timing system
    start_at      TIMESTAMPTZ NULL,     -- Null while the start cannot be deduced from the timing data

    CONSTRAINT races_pkey PRIMARY KEY (edition_year, id),
    CONSTRAINT races_edition_year_fkey FOREIGN KEY (edition_year) REFERENCES editions (year) ON DELETE CASCADE
);



-- ------------------------------------------
-- Table: teams
-- ------------------------------------------

-- Ranking of each team, edition by edition. A team is identified by its participant
-- identifier in the timing system (pid): its dossard and its name can change from one edition to the next.
CREATE TABLE teams (
    edition_year      INTEGER          NOT NULL,
    pid_team          TEXT             NOT NULL,
    race_id           TEXT             NOT NULL,
    ranking_order     INTEGER          NOT NULL, -- Position of the team in the ranking list of the timing system
    dossard           TEXT             NOT NULL,
    team_name         TEXT             NOT NULL,
    nationality_code  CHAR(2)          NULL,     -- ISO 3166-1 alpha-2 country code
    category          TEXT             NOT NULL,
    general_rank      INTEGER          NULL,     -- Null while the team is not ranked
    category_rank     INTEGER          NULL,     -- Null while the team is not ranked
    laps_count        INTEGER          NOT NULL,
    distance_km       DOUBLE PRECISION NOT NULL,
    average_speed_kmh DOUBLE PRECISION NOT NULL,
    total_time_ms     INTEGER          NOT NULL, -- Race time at the last passage of the team

    CONSTRAINT teams_pkey PRIMARY KEY (edition_year, pid_team),
    CONSTRAINT teams_race_id_fkey FOREIGN KEY (edition_year, race_id) REFERENCES races (edition_year, id) ON DELETE CASCADE
);



-- ------------------------------------------
-- Table: laps
-- ------------------------------------------

-- Laps completed by each team, edition by edition.
CREATE TABLE laps (
    edition_year INTEGER     NOT NULL,
    pid_team     TEXT        NOT NULL,
    lap_number   INTEGER     NOT NULL,
    passage_at   TIMESTAMPTZ NOT NULL, -- Moment the team crossed the line
    lap_time_ms  INTEGER     NULL,     -- Null when the duration cannot be known (lap completed before the start of the race)

    CONSTRAINT laps_pkey PRIMARY KEY (edition_year, pid_team, lap_number),
    CONSTRAINT laps_pid_team_fkey FOREIGN KEY (edition_year, pid_team) REFERENCES teams (edition_year, pid_team) ON DELETE CASCADE
);



-- migrate:down

-- In the reverse order of the foreign keys
DROP TABLE IF EXISTS laps;
DROP TABLE IF EXISTS teams;
DROP TABLE IF EXISTS races;
DROP TABLE IF EXISTS editions;
DROP TABLE IF EXISTS favorites;
