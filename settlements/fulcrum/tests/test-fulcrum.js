#!/usr/bin/env node
/* settlements/fulcrum: the first ward's records (src/40-fu-plan.js, [G data]) on tools/ktest.js.
   The plan, the ward's fill and the waters the page draws, with no three.js and no page.
   node settlements/fulcrum/tests/test-fulcrum.js */
'use strict';
const fs = require('fs');
const path = require('path');
const vm = require('vm');
const ROOT = path.resolve(__dirname, '..', '..', '..');
const T = require(path.join(ROOT, 'tools', 'ktest.js'))(__filename);

function world() {
  const ctx = { console, Math, Object, Array, Number, String, Boolean, JSON, Float32Array, Float64Array, Int32Array, Uint32Array, Uint8Array, Map, Set, Error };
  ctx.window = ctx; ctx.globalThis = ctx; ctx.self = ctx;
  vm.createContext(ctx);
  ['core/rand/08-core-rand.js', 'core/space/20-core-space.js', 'core/city/hex/38-city-hex.js', 'core/city/hex/39-city-hex-infill.js',
    'settlements/fulcrum/src/40-fu-plan.js'].forEach(rel => vm.runInContext(fs.readFileSync(path.join(ROOT, rel), 'utf8'), ctx, { filename: rel }));
  return ctx;
}
const C = world(), FU = vm.runInContext('FU', C), H = C.KCITY.hex, S = FU.S, F = FU.F;
const clone = x => JSON.parse(JSON.stringify(x));

/* the kit's footprints (kits/eternian's defs: w, d), as the page reads them from DEFS; a modular house's are its frames' largest
   drawn plan (88p: a common hex R 5.15 with its stair, a ministry palace's podium 20.6 by 17.8), not its def's lot with the yard */
const DIMS = { et_hex_house: [11, 11], et_hex_hut: [8, 8], et_mod_poor: [9, 9], et_mod_common: [11, 11], et_mod_ministry: [21, 18], et_shophouse: [10, 10], et_bakehouse: [11, 11], et_brewhouse: [12, 11],
  et_weaver: [12, 12], et_smithy: [11, 10], et_printer: [11, 11], et_tube_station: [10, 10], et_shrine_niche: [2.4, 1.6], et_tea_house: [14, 14],
  et_hex_villa: [24, 24], et_tower_suite: [29, 29], et_tower_stack: [20, 20], et_market_hall: [26, 26], et_warehouse: [20, 22], et_mod_comb: [30, 28], et_mod_granary: [27, 30] };
const dims = k => DIMS[k] ? { w: DIMS[k][0], d: DIMS[k][1] } : null;

/* ---- the ward ---- */
T.ok('the ward is a quay ward of the plan', FU.ward && FU.ward.id === FU.WARD && FU.ward.part === 'belt' && FU.ward.kind === 'quay', FU.ward && FU.ward.kind);
T.ok('it holds seven combs and 259 lots', FU.combs.length === 7 && S.lots.filter(l => l.ward === FU.WARD).length === 259, FU.combs.length);
T.ok('it has a landing on its water', FU.landings.length >= 1 && FU.landings.every(l => l.ward === FU.WARD), FU.landings.length);

/* ---- the fill ---- */
/* the ward's lots: its combs' and its strips' (the rows, facing the water) */
const built = new Set(F.strips.map(x => x.id));
const lots = S.lots.filter(l => l.ward === FU.WARD).concat(S.rows.filter(r => r.ward === FU.WARD && built.has(r.strip))), lotBy = {}; lots.forEach(l => { lotBy[l.id] = l; });
const taken = {}; let twice = 0;
F.sites.forEach(s => s.lots.forEach(id => { if (taken[id]) twice++; taken[id] = 1; }));
T.ok('every site stands on lots of this ward, none taken twice', twice === 0 && F.sites.every(s => s.ward === FU.WARD && s.lots.every(id => lotBy[id])), twice);
T.ok('sites and yards account for every lot', Object.keys(taken).length + F.yards.length === lots.length && F.yards.every(y => lotBy[y] && !taken[y]),
  Object.keys(taken).length + ' + ' + F.yards.length + ' of ' + lots.length);
