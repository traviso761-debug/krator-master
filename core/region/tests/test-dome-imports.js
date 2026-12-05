// node core/region/tests/test-dome-imports.js -- the Pleasure Dome's imports arrive (the Sim master, 2026-12-04, the owner's
// handover of the peer check's one run flag): the south region (SOUTH_JOIN, as tools/peer_check.js runs it) for a year.
// The chain was broken four ways: the West Rift's join dropped the Dalab gateway's pool behind Shelf (no wine or pearls for
// the Great Caravan), a town stored only grain at the year's opening (cacao and silk come after the fall), the capital
// asked its roads for the Dome's goods only by hand-set floors, and the Dome's road had no list of its own (its stores went
// back up to the capital). Each check has its negative. About fifteen minutes (a year of the south).
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..', '..');
const T = require(path.join(ROOT, 'tools', 'ktest.js'))(__filename);
const PC = require(path.join(ROOT, 'tools', 'peer_check.js'));
const rd = p => fs.readFileSync(path.join(ROOT, p), 'utf8');
global.window = global;
const H = { TUNE: { sim: {} } }, R = PC.REGIONS.south;
R.pre().forEach(f => vm.runInThisContext(rd(f), { filename: f })); KREGION.use(H); R.post.forEach(f => vm.runInThisContext(rd(f), { filename: f }));
const V = R.valley(), clone = o => JSON.parse(JSON.stringify(o)), byId = (L, id) => L.find(x => x.id === id);
const DOME = 'xan.dome', CAP = 's57bkv9741', E = JSON.parse(rd('core/simulation/params/params.json')).params['economy.food_energy'].value;
const dome = byId(V.settlements, DOME), made = s => { const m = {}; (s.works || []).forEach(w => (w.batch ? Object.keys(w.batch.out || {}) : w.out || []).forEach(g => { m[g] = 1; })); return m; };
const imports = Object.keys(dome.eats).filter(g => !made(dome)[g] && g !== 'grain' && g !== 'fish' && g !== 'fruit' && g !== 'salt' && g !== 'tea' && g !== 'saffron');

/* 1. Shelf holds what the Dalab heartland behind it sends and Shelf does not make (the gateway's pool) */
const shelfHolds = L => { const sh = byId(L, 'dalab.shelf'); return !!sh && ['wine', 'pearls'].every(g => (sh.start || {})[g] > 0); };
T.ok('Shelf, where the Dalab gateway stood, holds the heartland\'s wine and pearls for the Great Caravan', shelfHolds(V.settlements),
  JSON.stringify(Object.fromEntries(['wine', 'pearls'].map(g => [g, (byId(V.settlements, 'dalab.shelf').start || {})[g]]))));
T.neg('a Shelf without the pool (the join before 2026-12-04) is caught', shelfHolds,
  (() => { const L = clone(V.settlements); const sh = byId(L, 'dalab.shelf'); delete sh.start.wine; delete sh.start.pearls; return L; })(), V.settlements);

/* 2. no road loads the Dome's stores back out: a stop with no goods list loads every good */
const noBackflow = L => L.filter(r => (r.stops || [r.from, r.to]).indexOf(DOME) >= 0 && r.goods).every(r => Array.isArray(r.goods[DOME]));
T.ok('every road at the Dome lists what the Dome sends (nothing): its stores stay', noBackflow(V.roads));
T.neg('the Dome\'s road with no list of its own (before 2026-12-04) is caught', noBackflow,
  (() => { const L = clone(V.roads); delete byId(L, 'road.er-dome').goods[DOME]; return L; })(), V.roads);

/* 3. the capital asks its roads for what it and the towns it feeds eat */
const wantOf = g => V.settlements.filter(s => s.id === CAP || s.feeder === CAP).reduce((n, s) => n + ((s.eats || {})[g] || 0) * s.people, 0);
const asks = L => { const cg = byId(L, 'caravan.great'); return ['wine', 'pearls'].every(g => (((cg.expect || {})[CAP] || {})[g] || 0) >= wantOf(g) - 1e-9); };
T.ok('the Great Caravan carries the capital\'s and its fed towns\' wine and pearls (wine ' + wantOf('wine').toFixed(2) + ' a day)', asks(V.roads));
T.neg('the hand-set floor (wine 3 a day against the Dome\'s 5.7) is caught', asks,
  (() => { const L = clone(V.roads); byId(L, 'caravan.great').expect[CAP].wine = 3; return L; })(), V.roads);

/* 4. a year: each good the Dome eats and does not make lands at the Dome, and it meets its food */
H.simValley(V); H.valleyRun(365 * 1440, 60);
const BK = H.valleyBooks().towns, B = BK[DOME], TR = SIM.tradeReport(), capShort = imports.filter(g => ((BK[CAP].hungry || {})[g] || 0) > 0);   /* a good the capital itself goes short of is a supply question (honey, short across the region), not a broken chain: named, not required */
const arrive = (landed, b) => { const got = (landed || {})['s57bkv9741>' + DOME] || {}; let e = 0, m = 0;
  Object.keys(b.eaten).forEach(g => { if (E[g] > 0) e += b.eaten[g] * E[g]; }); Object.keys(b.hungry || {}).forEach(g => { if (E[g] > 0) m += b.hungry[g] * E[g]; });
  const missing = imports.filter(g => !(got[g] > 0) && capShort.indexOf(g) < 0), met = e / (e + m);
  return { ok: !missing.length && met >= 0.95, missing, met, got }; };
const A = arrive((TR['road.er-dome'] || {}).landed, B);
T.ok('a year: the Dome\'s imports (' + imports.join(', ') + ') each land at the Dome, and it meets ' + (100 * A.met).toFixed(1) + '% of its food',
  A.ok, 'landed ' + JSON.stringify(A.got) + (A.missing.length ? '; never landed: ' + A.missing.join(', ') : '') + (capShort.length ? '; short at the capital itself (supply, not the chain): ' + capShort.join(', ') : ''));
T.neg('a year in which the wine never lands is caught', x => arrive(x, B).ok,
  (() => { const L = clone((TR['road.er-dome'] || {}).landed || {}); delete (L['s57bkv9741>' + DOME] || {}).wine; return L; })(), (TR['road.er-dome'] || {}).landed);
T.done();
