#!/usr/bin/env node
/* kits/yuni/tests/test-glasseater-interiors.js: the Glass-Eaters' interiors (PLAN-GLASS-EATERS.md G3; 59i GEMOD.interior, the
   frontier's planned on a GEMOD record), as test-frontier-interiors.js.
     node kits/yuni/tests/test-glasseater-interiors.js [N] */
'use strict';
const path = require('path'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.YFMOD = require(path.join(__dirname, '..', 'src', '59f-yu-frontier-record.js'));
const Y = require(path.join(__dirname, '..', 'src', '59i-yu-glasseater-record.js'));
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
  const errs = [], warn = [], unr = [], off = [], noRoom = [], notRes = [], dup = [];
  for (let i = 0; i < N; i++) {
    const H = Y.house({ wealth, seed: 1000003 * i + 19, id: wealth + '-' + i }), it = H.interior;
    if (!it) { errs.push(i + ': no interior'); continue; }
    if (keys.has(it.key)) dup.push(it.key); keys.add(it.key);
    let P;
    try { P = plan(it); } catch (e) { errs.push(i + ' (' + H.frame.kind + '): ' + e.message); continue; }
    if (P.warn.length) warn.push(i + ' (' + H.frame.kind + '): ' + P.warn[0]);
    if (P.unreached.length) unr.push(i + ' (' + H.frame.kind + '): ' + P.unreached.join(','));
    if (!doorsOnOutline(it)) off.push(i + ' ' + H.frame.kind);
    if (!doorsIntoRooms(P.inst)) noRoom.push(i + ' ' + H.frame.kind);
    if (it.residence && !residentKinds(P.kinds)) notRes.push(i + ' (' + H.frame.kind + '): ' + P.kinds.join(','));
  }
  T.ok(wealth + ': plans without error (' + N + ' seeds)', errs.length === 0, errs.slice(0, 3).join(' | '));
  T.ok(wealth + ': unique keys', dup.length === 0, dup.slice(0, 3).join(','));
  T.ok(wealth + ': no planner warning', warn.length === 0, warn.length + ': ' + warn.slice(0, 3).join(' | '));
  T.ok(wealth + ': street doors on outline', off.length === 0, off.slice(0, 4).join(','));
  T.ok(wealth + ': street doors open into ground rooms', noRoom.length === 0, noRoom.slice(0, 4).join(','));
  T.ok(wealth + ': every room reached', unr.length === 0, unr.length + ': ' + unr.slice(0, 3).join(' | '));
  T.ok(wealth + ': residence by planned rooms', notRes.length === 0, notRes.length + ': ' + notRes.slice(0, 3).join(' | '));
}

/* the whole house: every cell (one body each) is reached from a street door through the doorways between cells (Y.links) */
function houseReach(it) {
  const street = new Set(it.bodies.filter(b => (b.doors || []).some(d => !d.link)).map(b => b.id)), seen = new Set(street), q = [...street];
  while (q.length) { const c = q.pop(); for (const l of it.links) { const o = l.a === c ? l.b : l.b === c ? l.a : null; if (o && !seen.has(o)) { seen.add(o); q.push(o); } } }
  return it.bodies.filter(b => !seen.has(b.id)).map(b => b.id);
}
{const bad = [];
 for (const wealth of ['poor', 'middle', 'rich']) for (let i = 0; i < N; i++) {
   const H = Y.house({ wealth, seed: 1000003 * i + 19, id: wealth + '-' + i }), u = houseReach(H.interior);
   if (u.length) bad.push(wealth + ' ' + i + ' (' + H.frame.kind + '): ' + u.join(','));
 }
 T.ok('every cell of every house is reached from a street door through its doorways (' + 4 * N + ' houses)', bad.length === 0, bad.length + ': ' + bad.slice(0, 3).join(' | '));
 const Hc = (() => { for (let i = 0; i < 200; i++) { const H = Y.house({ wealth: 'middle', seed: 1000003 * i + 19, id: 'l' + i }); if (houseReach(Object.assign({}, H.interior, { links: [] })).length) return H; } })();
 const cut = JSON.parse(JSON.stringify(Hc.interior)); cut.links = [];
 T.neg('a house whose doorways are dropped leaves a cell unreached', it => houseReach(it).length === 0, cut, Hc.interior);}

const H0 = Y.house({ wealth: 'middle', seed: 19, id: 'neg', }), it0 = H0.interior;
const moved = JSON.parse(JSON.stringify(it0)); moved.bodies[0].doors[0].at[0] += 2; moved.bodies[0].doors[0].at[1] += 2;
T.neg('door 2 m off outline is caught', it => doorsOnOutline(it), moved, it0);
const noBed = JSON.parse(JSON.stringify(it0)); noBed.key += '-nobed'; noBed.bodies.forEach(b => { b.program = b.program.map(L => L.map(k => (k === 'bedroom' || k === 'cottage') ? 'store' : k)); });
T.neg('house without bedroom is not a residence', it => residentKinds(plan(it).kinds), noBed, it0);
const twin = Y.house({ wealth: 'middle', seed: 19, id: 'twin', }), other = Y.house({ wealth: 'middle', seed: 20, id: 'other', });
T.neg('two houses sharing one key are caught', p => p[0].interior.key !== p[1].interior.key, [H0, twin], [H0, other]);
T.ok('the interior is set and keyed for the band', it0.set === 'glass-eaters' && /^yu_ge_middle_/.test(it0.key), it0.set + ' ' + it0.key);
T.done();
