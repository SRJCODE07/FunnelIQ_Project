USE unneliq;

select * from unneliq.website_events;



USE funneliq;

-- Check for leading/trailing spaces or blank strings across text columns
SELECT 'device_type' AS col, COUNT(*) AS issue_rows
FROM website_events WHERE device_type IS NULL OR TRIM(device_type) = '' OR device_type <> TRIM(device_type)
UNION ALL
SELECT 'traffic_source', COUNT(*)
FROM website_events WHERE traffic_source IS NULL OR TRIM(traffic_source) = '' OR traffic_source <> TRIM(traffic_source)
UNION ALL
SELECT 'marketing_campaign', COUNT(*)
FROM website_events WHERE marketing_campaign IS NULL OR TRIM(marketing_campaign) = '' OR marketing_campaign <> TRIM(marketing_campaign)
UNION ALL
SELECT 'country', COUNT(*)
FROM website_events WHERE country IS NULL OR TRIM(country) = '' OR country <> TRIM(country)
UNION ALL
SELECT 'region', COUNT(*)
FROM website_events WHERE region IS NULL OR TRIM(region) = '' OR region <> TRIM(region)
UNION ALL
SELECT 'page_type', COUNT(*)
FROM website_events WHERE page_type IS NULL OR TRIM(page_type) = '' OR page_type <> TRIM(page_type)
UNION ALL
SELECT 'product_category', COUNT(*)
FROM website_events WHERE product_category IS NOT NULL AND (TRIM(product_category) = '' OR product_category <> TRIM(product_category));


-- 1. Trim spaces from all categorical text columns
UPDATE website_events
SET
    device_type        = NULLIF(TRIM(device_type), ''),
    traffic_source     = NULLIF(TRIM(traffic_source), ''),
    marketing_campaign = NULLIF(TRIM(marketing_campaign), ''),
    country            = NULLIF(TRIM(country), ''),
    region             = NULLIF(TRIM(region), ''),
    event_name         = TRIM(event_name),
    page_type          = NULLIF(TRIM(page_type), ''),
    product_category   = NULLIF(TRIM(product_category), '')
WHERE event_id IS NOT NULL;

-- 2. Standardize traffic_source casing (important for Excel & Power BI too)
UPDATE website_events
SET traffic_source = CASE LOWER(traffic_source)
    WHEN 'organic search' THEN 'Organic Search'
    WHEN 'paid search'    THEN 'Paid Search'
    WHEN 'direct'         THEN 'Direct'
    WHEN 'social'         THEN 'Social'
    WHEN 'referral'       THEN 'Referral'
    WHEN 'email'          THEN 'Email'
    ELSE traffic_source
END
WHERE event_id IS NOT NULL;

-- 3. Backfill blank device_type ONLY when another row in the same session has one
UPDATE website_events w
JOIN (
    SELECT session_id, MAX(device_type) AS known_device
    FROM website_events
    WHERE device_type IS NOT NULL
    GROUP BY session_id
) s ON w.session_id = s.session_id
SET w.device_type = s.known_device
WHERE w.device_type IS NULL;

-- 4. Label any remaining truly missing device_type values as 'Unknown'
UPDATE website_events
SET device_type = 'Unknown'
WHERE device_type IS NULL AND event_id IS NOT NULL;


-- Query 1: Dataset & Granularity Overview
-- Concept: Separates event volume (rows), visits (sessions), and people (visitors).
SELECT 
	COUNT(*) AS total_events,
    COUNT(DISTINCT session_id) AS total_sessions,
    COUNT(DISTINCT visitor_id) AS unique_visitors,
    MIN(event_date) AS start_date,
    MAX(event_date) AS end_date,
    ROUND(COALESCE(SUM(purchase_amount_usd),0),2) AS total_revenue_usd,
    ROUND(AVG(purchase_amount_usd),2) AS avg_revenue_usd
    FROM website_events;
    
    -- Query 2: Core 5-Stage E-Commerce Funnel (Distinct Sessions)
-- Concept: Conditional aggregation pivots vertical logs into horizontal stages.


