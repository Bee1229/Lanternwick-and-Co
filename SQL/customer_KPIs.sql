-- Active Customer
SELECT d.year,
        d.month AS number,
        d.month_name AS month,
        COUNT(DISTINCT(c.customerid)) AS count_of_customers
FROM analytics.row_types r 
LEFT JOIN analytics.dim_customer c  
ON r.customer_key = c.customer_key
LEFT JOIN analytics.dim_date d 
ON r.date_key = d.date_key
WHERE row_type = 'Sale'
GROUP BY d.year, d.month, d.month_name
ORDER BY d.year, d.month;

--Revenue per Customer
SELECT d.year,
        d.month AS number,
        d.month_name AS month,
        ROUND(SUM(r.linetotal) / COUNT(DISTINCT(c.customerid)), 2) AS revenue_per_customer
FROM analytics.row_types r 
LEFT JOIN analytics.dim_customer c  
ON r.customer_key = c.customer_key
LEFT JOIN analytics.dim_date d 
ON r.date_key = d.date_key
WHERE row_type = 'Sale'
GROUP BY d.year, d.month, d.month_name
ORDER BY d.year, d.month;

--Repeat Customer Rate
WITH repeat_customers AS (
    SELECT c.customerid,
            c.customer_key, 
            COUNT(DISTINCT(r.invoice_key)) AS order_count
    FROM analytics.row_types r 
    LEFT JOIN analytics.dim_customer c
    ON r.customer_key = c.customer_key
    WHERE row_type = 'Sale'
    GROUP BY c.customerid,c.customer_key
)
SELECT d.year,
        d.quarter AS quarter,
        COUNT(*) AS customers,
        COUNT(*) FILTER (WHERE rc.order_count >= 2) AS repeat_customers,
        ROUND(100.0 * COUNT(*) FILTER (WHERE rc.order_count >= 2)
             / NULLIF(COUNT(*), 0), 2) AS repeat_customer_rate_pct
FROM analytics.row_types r 
LEFT JOIN repeat_customers rc
ON r.customer_key = rc.customer_key
LEFT JOIN analytics.dim_date d 
ON r.date_key = d.date_key
GROUP BY d.year, d.quarter
ORDER BY d.year, d.quarter;

--Top-Customer Revenue Share
WITH customer_revenue AS (
    SELECT c.customerid,
            c.customer_key,
            SUM(r.linetotal) AS total_revenue
    FROM analytics.row_types r 
    LEFT JOIN analytics.dim_customer c
    ON r.customer_key = c.customer_key
    WHERE row_type = 'Sale'
    GROUP BY c.customerid, c.customer_key
),
ranked_customers AS (
    SELECT customerid,
            customer_key,
            total_revenue,
            NTILE(10) OVER (ORDER BY total_revenue DESC) AS revenue_rank
    FROM customer_revenue
)
SELECT d.year,
        d.quarter AS quarter,
        SUM(CASE WHEN rc.revenue_rank = 1 THEN rc.total_revenue ELSE 0 END) AS top_10_percent_revenue,
        SUM(rc.total_revenue) AS total_revenue,
        ROUND(100.0 * SUM(CASE WHEN rc.revenue_rank = 1 THEN rc.total_revenue ELSE 0 END)
             / NULLIF(SUM(rc.total_revenue), 0), 2) AS top_10_percent_revenue_share_pct
FROM analytics.row_types r
LEFT JOIN ranked_customers rc  
ON r.customer_key = rc.customer_key
LEFT JOIN analytics.dim_date d
ON r.date_key = d.date_key
GROUP BY d.year, d.quarter
ORDER BY d.year, d.quarter;
