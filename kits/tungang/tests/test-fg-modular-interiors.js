#!/usr/bin/env node
/* kits/tungang/tests/test-fg-modular-interiors.js: Fellgang modular houses' interiors (F-M1b; 51m FGMOD.interior).
     node kits/tungang/tests/test-fg-modular-interiors.js [N] */
'use strict';
const path = require('path'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const FG = require(path.join(__dirname, '..', 'opt', '51m-fg-mod-record.js'));
const N = +process.argv[2] || 1000;

let js = null;
for (const py of ['python3', 'python']) {
  try {
    js = cp.execFileSync(py, ['-c', 'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(["fellgang"]).encode("utf-8"))', path.join(ROOT, 'kits', 'interiors')],
      { encoding: 'utf8', maxBuffer: 64 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
    break;
  } catch (e) { /* next */ }
}
if (!js) { console.log('FAIL no python to seal kits/interiors'); process.exit(1); }
(0, eval)(js + ';global.KratorInteriors=KratorInteriors;');
const IX = global.KratorInteriors, S = IX.sets;

/* check new Fellgang room kinds are registered in kits/interiors/sets/fellgang.js */
const NEW_KINDS = ['fg_hearth', 'fg_inner', 'fg_byre', 'fg_loft', 'fg_trade', 'fg_hearing'];
T.ok('new Fellgang room kinds registered in sets/fellgang.js', NEW_KINDS.every(k => !!IX.PROGRAMS[k]), NEW_KINDS.filter(k => !IX.PROGRAMS[k]).join(','));

function offOutline(r, d) {
  const xs = r.poly.map(p => p[0]), zs = r.poly.map(p => p[1]);
  const x0 = Math.min(...xs), x1 = Math.max(...xs), z0 = Math.min(...zs), z1 = Math.max(...zs), x = d.at[0], z = d.at[1];
  const inX = x >= x0 - 1e-6 && x <= x1 + 1e-6, inZ = z >= z0 - 1e-6 && z <= z1 + 1e-6;
  const ex = Math.min(Math.abs(x - x0), Math.abs(x - x1)), ez = Math.min(Math.abs(z - z0), Math.abs(z - z1));
  return inX && inZ ? Math.min(ex, ez) : inZ ? ex : inX ? ez : Math.hypot(ex, ez);
}
const doorsOnOutline = it => (it.rooms || []).every(r => (r.doors || []).filter(d => d.to === 'street').every(d => offOutline(r, d) < 0.01));
const residentKinds = kinds => kinds.indexOf('fg_hut') >= 0 || (kinds.indexOf('fg_hearth') >= 0 && kinds.indexOf('fg_inner') >= 0);

const keys = new Set();
for (const standing of ['small', 'common', 'welloff']) {
  const errs = [], dup = [], off = [], noStreet = [], notRes = [];
  let nTrade = 0, nHear = 0;
  for (let i = 0; i < N; i++) {
    const place = FG.PLACES.filter(p => p !== 'wildcat')[i % (FG.PLACES.length - 1)];
    const H = FG.house({ wealth: standing, seed: 1000003 * i + 23, place, id: standing + '-' + i }), it = H.interior;
    if (!it) { errs.push(i + ': no interior'); continue; }
    if (keys.has(it.key)) dup.push(it.key); keys.add(it.key);
    let inst;
    try { inst = S.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' }); }
    catch (e) { errs.push(i + ': ' + e.message); continue; }
    const kinds = inst.rooms.map(r => r.kind);
    if (!doorsOnOutline(it)) off.push(i);
    if (!it.rooms.some(r => r.level === 0 && (r.doors || []).some(d => d.to === 'street'))) noStreet.push(i);
    if (!residentKinds(kinds)) notRes.push(i + ': ' + kinds.join(','));
    if (kinds.indexOf('fg_trade') >= 0) nTrade++;
    if (kinds.indexOf('fg_hearing') >= 0) nHear++;
  }
  T.ok(standing + ': instantiates cleanly (' + N + ' seeds)', errs.length === 0, errs.slice(0, 3).join(' | '));
  T.ok(standing + ': unique interior keys', dup.length === 0, dup.slice(0, 3).join(','));
  T.ok(standing + ': street doors on room outlines', off.length === 0, off.slice(0, 4).join(','));
  T.ok(standing + ': every house has a ground street door', noStreet.length === 0, noStreet.slice(0, 4).join(','));
  T.ok(standing + ': residence by planned rooms', notRes.length === 0, notRes.slice(0, 3).join(' | '));
  console.log('  ' + standing + ': ' + N + ' houses verified (trade ' + nTrade + ', hearing ' + nHear + ')');
}

/* negatives */
const H0 = FG.house({ wealth: 'common', seed: 23, place: 'blakhed', id: 'neg' }), it0 = H0.interior;
const moved = JSON.parse(JSON.stringify(it0)); moved.rooms[0].doors[0].at[0] += 2; moved.rooms[0].doors[0].at[1] += 2;
T.neg('door 2 m off room outline is caught', it => doorsOnOutline(it), moved, it0);
const noBed = JSON.parse(JSON.stringify(it0)); noBed.rooms = noBed.rooms.map(r => Object.assign({}, r, { kind: r.kind === 'fg_inner' ? 'store' : r.kind }));
T.neg('house without sleeping room is not a residence', it => residentKinds(it.rooms.map(r => r.kind)), noBed, it0);
const twin = FG.house({ wealth: 'common', seed: 23, place: 'blakhed', id: 'twin' }), other = FG.house({ wealth: 'common', seed: 24, place: 'blakhed', id: 'other' });
T.neg('two houses sharing one key are caught', p => p[0].interior.key !== p[1].interior.key, [H0, twin], [H0, other]);
T.done();
