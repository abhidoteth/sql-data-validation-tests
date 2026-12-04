-- name: No invoice without lines
-- severity: error
-- why: an invoice with nothing on it is a half-written order
SELECT i.InvoiceId, i.CustomerId, i.Total
FROM Invoice i
WHERE NOT EXISTS (SELECT 1 FROM InvoiceLine l WHERE l.InvoiceId = i.InvoiceId);
