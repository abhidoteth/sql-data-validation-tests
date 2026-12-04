-- name: Customer emails are unique (ignoring case) and look like emails
-- severity: error
-- why: duplicate accounts, and emails that can never receive an invoice
WITH dupes AS (
  SELECT LOWER(TRIM(Email)) AS email
  FROM Customer
  GROUP BY LOWER(TRIM(Email))
  HAVING COUNT(*) > 1
)
SELECT CustomerId, Email, 'duplicate' AS problem
FROM Customer WHERE LOWER(TRIM(Email)) IN (SELECT email FROM dupes)
UNION ALL
SELECT CustomerId, Email, 'bad format'
FROM Customer WHERE Email NOT LIKE '_%@_%._%' OR Email LIKE '% %';
