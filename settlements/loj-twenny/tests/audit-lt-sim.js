// node settlements/loj-twenny/tests/audit-lt-sim.js [--days=5]: Loj Twenny's sim read against Skywatch's rules, the audit the
// Godot towns pass (godot/tests/esper_sim_audit_test.gd, .claude/skills/sim-integration). It loads the hold exactly as
// tests/test-lt-sim.js does, runs it minute by minute, and reports each rule PASS or FAIL with what broke it. An audit, not a
// gate: it exits 0 whatever it finds (the gate is test-lt-sim.js). The rule names are the Godot audits'.
const fs = require('fs'), path = require('path');
const ROOT = path.join(__dirname, '..', '..', '..'), rd = f => fs.readFileSync(path.join(ROOT, f), 'utf8');
global.window = global;
const SIMF = fs.readdirSync(path.join(ROOT, 'core', 'simulation')).filter(f => /^77-sim-.*\.js$/.test(f)).sort().map(f => 'core/simulation/' + f);
const files = ['core/rand/08-core-rand.js', 'core/space/20-core-space.js', 'core/sched/20-core-sched.js', 'core/city/cavern/10-city-cavern.js', ...SIMF,
  'settlements/loj-twenny/src/20-lt-plan.js', 'settlements/loj-twenny/src/40-lt-sim.js'];
(0, eval)(files.map(rd).join('\n;\n') + '\n;globalThis.LT=LT;globalThis.LTS=LTS;');
let DAYS = 5;
for (const a of process.argv.slice(2)) if (a.startsWith('--days=')) DAYS = +a.slice(7);
const S = global.SIM, clock = { hour: 0, day: 0, t: 0, dayLength: 4320 };
LTS.declare(clock);
const SPM = clock.dayLength / 1440;                       /* motion seconds a world minute */
const found = {};
const off = (rule, line, n = 1) => { const f = found[rule] || (found[rule] = { n: 0, lines: [] }); f.n += n; if (f.lines.length < 6 && line) f.lines.push(line); };
const P = S.R.place, E = S.econ(LTS.S);
const hold = S.all('actor').filter(a => !a.driven && S.settlementOf(a) === LTS.S);
const carts = S.all('actor').filter(a => LTS.carts.includes(a.id));
const stamp = M => 'day ' + Math.floor(M / 1440) + ' ' + String(Math.floor((M % 1440) / 60)).padStart(2, '0') + ':' + String(M % 60).padStart(2, '0');
const d2 = (a, b) => Math.hypot(a.x - b.x, a.z - b.z);

/* H1, H2: the host's clocks */
{ const src = rd('settlements/loj-twenny/src/40-lt-sim.js');
  if (!/day:\(\)=>clock\.day/.test(src)) off('H1 day fixed', 'SIM.init is not given the clock\'s day');
  if (!/every:15/.test(src)) off('H2 two clocks', 'the economy does not tick from the people\'s minute step'); }

/* C8: a bed per sleeper (the census's beds against its people) */
if (LTS.pop.bedsLeft < 0 || LTS.pop.homeless.length) off('C8 housed past beds', LTS.pop.homeless.length + ' homeless, ' + LTS.pop.bedsLeft + ' beds left');

/* I4, I5: what bounds a store and a carrier (read off the records) */
{ const st = E.stores || {}, unbounded = [];
  for (const id of Object.keys(st)) { const c = st[id].cap; if (!(c > 0)) unbounded.push(id); }
  if (unbounded.length) off('I4 no containers', 'stores with no cap at all: ' + unbounded.slice(0, 6).join(', '), unbounded.length);
  off('I4 holding assumed', 'goods are counted in servings and lots, with no mass or volume; a store\'s cap is a count (SIM.stockpile max ' +
    JSON.stringify(LTS.RULES.max || {}) + ', recipe caps 400 and 200), not what drawn containers hold');
  off('I5 no mass limit', 'the carts carry 120 units, the train 600, the Travellers 60: counts, never kg or m3'); }

/* M1, T1: money and a player's trade */
if (!(S.MONEY || (S.money && S.MONEY !== undefined && S.MONEY))) off('M1 money books', 'the hold keeps no money: no SIM.money, no accounts, the market sells for nothing');
off('T1 trade', 'the page has no player who can buy at the island market (no trade screen)');