SELECT
	COUNT(DISTINCT session_id) AS total_sessions,
    COUNT(DISTINCT CASE WHEN event_name = 'session_start' THEN session_id END) AS session_start_sessions,
    COUNT(DISTINCT CASE WHEN event_name = 'view_item' THEN session_id END) AS view_item_sessions,
    COUNT(DISTINCT CASE WHEN event_name = 'add_to_cart' THEN session_id END) AS add_to_cart_sessions,
    COUNT(DISTINCT CASE WHEN event_name = 'begin_checkout' THEN session_id END) AS begin_checkout_sessions,
    COUNT(DISTINCT CASE WHEN event_name = 'purchase' THEN session_id END) AS purchase_sessions
    FROM website_events;
    
    
    -- Query 3: Overall Funnel Conversion Rates (% of Total Sessions)
-- Concept: Uses a CTE (WITH) to keep total_sessions as a fixed denominator.

	
WITH funnel_counts AS (
SELECT 
	COUNT(DISTINCT session_id) AS total_sessions,
	COUNT(DISTINCT CASE WHEN event_name = 'view_item' THEN session_id END) AS view_item_sessions,
    COUNT(DISTINCT CASE WHEN event_name = 'add_to_cart' THEN session_id END) AS add_to_cart_sessions,
    COUNT(DISTINCT CASE WHEN event_name = 'begin_checkout' THEN session_id END) AS begin_checkout_sessions,
    COUNT(DISTINCT CASE WHEN event_name = 'purchase' THEN session_id END) AS purchase_sessions
    FROM website_events
    )
    SELECT 
		total_sessions,
        ROUND(view_item_sessions * 100.0 / total_sessions,2) AS pct_view_item,
        ROUND(add_to_cart_sessions * 100.0 / total_sessions,2) AS add_to_cart_sessions,
        ROUND(begin_checkout_sessions * 100.0 / total_sessions,2) AS pct_begin_check_out_sessions,
		ROUND(purchase_sessions * 100.0 / total_sessions,2) AS pct_purchese_sessions
        FROM funnel_counts;
	
    
    -- Query 4: Step-by-Step Drop-Off Analysis (Biggest Friction Point)
-- Concept: Calculates exact % of sessions lost between consecutive stages.

WITH funnel_counts AS (
    SELECT
        COUNT(DISTINCT session_id) AS s1_visit,
        COUNT(DISTINCT CASE WHEN event_name = 'view_item' THEN session_id END) AS s2_view,
        COUNT(DISTINCT CASE WHEN event_name = 'add_to_cart' THEN session_id END) AS s3_cart,
        COUNT(DISTINCT CASE WHEN event_name = 'begin_checkout' THEN session_id END) AS s4_checkout,
        COUNT(DISTINCT CASE WHEN event_name = 'purchase' THEN session_id END) AS s5_purchase
    FROM website_events
)

SELECT 
	ROUND((s1_visit - s2_view) * 100.0/NULLIF(s1_visit,0),2) AS dropoff_visit_to_view_pct,
    ROUND((s2_view - s3_cart) * 100.0 / NULLIF(s2_view, 0), 2) AS dropoff_view_to_cart_pct,
    ROUND((s3_cart - s4_checkout) * 100.0 / NULLIF(s3_cart, 0), 2) AS dropoff_cart_to_checkout_pct,
    ROUND((s4_checkout - s5_purchase) * 100.0 / NULLIF(s4_checkout, 0), 2) AS dropoff_checkout_to_purchase_pct
FROM funnel_counts;


-- Query 5: Conversion Rate & Revenue by Device Type
-- Concept: GROUP BY segments funnel efficiency across Mobile, Desktop, Tablet.

SELECT
	device_type,
    COUNT(DISTINCT session_id) AS total_sessions,
    COUNT(DISTINCT CASE WHEN event_name = 'begin_checkout' THEN session_id END) AS checkout_sessions,
    COUNT(DISTINCT CASE WHEN event_name = 'purchase' THEN session_id END) AS purchase_sessions,
    ROUND(
    COUNT(DISTINCT CASE WHEN event_name = 'purchase' THEN session_id END) * 100.0/NULLIF(COUNT(DISTINCT session_id),0),2) AS conversion_rate_pct,
    ROUND(COALESCE(SUM(purchase_amount_usd),0),2) AS total_revenue_usd,
    ROUND(COALESCE(SUM(purchase_amount_usd),0)/NULLIF(COUNT(session_id),0),2) AS revenue_per_session_usd
    FROM website_events
    GROUP BY device_type
    ORDER BY conversion_rate_pct DESC;
    
    -- Query 6: Traffic Source Performance (Volume vs. Conversion Quality)
