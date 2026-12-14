// node core/hamlet/ext/test-hamlet-jimjam-handu.js: Jimjam's hanḍu farm belt row (ext/30; settlements/jimjam/PLAN-MODULAR-HOUSES.md
// J4) lays villages whose houses are JJMOD houses among Jimjam's kit buildings; every modular key a declared box at the drawer's def;
// a placed record draws its JJMOD house the same build after build, keeps every rule, fits its box and takes its focus's ward;
// each check a negative
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..'), ctx = {console, Math}; ctx.globalThis = ctx; vm.createContext(ctx);
const load = f => vm.runInContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), ctx, {filename: f});
load('core/rand/08-core-rand.js');
fs.readdirSync(path.join(ROOT, 'core', 'hamlet')).filter(f => /^\d\d-hamlet-.*\.js$/.test(f)).sort().forEach(f => load('core/hamlet/' + f));
load('core/space/20-core-space.js'); load('core/city/33-city-strategies.js');
const before = Object.keys(ctx.KHAMLET.CULTURES).sort().join();
load('core/hamlet/ext/30-hamlet-jimjam-handu.js');
const H = ctx.KHAMLET, JH = H.jimjamHandu, ROW = H.CULTURES.jimjam_handu;
T.ok('the row is added and no other is touched', before.split(',').every(k => H.CULTURES[k]) && ROW && Object.keys(H.CULTURES).length === before.split(',').length + 1);

/* the boxes are the drawer's defs (88r VERN.def jj_mod_*) */
const src = fs.readFileSync(path.join(ROOT, 'settlements/jimjam/extra/88r-jj-mod-draw.js'), 'utf8'), defs = {};
for (const m of src.matchAll(/VERN\.def\(\{key:'(jj_mod_\w+)'[^}]*?w:([\d.]+),d:([\d.]+),h:([\d.]+)/g)) defs[m[1]] = [+m[2], +m[3], +m[4]];
const lotOff = L => Object.keys(defs).filter(k => !L[k] || L[k].join() !== defs[k].join());
T.neg('every modular box is its def\'s (88r VERN.def)', L => Object.keys(defs).length === 3 && lotOff(L).length === 0,
  Object.assign({}, JH.LOT, {jj_mod_rich: [20, 20, 9]}), JH.LOT);
T.neg('every modular key has a declared box', r => ['jj_mod_poor', 'jj_mod_middle', 'jj_mod_rich'].every(k => r.pending[k] && r.pending[k].w === JH.LOT[k][0]),
  Object.assign({}, ROW, {pending: {}}), ROW);

/* the kit's buildings answer their JJ.def box (a host's dims(key)) */
const DIMS = {};
for (const f of fs.readdirSync(path.join(ROOT, 'settlements', 'jimjam', 'src')).filter(f => f.endsWith('.js'))) {
  const s = fs.readFileSync(path.join(ROOT, 'settlements', 'jimjam', 'src', f), 'utf8');
  for (const m of s.matchAll(/JJ\.def\(\{key:'([\w]+)'[^}]*?\bw:([\d.]+),d:([\d.]+),h:([\d.]+)/g)) DIMS[m[1]] = {w: +m[2], d: +m[3], h: +m[4]};
}
const kitKeys = [ROW.religious, ROW.civic, ROW.general, ROW.food, ROW.warehouse].concat(...Object.values(ROW.works).map(L => L.map(e => e.key))).filter(k => !/^jj_mod_/.test(k));
T.ok('every kit building the row names is a Jimjam def', kitKeys.every(k => DIMS[k]), kitKeys.filter(k => !DIMS[k]).join(', '));
const spec = (focus, o) => Object.assign({id: 'jj-' + focus, world: 23, culture: 'jimjam_handu', focus, site: {x: 0, z: 0}, link: {x: 420, z: 0}, resource: {x: -160, z: 90}, dims: k => DIMS[k] || null}, o || {});
const lay = s => JH(H.village(s), s);
const worlds = [23, 5, 77, 1009, 4242], bad = [];let nMod = 0, nKit = 0;
for (const f of Object.keys(ROW.works)) for (const w of worlds) {
  const v = lay(spec(f, {world: w}));
  if (v.error || v.records.length < 10 || !(v.census.pop <= 500)) bad.push(f + '/' + w + ': ' + (v.error || v.census.pop));
  for (const r of v.records || []) if (r.jjmod) nMod++; else if (DIMS[r.key]) nKit++;
}
T.ok('every focus lays a village on five worlds, under 500 people', bad.length === 0, bad.slice(0, 3).join(' | '));
T.ok('JJMOD houses stand among Jimjam\'s kit buildings (' + nMod + ' houses, ' + nKit + ' kit buildings)', nMod > 100 && nKit > 30);
T.neg('another culture\'s village is left as it is', c => { const s = spec('farming', {culture: c}); const v = JH(H.village(s), s); return v.records.some(r => r.jjmod); }, 'dilihan_frontier', 'jimjam_handu');

/* every house record draws the same JJMOD house build after build, keeps every rule, fits its box */
require(path.join(ROOT, 'core/rand/08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core/modhouse/10-core-modhouse.js'));
const JJMOD = require(path.join(ROOT, 'settlements/jimjam/extra/88p-jj-mod-record.js'));
const recs = [];
for (const f of Object.keys(ROW.works)) for (const w of worlds) for (const r of lay(spec(f, {world: w})).records) if (r.jjmod) recs.push([f, r]);
const houseOf = r => JJMOD.house(Object.assign({id: r.id}, r.jjmod));
const sameErr = [], ruleErr = [], fitErr = [], wardErr = [];
for (const [f, r] of recs) {
  const a = houseOf(r), b = houseOf(r);
  if (JJMOD.signature(a) !== JJMOD.signature(b)) sameErr.push(r.id);
  const v = JJMOD.validate(a); if (v.length) ruleErr.push(r.id + ': ' + v[0]);
  const p = ROW.pending[r.key]; if (a.lot.w > p.w + 1e-6 || a.lot.d > p.d + 1e-6) fitErr.push(r.key + ' ' + a.frame.kind + ' ' + a.lot.w + 'x' + a.lot.d);
  if (a.wealth !== 'rich' && a.frame.ward !== JH.WARD[f]) wardErr.push(r.id + ' ' + a.frame.ward);
}
T.ok('every placed record draws the same house build after build (' + recs.length + ' houses)', recs.length > 100 && !sameErr.length, sameErr.slice(0, 3).join(', '));
T.ok('every placed house keeps every rule', !ruleErr.length, ruleErr.slice(0, 3).join(' | '));
T.ok('every placed house fits the box its record holds', !fitErr.length, fitErr.slice(0, 4).join(', '));
T.ok('every house below the head stands in its focus\'s ward', !wardErr.length, wardErr.slice(0, 3).join(', '));
const fr = new Set(recs.filter(([f]) => f === 'farming').map(([, r]) => houseOf(r).frame.kind));
T.ok('a farming village\'s houses are hanḍu farmsteads (its head a haveli or villa)', [...fr].every(k => ['handu', 'haveli', 'villa'].indexOf(k) >= 0) && fr.has('handu'), [...fr].join(','));
T.neg('a house\'s seed is keyed by its record id, not by the order of draws', ids => {
  const s = id => { const v = {id: 'v', records: [{id, key: 'jj_mod_poor'}]}; JH(v, {culture: 'jimjam_handu', world: 23, focus: 'farming'}); return v.records[0].jjmod.seed; };
  return s(ids[0]) !== s(ids[1]);
}, ['v:1', 'v:1'], ['v:1', 'v:2']);
T.done();
