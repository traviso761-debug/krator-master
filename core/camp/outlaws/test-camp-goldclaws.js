// node core/camp/outlaws/test-camp-goldclaws.js: the Goldclaws' sub-camp row and HQ (56-camp-goldclaws.js;
// kits/lizardmen/PLAN-GOLDCLAWS.md F3). The row's band is 12-30 with no mounts and its camp hides from the road; the HQ fills
// every slot it has with the lf pieces, leaves cages, fence, tribute and mounts absent, takes its census by caste from the
// detachment, keeps no fire gap, and its trays and baskets hold what the vault and store must (tools/ktest.js).
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
const T = require('../../../tools/ktest.js')(__filename);
global.window = global;
load('core/rand/08-core-rand.js');
load('core/space/20-core-space.js');
fs.readdirSync(path.join(ROOT, 'core', 'camp')).filter(f => /^\d\d-camp-.*\.js$/.test(f)).sort().forEach(f => load('core/camp/' + f));
const rows = Object.keys(KCAMP.CULTURES).length;
load('core/camp/outlaws/56-camp-goldclaws.js');
const GC = KCAMP.goldclaws, ROW = KCAMP.CULTURES.goldclaws;
T.ok('56 adds one row (goldclaws) and KCAMP.goldclaws', Object.keys(KCAMP.CULTURES).length === rows + 1 && !!ROW && typeof GC.hq === 'function');

// ---- the sub-camp: 12 to 30 on foot, every key boxed, hidden from the road with its lookouts posted
const pops = [], mounts = [];
for (let w = 0; w < 200; w++) { const c = KCAMP.census({ id: 'lf-sub-' + w, world: w, culture: 'goldclaws', program: ROW.program }); pops.push(c.pop); mounts.push(c.mounts || 0); }
T.ok('a sub-camp holds 12 to 30 and keeps no mounts (200 seeds)', pops.every(p => p >= 12 && p <= 30) && mounts.every(m => m === 0), Math.min(...pops) + '-' + Math.max(...pops));
const keys = ROW.program.tents.map(t => t.key);
T.ok('every key of the programme has a kind and a box, and there is no pen', keys.every(k => ROW.kind(k) && ROW.pending[k] && ROW.pending[k].w > 0) && ROW.program.pens.length === 0, keys.join(','));
const G = (x, z) => 40 * Math.exp(-Math.pow((x - 250) / 40, 2)) + (x > 250 ? 25 : 0);   /* a ridge between the road and the camp */
const road = []; for (let z = -400; z <= 400; z += 20) road.push([0, z]);
const cover = (x, z) => (x > 120 && x < 240 ? 0.7 : 0.1);
const OC = KCAMP.outlawCamp({ id: 'lf-sub-gihon', world: 7, culture: 'goldclaws', road, ground: { h: G, ok: () => true }, cover, box: { x0: 40, z0: -300, x1: 420, z1: 300 } });
T.ok('the sub-camp pitches out of sight with its watch posted', !OC.error && OC.camp.records.length > 0 && KCAMP.check(OC.camp).overlaps === 0 &&
  OC.census.people.filter(p => p.role === 'lookout').length === 2 * OC.lookouts.length, OC.error || OC.camp.records.length + ' pitched');

// ---- the HQ from the detachment: its castes, its stage, its gold
const SPEC = w => ({ id: 'goldclaws', world: w, name: 'the Goldclaws', faction: 'BF-13', sponsor: { polity: 'lizardmen', seat: 'komodo' },
  prey: { roads: ['road.sw-gh'], goods: ['gold'], past: 0.5 }, leader: { id: 'recurrent-interdictor', caste: 'interpreter', flaw: 'gorget' },
  sites: [{ id: 'shelf', x: 942, z: 1623 }], day: 0 });
const bad = [];
let n = 0;
for (let w = 0; w < 2000; w++) {
  const D = KCAMP.detachment(SPEC(w));
  if (w % 3 === 1) D.stage = 'surge', D.census.castes.line += 22, D.census.total += 22, D.census.start = D.census.total;   /* a surge's reprisal party */
  if (w % 5 === 2) D.hoard.now.gold = 1 + (w % 359);
  const R = GC.hq({ detachment: D, site: { form: ['open', 'canyon'][w % 2], x: 0, z: 0, axis: [0, 1], length: 300, width: 70, wind: [0, -1] } }); n++;
  if (R.error || R.faults.length) bad.push(w + ': ' + (R.error || R.faults[0]));
  else if (R.census.total !== D.census.total) bad.push(w + ': census ' + R.census.total + ' not ' + D.census.total);
  else { const L = R.slots.filter(s => s.at && s.at.r > 0); for (let i = 0; i < L.length; i++) for (let j = i + 1; j < L.length; j++) {
    const a = L[i].at, b = L[j].at, gap = R.form === 'canyon' ? Math.max(a.s0, b.s0) - Math.min(a.s1, b.s1) : Math.hypot(a.x - b.x, a.z - b.z) - a.r - b.r;
    if (gap < -1e-6) bad.push(w + ': ' + L[i].kind + ' and ' + L[j].kind + ' overlap'); } }
}
T.ok('the HQ keeps every rule over ' + n + ' detachments, open and canyon (a 70 m floor: the coil is 80 m by 62 m), surge and gold, and no two slots overlap', bad.length === 0, bad.slice(0, 3).join(' | '));
const D3 = KCAMP.detachment(SPEC(3)); D3.hoard.now.gold = 120;
const H = GC.hq({ detachment: D3 }), by = {};
H.slots.forEach(s => { by[s.kind] = s; });
T.ok('every slot they have takes an lf piece', by.boss.fill.key === 'lf-seat' && by.vault.fill.key === 'lf-weighfloor' && by.store.fill.key === 'lf-granary' &&
  by.forge.fill.key === 'lf-mend' && by.beds.fill.key === 'lf-coil' && by.gate.fill.key === 'lf-gate' && by.lf_larder.fill.key === 'lf-larder', JSON.stringify(by.boss.fill));
T.ok('cages, fence, tribute and mounts are absent and unlaid', ['cages', 'fence', 'tribute', 'mounts'].every(k => by[k].fill.fill === 'none' && !by[k].at));
T.ok('the mending bench is cold: no hazard', !by.forge.hazard);
T.ok('the census is the castes, the Interpreter the boss', H.census.castes.interpreter === 1 && H.census.roles.boss === 1 && H.census.roles.captives === 0 &&
  H.census.roles.lieutenants === D3.census.castes.bulwark && H.census.total === D3.census.total);
T.ok('the vault holds the hoard\'s gold', by.vault.need.goods[0].good === 'gold' && by.vault.need.goods[0].kg === 120, JSON.stringify(by.vault.need.goods));
T.neg('the trays are caught when the hoard outgrows them', kg => { const D = KCAMP.detachment(SPEC(4)); D.hoard.now.gold = kg; return !GC.hq({ detachment: D }).error; }, 400, 300);
const DR = KCAMP.detachment(SPEC(5)); KCAMP.detachment.breakUp(DR, 40, 'hq', 'xanadu-escort');
const HR = GC.hq({ detachment: DR });
T.ok('a broken detachment\'s HQ is the reforming stage: empty, every slot kept', !HR.error && HR.stage === 'reforming' && HR.census.total === 0, HR.error);
T.done();
