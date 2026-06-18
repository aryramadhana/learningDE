from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.models import Variable
from datetime import datetime, timedelta

def on_failure_callback(context):
    dag_id    = context['dag'].dag_id
    task_id   = context['task_instance'].task_id
    exec_date = context['execution_date']
    print(f"""
    ========================================
    ❌ PIPELINE GAGAL!
    DAG     : {dag_id}
    Task    : {task_id}
    Tanggal : {exec_date}
    ========================================
    """)

default_args = {
    'owner': 'de_bootcamp',
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
    'on_failure_callback': on_failure_callback,
}

DBT_PROJECT_PATH = Variable.get('dbt_project_path')
DBT_PROFILES_DIR = Variable.get('dbt_profiles_dir')
DBT_PROJECT_DIR  = Variable.get('dbt_project_dir')

# Urutan model yang benar — dependency order!
DBT_MODELS = [
    'stg_transactions',           # 1. staging dulu
    'dim_customers',              # 2. dimensions (parallel tapi kita chain)
    'dim_products',               # 3. dimensions
    'fct_transactions',           # 4. fact table
    'fct_transactions_incremental', # 5. incremental fact
    'mart_city_summary',          # 6. mart terakhir
]

with DAG(
    dag_id='de_pipeline_harian',
    description='Pipeline harian: dbt run per model + dbt test',
    default_args=default_args,
    start_date=datetime(2026, 1, 1),
    schedule='0 6 * * *',
    catchup=False,
    tags=['de_bootcamp', 'dbt'],
) as dag:

    # Generate task dbt run secara dynamic
    run_tasks = []
    for model in DBT_MODELS:
        task = BashOperator(
            task_id=f'dbt_run_{model}',
            bash_command=f'''
                docker run --rm \
                    -v {DBT_PROJECT_PATH}:/dbt \
                    dbt-bigquery run \
                    --profiles-dir {DBT_PROFILES_DIR} \
                    --project-dir {DBT_PROJECT_DIR} \
                    --select {model}
            ''',
        )
        run_tasks.append(task)

    # Task snapshot — jalankan setelah semua model selesai
    dbt_snapshot = BashOperator(
        task_id='dbt_snapshot',
        bash_command=f'''
            docker run --rm \
                -v {DBT_PROJECT_PATH}:/dbt \
                dbt-bigquery snapshot \
                --profiles-dir {DBT_PROFILES_DIR} \
                --project-dir {DBT_PROJECT_DIR}
        ''',
    )

    # Task test — jalankan paling akhir
    dbt_test = BashOperator(
        task_id='dbt_test',
        bash_command=f'''
            docker run --rm \
                -v {DBT_PROJECT_PATH}:/dbt \
                dbt-bigquery test \
                --profiles-dir {DBT_PROFILES_DIR} \
                --project-dir {DBT_PROJECT_DIR}
        ''',
    )

    # Urutan eksekusi
    for i in range(len(run_tasks) - 1):
        run_tasks[i] >> run_tasks[i + 1]

    run_tasks[-1] >> dbt_snapshot >> dbt_test