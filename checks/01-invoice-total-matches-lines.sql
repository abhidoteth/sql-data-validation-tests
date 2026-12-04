-- name: Every invoice total equals the sum of its lines
-- severity: error
-- why: the total a customer is charged must match what they bought, to the cent
SELECT i.InvoiceId, i.Total, ROUND(SUM(l.UnitPrice * l.Quantity), 2) AS LinesTotal
FROM Invoice i
JOIN InvoiceLine l ON l.InvoiceId = i.InvoiceId
GROUP BY i.InvoiceId, i.Total
HAVING ABS(i.Total - SUM(l.UnitPrice * l.Quantity)) > 0.005;
