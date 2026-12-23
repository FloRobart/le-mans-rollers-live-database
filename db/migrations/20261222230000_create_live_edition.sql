-- ============================================
-- Migration: 20261222230000_create_live_edition
-- Description: Settings of the live edition, changed by an administrator from
--              the application: the RaceResult lists are often known only on
--              the day of the race. While the table is empty, the API uses the
--              settings of its environment.
-- Author: Floris Robart
-- ============================================



-- migrate:up

-- Only one edition is live at a time: the table holds a single row.
CREATE TABLE live_edition (
    id          SMALLINT     NOT NULL DEFAULT 1,
    event_id    VARCHAR(64)  NOT NULL, -- Identifier under which the favorites are stored
    event_name  VARCHAR(100) NOT NULL,
    race_date   DATE         NOT NULL, -- Day matching 00:00:00 on the clock of the timing system, its year identifies the edition
    ranking_url TEXT         NOT NULL,
    laps_url    TEXT         NULL,     -- Null while the timing company does not publish the laps
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT live_edition_pkey PRIMARY KEY (id),
    CONSTRAINT live_edition_single_row_check CHECK (id = 1)
);



-- migrate:down

DROP TABLE IF EXISTS live_edition;
