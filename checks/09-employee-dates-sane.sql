-- name: Employees were at least 18 when hired, and their manager exists
-- severity: error
-- why: swapped or mistyped dates, and a broken reporting line
SELECT e.EmployeeId, e.BirthDate, e.HireDate, e.ReportsTo,
       CASE WHEN m.EmployeeId IS NULL AND e.ReportsTo IS NOT NULL THEN 'manager missing' ELSE 'hired under 18' END AS problem
FROM Employee e
LEFT JOIN Employee m ON m.EmployeeId = e.ReportsTo
WHERE (e.ReportsTo IS NOT NULL AND m.EmployeeId IS NULL)
   OR DATE(e.HireDate) < DATE(e.BirthDate, '+18 years');
