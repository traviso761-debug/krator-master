#!/usr/bin/env node
/* core/hall/test-hall-plan.js: a programme set out as a building, laid out and lit (20, 30, 40: KHALL.setOut, layout, lights,
   spec; H1-H3 of core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md), and the reuse frame on the two Ancient shells.
   Every trade at every rank, every tradition as a lodge and a hall and every bourse, over N seeds (default 12), through a
   plain spec that builds new and one that reuses: every rule of the plan holds, every room takes what it is counted to hold,
   every room has a lamp; the three frames all occur. The shells are the ones kits/interiors/sets/iziz-ancient.js measures
   (WATCH, RELIQ): floors, outlines and doors held together here. The three kits' specs (Xanadu, Iziz, the Republic) name
   catalog pieces that exist. Negatives, each a fault and its fix.
     node core/hall/test-hall-plan.js [N]  */
'use strict';
const path = require('path'), fs = require('fs'), vm = require('vm');
const T = require('../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..');
const K = require('./index.js');
global.KHALL = K;
const N = +process.argv[2] || 12, seedOf = i => 7919 * (i + 1);
const NEW = K.spec({ name: 'TNEW', kitId: 't-new', culture: 'iziz', reuse: false, pieces: {} });
const RE = K.spec({ name: 'TRE', kitId: 't-re', culture: 'iziz', reuse: true, pieces: {} });
const faults = (E, H) => { const L = E.layout(H); return E.validate(H).concat(E.layoutFaults(H, L), E.lightFaults(H, E.lights(H, L), L)); };
const all = [];
for (let i = 0; i < N; i++) {
  for (const trade of Object.keys(K.TRADES)) for (const rank of Object.keys(K.RANKS)) all.push({ kind: 'guild', trade, rank, seed: seedOf(i) });
  for (const tradition of Object.keys(K.TRADITIONS)) for (const rank of ['lodge', 'hall']) all.push({ kind: 'company', tradition, rank, seed: seedOf(i), atm: 1.5 });
}
for (const B of K.BOURSES) all.push({ kind: 'bourse', bourse: B.id });

for (const [E, name] of [[NEW, 'a kit that builds new'], [RE, 'a kit that reuses']]) {
  const bad = [], frames = {}; let n = 0;
  for (const o of all) { const H = E.hall(o), f = faults(E, H); n++; frames[H.frame.kind] = (frames[H.frame.kind] || 0) + 1; if (f.length && bad.length < 5) bad.push(H.id + ': ' + f[0]); }
  T.ok(name + ': every hall keeps every rule, holds what it counts and is lit (' + n + ' halls, ' + JSON.stringify(frames) + ')', bad.length === 0, bad.join(' | '));
  T.ok(name + ': ' + (E === RE ? 'the three frames all occur' : 'no hall is fitted into a shell'), frames.hallyard > 0 && frames.court > 0 && (E === RE ? frames.reuse > 0 : !frames.reuse));
}
{ const a = RE.hall({ kind: 'bourse', bourse: 'iziz-watch' }), b = RE.hall({ kind: 'bourse', bourse: 'iziz-watch' });
  T.ok('a record is plain data, the same twice', JSON.stringify(a) === JSON.stringify(b) && JSON.stringify(a).indexOf('NaN') < 0); }

