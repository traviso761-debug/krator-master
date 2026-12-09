#!/usr/bin/env node
/* kits/yuni/tests/test-modular-draw.js: headless draw check for Yuni modular houses (59m-59o) on a recording frame F.
   Runs N variants per wealth (default 60) in both solid and hollow modes: zero throws, every box/fr8/fr5/cone inside lot
   (within TOL = 0.25 m), actual estimated triangle count under the wealth cap (4000 / 10000 / 24000), and F.ixItem set.
     node kits/yuni/tests/test-modular-draw.js [N] */
'use strict';
const path = require('path'), fs = require('fs');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.YMOD = require(path.join(__dirname, '..', 'src', '59m-yu-mod-record.js'));
global.PAL = { whitewash: [0xf2eee2], bluewashL: [0xa8cce0], bluewashD: [0x2e5a8a], adobe: [0xc89a62], adobeRed: [0xb4683e],
  paintBlack: [0x1e1a18, 0x2a2622], timber: [0x6a4e34], plank: [0x6a4e34], cloth: [0xb03a2a], dryGrass: [0xb8a868],
  mosaicBlue: [0x2a6ab0], paintYellow: [0xe0b030], lane: [0xb89a6e, 0xae9064], iron: [0x2c2e32] };
global.FAMMAT = { iron: { tex: null, scale: [2, 2] } };
global.ROOMC = 0x6e5a46;

const defs = {};
global.ASSET = d => { defs[d.key] = d; };
(0, eval)(fs.readFileSync(path.join(__dirname, '..', 'src', '59n-yu-mod-parts.js'), 'utf8') + ';global.YMOD_DRAW=YMOD_DRAW;');
(0, eval)(fs.readFileSync(path.join(__dirname, '..', 'src', '59o-yu-mod-houses.js'), 'utf8'));

const N = +process.argv[2] || 60, TOL = .25;
const CAPS = { poor: 4000, middle: 10000, rich: 24000 };

function makeF(v, hollow) {
  let tris = 0, maxX = -1e9, minX = 1e9, maxZ = -1e9, minZ = 1e9, doors = 0, wins = 0;
  const bound = (x, z, hw, hd) => { minX = Math.min(minX, x - hw); maxX = Math.max(maxX, x + hw); minZ = Math.min(minZ, z - hd); maxZ = Math.max(maxZ, z + hd); };
  const F = {
    variant: v, hollow, ixItem: null,
    box(x, y, z, w, h, d) { tris += 12; bound(x, z, w / 2, d / 2); },
    fr8(x, y, z, w, h, d) { tris += 12; bound(x, z, w / 2, d / 2); },
    fr5(x, y, z, w, h, d) { tris += 12; bound(x, z, w / 2, d / 2); },
    cone(x, y, z, r) { tris += 16; bound(x, z, r, r); },
    pyr(x, y, z, w, h, d) { tris += 8; bound(x, z, w / 2, d / 2); },
    archband(fam, x, y, z, ry, w) { tris += 24; bound(x, z, w / 2, .3); },
    door(x, z, nx, nz, w) { tris += 16; doors++; bound(x, z, w / 2, .2); },
    window(x, y, z, nx, nz, w) { tris += 14; wins++; bound(x, z, w / 2, .2); },
    toron(x, y, z) { tris += 8; bound(x, z, .1, .35); },
    lantern(x, y, z) { tris += 12; bound(x, z, .2, .2); },
    stats: () => ({ tris, minX, maxX, minZ, maxZ, doors, wins })
  };
  return F;
}

for (const wealth of ['poor', 'middle', 'rich']) {
  const key = 'yu_mod_' + wealth, D = defs[key];
  T.ok(key + ' is registered', !!D);
  let errs = [], off = [], heavy = [], noIx = 0, tmax = 0;
  for (let v = 0; v < N; v++) {
    for (const hollow of [false, true]) {
      const F = makeF(v, hollow);
      try { D.build(F); } catch (e) { errs.push(v + ': ' + e.message); continue; }
      const s = F.stats();
      tmax = Math.max(tmax, s.tris);
      const ov = Math.max(s.maxX - D.w / 2, -D.w / 2 - s.minX, s.maxZ - D.d / 2, -D.d / 2 - s.minZ);
      if (ov > TOL) off.push(v + (hollow ? 'H' : 'S') + ': ' + ov.toFixed(2) + ' m');
      if (s.tris > CAPS[wealth]) heavy.push(v + ': ' + s.tris);
      if (!F.ixItem) noIx++;
    }
  }
  T.ok(key + ': draws solid and hollow without error (' + N + ' seeds)', errs.length === 0, errs.slice(0, 3).join(' | '));
  T.ok(key + ': stays on ' + D.w + ' x ' + D.d + ' m lot (within ' + TOL + ' m)', off.length === 0, off.slice(0, 4).join('; '));
  T.ok(key + ': under triangle cap (' + CAPS[wealth] + ', max ' + tmax + ')', heavy.length === 0, heavy.slice(0, 4).join('; '));
  T.ok(key + ': sets F.ixItem on every draw', noIx === 0, noIx + ' missing');
}
T.done();
