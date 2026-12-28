// node core/delve/test-delve-world.js — the ten Ancient sites across the crater (sites/32-delve-world.js) and their traps
// (core/hazard/27-core-hazard-world.js); each check with a negative. openworld/PLAN-ANCIENT-SITES-10.md.
'use strict';
const fs = require('fs'), path = require('path');
const T = require('../../tools/ktest.js')(__filename);
const C = p => path.join(__dirname, '..', p);
require(C('rand/08-core-rand.js'));
const KT = require(C('tags/50-core-tags.js')); require(C('tags/52-core-tags-vocab.js'));
for (const f of ['biome/37-core-traps.js', 'hazard/20-core-hazard.js', 'hazard/25-core-hazard-ancient.js', 'delve/20-core-delve.js'])
  eval(fs.readFileSync(C(f), 'utf8'));
const D = globalThis.KDELVE, H = globalThis.KHAZ;
const clone = o => JSON.parse(JSON.stringify(o));
const rules = a => a.fails.map(f => f.rule);
const NAMES = ['sedate', 'arrest', 'inertFlood', 'flashFire', 'foamDrone', 'tideGate', 'lineRestart', 'sledRun'];

// the opt-in fragment
eval(fs.readFileSync(C('delve/sites/32-delve-world.js'), 'utf8'));
let threw = null; try { D.SITES.world(); } catch (e) { threw = e.message; }
T.ok('without 27-core-hazard-world.js the site file refuses to build', /27-core-hazard-world/.test(threw || ''), threw);
T.neg('without the fragment KHAZ has none of its presets', o => NAMES.every(n => !o[n]), { tideGate: () => 0 }, H);
const V0 = JSON.stringify(KT.VOCAB.hazardKinds);
eval(fs.readFileSync(C('hazard/27-core-hazard-world.js'), 'utf8'));
T.ok('with it KHAZ has every preset', NAMES.every(n => typeof H[n] === 'function'), NAMES.filter(n => typeof H[n] !== 'function'));
T.ok('the fragment edits no vocabulary', JSON.stringify(KT.VOCAB.hazardKinds) === V0);

const S = D.SITES.world();
const IDS = ['as-ward', 'as-stacks', 'as-drywell', 'as-candles', 'as-pens', 'as-nest', 'as-lockup', 'as-crib', 'as-larder', 'as-rail'];
T.ok('ten sites, the plan\'s ids in its order', S.map(s => s.id).join() === IDS.join(), S.map(s => s.id));
S.forEach(s => { const a = D.audit(s); T.ok(s.id + ' passes the audit', a.ok, a.fails); });

// the points and heights read from the scale model 2026-12-15 (PLAN-ANCIENT-SITES-10.md section 1)
const PX = { 'as-ward': [660, 640, 3381], 'as-stacks': [667, 290, 6564], 'as-drywell': [870, 1040, 756], 'as-candles': [1320, 1120, 3600],
  'as-pens': [829, 961, -1503], 'as-nest': [940, 690, -988], 'as-lockup': [420, 660, 935], 'as-crib': [1095, 1010, 2540],
  'as-larder': [400, 1150, 6601], 'as-rail': [1400, 300, 2575] };
T.ok('every site stands on its planned point and height', S.every(s => s.px[0] === PX[s.id][0] && s.px[1] === PX[s.id][1] && s.elev === PX[s.id][2]));
T.ok('they lie at least 40 km apart from one another', S.every((a, i) => S.every((b, j) => i === j || Math.hypot(a.px[0] - b.px[0], a.px[1] - b.px[1]) * 2 >= 40)));
// the existing guarded and extraplanar sites (30, 31) are not touched or crowded
const OLD = [[890, 1572], [958, 1523], [1110, 1475], [1170, 1600], [1034, 1650], [1252, 1626], [1039, 1496]];
T.ok('none crowds the seven Greater Xanadu ruins (100 km)', S.every(s => OLD.every(p => Math.hypot(s.px[0] - p[0], s.px[1] - p[1]) * 2 >= 100)));
T.ok('none is extraplanar: no portal, no xp key (the owner\'s rule keeps visitors to four places)',
  S.every(s => !s.portals.length && s.guardians.every(g => g.key.indexOf('xp') !== 0)));
T.neg('an xp guardian would be caught by that check', s => s.guardians.every(g => g.key.indexOf('xp') !== 0),
  (() => { const s = clone(S[0]); s.guardians[0].key = 'xp_haloed'; return s; })(), clone(S[0]));

// the defaults the owner kept (doc "Ten more Ancient sites", 2026-12-21)
const by = id => S.find(s => s.id === id);
const dw = by('as-drywell').finds.find(f => f.id === 'dw-motor');
T.ok('the Dry Well holds a motor and no warhead', dw && !by('as-drywell').finds.some(f => /warhead|nuclear/.test(f.item)));
T.ok('the Crib makes keeper-class bots only', by('as-crib').hazards.find(h => h.id === 'cr-line').hazard.makes === 'keeper');
T.ok('the new machines are dresses of existing keys', ['foam-drone', 'hull-crawler', 'track-crawler'].every(dr =>
  S.some(s => s.guardians.some(g => g.dress === dr && D.KEYS.includes(g.key)))));

