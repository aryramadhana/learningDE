WITH source AS (
    SELECT * FROM {{ source('learning_DE', 'transactions_clean') }}
),

renamed AS (
    SELECT
        order_id,
        customer_id,
        product_id,
        status,
        order_date,
        amount_clean                          AS amount_idr,
        ROUND(amount_usd, 2)                  AS amount_usd,
        LOWER(spending_category)              AS spending_category,
        city,
        name                                  AS customer_name,
        EXTRACT(YEAR FROM order_date)         AS order_year,
        EXTRACT(MONTH FROM order_date)        AS order_month,
        processed_at
    FROM source
)

SELECT * FROM renamed
WHERE amount_idr IS NOT NULL  -- ← tambahkan ini