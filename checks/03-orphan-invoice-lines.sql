-- name: Every invoice line points to a real invoice and a real track
-- severity: error
-- why: broken links between tables (the kind a missing foreign key lets through)
SELECT l.InvoiceLineId, l.InvoiceId, l.TrackId
FROM InvoiceLine l
LEFT JOIN Invoice i ON i.InvoiceId = l.InvoiceId
LEFT JOIN Track t ON t.TrackId = l.TrackId
WHERE i.InvoiceId IS NULL OR t.TrackId IS NULL;
