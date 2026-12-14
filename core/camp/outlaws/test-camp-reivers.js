// node core/camp/outlaws/test-camp-reivers.js: the Red-Chalk Reivers' lie-up row (54-camp-reivers.js; kits/highlands/PLAN-REIVERS.md R3).
// The band's size and people, its camp pitched out of sight of a test road near its lookout, every key drawn by a Reivers
// piece at its pending box, and the opt-in proof (loading 54 moves no other row's census). Each check has a negative.
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..', '..');
const T = require(path.join(ROOT, 'tools', 'ktest.js'))(__filename);
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
global.window = global;
load('core/rand/08-core-rand.js');
load('core/space/20-core-space.js');
['10-camp-cultures.js', '20-camp-census.js', '30-camp-pitch.js', '50-camp-outlaw.js'].forEach(f => load('core/camp/' + f));
const OL = KCAMP.CULTURES.outlaw, digest = () => JSON.stringify([0, 1, 2, 3, 4].map(w => KCAMP.census({ id: 'ol-' + w, world: w, culture: 'outlaw', program: OL.program })));
const before = digest();
load('core/camp/outlaws/54-camp-reivers.js');
const RV = KCAMP.CULTURES.reivers, OP = RV.program;
T.ok('loading 54 adds the reivers row and moves no outlaw census', !!RV && digest() === before && Object.keys(KCAMP.CULTURES).includes('reivers'));

/* the band */
const pops = []; for (let w = 0; w < 200; w++) pops.push(KCAMP.census({ id: 'bf04-sub-' + w, world: w, culture: 'reivers', program: OP }).pop);
const inBand = p => p.every(n => n >= 12 && n <= 30);
T.neg('a lie-up is 12 to 30 people at every seed (200 seeds)', p => inBand(p) && Math.min(...p) <= 14 && Math.max(...p) >= 28,
  [10, ...pops], pops);
const C1 = KCAMP.census({ id: 'bf04-sub-7', world: 3, culture: 'reivers', program: OP });
const people = c => { const r = c.people.reduce((a, p) => (a[p.role] = (a[p.role] || 0) + 1, a), {});
  return r.chief === 1 && r.cook === 1 && r.horseboy === 1 && r.tollman === 1 && (r.raider || 0) > 0 && !c.people.some(p => p.age === 'child' || p.role === 'hunter'); };
T.neg('a corporal, a cook at the mess fire, a horseboy, a tollman at the cairn, the rest raiders and scouts; no families',
  people, KCAMP.census({ id: 'bf04-sub-7', world: 3, culture: 'outlaw', program: OL.program }), C1);
T.ok('the same lie-up has the same people', JSON.stringify(KCAMP.census({ id: 'bf04-sub-7', world: 3, culture: 'reivers', program: OP })) === JSON.stringify(C1));

/* the camp, on a valley with the road on its floor (core/camp/test-camp-outlaw.js's ground): out of sight of the road */
const G = (x, z) => { const a = Math.abs(x); return a <= 250 ? 0.0025 * a * a : Math.max(36, 156.25 - 0.8 * (a - 250)); };
const road = [[0, -400], [0, 400]], cover = (x, z) => Math.hypot(x - 150, z - 100) < 15 ? 1 : 0;
const OC = KCAMP.outlawCamp({ id: 'bf04-sub-7', world: 3, culture: 'reivers', road, ground: { h: G, ok: () => true }, cover, box: { x0: 40, z0: -300, x1: 420, z1: 300 }, water: [{ x: 380, z: 60 }] });
const R = []; for (let z = -400; z <= 400; z += 10) R.push([0, z]);
const seenFromRoad = (x, z, h) => R.some(r => { const ay = G(r[0], r[1]) + 1.6, by = G(x, z) + h, d = Math.hypot(x - r[0], z - r[1]), n = Math.ceil(d / 4);
  for (let k = 1; k < n; k++) { const t = k / n; if (G(r[0] + (x - r[0]) * t, r[1] + (z - r[1]) * t) > ay + (by - ay) * t) return false; } return true; });
const hidden = c => !c.error && !seenFromRoad(c.site.x, c.site.z, 3) && c.camp.records.every(r => !seenFromRoad(r.x, r.z, r.h)) &&
  Math.hypot(c.site.x - c.lookouts[0].x, c.site.z - c.lookouts[0].z) <= 500 && KCAMP.check(c.camp).overlaps === 0;
T.neg('the lie-up pitches out of sight of the road (its site and every tent\'s top), near its lookout, no overlaps',
  hidden, Object.assign({}, OC, { site: { x: 120, z: 0 } }), OC);
const watch = OC.census ? OC.census.people.filter(p => p.role === 'lookout') : [];
T.ok('two of the lie-up watch from each lookout', watch.length === 2 * OC.lookouts.length && watch.every(p => OC.lookouts.some(l => l.id === p.work)), watch.length + ' on ' + OC.lookouts.length);

/* every key is a Reivers piece, at its pending box (kits/highlands 88s RVCODE) */
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.NBHULK = require(path.join(ROOT, 'kits', 'north-basin', 'src', '40-nb-hulk-record.js'));
global.RVMOD = require(path.join(ROOT, 'kits', 'highlands', 'extra', '88p-hl-rv-mod-record.js'));
const RC = require(path.join(ROOT, 'kits', 'highlands', 'extra', '88s-hl-rv-code.js'));
const fits = P => Object.keys(RV.pending).every(k => { const p = P[k]; if (!p) return false; const L = RC.piece(p.kind, 1, p.o).lot;
  return Math.abs(L.w - RV.pending[k].w) < .05 && Math.abs(L.d - RV.pending[k].d) < .05; });
T.neg('every key of the row is a Reivers piece whose lot is its pending box', fits,
  Object.assign({}, KCAMP.reivers.PIECES, { rv_tent: { kind: 'tent', o: { len: 6 } } }), KCAMP.reivers.PIECES);
T.ok('every pitched tent is a key of the row', OC.camp.records.every(r => RV.pending[r.key]), OC.camp.records.map(r => r.key).join(' '));
T.done();