-- Concept: Compares acquisition channels on conversion rate and revenue per session.

SELECT
    traffic_source,
    COUNT(DISTINCT session_id) AS total_sessions,
    COUNT(DISTINCT CASE WHEN event_name = 'purchase' THEN session_id END) AS purchase_sessions,
    ROUND(
        COUNT(DISTINCT CASE WHEN event_name = 'purchase' THEN session_id END) * 100.0
        / NULLIF(COUNT(DISTINCT session_id), 0), 2
    ) AS conversion_rate_pct,
    ROUND(COALESCE(SUM(purchase_amount_usd), 0), 2) AS total_revenue_usd,
    ROUND(COALESCE(SUM(purchase_amount_usd), 0) / NULLIF(COUNT(DISTINCT session_id), 0), 2) AS revenue_per_session_usd
FROM website_events
GROUP BY traffic_source
ORDER BY total_revenue_usd DESC;

-- Query 7: Marketing Campaign Effectiveness & Average Order Value (AOV)
-- Concept: Multi-column GROUP BY isolates high-converting vs. underperforming campaigns.

SELECT
    traffic_source,
    marketing_campaign,
    COUNT(DISTINCT session_id) AS total_sessions,
    COUNT(DISTINCT CASE WHEN event_name = 'purchase' THEN session_id END) AS orders,
    ROUND(
        COUNT(DISTINCT CASE WHEN event_name = 'purchase' THEN session_id END) * 100.0
        / NULLIF(COUNT(DISTINCT session_id), 0), 2
    ) AS conversion_rate_pct,
    ROUND(AVG(purchase_amount_usd), 2) AS avg_order_value_usd,
    ROUND(COALESCE(SUM(purchase_amount_usd), 0), 2) AS total_revenue_usd
FROM website_events
GROUP BY traffic_source, marketing_campaign
ORDER BY total_revenue_usd DESC;

-- Query 8: Product Category Funnel & Revenue Contribution
-- Concept: Evaluates product-level browsing-to-purchase efficiency.

SELECT
    product_category,
    COUNT(DISTINCT CASE WHEN event_name = 'view_item' THEN session_id END) AS view_sessions,
    COUNT(DISTINCT CASE WHEN event_name = 'add_to_cart' THEN session_id END) AS cart_sessions,
    COUNT(DISTINCT CASE WHEN event_name = 'purchase' THEN session_id END) AS purchase_sessions,
    ROUND(
        COUNT(DISTINCT CASE WHEN event_name = 'purchase' THEN session_id END) * 100.0
        / NULLIF(COUNT(DISTINCT CASE WHEN event_name = 'view_item' THEN session_id END), 0), 2
    ) AS view_to_purchase_pct,
    ROUND(COALESCE(SUM(purchase_amount_usd), 0), 2) AS total_revenue_usd
FROM website_events
WHERE product_category IS NOT NULL
GROUP BY product_category
ORDER BY total_revenue_usd DESC;

-- Query 9: Monthly Session, Order & Revenue Trend
-- Concept: Groups dates by Year-Month to reveal temporal patterns and spikes.

SELECT
    DATE_FORMAT(event_date, '%Y-%m') AS year_month_label,
    COUNT(DISTINCT session_id) AS monthly_sessions,
    COUNT(DISTINCT CASE WHEN event_name = 'purchase' THEN session_id END) AS monthly_orders,
    ROUND(
        COUNT(DISTINCT CASE WHEN event_name = 'purchase' THEN session_id END) * 100.0
        / NULLIF(COUNT(DISTINCT session_id), 0), 2
    ) AS conversion_rate_pct,
    ROUND(COALESCE(SUM(purchase_amount_usd), 0), 2) AS monthly_revenue_usd
FROM website_events
GROUP BY DATE_FORMAT(event_date, '%Y-%m')
ORDER BY year_month_label;