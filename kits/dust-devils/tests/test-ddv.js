#!/usr/bin/env node
/* Dust-Devils record test (kits/dust-devils/PLAN.md, step DD0) on tools/ktest.js. Every piece keeps its rules and no opening is a
   void; the shared outlaw HQ (core/camp 52) lays the band's camp on both seasonal canyon sites over 10,000 worlds and every stage
   with no fault: every required slot filled by a kit piece, the beds, mounts and cells enough for the census, every lot apart, the
   tinajas holding the store's water, the followers about 30%, the hazards past their gap; the sub-camp row is opt-in; negatives,
   each a fault caught and its fix passed. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
global.window = global;
load('core/rand/08-core-rand.js'); load('core/space/20-core-space.js');
fs.readdirSync(path.join(ROOT, 'core', 'camp')).filter(f => /^\d\d-camp-.*\.js$/.test(f)).sort().forEach(f => load('core/camp/' + f));
const rows0 = JSON.stringify(Object.keys(KCAMP.CULTURES));
load('kits/dust-devils/src/30-ddv-record.js');
const F = DDVFIX;

/* the pieces */
T.ok('fourteen pieces, each keeping its rules', F.ids.length === 14 && F.ids.every(id => !F.check(id).length), F.ids.map(id => F.check(id).join(';')).filter(Boolean).join(' | '));
T.ok('every lived-in piece gives an item whose rooms each have a door', F.ids.filter(id => F.PIECES[id].room).every(id => { const it = F.item(id); return it && it.rooms.length && it.rooms.every(r => r.doors.length === 1); }));
T.ok('the open pieces give no item', F.ids.filter(id => !F.PIECES[id].room).every(id => F.item(id) === null));
T.ok('the lodge has a cell a lattice door', F.item('lodge').rooms.length === F.PIECES.lodge.cells && F.PIECES.lodge.openings.filter(o => o.closer === 'lattice').length === F.PIECES.lodge.cells);
T.ok('one tinaja holds a fortnight of water for the established band (CARGO rule: the bowl filled to 85% of its depth)', F.tinajaKg() > 120 * 10 * 14, F.tinajaKg() + ' kg');

/* the opening rule (no black void doors or windows, Travis 2026-12-10) */
const voided = Object.assign({}, F.PIECES.wickiup, { openings: [{ at: 'door', closer: null }, { at: 'smoke', closer: 'flap' }] });
T.neg('a wickiup whose door has no closer fails the opening rule', P => F.openings(P).length === 0, voided, F.PIECES.wickiup);
const odd = Object.assign({}, F.PIECES.trade, { openings: [{ at: 'vent', closer: 'glass-less hole' }] });
T.neg('a closer not on the list fails it too', P => F.openings(P).length === 0, odd, F.PIECES.trade);

/* the HQ over many worlds, both seasons, every stage */
const STAGES = ['foothold', 'established', 'surge', 'shattered'], E = [];
let n = 0, minF = 1, maxF = 0;
for (let w = 0; w < 10000; w++) {
  const season = w % 2 ? 'winter' : 'summer', stage = STAGES[(w >> 1) % 4], rec = F.hq({ world: w, season, stage });
  if (rec.error) { E.push(w + ' ' + season + ' ' + stage + ': ' + rec.error); continue; }
  n++;
  const P = F.plan(rec), by = {};
  for (const p of P.pieces) by[p.slot] = (by[p.slot] || 0) + 1;
  for (const k of KCAMP.outlawHQ.REQUIRED) if (!by[k]) E.push(w + ' ' + stage + ': ' + k + ' has no piece');
  const s = k => rec.slots.find(q => q.kind === k);
  if (by.beds * F.TUNE.bedsPer < s('beds').need.beds) E.push(w + ': beds ' + by.beds * F.TUNE.bedsPer + ' < ' + s('beds').need.beds);
  if (by.mounts * F.TUNE.mountsPerRemuda < s('mounts').need.mounts) E.push(w + ': mounts');
  if (by.cages * F.PIECES.lodge.cells * F.TUNE.captivesPerCell < s('cages').need.captives) E.push(w + ': cells');
  const ov = F.overlaps(P); if (ov.length) E.push(w + ' ' + stage + ': overlap ' + ov[0]);
  if (!F.tinajaHolds(rec).ok) E.push(w + ': the tinajas hold ' + JSON.stringify(F.tinajaHolds(rec)));
  /* hazards: the roasting pit and the forge are a fume gap from the beds along the spine */
  const sp = id => P.spine.find(q => q.id === id), beds = sp(s('beds').id);
  for (const k of ['forge', 'ddv_roastpit']) { const h = sp(s(k).id); if (h && beds && Math.max(h.s0 - beds.s1, beds.s0 - h.s1) < 20 - 1e-6) E.push(w + ': ' + k + ' within 20 m of the beds'); }
  if (stage !== 'shattered') { const f = rec.census.roles.followers / rec.census.total; minF = Math.min(minF, f); maxF = Math.max(maxF, f); }
  else if (rec.census.total !== 0) E.push(w + ': a shattered camp with people');
}
T.ok('10,000 worlds, both seasons, every stage: the HQ lays with every required slot a kit piece, enough beds, mounts and cells, no lot over another, water held, the hazards past their gap',
  n === 10000 && !E.length, n + ' laid; ' + E.slice(0, 5).join(' | '));
