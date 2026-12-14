#!/usr/bin/env node
/* kits/yuni/tests/test-glasseater-draw.js: headless draw check for the Glass-Eaters (59i-59k on 59f-59h; PLAN-GLASS-EATERS.md G2)
   on a recording frame F, as test-frontier-draw.js: N variants per house def (default 64) solid and hollow, and every fixed piece:
   zero throws, on its lot, under its cap, F.ixItem set on a house, only families the page knows, a door leaf at every planned
   door, and nothing in the 'dark' family (no void openings, the owner's rule).
     node kits/yuni/tests/test-glasseater-draw.js [N] */
'use strict';
const path = require('path'), fs = require('fs');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.YFMOD = require(path.join(__dirname, '..', 'src', '59f-yu-frontier-record.js'));
/* the engine's palette and families, read from the fork the sheet draws through */
const pal = fs.readFileSync(path.join(ROOT, 'settlements', 'yuni', 'src', '05-palette.js'), 'utf8');
(0, eval)(pal + ';global.PAL=PAL;global.FAMMAT=FAMMAT;');
(0, eval)(fs.readFileSync(path.join(__dirname, '..', 'src', '06-yf-families.js'), 'utf8'));
const defs = {};
global.ASSET = d => { defs[d.key] = d; };
(0, eval)(fs.readFileSync(path.join(__dirname, '..', 'src', '59g-yu-frontier-parts.js'), 'utf8') + ';global.YFMOD_DRAW=YFMOD_DRAW;');
(0, eval)(fs.readFileSync(path.join(__dirname, '..', 'src', '59h-yu-frontier-houses.js'), 'utf8'));
global.GEMOD = require(path.join(__dirname, '..', 'src', '59i-yu-glasseater-record.js'));
(0, eval)(fs.readFileSync(path.join(__dirname, '..', 'src', '59j-yu-glasseater-parts.js'), 'utf8'));
(0, eval)(fs.readFileSync(path.join(__dirname, '..', 'src', '59k-yu-glasseater-houses.js'), 'utf8'));

const N = +process.argv[2] || 64, TOL = .25;
const CAPS = GEMOD.CAP;
function makeF(v, hollow) {
  let tris = 0, maxX = -1e9, minX = 1e9, maxZ = -1e9, minZ = 1e9, doors = 0, wins = 0;
  const fams = new Set(), nan = [];
  const bound = (x, z, hw, hd) => { if (![x, z, hw, hd].every(Number.isFinite)) nan.push([x, z]); minX = Math.min(minX, x - hw); maxX = Math.max(maxX, x + hw); minZ = Math.min(minZ, z - hd); maxZ = Math.max(maxZ, z + hd); };
  const pts = ps => ps.forEach(p => bound(p[0], p[2], 0, 0));
  const fam = f => { if (f) fams.add(f); };
  const F = {
    variant: v, hollow, ixItem: null,
    box(x, y, z, w, h, d, r, c, f) { tris += 12; const C = Math.abs(Math.cos(r || 0)), S = Math.abs(Math.sin(r || 0)); bound(x, z, w / 2 * C + d / 2 * S, w / 2 * S + d / 2 * C); fam(f); },
    fr8(x, y, z, w, h, d, r, c, f) { tris += 12; bound(x, z, w / 2, d / 2); fam(f); },
    fr5(x, y, z, w, h, d, r, c, f) { tris += 12; bound(x, z, w / 2, d / 2); fam(f); },
    /* a cylinder laid on its side ([0, 0, pi/2]: a wheel on an axle along x) is h wide in x */
    cyl(x, y, z, r0, h, r, c, f) { tris += 32; const side = Array.isArray(r) && Math.abs(Math.abs(r[2] || 0) - Math.PI / 2) < 1e-6; bound(x, z, side ? h : r0, r0); fam(f); },
    cone(x, y, z, r0, h, r, c, f) { tris += 16; bound(x, z, r0, r0); fam(f); },
    quad(f, a, b, c, d) { tris += 2; pts([a, b, c, d]); fam(f); },
    tri(f, a, b, c) { tris += 1; pts([a, b, c]); fam(f); },
    lathe(f, x, z, prof, c, o) { const seg = (o && o.seg) || 8; tris += seg * 2 * (prof.length - 1) + seg; bound(x, z, Math.max(...prof.map(p => p[0])), Math.max(...prof.map(p => p[0]))); fam(f); },
    beam(ax, ay, az, bx, by, bz, w, d, c, f) { tris += 12; bound(ax, az, 0, 0); bound(bx, bz, 0, 0); fam(f); },
    rod(ax, ay, az, bx, by, bz, r, c, f) { tris += 12; bound(ax, az, 0, 0); bound(bx, bz, 0, 0); fam(f); },
    archband(f, x, y, z, ry, w) { tris += 24; bound(x, z, w / 2, .3); fam(f); },
    door(x, z, nx, nz, w) { tris += 16; doors++; bound(x, z, w / 2, .2); },
    window(x, y, z, nx, nz, w) { tris += 14; wins++; bound(x, z, w / 2, .2); },
    toron(x, y, z) { tris += 8; bound(x, z, .1, .5); },
    stats: () => ({ tris, minX, maxX, minZ, maxZ, doors, wins, fams, nan })
  };
  return F;
}

