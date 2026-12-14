#!/usr/bin/env node
/* Tin-Skulls wreck, fixed pieces, HQ programme and sub-camps test (kits/tin-skulls/PLAN.md, steps T3 and T5) on tools/ktest.js.
   The wreck keeps the Launch arcology's numbers; every piece keeps its rules; the shared outlaw HQ (core/camp 52) lays into the
   HQ segment's bays over many worlds and stages with no fault, one room a slot, the boss deep and the gate at the mouth, the
   cistern holding the store's water, the Declaration Post at the engines; the sub-camp row is opt-in and its camps hide, with
   two to four sand beds by the road; and negatives, each a fault caught and its fix passed. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
global.window = global;
load('core/rand/08-core-rand.js'); load('core/space/20-core-space.js');
fs.readdirSync(path.join(ROOT, 'core', 'camp')).filter(f => /^\d\d-camp-.*\.js$/.test(f)).sort().forEach(f => load('core/camp/' + f));
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
load('kits/tin-skulls/src/88p-ts-mod-record.js'); load('kits/tin-skulls/src/88q-ts-fixed-record.js');
const outlawRows = JSON.stringify(Object.keys(KCAMP.CULTURES));
const census0 = JSON.stringify(KCAMP.census({ id: 'band-1', world: 1, culture: 'outlaw', program: KCAMP.CULTURES.outlaw.program }));
load('kits/tin-skulls/src/88t-ts-camp.js'); load('kits/tin-skulls/src/88u-ts-crash-record.js');
const F = TSFIX, S = F.SEG;

/* the wreck is the measured vehicle */
T.ok('the segment is storeys 260-410 of the Launch body, its radii from 87-launch.js (116.8 -> 58 over 88-600)',
  S.L === 150 && Math.abs(S.rBack - 97.047) < .01 && Math.abs(S.rFront - 79.82) < .01 && S.slabs.length === 20, S.rBack + ' ' + S.rFront + ' ' + S.slabs.length);
T.ok('the slabs stand on the 7.4 m storey pitch', S.slabs.every((s, i) => !i || Math.abs(s.z - S.slabs[i - 1].z - 7.4) < 1e-6));
T.ok('every piece keeps its rules', F.ids.concat(F.wreckIds).every(id => !F.check(id).length), F.ids.concat(F.wreckIds).map(id => F.check(id).join(';')).filter(Boolean).join(' | '));
T.ok('the trail runs about 6 km (the crash model, 88u), the gouge at 0, the engines at its end', F.TRAIL.length > 5500 && F.TRAIL.length < 6600 && F.TRAIL.pieces.find(p => p.id === 'crater').s === 0 && F.TRAIL.pieces[F.TRAIL.pieces.length - 1].id === 'engines', F.TRAIL.length);
{const I = F.item('tsw-segment').rooms, Ic = F.item('tsw-segment', { bay3L: 'cell' }).rooms;
T.ok('the segment item: a room in each of 20 lived bays (the cage bay three cells), each door on its gangway passage, the 10 passages joined arch to arch out to the mouth',
  I.length === 30 && Ic.length === 32 && I.every(r => r.doors.length === 1) && I.filter(r => /^bay/.test(r.id)).every(r => r.doors[0].to === 'g' + r.id.match(/\d+/)[0]) &&
  I.filter(r => r.kind === 'court').map(r => r.doors[0].to).join(',') === 'street,g1,g2,g3,g4,g5,g6,g7,g8,g9', I.length + ' ' + Ic.length);}

/* the HQ programme over many worlds and stages */
const bad = [], stats = { inBays: 0, n: 0 };
for (let w = 0; w < 3000; w++) {
  const st = ['foothold', 'established', 'surge'][w % 3], r = F.hq({ id: 'bf07-' + w, world: w, stage: st });
  if (r.error) { if (bad.length < 4) bad.push(w + ': ' + r.error); continue; }
  const v = KCAMP.outlawHQ.validate(r, { shell: S.bays.map(b => ({ id: b.id, area: b.area })) });
  if (v.length && bad.length < 4) bad.push(w + ': ' + v.join('; '));
  const multi = Object.values(r.byBay).filter(a => a.length > 1);
  if (multi.length && bad.length < 4) bad.push(w + ': two slots in one bay ' + JSON.stringify(multi));
  const boss = r.slots.find(s => s.kind === 'boss'), gate = r.slots.find(s => s.kind === 'gate');
  if (!(boss.at.bay && +boss.at.bay.replace(/\D/g, '') >= 8) && bad.length < 4) bad.push(w + ': boss at ' + boss.at.bay);
  if (!(gate.at.bay && /^bay1[LR]$/.test(gate.at.bay)) && bad.length < 4) bad.push(w + ': gate at ' + gate.at.bay);
  if (!F.cisternHolds(r).ok && bad.length < 4) bad.push(w + ': cistern ' + JSON.stringify(F.cisternHolds(r)));
  if (!r.slots.filter(s => s.kind === 'fence' || s.kind === 'tribute').every(s => s.at.trail && s.at.trail.piece === 'engines') && bad.length < 4) bad.push(w + ': fence off the engines');
  stats.inBays += Object.keys(r.byBay).length; stats.n++;
}
T.ok('the HQ lays into the wreck with no fault, one room a slot, the boss deep, the gate at the mouth, the water in the cistern, the fence at the engines (3,000 worlds)',
  !bad.length, bad.join(' | ') || (stats.inBays / stats.n).toFixed(1) + ' bays a programme');
