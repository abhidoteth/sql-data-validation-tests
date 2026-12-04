-- name: Customers with no phone number
-- severity: warn
-- baseline: 1
-- why: support can't call them back about a payment problem
SELECT CustomerId, FirstName, LastName, Country
FROM Customer
WHERE Phone IS NULL OR TRIM(Phone) = '';
