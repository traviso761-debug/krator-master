#!/usr/bin/env node
/* kits/star-arcology/tests/test-star-arcology.js: the [G data] fragments (40-43) in a VM with no THREE and no DOM:
   determinism, the audit and its negatives, the edits overlay, the settlement slots and the beds kept clear. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);

const HERE = path.join(__dirname, '..');
const ROOT = path.join(HERE, '..', '..');
const ctx = vm.createContext({ Math, Object, Array, String, Number, JSON, Set, Map, Float64Array, Uint32Array, Infinity });
ctx.globalThis = ctx;
[
  path.join(ROOT, 'core', 'rand', '08-core-rand.js'),
  path.join(ROOT, 'core', 'space', '20-core-space.js'),
  path.join(HERE, 'src', '40-sa-geom.js'),
  path.join(HERE, 'src', '41-sa-plan.js'),
  path.join(HERE, 'src', '43-sa-audit.js')
].forEach(f => vm.runInContext(fs.readFileSync(f, 'utf8'), ctx, { filename: f }));
const SA = vm.runInContext('SA', ctx);

const p1 = SA.plan({ seed: 8128 }), p2 = SA.plan({ seed: 8128 });
T.ok('the plan is deterministic and runs without THREE or DOM', JSON.stringify(p1) === JSON.stringify(p2));
T.ok('the plan holds 1 grand star, 15 spine stars, 4 satellites, 16 kiosks and 2 gate wings',
  p1.stars.length === 38 && p1.stars.filter(s => s.kind === 'spine').length === 15, p1.stars.length + ' stars');
const A = SA.audit(p1);
T.ok('the plan passes its audit', A.ok, A.fails.slice(0, 4).join('; ') + ' ' + JSON.stringify(A.stats));
T.ok('the Grand Star rises past 150 m with its spire', p1.stars[0].height >= 150, p1.stars[0].height + ' m');
T.ok('garden beds were planted', p1.beds.length >= 40, p1.beds.length + ' beds');

T.neg('a tier wider than the terrace below it fails the audit',
  t1R => { const sp = SA.SPECS(8128); sp[0].tiers[1].R = t1R; const p = SA.plan({ seed: 8128 }); p.stars[0] = SA.expand(sp[0]); return SA.audit(p).ok; },
  150, 118);
T.neg('a satellite moved onto the Grand Star fails the audit',
  at => SA.audit(SA.plan({ seed: 8128, edits: { set: { 'sa.sat.ne': { cx: at[0], cz: at[1] } } } })).ok,
  [150, -150], [254.558, -254.558]);
const e = SA.plan({ seed: 8128, edits: { set: { 'sa.nonexistent.9': { cx: 1 }, 'sa.kiosk.3': { spire: 9 } } } });
T.ok('an edit for an unknown id is skipped, a known one applied', e.edits.skipped === 1 && e.edits.applied === 1 &&
  e.stars.find(s => s.id === 'sa.kiosk.3').spire.h === 9, JSON.stringify(e.edits));
const sl = SA.settlementSlots(p1);
T.ok('settlement slots give households, population and jobs', sl.households > 500 && sl.capacityPopulation > 1500 && sl.jobs.work > 100, JSON.stringify(sl));
T.ok('five portals: the gate, three posterns and the Grand Star door', SA.portals(p1).length === 5);
T.ok('beds keep clear of every star footprint', p1.beds.every(b => p1.stars.every(s => Math.hypot(s.cx - b.x, s.cz - b.z) >= s.tiers[0].R + b.R)));
T.ok('the ground is level in the fort and rises beyond it', SA.groundH(0, 0) === 0 && SA.groundH(300, 500) === 0 && SA.groundH(0, -2600) > 10);
T.ok('the pools hold water on the processional only', SA.waterH(0, 300) === 4.35 && SA.waterH(30, 300) < -1000);
T.done();
