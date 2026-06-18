-- Fact table: setiap baris = satu transaksi
-- Hanya berisi metric dan foreign keys ke dimensi
WITH stg AS (
    SELECT * FROM {{ ref('stg_transactions') }}
)

SELECT
    -- Keys
    order_id,
    customer_id,
    product_id,

    -- Dimensi waktu
    order_date,
    order_year,
    order_month,

    -- Metrics
    amount_idr,
    amount_usd,
    spending_category,

    -- Metadata
    processed_at

FROM stg