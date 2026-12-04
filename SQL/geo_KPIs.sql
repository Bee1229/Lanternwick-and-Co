--Revenue by Country
SELECT
    d.year AS Year,
    d.month AS number,
    d.month_name AS Month,
    c.country AS Country,
    SUM(r.linetotal) AS TotalRevenue
FROM analytics.row_types r
LEFT JOIN analytics.dim_date d
ON r.date_key = d.date_key
LEFT JOIN analytics.dim_country c
ON r.country_key = c.country_key
WHERE r.row_type = 'Sale'
GROUP BY d.year, d.month, d.month_name, c.country
ORDER BY d.year, d.month, TotalRevenue DESC;

--Non-UK Revenue Share
SELECT d.year,
       d.quarter,
       SUM(r.linetotal) AS total_revenue,
       SUM(r.linetotal) FILTER (WHERE co.country <> 'United Kingdom') AS non_uk_revenue,
       ROUND(100.0 * SUM(r.linetotal) FILTER (WHERE co.country <> 'United Kingdom')
             / NULLIF(SUM(r.linetotal), 0), 2) AS non_uk_revenue_share_pct
FROM analytics.row_types r
LEFT JOIN analytics.dim_country co ON r.country_key = co.country_key
LEFT JOIN analytics.dim_date d     ON r.date_key = d.date_key
WHERE r.row_type = 'Sale'
GROUP BY d.year, d.quarter
ORDER BY d.year, d.quarter;


