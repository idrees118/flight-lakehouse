-- Gold: airborne aircraft per country of registration, for each snapshot.
-- origin_country is where the plane is registered, not where it is flying.

CREATE OR REPLACE TABLE workspace.flights.gold_country_traffic AS
SELECT
    snapshot_time,
    origin_country,
    COUNT(*) AS aircraft_in_air
FROM workspace.flights.silver_states
WHERE on_ground = false
GROUP BY snapshot_time, origin_country;