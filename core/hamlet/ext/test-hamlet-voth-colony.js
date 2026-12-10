// node core/hamlet/ext/test-hamlet-voth-colony.js: the Throne colonies' row (ext/27; PLAN-COLONY.md VC4) makes plantations and
// fishing hamlets, every key a declared box; a placed record draws its VCMOD house the same build after build; each check a negative
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..'), ctx = {console, Math}; ctx.globalThis = ctx; vm.createContext(ctx);
const load = f => vm.runInContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), ctx, {filename: f});
load('core/rand/08-core-rand.js');
fs.readdirSync(path.join(ROOT, 'core', 'hamlet')).filter(f => /^\d\d-hamlet-.*\.js$/.test(f)).sort().forEach(f => load('core/hamlet/' + f));
load('core/space/20-core-space.js'); load('core/city/33-city-strategies.js');
const before = Object.keys(ctx.KHAMLET.CULTURES).sort().join();
load('core/hamlet/ext/27-hamlet-voth-colony.js');
const H = ctx.KHAMLET, row = H.CULTURES.voth_colony, VC = H.vothColony;
const spec = (focus, o) => Object.assign({id: 'vc-' + focus, world: 23, culture: 'voth_colony', focus, site: {x: 0, z: 0}, link: {x: 420, z: 0}, resource: {x: -160, z: 90}}, o || {});
const keys = r => [r.religious, r.civic, r.general, r.food, r.warehouse].concat(...Object.values(r.houses).filter(Array.isArray).map(a => a.map(h => h[0]))).concat(...Object.values(r.works).map(a => a.map(w => w.key)));
const missing = r => keys(r).filter(k => !r.pending[k] || !VC.KEYS[k]);
T.neg('every key of the row has a declared box and a record behind it', r => missing(r).length === 0, Object.assign({}, row, {pending: {}}), row);
const V = {farming: H.village(spec('farming')), fishing: H.village(spec('fishing'))};
const noErr = v => !v.error && v.records.length > 10;
const worlds = [23, 5, 77, 1009, 4242];
const errs = f => worlds.map(w => H.village(spec(f, {world: w}))).filter(v => !noErr(v)).map(v => v.error);
T.neg('a plantation lays with no error on five worlds', c => worlds.every(w => noErr(H.village(spec('farming', {world: w, culture: c})))), 'nonesuch', 'voth_colony');
T.ok('so does a fishing hamlet', errs('fishing').length === 0, errs('fishing').join(' | '));
T.ok('every record pending with no host dims (VCMOD not on the page yet)', V.farming.records.every(r => r.pending));
T.ok('the row is added, not swapped: the core rows are all still there', before.split(',').every(k => H.CULTURES[k]) && !!H.CULTURES.voth_colony);

/* with VCMOD on the page: every placed record draws its house, the same each build, and every house keeps every rule */
load('core/modhouse/10-core-modhouse.js');
load('settlements/voth/catalog/mod/voth-colony-mod-record.js');
const VCM = vm.runInContext('VCMOD', ctx);
T.neg('with VCMOD on the page, house() draws a house', r => !!VC.house(r, {world: 23}), {id: 'x', key: 'vc_nonesuch'}, {id: 'x', key: 'vc_poor_colonist'});
const recs = V.farming.records.concat(V.fishing.records).filter(r => VC.KEYS[r.key]);
const sig = (r, o) => { const h = VC.house(r, o); return h ? VCM.signature(h) : null; };
const o = {world: 23, zone: 'savanna'};
const same = recs.every(r => sig(r, o) != null && sig(r, o) === sig(r, Object.assign({}, o)));
T.ok('every placed record draws the same house build after build (' + recs.length + ' records)', recs.length > 10 && same);
const bad = [];
for (const r of recs) for (const z of ['wet', 'isle', 'savanna', 'cloud']) {
  const h = VC.house(r, {world: 23, zone: z}), v = VCM.validate(h);
  if (v.length) bad.push(r.key + ' ' + z + ': ' + JSON.stringify(v[0]).slice(0, 100));
  if (h.style.zone !== z) bad.push(r.key + ' ignored zone ' + z);
}
T.ok('every placed house keeps every rule in every zone, and takes the village\'s zone', bad.length === 0, bad.slice(0, 3).join(' | '));
T.neg('a lot\'s house is keyed by its record, not by the order of draws', ids => {
  const a = VC.seedOf(23, ids[0]), b = VC.seedOf(23, ids[1]);
  return a !== b;
}, ['vc-farming.r1', 'vc-farming.r1'], ['vc-farming.r1', 'vc-farming.r2']);
const over = (r, h) => { const b = row.pending[r.key]; return h.lot.w > b.w + 1e-6 || h.lot.d > b.d + 1e-6; };
const big = recs.filter(r => over(r, VC.house(r, o))).map(r => r.key);
T.ok('every placed house\'s lot fits the box its record holds', big.length === 0, big.slice(0, 4).join(', '));
T.neg('a lot wider than its box is caught', h => !over({key: 'vc_poor_colonist'}, h), {lot: {w: 40, d: 19}}, {lot: {w: 27, d: 19}});
const civ = ['vc_chapel', 'vc_garrison', 'vc_resinHouse', 'vc_waystation'].map(k => VC.house({id: 'c.' + k, key: k}, {world: 23}));
T.ok('the civic keys draw the four civic plans', civ.map(h => h.frame.kind).join() === 'chapel,garrison,resinHouse,waystation', civ.map(h => h.frame.kind).join());
T.done();
