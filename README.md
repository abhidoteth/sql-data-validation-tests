# sql-data-validation-tests

[![Data checks](https://github.com/abhidoteth/sql-data-validation-tests/actions/workflows/data-checks.yml/badge.svg)](https://github.com/abhidoteth/sql-data-validation-tests/actions/workflows/data-checks.yml)

Data-quality checks and reporting queries in plain SQL, run as automated tests on [Chinook](https://github.com/lerocha/chinook-database), a public sample database of a digital music store (customers, invoices, tracks, employees). Every check is a `.sql` file that returns the bad rows. If a must-pass check returns any, its test fails. GitHub Actions runs everything on every push and pull request, and once a week.

**What it shows**

- Data-quality checks written as SQL that returns the bad rows: reconciliation, referential integrity, ranges, formats, duplicates
- Proof that each check works: every must-pass check is run against a planted defect and must fire
- Reporting queries with CTEs and window functions (`RANK`, `DENSE_RANK`, `LAG`, `ROW_NUMBER`), tested so the numbers reconcile
- Warning checks with a baseline, so a known backlog doesn't block the build but new bad data does

**Stack:** SQL (SQLite), Node 22.13+ built-in `node:sqlite` and `node:test`, 0 npm packages, GitHub Actions

| | |
|---|---|
| **Data checks** | 14: 11 must-pass rules + 3 warnings with a baseline. Plus 1 test for the output of check 20 |
| **Planted-defect tests** | 11: every must-pass check is proven to catch a planted defect |
| **Report tests** | 5: reporting queries must reconcile with the raw tables |
| **Real issues found** | 3 in the public data set (below) |
| **Setup** | none: Node's built-in SQLite, 0 npm packages |

## Run it

```bash
git clone https://github.com/abhidoteth/sql-data-validation-tests.git
cd sql-data-validation-tests
npm test                  # all 31 tests
npm run report            # Markdown table of every check and its row count
npm run report:planted    # the same, on data with planted defects
```

Needs Node 22.13 or newer. Each test run builds a fresh in-memory copy of the database from `data/chinook.sql`, so tests never change each other's data.

Sample output of `npm run report` (shortened):

```text
| Check | Severity | Rows found | Result |
|---|---|---|---|
| Every invoice total equals the sum of its lines | error | 0 | pass |
| Every invoice belongs to a real customer | error | 0 | pass |
| Same title listed twice on one album | warn | 6 | review (baseline 6) |
| Artists with no albums | warn | 71 | review (baseline 71) |
```

`npm test` ends with `tests 31, pass 31, fail 0`.

## Why I chose this

- **Each check returns the bad rows, not just a count.** A failure shows exactly which rows to fix.
- **Planted defects.** A check that never fails proves nothing, so every must-pass check has to catch one.
- **Warnings with a baseline.** Old known issues don't block every build, but new bad data does.
- **Node's built-in SQLite.** There's nothing to install, and every test gets a fresh copy of the database.

## The checks

Each file in `checks/` starts with a small header and returns the rows that break the rule.

```sql
-- name: Every invoice total equals the sum of its lines
-- severity: error
-- why: the total a customer is charged must match what they bought, to the cent
SELECT i.InvoiceId, i.Total, ROUND(SUM(l.UnitPrice * l.Quantity), 2) AS LinesTotal
FROM Invoice i
JOIN InvoiceLine l ON l.InvoiceId = i.InvoiceId
GROUP BY i.InvoiceId, i.Total
HAVING ABS(i.Total - SUM(l.UnitPrice * l.Quantity)) > 0.005;
```

| # | Check | Type of check |
|---|---|---|
| 01 | Invoice total = sum of its lines | reconciliation |
| 02 | No invoice without lines | completeness |
| 03 | Every invoice line points to a real invoice and track | referential integrity |
| 04 | Every invoice belongs to a real customer | referential integrity |
| 05 | Charged price = catalog price, quantity > 0 | business rule |
| 06 | Track price, length and size are positive | range |
| 07 | Customer emails unique (ignoring case) and well-formed | uniqueness, format |
| 08 | Every customer's support rep exists | referential integrity |
| 09 | Employees hired at 18+, manager exists | date logic, self-join |
| 10 | Invoice dates are real, not in the future | date range |
| 11 | No leading or trailing spaces in names and emails | format |
| 20 | Same title twice on one album | duplicates (warn) |
| 21 | Artists with no albums | orphans (warn) |
| 22 | Customers with no phone number | completeness (warn) |

**error** checks must return 0 rows. **warn** checks are known issues a person should review: they carry a `-- baseline:` count, and the test fails only if the count goes above it. New bad data gets caught, and the existing backlog doesn't block every build.

## Real issues found in the data

| Check | Rows | What it is |
|---|---|---|
| 20 Same title twice on one album | 6 | e.g. "Imagine" twice on one compilation, "Branch Closing" twice in *The Office, Season 3*. Two pairs have the same length to the second ("Company Man", "Not In Portland"), so they look like duplicate imports. The other four differ by 8 to 63 seconds, so they may be second versions that need their own name ("(Live)", "(Part 2)"). Needs a human decision, so it's a warning |
| 21 Artists with no albums | 71 | Catalog entries that can never be sold |
| 22 Customers with no phone | 1 | Support can't call this customer back |

## Proving the checks work

A check that passes on broken data is worse than no check. `data/planted-defects.sql` plants one defect for every must-pass check: a total off by $1.00, an invoice line for a track that doesn't exist, a duplicate account with an upper-case email, an employee "hired" at 10, an invoice dated 2099 and so on. `tests/planted-defects.test.js` loads it and expects **every** must-pass check to fire. Add a new check without a planted defect and that test tells you.

## Reporting queries

`queries/` holds the kind of SQL that backs a dashboard. `tests/reports.test.js` checks that the numbers agree with each other, because a JOIN that drops or doubles rows still returns a nice-looking table.

| Query | SQL used | What the test checks |
|---|---|---|
| revenue-by-country | CTE, `RANK()`, `SUM() OVER ()` | adds up to total revenue, every invoice counted once, shares = 100% |
| top-customers | `DENSE_RANK()`, running `SUM() OVER (ORDER BY ... ROWS ...)` | one row per customer, running total ends at total revenue |
| monthly-revenue | `strftime`, `LAG()` | no missing months, change = this month - last month |
| genre-sales | 3-table JOIN, `ROW_NUMBER() OVER (PARTITION BY ...)` | the "top track" really is the best seller in each genre |

Money is compared in whole cents, so floating-point noise can't fail or pass a test by accident.

## Layout

```text
checks/     one data-quality rule per file (header + SQL that returns bad rows)
queries/    reporting queries
data/       chinook.sql (the sample database) and planted-defects.sql
tests/      lib.js (fresh DB, header parser), checks, planted-defects and reports tests
scripts/    report.js: Markdown summary that CI adds to each run
```

The Chinook database is by Luis Rocha, MIT License.

I'm Abhi Mishra, a QA automation engineer open to remote roles. More of my work: [abhii.pages.dev](https://abhii.pages.dev)
