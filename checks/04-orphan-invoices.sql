-- name: Every invoice belongs to a real customer
-- severity: error
-- why: revenue that can't be tied to a customer
SELECT i.InvoiceId, i.CustomerId
FROM Invoice i
LEFT JOIN Customer c ON c.CustomerId = i.CustomerId
WHERE c.CustomerId IS NULL;
