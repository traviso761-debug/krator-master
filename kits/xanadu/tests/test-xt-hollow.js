#!/usr/bin/env node
/* The modular temples' opt-in hollow masses (kits/xanadu/extra/88xd-xt-temple-hollow.js, XT_HOLLOW.item; PLAN-MODULAR-TEMPLES.md
   T3, 2026-12-14) on tools/ktest.js, over the layout of the Tower of the Ninth Spoke (the numbers xtLayout gives xa_xb_tower#0 on
   the bandits page):
     - the shaft is one body, a planned storey a stage, nine of them, each inside its stage's head;
     - every pair of storeys shares a wall line (the planner's stair rule: kits/interiors API.md), and the storeys' doors sit on
       the ground storey's front;
     - the nave and the gate hall are explicit rooms, their doors on their outlines, the nave notched clear of the solid side room
       the layout runs into it, its columns inside it;
     - T.neg: storeys drawn at their own heads (no pulled side) share no wall, and a nave room run over the side room is caught. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
/* the fragment draws through the page's helpers: stubs for what it wraps at load (xtMass, xnBand) and reads at item time (XTEMPLE) */
globalThis.xtMass = () => {}; globalThis.xnBand = () => {}; globalThis.XTEMPLE = {PARTS: {portico: {}}};
vm.runInThisContext(fs.readFileSync(path.join(__dirname, '..', 'extra', '88xd-xt-temple-hollow.js'), 'utf8') + '\n;globalThis.XT_HOLLOW=XT_HOLLOW;');
const XH = globalThis.XT_HOLLOW;

const mass = (id, cx, cz, w, d, h, levels, mcz, md, ks) => {
  const ds = []; let y0 = 0, ww = w, dd = d;
  levels.forEach((lh, i) => { const k = ks[Math.min(i, ks.length - 1)]; ds.push({y0, h: lh, w: ww, d: dd, k}); y0 += lh; ww *= k; dd *= k; });
  return {id, cx, cz, w, d, y: 2.23, top: 2.23 + h, ds, m: {cx, cz: mcz == null ? cz : mcz, w, d: md == null ? d : md, h, levels}};
};
const Q = [
  mass('sanctum', 0, -24.59, 18.82, 18.82, 39.42, [10.22, 3.65, 3.65, 3.65, 3.65, 3.65, 3.65, 3.65, 3.65], null, null, [.92, .96]),
  mass('stair', -10.25, -16.98, 3.52, 3.6, 7.33, [7.33], null, null, [.8]),
  mass('nave', 0, .91, 28.13, 34.85, 7.33, [7.33], 1.58, 33.52, [.96]),
  mass('side.b', 12.6, -18.64, 8.33, 9.14, 4.64, [4.64], -19.19, 8.03, [.92]),
  mass('porch', 0, 20.52, 15.88, 6.79, 5.98, [5.98], 21.13, 5.57, [.86])];
const TT = {id: 'xa_xb_tower#0', frame: {plinth: 2.23, kind: 'tower'}, slots: {front: 'portico'}, wealth: 'great', lot: {w: 42, d: 76}};
const it = XH.item(TT, Q, {});

const near = (a, b) => Math.abs(a - b) < 1e-3;
const box = P => ({x0: Math.min(...P.map(p => p[0])), x1: Math.max(...P.map(p => p[0])), z0: Math.min(...P.map(p => p[1])), z1: Math.max(...P.map(p => p[1]))});
const shares = (A, B) => { const a = box(A), b = box(B); return near(a.x0, b.x0) || near(a.x1, b.x1) || near(a.z0, b.z0) || near(a.z1, b.z1); };
const allShare = L => L.every((lv, i) => i === 0 || shares(L[i - 1].poly, lv.poly));
const onEdge = (P, p) => P.some((a, i) => { const b = P[(i + 1) % P.length], L = Math.hypot(b[0] - a[0], b[1] - a[1]);
  const t = ((p[0] - a[0]) * (b[0] - a[0]) + (p[1] - a[1]) * (b[1] - a[1])) / (L * L), q = [a[0] + t * (b[0] - a[0]), a[1] + t * (b[1] - a[1])];
  return t >= -1e-6 && t <= 1 + 1e-6 && Math.hypot(q[0] - p[0], q[1] - p[1]) < 1e-3; });
const inside = (P, x, z) => { let c = false; for (let i = 0, j = P.length - 1; i < P.length; j = i++) { const a = P[i], b = P[j];
  if ((a[1] > z) !== (b[1] > z) && x < (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1]) + a[0]) c = !c; } return c; };

const B = it.bodies[0], ST = XH.shaftStoreys(Q[0]);
T.ok('the shaft is one body of nine storeys', it.bodies.length === 1 && B.levels.length === 9, it.bodies.length + ' bodies, ' + B.levels.length + ' storeys');
T.ok('every storey lies inside its stage head', B.levels.every((lv, i) => { const b = box(lv.poly), s = ST[i];
  return b.x0 >= -s.wt / 2 - 1e-3 && b.x1 <= s.wt / 2 + 1e-3 && b.z0 >= -24.59 - s.dt / 2 - 1e-3 && b.z1 <= -24.59 + s.dt / 2 + 1e-3; }));
T.ok('every pair of storeys shares a wall line', allShare(B.levels));
T.ok('the storeys stack to the stages (a storey and its slab a stage)', B.levels.every((lv, i) => near(lv.h + (i === 8 ? .05 : .25), ST[i].h)));
T.ok('the shaft door is on the ground storey\'s front', onEdge(B.poly, B.doors[0].at), JSON.stringify(B.doors[0].at));
const nave = it.rooms.find(r => r.id === 'nave'), gate = it.rooms.find(r => r.id === 'gate');
T.ok('the nave and the gate hall are rooms', !!nave && !!gate);
T.ok('every room door is on its room\'s outline', it.rooms.every(r => r.doors.every(d => onEdge(r.poly, d.at))));
const sideIn = R => inside(R.poly, 12.6, -14.4);
T.ok('the nave is notched clear of the side room run into it', !sideIn(nave));
T.ok('the nave\'s columns stand inside it', nave.fixtures.length >= 4 && nave.fixtures.every(f => inside(nave.poly, f.x, f.z)), nave.fixtures.length + ' columns');
T.ok('the gate hall lies in front of the nave', box(gate.poly).z0 > box(nave.poly).z1);
T.neg('storeys at their own heads (no pulled side) are caught', allShare,
  ST.map(s => ({poly: [[-s.wt / 2, -s.dt / 2], [s.wt / 2, -s.dt / 2], [s.wt / 2, s.dt / 2], [-s.wt / 2, s.dt / 2]]})).slice(0, 3), B.levels);
T.neg('a nave run over the side room is caught', R => !sideIn(R), {poly: [[-12.9, -15.16], [12.9, -15.16], [12.9, 17.1], [-12.9, 17.1]]}, nave);
T.done();
