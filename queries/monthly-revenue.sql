-- Revenue per month and the change from the month before.
-- Uses: strftime, CTE, LAG.
WITH monthly AS (
  SELECT strftime('%Y-%m', InvoiceDate) AS Month,
         SUM(Total)                     AS Revenue
  FROM Invoice
  GROUP BY Month
)
SELECT Month,
       ROUND(Revenue, 2)                                   AS Revenue,
       ROUND(Revenue - LAG(Revenue) OVER (ORDER BY Month), 2) AS ChangeFromPrevious
FROM monthly
ORDER BY Month;
