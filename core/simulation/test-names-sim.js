// node core/simulation/test-names-sim.js: the people's names on the sim (core/names/40-names-sim.js over core/names). A toy town of
// two private houses, a barracks and a Voth embassy, populated by SIM.populate: every actor named from its faction's culture,
// the same name again on a fresh run, a household's own father in a patronym, a rename kept as a delta, search by key, and a
// populate run with the names fragment loaded matching one without it (the fragment draws nothing from SIM.rng).
const fs = require('fs'), path = require('path');
const T = require('../../tools/ktest.js')(__filename);
global.window = global;
const ROOT = path.join(__dirname, '..', '..');
const SIMF = ['77-sim-0-core.js', '77-sim-1-world.js', '77-sim-2-places.js', '77-sim-3-actors.js', '77-sim-4-nav.js', '77-sim-5-motion.js',
  '77-sim-6-population.js'];
const run = f => (0, eval)(fs.readFileSync(path.join(ROOT, f), 'utf8'));
run('core/rand/08-core-rand.js');
fs.readdirSync(path.join(ROOT, 'core', 'names')).filter(f => /^\d\d-.*\.js$/.test(f)).sort().forEach(f => run('core/names/' + f));

function town(o) {
  o = o || {};
  SIMF.forEach(f => run('core/simulation/' + f));
  if (o.names !== false) run('core/names/40-names-sim.js');
  const S = window.SIM;
  S.init({ seed: 7, hour: () => 8, day: () => 0, t: () => 0 });
  ['SLEEP', 'WORK'].forEach(a => S.activity({ id: a, indoor: a === 'SLEEP' }));
  S.faction({ id: 'rep', culture: 'republican' }); S.faction({ id: 'vothemb', culture: 'voth' });
  S.org({ id: 'folk', faction: 'rep' }); S.org({ id: 'legion', faction: 'rep' }); S.org({ id: 'emb', faction: 'vothemb' });
  S.nav.layer('pedestrian', { nodes: [{ id: 0, x: 0, y: 0, z: 0 }, { id: 1, x: 30, y: 0, z: 0 }], edges: [{ id: 0, a: 0, b: 1, kind: 'ground', len: 30, w: 4 }] });
  S.place({ id: 'h1', kind: 'house', x: 0, z: 0, access: 'private', activities: { SLEEP: 4 } });
  S.place({ id: 'h2', kind: 'house', x: 5, z: 0, access: 'private', activities: { SLEEP: 4 } });
  S.place({ id: 'bk', kind: 'barracks', x: 20, z: 0, activities: { SLEEP: 6 } });
  S.place({ id: 'emb', kind: 'embassy', x: 30, z: 0, activities: { SLEEP: 2, WORK: 2 } });
  S.place({ id: 'yard', kind: 'yard', x: 10, z: 0, activities: { WORK: 20 } });
  S.role({ id: 'smith', org: 'folk', homes: ['house'], count: 8, work: { kinds: ['yard'], act: 'WORK' }, sched: [[0, 'SLEEP'], [7, 'WORK'], [19, 'SLEEP']] });
  S.role({ id: 'legionary', org: 'legion', homes: ['barracks'], count: 6, nameRank: 'cadet', sched: [[0, 'SLEEP']] });
  S.role({ id: 'envoy', org: 'emb', homes: ['embassy'], count: 2, sched: [[0, 'SLEEP']] });
  if (o.names !== false) S.names({ scope: 'brekk:' });
  const out = S.populate({ prefix: 'p' });
  if (o.names !== false) S.namesSettle();
  return { S, out };
}

const A = town(), S = A.S, all = S.all('actor');
const N = all.map(a => S.nameOf(a));
T.ok('every actor is named, from its faction (republican: Hajlandsk; voth: Vothic)', N.every(n => n && n.name) &&
  all.filter(a => a.role === 'smith').every(a => S.nameOf(a).culture === 'republic') &&
  all.filter(a => a.role === 'envoy').every(a => S.nameOf(a).culture === 'chichani'), N.map(n => n && n.typed).join(', '));
