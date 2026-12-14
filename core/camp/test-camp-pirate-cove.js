// node core/camp/test-camp-pirate-cove.js: the pirate cove (53-camp-pirate-cove.js; core/camp/PLAN-PIRATE-COVE.md) and the
// lake pirates' rows (pirates/54-camp-lake-pirates.js). Over 10,000 seeds a faction every HQ rule and every cove rule holds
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
T.done();
