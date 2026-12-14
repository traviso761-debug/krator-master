// node core/hamlet/ext/test-hamlet-islanders-mod.js: the Islanders' modular rows (ext/29; kits/islanders/PLAN-MODULAR-HOUSES.md I4)
// lay West and Kautoan villages whose houses mix ISMOD houses with the kit's fixed ones; every modular key a declared box at the
// drawer's lot; a placed record draws its ISMOD house the same build after build, keeps every rule and fits its box; each check
// a negative
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..'), ctx = {console, Math}; ctx.globalThis = ctx; vm.createContext(ctx);
const load = f => vm.runInContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), ctx, {filename: f});
load('core/rand/08-core-rand.js');
fs.readdirSync(path.join(ROOT, 'core', 'hamlet')).filter(f => /^\d\d-hamlet-.*\.js$/.test(f)).sort().forEach(f => load('core/hamlet/' + f));
load('core/space/20-core-space.js'); load('core/city/33-city-strategies.js');
const eastBefore = JSON.stringify(ctx.KHAMLET.CULTURES.islander_east), before = Object.keys(ctx.KHAMLET.CULTURES).sort().join();
load('core/hamlet/ext/29-hamlet-islanders-mod.js');
const H = ctx.KHAMLET, IM = H.islanderMod, ROWS = ['islander_west', 'islander_east_mod'];
T.ok('the rows are added and islander_east is left as it was', before.split(',').every(k => H.CULTURES[k]) && ROWS.every(c => H.CULTURES[c]) &&
  JSON.stringify(H.CULTURES.islander_east) === eastBefore);

