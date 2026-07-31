-- ============================================================
-- E-commerce Customer Analytics — Business Analysis Queries
-- Run after schema.sql. Uses vw_order_revenue for revenue math.
-- ============================================================

-- ------------------------------------------------------------
-- 1. TOP 10 CUSTOMERS BY REVENUE
-- ------------------------------------------------------------
SELECT
    c.customer_id,
    c.customer_segment,
    c.loyalty_status,
    COUNT(DISTINCT o.order_id)      AS total_orders,
    ROUND(SUM(o.net_revenue), 2)    AS total_revenue
FROM vw_order_revenue o
JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_segment, c.loyalty_status
ORDER BY total_revenue DESC
LIMIT 10;


-- ------------------------------------------------------------
-- 2. MONTHLY SALES TREND
-- ------------------------------------------------------------
SELECT
    DATE_TRUNC('month', order_date)         AS order_month,
    COUNT(DISTINCT order_id)                AS total_orders,
    ROUND(SUM(net_revenue), 2)              AS total_revenue,
    ROUND(AVG(net_revenue), 2)              AS avg_order_value
FROM vw_order_revenue
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY order_month;


-- ------------------------------------------------------------
-- 3. REPEAT CUSTOMERS (customers with 2+ orders) & repeat rate
-- ------------------------------------------------------------
WITH order_counts AS (
    SELECT customer_id, COUNT(DISTINCT order_id) AS n_orders
    FROM vw_order_revenue
    GROUP BY customer_id
)
SELECT
    COUNT(*) FILTER (WHERE n_orders >= 2)                         AS repeat_customers,
    COUNT(*)                                                      AS total_purchasing_customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE n_orders >= 2) / COUNT(*), 2) AS repeat_purchase_rate_pct
FROM order_counts;


-- ------------------------------------------------------------
-- 4. CATEGORY-WISE REVENUE
-- ------------------------------------------------------------
SELECT
    category,
    COUNT(DISTINCT order_id)        AS total_orders,
    ROUND(SUM(net_revenue), 2)      AS total_revenue,
    ROUND(AVG(net_revenue), 2)      AS avg_order_value,
    ROUND(100.0 * SUM(net_revenue) / SUM(SUM(net_revenue)) OVER (), 2) AS pct_of_total_revenue
FROM vw_order_revenue
GROUP BY category
ORDER BY total_revenue DESC;


-- ------------------------------------------------------------
-- 5. RETURN ANALYSIS (by category)
-- ------------------------------------------------------------
SELECT
    category,
    COUNT(*)                                                   AS total_orders,
    COUNT(*) FILTER (WHERE return_status = 'Returned')         AS returned_orders,
    ROUND(100.0 * COUNT(*) FILTER (WHERE return_status = 'Returned') / COUNT(*), 2) AS return_rate_pct,
    ROUND(AVG(delivery_time_days) FILTER (WHERE return_status = 'Returned'), 1)      AS avg_delivery_days_when_returned
FROM orders
GROUP BY category
ORDER BY return_rate_pct DESC;


-- ------------------------------------------------------------
-- 6. CUSTOMER SEGMENTATION (revenue & behavior by segment)
-- ------------------------------------------------------------
SELECT
    c.customer_segment,
    COUNT(DISTINCT c.customer_id)              AS customers,
    COUNT(DISTINCT o.order_id)                 AS total_orders,
    ROUND(SUM(o.net_revenue), 2)               AS total_revenue,
    ROUND(SUM(o.net_revenue) / COUNT(DISTINCT c.customer_id), 2) AS revenue_per_customer,
    ROUND(100.0 * SUM(o.net_revenue) / SUM(SUM(o.net_revenue)) OVER (), 2) AS pct_of_total_revenue
FROM customers c
LEFT JOIN vw_order_revenue o ON o.customer_id = c.customer_id
GROUP BY c.customer_segment
ORDER BY total_revenue DESC;


