#!/usr/bin/env node
/* kits/yuni/tests/test-frontier-draw.js: headless draw check for the frontier homesteads (59f-59h, 06-yf-families) on a
   recording frame F. Runs N variants per def (default 64) solid and hollow: zero throws, every piece on its lot (within TOL),
   the drawn triangle estimate under the wealth cap, F.ixItem set, every family drawn known to the page's FAMMAT, and every
   door slot drawn as a door.
     node kits/yuni/tests/test-frontier-draw.js [N] */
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

const N = +process.argv[2] || 64, TOL = .25;
const CAPS = YFMOD.CAP;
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
    cyl(x, y, z, r0, h, r, c, f) { tris += 32; bound(x, z, r0, r0); fam(f); },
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

for (const wealth of ['poor', 'middle', 'rich', 'civic']) {
  const key = 'yu_fr_' + wealth, D = defs[key];
  T.ok(key + ' is registered', !!D);
  const errs = [], off = [], heavy = [], unknown = new Set(), nan = [], fewDoors = [];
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
      if (s.nan.length) nan.push(v);
      /* a street door each, and with hollow walls one leaf in each doorway between cells (listed in both cells' bodies) */
      const want = F.ixItem ? F.ixItem.bodies.reduce((a, b) => a + b.doors.filter(d => !d.link).length, 0) + (hollow ? F.ixItem.links.length : 0) : 0;
      if (s.doors < want) fewDoors.push(v + ': ' + s.doors + '/' + want);
    }
  }
  T.ok(key + ': draws solid and hollow without error (' + N + ' variants)', errs.length === 0, errs.slice(0, 3).join(' | '));
  T.ok(key + ': stays on its ' + D.w + ' x ' + D.d + ' m lot (within ' + TOL + ' m)', off.length === 0, off.slice(0, 4).join('; '));
  T.ok(key + ': under its triangle cap (' + CAPS[wealth] + ', max ' + tmax + ')', heavy.length === 0, heavy.slice(0, 4).join('; '));
  T.ok(key + ': sets F.ixItem on every draw', noIx === 0, noIx + ' missing');
  T.ok(key + ': draws only in families the page knows', unknown.size === 0, [...unknown].join(', '));
  T.ok(key + ': no NaN position', nan.length === 0, nan.slice(0, 4).join(','));
  T.ok(key + ': a door leaf at every planned street door and doorway', fewDoors.length === 0, fewDoors.slice(0, 4).join('; '));
}
T.done();
