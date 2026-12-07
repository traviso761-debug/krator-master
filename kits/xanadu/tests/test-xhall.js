#!/usr/bin/env node
/* kits/xanadu/tests/test-xhall.js: Xanadu's guild halls and mercenary halls (extra/88za XHALL, 88zb its layout and lights;
   steps H1 and H2 of core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md). Over N seeds (default 40) every Xanadu guild at every
   rank, every mercenary tradition as a lodge and a hall, and the ten bourses: the record is plain data, the same for the same
   seed, and keeps every rule (every programme room set out once and big enough, none overlapping, what must stand apart
   standing apart, the gate, the yard, a flight to the rooms upstairs); every room takes what it is counted to hold (the
   layout: a seat a member, a bed a sleeper, a rack six loadouts, a stall a mount); every room has a lamp. Negatives.
     node kits/xanadu/tests/test-xhall.js [N]  */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.KHALL = require(path.join(ROOT, 'core', 'hall', '10-core-hall.js'));
const X = require(path.join(__dirname, '..', 'extra', '88zb-xh-hall-layout.js'));
const N = +process.argv[2] || 40, seedOf = i => 7919 * (i + 1);
const GUILDS = ['goldsmiths', 'alchemists', 'masons', 'farmers', 'miners', 'spicers'];
const all = o => X.validate(o.H || (o.H = X.hall(o))).concat(X.layoutFaults(o.H)).concat(X.lightFaults(o.H));

for (const rank of ['lodge', 'hall', 'great']) {
  const bad = []; let n = 0, items = 0;
  for (const trade of GUILDS) for (let i = 0; i < N; i++) {
    const o = { kind: 'guild', trade, rank, seed: seedOf(i) }, f = all(o); n++; items += X.layout(o.H).items.length;
    if (f.length && bad.length < 5) bad.push(trade + ' ' + i + ': ' + f[0]);
    if (i < 4 && JSON.stringify(o.H) !== JSON.stringify(X.hall({ kind: 'guild', trade, rank, seed: seedOf(i) }))) bad.push(trade + ' ' + i + ': not the same twice');
  }
  T.ok('the six guilds, ' + rank + ': set out, laid out and lit, every rule kept (' + n + ' halls, ' + items + ' things set down)', bad.length === 0, bad.join(' | '));
}
for (const rank of ['lodge', 'hall']) {
  const bad = []; let n = 0;
  for (const c of Object.keys(KHALL.TRADITIONS)) for (let i = 0; i < N; i++) { const o = { kind: 'company', tradition: c, rank, seed: seedOf(i), atm: 1.5 }, f = all(o); n++; if (f.length && bad.length < 5) bad.push(c + ' ' + i + ': ' + f[0]); }
  T.ok('the twelve traditions, ' + rank + ': set out, laid out and lit, every rule kept (' + n + ' halls)', bad.length === 0, bad.join(' | '));
}
T.ok('the ten bourses: set out, laid out and lit', KHALL.BOURSES.every(B => all({ kind: 'bourse', bourse: B.id }).length === 0), KHALL.BOURSES.map(B => B.id + ': ' + all({ kind: 'bourse', bourse: B.id }).join('; ')).filter(s => !/: $/.test(s)).join(' | '));

const gh = X.hall({ kind: 'guild', trade: 'masons', rank: 'hall', seed: 5 }), gg = X.hall({ kind: 'guild', trade: 'goldsmiths', rank: 'great', seed: 5 }), al = X.hall({ kind: 'guild', trade: 'alchemists', rank: 'hall', seed: 5 });
const ch = X.hall({ kind: 'company', tradition: 'MC-03', rank: 'hall', seed: 5 }), gi = X.hall({ kind: 'company', tradition: 'MC-05', rank: 'hall', seed: 5 }), bo = X.hall({ kind: 'bourse', bourse: 'two-horns-courts' });
T.ok('a town guild\'s hall is a hall and a yard, a great hall and a company\'s hall ranges round a court', gh.frame.kind === 'hallyard' && gg.frame.kind === 'court' && ch.frame.kind === 'court' && bo.frame.kind === 'court'
  && X.hall({ kind: 'company', tradition: 'MC-03', rank: 'lodge', seed: 5 }).frame.kind === 'hallyard');
T.ok('the members\' hall is upstairs, the counting room and strongroom on the street, a flight and a gallery to the hall', (() => { const R = id => gh.frame.rooms.find(q => q.id === id);
  return R('hall').level === 1 && R('counting').level === 0 && R('counting').range === 'front' && R('strongroom').range === 'front' && gh.frame.stair && gh.frame.gallery && gh.frame.stair.y1 === R('hall').y; })());
