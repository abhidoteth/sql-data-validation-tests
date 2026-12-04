'use strict';
// Prints a Markdown table of every check and its result. CI adds it to the run summary.
// Usage: node scripts/report.js            (clean data)
//        node scripts/report.js --planted  (with the planted defects)
const { openDb, loadChecks } = require('../tests/lib');

const planted = process.argv.includes('--planted');
const db = planted ? openDb('planted-defects.sql') : openDb();

const lines = [
  `### Data checks${planted ? ' (with planted defects)' : ''}`,
  '',
  '| Check | Severity | Rows found | Result |',
  '|---|---|---|---|',
];
for (const c of loadChecks()) {
  const n = db.prepare(c.sql).all().length;
  let result;
  if (c.severity === 'error') result = n === 0 ? 'pass' : 'FAIL';
  else result = n <= c.baseline ? `review (baseline ${c.baseline})` : `FAIL (baseline ${c.baseline})`;
  lines.push(`| ${c.name} | ${c.severity} | ${n} | ${result} |`);
}
console.log(lines.join('\n'));
