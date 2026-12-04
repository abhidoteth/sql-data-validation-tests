-- name: Names and emails have no leading or trailing spaces
-- severity: error
-- why: " Smith" and "Smith" don't match in searches, joins or de-duplication
SELECT CustomerId, FirstName, LastName, Email
FROM Customer
WHERE FirstName <> TRIM(FirstName) OR LastName <> TRIM(LastName) OR Email <> TRIM(Email);
