-- name: Invoice dates are real dates, not in the future, not before the store opened
-- severity: error
-- why: dates outside the business's life break every monthly report
SELECT InvoiceId, InvoiceDate
FROM Invoice
WHERE DATE(InvoiceDate) IS NULL
   OR DATE(InvoiceDate) > DATE('now')
   OR DATE(InvoiceDate) < DATE('2000-01-01');
