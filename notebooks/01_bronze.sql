-- Bronze: load the raw JSON files, one row per aircraft.
-- No cleaning here, so I can always rebuild the next layers from it.

CREATE OR REPLACE TABLE workspace.flights.bronze_states AS
SELECT
    time AS snapshot_time,
    explode(states) AS state,              -- list of 17 values for one aircraft
    _metadata.file_path AS source_path,    -- which file the row came from
    current_timestamp() AS loaded_at
FROM read_files(
    '/Volumes/workspace/flights/raw/',
    format => 'json',
    multiLine => true,
    schema => 'time BIGINT, states ARRAY<ARRAY<STRING>>'
);