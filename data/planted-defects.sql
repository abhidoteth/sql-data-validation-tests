-- Planted defects: one for every "error" check in checks/.
-- tests/planted-defects.test.js loads the clean data, applies this file and expects
-- EVERY error check to find at least one bad row. A check that stays silent here is a
-- check that would also stay silent in production, so the test fails.
-- Foreign keys are switched off so the broken links can be written at all,
-- the way they get in through bulk imports and manual fixes.
PRAGMA foreign_keys = OFF;

-- 01 invoice total no longer matches its lines
UPDATE Invoice SET Total = Total + 1.00 WHERE InvoiceId = 1;

-- 02 an invoice with no lines
INSERT INTO Invoice (InvoiceId, CustomerId, InvoiceDate, Total) VALUES (9001, 1, '2024-05-01 00:00:00', 0.99);

-- 03 an invoice line pointing to a track that does not exist
INSERT INTO InvoiceLine (InvoiceLineId, InvoiceId, TrackId, UnitPrice, Quantity) VALUES (90001, 2, 999999, 0.99, 1);

-- 04 an invoice for a customer who does not exist
INSERT INTO Invoice (InvoiceId, CustomerId, InvoiceDate, Total) VALUES (9002, 99999, '2024-05-02 00:00:00', 0.99);
INSERT INTO InvoiceLine (InvoiceLineId, InvoiceId, TrackId, UnitPrice, Quantity) VALUES (90002, 9002, 1, 0.99, 1);

-- 05 a line charged below the catalog price
UPDATE InvoiceLine SET UnitPrice = 0.49 WHERE InvoiceLineId = 10;

-- 06 a track with zero length
UPDATE Track SET Milliseconds = 0 WHERE TrackId = 5;

-- 07 a duplicate account (same email, different case) and an email with no domain
INSERT INTO Customer (CustomerId, FirstName, LastName, Email)
  SELECT 9001, 'Dup', 'Account', UPPER(Email) FROM Customer WHERE CustomerId = 1;
INSERT INTO Customer (CustomerId, FirstName, LastName, Email) VALUES (9002, 'No', 'Domain', 'no.domain@');

-- 08 a customer assigned to a support rep who does not exist
UPDATE Customer SET SupportRepId = 999 WHERE CustomerId = 2;

-- 09 an employee "hired" at 10 years old
UPDATE Employee SET HireDate = DATE(BirthDate, '+10 years') WHERE EmployeeId = 1;

-- 10 an invoice dated in the future
UPDATE Invoice SET InvoiceDate = '2099-01-01 00:00:00' WHERE InvoiceId = 3;

-- 11 a last name with a leading space
UPDATE Customer SET LastName = ' ' || LastName WHERE CustomerId = 3;