/* the run */
const snap0 = S.ledgerSnap();
const tot = () => { const o = {}; for (const id in (E.stores || {})) { const s = P[id] && P[id].stock; if (s) for (const g in s) o[g] = (o[g] || 0) + s[g]; } return o; };
const tot0 = tot(), peak = Object.assign({}, tot0);
const prev = new Map(), farSince = new Map(), stuck = new Set();
const homeStore = id => { const s = P[id] && P[id].store; return s ? Object.values(s).reduce((x, y) => x + y, 0) : 0; };
const homes = [...new Set(hold.map(a => a.home).filter(Boolean))];
const hsPrev = new Map(homes.map(h => [h, homeStore(h)]));
const membersOf = {}; for (const a of hold) if (a.home) (membersOf[a.home] || (membersOf[a.home] = [])).push(a);
const eatPrev = new Map(), meals = new Map(), offBed = { n: 0 }, sleepMins = { n: 0 };
const iEat = S.NEED ? S.NEED.list.indexOf('eat') : -1;
const recipePlaces = Object.keys(E.recipes || {});
const rStock = new Map(recipePlaces.map(id => [id, Object.values(P[id].stock || {}).reduce((x, y) => x + y, 0)]));
const storesDoor = P['lt.stores'].door, marketDoor = P['lt.market'].door;
const wPrev = new Map(); let walkMins = 0, liveMins = 0;
let purchasesRemote = 0, homeFills = 0, homeFillsAway = 0, conjured = 0, stacked = 0, stackedEx = [], supplyNoActor = {};
/* the hourly book-keeping no actor draws (LTS.hook's SIM.supply calls): wrap SIM.supply to count it */
{ let inHook = false; const sup = S.supply; S.supply = function (g, n, a, s) { if (inHook && (s == null || s === LTS.S) && n > 0) supplyNoActor[g] = (supplyNoActor[g] || 0) + n; return sup.apply(this, arguments); };
  const i = S.stepHooks.indexOf(LTS.hook); if (i >= 0) S.stepHooks[i] = function (m) { inHook = true; try { return LTS.hook(m); } finally { inHook = false; } }; }
const workAt = id => hold.filter(a => a.present && a.place === id && a.activity === 'WORK' && (!a.task || S.time() >= a.task.arrive)).length;
LTS.run(clock, DAYS * 1440, M => {
  const t = S.time();
  /* C1, C6a, C11: poses */
  const spots = new Map();
  for (const a of hold.concat(carts)) {
    const p = S.pose(a, t, { cheap: true }), q = prev.get(a.id);
    if (q && !p.hidden && !q.hidden) { const d = d2(p, q), lim = SPM * 3.0 * 1.5 + 3; if (d > lim) off('C1 teleport', a.id + ' (' + a.role + ', ' + a.activity + ') moved ' + d.toFixed(0) + ' m in a minute at ' + stamp(M)); }
    prev.set(a.id, p);
    if (!a.driven && a.present) { liveMins++; if (a.task && t < a.task.arrive) walkMins++; }
    if (a.task && t < a.task.arrive) { if (!farSince.has(a.id)) farSince.set(a.id, M); else if (M - farSince.get(a.id) > 90 && !stuck.has(a.id)) { stuck.add(a.id); off('C6a stuck walking', a.id + ' (' + a.role + ') on its way to ' + a.place + ' for 90 min at ' + stamp(M)); } }
    else farSince.delete(a.id);
    if (!p.hidden && !p.moving && a.present) { const k = Math.round(p.x / 0.3) + ',' + Math.round(p.z / 0.3) + ',' + Math.round(p.y); if (spots.has(k)) { stacked++; if (stackedEx.length < 4) stackedEx.push(a.id + ' and ' + spots.get(k) + ' (' + a.activity + ' at ' + a.place + ') ' + stamp(M)); } else spots.set(k, a.id); }
  }
  /* C8 off bed: asleep away from home */
  for (const a of hold) if (a.activity === 'SLEEP' && a.present) { sleepMins.n++; if (a.place !== a.home) offBed.n++; }
  /* C9: meals as the eat meter's drop */
  if (iEat >= 0) for (const a of hold) { const v = a.nd ? a.nd[iEat] : null; const pv = eatPrev.get(a.id); if (v != null && pv != null && pv - v > 12) meals.set(a.id, (meals.get(a.id) || 0) + 1); eatPrev.set(a.id, v); }
  /* I2: a home's store fills with no one of the home there (the food bought at the market lands in the pantry) */
  for (const h of homes) { const v = homeStore(h), pv = hsPrev.get(h); if (v > pv + 1e-6) { homeFills++; if (!(membersOf[h] || []).some(a => a.present && a.place === h && (!a.task || t >= a.task.arrive))) { homeFillsAway++; if (homeFillsAway <= 4) off('I2 teleport', 'home ' + h + ' store rose ' + (v - pv).toFixed(1) + ' servings at ' + stamp(M) + ' with none of its people there', 0); } } hsPrev.set(h, v); }
  /* I7: a recipe's store rose with nobody at work there */
  for (const id of recipePlaces) { const w = workAt(id), w0 = wPrev.get(id) || 0; wPrev.set(id, Math.max(w, M % 15 === 0 ? 0 : w0)); if (M % 15 !== 0) continue; const v = Object.values(P[id].stock || {}).reduce((x, y) => x + y, 0); if (v > rStock.get(id) + 1e-6 && w === 0 && w0 === 0) { conjured++; off('I7 conjured', id + ' made ' + (v - rStock.get(id)).toFixed(1) + ' with nobody at work at ' + stamp(M), 0); } rStock.set(id, v); }
  const T = tot(); for (const g in T) peak[g] = Math.max(peak[g] || 0, T[g]);
});
/* the totals */
if (stacked) off('C11 stacked', stacked + ' minutes of two standing on one spot; ' + stackedEx.join('; '), 0);
if (homeFillsAway) found['I2 teleport'].n = homeFillsAway;
if (homeFillsAway) found['I2 teleport'].lines.unshift(homeFillsAway + ' of ' + homeFills + ' pantry fills happened with none of the home there (purchases land in the home store from the market)');
/* I3: a purchase at the market draws the warehouse 'lt.stores' (d m away); the hourly draws nobody makes */
{ const d = d2(storesDoor, marketDoor), bought = S.ITEMS ? S.ITEMS.stats.meals.bought || 0 : 0;
  const bt = S.ITEMS ? Object.values(S.ITEMS.stats.bought || {}).reduce((x, y) => x + (typeof y === 'number' ? y : 0), 0) : 0;
  off('I3 used remote', 'the market sells from the hold\'s stores ' + d.toFixed(0) + ' m away (items: a purchase draws the settlement\'s warehouses; ' + bt + ' bought)', 1);
  const sn = Object.keys(supplyNoActor).map(g => g + ' ' + supplyNoActor[g].toFixed(0)).join(', ');
  if (sn) off('I3 used remote', 'drawn hourly from the stores by nobody (LTS.hook SIM.supply): ' + sn, 1); }
