// node core/camp/outlaws/test-camp-salt-thirsters.js: the Salt-Thirsters' sub-camp rows and their culvert HQ
// (54-camp-salt-thirsters.js; kits/salt-thirsters/PLAN.md S4). The rows' bands are 12-30 and pitch clean; the HQ puts every
// slot in the chamber built for it over every stage and 1,600 seeds, each chamber's floor holds what it is allotted, the forge
// keeps its gap downwind of the beds, and the cistern, jars and sacks hold the dry season's store (tools/ktest.js).
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
const T = require('../../../tools/ktest.js')(__filename);
global.window = global;
load('core/rand/08-core-rand.js');
load('core/space/20-core-space.js');
fs.readdirSync(path.join(ROOT, 'core', 'camp')).filter(f => /^\d\d-camp-.*\.js$/.test(f)).sort().forEach(f => load('core/camp/' + f));
const rows = Object.keys(KCAMP.CULTURES).length;
load('core/camp/outlaws/54-camp-salt-thirsters.js');
const S = KCAMP.saltThirsters;
T.ok('54 adds two rows and KCAMP.saltThirsters', Object.keys(KCAMP.CULTURES).length === rows + 2 && typeof S.hq === 'function' && typeof S.sub === 'function');

// ---- the sub-camps: 12 to 30, every key boxed, pitched without overlaps
for (const c of ['saltthirster_solta', 'saltthirster_road']) {
  const ROW = KCAMP.CULTURES[c], pops = [], bad = [];
  for (let w = 0; w < 200; w++) {
    const sb = S.sub({ id: c + '-' + w, world: w, culture: c });
    pops.push(sb.census.pop);
    if (sb.camp.error || KCAMP.check(sb.camp).overlaps) bad.push(w);
  }
  T.ok(c + ': a sub-camp holds 12 to 30 (200 seeds)', pops.every(p => p >= 12 && p <= 30), Math.min(...pops) + '-' + Math.max(...pops));
  const keys = ROW.program.tents.concat(ROW.program.pens).map(t => t.key);
  T.ok(c + ': every key has a kind and a box', keys.every(k => ROW.kind(k) && ROW.pending[k] && ROW.pending[k].w > 0), keys.join(','));
  T.ok(c + ': pitches clean on flat ground (200 seeds)', bad.length === 0, bad.slice(0, 5).join(','));
}

// ---- the HQ in the culvert
const WANT = { boss: 'court', vault: 'court', store: 'stores', forge: 'forge', cages: 'cages', beds: 'quarters', gate: 'gate' };
const OUT = ['mounts', 'fence', 'tribute'];
const faults = [], misplaced = [], outside = [], overfull = [];
let n = 0;
for (const stage of ['foothold', 'established', 'surge', 'bought-back']) for (let w = 0; w < 400; w++) {
  const R = S.hq({ world: w, stage }); n++;
  if (R.faults.length) faults.push(stage + ' ' + w + ': ' + R.faults[0]);
  R.slots.forEach(s => {
    if (WANT[s.kind] && (!s.at || s.at.bay !== WANT[s.kind])) misplaced.push(stage + ' ' + w + ' ' + s.kind + '->' + (s.at && s.at.bay));
    if (OUT.includes(s.kind) && s.at && (s.at.bay || s.at.x > S.CULVERT.x0)) outside.push(stage + ' ' + w + ' ' + s.kind);
  });
  R.bays.forEach(b => { if (b.area > b.floor) overfull.push(stage + ' ' + w + ' ' + b.id + ' ' + b.area.toFixed(0) + '/' + b.floor.toFixed(0)); });
}
T.ok('the HQ keeps every rule over every stage (' + n + ' draws)', faults.length === 0, faults.slice(0, 3).join(' | '));
T.ok('every slot lands in the chamber built for it', misplaced.length === 0, misplaced.slice(0, 3).join(' | '));
T.ok('the mounts, the fence and the tribute stand outside the west mouth', outside.length === 0, outside.slice(0, 3).join(' | '));
T.ok('every chamber\'s floor holds what it is allotted', overfull.length === 0, overfull.slice(0, 3).join(' | '));
const R = S.hq({ world: 3 });
const store = R.slots.find(s => s.kind === 'store'), water = store.need.goods.find(g => g.good === 'water');
T.ok('the cistern holds the dry season\'s water', water && water.kg <= S.CONTAINERS[0].cap_kg, water && water.kg.toFixed(0) + ' kg in ' + S.CONTAINERS[0].cap_kg);
T.ok('the stolen salt is in the store', store.need.goods.some(g => g.good === 'salt'));
T.ok('deterministic', JSON.stringify(S.hq({ world: 9 })) === JSON.stringify(S.hq({ world: 9 })));

// ---- negatives: each fault caught, then fixed
const fx = (o) => KCAMP.outlawHQ(o).faults;
const base = () => { const r = S.hq({ world: 5 }); return { id: 'sth-hq', world: 5, faction: 'BF-05', prefix: 'sth_', fills: S.FILLS, goods: S.GOODS, storeDays: S.STORE_DAYS, mountsPer: 0.3, containers: S.containers('sth-hq'), census: r.census, shell: r.bays.map(b => Object.assign({}, b)), site: { form: 'shell', x: S.CULVERT.x0 - 12, z: 0, wind: [1, 0] } }; };
const holds = o => fx(o).length === 0;
let o = base(); o.containers['sth-hq:store'] = [{ good: 'water', cap_kg: 20000, cap_m3: 20, n: 1 }].concat(S.CONTAINERS.slice(1));
T.neg('a cistern too small for the dry season', holds, o, base());
o = base(); o.shell.find(b => b.id === 'forge').at = { x: -58, z: 5.6 };
T.neg('a forge upwind of the quarters', holds, o, base());
const placed = o => KCAMP.outlawHQ(o).slots.every(s => (!WANT[s.kind] || (s.at && s.at.bay === WANT[s.kind])) && (!OUT.includes(s.kind) || !(s.at && s.at.bay)));
o = base(); o.shell.find(b => b.id === 'gate').area += 200;
T.neg('a gate chamber big enough to swallow the pen', placed, o, base());
T.done();
