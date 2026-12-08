#!/usr/bin/env node
/* core/city/hex/39-city-hex-infill.js: what stands on a lot (KCITY.hex.infill), on tools/ktest.js.
   node core/city/hex/test-city-hex-infill.js */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
global.window = global;
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
require(path.join(ROOT, 'core', 'space', '20-core-space.js'));
require(path.join(ROOT, 'core', 'city', 'hex', '38-city-hex.js'));
require(path.join(ROOT, 'core', 'city', 'hex', '39-city-hex-infill.js'));
const H = global.KCITY.hex, S = H.plan({ id: 'fu' });

const P = { house: { key: 'house', people: 6 }, hut: { key: 'hut', people: 4 }, shop: { key: 'shop', use: 'shop', people: 4, jobs: 2 },
  bake: { key: 'bake', v: [0, 1], use: 'food', jobs: 4 }, villa: { key: 'villa', people: 9 }, tower: { key: 'tower', v: [0, 1, 2], people: 80 },
  hall: { key: 'hall', use: 'civic', jobs: 300 }, shrine: { key: 'shrine', use: 'faith' } };
const G = {
  comb: { court: [[P.shrine, 60], [null, 40]], quota: [{ piece: P.bake, n: 1, ring: 'rim' }, { piece: P.shop, n: 2, ring: 'inner' }],
    rim: [[P.house, 55], [P.shop, 25], [P.hut, 10], [null, 10]], inner: [[P.house, 60], [P.hut, 25], [null, 15]] },
  garden: { flower: [[P.villa, 1]], rim: [[P.house, 70], [null, 30]], inner: [[null, 60], [P.house, 40]] },
  tower: { flower: [[P.tower, 3], [null, 1]], court: [[null, 1]], rim: [[P.house, 60], [P.shop, 40]], inner: [[null, 50], [P.house, 50]] },
  hall: { big: P.hall, rim: [[P.house, 1]] } };
const DIMS = { house: { w: 11, d: 11 }, hut: { w: 8, d: 8 }, shop: { w: 10, d: 10 }, bake: { w: 11, d: 11 }, villa: { w: 24, d: 24 }, tower: { w: 29, d: 29 }, hall: { w: 23, d: 43 }, shrine: { w: 2.4, d: 1.6 } };
const dims = k => DIMS[k];
const gof = (w, c) => w.part === 'close' ? 'garden' : ['comb', 'comb', 'comb', 'tower', 'hall'][global.KRAND.hash(9, w.cell[0], w.cell[1], c.a, c.b) % 5];
const fill = o => H.infill(S, Object.assign({ world: 75000, grammars: G, grammarOf: gof }, o));
const F = fill();
const clone = x => JSON.parse(JSON.stringify(x));

T.ok('the fill is plain records', JSON.stringify(clone(F)) === JSON.stringify(F) && F.format === 'krator-hex-fill');
T.ok('every comb of the plan is filled', F.combs.length === S.combs.length, F.combs.length + ' of ' + S.combs.length);
T.ok('every lot is a site\'s or a yard', F.sites.reduce((n, s) => n + s.lots.length, 0) + F.yards.length === S.lots.length);
T.ok('the fill passes its own rules', H.fillCheck(S, F, { dims }).length === 0, H.fillCheck(S, F, { dims }).slice(0, 3).join(' | '));
T.ok('site ids are unique and name their lot', new Set(F.sites.map(s => s.id)).size === F.sites.length && F.sites.every(s => s.id === s.lot + ':s'));
T.ok('the same world gives the same fill', JSON.stringify(fill()) === JSON.stringify(F));
T.ok('another world gives another', JSON.stringify(fill({ world: 75001 }).sites) !== JSON.stringify(F.sites));

