'use strict';
// Proves the checks actually catch problems: plant one defect per error check
// (data/planted-defects.sql) and expect EVERY error check to fire.
// A check that passes on broken data is worse than no check at all.
const test = require('node:test');
const assert = require('node:assert/strict');
const { openDb, loadChecks } = require('./lib');

const broken = openDb('planted-defects.sql');

for (const check of loadChecks().filter((c) => c.severity === 'error')) {
  test(`catches planted defect: ${check.name}`, () => {
    const rows = broken.prepare(check.sql).all();
    assert.ok(rows.length > 0, `${check.file} found nothing in data with a planted defect`);
  });
}
