-- Dimension table untuk customer
-- Satu baris per customer, berisi semua atribut customer
WITH customers_raw AS (
    SELECT DISTINCT
        customer_id,
        name            AS customer_name,
        city,
        join_date
    FROM {{ source('learning_DE', 'transactions_clean') }}
),

-- Tambahkan surrogate key dan klasifikasi
customers_enriched AS (
    SELECT
        customer_id,
        customer_name,
        city,
        join_date,

        -- Klasifikasi region
        CASE
            WHEN city IN ('Jakarta', 'Tangerang', 'Depok', 'Bekasi') THEN 'Jabodetabek'
            WHEN city IN ('Bandung')                                  THEN 'Jawa Barat'
            WHEN city IN ('Surabaya', 'Semarang')                     THEN 'Jawa Timur & Tengah'
            ELSE 'Luar Jawa'
        END AS region,

        -- Segmentasi berdasarkan join_date
        CASE
            WHEN join_date < '2021-01-01' THEN 'loyal'
            WHEN join_date < '2023-01-01' THEN 'regular'
            ELSE 'new'
        END AS customer_segment

    FROM customers_raw
)

SELECT * FROM customers_enriched