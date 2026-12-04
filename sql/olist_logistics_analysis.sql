/* ============================================================================
   PROJECT: Olist Brazilian E-Commerce Logistics & Satisfaction Analysis
   AUTHOR: Lubna Hindi Gharzeldin
   TOOL: Google BigQuery (Standard SQL)
   ============================================================================ */

-- 1. Order Status Exploration
SELECT
  order_status,
  COUNT(*) AS total_orders
FROM `olist_project.olist_orders_dataset`
GROUP BY order_status
ORDER BY total_orders DESC;


-- 2. Impact of Delivery Delay on Customer Review Scores (Time-Tier Breakdown)
WITH with_delay AS (
  SELECT
    order_id,
    DATE_DIFF(order_delivered_customer_date, order_estimated_delivery_date, DAY) AS delay_days,
    CASE
      WHEN DATE_DIFF(order_delivered_customer_date, order_estimated_delivery_date, DAY) BETWEEN 1 AND 3 THEN 'Late (1-3 days)'
      WHEN DATE_DIFF(order_delivered_customer_date, order_estimated_delivery_date, DAY) > 3 THEN 'Late (+3 days)'
      ELSE 'On Time'
    END AS delivery_status
  FROM `olist_project.olist_orders_dataset`
  WHERE order_status = 'delivered'
    AND order_delivered_customer_date IS NOT NULL
)
SELECT
  delivery_status,
  COUNT(*) AS total_orders,
  ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM with_delay
JOIN `olist_project.olist_order_reviews_dataset` AS r
  ON with_delay.order_id = r.order_id
GROUP BY delivery_status
ORDER BY avg_review_score DESC;


-- 3. Geographic Delay Distribution by Customer State
WITH with_delay AS (
  SELECT
    customer_id,
    order_id,
    DATE_DIFF(order_delivered_customer_date, order_estimated_delivery_date, DAY) AS delay_day
  FROM `olist_project.olist_orders_dataset`
  WHERE order_status = 'delivered'
    AND order_delivered_customer_date IS NOT NULL
)
SELECT
  c.customer_state,
  COUNT(*) AS total_orders,
  ROUND(AVG(r.review_score), 2) AS avg_score,
  ROUND(AVG(delay_day), 2) AS avg_delay_days,
  ROUND(COUNTIF(delay_day > 0) * 100.0 / COUNT(*), 2) AS pct_delay
FROM with_delay
JOIN `olist_project.olist_order_reviews_dataset` AS r
  ON with_delay.order_id = r.order_id
JOIN `olist_project.olist_customers_dataset` AS c
  ON with_delay.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY pct_delay DESC;


-- 4. Root Cause Diagnosis in AL & MA (Out-of-State Seller Dependency)
WITH orders_with_delay AS (
  SELECT
    o.order_id,
    o.customer_id,
    oi.seller_id,
    DATE_DIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date, DAY) AS delay_day
  FROM `olist_project.olist_orders_dataset` AS o
  JOIN `olist_project.olist_order_items_dataset` AS oi
    ON o.order_id = oi.order_id
  WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
)
SELECT
  c.customer_state,
  COUNT(*) AS total_orders,
  ROUND(COUNTIF(s.seller_state != c.customer_state) * 100.0 / COUNT(*), 2) AS pct_from_outside,
  ROUND(COUNTIF(d.delay_day > 0) * 100.0 / COUNT(*), 2) AS pct_delay,
  ROUND(AVG(r.review_score), 2) AS avg_score
FROM orders_with_delay AS d
JOIN `olist_project.olist_order_reviews_dataset` AS r
  ON d.order_id = r.order_id
JOIN `olist_project.olist_customers_dataset` AS c
  ON d.customer_id = c.customer_id
JOIN `olist_project.olist_sellers_dataset` AS s
  ON d.seller_id = s.seller_id
WHERE c.customer_state IN ('AL', 'MA')
GROUP BY c.customer_state;


-- 5. Freight Cost & Delay Burden by State and Delivery Type (Intra-State vs. Inter-State)
WITH order_metrics AS (
  SELECT
    o.order_id,
    o.customer_id,
    DATE_DIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date, DAY) AS delay_days,
    CASE
      WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1
      ELSE 0
    END AS is_delayed,
    AVG(r.review_score) AS avg_order_review
  FROM `olist_project.olist_orders_dataset` AS o
  LEFT JOIN `olist_project.olist_order_reviews_dataset` AS r
    ON o.order_id = r.order_id
  WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
  GROUP BY
    o.order_id,
    o.customer_id,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date
),
item_level AS (
  SELECT
    c.customer_state,
    s.seller_state,
    CASE
      WHEN s.seller_state = c.customer_state THEN 'Same State'
      ELSE 'Different State'
    END AS delivery_type,
    i.price,
    i.freight_value,
    om.delay_days,
    om.is_delayed,
    om.avg_order_review
  FROM `olist_project.olist_order_items_dataset` AS i
  JOIN `olist_project.olist_orders_dataset` AS o
    ON i.order_id = o.order_id
  JOIN `olist_project.olist_customers_dataset` AS c
    ON o.customer_id = c.customer_id
  JOIN `olist_project.olist_sellers_dataset` AS s
    ON i.seller_id = s.seller_id
  JOIN order_metrics AS om
    ON o.order_id = om.order_id
)
SELECT
  customer_state,
  delivery_type,
  COUNT(*) AS total_items,
  ROUND(AVG(price), 2) AS avg_price,
  ROUND(AVG(freight_value), 2) AS avg_freight,
  ROUND(AVG(freight_value) * 100.0 / NULLIF(AVG(price), 0), 2) AS freight_pct_of_price,
  ROUND(AVG(delay_days), 2) AS avg_delay_days,
  ROUND(AVG(is_delayed) * 100.0, 2) AS pct_delayed,
  ROUND(AVG(avg_order_review), 2) AS avg_review_score
FROM item_level
GROUP BY
  customer_state,
  delivery_type
HAVING COUNT(*) >= 50
ORDER BY
  pct_delayed DESC,
  total_items DESC;