/* the boxes are the drawer's lots (88r ismMakeDef) */
const src = fs.readFileSync(path.join(ROOT, 'kits/islanders/extra/88r-is-mod-houses.js'), 'utf8'), defs = {};
for (const m of src.matchAll(/ismMakeDef\('(\w+)','(\w+)',\d+,([\d.]+),([\d.]+),([\d.]+)(?:,\{suffix:'([\w-]+)')?/g)) defs['is-mod-' + m[1] + '-' + m[2] + (m[6] || '')] = [+m[3], +m[4], +m[5]];
const lotOff = L => Object.keys(defs).filter(k => !L[k] || L[k].join() !== defs[k].join());
T.neg('every modular lot is its def\'s (88r ismMakeDef)', L => Object.keys(defs).length === 7 && lotOff(L).length === 0,
  Object.assign({}, IM.LOT, {'is-mod-east-rich': [20, 20, 9]}), IM.LOT);
const modKeys = r => [].concat(...['poor', 'middling', 'head'].map(c => r.houses[c].map(h => h[0]))).filter(k => /^is-mod-/.test(k));
T.neg('every modular key of a row has a declared box', r => modKeys(r).every(k => r.pending[k] && r.pending[k].w === IM.LOT[k][0]),
  Object.assign({}, H.CULTURES.islander_west, {pending: {}}), H.CULTURES.islander_west);
T.ok('both rows declare every modular key', ROWS.every(c => modKeys(H.CULTURES[c]).length === 3 && modKeys(H.CULTURES[c]).every(k => H.CULTURES[c].pending[k])));

/* the kit's fixed buildings answer their def's box (a host's dims(key)), the modular ones their pending box */
const DIMS = {};
for (const f of fs.readdirSync(path.join(ROOT, 'kits', 'islanders', 'src')).filter(f => f.endsWith('.js'))) {
  const s = fs.readFileSync(path.join(ROOT, 'kits', 'islanders', 'src', f), 'utf8'), re = /defBuilding\(\{\s*key\s*:\s*'([^']+)'([\s\S]*?)\bbuild\s*[:(]/g; let m;
  const num = (b, n) => { const q = new RegExp('\\b' + n + '\\s*:\\s*([\\d.]+)').exec(b); return q ? +q[1] : null; };
  while ((m = re.exec(s))) if (num(m[2], 'w')) DIMS[m[1]] = {w: num(m[2], 'w'), d: num(m[2], 'd'), h: num(m[2], 'h') || 8};
}
/* the villages lay with no error on five worlds, under 500 people, the modular houses mixed with fixed ones */
const spec = (culture, focus, o) => Object.assign({id: culture + '-' + focus, world: 23, culture, focus, site: {x: 0, z: 0}, link: {x: 420, z: 0}, resource: {x: -160, z: 90}, dims: k => DIMS[k] || null}, o || {});
const lay = s => IM(H.village(s), s);
const worlds = [23, 5, 77, 1009, 4242], bad = [];let nMod = 0, nFixed = 0;
for (const c of ROWS) for (const f of Object.keys(H.CULTURES[c].works)) for (const w of worlds) {
  const v = lay(spec(c, f, {world: w}));
  if (v.error || v.records.length < 10 || !(v.census.pop <= 500)) bad.push(c + '/' + f + '/' + w + ': ' + (v.error || v.census.pop));
  for (const r of v.records || []) if (r.role === 'house' || r.ismod || /house|hut/.test(r.key)) r.ismod ? nMod++ : nFixed++;
}
T.ok('every row and focus lays a village on five worlds, under 500 people', bad.length === 0, bad.slice(0, 3).join(' | '));
T.ok('modular houses mix with fixed ones (' + nMod + ' modular, ' + nFixed + ' fixed)', nMod > 100 && nFixed > 50);
T.neg('a culture with no modular row is left as it is', c => { const v = lay(spec(c, 'farming')); return v.records.some(r => r.ismod); }, 'islander_east', 'islander_west');

/* every modular house record gets ISMOD's options; the house is the same build after build, keeps every rule, fits its box */
require(path.join(ROOT, 'core/rand/08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core/modhouse/10-core-modhouse.js'));
const ISMOD = require(path.join(ROOT, 'kits/islanders/extra/88p-is-mod-record.js'));
const recs = [];
for (const c of ROWS) for (const f of Object.keys(H.CULTURES[c].works)) for (const st of ['inland', 'shore', 'water']) for (const r of lay(spec(c, f, {setting: st})).records) if (r.ismod) recs.push([c, r]);
const houseOf = r => ISMOD.house(Object.assign({id: r.id}, r.ismod));
const sameErr = [], ruleErr = [], fitErr = [];
for (const [c, r] of recs) {
  const a = houseOf(r), b = houseOf(r);
  if (ISMOD.signature(a) !== ISMOD.signature(b)) sameErr.push(r.id);
  const v = ISMOD.validate(a); if (v.length) ruleErr.push(r.id + ': ' + JSON.stringify(v[0]).slice(0, 90));
  const p = H.CULTURES[c].pending[r.key]; if (a.lot.w > p.w + 1e-6 || a.lot.d > p.d + 1e-6) fitErr.push(r.key + ' ' + a.frame.kind + ' ' + a.lot.w + 'x' + a.lot.d);
}
T.ok('every placed record draws the same house build after build (' + recs.length + ' houses)', recs.length > 100 && !sameErr.length, sameErr.slice(0, 3).join(', '));
T.ok('every placed house keeps every rule', !ruleErr.length, ruleErr.slice(0, 3).join(' | '));
T.ok('every placed house fits the box its record holds', !fitErr.length, fitErr.slice(0, 4).join(', '));
T.neg('a house\'s seed is keyed by its record id, not by the order of draws', ids => {
  const s = id => { const v = {id: 'v', records: [{id, key: 'is-mod-west-poor'}]}; IM(v, {culture: 'islander_west', world: 23}); return v.records[0].ismod.seed; };
  return s(ids[0]) !== s(ids[1]);
}, ['v:1', 'v:1'], ['v:1', 'v:2']);
const tr = lay(spec('islander_west', 'fishing')).records.filter(r => r.ismod).map(r => r.ismod.trade);
T.ok('who lives there follows the focus (a fishing village\'s houses are fishers\')', tr.length && tr.every(t => t === 'fisher'));
T.done();
