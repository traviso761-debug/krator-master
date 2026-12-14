// node core/camp/test-camp-pirate-cove.js: the pirate cove (53-camp-pirate-cove.js; core/camp/PLAN-PIRATE-COVE.md), the
// lake pirates' rows (pirates/54-camp-lake-pirates.js) and PF-02 Tei Lete's (pirates/55-camp-sea-rovers.js): one cove module
// for every pirate kit. Over 10,000 seeds a faction every HQ rule and every cove rule holds
// on every stage; each cove rule has a negative with a fault and a fix (tools/ktest.js).
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
const T = require('../../tools/ktest.js')(__filename);
global.window = global;
load('core/rand/08-core-rand.js');
load('core/space/20-core-space.js');
fs.readdirSync(__dirname).filter(f => /^\d\d-camp-.*\.js$/.test(f)).sort().forEach(f => load('core/camp/' + f));

// ---- opt-in: core/camp's own fragments add no row; the pirates' file adds exactly its two
const rows0 = Object.keys(KCAMP.CULTURES).join(',');
T.ok('53 adds no KCAMP.CULTURES row', !/lake_reavers|bargewreckers/.test(rows0) && typeof KCAMP.pirateCove === 'function');
load('core/camp/pirates/54-camp-lake-pirates.js');
T.ok('the pirates file adds the lake_reavers and bargewreckers rows', Object.keys(KCAMP.CULTURES).join(',') === rows0 + ',lake_reavers,bargewreckers');

const LP = KCAMP.lakePirates, COVE = KCAMP.pirateCove;
const SITE = { x: 10, z: -5, axis: [0.6, 0.8], width: 50, wind: [0.6, 0.8] };
const STAGES = ['foothold', 'established', 'surge', 'unmasked', 'shattered'];
const BANDS = { foothold: [25, 35], established: [35, 50], surge: [50, 60], unmasked: [35, 50], shattered: [0, 0] };
const make = (F, w, extra) => LP.cove(F, Object.assign({ id: 'cove-' + w, world: w, stage: STAGES[w % 5], site: SITE }, extra || {}));

for (const [name, F] of [['Lake Reavers', LP.LAKE_REAVERS], ['Bargewreckers', LP.BARGEWRECKERS]]) {
  let bad = null, band = null;
  for (let w = 0; w < 10000; w++) {
    const r = make(F, w), b = BANDS[r.stage];
    if (r.error && !bad) bad = 'seed ' + w + ' (' + r.stage + '): ' + r.error;
    if ((r.census.total < b[0] || r.census.total > b[1]) && !band) band = 'seed ' + w + ' ' + r.stage + ' ' + r.census.total;
  }
  T.ok(name + ': every HQ and cove rule holds on every stage (10,000 seeds)', !bad, bad || 'all hold');
  T.ok(name + ': the census follows the cove stages (25-35, 35-50, 50-60, shattered 0)', !band, band || 'in band');
}
// the wind blowing seaward puts the hazard slots between the berths and the store, still clear of the beds
const sea = make(LP.LAKE_REAVERS, 21, { site: Object.assign({}, SITE, { wind: [-0.6, -0.8] }) });
T.ok('with the wind blowing to the water the foundry sits below the beds and its gap holds', !sea.error &&
  sea.slots.find(s => s.kind === 'forge').at.s1 < sea.slots.find(s => s.kind === 'beds').at.s0, sea.error || '');
const a1 = JSON.stringify(make(LP.BARGEWRECKERS, 7)); make(LP.BARGEWRECKERS, 8);
T.ok('the same id and world give the same cove, whatever was drawn before', JSON.stringify(make(LP.BARGEWRECKERS, 7)) === a1);
const bw = make(LP.BARGEWRECKERS, 1);   /* established, masked */
T.ok('a masked Bargewreckers cove wears its faces; unmask takes them off and still validates',
  bw.masked && bw.slots.filter(s => s.face).length === 5 && (u => !u.masked && u.stage === 'unmasked' && COVE.validate(u, LP.BARGEWRECKERS).length === 0)(COVE.unmask(bw)));

// ---- the cove rules, each a fault and a fix
const base = make(LP.LAKE_REAVERS, 1), cp = r => JSON.parse(JSON.stringify(r));
T.neg('a berth count that is not the hulls is caught', r => COVE.RULES.berths(r).length === 0,
  (x => { x.slots.find(s => s.kind === 'mounts').need.berths += 1; return x; })(cp(base)), base);