/* a ward filled alone is the ward of the whole city */
{ const wid = S.wards.find(w => w.kind === 'quay' && w.sector === 's').id, one = fill({ wards: [wid] });
  const all = F.sites.filter(s => s.ward === wid);
  T.ok('a ward filled alone holds what it holds in the whole city', one.sites.length > 150 && JSON.stringify(one.sites) === JSON.stringify(all), one.sites.length + ' sites'); }

/* the grammars */
const by = g => F.combs.filter(c => c.grammar === g).map(c => c.id);
const sitesOf = id => F.sites.filter(s => s.comb === id);
const combBy = {}; S.combs.forEach(c => { combBy[c.id] = c; });
const lotBy = {}; S.lots.forEach(l => { lotBy[l.id] = l; });
T.ok('a hall comb whole in its middle holds one big piece on nineteen lots', by('hall').filter(id => combBy[id].whole).every(id => sitesOf(id).filter(s => s.kind === 'big' && s.lots.length === 19).length === 1) && by('hall').filter(id => combBy[id].whole).length > 10);
T.ok('a garden comb whole in its middle holds a flower of seven, turned a twelfth', by('garden').filter(id => combBy[id].whole).every(id => { const f = sitesOf(id).filter(s => s.kind === 'flower'); return f.length === 1 && f[0].lots.length === 7 && Math.abs(((f[0].ry / (Math.PI / 6)) % 2 + 2) % 2 - 1) < 1e-3; }));
T.ok('a flower stands at its comb\'s centre', F.sites.filter(s => s.kind !== 'lot').every(s => Math.abs(s.x - combBy[s.comb].c[0]) < .002 && Math.abs(s.z - combBy[s.comb].c[1]) < .002));
T.ok('a weighted flower is sometimes left out', (() => { const t = by('tower').filter(id => combBy[id].whole), n = t.filter(id => sitesOf(id).some(s => s.kind === 'flower')).length; return n > t.length * .55 && n < t.length * .95; })());
T.ok('a whole common comb has its bakehouse on the street and two shops inside', by('comb').filter(id => combBy[id].whole).every(id => { const s = sitesOf(id); return s.filter(x => x.key === 'bake' && lotBy[x.lot].rim).length === 1 && s.filter(x => x.key === 'shop' && !lotBy[x.lot].rim).length >= 2; }));
T.ok('a variant list is drawn from', new Set(F.sites.filter(s => s.key === 'tower').map(s => s.v)).size === 3 && F.sites.filter(s => s.key === 'house').every(s => s.v === 0));
T.ok('a piece on the edge faces the street, one inside faces the court', F.sites.filter(s => s.kind === 'lot' && lotBy[s.lot].slot > 0).every(s => { const l = lotBy[s.lot], c = combBy[s.comb].c, f = Math.sin(s.ry) * (l.x - c[0]) + Math.cos(s.ry) * (l.z - c[1]); return l.rim ? f > 0 : f < 0; }));
T.ok('a common comb leaves about one lot in eight open', (() => { const c = F.combs.filter(x => x.grammar === 'comb'), y = c.reduce((n, x) => n + x.yards, 0), s = c.reduce((n, x) => n + x.sites, 0); return y / (y + s) > .08 && y / (y + s) < .2; })());
T.ok('the count adds up', F.count.sites === F.sites.length && F.count.people === F.sites.reduce((n, s) => n + s.people, 0) && F.count.people > 40000);

