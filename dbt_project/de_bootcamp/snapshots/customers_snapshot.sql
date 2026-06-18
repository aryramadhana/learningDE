{% snapshot customers_snapshot %}

{{
    config(
        target_schema='learning_DE',
        unique_key='customer_id',
        strategy='check',
        check_cols=['city', 'name'],
    )
}}

-- Deduplikasi dulu — ambil satu record per customer
WITH customers_unique AS (
    SELECT DISTINCT
        customer_id,
        name,
        city,
        join_date
    FROM {{ source('learning_DE', 'transactions_clean') }}
)

SELECT * FROM customers_unique

{% endsnapshot %}