![Map of airborne aircraft](docs/map.png)
# Flight Lakehouse

A batch pipeline that takes aircraft positions from the OpenSky API and loads them into Delta tables on Databricks.

## Flow

```
OpenSky API -> laptop (JSON) -> Databricks volume -> Bronze -> Silver -> Gold
```

| Layer | What it holds |
|---|---|
| Bronze | One row per aircraft, values as received |
| Silver | Named and typed columns |
| Gold | Airborne aircraft per country of registration, per snapshot |

## How to run

1. In Databricks, create the schema and volume:

```sql
CREATE SCHEMA IF NOT EXISTS workspace.flights;
CREATE VOLUME IF NOT EXISTS workspace.flights.raw;
```

2. Create a `.env` file with `DATABRICKS_HOST` and `DATABRICKS_TOKEN`.
3. Install the libraries: `pip install requests python-dotenv`
4. Run `python ingestion/fetch_states.py`
5. Run `python ingestion/upload_to_volume.py`
6. Run the SQL files in `notebooks/` in number order.

## Limitations

- Every step is started by hand. There is no scheduler yet.
- The tables are rebuilt from all files on each run.
- Rows with impossible values are copied to `rejected_states` but not yet removed from Silver.
- OpenSky coverage depends on its receivers, so this is not all world traffic.