/* the rules, a fault and its fix */
const okFill = f => H.fillCheck(S, f, { dims }).length === 0;
T.neg('a lot taken twice is caught', okFill, (() => { const f = clone(F); f.sites[1].lots = f.sites[0].lots.slice(); f.sites[1].lot = f.sites[0].lot; return f; })(), F);
T.neg('a piece wider than its lot is caught', f => H.fillCheck(S, f, { dims: k => k === 'house' ? { w: 14, d: 11 } : DIMS[k] }).length === 0, F, fill({ grammars: Object.assign({}, G, { comb: { rim: [[P.hut, 1]], inner: [[P.hut, 1]] }, garden: { rim: [[P.hut, 1]] }, tower: { rim: [[P.hut, 1]] }, hall: { rim: [[P.hut, 1]] } }) }));
T.neg('a lane asked for is held', f => H.fillCheck(S, f, { dims, lane: 2 }).length === 0, F, fill({ grammars: { comb: { rim: [[P.hut, 1]] }, garden: { rim: [[P.hut, 1]] }, tower: { rim: [[P.hut, 1]] }, hall: { rim: [[P.hut, 1]] } } }));
T.neg('a rim piece turned to face in is caught', okFill, (() => { const f = clone(F), s = f.sites.find(x => x.kind === 'lot' && lotBy[x.lot].rim); s.ry += Math.PI; return f; })(), F);
T.neg('a flower turned as a lot is caught', okFill, (() => { const f = clone(F), s = f.sites.find(x => x.kind === 'flower'); s.ry += Math.PI / 6; return f; })(), F);
T.neg('a site on another comb\'s lot is caught', okFill, (() => { const f = clone(F), s = f.sites.find(x => x.kind === 'lot'), o2 = S.lots.find(l => l.comb !== s.comb); f.yards = f.yards.filter(y => y !== o2.id); f.sites = f.sites.filter(x => x.lots.indexOf(o2.id) < 0 || x === s); s.lots = [o2.id]; s.lot = o2.id; return f; })(), F);
/* ---- blocks: a trefoil of seven-lot pieces round the court ---- */
const PB = { key: 'ring', people: 60 }, GB = { dense: { blocks: [[PB, 1]], court: [[null, 1]], rim: [[P.house, 1]], inner: [[null, 1]] } };
const DB = k => k === 'ring' ? { w: 30, d: 28 } : DIMS[k];
const FB = H.infill(S, { world: 75000, grammars: GB, grammarOf: () => 'dense' }), okB = f => H.fillCheck(S, f, { dims: DB }).length === 0;
const blocks = FB.sites.filter(s => s.kind === 'block'), wholeC = S.combs.filter(c => c.whole), perComb = {};
blocks.forEach(b => { perComb[b.comb] = (perComb[b.comb] || 0) + 1; });
T.ok('a whole comb takes three blocks, no comb more', wholeC.every(c => perComb[c.id] === 3) && Object.keys(perComb).every(k => perComb[k] <= 3), blocks.length + ' blocks');
T.ok('a block is seven lots: its middle lot and the six round it', blocks.every(b => b.lots.length === 7 && b.lots.every(id => Math.hypot(lotBy[id].x - b.x, lotBy[id].z - b.z) < S.lot + 0.05)));
T.ok('a block stands a twelfth off the lots, as a flower does', blocks.every(b => { const k = b.ry / (Math.PI / 6); return Math.abs(k - Math.round(k)) < 1e-3 && Math.round(k) % 2 === 1; }));
T.ok('the blocks of a comb stand 41 m apart, on alternate corners', blocks.every(a => blocks.every(b => a === b || a.comb !== b.comb || Math.hypot(a.x - b.x, a.z - b.z) > 2 * Math.sqrt(3) * S.lot - 0.05)));
T.ok('a dense fill keeps the rules, the comb\'s middle lot left a court', okB(FB) && wholeC.every(c => FB.yards.indexOf(S.lots.find(l => l.comb === c.id && l.slot === 0).id) >= 0));
T.ok('a whole dense comb holds 230 people or more', FB.combs.filter(c => perComb[c.id] === 3).every(c => c.people >= 230), Math.min.apply(null, FB.combs.filter(c => perComb[c.id] === 3).map(c => c.people)));
T.neg('a block on lots that are not its neighbours is caught', okB, (() => { const f = clone(FB), b = f.sites.find(x => x.kind === 'block'); b.x += 30; return f; })(), FB);
T.neg('a block turned as a lot is caught', okB, (() => { const f = clone(FB), b = f.sites.find(x => x.kind === 'block'); b.ry += Math.PI / 6; return f; })(), FB);
/* faceOf: a comb's middle piece turned to face a point (Fulcrum's granary its landing) */
const PT = [400, -250], faces = f => f.sites.filter(s => s.kind === 'flower' || s.kind === 'big').every(s => {
  const want = Math.atan2(PT[0] - s.x, PT[1] - s.z), d = Math.abs(Math.atan2(Math.sin(want - s.ry), Math.cos(want - s.ry)));
  return d <= Math.PI / 6 + 1e-6; });