/* the shells against the interiors set that measured them */
{ let got = null; const any = () => new Proxy(function () {}, { get: (t, k) => k === Symbol.toPrimitive ? () => 0 : any(), apply: () => any() });
  const IX = { sets: new Proxy({ add: o => { got = o; } }, { get: (t, k) => k in t ? t[k] : any() }) };
  vm.runInNewContext(fs.readFileSync(path.join(ROOT, 'kits', 'interiors', 'sets', 'iziz-ancient.js'), 'utf8'), { KratorInteriors: IX, Math });
  for (const [id, key] of [['police_station', 'anc_mercenary_ix'], ['laboratory', 'anc_salvagers_ix']]) {
    const S = K.SHELLS[id], W = got.items.find(i => i.key === key).tower, bad = [];
    T.ok(id + ': the plan it replaces is the interiors set\'s ' + key, S.plan === key);
    if (W.levels.length !== S.levels.length) bad.push(W.levels.length + ' floors there, ' + S.levels.length + ' here');
    W.levels.forEach((l, i) => { const q = S.levels[i]; if (!q || Math.abs(l.y - q.y) > .001 || Math.abs(l.h - q.h) > .001) bad.push('floor ' + l.id + ': y ' + l.y + ' h ' + l.h);
      /* every point of the set's outline is on this floor's skin line: just inside at 1 cm in, outside at 6 cm out */
      for (const p of l.outline) { const r = Math.hypot(p[0], p[1]), u = [p[0] / r, p[1] / r];
        if (!S.inside(i, u[0] * (r - .01), u[1] * (r - .01)) || S.inside(i, u[0] * (r + .06), u[1] * (r + .06))) { bad.push('floor ' + l.id + ': outline off at ' + p); break; } } });
    if (Math.hypot(W.door.x - S.door.x, W.door.z - S.door.z) > .02 || Math.abs(W.door.w - S.door.w) > .001) bad.push('door ' + JSON.stringify(W.door) + ' / ' + JSON.stringify(S.door));
    T.ok(id + ': floors, outlines and door are the interiors set\'s', bad.length === 0, bad.join(' | '));
  } }

/* the reuse frame */
const watch = RE.hall({ kind: 'bourse', bourse: 'iziz-watch' }), reliq = RE.hall({ kind: 'guild', trade: 'salvagers', rank: 'hall', seed: 7919 });
const comp = RE.hall({ kind: 'company', tradition: 'MC-02', rank: 'hall', seed: 7919, reuse: true });
T.ok('the Watch is in the police station, the Reliquary in the laboratory', watch.frame.kind === 'reuse' && watch.frame.shell.id === 'police_station' && reliq.frame.shell.id === 'laboratory' && comp.frame.shell.id === 'police_station');
T.ok('the Watch: public rooms on the ground floor, the stabling outside the shell', ['floor', 'tavern', 'notary'].every(id => { const q = watch.frame.rooms.find(r => r.id === id); return q && q.range === 'shell' && q.level === 0; })
  && watch.frame.rooms.find(r => r.id === 'stabling').range !== 'shell');
T.ok('the Watch\'s own company: the cells kept in the station, the walker in the vehicle wing, the barracks built on (the floors are too low for it)',
  comp.frame.rooms.find(r => r.id === 'cells').range === 'shell' && comp.frame.rooms.find(r => r.id === 'cells').level === 0 && comp.frame.rooms.find(r => r.id === 'walkerbay').range === 'wing'
  && /^added/.test(comp.frame.rooms.find(r => r.id === 'barracks').range) && comp.frame.shell.overflow.indexOf('barracks') >= 0);
T.ok('the Reliquary: three floors used, the sealed store 6 m clear behind', new Set(reliq.frame.rooms.filter(r => r.range === 'shell').map(r => r.level)).size === 3
  && reliq.frame.rooms.filter(r => r.id !== 'sealed').every(r => K.rectGap(reliq.frame.rooms.find(q => q.id === 'sealed'), r) >= 6 - .02));
T.ok('a shell\'s stair is at the back of its passage, on every floor', [watch, reliq].every(H => { const F = H.frame, S = F.shell; return F.stair.core && F.stair.x0 === S.passage.x0 && F.stair.z0 >= S.passage.z0 - .01
  && S.bays.every((q, lv) => q.rows.indexOf(Math.round(F.stair.z0 / S.bay)) >= 0); }));
