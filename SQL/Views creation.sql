--View for Row Types (customer return, damaged, non-product charge, lost, others and sale)
CREATE VIEW analytics.row_types AS 
  SELECT f.*, s.stockcode, c.customerid, i.invoiceno,
    CASE
      WHEN s.stockcode IN ('POST','DOT','M','C2','D','S','BANK CHARGES','AMAZONFEE','CRUK','B','PADS')
        OR s.stockcode LIKE 'gift_%'
        THEN 'Non-product charge'
      WHEN i.invoiceno::text LIKE 'C%'
        THEN 'Customer return'
      WHEN f.unitprice = 0 AND c.customerid = 'None' 
        AND f.description::text ~* 'damag|wet|smash|crush|broken|mould|mold|unsale|destroy|thrown|missing|defect'
        THEN 'Damaged/written off'
      WHEN f.unitprice = 0 AND c.customerid = 'None'
        AND f.description::TEXT ~* 'missing|lost|found|check|mix|wrong|count|[?]'
        THEN 'Lost/unexplained'
      WHEN f.unitprice = 0 AND c.customerid = 'None'
        THEN 'Other stock adjustment'
      WHEN f.unitprice > 0
        THEN 'Sale'
      ELSE 'Review'
    END AS row_type
  FROM analytics.fact_lanternwick_and_co f
  LEFT JOIN analytics.dim_invoice  i ON f.invoice_key  = i.invoice_key
  LEFT JOIN analytics.dim_stock    s ON f.stock_key    = s.stock_key
  LEFT JOIN analytics.dim_customer c ON f.customer_key = c.customer_key;

#Customer Deciles View
CREATE VIEW analytics.vw_customer_deciles AS
WITH customer_revenue AS (
  SELECT r.customer_key,
         c.customerid,
         SUM(r.linetotal) AS revenue
  FROM analytics.row_types r
  LEFT JOIN analytics.dim_customer c ON r.customer_key = c.customer_key
  WHERE r.row_type = 'Sale'
    AND c.customerid IS NOT NULL
  GROUP BY r.customer_key, c.customerid
)
SELECT customer_key,
       customerid,
       revenue,
       NTILE(10) OVER (ORDER BY revenue DESC) AS decile
FROM customer_revenue;