const FF = fill({ faceOf: () => PT });
T.ok('a middle piece given a point faces it, within its half step', faces(FF) && FF.sites.some(s => s.kind === 'flower') && FF.sites.some(s => s.kind === 'big'));
T.ok('a fill with faceOf keeps the rules and moves only the middle pieces\' turns', H.fillCheck(S, FF, { dims }).length === 0 &&
  JSON.stringify(FF.sites.map(s => s.kind === 'lot' ? s : Object.assign({}, s, { ry: 0 }))) === JSON.stringify(F.sites.map(s => s.kind === 'lot' ? s : Object.assign({}, s, { ry: 0 }))));
T.neg('a middle piece left to the seed is caught facing away', faces, F, FF);
/* the strips' rows: a quay grammar, one piece a row lot, turned as the row */
const STALL = { key: 'stall', use: 'shop', people: 2, jobs: 2 }; DIMS.stall = { w: 9, d: 9 };
const GQ = Object.assign({}, G, { quay: { row: [[STALL, 50], [P.house, 30], [null, 20]], back: [[P.house, 60], [null, 40]] } });
const FQ = fill({ grammars: GQ, rowGrammarOf: () => 'quay' }), okQ = f => H.fillCheck(S, f, { dims }).length === 0;
const rowSites = FQ.sites.filter(s => s.kind === 'row'), rowBy = {}; S.rows.forEach(r => { rowBy[r.id] = r; });
T.ok('every row is a site or a yard', rowSites.length + FQ.yards.filter(y => rowBy[y]).length === S.rows.length && rowSites.length > S.rows.length / 2, rowSites.length + ' row sites');
T.ok('the combs\' fill is the same with the rows filled', JSON.stringify(FQ.sites.filter(s => s.kind !== 'row')) === JSON.stringify(F.sites));
T.ok('a filled fill keeps the rules, its counts add up', okQ(FQ) && FQ.count.strips === FQ.strips.length && FQ.count.people === FQ.sites.reduce((n, s) => n + s.people, 0), H.fillCheck(S, FQ, { dims }).slice(0, 2).join(' | '));
T.ok('a row facing water takes the row list, one facing none the back list', rowSites.every(s => rowBy[s.lot].on ? s.key === 'stall' || s.key === 'house' : s.key === 'house') && rowSites.some(s => s.key === 'stall'));
T.neg('a row piece turned off its row is caught', okQ, (() => { const f = clone(FQ); f.sites.find(x => x.kind === 'row').ry += Math.PI / 3; return f; })(), FQ);
T.neg('a row piece wider than its lot is caught', f => H.fillCheck(S, f, { dims: k => k === 'stall' ? { w: 14, d: 10 } : DIMS[k] }).length === 0, FQ, fill({ grammars: Object.assign({}, G, { quay: { row: [[P.house, 1]], back: [[P.house, 1]] } }), rowGrammarOf: () => 'quay' }));
T.neg('a strip left open has no row sites', f => !f.sites.some(s => s.kind === 'row'), FQ, F);
T.neg('a grammar that is not given is refused', g => { try { H.infill(S, { world: 1, grammars: g, grammarOf: () => 'comb' }); return true; } catch (e) { return false; } }, { garden: G.garden }, G);
T.done();