for (const wealth of ['poor', 'middle', 'rich']) {
  const key = 'yu_ge_' + wealth, D = defs[key];
  T.ok(key + ' is registered', !!D && D.family === 'glass-eaters');
  const errs = [], off = [], heavy = [], unknown = new Set(), nan = [], fewDoors = [], dark = [];
  let noIx = 0, tmax = 0;
  for (let v = 0; v < N; v++) {
    for (const hollow of [false, true]) {
      const F = makeF(v, hollow);
      try { D.build(F); } catch (e) { errs.push(v + (hollow ? 'H' : 'S') + ': ' + e.stack.split('\n').slice(0, 2).join(' ')); continue; }
      const s = F.stats();
      tmax = Math.max(tmax, s.tris);
      const ov = Math.max(s.maxX - D.w / 2, -D.w / 2 - s.minX, s.maxZ - D.d / 2, -D.d / 2 - s.minZ);
      if (ov > TOL) off.push(v + (hollow ? 'H' : 'S') + ': ' + ov.toFixed(2) + ' m');
      if (s.tris > CAPS[wealth]) heavy.push(v + ': ' + s.tris);
      if (!F.ixItem) noIx++;
      for (const f of s.fams) if (!global.FAMMAT[f]) unknown.add(f);
      if (s.fams.has('dark')) dark.push(v + (hollow ? 'H' : 'S'));
      if (s.nan.length) nan.push(v);
      const want = F.ixItem ? F.ixItem.bodies.reduce((a, b) => a + b.doors.filter(d => !d.link).length, 0) + (hollow ? F.ixItem.links.length : 0) : 0;
      if (s.doors < want) fewDoors.push(v + ': ' + s.doors + '/' + want);
    }
  }
  T.ok(key + ': draws solid and hollow without error (' + N + ' variants)', errs.length === 0, errs.slice(0, 3).join(' | '));
  T.ok(key + ': stays on its ' + D.w + ' x ' + D.d + ' m lot (within ' + TOL + ' m)', off.length === 0, off.slice(0, 4).join('; '));
  T.ok(key + ': under its triangle cap (' + CAPS[wealth] + ', max ' + tmax + ')', heavy.length === 0, heavy.slice(0, 4).join('; '));
  T.ok(key + ': sets F.ixItem on every draw', noIx === 0, noIx + ' missing');
  T.ok(key + ': draws only in families the page knows', unknown.size === 0, [...unknown].join(', '));
  T.ok(key + ': nothing drawn as a dark void', dark.length === 0, dark.slice(0, 6).join(', '));
  T.ok(key + ': no NaN position', nan.length === 0, nan.slice(0, 4).join(','));
  T.ok(key + ': a door leaf at every planned street door and doorway', fewDoors.length === 0, fewDoors.slice(0, 4).join('; '));
}
const PIECES = ['gatewall', 'booth', 'vault', 'cages', 'retort', 'kiln', 'magazine', 'sulfur', 'tribute', 'camp_chief', 'camp_tent', 'camp_leanto', 'camp_cache', 'camp_still', 'camp_cairn', 'camp_mounts'];
const PIECE_CAP = 6000, DOORS = { gatewall: 2, booth: 1, vault: 1, kiln: 2, magazine: 1 };
for (const p of PIECES) {
  const key = 'yu_ge_' + p, D = defs[key];
  T.ok(key + ' is registered', !!D && D.family === 'glass-eaters');
  if (!D) continue;
  const F = makeF(0, false);let err = null;
  try { D.build(F); } catch (e) { err = e.stack.split('\n').slice(0, 2).join(' '); }
  const s = F.stats(), ov = Math.max(s.maxX - D.w / 2, -D.w / 2 - s.minX, s.maxZ - D.d / 2, -D.d / 2 - s.minZ);
  T.ok(key + ': draws, on its ' + D.w + ' x ' + D.d + ' m footprint, under ' + PIECE_CAP + ' tris (' + s.tris + '), known families, no void',
    !err && ov <= TOL && s.tris <= PIECE_CAP && [...s.fams].every(f => global.FAMMAT[f]) && !s.fams.has('dark') && !s.nan.length,
    err || ('over ' + ov.toFixed(2) + ' m; fams ' + [...s.fams].join(',')));
  if (DOORS[p]) T.ok(key + ': its ' + DOORS[p] + ' door(s) drawn as leaves', s.doors === DOORS[p], s.doors + ' drawn');
}
/* the sub-camp's pieces: each core/camp key maps to a def whose footprint is the key's pending box (so the pitch's slot fits it) */
{ const fs2 = require('fs'), vm = require('vm'); global.window = global;
  vm.runInThisContext(fs2.readFileSync(path.join(ROOT, 'core/camp/10-camp-cultures.js'), 'utf8'));
  vm.runInThisContext(fs2.readFileSync(path.join(ROOT, 'core/camp/outlaws/53-camp-glass-eaters.js'), 'utf8'));
  const ROW = KCAMP.CULTURES.glass_eaters, PC = KCAMP.glassEaters.PIECES;
  const fit = (pc) => Object.keys(ROW.pending).filter(k => { const D = defs[pc[k]], b = ROW.pending[k]; return !D || D.w !== b.w || D.d !== b.d || D.h !== b.h; });
  T.ok('every sub-camp key is drawn by a def the size of its box', fit(PC).length === 0, fit(PC).join(', '));
  T.neg('a key mapped to a def of another size is caught', pc => fit(pc).length === 0, Object.assign({}, PC, { ge_tent: 'yu_ge_camp_chief' }), PC); }
/* the fault the dark check exists for: the frontier's vent, drawn on a Glass-Eater house, is caught */
{ const H = GEMOD.house({ wealth: 'poor', seed: 4411 }), k = Object.keys(H.slots).find(q => /\.[NEW]\.0\.\d+$/.test(q) && H.slots[q] !== 'blank' && YFMOD.PARTS[H.slots[q]].slot === 'window');
  const darkOf = H => { const F = makeF(0, false); yfmodDraw(F, H); return F.stats().fams.has('dark'); };
  const bad = JSON.parse(JSON.stringify(H)); if (k) bad.slots[k] = 'vents';
  T.neg('a vent drawn on a Glass-Eater house shows as dark', H2 => !darkOf(H2), bad, H); }
T.done();
