{{
    config(
        materialized='incremental',
        unique_key='order_id',
        on_schema_change='sync_all_columns'
    )
}}

WITH stg AS (
    SELECT * FROM {{ ref('stg_transactions') }}
)

SELECT
    order_id,
    customer_id,
    product_id,
    customer_name,
    city,
    order_date,
    order_year,
    order_month,
    amount_idr,
    amount_usd,
    spending_category,
    processed_at

FROM stg

{% if is_incremental() %}
-- Hanya ambil data yang lebih baru dari data terakhir di tabel
WHERE processed_at > (
    SELECT MAX(processed_at)
    FROM {{ this }}
)
{% endif %}