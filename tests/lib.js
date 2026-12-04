'use strict';
// Shared helpers: build a fresh in-memory copy of the database, and read the checks.
// Uses only Node's built-in SQLite (node:sqlite), so there is nothing to install.
const fs = require('node:fs');
const path = require('node:path');
const { DatabaseSync } = require('node:sqlite');

const ROOT = path.join(__dirname, '..');
const read = (...p) => fs.readFileSync(path.join(ROOT, ...p), 'utf8');

/** A fresh database every time, so no test can change what another test sees. */
function openDb(...extraSqlFiles) {
  const db = new DatabaseSync(':memory:');
  db.exec(read('data', 'chinook.sql'));
  for (const file of extraSqlFiles) db.exec(read('data', file));
  return db;
}

/** Reads checks/*.sql and the "-- key: value" header at the top of each one. */
function loadChecks() {
  return fs.readdirSync(path.join(ROOT, 'checks'))
    .filter((f) => f.endsWith('.sql'))
    .sort()
    .map((file) => {
      const sql = read('checks', file);
      const meta = {};
      for (const m of sql.matchAll(/^--\s*(\w+):\s*(.+)$/gm)) meta[m[1]] = m[2].trim();
      if (!meta.name || !['error', 'warn'].includes(meta.severity)) {
        throw new Error(`${file}: needs "-- name:" and "-- severity: error|warn" headers`);
      }
      if (meta.severity === 'warn' && meta.baseline === undefined) {
        throw new Error(`${file}: a warn check needs "-- baseline: <count>"`);
      }
      return { file, sql, ...meta, baseline: meta.baseline === undefined ? 0 : Number(meta.baseline) };
    });
}

function query(db, sqlOrFile) {
  const sql = sqlOrFile.endsWith('.sql') ? read('queries', sqlOrFile) : sqlOrFile;
  return db.prepare(sql).all();
}

/** Money is compared in cents, so 0.1 + 0.2 style float noise can't fail a test. */
const cents = (n) => Math.round(Number(n) * 100);

module.exports = { openDb, loadChecks, query, cents };