T.ok('followers about 30% of the band (28-32%)', minF > .28 && maxF < .32, minF.toFixed(3) + '-' + maxF.toFixed(3));
T.ok('the same world lays the same camp (seeded by id, not by draw count)', JSON.stringify(F.plan(F.hq({ world: 7 }))) === JSON.stringify(F.plan(F.hq({ world: 7 }))));
T.ok('summer and winter are different ground', F.SITES.summer.px.join() !== F.SITES.winter.px.join());
const tight = { pieces: [{ id: 'a', x: 0, z: 0, w: 6, d: 6 }, { id: 'b', x: 2, z: 0, w: 6, d: 6 }] }, apart = { pieces: [{ id: 'a', x: 0, z: 0, w: 6, d: 6 }, { id: 'b', x: 9, z: 0, w: 6, d: 6 }] };
T.neg('two lots on each other are caught', P => F.overlaps(P).length === 0, tight, apart);
T.neg('a band too big for its pools is caught', rec => F.tinajaHolds(rec).ok,
  { slots: [{ kind: 'store', need: { goods: [{ good: 'water', kg: 1e9 }] } }] }, { slots: [{ kind: 'store', need: { goods: [{ good: 'water', kg: 1e4 }] } }] });

/* opt-in: loading the record adds no KCAMP row */
T.ok('the record adds no KCAMP.CULTURES row', JSON.stringify(Object.keys(KCAMP.CULTURES)) === rows0);

/* the sub-camp row: opt-in, registered from the kit; every camp hides with its band of 12-30 */
const census0 = JSON.stringify(KCAMP.census({ id: 'band-1', world: 1, culture: 'outlaw', program: KCAMP.CULTURES.outlaw.program }));
load('kits/dust-devils/src/88t-ddv-camp.js');
T.ok('loading the sub-camp row adds only dust_devils and moves no outlaw census', JSON.stringify(Object.keys(KCAMP.CULTURES)) === JSON.stringify(JSON.parse(rows0).concat('dust_devils')) &&
  JSON.stringify(KCAMP.census({ id: 'band-1', world: 1, culture: 'outlaw', program: KCAMP.CULTURES.outlaw.program })) === census0);
const valley = (x, z) => { const a = Math.abs(x); return a <= 250 ? 0.0025 * a * a : Math.max(36, 156.25 - 0.8 * (a - 250)); };
const road = [[0, -400], [0, 400]], cover = (x, z) => Math.hypot(x - 150, z - 100) < 15 ? 1 : 0;
const sb = [], pops = [];
for (let w = 0; w < 60; w++) { const C = DDVCAMP.subCamp({ id: 'ddv-sub-' + w, world: w, road, ground: { h: valley, ok: () => true }, cover, box: { x0: 40, z0: -300, x1: 420, z1: 300 }, water: [{ x: 300, z: 0 }] });
  if (C.error) { sb.push(w + ': ' + C.error); continue; } pops.push(C.census.pop);
  if (!C.herd || C.herd.x == null || typeof C.herd.water !== 'object') sb.push(w + ': no herd at water');
  if ((C.camp.records || []).some(t => !DDVCAMP.TENT_PIECE[t.key])) sb.push(w + ': a tent with no piece'); }
T.ok('every sub-camp hides with its band of 12-30, its remuda watered, each tent a kit piece (60 worlds)',
  !sb.length && pops.length === 60 && pops.every(p => p >= 12 && p <= 30), sb.slice(0, 4).join(' | ') || 'pop ' + Math.min(...pops) + '-' + Math.max(...pops));
T.done();