-- ------------------------------------------------------------
-- 7. REVENUE BY ACQUISITION CHANNEL (+ implied CAC using marketing spend)
-- ------------------------------------------------------------
SELECT
    c.acquisition_channel,
    COUNT(DISTINCT c.customer_id)          AS customers_acquired,
    ROUND(SUM(o.net_revenue), 2)           AS total_revenue,
    ROUND(SUM(o.net_revenue) / COUNT(DISTINCT c.customer_id), 2) AS revenue_per_customer
FROM customers c
LEFT JOIN vw_order_revenue o ON o.customer_id = c.customer_id
GROUP BY c.acquisition_channel
ORDER BY total_revenue DESC;


-- ------------------------------------------------------------
-- 8. TOP PRODUCTS (by revenue)
-- ------------------------------------------------------------
SELECT
    product_id,
    category,
    brand,
    COUNT(DISTINCT order_id)     AS times_ordered,
    SUM(quantity)                AS units_sold,
    ROUND(SUM(net_revenue), 2)   AS total_revenue
FROM vw_order_revenue
GROUP BY product_id, category, brand
ORDER BY total_revenue DESC
LIMIT 20;


-- ------------------------------------------------------------
-- 9. AVERAGE ORDER VALUE (overall, and by month)
-- ------------------------------------------------------------
SELECT ROUND(AVG(net_revenue), 2) AS overall_aov
FROM vw_order_revenue;

SELECT
    DATE_TRUNC('month', order_date) AS order_month,
    ROUND(AVG(net_revenue), 2)      AS aov
FROM vw_order_revenue
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY order_month;


-- ------------------------------------------------------------
-- 10. CUSTOMER LIFETIME VALUE (CLV) — simple historical CLV
--     CLV = total net revenue generated per customer to date
-- ------------------------------------------------------------
SELECT
    c.customer_id,
    c.customer_segment,
    c.acquisition_channel,
    MIN(o.order_date)                     AS first_purchase,
    MAX(o.order_date)                     AS last_purchase,
    COUNT(DISTINCT o.order_id)            AS total_orders,
    ROUND(SUM(o.net_revenue), 2)          AS clv
FROM customers c
JOIN vw_order_revenue o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_segment, c.acquisition_channel
ORDER BY clv DESC;


-- ------------------------------------------------------------
-- BONUS: CUSTOMER RETENTION RATE (active in month M who were also active in M-1)
-- ------------------------------------------------------------
WITH monthly_activity AS (
    SELECT DISTINCT
        customer_id,
        DATE_TRUNC('month', order_date) AS activity_month
    FROM vw_order_revenue
)
SELECT
    curr.activity_month,
    COUNT(DISTINCT curr.customer_id)                                   AS active_customers,
    COUNT(DISTINCT prev.customer_id)                                   AS retained_from_prior_month,
    ROUND(100.0 * COUNT(DISTINCT prev.customer_id) / NULLIF(COUNT(DISTINCT curr.customer_id), 0), 2) AS retention_rate_pct
FROM monthly_activity curr
LEFT JOIN monthly_activity prev
    ON prev.customer_id = curr.customer_id
   AND prev.activity_month = curr.activity_month - INTERVAL '1 month'
GROUP BY curr.activity_month
ORDER BY curr.activity_month;


-- ------------------------------------------------------------
-- BONUS: PAYMENT METHOD DISTRIBUTION
-- ------------------------------------------------------------
SELECT
    payment_method,
    COUNT(*)                                                    AS order_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)          AS pct_of_orders,
    ROUND(SUM(net_revenue), 2)                                  AS total_revenue
FROM vw_order_revenue
GROUP BY payment_method
ORDER BY order_count DESC;


-- ------------------------------------------------------------
-- BONUS: TOP CITIES BY REVENUE
-- ------------------------------------------------------------
SELECT
    c.city,
    c.country,
    COUNT(DISTINCT o.order_id)   AS total_orders,
    ROUND(SUM(o.net_revenue), 2) AS total_revenue
FROM customers c
JOIN vw_order_revenue o ON o.customer_id = c.customer_id
GROUP BY c.city, c.country
ORDER BY total_revenue DESC
LIMIT 10;
