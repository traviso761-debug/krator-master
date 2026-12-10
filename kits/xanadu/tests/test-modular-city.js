#!/usr/bin/env node
/* kits/xanadu/tests/test-modular-city.js: the modular houses on a town's lots (extra/88rc XMODCITY; PLAN-MODULAR-CITIES.md MC0-MC2).
   Headless, no bundle: the record (88p) and the lot layer (88rc) are plain data.
     - the default records are unchanged by the town's options: the digest over 30,000 records (10,000 a wealth) is pinned;
     - a lot's seed is its id's (the same build after build; editing one lot moves only that lot's house);
     - the fixed share over 3,000 house lots is 25 % within 2 points, and a district may set its own;
     - the fixed picks favour the distinct defs (DISTINCT's high weights), and respect the page's keys (avail);
     - a district's frame factors shift the frame histogram; neighbours under one mix still differ in style;
     - a menu lot draws the def's own menu seed (the page's XAK.proto(key, v) and Godot's protos are one house);
     - every context frame and trade under the town's options passes the record's rules over many seeds (the interiors and the
       drawing are test-modular-interiors.js's and test-modular-draw.js's).
   Negatives, each a fault and its fix: a modular key on a civic lot, a yard with no trade, a key the page lacks.
     node kits/xanadu/tests/test-modular-city.js */
'use strict';
const path = require('path'), crypto = require('crypto');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const X = require(path.join(__dirname, '..', 'extra', '88p-xa-mod-record.js'));
global.XMOD = X;
const C = require(path.join(__dirname, '..', 'extra', '88rc-xa-mod-city.js'));
const KMH = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));

/* the default records: a town's options must not move a house that takes none */
/* re-pinned 2026-12-09: the occasional pink or coral house (88p styleOf, the 'tint' roll) */
const DIGEST = '20946bcda07dded6490f880d9d42f0c50374228788a515a300f459f6eea26f7e';
{ const h = crypto.createHash('sha256');
  for (const w of ['poor', 'middle', 'rich']) for (let i = 0; i < 10000; i++) {
    const H = X.house({ wealth: w, seed: 1000003 * i + 17, id: w + '-' + i });
    h.update(JSON.stringify(H)); h.update(X.signature(H)); h.update(X.validate(H).join('|'));
  }
  const d = h.digest('hex');
  T.ok('the 30,000 default records are unchanged (digest pinned)', d === DIGEST, d); }

/* a toy town: lots by id, the classes in a town's proportions */
const CLS = ['poor', 'poor', 'poor', 'middle', 'middle', 'rich', 'civic', 'works'];
const lots = []; for (let i = 0; i < 4000; i++) lots.push({ id: 'L' + i, cls: CLS[i % CLS.length] });
const houses = lots.filter(l => C.lotPick(l, { world: 7 }));
const pick = (l, o) => C.lotPick(l, Object.assign({ world: 7 }, o));

T.ok('a lot that takes no house (civic, works) gets no pick', lots.filter(l => !C.lotPick(l, { world: 7 })).every(l => l.cls === 'civic' || l.cls === 'works'));
const A = houses.map(l => JSON.stringify(pick(l))), B = houses.map(l => JSON.stringify(pick(l)));
T.ok('the same lots pick the same houses, build after build', A.every((s, i) => s === B[i]));
{ const ed = houses.map(l => l.id === 'L8' ? { id: 'L8b', cls: l.cls } : l), moved = [];
  ed.forEach((l, i) => { if (JSON.stringify(pick(l)) !== A[i]) moved.push(l.id); });
  T.ok('editing one lot (its id) moves only that lot\'s house', moved.length === 1 && moved[0] === 'L8b', moved.slice(0, 5).join(',')); }

const share = (o) => houses.filter(l => !pick(l, o).modular).length / houses.length;
{ const s = share(); T.ok('the fixed share over ' + houses.length + ' house lots is 25 % within 2 points (' + (100 * s).toFixed(1) + ' %)', Math.abs(s - .25) <= .02); }
{ const s = share({ fixedShare: .5 }); T.ok('a district sets its own share (0.5: ' + (100 * s).toFixed(1) + ' %)', Math.abs(s - .5) <= .03); }

