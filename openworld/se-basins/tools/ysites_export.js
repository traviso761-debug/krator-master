#!/usr/bin/env node
/* openworld/se-basins/tools/ysites_export.js: the planned Yuni sites in the SE basins (kits/yuni extra 59s, YSITES; openworld/
   PLAN-YUNI-SITES.md 5.1 to 5.4) as records for Godot (step S7): godot/se_basins/ysites.json. Every piece {id, key, v, x, y, z, ry,
   role, kind, w, d, h, group}, the ways and the yards, in site metres as YSITES gives them; YSROOMS' rooms by key for the pieces
   that have them. The records are YSITES' own: this decides nothing.
     node openworld/se-basins/tools/ysites_export.js */
'use strict';
const fs = require('fs'), path = require('path');
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
const Y = require(path.join(ROOT, 'kits', 'yuni', 'extra', '59s-yu-sites-record.js'));
const R = require(path.join(ROOT, 'kits', 'yuni', 'extra', '59u-yu-sites-rooms.js'));
const SITES = { 'spindle-fan': 'spindleFan', 'darling': 'darling', 'ostrukh': 'ostrukh', 'pit-head': 'pitHead' };
const out = { source: 'kits/yuni/extra/59s-yu-sites-record.js (YSITES)', sites: {}, rooms: {} };
for (const id in SITES) {
  const S = Y[SITES[id]]();
  const bad = Y.check(S);
  if (bad.length) { console.error(id + ': YSITES.check fails: ' + bad.join(' | ')); process.exit(1); }
  out.sites[id] = S;
  S.pieces.forEach(p => { if (R.BLOCKS[p.key] && !out.rooms[p.key]) out.rooms[p.key] = { cells: R.cells(p.key), doors: R.doors(p.key), links: R.links(p.key) }; });
}
const f = path.join(ROOT, 'godot', 'se_basins', 'ysites.json');
fs.writeFileSync(f, JSON.stringify(out) + '\n');
for (const id in out.sites) {
  const S = out.sites[id], keys = {};
  S.pieces.forEach(p => { keys[p.key] = (keys[p.key] || 0) + 1; });
  console.log(id, S.pieces.length, 'pieces', (S.ways || []).length, 'ways', 'pin', JSON.stringify(S.pin), 'keys', Object.keys(keys).length);
}
console.log('wrote', path.relative(ROOT, f), fs.statSync(f).size, 'bytes');
