// node core/camp/outlaws/test-camp-ifrilen.js: the Ifrilen (BF-14), core/camp/outlaws/58-camp-ifrilen.js
// (kits/eastern-abyssal/PLAN-IFRILEN.md IF4). Opt-in; over 3,000 seeds every HQ is whole, its herd standing and penned,
// its stores and vault in their drawn containers; the beasts table matches the fauna records; negatives with fault and fix.
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
const T = require('../../../tools/ktest.js')(__filename);
global.window = global;
load('core/rand/08-core-rand.js');
load('core/space/20-core-space.js');
fs.readdirSync(path.join(ROOT, 'core/camp')).filter(f => /^\d\d-camp-.*\.js$/.test(f)).sort().forEach(f => load('core/camp/' + f));
load('core/camp/herd/57-camp-herd.js');

// ---- opt-in: loading 58 adds the ifrilen row and nothing else
const before = Object.keys(KCAMP.CULTURES).sort().join();
load('core/camp/outlaws/58-camp-ifrilen.js');
const after = Object.keys(KCAMP.CULTURES).filter(k => k !== 'ifrilen').sort().join();
T.ok('loading 58 adds only the ifrilen row', before === after && !!KCAMP.CULTURES.ifrilen && !!KCAMP.ifrilen);

const I = KCAMP.ifrilen;
// ---- the sweep
let bad = null, seen = { foothold: 0, established: 0, surge: 0 };
for (let w = 0; w < 3000; w++) {
  const st = ['foothold', 'established', 'surge'][w % 3], r = I.hq({ world: w, stage: st });
  seen[st]++;
  if (r.error && !bad) { bad = st + ' ' + w + ': ' + r.error; continue; }
  const F = r.slots.find(s => s.kind === 'fence'), M = r.slots.find(s => s.kind === 'mounts');
  if (!(F.fill.fill === 'none') && !bad) bad = w + ': the fence is not absent';
  if (M.need.mounts !== r.herd.penned && !bad) bad = w + ': mounts ' + M.need.mounts + ' vs herd ' + r.herd.penned;
  if (KCAMP.herd.check(r.herd, I.BEASTS).length && !bad) bad = w + ': ' + KCAMP.herd.check(r.herd, I.BEASTS)[0];
  if (r.herd.classes.great !== 1 && !bad) bad = w + ': the Ostler has no great lizard';
}
T.ok('over 3,000 seeds every Ifrilen HQ is whole, its herd standing, penned and fed, its stores in their containers', !bad, bad);

const E = I.hq({ world: 7, stage: 'established' });
T.ok('the HQ keeps a clutch yard sized by the clutches, a wallow and a breaking ring',
  ['ifr_clutch_yard', 'ifr_wallow', 'ifr_breaking_ring'].every(k => E.slots.some(s => s.kind === k)) &&
  E.slots.find(s => s.kind === 'ifr_clutch_yard').need.clutches === E.herd.clutches);
T.ok('the store keeps salt-rice, fish and fodder, not plain grain', (() => {
  const G = E.slots.find(s => s.kind === 'store').need.goods, kg = k => (G.find(x => x.good === k) || { kg: 0 }).kg;
  return kg('salt-rice') > 0 && kg('fish') > 0 && kg('fodder') > 0 && kg('grain') === 0 && kg('water') === 0; })());
T.ok('the boss slot is the Ostler\'s deck', E.slots.find(s => s.kind === 'boss').fill.key === 'ifr_ostler_deck');
T.ok('the sub-camp row lies up 12 to 30 with lizards on its pickets', KCAMP.CULTURES.ifrilen.band[0] === 12 &&
  KCAMP.CULTURES.ifrilen.program.pens.some(p => p.key === 'ifr_picket'));

// ---- the beasts table against kits/fauna's records
const FA = fs.readFileSync(path.join(ROOT, 'kits/fauna/krator-fauna-abyss.js'), 'utf8');
const rec = key => { const i = FA.indexOf("key: '" + key + "'"); return FA.slice(i, FA.indexOf('build: function', i)); };
const RL = rec('riding-lizard'), PL = rec('pack-lizard'), B = I.BEASTS.rows;
const n = (s, re) => Number((s.match(re) || [])[1]);
T.ok('the riding lizard row is the fauna record\'s (mass, footprint, clutch, lifespan, the great breed)',
  B['riding-lizard'].mass === n(RL, /data: \{ mass: ([\d.]+)/) && B['riding-lizard'].foot.w === n(RL, /\bw: ([\d.]+), d:/) &&
  B['riding-lizard'].foot.l === n(RL, /\bd: ([\d.]+), h:/) && B['riding-lizard'].breed.litter === n(RL, /litter: (\d+)/) &&
  B['riding-lizard'].breed.life === n(RL, /lifespan: (\d+)/) && B['great-lizard'].mass === n(RL, /great: \{ scale: [\d.]+, mass: (\d+)/));
T.ok('the pack lizard row is the fauna record\'s', B['pack-lizard'].mass === n(PL, /data: \{ mass: ([\d.]+)/) &&
  B['pack-lizard'].foot.l === n(PL, /\bd: ([\d.]+), h:/) && B['pack-lizard'].breed.litter === n(PL, /litter: (\d+)/) &&
  B['pack-lizard'].breed.life === n(PL, /lifespan: (\d+)/));

// ---- negatives
T.neg('a store over its drawn containers is caught', c => !I.hq({ world: 5, stage: 'surge', containers: c }).error,
  { 'ifr-hq:store': [{ good: 'fish', cap_kg: 30, cap_m3: 0.1, n: 10 }, { good: 'salt-rice', cap_kg: 50, cap_m3: 0.07, n: 28 }, { good: 'fodder', cap_kg: 40, cap_m3: 0.27, n: 60 }], 'ifr-hq:vault': I.CONTAINERS.vault },
  I.containers('ifr-hq'));
T.neg('a vault over its chests is caught', c => !I.hq({ world: 5, stage: 'surge', census: 150, containers: c }).error,
  { 'ifr-hq:store': I.CONTAINERS.store, 'ifr-hq:vault': [{ good: 'silver', cap_kg: 60, cap_m3: 0.03, n: 1 }] },
  I.containers('ifr-hq'));
T.done();