/* the fixed picks favour the distinct defs */
{ const w = {}, n = {};
  for (const l of houses) { const p = pick(l, { fixedShare: 1 }); const e = C.DISTINCT[l.cls].find(q => q[0] === p.key); w[e[1]] = (w[e[1]] || 0) + 1; n[p.key] = (n[p.key] || 0) + 1; }
  const per = wt => { let keys = 0; for (const c of ['poor', 'middle', 'rich']) keys += C.DISTINCT[c].filter(q => q[1] === wt).length; return (w[wt] || 0) / Math.max(1, keys); };
  T.ok('a high-distinct def is picked more often than a plain one, a plain one more than a low (' + per(3).toFixed(0) + ' / ' + per(1).toFixed(0) + ' / ' + per(.5).toFixed(0) + ' a def)', per(3) > per(1) && per(1) > per(.5));
  T.ok('every fixed def of the table is reached', Object.keys(n).length === C.DISTINCT.poor.length + C.DISTINCT.middle.length + C.DISTINCT.rich.length, Object.keys(n).length + ' keys'); }
{ const avail = ['xa_andean_poor', 'xa_poor_a', 'xa_mid_a', 'xa_rich_d'], bad = [];
  for (const l of houses) { const p = pick(l, { fixedShare: 1, avail }); if (avail.indexOf(p.key) < 0 && !p.modular) bad.push(p.key); }
  T.ok('the fixed pick keeps to the page\'s keys (avail)', bad.length === 0, bad.slice(0, 4).join(',')); }

/* a district's mix: the frame histogram shifts; neighbours under one mix still differ */
const mids = houses.filter(l => l.cls === 'middle');
const hist = o => { const h = {}; for (const l of mids) { const p = pick(l, Object.assign({ fixedShare: 0 }, o)); const H = C.house(p); h[H.frame.kind] = (h[H.frame.kind] || 0) + 1; } return h; };
{ const h0 = hist(), h1 = hist({ mix: { frame: { arcade: 4, row: 3 } } });
  T.ok('a district\'s frame factors shift the histogram (arcade ' + (h0.arcade || 0) + ' -> ' + (h1.arcade || 0) + ', row ' + (h0.row || 0) + ' -> ' + (h1.row || 0) + ')', !h0.arcade && h1.arcade > mids.length * .2 && h1.row > h0.row); }
{ const mix = { part: { badgir: 4 } }, sigs = mids.slice(0, 200).map(l => X.signature(C.house(pick(l, { fixedShare: 0, mix }))));
  let same = 0; for (let i = 1; i < sigs.length; i++) if (sigs[i] === sigs[i - 1]) same++;
  T.ok('neighbours under one mix still differ (' + same + ' of ' + (sigs.length - 1) + ' neighbour pairs alike)', same <= 2);
  const bg = mids.slice(0, 400).map(l => C.house(pick(l, { fixedShare: 0, mix }))).filter(H => Object.values(H.slots).indexOf('badgir') >= 0).length,
    b0 = mids.slice(0, 400).map(l => C.house(pick(l, { fixedShare: 0 }))).filter(H => Object.values(H.slots).indexOf('badgir') >= 0).length;
  T.ok('a district\'s part factors shift the parts (badgir on ' + b0 + ' -> ' + bg + ' of 400)', bg > b0); }

/* the menu: a lot's v maps to the def's own seed for v (88r xmodBuild), so the page and Godot draw one house */
{ const bad = [];
  for (const l of houses.slice(0, 600)) { const p = pick(l, { fixedShare: 0, menu: 48 }); const wi = ['poor', 'middle', 'rich'].indexOf(l.cls);
    if (!(p.v >= 0 && p.v < 48) || p.seed !== KMH.seedFor(C.MENU_BASE, wi, p.v) || p.opts.seed != null || p.opts.v !== p.v) bad.push(l.id); }
  T.ok('a menu lot takes v in 0..N-1 and the def\'s own seed for it', bad.length === 0, bad.slice(0, 4).join(',')); }
