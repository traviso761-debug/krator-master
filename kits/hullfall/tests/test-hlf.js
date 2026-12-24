#!/usr/bin/env node
/* Hullfall record test (kits/hullfall/PLAN.md, H1) on tools/ktest.js. Every piece keeps its rules and no opening is a void; the
   Tooth's every tonne ends in one place; the overhangs stand clear of the core, the roads and each other; the village houses its
   people, most under the plates, every lot under a plate clear of it, no lot on another; the yard's stacks are held by their racks
   and the wagon by its bed; the trade's loads fit their beds; the same record twice. Negatives: each a fault caught, its fix passed. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
global.window = global;
load('core/rand/08-core-rand.js');
load('kits/hullfall/src/30-hlf-record.js');
const F = HLFIX;

/* the pieces and the opening rule */
T.ok('ten pieces, each keeping its rules', F.ids.length === 10 && F.ids.every(id => !F.check(id).length), F.ids.map(id => F.check(id).join(';')).filter(Boolean).join(' | '));
T.ok('the lived-in pieces give items whose rooms each have a door', ['smith', 'hauler', 'buyers'].every(id => { const it = F.item(id); return it && it.rooms.length === F.PIECES[id].rooms.length && it.rooms.every(r => r.doors.length === 1); }));
T.neg('a smith house whose door has no closer fails the opening rule', P => F.openings(P).length === 0,
  Object.assign({}, F.PIECES.smith, { openings: [{ at: 'door', closer: null }] }), F.PIECES.smith);
T.neg('a vent left as a hole fails it too', P => F.openings(P).length === 0,
  Object.assign({}, F.PIECES.buyers, { openings: [{ at: 'vent', closer: 'hole' }] }), F.PIECES.buyers);

/* the Tooth accounted for */
const A = F.audit();
T.ok('every tonne of the Tooth in one place (' + A.total + ' t: ' + Object.entries(A.shares).map(e => e.join(' ')).join(', ') + ')', A.ok && A.floor > 0);
const keep = F.HIST.perDay; F.HIST.perDay = 2;
T.neg('three centuries cutting 2 t a cutter-day would take more than the floor holds', a => a.ok, F.audit(), (F.HIST.perDay = keep, F.audit()));
F.HIST.perDay = keep;

/* the overhangs */
const O = F.OVERHANGS, ang = (a, b) => Math.abs(((a - b) % 360 + 540) % 360 - 180);
const clearOf = L => L.every((o, i) => ang(o.bearing, F.CRATER.core.bearing) >= F.CRATER.core.half && L.every((p, j) => i === j || ang(o.bearing, p.bearing) >= o.halfW + p.halfW));
T.ok(O.length + ' overhangs round the wall, clear of the core and of each other (' + O.reduce((a, o) => a + o.shade, 0) + ' m2 of shade)', O.length === 16 && clearOf(O));
T.neg('an overhang over the buried core is caught', clearOf, O.concat([Object.assign({}, O[0], { bearing: 0 })]), O);

/* the village */
const V = F.village(), homes = V.records.filter(r => /smith|hauler|forge/.test(r.piece));
const fits = recs => recs.filter(r => r.under).every(r => { const o = O.find(q => q.id === r.under); return F.underFits(o, r.lx, r.lz, r.w, r.d, r.h); });
T.ok('the village houses all ' + F.census.households + ' households (' + V.records.length + ' lots, ' + V.under + ' under the plates, ' + V.floor + ' on the floor)',
  !V.unplaced.length && V.records.filter(r => r.piece === 'smith' || r.piece === 'hauler').length === F.census.households - 1 && V.under >= homes.length * .75);
T.ok('every lot under a plate clears it by its height and 0.6 m', fits(V.records));
const low = V.records.map(r => r.under && r.piece === 'smith' ? Object.assign({}, r, { h: 30 }) : r);
T.neg('a house taller than the plate over it is caught', fits, low, V.records);
T.ok('no lot on another', F.overlaps(V.records).length === 0, F.overlaps(V.records).slice(0, 3).join(', '));
T.neg('a lot laid on another is caught', r => F.overlaps(r).length === 0, V.records.concat([Object.assign({}, V.records[5], { id: 'dup' })]), V.records);
T.ok('the well, the yard, the buyers, the rib gate and the sealed compartment each once', ['well', 'yard', 'buyers', 'rib', 'sealed'].every(id => V.records.filter(r => r.piece === id).length === 1));

/* the yard and the trade (CARGO.md: bounded by racks and beds) */
const Y = F.yard();
T.ok('the yard: ' + Y.stockKg + ' kg on its racks, the wagon ' + Y.wagonKg + ' kg in a ' + F.YARD.wagon.bedKg + ' kg bed', Y.ok && Y.wagonKg <= F.YARD.wagon.bedKg);
T.neg('a stack over its rack is caught', y => y.ok, F.yard(Object.assign({}, F.YARD, { stacks: [130] })), Y);
const R = F.trade();
T.ok('a year: ' + Math.round(R.goodsKg / 1000) + ' t of goods in ' + R.loads.wagon + ' wagon, ' + R.loads.camel + ' camel and ' + R.loads.mule + ' mule loads',
  Object.keys(F.BEDS).every(b => R.loads[b] * F.BEDS[b] >= R.goodsKg * { wagon: .6, camel: .3, mule: .1 }[b]));

/* determinism */
T.ok('the same village twice', JSON.stringify(F.village()) === JSON.stringify(V));
T.done();
