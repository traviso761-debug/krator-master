// node core/camp/herd/test-camp-herd.js: the herd ledger (57-camp-herd.js; kits/eastern-abyssal/PLAN-IFRILEN.md IF1) and the
// outlaw HQ's opt-in o.herd (52-camp-outlaw-hq.js). The ledger keeps the herd standing (the young it breeds replace what it
// loses), pens every beast on its own footprint, and feeds it; each rule has a negative with a fault and a fix.
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
const T = require('../../../tools/ktest.js')(__filename);
global.window = global;
load('core/rand/08-core-rand.js');
load('core/space/20-core-space.js');
fs.readdirSync(path.join(ROOT, 'core/camp')).filter(f => /^\d\d-camp-.*\.js$/.test(f)).sort().forEach(f => load('core/camp/' + f));

// ---- opt-in: loading 57 adds no culture row and moves no outlaw HQ
const rows = Object.keys(KCAMP.CULTURES).join();
const hq0 = JSON.stringify(KCAMP.outlawHQ({ id: 'h', world: 3, faction: 'BF-06', prefix: 'ge_', site: { form: 'open', x: 0, z: 0 } }));
load('core/camp/herd/57-camp-herd.js');
T.ok('loading 57 adds no culture row and moves no outlaw HQ', Object.keys(KCAMP.CULTURES).join() === rows &&
  JSON.stringify(KCAMP.outlawHQ({ id: 'h', world: 3, faction: 'BF-06', prefix: 'ge_', site: { form: 'open', x: 0, z: 0 } })) === hq0 && typeof KCAMP.herd === 'function');

// a horse band's table (a mammal: one foal a year) beside a lizard's (a clutch): the ledger is generic
const TB = { lowG: 1, clear: 0.8, appetite: { graze: 0.12, omnivore: 0.016 }, eats: { graze: 'fodder', omnivore: 'fish' }, graze: [],
  rows: { horse: { mass: 450, diet: 'graze', pack: 0, pace: 40, mount: true, foot: { l: 2.4, w: 0.7 },
                   breed: { breakAge: 4, life: 25, litter: 0.6, survive: 0.85, yearly: 0.95 } },
          mule: { mass: 400, diet: 'graze', pack: 90, pace: 30, foot: { l: 2.2, w: 0.7 } },
          lizard: { mass: 340, diet: 'omnivore', pack: 0, pace: 45, mount: true, foot: { l: 3.1, w: 1.65 },
                    breed: { breakAge: 5, life: 35, litter: 14, survive: 0.5, yearly: 0.9, eggs: true } } } };

// ---- the sweep: every rider count from 0 to 200 for both kinds holds its own rules
let bad = null;
for (const kind of ['horse', 'lizard']) for (let r = 0; r <= 200; r++) {
  const H = KCAMP.herd(TB, { kind, riders: r, pack: { kind: 'mule', per: 6 } });
  const f = KCAMP.herd.check(H, TB);
  if (f.length && !bad) bad = kind + ' ' + r + ': ' + f[0];
  if (H.classes.ridden !== r && !bad) bad = kind + ' ' + r + ': ridden ' + H.classes.ridden;
  if (H.penned !== H.pen.stalls.reduce((s, x) => s + x.n, 0) && !bad) bad = kind + ' ' + r + ': penned is not the stalls';
}
T.ok('over 0 to 200 riders, horse and lizard, every herd replaces its losses and pens every beast', !bad, bad);

const L = KCAMP.herd(TB, { kind: 'lizard', riders: 60, pack: { kind: 'mule', per: 6 } });
T.ok('a lizard herd lays clutches in a hatchery, a horse herd foals in its pens', L.hatchery && L.hatchery.clutches === L.classes.breeding &&
  KCAMP.herd(TB, { kind: 'horse', riders: 60 }).hatchery === null);
T.ok('the young are counted in year classes up to the breaking age', L.classes.young.length === 4 && L.classes.young[0] >= L.classes.young[3]);
T.ok('the herd eats: fish for the lizards, fodder for the mules', L.feed.fish > 0 && L.feed.fodder > 0, JSON.stringify(L.feed));
T.ok('a young beast eats less than a grown one', (() => {
  const a = KCAMP.herd(TB, { kind: 'lizard', riders: 10, breeding: 4 }), b = KCAMP.herd(TB, { kind: 'lizard', riders: 10, breeding: 8 });
  const per = (b.feed.fish - a.feed.fish) / (b.penned - a.penned), grown = KCAMP.appetite(TB, 'lizard').fish;
  return per > 0 && per < grown; })());

// ---- the negatives
T.neg('a herd short of breeding stock is caught', o => KCAMP.herd(TB, o).faults.length === 0,
  { kind: 'lizard', riders: 80, breeding: 0 }, { kind: 'lizard', riders: 80 });
T.neg('pens smaller than the beasts are caught', H => KCAMP.herd.check(H, TB).length === 0,
  (() => { const H = KCAMP.herd(TB, { kind: 'lizard', riders: 40 }); return Object.assign({}, H, { pen: Object.assign({}, H.pen, { area: H.pen.area * 0.5 }) }); })(),
  KCAMP.herd(TB, { kind: 'lizard', riders: 40 }));

// ---- the outlaw HQ's o.herd
const base = { id: 'hh', world: 11, faction: 'BF-14', prefix: 'ifr_', census: { total: 100 }, site: { form: 'open', x: 0, z: 0 } };
const C = KCAMP.outlawHQ(base).census.roles, riders = C.boss + C.lieutenants + C.raiders + C.scouts;
const H = KCAMP.herd(TB, { kind: 'lizard', riders, pack: { kind: 'mule', per: 6 } });
const rec = KCAMP.outlawHQ(Object.assign({ herd: H }, base));
const M = rec.slots.find(s => s.kind === 'mounts'), S = rec.slots.find(s => s.kind === 'store');
T.ok('with a herd the mounts slot pens the ledger on its pens\' area', !rec.error && M.need.mounts === H.penned && M.need.area === H.pen.area, rec.error);
T.ok('with a herd the store keeps its feed for the store days', S.need.goods.some(g => g.good === 'fish' && Math.abs(g.kg - H.feed.fish * 14) < 1e-6));
T.neg('a mounts slot that does not pen the herd is caught', o => KCAMP.outlawHQ.RULES.herd(o.rec, o.o).length === 0,
  { rec: { slots: rec.slots.map(s => s.kind === 'mounts' ? Object.assign({}, s, { need: Object.assign({}, s.need, { mounts: 3, area: 18 }) }) : s) }, o: { herd: H } },
  { rec, o: { herd: H } });
T.done();
