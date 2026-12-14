// node core/camp/test-camp-pirate-cove.js: the pirate cove (53-camp-pirate-cove.js; core/camp/PLAN-PIRATE-COVE.md).
// Over 10,000 seeds every required slot filled and laid, one berth a hull, beds and cages matching the census, the strand's
// order held (tribute, gate, berths at the water; boss and vault behind), hazard gaps downwind, hidden faces past the
// screen; each cove rule a fault and a fix (tools/ktest.js). The skiff posts' row pitches a band of 8 to 16.
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
const T = require('../../tools/ktest.js')(__filename);
global.window = global;
load('core/rand/08-core-rand.js');
load('core/space/20-core-space.js');
const CAMP = fs.readdirSync(__dirname).filter(f => /^\d\d-camp-.*\.js$/.test(f)).sort();
CAMP.filter(f => f !== '53-camp-pirate-cove.js').forEach(f => load('core/camp/' + f));

// ---- opt-in: loading 53 adds only the kautoan_rovers row and moves no other census
const rowsBefore = Object.keys(KCAMP.CULTURES).sort();
const digest = () => JSON.stringify([0, 1, 2, 3].map(w => KCAMP.census({ id: 'band-' + w, world: w, culture: 'outlaw', program: KCAMP.CULTURES.outlaw.program })));
const before = digest();
load('core/camp/53-camp-pirate-cove.js');
const rowsAfter = Object.keys(KCAMP.CULTURES).sort();
T.ok('loading 53 adds only the kautoan_rovers row and moves no outlaw census',
  digest() === before && rowsAfter.length === rowsBefore.length + 1 && rowsAfter.filter(k => rowsBefore.indexOf(k) < 0)[0] === 'kautoan_rovers');

const COVE = KCAMP.pirateCove, REQ = KCAMP.outlawHQ.REQUIRED;
const KIT = [{ kind: 'kr_careen', need: { area: 300 } }, { kind: 'kr_ancestor', need: { area: 30 } }];
const HULLS = { foothold: [{ id: 'h0', kind: 'lanong' }],
  established: [{ id: 'h0', kind: 'lanong' }, { id: 'h1', kind: 'lanong' }, { id: 'h2', kind: 'karakoa' }],
  surge: [{ id: 'h0', kind: 'lanong' }, { id: 'h1', kind: 'lanong' }, { id: 'h2', kind: 'karakoa' }] };
const STAGES = ['foothold', 'established', 'surge'];
const WINDS = [[0, -1], [0, 1], null, [0.6, -0.8]];
const make = (w, extra) => { const st = STAGES[w % 3]; return COVE(Object.assign({ id: 'cove-' + w, world: w, faction: 'PF-02', prefix: 'kr_',
  stage: st, hulls: HULLS[st], kit: KIT, goods: { spice: 400, cloth: 600, tools: 300 }, density: { spice: 500, cloth: 300, tools: 1500 },
  site: { x: 10, z: -5, axis: [0, 1], width: 30, wind: WINDS[w % 4] } }, extra || {})); };

// ---- the sweep
let bad = null, bands = { foothold: [1e9, 0], established: [1e9, 0], surge: [1e9, 0] }, order = null;
for (let w = 0; w < 10000; w++) {
  const r = make(w), b = bands[r.stage];
  b[0] = Math.min(b[0], r.census.total); b[1] = Math.max(b[1], r.census.total);
  if (r.error && !bad) bad = 'seed ' + w + ': ' + r.error;
  const at = k => r.slots.find(s => s.kind === k).at;
  if (!order && !(at('tribute').s1 <= at('gate').s0 && at('gate').s1 <= at('mounts').s0 && at('mounts').s1 <= at('boss').s0 &&
      at('mounts').s1 <= at('vault').s0 && r.berths.length === r.hulls.length)) order = 'seed ' + w;
}
T.ok('every required slot filled and laid, census, beds, cages, berths and hazard gaps hold (10,000 seeds)', !bad, bad || 'all clean');
T.ok('the band follows the stage (foothold 25-35, established 35-50, surge 50-60)',
  bands.foothold[0] >= 25 && bands.foothold[1] <= 35 && bands.established[0] >= 35 && bands.established[1] <= 50 &&
  bands.surge[0] >= 50 && bands.surge[1] <= 60, JSON.stringify(bands));
T.ok('the strand runs tribute, gate, berths, then the boss and the vault behind them', !order, order || 'held');

const a1 = JSON.stringify(make(7)); make(8); make(9);
T.ok('the same id and world give the same cove, whatever was drawn before', JSON.stringify(make(7)) === a1);
const sh = make(3, { stage: 'shattered' });
T.ok('a shattered cove keeps every slot and every berth, and sleeps no one',
  !sh.error && sh.census.total === 0 && REQ.every(k => sh.slots.some(s => s.kind === k)) && sh.berths.length === sh.hulls.length, sh.error);