T.ok('the house id is <town sim_id>/<lot id>', C.houseId('xa-kirstabal', 'L12') === 'xa-kirstabal/L12' && pick(houses[0], { fixedShare: 0, simId: 'xa-k' }).opts.id === 'xa-k/' + houses[0].id);
T.ok('the lot boxes: one box a key, the small poor lot 10 x 10', C.dims('xa_mod_poor').w === 12 && C.dims('xa_mod_poor', { small: true }).w === 10 && C.dims('xa_mod_rich').d === 22 && C.dims('xa_mod_middle', { small: true }).w === 16);

/* the town's options over many seeds: every context frame, every trade, the small lot, under the record's own rules */
{ const bad = [], N = 400;
  const cases = [];
  for (const w of ['poor', 'middle', 'rich']) { for (const e of X.CTX[w]) cases.push([w, { frame: e[0] }]); for (const t of Object.keys(X.TRADES)) cases.push([w, { trade: t }]);
    for (const d of ['cellar', 'one', 'one-tall', 'two', 'two-tall']) cases.push([w, { drop: d }]); }
  cases.push(['poor', { small: true }], ['poor', { small: true, drop: 'two' }], ['poor', { small: true, trade: 'farmer' }], ['middle', { mix: { frame: { terrace: 2, arcade: 1, ghat: 1 }, part: { badgir: 3 } } }]);
  for (const [w, o] of cases) for (let i = 0; i < N; i++) {
    const H = X.house(Object.assign({ wealth: w, seed: 7919 * i + 11, id: 't' + i }, o)), v = X.validate(H);
    if (v.length) { bad.push(w + ' ' + JSON.stringify(o) + ' #' + i + ': ' + v[0]); continue; }
    if (o.frame && H.frame.kind !== o.frame) bad.push(w + ' ' + o.frame + ' drew ' + H.frame.kind);
    if (o.trade && !Object.keys(H.slots).some(s => s.startsWith('yard.'))) bad.push(w + ' ' + o.trade + ' #' + i + ': no yard');
    if (o.drop && (H.frame.dropKind !== o.drop || !(H.frame.drop > 0) || H.slots['B.' + H.frame.nd + '.0'] !== 'door')) bad.push(w + ' ' + o.drop + ' #' + i + ': missing uphill door or drop');
  }
  T.ok('every context frame, trade, slope drop, the small lot and a mix pass the rules (' + cases.length + ' cases x ' + N + ' seeds)', bad.length === 0, bad.slice(0, 4).join(' || ')); }
{ let threw = 0; try { X.house({ wealth: 'rich', seed: 1, id: 'x', frame: 'hut' }); } catch (e) { threw++; } try { X.house({ wealth: 'poor', seed: 1, id: 'x', trade: 'smith' }); } catch (e) { threw++; }
  try { X.house({ wealth: 'middle', seed: 1, id: 'x', drop: 'three' }); } catch (e) { threw++; }
  T.ok('a frame the wealth has not, a trade or drop not in the table, is refused', threw === 3); }
{ const Hs = X.house({ wealth: 'middle', seed: 19, id: 'sl', drop: 'two' }), Hb1 = JSON.parse(JSON.stringify(Hs)), Hb2 = JSON.parse(JSON.stringify(Hs));
  delete Hb1.slots['B.' + Hs.frame.nd + '.0']; Hb2.slots['E.0.0'] = 'tib';
  T.neg('a slope house missing its uphill street door is caught', h => X.validate(h).length === 0, Hb1, Hs);
  T.neg('a slope house opening a window in a buried side storey is caught', h => X.validate(h).length === 0, Hb2, Hs); }

/* negatives: a fault and its fix */
const civic = { id: 'C1', cls: 'civic' }, home = { id: 'H1', cls: 'middle' }, mp = pick(home, { fixedShare: 0 });
T.neg('a modular key on a civic lot is caught', a => C.check(a[0], a[1]).length === 0, [civic, mp], [home, mp]);
{ const H = X.house({ wealth: 'poor', seed: 5, id: 'y', trade: 'fisher' }), H2 = JSON.parse(JSON.stringify(H)); delete H2.frame.trade;
  T.neg('a yard with no trade is caught', h => X.validate(h).length === 0, H2, H); }
{ const fp = pick({ id: 'L3', cls: 'rich' }, { fixedShare: 1 });
  T.neg('a fixed key the page lacks is caught', a => C.check({ id: 'L3', cls: 'rich' }, fp, a).length === 0, ['xa_mod_rich'], [fp.key]); }