const hq = F.hq({ id: 'bf07', world: 7 });
console.log('  bf07: ' + hq.census.total + ' outlaws; ' + JSON.stringify(hq.byBay) + '; racks ' + hq.racks);

/* the sub-camps: opt-in, hidden, with their sand beds */
T.ok('loading the row adds only tinskull and moves no outlaw census', JSON.stringify(Object.keys(KCAMP.CULTURES)) === JSON.stringify(JSON.parse(outlawRows).concat('tinskull')) &&
  JSON.stringify(KCAMP.census({ id: 'band-1', world: 1, culture: 'outlaw', program: KCAMP.CULTURES.outlaw.program })) === census0);
const valley = (x, z) => { const a = Math.abs(x); return a <= 250 ? 0.0025 * a * a : Math.max(36, 156.25 - 0.8 * (a - 250)); };
const road = [[0, -400], [0, 400]], cover = (x, z) => Math.hypot(x - 150, z - 100) < 15 ? 1 : 0;
const sub = o => TSCAMP.subCamp(Object.assign({ id: 'godsgate', world: 3, road, ground: { h: valley, ok: () => true }, cover, box: { x0: 40, z0: -300, x1: 420, z1: 300 } }, o || {}));
const sb = [];let pops = [];
for (let w = 0; w < 60; w++) { const C = sub({ id: 'ts-sub-' + w, world: w });
  if (C.error) { sb.push(w + ': ' + C.error); continue; } pops.push(C.census.pop);
  if (!(C.sandbeds.length >= 2 && C.sandbeds.length <= 4)) sb.push(w + ': ' + C.sandbeds.length + ' beds');
  if (C.sandbeds.some(b => Math.abs(Math.abs(b.x) - 7) > .5)) sb.push(w + ': a bed off the road\'s shoulder');
  if (C.sandbeds.filter(b => b.role === 'harpooner').length !== 1) sb.push(w + ': harpooners');
}
T.ok('every sub-camp hides with its band of 12-30 and two to four sand beds by the road, one harpooner (60 worlds)',
  !sb.length && pops.every(p => p >= 12 && p <= 30), sb.slice(0, 4).join(' | ') || 'pop ' + Math.min(...pops) + '-' + Math.max(...pops));

/* the hull vault: households under it, every roof clear of the skin by the head room, every room with a door */
const OV = F.overhang(), OW = F.WRECK['tsw-overhang'], oi = F.item('tsw-overhang');
T.ok('the hull vault shades its households (13 or so, every roof clear of the skin, every room in the item with a door)',
  OV.homes.length >= 10 && F.check('tsw-overhang').length === 0 && oi.rooms.length >= OV.homes.length && oi.rooms.every(r => r.doors.length)
  && Math.abs(OW.apex - (OW.sag - OW.sink)) < .02 && OV.homes.every(h => Math.abs(h.x) + h.w / 2 <= OW.chord / 2),
  OV.homes.length + ' homes, ' + oi.rooms.length + ' rooms, apex ' + OW.apex + ', ' + F.check('tsw-overhang').join('; '));

/* negatives */
const withArch = r => { const k = S.arch.r; S.arch.r = r; try { return F.check('tsw-segment').length === 0; } finally { S.arch.r = k; } };
T.neg('a slab arch lower than its door fails', withArch, 2.0, S.arch.r);
const withTrail = s1 => { const p = F.TRAIL.pieces.find(q => q.id === 'engines'), k = p.s; p.s = s1; try { return F.check('declare').length === 0; } finally { p.s = k; } };
T.neg('a Declaration Post in sight of the water fails', withTrail, 1500, 6000);
const withTank = kg => { const k = F.PIECES.cistern.holdsKg; F.PIECES.cistern.holdsKg = kg; try { return F.cisternHolds(F.hq({ id: 'bf07', world: 7, stage: 'surge' })).ok; } finally { F.PIECES.cistern.holdsKg = k; } };
T.neg('a cistern smaller than the store\'s water fails (the CARGO rule)', withTank, 5000, F.PIECES.cistern.holdsKg);
const twoInOne = JSON.parse(JSON.stringify(hq)), vb = twoInOne.slots.find(s => s.kind === 'vault');
delete vb.at.bay;
T.neg('a required slot laid outside while a bay has room is caught (the shell rule)', r => KCAMP.outlawHQ.RULES.shell(r, { shell: S.bays.map(b => ({ id: b.id, area: b.area })) }).length === 0, twoInOne, hq);
T.neg('a sub-camp with no road to watch is an error, not a camp', o => !sub(o).error, { ground: { h: () => 0, ok: () => true } }, {});
const withHead = h => { const k = OW.headroom; OW.headroom = h; try { return F.check('tsw-overhang').length === 0; } finally { OW.headroom = k; } };
T.neg('a household whose roof meets the hull vault fails', withHead, 6, OW.headroom);
T.done();
