// node core/hamlet/ext/test-hamlet-archmen.js: the Archmen's rows (ext/28; kits/archmen/PLAN.md A4) lay villages and the
// chief's small town on three grounds, every key a declared box that matches the kit's lot; a placed record draws its AMMOD
// house the same build after build; herds only on the plateau; about one village in four keeps a palisade; each check a negative
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..'), ctx = {console, Math}; ctx.globalThis = ctx; vm.createContext(ctx);
const load = f => vm.runInContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), ctx, {filename: f});
load('core/rand/08-core-rand.js');
fs.readdirSync(path.join(ROOT, 'core', 'hamlet')).filter(f => /^\d\d-hamlet-.*\.js$/.test(f)).sort().forEach(f => load('core/hamlet/' + f));
load('core/space/20-core-space.js'); load('core/city/33-city-strategies.js');
const before = Object.keys(ctx.KHAMLET.CULTURES).sort().join();
load('core/hamlet/ext/28-hamlet-archmen.js');
const H = ctx.KHAMLET, AM = H.archmen;
const GROUNDS = ['strand', 'laterite', 'lake'], ROWS = [].concat(...GROUNDS.map(g => ['archmen_' + g, 'archmen_' + g + '_seat']));
const keys = r => [r.religious, r.civic, r.general, r.food, r.warehouse].concat(...Object.values(r.houses).filter(Array.isArray).map(a => a.map(h => h[0]))).concat(...Object.values(r.works).map(a => a.map(w => w.key)));
const missing = r => keys(r).filter(k => !r.pending[k]);
T.neg('every key of every row has a declared box', r => missing(r).length === 0, Object.assign({}, H.CULTURES.archmen_lake, {pending: {}}), H.CULTURES.archmen_lake);
T.ok('all six rows declare every key', ROWS.every(c => missing(H.CULTURES[c]).length === 0));
T.ok('the rows are added, not swapped', before.split(',').every(k => H.CULTURES[k]) && ROWS.every(c => H.CULTURES[c]));

/* the boxes are the kit's lots: the defs in 88r and the AMFIX pieces */
const src = fs.readFileSync(path.join(ROOT, 'kits/archmen/src/88r-am-mod-houses.js'), 'utf8'), defs = {};
for (const m of src.matchAll(/amMakeDef\('(\w+)','(\w+)',\d+,([\d.]+),([\d.]+),([\d.]+)\)/g)) defs['am_' + m[1] + '_' + m[2]] = [+m[3], +m[4], +m[5]];
const boxOff = (pend, want) => Object.keys(want).filter(k => !pend[k] || pend[k].w !== want[k][0] || pend[k].d !== want[k][1] || pend[k].h !== want[k][2]);
const allPend = Object.assign({}, ...ROWS.map(c => H.CULTURES[c].pending));
T.neg('every house box is its def\'s lot (88r amMakeDef)', p => Object.keys(defs).length === 9 && boxOff(p, defs).length === 0,
  Object.assign({}, allPend, {am_lake_chief: {w: 20, d: 20, h: 9}}), allPend);
global.KMODHOUSE = require(path.join(ROOT, 'core/modhouse/10-core-modhouse.js'));
require(path.join(ROOT, 'core/rand/08-core-rand.js'));
global.AMMOD = require(path.join(ROOT, 'kits/archmen/src/88p-am-mod-record.js'));
const AMFIX = require(path.join(ROOT, 'kits/archmen/src/88q-am-fixed-record.js'));
const fixWant = {};for (const k in AM.PIECE) { const P = AMFIX.PIECES[AM.PIECE[k]]; fixWant[k] = [P.w, P.d, P.h]; }
T.ok('every shared building\'s box is its AMFIX piece', boxOff(allPend, fixWant).length === 0, boxOff(allPend, fixWant).join(', '));

/* the villages lay with no error on five worlds, under 500 people; the seat is the bigger town */
const spec = (culture, focus, o) => Object.assign({id: culture + '-' + focus, world: 23, culture, focus, site: {x: 0, z: 0}, link: {x: 420, z: 0}, resource: {x: -160, z: 90}}, o || {});
const lay = s => AM(H.village(s), s);
const worlds = [23, 5, 77, 1009, 4242], bad = [];
for (const c of ROWS) for (const f of Object.keys(H.CULTURES[c].works)) for (const w of worlds) {
  const v = lay(spec(c, f, {world: w}));
  if (v.error || v.records.length < 10 || !(v.census.pop <= 500)) bad.push(c + '/' + f + '/' + w + ': ' + (v.error || v.census.pop));
}
T.ok('every row and focus lays a village on five worlds, under 500 people', bad.length === 0, bad.slice(0, 3).join(' | '));
T.neg('a culture with no row is refused', c => !lay(spec(c, 'farming')).error, 'nonesuch', 'archmen_strand');
const popOf = c => lay(spec(c, 'farming')).census.pop;
T.ok('the chief\'s village is the small town: bigger than a village, under 500', popOf('archmen_laterite_seat') > popOf('archmen_laterite') * 1.5 && popOf('archmen_laterite_seat') <= 500,
  popOf('archmen_laterite_seat') + ' vs ' + popOf('archmen_laterite'));
