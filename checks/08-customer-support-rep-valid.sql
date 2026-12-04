-- name: Every customer's support rep is a real employee
-- severity: error
-- why: customers assigned to nobody get no support
SELECT c.CustomerId, c.SupportRepId
FROM Customer c
LEFT JOIN Employee e ON e.EmployeeId = c.SupportRepId
WHERE c.SupportRepId IS NOT NULL AND e.EmployeeId IS NULL;
