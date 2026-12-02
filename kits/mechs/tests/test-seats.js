#!/usr/bin/env node
/* kits/mechs/tests/test-seats.js: no one is drawn aboard; every mech with a pilot has a pilot's seat (2026-12-02).
   1. a mech whose tags name a pilot ('head', 'chest', 'cab', 'saddle') has at least one seat of role 'pilot', in
      every variant; a mech with pilot 'none' has none; no mech has more places aboard than its crew tag allows;
   2. KratorMechs.seats(g) gives each place where it is now: inside the mech's bounds (a seat is in the machine), its
      board spot on the ground and outside the footprint (a person climbs on from beside it);
   3. no mesh of a pilot's figure is left: no 'skin' material in any Iziz walker (the drawn pilots and legionaries were
      the kit's only skin);
   4. NEGATIVE: a piloted mech with its seats taken away is caught by check 1.
     node kits/mechs/tests/test-seats.js */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');

let js = null;
for (const py of [process.env.PYTHON, 'python3', 'python'].filter(Boolean)) {
  try {
    js = cp.execFileSync(py, ['-c', 'import sys; sys.path.insert(0, sys.argv[1]); import mech_bundle; sys.stdout.buffer.write(mech_bundle.bundle(None).encode("utf-8"))',
      path.join(ROOT, 'kits', 'mechs')], { encoding: 'utf8', maxBuffer: 64 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
    break;
  } catch (e) { /* the next name */ }
}
if (!js) { console.log('FAIL python could not seal kits/mechs/mech_bundle.py'); process.exit(1); }
const threePath = ['kits/mechs/three.min.js', 'kits/motor-vehicles/three.min.js', 'kits/ancients/three.min.js'].find(p => fs.existsSync(path.join(ROOT, p)) && fs.statSync(path.join(ROOT, p)).size > 100000);
if (!threePath) { console.log('FAIL three.min.js not found (a Git LFS pointer?)'); process.exit(1); }
const C = { console, Math, Date, JSON, Object, Array, Number, String, Boolean, RegExp, Error, TypeError, Float32Array, Float64Array,
  Uint8Array, Uint16Array, Uint32Array, Int32Array, Map, Set, WeakMap, Proxy };
C.window = C; C.globalThis = C; C.self = C;
/* banners paint on a canvas: a stand-in that draws nothing (only the seats are tested here) */
const ctx2d = new Proxy({}, { get: (t, k) => k in t ? t[k] : (k === 'measureText' ? () => ({ width: 10 }) : (k === 'getImageData' ? () => ({ data: new Uint8ClampedArray(4) }) : () => ({ addColorStop() {} }))), set: (t, k, v) => { t[k] = v; return true; } });
C.Uint8ClampedArray = Uint8ClampedArray;
C.document = { createElement: () => ({ width: 0, height: 0, style: {}, getContext: () => ctx2d }) };
vm.createContext(C);
vm.runInContext(fs.readFileSync(path.join(ROOT, threePath), 'utf8'), C);
for (const f of ['core/rand/08-core-rand.js', 'core/tags/50-core-tags.js', 'core/tags/52-core-tags-vocab.js'])
  vm.runInContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), C, { filename: f });
vm.runInContext(js + ';globalThis.KM=KratorMechs;', C, { filename: 'mech_bundle.js' });
const KM = C.KM, THREE = C.THREE;

function seatFaults(key, v, seats) {
  const tags = KM.tagsOf(key, v) || {}, out = [];
  const pilots = seats.filter(q => q.role === 'pilot').length;
  if (tags.pilot && tags.pilot !== 'none' && !pilots) out.push(key + '#' + v + ': pilot ' + tags.pilot + ' but no pilot seat');
  if ((!tags.pilot || tags.pilot === 'none') && pilots) out.push(key + '#' + v + ': pilot none but ' + pilots + ' pilot seats');
  const crew = tags.crew == null ? 1 : tags.crew;
  if (seats.length > Math.max(crew, pilots)) out.push(key + '#' + v + ': ' + seats.length + ' places aboard, crew ' + crew);
  return out;
}

let faults = [], built = 0, piloted = 0, skins = [], placeFaults = [], one = null;
for (const E of KM.list()) {
  for (let v = 0; v < (E.variants || 1); v++) {
    const g = KM.build(E.key, { variant: v, seed: 1 });
    KM.update(g, 0.02, { ground: () => 0 });
    g.updateMatrixWorld(true);
    built++;
    const seats = KM.seats(g);
    faults = faults.concat(seatFaults(E.key, v, seats));
    if (seats.some(q => q.role === 'pilot')) { piloted++; if (!one) one = { key: E.key, v: v, seats: seats }; }
    const box = new THREE.Box3().setFromObject(g).expandByScalar(0.05);
    const hw = (g.userData.w || 2) / 2;
    for (const q of seats) {
      if (!box.containsPoint(new THREE.Vector3().fromArray(q.at))) placeFaults.push(E.key + '#' + v + ' ' + q.id + ' outside the mech');
      if (Math.abs(q.board[1]) > 1e-6 || Math.abs(q.board[0]) < hw) placeFaults.push(E.key + '#' + v + ' ' + q.id + ' board ' + q.board.map(x => x.toFixed(2)));
    }
    if (E.culture === 'iziz') g.traverse(o => { if (o.isMesh && o.material && o.material.userData && o.material.userData.family === 'skin') skins.push(E.key + '#' + v); });
  }
}
T.ok('every piloted mech has a pilot seat, none over its crew (' + built + ' builds, ' + piloted + ' piloted)', built >= 40 && !faults.length, faults.slice(0, 6).join('; '));
T.ok('every place aboard is in the mech, its board spot on the ground beside it', !placeFaults.length, placeFaults.slice(0, 6).join('; '));
T.ok('no drawn person aboard an Iziz walker (no skin)', !skins.length, [...new Set(skins)].join(', '));
T.neg('a piloted mech without its seats is caught', s => seatFaults(one.key, one.v, s).length === 0, [], one.seats);
T.done();
