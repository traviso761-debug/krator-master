// node core/camp/test-camp-detachment.js: sponsored detachments (54-camp-detachment.js; kits/lizardmen/PLAN-GOLDCLAWS.md
// section 5, BF-13 the Goldclaws). Over 10,000 seeds a broken detachment reforms 21-30 days later when its sponsor can send
// it, never before and never on a site burned within 180 days; it is withdrawn after four held weeks; the hoard is conserved
// (taken = held + carried + recovered); each rule has a negative with a fault and a fix (tools/ktest.js).
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
const T = require('../../tools/ktest.js')(__filename);
global.window = global;
load('core/rand/08-core-rand.js');
load('core/space/20-core-space.js');
const CAMP = fs.readdirSync(__dirname).filter(f => /^\d\d-camp-.*\.js$/.test(f)).sort();
CAMP.filter(f => f !== '54-camp-detachment.js').forEach(f => load('core/camp/' + f));

// ---- opt-in: loading 54 adds no culture row
const rows = Object.keys(KCAMP.CULTURES).join();
load('core/camp/54-camp-detachment.js');
T.ok('loading 54 adds no KCAMP.CULTURES row', Object.keys(KCAMP.CULTURES).join() === rows && typeof KCAMP.detachment === 'function');

const X = KCAMP.detachment, DT = KCAMP.DETACH;
const SITES = [{ id: 'shelf' }, { id: 'gully' }, { id: 'fig-hollow' }, { id: 'tufa' }];
const make = (w, extra) => X(Object.assign({ id: 'bf13', world: w, name: 'The Goldclaws', faction: 'BF-13',
  sponsor: { polity: 'lizardmen', seat: 'spnqhezhiw' }, prey: { roads: ['road.sw-gh'], goods: ['gold'], past: 0.5 },
  leader: { id: 'bf13.interdictor', caste: 'interpreter', flaw: 'gorget-tooth-7' }, sites: SITES }, extra || {}));
const ALL = { spare: () => true, preyKg: () => 100, punitive: () => false, hostStruck: () => false };
const train = (id, kg, guard, x) => Object.assign({ id, goods: { gold: kg }, guard, escort: 'gihon.escort' }, x || {});

// ---- the census: odd counts in their ranges, the castes summing to the total
{
  let bad = null;
  for (let w = 0; w < 10000 && !bad; w++) {
    const r = make(w), c = r.census.castes;
    if (Object.keys(DT.castes).some(k => c[k] % 2 !== 1 || c[k] < DT.castes[k][0] || c[k] > DT.castes[k][1])) bad = w + ': ' + JSON.stringify(c);
    else if (X.validate(r).length) bad = w + ': ' + X.validate(r)[0];
  }
  T.ok('over 10,000 seeds the census is odd counts of the six castes in their ranges, summing to the total', !bad, bad);
}

// ---- the sweep: break, reform, the hoard
{
  let bad = null, lo = 99, hi = 0;
  for (let w = 0; w < 10000 && !bad; w++) {
    const r = make(w);
    const t = X.pick(r, [train('a', 3, 20), train('b', 9, 20), train('c', 40, 20, { changed: true })], 3);
    if (!t || t.id !== 'b') { bad = w + ': picked ' + (t && t.id); break; }
    X.ambush(r, t, 3);
    const brk = 5 + (w % 40); X.breakUp(r, brk, w % 2 ? 'hq' : 'leader', 'gihon.escort');
    for (let d = brk; d <= brk + 40 && r.state !== 'active'; d++) X.tick(r, d, ALL);
    const rf = r.reforms[0], f = X.validate(r);
    if (!rf) bad = w + ': never reformed';
    else if (f.length) bad = w + ': ' + f[0];
    else if (rf.site === r.hq.burned[0].site) bad = w + ': reformed on its burned site';
    else if (r.leader.incarnation !== 2) bad = w + ': incarnation ' + r.leader.incarnation;
    else { lo = Math.min(lo, rf.day - brk); hi = Math.max(hi, rf.day - brk); }
  }
  T.ok('over 10,000 seeds: foresight takes the richest train not changed on the road; a broken detachment reforms ' + lo + '-' + hi +
    ' days later, the same leader reborn, on a site not burned, the hoard taken by the victor', !bad && lo === 21 && hi === 30, bad || (lo + '-' + hi));
}

