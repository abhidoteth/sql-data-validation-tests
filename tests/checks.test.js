'use strict';
// Runs every data-quality check in checks/ against the real data.
//   error: must return 0 rows.
//   warn:  known issues that a human should review. The test fails only if the
//          count goes ABOVE the recorded baseline, so new bad data is caught
//          while the existing backlog does not block every build.
const test = require('node:test');
const assert = require('node:assert/strict');
const { openDb, loadChecks } = require('./lib');

const db = openDb();

for (const check of loadChecks()) {
  test(`[${check.severity}] ${check.name}`, (t) => {
    const rows = db.prepare(check.sql).all();
    const sample = JSON.stringify(rows.slice(0, 5), null, 1);

    if (check.severity === 'error') {
      assert.equal(rows.length, 0, `${check.file}: ${rows.length} bad row(s). First ones:\n${sample}`);
      return;
    }
    t.diagnostic(`${rows.length} row(s) to review (baseline ${check.baseline})`);
    assert.ok(rows.length <= check.baseline,
      `${check.file}: ${rows.length} rows, more than the baseline of ${check.baseline}. First ones:\n${sample}`);
  });
}

// A check helps only if its rows show where to look. This column once said "3, 3",
// because || binds tighter than / and the whole text was divided by 1000.
test('the duplicate-titles check shows the track ids and lengths', () => {
  const check = loadChecks().find((c) => c.file === '20-duplicate-track-titles.sql');
  const imagine = db.prepare(check.sql).all().find((row) => row.Name === 'Imagine');
  assert.match(imagine.Tracks, /3262 \(192s\)/);
  assert.match(imagine.Tracks, /3267 \(219s\)/);
});