const okFill = f => H.fillCheck(S, f, { dims }).length === 0;
{ const rows = F.sites.filter(s => s.kind === 'row'), rowBy = {}; S.rows.forEach(r => { rowBy[r.id] = r; });
  T.ok('the strips are built: shops and houses along the quay, every one facing the water', rows.length >= 20 && rows.every(s => s.strip && rowBy[s.lot] && Math.abs(s.ry - rowBy[s.lot].ry) < 1e-6) &&
    rows.filter(s => rowBy[s.lot].on).length > rows.length / 2 && rows.some(s => s.key === 'et_shophouse') && rows.some(s => /^et_mod_/.test(s.key)), rows.length + ' on ' + F.strips.length + ' strips'); }
T.ok('the fill keeps the rules (KCITY.hex.fillCheck)', okFill(F), JSON.stringify(H.fillCheck(S, F, { dims }).slice(0, 3)));
const gram = {}; Object.keys(FU.gmap).forEach(k => { gram[FU.gmap[k]] = (gram[FU.gmap[k]] || 0) + 1; });
T.ok('one store comb, one market comb, one tower comb, one garden comb, two dense, the rest common', gram.store === 1 && gram.market === 1 && gram.tower === 1 && gram.garden === 1 && gram.dense === 2, JSON.stringify(gram));
const ringsOf = {}; F.sites.filter(s => s.kind === 'block').forEach(s => { ringsOf[s.comb] = (ringsOf[s.comb] || 0) + 1; });
T.ok('a dense comb holds three comb houses round its court, no other comb any', Object.keys(FU.gmap).every(k => (FU.gmap[k] === 'dense') === (ringsOf[k] === 3)) &&
  F.sites.filter(s => s.kind === 'block').every(s => s.key === 'et_mod_comb'), JSON.stringify(ringsOf));
T.ok('a dense comb houses 230 or more', F.combs.filter(c => c.grammar === 'dense').every(c => c.people >= 230), F.combs.filter(c => c.grammar === 'dense').map(c => c.people).join(', '));
const byKey = {}; F.sites.forEach(s => { byKey[s.key] = (byKey[s.key] || 0) + 1; });
T.ok('one suite tower on a flower, in the tower comb', byKey.et_tower_suite === 1 && F.sites.some(s => s.key === 'et_tower_suite' && s.kind === 'flower' && FU.gmap[s.comb] === 'tower'), byKey.et_tower_suite);
T.ok('the granary stands in the comb nearest the landing, the market in the next', byKey.et_mod_granary === 1 && byKey.et_market_hall === 1 &&
  F.sites.some(s => s.key === 'et_mod_granary' && s.kind === 'flower' && FU.gmap[s.comb] === 'store') && F.sites.some(s => s.key === 'et_market_hall' && FU.gmap[s.comb] === 'market'));
{ const L = FU.landings[0], g = F.sites.find(s => s.key === 'et_mod_granary'), d = F.sites.filter(s => s.kind !== 'lot' && s.kind !== 'row').map(s => Math.hypot(s.x - L.x, s.z - L.z));
  T.ok('no other great building stands nearer the landing than the granary', Math.hypot(g.x - L.x, g.z - L.z) <= Math.min.apply(null, d) + 1e-6, Math.hypot(g.x - L.x, g.z - L.z).toFixed(0) + ' m');
  /* the granary's leg (its front, along [sin ry, cos ry]) and the market hall's front look to the landing, within half a step of their turns */
  const off = s => { const w = Math.atan2(L.x - s.x, L.z - s.z); return Math.abs(Math.atan2(Math.sin(w - s.ry), Math.cos(w - s.ry))); };
  const mk = F.sites.find(s => s.key === 'et_market_hall');
  T.ok('the granary and the market hall face the landing', off(g) <= Math.PI / 6 + 1e-6 && off(mk) <= Math.PI / 6 + 1e-6,
    (off(g) * 180 / Math.PI).toFixed(0) + ' and ' + (off(mk) * 180 / Math.PI).toFixed(0) + ' degrees off'); }