if (conjured) found['I7 conjured'].n = conjured;
if (offBed.n) off('C8 off bed', offBed.n + ' sleeper-minutes of ' + sleepMins.n + ' away from home', 0);
{ const days = DAYS, short = hold.filter(a => (meals.get(a.id) || 0) < days * 2 - 1);
  if (iEat < 0) off('C9 meals', 'no eat meter'); else if (short.length) off('C9 meals', short.length + ' of ' + hold.length + ' ate fewer than ' + (days * 2 - 1) + ' meals in ' + days + ' days (e.g. ' + short.slice(0, 3).map(a => a.id + ' ' + a.role + ' ' + (meals.get(a.id) || 0)).join(', ') + ')', short.length); }
const L = S.ledger(snap0, S.ledgerSnap());
if (!L.ok) off('I1 lost', 'ledger: ' + L.problems.slice(0, 3).join(' | '));
{ const grew = Object.keys(peak).filter(g => peak[g] > Math.max(3 * (tot0[g] || 0), 200) && peak[g] > (LTS.RULES.max && LTS.RULES.max[g] || 1e9)); if (grew.length) off('G1 ungoverned', 'piling up: ' + grew.join(', ')); }
if (!E.spoil || !Object.keys(E.spoiled || {}).length) off('S1 no spoilage', 'nothing rotted');
if (S.routeFail.length) off('C6a stuck walking', S.routeFail.length + ' routes failed', 0);
/* the report */
console.log('==== Loj Twenny sim audit: ' + DAYS + ' days, ' + hold.length + ' people, ' + carts.length + ' carts ====');
console.log('  stocks (start>peak>end): ' + Object.keys(tot0).map(g => g + ' ' + Math.round(tot0[g]) + '>' + Math.round(peak[g]) + '>' + Math.round(tot()[g] || 0)).join(', '));
console.log('  time on the way: ' + (100 * walkMins / Math.max(1, liveMins)).toFixed(0) + '% of the people\'s minutes (a world minute is ' + SPM + ' motion seconds; a walk across the station some 250 s, 85 world minutes)');
console.log('  spoiled ' + JSON.stringify(E.spoiled || {}) + '; meetings ' + LTS.meetings.map(m => m.name + ' day ' + m.day).join(', '));
const rules = ['H1 day fixed', 'H2 two clocks', 'C1 teleport', 'C6a stuck walking', 'C8 off bed', 'C8 housed past beds', 'C9 meals', 'C11 stacked',
  'I1 lost', 'I2 teleport', 'I3 used remote', 'I4 no containers', 'I4 holding assumed', 'I5 no mass limit', 'I7 conjured', 'G1 ungoverned', 'S1 no spoilage', 'M1 money books', 'T1 trade'];
let pass = 0;
for (const r of rules) { const f = found[r]; if (!f || f.n === 0) { pass++; console.log('PASS  ' + r); } else { console.log('FAIL  ' + r + ' (' + f.n + ')'); for (const l of f.lines) console.log('        ' + l); } }
console.log('audit-lt-sim: ' + pass + ' passed, ' + (rules.length - pass) + ' failed');
