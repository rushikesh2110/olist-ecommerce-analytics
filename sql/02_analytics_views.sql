USE olist_db;

-- =========================================================================
-- 1. Monthly Sales KPI View (GMV, Order Count, AOV)
-- =========================================================================
CREATE OR REPLACE VIEW vw_monthly_sales AS
SELECT 
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_gmv,
    ROUND(SUM(oi.price), 2) AS total_product_revenue,
    ROUND(SUM(oi.freight_value), 2) AS total_freight,
    ROUND(SUM(oi.price + oi.freight_value) / COUNT(DISTINCT o.order_id), 2) AS aov
FROM orders o
JOIN order_items oi 
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY order_month;


-- =========================================================================
-- 2. Category Performance View (English Name, Revenue, Items, Avg Review)
-- =========================================================================


CREATE OR REPLACE VIEW vw_category_performance AS
SELECT 
    COALESCE(t.product_category_name_english, p.product_category_name, 'Unknown') AS category_english,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(oi.order_item_id) AS total_items_sold,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS avg_item_price,
    ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM order_items oi
JOIN orders o 
    ON oi.order_id = o.order_id
JOIN products p 
    ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation_clean t 
    ON p.product_category_name = t.product_category_name
LEFT JOIN order_reviews r 
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
GROUP BY COALESCE(t.product_category_name_english, p.product_category_name, 'Unknown')
ORDER BY total_revenue DESC;


-- =========================================================================
-- 3. Delivery SLA View (Estimated vs Actual Days & Late Delivery %)
-- =========================================================================
CREATE OR REPLACE VIEW vw_delivery_sla AS
SELECT 
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
    c.customer_state,
    COUNT(o.order_id) AS total_delivered_orders,
    ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)), 2) AS avg_actual_delivery_days,
    ROUND(AVG(DATEDIFF(o.order_estimated_delivery_date, o.order_purchase_timestamp)), 2) AS avg_estimated_delivery_days,
    SUM(CASE 
            WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 
            ELSE 0 
        END) AS late_orders_count,
    ROUND(
        (SUM(CASE 
                WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 
                ELSE 0 
             END) * 100.0) / COUNT(o.order_id), 2
    ) AS late_delivery_pct
FROM orders o
JOIN customers c 
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m'), c.customer_state
ORDER BY order_month, late_delivery_pct DESC;


-- =========================================================================
-- 4. Payment Mix View (Payment Share & Installment Trends)
-- =========================================================================
CREATE OR REPLACE VIEW vw_payment_mix AS
SELECT 
    op.payment_type,
    COUNT(DISTINCT op.order_id) AS total_orders,
    ROUND(SUM(op.payment_value), 2) AS total_payment_value,
    ROUND(
        (SUM(op.payment_value) * 100.0) / (SELECT SUM(payment_value) FROM order_payments), 2
    ) AS revenue_share_pct,
    ROUND(AVG(op.payment_installments), 2) AS avg_installments,
    MAX(op.payment_installments) AS max_installments
FROM order_payments op
JOIN orders o 
    ON op.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND op.payment_type <> 'not_defined'
GROUP BY op.payment_type
ORDER BY total_payment_value DESC;


USE olist_db;

CREATE OR REPLACE VIEW vw_state_performance AS
SELECT
    c.customer_state AS state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue,
    ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
LEFT JOIN order_reviews r ON o.order_id = r.order_id
GROUP BY c.customer_state;



SELECT 'vw_monthly_sales' AS view_name, COUNT(*) AS row_count FROM vw_monthly_sales
UNION ALL
SELECT 'vw_category_performance', COUNT(*) FROM vw_category_performance
UNION ALL
SELECT 'vw_delivery_sla', COUNT(*) FROM vw_delivery_sla
UNION ALL
SELECT 'vw_payment_mix', COUNT(*) FROM vw_payment_mix;


SELECT * FROM olist_db.vw_monthly_sales LIMIT 10;