/* a hexagonal house: the kit's fixed ones, a comb house, or a modular house on a hex frame (not a canal-infill one) */
const isHex = st => /^et_hex_(house|hut)$/.test(st.key) || st.key === 'et_mod_comb' || (/^et_mod_(poor|common)$/.test(st.key) && !/^canal_/.test((st.o || {}).frame || ''));
T.ok('hexagonal houses and comb houses are most of the ward', F.sites.filter(isHex).length / F.sites.length > 0.5, JSON.stringify(byKey));
/* the modular houses stand among the fixed ones: both kinds on the ward, the modular ones over a third of its dwellings and shops */
{ const ds = F.sites.filter(st => st.use === 'dwelling' || st.use === 'shop'), mod = ds.filter(st => /^et_mod_(poor|common|ministry)$/.test(st.key));
  T.ok('the modular houses stand among the fixed ones', mod.length > ds.length / 3 && ds.some(st => /^et_(hex_house|shophouse)$/.test(st.key)) &&
    new Set(mod.map(st => (st.o || {}).frame)).size >= 5, mod.length + ' of ' + ds.length + ', frames ' + Array.from(new Set(mod.map(st => (st.o || {}).frame))).join(' ')); }
T.ok('every trade piece is the hexagonal variant', F.sites.filter(s => /et_(bakehouse|brewhouse|weaver|smithy|shophouse)/.test(s.key)).every(s => s.v === 1));
T.ok('every piece is one the kit defines', F.sites.every(s => DIMS[s.key]), F.sites.filter(s => !DIMS[s.key]).map(s => s.key).join(' '));
const people = F.sites.reduce((n, s) => n + (s.people || 0), 0), jobs = F.sites.reduce((n, s) => n + (s.jobs || 0), 0);
T.ok('the ward houses 1,100 to 1,700, over the belt\'s 148 a comb', people >= 1100 && people <= 1700 && people / FU.combs.length > 148, people + ' people, ' + jobs + ' jobs');
T.ok('the same world gives the same fill', JSON.stringify(vm.runInContext('FU.F', world())) === JSON.stringify(F));

/* ---- the ground and the waters ---- */
T.ok('no site stands in a water, each at least 6 m from its edge', F.sites.every(s => FU.edge(s.x, s.z) > 6),
  Math.min.apply(null, F.sites.map(s => FU.edge(s.x, s.z))).toFixed(1) + ' m the nearest');
T.ok('the ground is the quay under every site and the bed in mid-water', F.sites.every(s => Math.abs(FU.h(s.x, s.z) - FU.level.quay) < 1e-6) &&
  FU.reaches.every(r => FU.h((r.a[0] + r.b[0]) / 2, (r.a[1] + r.b[1]) / 2) <= FU.level.bed + 1e-6));
T.ok('the water lies below the quay and over the bed', FU.level.bed < FU.level.water && FU.level.water < FU.level.quay);
T.ok('the First Water and the ward canals are drawn', FU.reaches.some(r => r.gauge === 'trunk') && FU.reaches.some(r => r.gauge !== 'trunk') && FU.forks.length >= 2,
  FU.reaches.length + ' reaches, ' + FU.forks.length + ' basins');
T.ok('every bridge is over a water, every landing at one', FU.bridges.length >= 3 && FU.bridges.every(b => FU.edge(b.x, b.z) < 0.5) && FU.landings.every(l => Math.abs(FU.edge(l.x, l.z)) < 9),
  FU.bridges.length + ' bridges');
const L0 = FU.landings[0], far = Math.max.apply(null, F.sites.map(s => Math.hypot(s.x - L0.x, s.z - L0.z)));
T.ok('no building is more than 300 m from the landing (a porter with a barrow; PLAN.md section 12)', far <= 300, far.toFixed(0) + ' m');

/* ---- faults the checks must catch ---- */
T.neg('a site moved onto the water is caught', f => f.sites.every(s => FU.edge(s.x, s.z) > 6),
  (() => { const f = clone(F), r = FU.reaches[0]; f.sites[0].x = (r.a[0] + r.b[0]) / 2; f.sites[0].z = (r.a[1] + r.b[1]) / 2; return f; })(), F);
T.neg('a lot taken twice is caught', okFill, (() => { const f = clone(F); f.sites[1].lots = f.sites[0].lots.slice(); f.sites[1].lot = f.sites[0].lot; return f; })(), F);
T.neg('a tower on a single lot is caught', okFill,
  (() => { const f = clone(F), s = f.sites.find(x => x.kind === 'lot'); s.key = 'et_tower_suite'; return f; })(), F);
T.done();
