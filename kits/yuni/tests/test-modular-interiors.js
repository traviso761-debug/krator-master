#!/usr/bin/env node
/* kits/yuni/tests/test-modular-interiors.js: Yuni modular houses' interiors (Y-M1b / Y-M4; 59m YMOD.interior).
     node kits/yuni/tests/test-modular-interiors.js [N] */
'use strict';
const path = require('path'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const Y = require(path.join(__dirname, '..', 'src', '59m-yu-mod-record.js'));
const N = +process.argv[2] || 1000;

let js = null;
for (const py of ['python3', 'python']) {
  try {
    js = cp.execFileSync(py, ['-c', 'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(["yuni"]).encode("utf-8"))', path.join(ROOT, 'kits', 'interiors')],
      { encoding: 'utf8', maxBuffer: 64 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
    break;
  } catch (e) { /* next */ }
}
if (!js) { console.log('FAIL no python to seal kits/interiors'); process.exit(1); }
(0, eval)(js + ';global.KratorInteriors=KratorInteriors;');
const S = global.KratorInteriors.sets;

const fits = it => S.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' }).buildings
  .every(B => !((B.report || {}).warnings || []).length && !((B.report || {}).unreached || []).length);
Y.setFit(fits);

function offOutline(b, d) {
  const xs = b.poly.map(p => p[0]), zs = b.poly.map(p => p[1]);
  const x0 = Math.min(...xs), x1 = Math.max(...xs), z0 = Math.min(...zs), z1 = Math.max(...zs), x = d.at[0], z = d.at[1];
  const inX = x >= x0 - 1e-6 && x <= x1 + 1e-6, inZ = z >= z0 - 1e-6 && z <= z1 + 1e-6;
  const ex = Math.min(Math.abs(x - x0), Math.abs(x - x1)), ez = Math.min(Math.abs(z - z0), Math.abs(z - z1));
  return inX && inZ ? Math.min(ex, ez) : inZ ? ex : inX ? ez : Math.hypot(ex, ez);
}
const doorsOnOutline = it => it.bodies.every(b => (b.doors || []).every(d => offOutline(b, d) < 0.01));
const residentKinds = kinds => kinds.indexOf('cottage') >= 0 || ((kinds.indexOf('living') >= 0 || kinds.indexOf('kitchen') >= 0 || kinds.indexOf('hall') >= 0) && kinds.indexOf('bedroom') >= 0);

function plan(it) {
  const inst = S.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' });
  const warn = [], unreached = [];
  for (const B of inst.buildings) {
    const R = B.report || {};
    (R.warnings || []).forEach(w => warn.push(B.id + ' ' + (w.msg || w)));
    (R.unreached || []).forEach(u => unreached.push(B.id + ' ' + (u.id || u)));
  }
  return { inst, warn, unreached, kinds: inst.rooms.map(R => R.kind) };
}
function doorsIntoRooms(inst) {
  return inst.buildings.every(B => {
    const y0 = Math.min(...B.rooms.map(R => R.y));
    return B.rooms.some(R => Math.abs(R.y - y0) < 1e-6 && (R.doors || []).some(d => d.to === 'street'));
  });
}

const keys = new Set();
for (const wealth of ['poor', 'middle', 'rich']) {
  const errs = [], warn = [], unr = [], off = [], noRoom = [], notRes = [], shops = [], dup = [];
  let nkiosk = 0, shut = 0, nshop = 0;
  for (let i = 0; i < N; i++) {
    const H = Y.house({ wealth, seed: 1000003 * i + 19, id: wealth + '-' + i }), it = H.interior;
    if (!it) { errs.push(i + ': no interior'); continue; }
    if (keys.has(it.key)) dup.push(it.key); keys.add(it.key);
    let P;
    try { P = plan(it); } catch (e) { errs.push(i + ': ' + e.message); continue; }
    if (P.warn.length) warn.push(i + ' (' + H.frame.kind + '): ' + P.warn[0]);
    if (P.unreached.length) unr.push(i + ': ' + P.unreached.join(','));
    if (!doorsOnOutline(it)) off.push(i);
    if (!doorsIntoRooms(P.inst)) noRoom.push(i);
    if (!residentKinds(P.kinds)) notRes.push(i + ': ' + P.kinds.join(','));
    if (H.slots['F.0.' + H.style.doorBay] === 'shop') {
      nshop++;
      const R0 = P.inst.rooms.filter(R => (R.doors || []).some(d => d.to === 'street'));
      if (!R0.some(R => R.kind === 'shop')) shops.push(i + ': ' + R0.map(R => R.kind).join(','));
    }
    if (it.kiosk) { nkiosk++; if (it.kiosk.closed) shut++; }
  }
  T.ok(wealth + ': plans without error (' + N + ' seeds)', errs.length === 0, errs.slice(0, 3).join(' | '));
  T.ok(wealth + ': unique keys', dup.length === 0, dup.slice(0, 3).join(','));
  T.ok(wealth + ': no planner warning', warn.length === 0, warn.slice(0, 3).join(' | '));
  T.ok(wealth + ': street doors on outline', off.length === 0, off.slice(0, 4).join(','));
  T.ok(wealth + ': street doors open into ground rooms', noRoom.length === 0, noRoom.slice(0, 4).join(','));
  T.ok(wealth + ': every room reached', unr.length === 0, unr.slice(0, 3).join(' | '));
  T.ok(wealth + ': residence by planned rooms', notRes.length === 0, notRes.slice(0, 3).join(' | '));
  if (nshop) T.ok(wealth + ': shop fronts open into a shop (' + nshop + ')', shops.length === 0, shops.slice(0, 3).join(' | '));
  if (nkiosk) T.ok(wealth + ': under 10% of roof kiosks stand shut (' + shut + '/' + nkiosk + ')', shut <= nkiosk * .1, shut + '/' + nkiosk);
}

const H0 = Y.house({ wealth: 'middle', seed: 19, id: 'neg' }), it0 = H0.interior;
const moved = JSON.parse(JSON.stringify(it0)); moved.bodies[0].doors[0].at[0] += 2; moved.bodies[0].doors[0].at[1] += 2;
T.neg('door 2 m off outline is caught', it => doorsOnOutline(it), moved, it0);
const noBed = JSON.parse(JSON.stringify(it0)); noBed.key += '-nobed'; noBed.bodies[0].program = noBed.bodies[0].program.map(L => L.map(k => (k === 'bedroom' || k === 'cottage') ? 'store' : k));
T.neg('house without bedroom is not a residence', it => residentKinds(plan(it).kinds), noBed, it0);
const twin = Y.house({ wealth: 'middle', seed: 19, id: 'twin' }), other = Y.house({ wealth: 'middle', seed: 20, id: 'other' });
T.neg('two houses sharing one key are caught', p => p[0].interior.key !== p[1].interior.key, [H0, twin], [H0, other]);
T.done();
