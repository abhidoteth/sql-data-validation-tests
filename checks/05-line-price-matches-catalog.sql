-- name: Invoice line price equals the track's catalog price, quantity is positive
-- severity: error
-- why: a customer charged a different price than the catalog, or a zero/negative quantity
SELECT l.InvoiceLineId, l.TrackId, l.UnitPrice AS ChargedPrice, t.UnitPrice AS CatalogPrice, l.Quantity
FROM InvoiceLine l
JOIN Track t ON t.TrackId = l.TrackId
WHERE l.UnitPrice <> t.UnitPrice OR l.Quantity <= 0;