T.neg('a manned cove with no boat is caught', h => !make(LP.LAKE_REAVERS, 1, { hulls: h }).error, [], [{ id: 'a', kind: 'lr_lyeboat', len: 16, beam: 3.4 }]);
T.neg('the boss at the waterline is caught', r => COVE.RULES.strand(r, {}).length === 0,
  (x => { const b = x.slots.find(s => s.kind === 'boss'); b.at.s0 = 2; b.at.s1 = 8; return x; })(cp(base)), base);
T.neg('a tribute post ashore is caught', r => COVE.RULES.strand(r, {}).length === 0,
  (x => { const t = x.slots.find(s => s.kind === 'tribute'); t.at.s0 = 3; t.at.s1 = 6; return x; })(cp(base)), base);
T.neg('a face in the front row of a masked cove is caught', r => COVE.RULES.faces(r).length === 0,
  (x => { const v = x.slots.find(s => s.kind === 'vault'); v.at.s0 = 4; v.at.s1 = 8; return x; })(cp(bw)), bw);
T.neg('an unmasked cove still wearing faces is caught', r => COVE.RULES.faces(r).length === 0,
  Object.assign(cp(bw), { stage: 'unmasked', masked: true }), COVE.unmask(bw));
T.neg('the HQ rules still run: a foundry over the beds is caught', r => COVE.validate(r, LP.LAKE_REAVERS).length === 0,
  (x => { const f = x.slots.find(s => s.kind === 'forge'), b = x.slots.find(s => s.kind === 'beds'); f.at = Object.assign({}, b.at); return x; })(cp(base)), base);

// ---- PF-02 Tei Lete (kits/islanders/PLAN-SEA-ROVERS.md) on the same module: its row file adds only kautoan_rovers
const rowsKr = Object.keys(KCAMP.CULTURES).sort();
const digest = () => JSON.stringify([0, 1, 2, 3].map(w => KCAMP.census({ id: 'band-' + w, world: w, culture: 'outlaw', program: KCAMP.CULTURES.outlaw.program })));
const before = digest();
load('core/camp/pirates/55-camp-sea-rovers.js');
const rowsKr2 = Object.keys(KCAMP.CULTURES).sort();
T.ok('loading pirates/55 adds only the kautoan_rovers row and moves no outlaw census',
  digest() === before && rowsKr2.length === rowsKr.length + 1 && rowsKr2.filter(k => rowsKr.indexOf(k) < 0)[0] === 'kautoan_rovers');

