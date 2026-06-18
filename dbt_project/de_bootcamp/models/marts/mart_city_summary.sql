-- Summary bisnis per region per bulan
-- Menggunakan dim_customers untuk enrichment
WITH fct AS (
    SELECT * FROM {{ ref('fct_transactions') }}
),

dim_cust AS (
    SELECT * FROM {{ ref('dim_customers') }}
),

dim_prod AS (
    SELECT * FROM {{ ref('dim_products') }}

),

joined AS (
    SELECT
        f.order_date,
        f.order_year,
        f.order_month,
        c.city,
        c.region,
        c.customer_segment,
        p.category        AS product_category,
        f.amount_idr,
        f.amount_usd,
        f.spending_category
    FROM fct f
    LEFT JOIN dim_cust c ON f.customer_id = c.customer_id
    LEFT JOIN dim_prod p ON f.product_id  = p.product_id
)

SELECT
    order_year,
    order_month,
    city,
    region,
    customer_segment,
    product_category,
    COUNT(*)                              AS total_orders,
    COUNT(DISTINCT order_date)            AS active_days,
    ROUND(SUM(amount_idr), 0)             AS total_amount_idr,
    ROUND(AVG(amount_idr), 0)             AS avg_amount_idr,
    ROUND(SUM(amount_usd), 2)             AS total_amount_usd,
    COUNTIF(spending_category = 'high')   AS high_spenders,
    COUNTIF(spending_category = 'medium') AS medium_spenders,
    COUNTIF(spending_category = 'low')    AS low_spenders

FROM joined
GROUP BY
    order_year, order_month, city, region,
    customer_segment, product_category
ORDER BY
    order_year, order_month, total_amount_idr DESC