-- Revenue per billing country, ranked, with each country's share of the total.
-- Uses: CTE, GROUP BY, window functions (RANK, SUM OVER).
WITH country_revenue AS (
  SELECT BillingCountry AS Country,
         COUNT(*)        AS Invoices,
         SUM(Total)      AS Revenue
  FROM Invoice
  GROUP BY BillingCountry
)
SELECT Country,
       Invoices,
       ROUND(Revenue, 2)                                        AS Revenue,
       RANK() OVER (ORDER BY Revenue DESC)                      AS RevenueRank,
       ROUND(100.0 * Revenue / SUM(Revenue) OVER (), 2)         AS SharePct
FROM country_revenue
ORDER BY RevenueRank, Country;