/* the trades: XA_TRADES (the census), the goods and the lake towns mapped on to XMOD's yard trades */
{ global.globalThis.XA_TRADES = undefined; require(path.join(ROOT, 'kits', 'xanadu', 'src', '89-xa-trades.js'));
  const census = globalThis.XA_TRADES.map(t => t.trade), TUNE = require(path.join(ROOT, 'core', 'region', 'data', 'xan-tune.js'));
  const bad = [];
  for (const [k, v] of Object.entries(C.CENSUS_TRADE)) { if (census.indexOf(k) < 0) bad.push('census ' + k + ' not in XA_TRADES'); if (!X.TRADES[v]) bad.push(k + ' -> ' + v); }
  for (const [k, v] of Object.entries(C.MAKE_TRADE)) if (!X.TRADES[v]) bad.push('good ' + k + ' -> ' + v);
  for (const t of TUNE.lake) if (t.key !== 'pher' && !(t.key in C.LAKE_TRADE)) bad.push('lake town ' + t.key + ' unmapped');
  for (const [k, v] of Object.entries(C.LAKE_TRADE)) { if (v != null && !X.TRADES[v]) bad.push(k + ' -> ' + v); if (!TUNE.lake.some(t => t.key === k)) bad.push(k + ' not a lake town'); }
  T.ok('every census trade, good and lake town maps to one of XMOD.TRADES (or none), and every lake town is mapped', bad.length === 0, bad.slice(0, 4).join(' | '));
  const reach = new Set([...Object.values(C.CENSUS_TRADE), ...Object.values(C.MAKE_TRADE), ...Object.values(C.LAKE_TRADE)].filter(Boolean));
  T.ok('every XMOD trade is reached by some census trade, good or town (' + [...reach].sort().join(',') + ')', Object.keys(X.TRADES).every(t => reach.has(t)), Object.keys(X.TRADES).filter(t => !reach.has(t)).join(','));
  T.ok('tradeOf a town\'s make takes its biggest good that has a yard (Lotus: mats 60 t, fruit 120 t -> gardener)', C.tradeOf({ mats: 60000, fruit: 120000 }) === 'gardener'
    && C.tradeOf('weavers and dyers') === 'weaver' && C.tradeOf('town guard') === null && C.tradeOf('quarry') === null && C.tradeOf('dyer') === 'dyer'); }

/* what a trade's yard holds (XMOD.yardHolds): every stocking part bounded by its drawn units, in kilograms of a good with a density */
{ const bad = [], seen = new Set();
  const cat = require('fs').readFileSync(path.join(ROOT, 'godot', 'krator', 'item_catalog.gd'), 'utf8');
  for (const [g, d] of Object.entries(X.YARD_GOODS)) { const m = cat.match(new RegExp('"' + g + '": \\{[^}]*"kg_m3": ([0-9.]+)'));
    if (m && +m[1] !== d.kg_m3) bad.push(g + ': ' + d.kg_m3 + ' kg/m3 here, ' + m[1] + ' in the item catalog'); }
  for (const w of ['poor', 'middle', 'rich']) for (const t of Object.keys(X.TRADES)) for (let i = 0; i < 60; i++) {
    const H = X.house({ wealth: w, seed: 4409 * i + 3, id: 'y' + i, trade: t, small: w === 'poor' && i % 3 === 0 }), Y = X.yardHolds(H);
    for (const k of Object.keys(H.slots).filter(s => s.startsWith('yard.'))) { const p = H.slots[k]; seen.add(p);
      const e = Y.find(y => y.slot === k);
      if ((p === 'mani' || p === 'rill') ? !!e : !e) { bad.push(w + ' ' + t + ' ' + k + '=' + p + (e ? ' holds goods' : ' holds nothing')); continue; }
      if (e && !(e.kg > 0 && e.m3 > 0 && e.units >= 1 && X.YARD_GOODS[e.good] && e.kg <= e.m3 * X.YARD_GOODS[e.good].kg_m3 + 1)) bad.push(w + ' ' + t + ' ' + JSON.stringify(e)); } }
  T.ok('every yard part that stocks a good holds kg bounded by its drawn units and the good\'s density; the mani wall and rill none (' + [...seen].sort().join(',') + ')',
    bad.length === 0 && seen.size === Object.keys(X.YARD_HOLDS).length, bad.slice(0, 3).join(' | ')); }