const sunk = make(4, { hulls: [{ id: 'h0', kind: 'lanong' }, { id: 'h1', kind: 'karakoa', sunk: true }] });
T.ok('a sunk hull keeps its berth', !sunk.error && sunk.berths.some(b => b.hull === 'h1' && b.sunk));
T.ok('the record names oars, shipwrights and berths for the contract roles', make(5).labels.smiths === 'shipwrights' && make(5).form === 'cove');

// ---- the cove's rules, each a fault and a fix
const base = make(11);
const extraBerth = JSON.parse(JSON.stringify(base)); extraBerth.berths.push({ hull: 'ghost', slot: 'x', s0: 0, s1: 1 });
T.neg('a berth with no hull is caught', r => COVE.RULES.berths(r).length === 0, extraBerth, base);
const lost = JSON.parse(JSON.stringify(base)); lost.berths.pop();
T.neg('a hull with no berth is caught', r => COVE.RULES.berths(r).length === 0, lost, base);
const flip = JSON.parse(JSON.stringify(base)), bs = flip.slots.find(s => s.kind === 'boss'), gt = flip.slots.find(s => s.kind === 'gate');
[bs.at, gt.at] = [gt.at, bs.at];
T.neg('a boss at the waterline is caught', r => COVE.RULES.strand(r).length === 0, flip, base);
const trib = JSON.parse(JSON.stringify(base)); trib.slots.find(s => s.kind === 'tribute').at = Object.assign({}, trib.slots.find(s => s.kind === 'beds').at);
T.neg('a tribute inside the gate is caught', r => COVE.RULES.strand(r).length === 0, trib, base);

const wind = [0, -1], near = make(12, { site: { x: 0, z: 0, axis: [0, 1], wind } }), forgeNear = JSON.parse(JSON.stringify(near));
const bedsAt = forgeNear.slots.find(s => s.kind === 'beds').at, fg = forgeNear.slots.find(s => s.kind === 'forge');
fg.at = { x: bedsAt.x, z: bedsAt.s0 - 4, r: 2, s0: bedsAt.s0 - 6, s1: bedsAt.s0 - 2, side: 0 };
T.neg('a forge beside the beds is caught (the contract\'s 20 m gap)', r => KCAMP.outlawHQ.RULES.hazards(r, { site: { wind } }).length === 0, forgeNear, near);
const inland = make(13, { site: { x: 0, z: 0, axis: [0, 1], wind: [0, 1] } });
T.ok('a wind blowing inland puts the forge at the back, past the beds, and still downwind',
  !inland.error && inland.slots.find(s => s.kind === 'forge').at.s0 > inland.slots.find(s => s.kind === 'boss').at.s1);
const seaward = make(14, { site: { x: 0, z: 0, axis: [0, 1], wind: [0, -1] } });
T.ok('a wind blowing out to sea puts the forge by the mouth, before the beds',
  !seaward.error && seaward.slots.find(s => s.kind === 'forge').at.s1 < seaward.slots.find(s => s.kind === 'beds').at.s0);

const faces = h => make(15, { faces: { cages: { fill: { fill: 'piece', key: 'kr_net_shed' }, hidden: h } }, site: { x: 0, z: 0, axis: [0, 1], screen: 5000 } });
T.neg('a hidden part inside the screen, in sight of the water, is caught', r => COVE.RULES.faces(r, { site: { screen: 5000 } }).length === 0, faces(true), faces(false));
const masked = make(16, { faces: { vault: { fill: { fill: 'piece', key: 'kr_smokehouse' }, hidden: true } } });
T.ok('unmask drops the faces and leaves the record untouched', !COVE.unmask(masked).slots.some(s => s.face) && masked.slots.some(s => s.face));

// ---- the skiff posts: KCAMP.outlawCamp on the kautoan_rovers row
const valley = (x, z) => { const a = Math.abs(x); return a <= 250 ? 0.0025 * a * a : Math.max(36, 156.25 - 0.8 * (a - 250)); };   /* a lane on the floor, a crest at 250, a hollow behind */
const G = valley, road = [[0, -400], [0, 400]], cover = (x, z) => Math.hypot(x - 150, z - 100) < 15 ? 1 : 0;
let pbad = null, pmin = 1e9, pmax = 0;
for (let w = 0; w < 200; w++) {
  const p = KCAMP.outlawCamp({ id: 'post-' + w, world: w, culture: 'kautoan_rovers', road, ground: { h: G, ok: () => true }, cover, box: { x0: 40, z0: -300, x1: 420, z1: 300 } });
  if (p.error && !pbad) pbad = 'seed ' + w + ': ' + p.error;
  const n = p.census.people.length; pmin = Math.min(pmin, n); pmax = Math.max(pmax, n);
}
T.ok('a skiff post pitches a band of 8 to 16 out of sight of its lane (200 seeds)', !pbad && pmin >= 8 && pmax <= 16, pbad || pmin + '-' + pmax);
T.done();
