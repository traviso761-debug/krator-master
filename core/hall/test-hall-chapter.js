#!/usr/bin/env node
/* core/hall/test-hall-chapter.js: the Order of Historians' chapterhouses as programmes (60-core-hall-chapter.js; C0 of
   core/hall/PLAN-CHAPTERHOUSES.md). Every node that is built in the common form is sound; every rank over a sweep of headcounts
   is sound; the same twice; the nodes that are not chapterhouses (Qiblai's spoke, the monasteries, the ruins) are refused.
   Negatives, each a fault and its fix.
     node core/hall/test-hall-chapter.js  */
'use strict';
const T = require('../../tools/ktest.js')(__filename);
const K = require('./index.js');
const build = K.CHAPTERS.filter(c => c.status === 'build' && K.CHAPTER_RANKS[c.rank]);
{ const bad = []; for (const c of build) { const P = K.chapter({ node: c.node }), f = K.validate(P); if (f.length) bad.push(c.node + ': ' + f[0]); }
  T.ok('every chapterhouse of the common form keeps every rule (' + build.length + ' nodes)', bad.length === 0, bad.join(' | ')); }
{ const bad = []; let n = 0;
  for (let m = 2; m <= 160; m++) for (const lay of [0, Math.round(m * .4), m]) { const P = K.chapter({ monks: m, lay, seed: m }); n++;
    if (P.rank !== K.chapterRank(m)) bad.push(m + ': rank ' + P.rank); const f = K.validate(P); if (f.length && bad.length < 5) bad.push(m + '/' + lay + ': ' + f[0]); }
  T.ok('every headcount from 2 to 160 monks, with and without lay brothers, keeps every rule (' + n + ' programmes)', bad.length === 0, bad.join(' | ')); }
T.ok('a programme is plain data, the same twice', JSON.stringify(K.chapter({ node: 'HM-11' })) === JSON.stringify(K.chapter({ node: 'HM-11' })));
T.ok('the nineteen houses of the network scope are all on record', ['HM-01','HM-02','HM-03','HM-04','HM-05','HM-06','HM-07','HM-08','HM-09','HM-10','HM-11','HM-12','HM-13','HM-14','HM-15','HM-16','HM-17','HM-18','HM-19']
  .every(n => K.CHAPTERS.some(c => c.node === n)));
const refused = n => { try { K.chapter({ node: n }); return false; } catch (e) { return true; } };
T.ok('Qiblai has no Order chapterhouse: its node is the spoke\'s monastery, and asking for a chapterhouse there is refused', refused('HM-03') && /not a chapterhouse/.test(K.CHAPTERS.find(c => c.node === 'HM-03').notes));
T.ok('the monasteries (Longsong, Keepwell, the High Rift) and the ruins are not chapterhouses of the common form', ['HM-01', 'HM-10', 'HM-06', 'HM-02', 'HM-19'].every(refused));
{ const I = K.chapter({ node: 'HM-11' }), by = {}; for (const r of I.rooms) by[r.id] = r;
  T.ok('Iziz: a regional chapter of 120 with its almanac room, an infirmary, a workshop and a stable', I.rank === 'regional' && by.almanac && by.almanac.own && by.infirmary && by.workshop && by.stable && by.whisper.sealed); }
{ const L = K.chapter({ node: 'HM-08b' }), by = {}; for (const r of L.rooms) by[r.id] = r;
  T.ok('a cell (the Locus desk): a reading room, no drum hall, no tower, no radio', L.rank === 'cell' && by.reading && !by.drum && !by.whisper && !L.tower); }