T.ok('a role\'s nameRank reaches the name (the legion\'s cadets)', all.filter(a => a.role === 'legionary').every(a => S.nameOf(a).rank === 'cadet'));
const B = town(), again = B.S.all('actor').map(a => B.S.nameOf(a).name);
T.ok('a fresh run names everyone the same', JSON.stringify(again) === JSON.stringify(N.map(n => n.name)));
/* the names fragment draws nothing from SIM.rng: populate deals homes the same with it and without it */
const C = town({ names: false }), homesWith = all.map(a => a.id + '@' + a.home).join(), homesWithout = C.S.all('actor').map(a => a.id + '@' + a.home).join();
T.ok('loading the names changes no other draw (populate deals the same homes)', homesWith === homesWithout);
/* kin: in a private house, the first man placed is the father of those placed after him */
const house = all.filter(a => a.home === 'h1').sort((p, q) => p.k - q.k);
const father = house.find(a => S.sexOf(a) === 'm'), after = father ? house.filter(a => a.k > father.k) : [];
const fg = father && S.nameOf(father).given;
const pat = after.map(a => S.nameOf(a)).filter(n => /father/.test(n.gloss));
T.ok('a patronym names the household\'s own father', !!father && pat.length > 0 && pat.every(n => /father's name/.test(n.gloss) && n.name.indexOf(fg) >= 0),
  (fg || 'no father') + ': ' + pat.map(n => n.name).join(', '));
T.neg('the barracks gives no kin (no one there is anyone\'s father)', a => !/father's name/.test(S.nameOf(a).gloss),
  after.find(a => /father's name/.test(S.nameOf(a).gloss)) || all[0], all.find(a => a.home === 'bk'));
/* moving house changes no one's name: the household is the first home (home0) */
const mover = after[0], mn = mover && S.nameOf(mover).name;
if (mover) { mover.home = 'bk'; }
T.ok('moving house keeps the name (kin from the first home)', !!mover && S.nameOf(mover).name === mn && mover.home0 === 'h1', mn);
if (mover) mover.home = 'h1';
/* a rename is a delta on the actor; clearing it restores the drawn name */
const v = all.find(a => a.role === 'smith'), before = S.nameOf(v).name;
S.rename(v, { byname: 'Ironhand', gloss: 'a deed' });
const renamed = S.nameOf(v);
T.ok('a rename adds a byname, kept as a delta', renamed.name === before + ' Ironhand' && v.renamed.length === 1 && /a deed/.test(renamed.gloss));
S.rename(v, null);
T.ok('clearing the deltas gives the drawn name back', S.nameOf(v).name === before && !v.renamed);
/* search: the key ignores marks and case */
const env = all.find(a => a.role === 'envoy'), ek = S.nameOf(env).key.split(' ')[0];
T.ok('search finds an actor by its key', S.findByName(ek.toUpperCase()).indexOf(env) >= 0, ek);
/* sex: an actor's own sex wins, and the name follows it */
const w = all.find(a => a.role === 'smith' && S.sexOf(a) === 'm'); w.sex = 'f';
T.ok('an actor\'s sex field sets the name\'s sex', S.sexOf(w) === 'f' && S.nameOf(w).sex === 'f');
delete w.sex;
/* the export carries the inputs a port draws with */
const ex = S.exportNames(), e0 = ex.find(e => e.id === env.id);
T.ok('exportNames gives each actor\'s culture, scoped id and options', e0 && e0.culture === 'chichani' && e0.sid === 'brekk:' + env.id &&
  KNAMES.person(e0.culture, e0.world, e0.sid, e0.opt).name === S.nameOf(env).name);
/* the culture table */
T.ok('KNAMES.forCulture maps the kits\' and factions\' ids', KNAMES.forCulture('yuni-court') === 'yuni' && KNAMES.forCulture('beast-rider') === 'riders' &&
  KNAMES.forCulture('xanadu-row') === 'xanadu' && KNAMES.forCulture('kulanewa') === 'kulaneva');
T.neg('a culture with no tongue maps to nothing', id => KNAMES.forCulture(id) !== null, 'post-apoc', 'iziz');
T.done();
