// kits/dilihan/tests/test-frontier-hollow.js: the hollow plan (DLFPLAN.plan(H, {hollow}), 88t; the interiors drawn, 2026-12-10).
// Over the seeds of every wealth: no part of the house stands inside a room (a band, a beam, a roof's base: the as-built
// "shell inside" and "floor" findings), and every door of the record's interior has a doorway cut at it.
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.DLFMOD = require(path.join(__dirname, '..', 'extra', '88s-dil-frontier-record.js'));
global.NBHULK = require(path.join(ROOT, 'kits', 'north-basin', 'src', '40-nb-hulk-record.js'));
const PL = require(path.join(__dirname, '..', 'extra', '88t-dil-frontier-plan.js'));
const N = +process.argv[2] || 300, W = ['poor', 'middle', 'rich'];
const houses = [];
for (const w of W) for (let i = 0; i < N; i++) houses.push(DLFMOD.house({ wealth: w, seed: KMODHOUSE.seedFor(39901, W.indexOf(w), i) }));
for (const k of ['fireHouse', 'musterHall', 'granaryYard', 'hulkHall']) houses.push(DLFMOD.civic(k, 1));
/* the boxes and cylinders that reach into a room's inner volume (its ground storey) by more than 10 cm each way */
function intrusions(H, P) {
  const out = [], [ox, oz] = P.origin;
  for (const b of H.interior.bodies) {
    if (b.id === 'hull') continue;
    const xs = b.poly.map(p => p[0] + ox), zs = b.poly.map(p => p[1] + oz), t = b.wall;
    const X0 = Math.min(...xs) + t + .05, X1 = Math.max(...xs) - t - .05, Z0 = Math.min(...zs) + t + .05, Z1 = Math.max(...zs) - t - .05;
    const y0 = b.y + .15, y1 = b.y + b.levels[0].h - .05;
    for (const p of P.prims) {
      if (p.k !== 'box' && p.k !== 'cyl') continue;
      const hw = (Math.abs(Math.cos(p.ry)) * p.w + Math.abs(Math.sin(p.ry)) * p.d) / 2, hd = (Math.abs(Math.sin(p.ry)) * p.w + Math.abs(Math.cos(p.ry)) * p.d) / 2;
      const ix = Math.min(X1, p.x + hw) - Math.max(X0, p.x - hw), iz = Math.min(Z1, p.z + hd) - Math.max(Z0, p.z - hd);
      if (ix > .1 && iz > .1 && p.y < y1 && p.y + p.h > y0 && !(p.m === 'terracotta' && p.k === 'cyl')) out.push(b.id + ' ' + p.m + ' ' + p.k + ' y' + p.y);
    }
  }
  return out;
}
function uncut(H, P) {
  const [ox, oz] = P.origin, out = [];
  for (const b of H.interior.bodies) for (const d of b.doors) {
    const x = d.at[0] + ox, z = d.at[1] + oz;
    if (!P.cuts.some(c => b.id === 'hull' ? Math.abs(c[0] - x) < .5 && Math.abs(c[1] - z) < 1.6 : Math.hypot(c[0] - x, c[1] - z) < .5)) out.push(b.id);
  }
  return out;
}
const bad = [], cutBad = [];
for (const H of houses) {
  const P = PL.plan(H, { hollow: true });
  const i = intrusions(H, P); if (i.length) bad.push(DLFMOD.keyOf(H) + ': ' + i[0]);
  const u = uncut(H, P); if (u.length) cutBad.push(DLFMOD.keyOf(H) + ': ' + u.join(','));
}
T.ok('no part of a hollow house inside its rooms (' + houses.length + ' houses)', bad.length === 0, bad.slice(0, 3).join(' | '));
T.ok('every planned door cut in its wall or plating', cutBad.length === 0, cutBad.slice(0, 3).join(' | '));
const H0 = houses.find(H => H.slots['c0.wall'] === 'bandedFired') || houses[0], P0 = PL.plan(H0, { hollow: true });
const c0 = H0.frame.cells[0], slab = { k: 'box', m: 'ochre', x: c0.x + P0.origin[0], y: 1.2, z: c0.z + P0.origin[1], w: c0.sx, h: .24, d: c0.sz, ry: 0 };
T.neg('a band laid through the room is caught', P => intrusions(H0, P).length === 0, Object.assign({}, P0, { prims: P0.prims.concat([slab]) }), P0);
T.neg('an uncut door is caught', P => uncut(H0, P).length === 0, Object.assign({}, P0, { cuts: [] }), P0);
const solid = PL.plan(H0);
T.ok('the solid plan is unchanged by the option (no cuts, not hollow)', !solid.hollow && solid.cuts.length === 0);
T.done();