T.ok('Lux keeps no tower: what a visitor remembers is the gate', K.chapter({ node: 'HM-16' }).show.name === 'the parabolic gate between its pylons');
const P0 = K.chapter({ node: 'HM-13' }), sound = P => K.validate(P).length === 0, twist = fn => { const P = JSON.parse(JSON.stringify(P0)); fn(P); return P; };
T.neg('a chapter without its whisper cell is caught', sound, twist(P => { P.rooms = P.rooms.filter(r => r.id !== 'whisper'); }), P0);
T.neg('a whisper cell with a window (not sealed) is caught', sound, twist(P => { P.rooms.find(r => r.id === 'whisper').sealed = false; }), P0);
T.neg('a monk without a cot is caught', sound, twist(P => { const c = P.rooms.find(r => r.id === 'cells.1'); c.holds.cots -= 1; c.holds.sleepers -= 1; }), P0);
T.neg('too few scriptorium desks is caught', sound, twist(P => { P.rooms.find(r => r.id === 'scriptorium').holds.desks = 2; }), P0);
T.neg('a library short of its volumes is caught', sound, twist(P => { P.rooms.find(r => r.id === 'library').holds.volumes = 100; }), P0);
T.neg('a refectory that cannot feed the house is caught', sound, twist(P => { P.rooms.find(r => r.id === 'refectory').holds.sittings = 1; }), P0);
T.neg('stores short of ninety days are caught', sound, twist(P => { P.rooms.find(r => r.id === 'stores').holds.kg = 100; }), P0);
T.neg('a chapter with a regional chapter\'s infirmary is caught', sound, twist(P => { P.rooms.push({ id: 'infirmary', name: 'x', area: 10, holds: { beds: 2, sleepers: 0 } }); }), P0);
T.ok('the text plan names the tower and the sealed cell', /Tudor clustered chimney stack/.test(K.text(P0)) && /\(sealed\)/.test(K.text(P0)));
/* C1: the chapter set out (70-core-hall-chapter-plan.js), laid out and lit (30) through a kit's spec (40) */
const E = K.spec({ name: 'TCH', kitId: 't-chapter', culture: 'iziz', reuse: false, pieces: {}, emblem: { order: 0x2a56a8 } });
const full = H => { const L = E.layout(H); return E.validate(H).concat(E.layoutFaults(H, L), E.lightFaults(H, E.lights(H, L), L)); };
{ const bad = []; let n = 0; const jobs = build.map(c => ({ node: c.node }));
  for (let m = 2; m <= 160; m++) for (const lay of [0, Math.round(m * .4), m]) jobs.push({ kind: 'chapter', monks: m, lay, seed: m });
  for (const o of jobs) { const H = E.hall(o), f = full(H); n++; if (f.length && bad.length < 5) bad.push(JSON.stringify(o) + ': ' + f[0]); }
  T.ok('every chapter set out keeps every rule of the plan, holds what it counts and is lit (' + n + ' chapters)', bad.length === 0, bad.join(' | ')); }
const HI = E.hall({ node: 'HM-11' }), FI = HI.frame, CI = FI.chapter;
T.ok('the common form: gate on the street, the pool in the forecourt, the drum at the court\'s centre, the tower at the back-left corner',
  FI.kind === 'chapter' && Math.abs(FI.gate.z - FI.court.z1) < .01 && Math.abs(CI.drum.x) < .01 && Math.abs(CI.drum.z - CI.inner.cz) < .01 && CI.tower.x1 <= CI.inner.x0 + .01 && CI.tower.z1 <= CI.inner.z0 + .01);
T.ok('a regional chapter keeps its ward across a lane: the workshop and the mule stable there',
  ['workshop', 'stable'].every(id => FI.rooms.find(q => q.id === id).range === 'ward'));
T.ok('two storeys reached by a flight and a gallery; the cells upstairs', FI.storeys === 2 && FI.stair && FI.gallery && FI.rooms.filter(q => q.group === 'cells').every(q => q.level === 1));
T.ok('the rooms are dealt round the court: every range of a chapter has rooms', ['back', 'left', 'right', 'front'].every(g => E.hall({ node: 'HM-13' }).frame.rooms.some(q => q.range === g)));
const soundH = H => E.validate(H).length === 0, twistH = fn => { const H = JSON.parse(JSON.stringify(HI)); fn(H); return H; };
T.neg('a drum hall run into the galleries is caught', soundH, twistH(H => { H.frame.chapter.drum.r = H.frame.chapter.inner.x1; }), HI);
T.neg('a whisper cell moved out from under the tower is caught', soundH, twistH(H => { const w = H.frame.rooms.find(q => q.id === 'whisper'); w.range = 'back'; w.x0 += 20; w.x1 += 20; }), HI);
T.neg('a pool outside the forecourt is caught', soundH, twistH(H => { H.frame.chapter.pool.z = H.frame.court.z1 + 5; }), HI);
T.ok('a guild\'s hall is still set out as before (the chapter frame takes only chapters)', E.hall({ kind: 'guild', trade: 'farmers', rank: 'hall', seed: 3 }).frame.kind !== 'chapter');
/* the Order's furniture (KHALL.ORDER_PIECES): a chapter is laid with the Order's console and copying benches whatever its host's
   pieces; a guild's hall keeps its kit's own */
const ES = K.spec({ name: 'TS', kitId: 'ts', idHead: 'ts.', culture: 'iziz', emblem: { order: 1 }, pieces: { desk: { key: 'iziz_common_console', w: 1.4, d: .7 } } });
const orderLaid = L => L.items.some(i => i.room === 'whisper' && i.key === 'oidong_radio_console') && L.items.some(i => i.room === 'scriptorium' && i.key === 'oidong_scriptorium_bench')
  && !L.items.some(i => i.key === 'iziz_common_console');
T.neg('a chapter is laid with the Order\'s own furniture, not its host\'s (a layout with the host\'s desks is caught)', orderLaid,
  K.layout(HI, ES.spec.pieces), ES.layout(HI));
T.ok('a guild\'s hall of the same kit keeps the kit\'s desks', !ES.layout(ES.hall({ kind: 'guild', trade: 'farmers', rank: 'hall', seed: 3 })).items.some(i => /^oidong_/.test(i.key || '')));
T.done();
