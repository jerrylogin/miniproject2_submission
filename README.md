# CloudDesk — Mini Project 2 (dbt)

Layered dbt project: raw seeds → staging → intermediate → marts, plus an SCD Type 2 snapshot.

## Repository

- https://github.com/jerrylogin/miniproject2_submission

## Requirements

- Packages in `requirements.txt` (includes `dbt-core` and `dbt-duckdb`)

## Setup

```bash
python -m venv .venv
source .venv/bin/activate   # Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

`profiles.yml` is project-local (DuckDB file `clouddesk.duckdb`). Pass `--profiles-dir .` if dbt does not find it automatically.

## Run

```bash
dbt deps --profiles-dir .
dbt seed --profiles-dir .
dbt snapshot --profiles-dir .
dbt run --profiles-dir .
dbt test --profiles-dir .
```

Or in one build after deps/seed:

```bash
dbt build --profiles-dir .
```

## Project layout

| Path | Role |
|------|------|
| `models/staging/` | Clean/rename/cast; `source()` |
| `models/intermediate/` | Joins/reshapes; `ref()` only |
| `models/marts/` | Facts & dimensions (tables) |
| `snapshots/` | SCD2 on subscriptions |
| `tests/` | Singular business-rule tests |
| `seeds/` | Raw CSV sources |
| `docs/test-annotations.md` | Why each test matters |
| `screenshots/` | `dbt run` / `dbt test` / DAG evidence |

## Screenshots

- `screenshots/dbt-run.png`
- `screenshots/dbt-test.png`
- `screenshots/dbt-dag.png`
- `screenshots/dbt.pdf`

## Screencast

- [Project walkthrough (SharePoint)](https://northeastern-my.sharepoint.com/:v:/g/personal/sun_changr_northeastern_edu/IQBESbFyXiALQb7YvUXdxxg-AQv2m5BK6txHPt5ICk_Xni4?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=4mNJr4)
