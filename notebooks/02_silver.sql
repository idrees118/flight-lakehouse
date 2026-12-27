-- Silver: give each value a column name and a proper type.
-- Column order follows the OpenSky API documentation.

CREATE OR REPLACE TABLE workspace.flights.silver_states AS
SELECT
    timestamp_seconds(snapshot_time)                 AS snapshot_time,
    state[0]                                         AS icao24,           -- aircraft ID
    nullif(trim(state[1]), '')                       AS callsign,         -- blank becomes null
    state[2]                                         AS origin_country,
    timestamp_seconds(try_cast(state[3] AS BIGINT))  AS time_position,
    timestamp_seconds(try_cast(state[4] AS BIGINT))  AS last_contact,
    try_cast(state[5] AS DOUBLE)                     AS longitude,
    try_cast(state[6] AS DOUBLE)                     AS latitude,
    try_cast(state[7] AS DOUBLE)                     AS baro_altitude_m,
    try_cast(state[8] AS BOOLEAN)                    AS on_ground,
    try_cast(state[9] AS DOUBLE)                     AS velocity_ms,
    try_cast(state[10] AS DOUBLE)                    AS true_track,
    try_cast(state[11] AS DOUBLE)                    AS vertical_rate_ms,
    state[12]                                        AS sensors,
    try_cast(state[13] AS DOUBLE)                    AS geo_altitude_m,
    state[14]                                        AS squawk,
    try_cast(state[15] AS BOOLEAN)                   AS spi,
    try_cast(state[16] AS INT)                       AS position_source,
    source_path,
    loaded_at
FROM workspace.flights.bronze_states;


-- Check 1: missing values. I keep these rows and do not fill them.
SELECT
    COUNT(*)                    AS total_rows,
    COUNT_IF(callsign IS NULL)  AS no_callsign,
    COUNT_IF(latitude IS NULL)  AS no_position
FROM workspace.flights.silver_states;

-- Check 2: same aircraft twice in one snapshot. Should return nothing.
SELECT snapshot_time, icao24, COUNT(*) AS times
FROM workspace.flights.silver_states
GROUP BY snapshot_time, icao24
HAVING COUNT(*) > 1;

-- Check 3: copy impossible values to a separate table for review.
-- They are not removed from Silver yet.
CREATE OR REPLACE TABLE workspace.flights.rejected_states AS
SELECT *
FROM workspace.flights.silver_states
WHERE icao24 IS NULL
   OR latitude NOT BETWEEN -90 AND 90
   OR longitude NOT BETWEEN -180 AND 180
   OR velocity_ms < 0;