T.ok('the seat\'s civic building is the great house, its shrine the stepped platform', ROWS.filter(c => /_seat$/.test(c)).every(c => H.CULTURES[c].civic === 'amf_great_house' && H.CULTURES[c].religious === 'amf_platform_shrine'));
T.neg('herds only where the land bears them: ranch on the plateau alone', r => GROUNDS.every(g => !!H.CULTURES['archmen_' + g].works.ranch === (g === 'laterite')) && !r.works.ranch,
  Object.assign({}, H.CULTURES.archmen_lake, {works: {ranch: []}}), H.CULTURES.archmen_lake);

/* every house record gets AMMOD's options; the house is the same build after build, keeps every rule and fits its box */
const recs = [];for (const c of ROWS) for (const f of Object.keys(H.CULTURES[c].works)) for (const r of lay(spec(c, f)).records) if (r.archmen && r.archmen.standing) recs.push([c, r]);
const houseOf = r => AMMOD.house(Object.assign({id: r.id}, r.archmen));
const sameErr = [], ruleErr = [], fitErr = [];
for (const [c, r] of recs) {
  const a = houseOf(r), b = houseOf(r);
  if (AMMOD.signature(a) !== AMMOD.signature(b)) sameErr.push(r.id);
  const v = AMMOD.validate(a); if (v.length) ruleErr.push(r.id + ': ' + JSON.stringify(v[0]).slice(0, 90));
  const p = H.CULTURES[c].pending[r.key]; if (a.lot.w > p.w + 1e-6 || a.lot.d > p.d + 1e-6) fitErr.push(r.key + ' ' + a.lot.w + 'x' + a.lot.d);
}
T.ok('every placed record draws the same house build after build (' + recs.length + ' houses)', recs.length > 100 && !sameErr.length, sameErr.slice(0, 3).join(', '));
T.ok('every placed house keeps every rule', !ruleErr.length, ruleErr.slice(0, 3).join(' | '));
T.ok('every placed house fits the box its record holds', !fitErr.length, fitErr.slice(0, 4).join(', '));
T.neg('a house\'s seed is keyed by its record id, not by the order of draws', ids => {
  const s = id => { const v = {id: 'v', records: [{id, key: 'am_strand_commoner'}]}; AM(v, {culture: 'archmen_strand', world: 23}); return v.records[0].archmen.seed; };
  return s(ids[0]) !== s(ids[1]);
}, ['v:1', 'v:1'], ['v:1', 'v:2']);
const works = lay(spec('archmen_laterite', 'ranch')).records.filter(r => r.archmen && r.archmen.standing).map(r => r.archmen.work);
T.ok('who lives there follows the focus (the plateau\'s ranch villages are herders)', works.length && works.every(w => w === 'herder'));

/* about one village in four keeps a palisade, keyed by the world and the village's id; its ring holds the village's houses */
const n = 400, pal = Array.from({length: n}, (_, i) => AM.hasPalisade(23, 'am-v' + i)).filter(Boolean).length;
T.neg('about one village in four keeps a palisade (' + pal + ' of ' + n + ')', k => k > n * .18 && k < n * .32, n * .6, pal);
let withP = null;for (let i = 0; i < 40 && !withP; i++) { const v = lay(spec('archmen_strand', 'fishing', {id: 'am-v' + i})); if (v.palisade) withP = v; }
const inside = v => v.records.filter(r => r.role !== 'works').every(r => Math.hypot(r.x - v.palisade.x, r.z - v.palisade.z) + Math.hypot(r.w, r.d) / 2 <= v.palisade.r + 1e-6);
T.ok('a palisaded village\'s ring holds its houses and turns its gate to the link', !!withP && inside(withP) && Math.abs(withP.palisade.gate - Math.PI / 2) < 1e-6,
  withP ? JSON.stringify(withP.palisade) : 'none of 40');
T.done();
