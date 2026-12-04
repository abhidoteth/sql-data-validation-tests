'use strict';
// The reporting queries in queries/ must agree with each other and with the raw tables.
// If a JOIN drops or doubles rows, the totals stop adding up and these tests fail.
const test = require('node:test');
const assert = require('node:assert/strict');
const { openDb, query, cents } = require('./lib');

const db = openDb();
const invoiceTotal = cents(query(db, 'SELECT SUM(Total) AS t FROM Invoice')[0].t);
const lineTotal = cents(query(db, 'SELECT SUM(UnitPrice * Quantity) AS t FROM InvoiceLine')[0].t);
const sum = (rows, col) => rows.reduce((acc, r) => acc + cents(r[col]), 0);

test('invoice totals and invoice lines add up to the same revenue', () => {
  assert.equal(invoiceTotal, lineTotal);
});

test('revenue by country: adds up to total revenue, ranks follow revenue, shares make 100%', () => {
  const rows = query(db, 'revenue-by-country.sql');
  assert.equal(sum(rows, 'Revenue'), invoiceTotal);
  const invoices = rows.reduce((a, r) => a + r.Invoices, 0);
  assert.equal(invoices, query(db, 'SELECT COUNT(*) AS n FROM Invoice')[0].n, 'every invoice counted once');
  for (let i = 1; i < rows.length; i++) {
    assert.ok(rows[i].Revenue <= rows[i - 1].Revenue, `${rows[i].Country} ranked below a smaller country`);
    assert.ok(rows[i].RevenueRank >= rows[i - 1].RevenueRank);
  }
  assert.ok(Math.abs(rows.reduce((a, r) => a + r.SharePct, 0) - 100) < 0.1, 'shares add up to 100%');
});

test('top customers: every customer once, running total ends at total revenue', () => {
  const rows = query(db, 'top-customers.sql');
  const customers = query(db, 'SELECT COUNT(DISTINCT CustomerId) AS n FROM Invoice')[0].n;
  assert.equal(rows.length, customers, 'one row per paying customer');
  assert.equal(new Set(rows.map((r) => r.CustomerId)).size, rows.length, 'no customer twice');
  assert.equal(rows[0].SpendRank, 1);
  assert.equal(cents(rows.at(-1).RunningTotal), invoiceTotal);
  for (let i = 1; i < rows.length; i++) assert.ok(rows[i].Spend <= rows[i - 1].Spend);
});

test('monthly revenue: months add up, no gaps, change = this month - last month', () => {
  const rows = query(db, 'monthly-revenue.sql');
  assert.equal(sum(rows, 'Revenue'), invoiceTotal);
  assert.equal(rows[0].ChangeFromPrevious, null, 'first month has nothing to compare with');
  for (let i = 1; i < rows.length; i++) {
    const [y0, m0] = rows[i - 1].Month.split('-').map(Number);
    const [y1, m1] = rows[i].Month.split('-').map(Number);
    assert.equal(y1 * 12 + m1 - (y0 * 12 + m0), 1, `gap between ${rows[i - 1].Month} and ${rows[i].Month}`);
    assert.equal(cents(rows[i].ChangeFromPrevious), cents(rows[i].Revenue) - cents(rows[i - 1].Revenue));
  }
});

test('genre sales: one top track per genre, and it really is the best seller', () => {
  const rows = query(db, 'genre-sales.sql');
  assert.equal(new Set(rows.map((r) => r.Genre)).size, rows.length, 'one row per genre');
  const best = query(db, `
    SELECT g.Name AS Genre, MAX(s.Sold) AS Sold FROM (
      SELECT t.GenreId, t.TrackId, SUM(l.Quantity) AS Sold
      FROM InvoiceLine l JOIN Track t ON t.TrackId = l.TrackId GROUP BY t.TrackId
    ) s JOIN Genre g ON g.GenreId = s.GenreId GROUP BY g.GenreId`);
  for (const b of best) {
    assert.equal(rows.find((r) => r.Genre === b.Genre).TopTrackSold, b.Sold, `top track in ${b.Genre}`);
  }
});