T.ok('the Alchemists\' still house stands 12 m clear of every other room', (() => { const s = al.frame.rooms.find(q => q.id === 'stillhouse'); return s.apart === 12 && al.frame.rooms.every(q => q === s || X.rectGap(s, q) >= 12 - .02); })());
T.ok('the gate takes the trade\'s cart, and the walker where a company keeps one', gh.frame.gate.w >= gh.frame.prog.yard.gate - .01 && X.hall({ kind: 'company', tradition: 'MC-02', rank: 'hall', seed: 5 }).frame.gate.w >= 5.5 - .01);
T.ok('a Giant company\'s storeys, doors and beds are Giants\'', (() => { const b = gi.frame.rooms.find(q => q.id === 'barracks'), beds = X.layout(gi).items.filter(i => i.room === 'barracks' && i.block === 'bed');
  return gi.frame.heights.h0 >= 7 && b.h >= 5.2 && beds.length === gi.frame.prog.counts.unit && Math.max(beds[0].w, beds[0].d) >= 4; })());
T.ok('every seat, bed and rack the programme counts is set down', (() => { const L = X.layout(ch), P = ch.frame.prog, n = P.counts.unit, c = L.counts;
  return c.barracks.beds >= n && c.armoury.racks >= n && c.mess.seats >= Math.ceil(n / 2) && L.items.filter(i => i.room === 'barracks' && i.key === 'xanadu_trade_bunk').length === Math.ceil(n / 2); })());
T.ok('the Two Horns muster court is the scope\'s: the Watch and the rifle-banners pitch there, a booth a band', bo.frame.prog.bands.join() === 'MC-02,MC-03' && X.layout(bo).counts.floor.booths === 4 && bo.frame.prog.place === 'Strongbow and Qiblai');
T.ok('a programme that asks for an Ancient shell says the reuse is owed', X.hall({ kind: 'bourse', bourse: 'iziz-watch' }).frame.reuseOwed != null && gh.frame.reuseOwed == null);
T.ok('the lights are in the temples\' shape: a lamp in every room, two lanterns at the gate by night', (() => { const Li = X.lights(gh); return Li.hall.length >= gh.frame.rooms.length && Li.outside.length === 2 && Li.outside.every(l => l.when === 'night')
  && Li.hall.every(l => l.id && l.kind && l.src && typeof l.power === 'number' && l.when === 'always'); })());
T.ok('a text plan names every range and room', (() => { const s = X.text(gg); return gg.frame.rooms.every(q => s.indexOf(q.name) >= 0) && gg.frame.ranges.every(g => s.indexOf(g.id) >= 0); })());

/* negatives */
const fresh = () => X.hall({ kind: 'guild', trade: 'alchemists', rank: 'hall', seed: 21 }), sound = H => X.validate(H).length === 0, laid = H => X.layoutFaults(H).length === 0;
const faulty = (H, f) => { f(H); return H; }, R = (H, id) => H.frame.rooms.find(q => q.id === id);
T.neg('a room set out smaller than its programme is caught', sound, faulty(fresh(), H => { const q = R(H, 'hall'); q.x1 = q.x0 + 2; q.area = 2 * (q.z1 - q.z0); }), fresh());
T.neg('two rooms on one floor in one place are caught', sound, faulty(fresh(), H => { const a = R(H, 'counting'), b = R(H, 'strongroom'); b.x0 = a.x0; b.x1 = a.x1; b.z0 = a.z0; b.z1 = a.z1; }), fresh());
T.neg('a still house moved against the hall is caught', sound, faulty(fresh(), H => { const q = R(H, 'stillhouse'), d = H.frame.court.z0 - q.z1 - 1; q.z0 += d; q.z1 += d; const g = H.frame.ranges.find(r => r.id === q.range); g.z0 += d; g.z1 += d; }), fresh());
T.neg('a room left out is caught', sound, faulty(fresh(), H => { H.frame.rooms = H.frame.rooms.filter(q => q.id !== 'loft'); }), fresh());
T.neg('a gate narrower than the cart is caught', sound, faulty(fresh(), H => { H.frame.gate.w = 2; }), fresh());
T.neg('rooms upstairs with no flight are caught', sound, faulty(fresh(), H => { H.frame.stair = null; }), fresh());
T.neg('a loft too small for its bunks is caught by the layout', laid, faulty(fresh(), H => { const q = R(H, 'loft'); if (q.x1 - q.x0 > q.z1 - q.z0) q.x1 = q.x0 + 3; else q.z1 = q.z0 + 3; }), fresh());
T.done();
