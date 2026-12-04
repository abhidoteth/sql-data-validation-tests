-- Customers ranked by lifetime spend, with a running total.
-- Uses: JOIN, CTE, DENSE_RANK, running SUM OVER (ORDER BY ...).
WITH spend AS (
  SELECT c.CustomerId,
         c.FirstName || ' ' || c.LastName AS Customer,
         c.Country,
         SUM(i.Total) AS Spend
  FROM Customer c
  JOIN Invoice i ON i.CustomerId = c.CustomerId
  GROUP BY c.CustomerId
)
SELECT CustomerId,
       Customer,
       Country,
       ROUND(Spend, 2)                                                       AS Spend,
       DENSE_RANK() OVER (ORDER BY Spend DESC)                               AS SpendRank,
       ROUND(SUM(Spend) OVER (ORDER BY Spend DESC, CustomerId
                              ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS RunningTotal
FROM spend
ORDER BY SpendRank, CustomerId;
