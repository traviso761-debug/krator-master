// node core/camp/outlaws/test-camp-ifrilen-ride.js: the Ifrilen ride (BF-14), core/camp/outlaws/59-camp-ifrilen-ride.js
// (kits/eastern-abyssal/PLAN-IFRILEN.md IF5): night pace, the lake rule on a chase, stolen clutches under the CARGO rule,
// the stages and 'commissioned'. Opt-in; negatives are pairs with a fault and a fix (tools/ktest.js).
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
const T = require('../../../tools/ktest.js')(__filename);
global.window = global;
load('core/rand/08-core-rand.js');
load('core/space/20-core-space.js');
fs.readdirSync(path.join(ROOT, 'core/camp')).filter(f => /^\d\d-camp-.*\.js$/.test(f)).sort().forEach(f => load('core/camp/' + f));
load('core/camp/herd/57-camp-herd.js');
load('core/camp/outlaws/58-camp-ifrilen.js');

// ---- opt-in: loading 59 adds KCAMP.ifrilenRide and nothing else
const before = Object.keys(KCAMP).sort().join();
load('core/camp/outlaws/59-camp-ifrilen-ride.js');
T.ok('loading 59 adds only KCAMP.ifrilenRide', Object.keys(KCAMP).filter(k => k !== 'ifrilenRide').sort().join() === before && !!KCAMP.ifrilenRide);
const R = KCAMP.ifrilenRide;

// ---- night pace
{
  const a = R.ride(100, 12 * 60);
  const allDark = a.legs.every(L => { for (let m = L[0]; m < L[1]; m += 10) if (!R.dark(m)) return false; return true; });
  T.ok('a ride moves only in the dark, 45 km a night: 100 km from noon takes three nights', allDark && a.nights === 3 && a.legs[0][2] === 45 && a.legs[0][0] === 19 * 60,
    JSON.stringify(a));
  const b = R.ride(10, 23 * 60);
  T.ok('a ride begun in the dark sets off at once', b.legs[0][0] === 23 * 60 && b.nights === 1, JSON.stringify(b));
  T.ok('a driven pack lizard slows the column to its 25 km a night; a beast it does not drive does not', R.paceDay({ 'pack-lizard': 2 }) === 25 && R.paceDay({ 'pack-lizard': 0, horse: 3 }) === 45);
}

// ---- the lake rule
const raid = { band: 'success', faction: 'BF-14', at: { x: 0, z: 0 }, home: { x: 60000, z: 0 }, warriors: 20, arrive: 22 * 60, take: { kerosene: 100 } };
const geo = { factions: ['BF-14'], from: { x: -10000, z: 20000 }, kmDay: 80, riders: 30, reachKm: 60 };
{
  const dry = R.chase(raid, geo);
  T.ok('with no lake on the road, horse riders from the house cut the column off', dry.catch && dry.atKm > 0 && dry.escaped === null, JSON.stringify(dry));
  T.neg('a shore past the meeting point does not save the column; one before it does',
    km => R.chase(raid, Object.assign({ lake: { km: km } }, geo)).escaped === 'lake', 40, 12);
  T.neg('chasers that swim follow across the lake',
    sw => R.chase(raid, Object.assign({ lake: { km: 12 }, swims: sw }, geo)).catch, false, true);
  T.ok('a raid on a faction the chasers do not keep draws no chase', R.chase(Object.assign({}, raid, { faction: 'BF-12' }), geo) === null);
}

// ---- stolen clutches
{
  const t = R.clutchTake({ clutches: 6 });
  T.ok('a hatchery raid takes whole clutches, half of six, 14 eggs each, in four sand baskets', t.clutches === 3 && t.eggs === 42 && t.baskets === 4 && t.kg === 31.5, JSON.stringify(t));
  T.ok('never the last clutch: a yard of one keeps it, a yard of two gives one', R.clutchTake({ clutches: 1 }).clutches === 0 && R.clutchTake({ clutches: 2 }).clutches === 1);
  T.ok('the egg is a good with a bulk density (CARGO): 360 kg a m3 in its sand basket, 0.75 kg an egg', R.EGG.density === 360 && R.EGG.unitKg === 0.75);
  const c = KCAMP.raidCarry({ 'lizard-eggs': t.eggs }, { unitKg: { 'lizard-eggs': t.unitKg }, warriors: 4 });
  T.neg('the eggs ride on the riders\' backs and what the backs cannot hold is left',
    n => { const k = KCAMP.raidCarry({ 'lizard-eggs': n }, { unitKg: { 'lizard-eggs': t.unitKg }, warriors: 4 }); return !k.left['lizard-eggs']; }, 400, t.eggs);
  T.ok('four riders carry three clutches home', c.carried['lizard-eggs'] === 42 && c.used <= c.room, JSON.stringify(c));
  T.ok('eggs live two nights off warm sand; each night after kills a quarter', R.eggsAlive(84, 2) === 84 && R.eggsAlive(84, 3) === 63 && R.eggsAlive(84, 4) === 47);
  T.ok('half the eggs that reach the Clutch hatch', R.hatch(42) === 21 && R.hatch(0) === 0);
}

// ---- the stages and 'commissioned'
{
  T.ok('a won raid steps the band up; a broken band is shattered', R.next('foothold', 'won') === 'established' && R.next('established', 'won') === 'surge' && R.next('surge', 'broken') === 'shattered');
  T.neg('the lords will not commission a band whose boss is hidden',
    e => R.next('surge', e) === 'commissioned', { kind: 'commission' }, { kind: 'commission', unmasked: true });
  T.ok('a foothold is not commissioned; shattered and commissioned are ends',
    R.next('foothold', { kind: 'commission', unmasked: true }) === 'foothold' && R.next('shattered', 'won') === 'shattered' && R.next('commissioned', 'broken') === 'commissioned');
  let bad = null;
  for (let w = 0; w < 600 && !bad; w++) {
    const st = ['foothold', 'established', 'surge', 'commissioned'][w % 4], h = R.hq({ world: w, stage: st });
    if (h.error) { bad = st + ' ' + w + ': ' + h.error; break; }
    const toll = h.slots.find(s => s.kind === 'tribute').fill, band = R.STAGES[st], n = h.census.total;
    if ((st === 'commissioned') !== (toll.fill === 'none')) bad = st + ' ' + w + ': toll ' + JSON.stringify(toll);
    else if (n < band[0] || n > band[1]) bad = st + ' ' + w + ': census ' + n;
  }
  T.ok('over 600 seeds every stage\'s HQ is whole; only the commissioned HQ lifts the toll, and its census is 80 to 120', !bad, bad);
}
T.done();