{
const REQ = KCAMP.outlawHQ.REQUIRED;
const KIT = [{ kind: 'kr_careen', need: { area: 300 } }, { kind: 'kr_ancestor', need: { area: 30 } }];
const HULLS = { foothold: [{ id: 'h0', kind: 'lanong' }],
  established: [{ id: 'h0', kind: 'lanong' }, { id: 'h1', kind: 'lanong' }, { id: 'h2', kind: 'karakoa' }],
  surge: [{ id: 'h0', kind: 'lanong' }, { id: 'h1', kind: 'lanong' }, { id: 'h2', kind: 'karakoa' }] };
const STAGES = ['foothold', 'established', 'surge'];
const WINDS = [[0, -1], [0, 1], null, [0.6, -0.8]];
const krMake = (w, extra) => { const st = STAGES[w % 3]; return COVE(Object.assign({ id: 'cove-' + w, world: w, faction: 'PF-02', prefix: 'kr_',
  stage: st, hulls: HULLS[st], kit: KIT, cagesAshore: true, goods: { spice: 400, cloth: 600, tools: 300 }, density: { spice: 500, cloth: 300, tools: 1500 },
  site: { x: 10, z: -5, axis: [0, 1], width: 30, wind: WINDS[w % 4] } }, extra || {})); };

// ---- the sweep
let bad = null, bands = { foothold: [1e9, 0], established: [1e9, 0], surge: [1e9, 0] }, order = null;
for (let w = 0; w < 10000; w++) {
  const r = krMake(w), b = bands[r.stage];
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

const a1 = JSON.stringify(krMake(7)); krMake(8); krMake(9);
T.ok('the same id and world give the same cove, whatever was drawn before', JSON.stringify(krMake(7)) === a1);
const sh = krMake(3, { stage: 'shattered' });
T.ok('a shattered cove keeps every slot and every berth, and sleeps no one',
  !sh.error && sh.census.total === 0 && REQ.every(k => sh.slots.some(s => s.kind === k)) && sh.berths.length === sh.hulls.length, sh.error);
const sunk = krMake(4, { hulls: [{ id: 'h0', kind: 'lanong' }, { id: 'h1', kind: 'karakoa', sunk: true }] });
T.ok('a sunk hull keeps its berth', !sunk.error && sunk.berths.some(b => b.hull === 'h1' && b.sunk));
T.ok('the record names oars, shipwrights and berths for the contract roles', krMake(5).labels.smiths === 'shipwrights' && krMake(5).form === 'cove');

// ---- the cove's rules, each a fault and a fix
const krBase = krMake(11);
const extraBerth = JSON.parse(JSON.stringify(krBase)); extraBerth.berths.push({ hull: 'ghost', slot: 'x', s0: 0, s1: 1 });
T.neg('a berth with no hull is caught', r => COVE.RULES.berths(r).length === 0, extraBerth, krBase);
const lost = JSON.parse(JSON.stringify(krBase)); lost.berths.pop();
T.neg('a hull with no berth is caught', r => COVE.RULES.berths(r).length === 0, lost, krBase);
const flip = JSON.parse(JSON.stringify(krBase)), bs = flip.slots.find(s => s.kind === 'boss'), gt = flip.slots.find(s => s.kind === 'gate');
[bs.at, gt.at] = [gt.at, bs.at];
T.neg('a boss at the waterline is caught', r => COVE.RULES.strand(r).length === 0, flip, krBase);
const trib = JSON.parse(JSON.stringify(krBase)); trib.slots.find(s => s.kind === 'tribute').at = Object.assign({}, trib.slots.find(s => s.kind === 'beds').at);
T.neg('a tribute inside the gate is caught', r => COVE.RULES.strand(r).length === 0, trib, krBase);

const krWind = [0, -1], near = krMake(12, { site: { x: 0, z: 0, axis: [0, 1], wind: krWind } }), forgeNear = JSON.parse(JSON.stringify(near));
const bedsAt = forgeNear.slots.find(s => s.kind === 'beds').at, fg = forgeNear.slots.find(s => s.kind === 'forge');
fg.at = { x: bedsAt.x, z: bedsAt.s0 - 4, r: 2, s0: bedsAt.s0 - 6, s1: bedsAt.s0 - 2, side: 0 };
T.neg('a forge beside the beds is caught (the contract\'s 20 m gap)', r => KCAMP.outlawHQ.RULES.hazards(r, { site: { wind: krWind } }).length === 0, forgeNear, near);
const inland = krMake(13, { site: { x: 0, z: 0, axis: [0, 1], wind: [0, 1] } });
T.ok('a wind blowing inland puts the forge at the back, past the beds, and still downwind',
  !inland.error && inland.slots.find(s => s.kind === 'forge').at.s0 > inland.slots.find(s => s.kind === 'boss').at.s1);
const seaward = krMake(14, { site: { x: 0, z: 0, axis: [0, 1], wind: [0, -1] } });
T.ok('a wind blowing out to sea puts the forge by the mouth, before the beds',
  !seaward.error && seaward.slots.find(s => s.kind === 'forge').at.s1 < seaward.slots.find(s => s.kind === 'beds').at.s0);

const krFaces = h => krMake(15, { faces: { cages: { fill: { fill: 'piece', key: 'kr_net_shed' }, hidden: h } }, site: { x: 0, z: 0, axis: [0, 1], screen: 5000 } });
T.neg('a hidden part inside the screen, in sight of the water, is caught', r => COVE.RULES.faces(r, { site: { screen: 5000 } }).length === 0, krFaces(true), krFaces(false));
const krMasked = krMake(16, { faces: { vault: { fill: { fill: 'piece', key: 'kr_smokehouse' }, hidden: true } } });
T.ok('unmask drops the faces and leaves the record untouched', !COVE.unmask(krMasked).slots.some(s => s.face) && krMasked.slots.some(s => s.face));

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
}
T.done();
