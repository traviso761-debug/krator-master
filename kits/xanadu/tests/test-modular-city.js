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
const DIGEST = '5a5322640b7e13cd5ef12905348a13632d64824ece314005d586943fb60d01c8';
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
  for (const w of ['poor', 'middle', 'rich']) { for (const e of X.CTX[w]) cases.push([w, { frame: e[0] }]); for (const t of Object.keys(X.TRADES)) cases.push([w, { trade: t }]); }
  cases.push(['poor', { small: true }], ['poor', { small: true, trade: 'farmer' }], ['middle', { mix: { frame: { terrace: 2, arcade: 1, ghat: 1 }, part: { badgir: 3 } } }]);
  for (const [w, o] of cases) for (let i = 0; i < N; i++) {
    const H = X.house(Object.assign({ wealth: w, seed: 7919 * i + 11, id: 't' + i }, o)), v = X.validate(H);
    if (v.length) { bad.push(w + ' ' + JSON.stringify(o) + ' #' + i + ': ' + v[0]); continue; }
    if (o.frame && H.frame.kind !== o.frame) bad.push(w + ' ' + o.frame + ' drew ' + H.frame.kind);
    if (o.trade && !Object.keys(H.slots).some(s => s.startsWith('yard.'))) bad.push(w + ' ' + o.trade + ' #' + i + ': no yard');
  }
  T.ok('every context frame, trade, the small lot and a mix pass the rules (' + cases.length + ' cases x ' + N + ' seeds)', bad.length === 0, bad.slice(0, 4).join(' || ')); }
{ let threw = 0; try { X.house({ wealth: 'rich', seed: 1, id: 'x', frame: 'hut' }); } catch (e) { threw++; } try { X.house({ wealth: 'poor', seed: 1, id: 'x', trade: 'smith' }); } catch (e) { threw++; }
  T.ok('a frame the wealth has not, or a trade not in the table, is refused', threw === 2); }

/* negatives: a fault and its fix */
const civic = { id: 'C1', cls: 'civic' }, home = { id: 'H1', cls: 'middle' }, mp = pick(home, { fixedShare: 0 });
T.neg('a modular key on a civic lot is caught', a => C.check(a[0], a[1]).length === 0, [civic, mp], [home, mp]);
{ const H = X.house({ wealth: 'poor', seed: 5, id: 'y', trade: 'fisher' }), H2 = JSON.parse(JSON.stringify(H)); delete H2.frame.trade;
  T.neg('a yard with no trade is caught', h => X.validate(h).length === 0, H2, H); }
{ const fp = pick({ id: 'L3', cls: 'rich' }, { fixedShare: 1 });
  T.neg('a fixed key the page lacks is caught', a => C.check({ id: 'L3', cls: 'rich' }, fp, a).length === 0, ['xa_mod_rich'], [fp.key]); }
T.done();
