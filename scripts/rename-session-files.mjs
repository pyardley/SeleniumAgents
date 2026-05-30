#!/usr/bin/env node
/**
 * Renames unlabelled page-*.yml and console-*.log files written by the
 * @playwright/mcp server into the demo output directory, adding the area
 * and scenario number so they are traceable back to the scenario that
 * produced them.
 *
 * Usage:
 *   node scripts/rename-session-files.mjs <area> <scenario-num> [demo-dir]
 *
 * Example:
 *   node scripts/rename-session-files.mjs login 2 demo
 *
 * Renames:  page-2026-05-30T13-35-20-482Z.yml
 * To:       page-login-S2-2026-05-30T13-35-20-482Z.yml
 *
 * Only files whose names start with "page-<date>" or "console-<date>" are
 * touched — already-labelled files are left unchanged.
 *
 * Call this at the end of each scenario (before starting the next one) so
 * that the only bare-timestamp files present are the ones the current
 * scenario produced.
 */

import { readdirSync, renameSync } from 'fs';
import { join, resolve } from 'path';

const [area, scenarioNum, demoDir = 'demo'] = process.argv.slice(2);

if (!area || !scenarioNum) {
  console.error('Usage: node scripts/rename-session-files.mjs <area> <scenario-num> [demo-dir]');
  process.exit(1);
}

const label = `${area}-S${scenarioNum}`;
const dir = resolve(demoDir);

// Match bare MCP-generated filenames — prefix followed immediately by a date.
// Files already labelled (e.g. page-login-S1-...) will not match.
const BARE_PAGE    = /^page-\d{4}-\d{2}-\d{2}T/;
const BARE_CONSOLE = /^console-\d{4}-\d{2}-\d{2}T/;

let renamed = 0;
for (const file of readdirSync(dir)) {
  let prefix = null;
  if (BARE_PAGE.test(file))    prefix = 'page';
  if (BARE_CONSOLE.test(file)) prefix = 'console';
  if (!prefix) continue;

  const timestamp = file.slice(prefix.length + 1); // strip "page-" or "console-"
  const newName = `${prefix}-${label}-${timestamp}`;
  renameSync(join(dir, file), join(dir, newName));
  console.log(`  ${file} → ${newName}`);
  renamed++;
}

console.log(`Renamed ${renamed} session file(s) for ${label}.`);
