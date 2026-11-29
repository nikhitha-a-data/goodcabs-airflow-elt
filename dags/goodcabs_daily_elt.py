from datetime import datetime, timedelta
from airflow import DAG
from airflow.providers.standard.operators.bash import BashOperator

# Uncomment if/when enabling Snowflake raw load tasks inside this DAG:
# from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator
#
# TABLES = [
#     "dim_city",
#     "dim_date",
#     "fact_passenger_summary",
#     "dim_repeat_trip_distribution",
#     "fact_trips",
#     "city_target_passenger_rating",
#     "monthly_target_new_passengers",
#     "monthly_target_trips",
# ]



DBT_BIN = "/home/airflow/.local/bin/dbt"
DBT_PROJECT_DIR = "/opt/airflow/dbt"
DBT_PROFILES_DIR = "/home/airflow/.dbt"
DBT_LOG_PATH = "/tmp/dbt_logs"
DBT_TARGET_PATH = "/tmp/dbt_target"

default_args = {
    "owner": "analytics_engineer",
    "retries": 2,
    "retry_delay": timedelta(minutes=2),
}

with DAG(
    dag_id="goodcabs_daily_elt",
    default_args=default_args,
    start_date=datetime(2026, 1, 1),
    schedule="@daily",
    catchup=False,
    tags=["goodcabs", "elt", "snowflake"],
) as dag:

    # If you uncomment the loop below, append each task to `load_tasks`
    # and set `load_tasks >> dbt_run >> dbt_test`.
    # load_tasks = []
    # for table in TABLES:
    #     load_sql = f"""
    #     PUT file:///opt/airflow/data/{table}.csv @GOODCABS_STAGE AUTO_COMPRESS=TRUE OVERWRITE=TRUE;
    #     TRUNCATE TABLE GOODCABS_PROD.RAW.{table.upper()};
    #     COPY INTO GOODCABS_PROD.RAW.{table.upper()}
    #     FROM @GOODCABS_STAGE/{table}.csv.gz
    #     FILE_FORMAT = (FORMAT_NAME = 'CSV_FORMAT')
    #     ON_ERROR = 'ABORT_STATEMENT';
    #     """
    #     load_task = SQLExecuteQueryOperator(
    #         task_id=f"load_{table}",
    #         conn_id="snowflake_default",
    #         sql=load_sql,
    #     )
    #     load_tasks.append(load_task)

    dbt_run = BashOperator(
        task_id="dbt_run",
        bash_command=(
            f"{DBT_BIN} run --project-dir {DBT_PROJECT_DIR} "
            f"--profiles-dir {DBT_PROFILES_DIR} --log-path {DBT_LOG_PATH}"
        ),
    )

    dbt_test = BashOperator(
        task_id="dbt_test",
        bash_command=(
            f"{DBT_BIN} test --project-dir {DBT_PROJECT_DIR} "
            f"--profiles-dir {DBT_PROFILES_DIR} --log-path {DBT_LOG_PATH}"
        ),
    )

    dbt_run >> dbt_test