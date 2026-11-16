--Top 20 Products by Revenue
SELECT
    d.month AS number,
    d.month_name AS Month,
    description AS ProductDescription, 
    SUM(r.linetotal) AS TotalRevenue
FROM analytics.row_types r
LEFT JOIN analytics.dim_date d
ON r.date_key = d.date_key
WHERE r.row_type = 'Sale'
GROUP BY d.month, d.month_name, description
ORDER BY d.month, TotalRevenue DESC
LIMIT 20;

--Seasonality Index
SELECT
    d.month AS number,
    d.month_name AS Month,
    description AS ProductDescription, 
    ROUND(SUM(r.linetotal) / NULLIF(AVG(r.linetotal), 0), 2) AS SeasonalityIndex
FROM analytics.row_types r
LEFT JOIN analytics.dim_date d
ON r.date_key = d.date_key
WHERE r.row_type = 'Sale'
GROUP BY d.month, d.month_name, description
ORDER BY d.month, SeasonalityIndex DESC;


--Return Rate (by value)
SELECT
    d.month AS number,
    d.month_name AS Month,
    description AS ProductDescription,
    ROUND(SUM(CASE WHEN r.row_type = 'Customer return' THEN r.linetotal ELSE 0 END) 
    / NULLIF(SUM(CASE WHEN r.row_type = 'Sale' THEN r.linetotal ELSE 0 END), 0), 2) AS ReturnRate
FROM analytics.row_types r
LEFT JOIN analytics.dim_date d
ON r.date_key = d.date_key
WHERE r.row_type IN ('Sale', 'Customer return')
GROUP BY  d.month, d.month_name, description
ORDER BY d.month, ReturnRate ASC;