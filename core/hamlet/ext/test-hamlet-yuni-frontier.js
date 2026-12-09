// node core/hamlet/ext/test-hamlet-yuni-frontier.js: the Yuni frontier row (ext/23) lays farming, ranch and salt villages from
// the frontier tier's keys (kits/yuni/src/59f-59h), every key a declared box at YFMOD.LOT, and its variant table names the
// occupants and civic buildings the kit draws. Each check has a negative.
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..'), ctx = {console, Math}; ctx.globalThis = ctx; vm.createContext(ctx);
const load = f => vm.runInContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), ctx, {filename: f});
load('core/rand/08-core-rand.js');
fs.readdirSync(path.join(ROOT, 'core', 'hamlet')).filter(f => /^\d\d-hamlet-.*\.js$/.test(f)).sort().forEach(f => load('core/hamlet/' + f));
load('core/space/20-core-space.js'); load('core/city/33-city-strategies.js');
const before = Object.keys(ctx.KHAMLET.CULTURES).sort();
load('core/hamlet/ext/23-hamlet-yuni-frontier.js');
const H = ctx.KHAMLET, row = H.CULTURES.yuni_frontier;
global.KRAND = ctx.KRAND; globalThis.KRAND = ctx.KRAND;
require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const Y = require(path.join(ROOT, 'kits', 'yuni', 'src', '59f-yu-frontier-record.js'));
const keys = r => [r.religious, r.civic, r.general, r.food, r.warehouse].concat(...Object.values(r.houses).filter(Array.isArray).map(a => a.map(h => h[0])))
  .concat(...Object.values(r.works).map(a => a.map(w => w.key)));
const spec = (focus, o) => Object.assign({id: 'yuf-' + focus, world: 17, culture: 'yuni_frontier', focus, site: {x: 0, z: 0}, link: {x: 400, z: 0},
  resource: {x: -150, z: 80}}, o || {});

// 1. every key is a frontier ASSET with a declared box at its lot
{const off = r => keys(r).filter(k => { const m = /^yu_fr_(poor|middle|rich|civic)$/.exec(k), b = r.pending[k];
   return !m || !b || b.w !== Y.LOT[m[1]][0] || b.d !== Y.LOT[m[1]][1]; });
 T.ok('every key of the row is a frontier ASSET boxed at YFMOD.LOT (' + new Set(keys(row)).size + ' keys)', off(row).length === 0, off(row).join(', '));
 T.neg('a key with no box at its lot is caught', r => off(r).length === 0,
  Object.assign({}, row, {pending: Object.assign({}, row.pending, {yu_fr_rich: {w: 14, d: 14, h: 29}})}), row);}

// 2. the three foci lay villages, pending without the kit, cleared by a host's dims
{const V = {}; ['farming', 'ranch', 'salt'].forEach(f => { V[f] = H.village(spec(f)); });
 const good = v => !v.error && v.records.length > 10;
 T.ok('a farming, a ranch and a salt village, no error', Object.values(V).every(good), Object.entries(V).filter(e => !good(e[1])).map(e => e[0] + ': ' + e[1].error).join('; '));
 T.neg('an unknown culture is refused', c => good(H.village(spec('farming', {culture: c}))), 'nonesuch', 'yuni_frontier');
 T.ok('every record pending on a page without the kit', Object.values(V).every(v => v.records.every(r => r.pending)));
 T.neg('a host that answers dims clears pending', d => H.village(spec('salt', {dims: d})).records.every(r => r.pending), k => row.pending[k], undefined);}

// 3. the variant table names what the kit draws (59h: occupant OCC[v % 5], civic CIVIC[v % 4])
{const fr = row.frontier;
 const wrong = f => Object.entries(f.variant.occupant).filter(e => Y.OCC[e[1] % 5] !== e[0]).map(e => e[0])
   .concat(Object.values(f.occupant).filter(o => !(o in f.variant.occupant)))
   .concat(Object.values(f.variant.civic).filter(v => !Y.CIVIC[v % 4]).map(String))
   .concat(Object.values(f.site).filter(s => ['loess', 'basalt', 'tuff'].indexOf(s) < 0));
 T.ok('every occupant, civic variant and site is one the kit draws', wrong(fr).length === 0, wrong(fr).join(', '));
 T.neg('a variant that draws another occupant is caught', f => wrong(f).length === 0,
  Object.assign({}, fr, {variant: {occupant: Object.assign({}, fr.variant.occupant, {salt: 1}), civic: fr.variant.civic}}), fr);
 T.ok('every occupant of the kit has a variant', Y.OCC.every(o => o in fr.variant.occupant), Y.OCC.join());}

// 4. added, not swapped
T.neg('the row is added: every core row is still there', ks => ks.every(k => H.CULTURES[k]), before.concat(['nonesuch']), before);
T.ok('and the frontier row is there', !!H.CULTURES.yuni_frontier && Object.keys(H.CULTURES).length === before.length + 1);
T.done();
