# Automated Mobility ELT Pipeline (Apache Airflow + Snowflake + dbt + Power BI)

## Business Problem
Built an automated daily batch ELT pipeline for a Tier-2 mobility platform to track city-level trip targets, repeat passenger rates, and driver incentive performance across 10+ cities.

## Architecture & Tech Stack
* **Orchestration & Containerization:** Apache Airflow 3.4.0 running in Docker (`docker-compose.yaml`, custom `Dockerfile`) executing daily scheduled DAGs (`goodcabs_daily_elt.py`)
* **Ingestion & Warehouse:** Automated Python/Snowflake stage loading into Snowflake (`STAGING` & `MARTS` schemas)
* **Transformation & Testing:** `dbt-snowflake` modeling staging views and city-level mart tables (`mart_city_performance`) with automated schema tests (`unique`, `not_null`)
* **BI & Reporting:** Power BI connected directly to Snowflake marts covering Executive Performance, Operational Deep Dive, and Target Analytics

## Repository Structure
* `dags/` — Airflow daily ELT DAG (`goodcabs_daily_elt.py`)
* `dbt/` — `dbt-snowflake` project configuration, staging models, marts, and tests
* `scripts/` — Ingestion and data preparation scripts
* `config/` & `plugins/` — Airflow configuration and custom plugins
* `powerbi/` — Power BI `.pbix` report and dashboard previews
* `Dockerfile` & `docker-compose.yaml` — Containerized Airflow + dbt environment

## Live Dashboard
*[Link to NovyPro Interactive Dashboard — Coming Soon]*
