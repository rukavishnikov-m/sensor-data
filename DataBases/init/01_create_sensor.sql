-- Scheme
CREATE SCHEMA sensor_name;

-- LoggedProperties as hypertable
CREATE TABLE sensor_name.logged_properties (
    time                        TIMESTAMPTZ NOT NULL,
    temperature                 DOUBLE PRECISION,
    l1_housing_temperature  DOUBLE PRECISION,
    l2_housing_temperature  DOUBLE PRECISION,
    l1_diode_temperature    DOUBLE PRECISION,
    l2_diode_temperature    DOUBLE PRECISION,
    air_conditioner_breaker     SMALLINT
);

SELECT create_hypertable('sensor_name.logged_properties', by_range('time'));

-- Empty tables (regular, not hypertable — will fill the schema later)
CREATE TABLE sensor_name.event_log (
    time    TIMESTAMPTZ NOT NULL,
    message TEXT
);

CREATE TABLE sensor_name.tech (
    time    TIMESTAMPTZ NOT NULL
);

CREATE TABLE sensor_name.lab_routine (
    time    TIMESTAMPTZ NOT NULL
);

CREATE TABLE sensor_name.lab_samples (
    id      SERIAL PRIMARY KEY,
    time    TIMESTAMPTZ
);

--- Set timezone to America/Chicago
UPDATE sensor_name.logged_properties
SET time = time AT TIME ZONE 'America/Chicago';

--- Set the database timezone to America/Chicago
ALTER DATABASE sensors SET timezone TO 'America/Chicago';