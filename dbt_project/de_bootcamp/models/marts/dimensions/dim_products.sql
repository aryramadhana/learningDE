-- Dimension table untuk produk
WITH products_raw AS (
    SELECT DISTINCT
        product_id
    FROM {{ source('learning_DE', 'transactions_clean') }}
),

-- Enrich dengan kategori berdasarkan product_id pattern
products_enriched AS (
    SELECT
        product_id,

        -- Simulasi kategori berdasarkan range product_id
        CASE
            WHEN CAST(SUBSTR(product_id, 2) AS INT64) BETWEEN 1   AND 50  THEN 'Electronics'
            WHEN CAST(SUBSTR(product_id, 2) AS INT64) BETWEEN 51  AND 100 THEN 'Fashion'
            WHEN CAST(SUBSTR(product_id, 2) AS INT64) BETWEEN 101 AND 150 THEN 'Food & Beverage'
            ELSE 'Home & Living'
        END AS category,

        CASE
            WHEN CAST(SUBSTR(product_id, 2) AS INT64) BETWEEN 1   AND 50  THEN 'High'
            WHEN CAST(SUBSTR(product_id, 2) AS INT64) BETWEEN 51  AND 100 THEN 'Medium'
            ELSE 'Low'
        END AS price_tier

    FROM products_raw
)

SELECT * FROM products_enriched