// the cargo rule: every find a mass, the Candles' fuel bounded by the tanks drawn
T.ok('every find has a mass above 0', S.every(s => s.finds.every(f => f.kg > 0)));
T.neg('a find with no mass fails the audit', s => !rules(D.audit(s)).includes('finds'),
  (() => { const s = clone(by('as-candles')); s.finds[0].kg = 0; return s; })(), clone(by('as-candles')));

// the presets
const R = KT.create({ build: 'world-traps' });
const add = (name, hz) => R.add({ 'class': 'feature', kind: 'trap', name, at: [0, 0, 0], tags: { hazard: hz } });
const tg = add('Tide', H.tideGate({ offset: 0 }));
const st = [0, 1000, 2500, 8000, 30000].map(t => H.state(tg, t));
T.ok('the tide gate warns before it floods and is dry later in its period', st[1].state === 'warn' && st.some(s => s.k === 1) && st[4].k === 0, st);
T.ok('the tide gate runs on the semidiurnal period', H.of(tg).cycle.period === 44712);
T.neg('a tide gate with no warn is a flood with no tell', h => h.cycle.warn > 0, H.tideGate({ warn: 0 }), H.tideGate({}));
const ar = H.arrest({ term: 30 * 86400 });
T.ok('an arrest holds for its term', ar.kind === 'grab' && ar.hold.term === 2592000 && ar.trigger.by === 'step');
T.neg('an arrest with no term falls back to a day, never to zero', h => h.hold.term > 0, (() => { const h = H.arrest({}); h.hold.term = 0; return h; })(), H.arrest({}));
const fl = H.inertFlood({});
T.ok('the fire guard warns for 20 s before it floods', fl.kind === 'gas' && fl.cycle.warn === 20 && fl.tell.sound === 'klaxon');
T.ok('every preset carries a tell', NAMES.every(n => { const h = H[n]({ id: 'x' }); return h.tell && (h.tell.sign || h.tell.fx || h.tell.sound); }));
// the sites' every hazard registers (core/tags accepts each), and every site registers whole
S.forEach(s => { const reg = D.register(KT.create({ build: 'w-' + s.id }), s, { origin: [0, 0, 0], ground: () => 0 });
  T.ok(s.id + ' registers every cell, hazard, guardian and find', s.cells.concat(s.hazards, s.guardians, s.finds).every(x => reg.byId[x.id])); });
// the dressing (sites/33-delve-world-dress.js): every room's pieces laid clear of the lanes, stands and finds, and audited
eval(fs.readFileSync(C('delve/22-core-delve-dress.js'), 'utf8'));
eval(fs.readFileSync(C('delve/sites/33-delve-world-dress.js'), 'utf8'));
const PROPS = JSON.parse(fs.readFileSync(path.join(__dirname, '..', '..', 'godot', 'data', 'props', 'ruins', 'ruin_props.json'), 'utf8')).pieces;
const dims = (key, v) => { const r = PROPS[key + '__v' + v] || PROPS[key + '__v0']; return r ? { w: r.dims[0], d: r.dims[1], h: r.dims[2], cap: 0 } : null; };
S.forEach(s => { const r = D.dress(s, { dims }), a = D.dressAudit(s, r, { dims });
  T.ok(s.id + ' dresses every row and passes the dress audit', a.ok && r.pieces.length > 0, a.fails.slice(0, 3)); });
T.ok('every dress key is a piece of the ruins\' prop kit', Object.keys(D.DRESS).filter(k => /^as-/.test(k)).every(id =>
  Object.values(D.DRESS[id]).every(rows => rows.every(e => PROPS[e.key + '__v' + (e.v || 0)]))));
T.neg('a piece set in a doorway lane is refused', s => D.dress(s, { dims }).fails.length === 0,
  (() => { const s = clone(S[0]); D.DRESS['neg-ward'] = { lobby: [{ key: 'anr_tool_bench', place: 'at', at: [-6.6, -5.4], ry: 0 }] }; s.id = 'neg-ward'; return s; })(),
  (() => { const s = clone(S[0]); s.id = 'neg-ward-ok'; D.DRESS['neg-ward-ok'] = { lobby: [{ key: 'anr_tool_bench', place: 'floor' }] }; return s; })());
// export: JSON-safe and versioned (the Godot builder reads it)
const ex = D.export(S[4]);
T.ok('a site exports as krator-delve v1', ex.format === 'krator-delve' && ex.version === 1 && ex.hazards[0].hazard.cycle.period === 44712);
T.done();
