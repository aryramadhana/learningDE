# Modern Data Stack — E-Commerce Data Pipeline

End-to-end data pipeline project built as part of a self-paced Data Engineering learning journey, transitioning from Data Analyst to Data Engineer. This project implements a production-style **Modern Data Stack** using BigQuery, dbt, and Apache Airflow.

## Overview

This pipeline transforms raw e-commerce transaction data into analytics-ready tables, fully automated with daily scheduling, data quality testing, and historical change tracking.

```
transactions_clean (BigQuery)
        │
        ▼
stg_transactions (dbt staging)
        │
        ▼
dim_customers ──┐
dim_products ───┼──▶ fct_transactions / fct_transactions_incremental
        │
        ▼
mart_city_summary (dbt mart)
        │
        ▼
customers_snapshot (SCD Type 2)
        │
        ▼
Airflow DAG — automated daily at 06:00
```

## Tech Stack

| Tool | Purpose |
|---|---|
| **Google BigQuery** | Cloud data warehouse — partitioned & clustered tables |
| **dbt Core** | Data transformation, testing, and documentation |
| **Apache Airflow** | Orchestration and scheduling (via Docker) |
| **Docker** | Containerized environment for Airflow and dbt |
| **Python / PySpark** | Upstream ETL pipeline (raw data generation) |

## Architecture

### Data Layers

- **Source**: `transactions_clean` — 1.2M+ rows of cleaned transaction data, partitioned by month and clustered by `status, city`
- **Staging**: `stg_transactions` — column renaming, standardization, null filtering (materialized as view)
- **Dimensions**: `dim_customers`, `dim_products` — enriched with region classification, customer segmentation, and product categorization
- **Facts**: `fct_transactions` (full refresh) and `fct_transactions_incremental` (incremental load using `processed_at` watermark)
- **Marts**: `mart_city_summary` — business-ready aggregation by region, customer segment, and product category
- **Snapshots**: `customers_snapshot` — SCD Type 2 tracking of customer attribute changes over time

### Data Quality

14 automated dbt tests across all layers, including:
- `unique` and `not_null` on primary keys
- `accepted_values` on categorical fields (status, city, spending category, region, segment)

### Orchestration

A single Airflow DAG (`de_pipeline_harian`) runs daily at 06:00, executing models in dependency order:

```
stg_transactions → dim_customers → dim_products → fct_transactions
→ fct_transactions_incremental → mart_city_summary → snapshot → test
```

Configuration (paths, project/dataset names) is fully externalized via **Airflow Variables** — no hardcoded values in the DAG code. Failures trigger an `on_failure_callback` for alerting.

## Key Engineering Decisions

- **Partitioning by month + clustering by status/city** on the source table to minimize bytes scanned and reduce query cost
- **View materialization for staging, table for marts** — balances storage cost against query performance for frequently-accessed layers
- **Incremental model using `processed_at` rather than `order_date`** as the watermark column, to correctly capture late-arriving or corrected records without relying on business event time
- **Star schema refactor** — separated fact table (keys + metrics only) from dimension tables (descriptive attributes), improving join efficiency and query clarity
- **SCD Type 2 via dbt snapshots** to preserve historical customer attributes (e.g., city changes) for point-in-time analysis

## Project Structure

```
dbt_project/
└── de_bootcamp/
    ├── models/
    │   ├── staging/
    │   │   ├── sources.yml
    │   │   ├── schema.yml
    │   │   └── stg_transactions.sql
    │   └── marts/
    │       ├── schema.yml
    │       ├── dimensions/
    │       │   ├── schema.yml
    │       │   ├── dim_customers.sql
    │       │   └── dim_products.sql
    │       ├── fct_transactions.sql
    │       ├── fct_transactions_incremental.sql
    │       └── mart_city_summary.sql
    ├── snapshots/
    │   └── customers_snapshot.sql
    └── dbt_project.yml

dags/
└── de_pipeline.py
```

## Running Locally

**Prerequisites**: Docker Desktop, a GCP project with BigQuery enabled, and a service account key with BigQuery permissions.

```bash
# Start Airflow
docker compose up -d

# Build dbt image
docker build -f Dockerfile.dbt -t dbt-bigquery .

# Test dbt connection
docker run --rm -v <path>/dbt_project:/dbt dbt-bigquery debug \
    --profiles-dir /dbt --project-dir /dbt/de_bootcamp

# Run full pipeline (build = run + test)
docker run --rm -v <path>/dbt_project:/dbt dbt-bigquery build \
    --profiles-dir /dbt --project-dir /dbt/de_bootcamp
```

Airflow UI available at `http://localhost:8080`.

## Results

- 1.2M+ rows processed through the pipeline
- 14/14 data quality tests passing
- Incremental model reduces reprocessing from full table scans to near-zero on subsequent runs
- Fully automated daily run with zero manual intervention

## Learning Context

This project was built as part of a structured self-study curriculum covering SQL, Python, PySpark (Phase 1), followed by BigQuery, dbt, and Airflow (Phase 2). It represents the capstone project for the Modern Data Stack phase.

---

*Built independently as part of learning by #DABelajar. (using ai as assistant)*