/* the Orders' temples round a lake (PLAN-MODULAR-CITIES.md section 2.7; the owner, 2026-12-07) */
{ require(path.join(ROOT, 'kits', 'xanadu', 'extra', '88v-xt-orders.js'));
  const XO = globalThis.XORDER || require(path.join(ROOT, 'kits', 'xanadu', 'extra', '88v-xt-orders.js'));
  T.ok('lakeTemples takes the eight Orders of XORDER.list, in its order', JSON.stringify(C.ORDERS) === JSON.stringify(XO.list.map(o => o.id || o.key || o)));
  const TUNE = require(path.join(ROOT, 'core', 'region', 'data', 'xan-tune.js'));
  const erew = TUNE.lake.filter(t => t.key !== 'pher').map(t => ({ key: t.key, brg: t.brg, people: t.people }));
  const lower = TUNE.lowerLake.map(t => ({ key: t.key, brg: Math.atan2(t.px - 958, -(t.py - 1597)) * 180 / Math.PI, people: t.people }));
  const laitwal = [{ key: 'laitwal', brg: 0, people: 5000 }, { key: 'mines', brg: 120, people: 600 }, { key: 'ford', brg: 240, people: 800 }];
  const AFF = { green: ['tea-terraces'], white: ['hot-bath'], blue: ['fish-market', 'net', 'stack', 'mouth'] };
  const lakes = [['lk', erew, AFF], ['ll', lower, {}], ['lw', laitwal, {}]];
  for (const [lake, towns, aff] of lakes) {
    const L = C.lakeTemples(towns, { lake, affinity: aff }), bad = C.lakeCheck(L, towns);
    T.ok(lake + ': one temple of each Order, spaced, no town over its share (' + towns.length + ' towns)', bad.length === 0 && L.length === 8, bad.slice(0, 3).join(' | '));
    T.ok(lake + ': the same temples build after build, each seeded from its id', JSON.stringify(L) === JSON.stringify(C.lakeTemples(towns, { lake, affinity: aff }))
      && L.every(e => e.seed === C.lotSeed(0, e.id)));
    T.ok(lake + ': a town under 2,000 takes the chapel tier, else the temple', L.every(e => e.tier === ((towns.find(t => t.key === e.town).people < 2000) ? 'chapel' : 'temple')));
  }
  { const L = C.lakeTemples(erew, { lake: 'lk', affinity: AFF });
    T.ok('an affinity is honoured where the spacing allows (Viridian Thought at the tea terraces, the Azure Dream at a fishing town)',
      L.find(e => e.order === 'green').town === 'tea-terraces' && AFF.blue.indexOf(L.find(e => e.order === 'blue').town) >= 0,
      L.map(e => e.order + '@' + e.town).join(' ')); }
  { const L = C.lakeTemples(laitwal, { lake: 'lw' }), per = {};
    for (const e of L) per[e.town] = (per[e.town] || 0) + 1;
    T.ok('fewer towns than Orders: a town takes two before any takes three (' + JSON.stringify(per) + ')', Math.max(...Object.values(per)) - Math.min(...Object.values(per)) <= 1); }
  { const L = C.lakeTemples(erew, { lake: 'lk' }), twice = L.map(e => e.order === 'violet' ? Object.assign({}, e, { order: 'crimson' }) : e);
    T.neg('a lake with an Order missing and another twice is caught', l => C.lakeCheck(l, erew).length === 0, twice, L);
    const near = L.slice(), ix = k => erew.slice().sort((a, b) => a.brg - b.brg).findIndex(t => t.key === k), S = erew.slice().sort((a, b) => a.brg - b.brg);
    near[1] = Object.assign({}, near[1], { town: S[(ix(near[0].town) + 1) % S.length].key });
    T.neg('two temples in neighbouring towns of a roomy lake are caught', l => C.lakeCheck(l, erew).filter(b => b.startsWith('neighbours')).length === 0, near, L); }
}
T.done();