T.ok('a kit that cannot reuse sets the Watch out new-built and says what is owed', (() => { const H = NEW.hall({ kind: 'bourse', bourse: 'iziz-watch' }); return H.frame.kind !== 'reuse' && !H.frame.shell && /police/.test(H.frame.reuseOwed); })());
const twist = (H, fn) => { const C = JSON.parse(JSON.stringify(H)); fn(C); return C; }, sound = H => RE.validate(H).length === 0;
T.neg('a room pushed through the shell\'s skin is caught', sound, twist(reliq, H => { const q = H.frame.rooms.find(r => r.range === 'shell'); if (q.x0 < 0) q.x0 -= 30; else q.x1 += 30; }), reliq);
T.neg('a room across the passage is caught', sound, twist(watch, H => { const q = H.frame.rooms.find(r => r.range === 'shell'); if (q.x0 < 0) q.x1 = 1.5; else q.x0 = -1.5; }), watch);
T.neg('a room off the bays is caught', sound, twist(watch, H => { const q = H.frame.rooms.find(r => r.range === 'shell'); q.z0 += .7; q.z1 += .7; }), watch);
T.neg('a room on a floor the shell lacks is caught', sound, twist(watch, H => { H.frame.rooms.find(r => r.range === 'shell').level = 5; }), watch);
T.neg('a yard smaller than the programme asks is caught', sound, twist(reliq, H => { H.frame.courtFree = 10; H.frame.court.z0 = H.frame.court.z1 - 1; }), reliq);
T.neg('rooms that overlap are caught', sound, twist(watch, H => { const R = H.frame.rooms.filter(r => r.range === 'shell' && r.level === 0); Object.assign(R[1], { x0: R[0].x0, x1: R[0].x1, z0: R[0].z0, z1: R[0].z1 }); }), watch);

/* the three kits' specs */
for (const [file, cat, name] of [['kits/xanadu/extra/88za-xh-hall-record.js', ['xanadu'], 'Xanadu'], ['kits/iziz-vernacular/extra/87hr-iz-hall-record.js', ['iziz'], 'the Iziz Vernacular'],
  ['kits/highlands/extra/87hr-rep-hall-record.js', ['republican'], 'the Republic']]) {
  const E = require(path.join(ROOT, file)), src = cat.map(c => fs.readFileSync(path.join(ROOT, 'kits', 'catalog', 'krator-master-furniture-' + c + '.js'), 'utf8')).join('\n');
  /* a key written out, or made from a table of names (xanadu_trade_<name>: the catalog's Xanadu trades) */
  const miss = Object.keys(E.spec.pieces).filter(r => { const k = E.spec.pieces[r].key; return src.indexOf('\'' + k + '\'') < 0 && !new RegExp('\\b' + k.replace(/^[a-z]+_(common|trade|court|works)_/, '') + '\\s*:').test(src); });
  T.ok(name + ': every piece its spec names is in the catalog', miss.length === 0, miss.join(', '));
  const bad = []; let n = 0;
  for (let i = 0; i < Math.min(N, 6); i++) { for (const trade of Object.keys(K.TRADES)) { if ((K.TRADES[trade].cultures || []).indexOf(E.spec.culture) < 0) continue;
      for (const rank of Object.keys(K.RANKS)) { const H = E.hall({ kind: 'guild', trade, rank, seed: seedOf(i) }), f = faults(E, H); n++; if (f.length && bad.length < 4) bad.push(H.id + ': ' + f[0]); } }
    for (const tradition of Object.keys(K.TRADITIONS)) for (const rank of ['lodge', 'hall']) { const H = E.hall({ kind: 'company', tradition, rank, seed: seedOf(i), atm: 1.5 }), f = faults(E, H); n++; if (f.length && bad.length < 4) bad.push(H.id + ': ' + f[0]); } }
  T.ok(name + ': its guilds\' halls and every tradition\'s it may host keep every rule with its catalog pieces (' + n + ' halls)', bad.length === 0, bad.join(' | '));
}
T.done();