// ---- the gates: held weekly, withdrawn after four weeks, rechecked each season
{
  const r = make(11); X.breakUp(r, 0, 'leader', 'tempest');
  const W = Object.assign({}, ALL, { spare: () => false });
  for (let d = 0; d <= 120; d++) X.tick(r, d, W);
  const held = r.log.filter(e => e.kind === 'held').length;
  T.ok('a sponsor that cannot spare them holds the reform weekly and withdraws it after four held weeks', r.state === 'withdrawn' && held === DT.failWeeks, held + ' held, ' + r.state);
  for (let d = 121; d <= 400 && r.state !== 'active'; d++) X.tick(r, d, ALL);
  T.ok('a withdrawn detachment is sent again at a season\'s check once the gates pass', r.state === 'active' && r.leader.incarnation === 2 && !X.validate(r).length);
}
T.neg('the prey not worth it holds the reform', W => { const r = make(12); X.breakUp(r, 0, 'leader', 'x'); for (let d = 0; d <= 31; d++) X.tick(r, d, W); return r.state === 'active'; },
  Object.assign({}, ALL, { preyKg: () => 5 }), ALL);
T.neg('a punitive expedition on the sponsor holds the reform', W => { const r = make(13); X.breakUp(r, 0, 'leader', 'x'); for (let d = 0; d <= 31; d++) X.tick(r, d, W); return r.state === 'active'; },
  Object.assign({}, ALL, { punitive: () => true }), ALL);
{
  const r = make(14); X.breakUp(r, 0, 'leader', 'x');
  for (let d = 0; d <= 200; d++) X.tick(r, d, Object.assign({}, ALL, { hostStruck: (a, b) => a <= 10 && b >= 10 }));
  T.ok('a strike on the hospice in the window loses the incarnation for a year', r.state === 'withdrawn' && r.lostUntil >= 365 && r.leader.incarnation === 1);
}

// ---- escalation: broken twice within 120 days comes back at surge with a reprisal
{
  const r = make(15);
  X.breakUp(r, 0, 'leader', 'tempest'); for (let d = 0; d <= 40 && r.state !== 'active'; d++) X.tick(r, d, ALL);
  const d1 = r.reforms[0].day + 10; X.breakUp(r, d1, 'hq', 'gihon.escort');
  for (let d = d1; d <= d1 + 40 && r.state !== 'active'; d++) X.tick(r, d, ALL);
  const rf = r.reforms[1];
  T.ok('broken twice in 120 days: the next reform is at surge, at most ' + DT.surgeMax + ', with a reprisal on the unit that broke it',
    rf && rf.stage === 'surge' && r.census.total <= DT.surgeMax && r.census.total > r.reforms.length && r.reprisals.length === 1 && r.reprisals[0].against === 'gihon.escort' &&
    !X.validate(r).length, rf && (rf.stage + ' ' + r.census.total));
}

// ---- casualties break it; the Coil carry; recall after 90 quiet days
{
  const r = make(16), start = r.census.start;
  X.lose(r, { line: Math.ceil(start * 0.6) }, 4, 'tempest');
  T.ok('60 % of the incarnation dead breaks it, with no hoard for anyone', r.state === 'reforming' && r.breaks[0].cause === 'casualties');
  const c = make(17); X.ambush(c, train('t', 12, 10), 5); X.tick(c, 92, ALL);
  T.ok('the season\'s Coil carry takes the hoard to the reliquary', (c.hoard.carried.gold || 0) > 0 && !c.hoard.now.gold && !X.validate(c).length,
    JSON.stringify(c.hoard));
  const q = make(18); for (let d = 10; d <= 130; d += 10) { X.ambush(q, train('g' + d, 5, 5000, { warned: true }), d); X.tick(q, d, ALL); }
  T.ok('ninety days of ambushes that take nothing recall the detachment', q.state === 'withdrawn' && q.log.some(e => e.kind === 'recalled'));
}

// ---- the faults the validator catches
const good = (() => { const r = make(19); X.ambush(r, train('t', 8, 10), 2); X.breakUp(r, 6, 'hq', 'g'); for (let d = 6; d <= 40 && r.state !== 'active'; d++) X.tick(r, d, ALL); return r; })();
const clone = (r, fn) => { const x = JSON.parse(JSON.stringify(r)); Object.defineProperty(x, '_tune', { value: DT }); fn(x); return x; };
const fresh = clone(good, () => {});
T.neg('a hoard that loses gold is caught', r => !X.validate(r).length, clone(good, x => { x.hoard.taken.gold += 1; }), fresh);
T.neg('a reform before 21 days is caught', r => !X.validate(r).length, clone(good, x => { x.reforms[0].day = x.reforms[0].broke + 12; }), fresh);
T.neg('a reform on a site burned within 180 days is caught', r => !X.validate(r).length, clone(good, x => { x.reforms[0].site = x.hq.burned[0].site; }), fresh);
T.neg('castes that do not sum to the census are caught', r => !X.validate(r).length, clone(good, x => { x.census.castes.line += 2; }), fresh);
T.neg('a train changed on the road is never the one struck', t => X.pick(make(20), [t], 3) == null, train('a', 9, 10), train('a', 9, 10, { changed: true }));
T.neg('no second ambush within ten days', d => { const r = make(21); X.ambush(r, train('a', 1, 10), 0); return X.pick(r, [train('b', 2, 10)], d) == null; }, 10, 9);
T.done();
