// node core/camp/outlaws/test-camp-glass-eaters.js: the Glass-Eaters' sub-camp row and HQ (53-camp-glass-eaters.js;
// kits/yuni/PLAN-GLASS-EATERS.md G4). The row's band is 12-30 and its camp hides from the road; the HQ in its canyon fills
// every slot with the kit's pieces over every stage and 2,000 seeds, keeps the fire and fumes from the beds, and its magazine's
// containers hold the store's goods (tools/ktest.js).
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
const T = require('../../../tools/ktest.js')(__filename);
global.window = global;
load('core/rand/08-core-rand.js');
load('core/space/20-core-space.js');
fs.readdirSync(path.join(ROOT, 'core', 'camp')).filter(f => /^\d\d-camp-.*\.js$/.test(f)).sort().forEach(f => load('core/camp/' + f));
const rows = Object.keys(KCAMP.CULTURES).length;
load('core/camp/outlaws/53-camp-glass-eaters.js');
const GE = KCAMP.glassEaters, ROW = KCAMP.CULTURES.glass_eaters;
T.ok('53 adds one row (glass_eaters) and KCAMP.glassEaters', Object.keys(KCAMP.CULTURES).length === rows + 1 && !!ROW && typeof GE.hq === 'function');

// ---- the sub-camp: 12 to 30, every key boxed, hidden from the road with its lookouts posted
const pops = [];
for (let w = 0; w < 200; w++) pops.push(KCAMP.census({ id: 'ge-sub-' + w, world: w, culture: 'glass_eaters', program: ROW.program }).pop);
T.ok('a sub-camp holds 12 to 30 (200 seeds)', pops.every(p => p >= 12 && p <= 30), Math.min(...pops) + '-' + Math.max(...pops));
const keys = ROW.program.tents.concat(ROW.program.pens).map(t => t.key);
T.ok('every key of the programme has a kind and a box', keys.every(k => ROW.kind(k) && ROW.pending[k] && ROW.pending[k].w > 0), keys.join(','));
const G = (x, z) => 40 * Math.exp(-Math.pow((x - 250) / 40, 2)) + (x > 250 ? 25 : 0);   /* a ridge between the road and the camp */
const road = []; for (let z = -400; z <= 400; z += 20) road.push([0, z]);
const cover = (x, z) => (x > 120 && x < 240 ? 0.7 : 0.1);
const OC = KCAMP.outlawCamp({ id: 'ge-sub-gate', world: 7, culture: 'glass_eaters', road, ground: { h: G, ok: () => true }, cover, box: { x0: 40, z0: -300, x1: 420, z1: 300 } });
T.ok('the sub-camp pitches out of sight with its watch posted', !OC.error && OC.camp.records.length > 0 && KCAMP.check(OC.camp).overlaps === 0 &&
  OC.census.people.filter(p => p.role === 'lookout').length === 2 * OC.lookouts.length, OC.error || OC.camp.records.length + ' pitched');

// ---- the HQ: every stage, 2,000 seeds
const bad = [], over = [];
let n = 0, maxLen = 0;
for (const stage of ['foothold', 'established', 'surge', 'bought-back', 'shattered']) for (let w = 0; w < 400; w++) {
  const R = GE.hq({ id: 'ge-hq', world: w, stage }); n++;
  if (R.error || R.faults.length) bad.push(stage + ' ' + w + ': ' + (R.error || R.faults[0]));
  if (R.spine && R.spine.overrun) over.push(stage + ' ' + w);
  if (R.spine) maxLen = Math.max(maxLen, R.spine.length || 0);
}
T.ok('the HQ keeps every rule over every stage (' + n + ' draws)', bad.length === 0, bad.slice(0, 3).join(' | '));
T.ok('the HQ fits its 360 m slot (longest spine ' + Math.round(maxLen) + ' m)', over.length === 0, over.slice(0, 3).join(', '));
const H = GE.hq({ id: 'ge-hq', world: 3, stage: 'surge' }), by = {};
H.slots.forEach(s => { by[s.kind] = s; });
T.ok('every required slot takes the kit\'s piece or Davo\'s tower', by.boss.fill.house === 'yu_ge_rich' && by.forge.fill.key === 'yu_ge_retort' &&
  by.store.fill.key === 'yu_ge_magazine' && by.gate.fill.key === 'yu_ge_gatewall' && by.vault.fill.key === 'yu_ge_vault' && by.cages.fill.key === 'yu_ge_cages',
  JSON.stringify(by.boss.fill));
T.ok('the kiln yard and the sulfur shed are laid as kit slots with their hazards', by.ge_kiln && by.ge_sulfur && by.ge_kiln.hazard.kind === 'fire' && by.ge_sulfur.hazard.gap === 40 && !!by.ge_kiln.at);
const store = by.store, goods = {}; (store.need.goods || []).forEach(g => { goods[g.good] = g; });
T.ok('the store carries the band\'s goods with their densities', goods.naphtha && goods.naphtha.density === 700 && goods.kerosene.density === 800 && goods.sulfur.density === 1100,
  JSON.stringify(Object.keys(goods)));

// ---- negatives: a store over its containers, a slot left unfilled
const opts = (o) => Object.assign({ id: 'ge-hq', world: 3, stage: 'surge' }, o);
T.neg('a store holding more naphtha than its jars is caught', o => GE.hq(o).faults.filter(f => /store holds/.test(f)).length === 0,
  opts({ goods: { naphtha: 9000, kerosene: 400, sulfur: 1500 } }), opts());
T.neg('a programme with the retort row unfilled is caught', o => GE.hq(o).faults.filter(f => /forge has no fill/.test(f)).length === 0,
  opts({ fills: Object.assign({}, GE.FILLS, { forge: { fill: 'piece' } }) }), opts());
T.done();
