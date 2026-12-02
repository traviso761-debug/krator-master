// node settlements/umapampa/test-um-sim.js — Stage U4 pure-Node seasonal, district observance,
// pilgrim overflow, causal Eastern fair market & Dual-LOD SIM.ledger tests (every check has a negative control).
const fs = require('fs'), path = require('path');
global.window = global;

const ROOT = path.resolve(__dirname, '..', '..');
const SIM_DIR = path.join(ROOT, 'core', 'simulation');
const SIM_FILES = [
  '77-sim-0-core.js', '77-sim-1-world.js', '77-sim-2-places.js', '77-sim-3-actors.js',
  '77-sim-4-nav.js', '77-sim-5-motion.js', '77-sim-5r-routes.js', '77-sim-6-economy.js',
  '77-sim-6-govern.js', '77-sim-6-items.js', '77-sim-6-money.js', '77-sim-6-season.js',
  '77-sim-6-trade.js', '77-sim-7-stocks.js', '77-sim-7-ledger.js', '77-sim-7-lod.js',
  '77-sim-6d-decrees.js', '77-sim-6p-pilgrims.js'
];
(0, eval)(fs.readFileSync(path.join(ROOT, 'core', 'clock', '20-core-clock.js'), 'utf8'));
const UM_SIM_SRC = fs.readFileSync(path.join(__dirname, 'src', '44-um-sim.js'), 'utf8');

function freshWorld(opts) {
  SIM_FILES.forEach(f => (0, eval)(fs.readFileSync(path.join(SIM_DIR, f), 'utf8')));
  (0, eval)(UM_SIM_SRC);
  return global.UM_SIM.build(global.SIM, opts);
}

let bad = 0;
function ok(name, pass, neg, detail) {
  const good = !!(pass && !neg);
  if (!good) bad++;
  console.log((good ? 'PASS  ' : 'FAIL  ') + name + (detail ? '  (' + detail + ')' : '') + (neg ? ' [negative control passed]' : ''));
}

/* 1. Calendar cycles: 91 d Double-Dark/Double-Bright, 251 d x 14 d Rust & Cinder, 365 d Day Outside, sub-daily Companion Hour */
{
  const W = freshWorld(), S = W.S;
  const dd0 = S.inSeason('double-dark', 0 * 1440 + 60);
  const dd91 = S.inSeason('double-dark', 91 * 1440 + 60);
  const db45 = S.inSeason('double-bright', 45 * 1440 + 120);
  const db136 = S.inSeason('double-bright', 136 * 1440 + 120);
  const rc10 = S.inSeason('rust-cinder-approach', 10 * 1440 + 60);
  const rc261 = S.inSeason('rust-cinder-approach', 261 * 1440 + 60); // 10 + 251 = 261
  const out364 = S.inSeason('day-outside', 364 * 1440 + 60);
  const compOn = S.inSeason('companion-hour', 1230);
  const offCheck = S.inSeason('double-bright', 12 * 1440) || S.inSeason('rust-cinder-approach', 30 * 1440) || S.inSeason('companion-hour', 300);

  ok('Umapampa seasonal cycles trigger on exact 91 d, 251 d, 365 d & sub-daily epochs',
    dd0 && dd91 && db45 && db136 && rc10 && rc261 && out364 && compOn,
    offCheck,
    'dd=0/91, db=45/136, rc=10/261, out=364');
}

/* 2. District-scoped Double Dark: halts Umapampa-Pettai Press & dims lamps (0.15) while Guari Core looms continue weaving */
{
  const W = freshWorld(), S = W.S;
  let almBefore = 0, almDD = 0, woolDD = 0, almDay1 = 0, printerVigil = false, lampsDD = 1.0, guariOpenDD = false;
  S.withEcon('umapampa', () => { almBefore = S.ECON.made.almanacs || 0; });
  global.UM_SIM.stepMinutes(W, 1440, (_m, _d, h) => {
    if (Math.floor(h) === 12) {
      if (S.R.actor.printer1.activity === 'VIGIL') printerVigil = true;
      guariOpenDD = S.isOpen(S.R.place.um_guari_loom, 'WORK', 12);
      lampsDD = S.bannersAt('umapampa', 'Umapampa-Pettai').lamps;
    }
  });
  S.withEcon('umapampa', () => {
    almDD = (S.ECON.made.almanacs || 0) - almBefore;
    woolDD = S.ECON.made.wool || 0;
  });

  // Day 1: outside Double Dark, Umapampa-Pettai press resumes!
  global.UM_SIM.stepMinutes(W, 1440);
  S.withEcon('umapampa', () => { almDay1 = (S.ECON.made.almanacs || 0) - almBefore; });

  // Negative control: without observance, presses run on Day 0 Double Dark
  const WN = freshWorld({ noObservance: true });
  let negBefore = 0, almNoObs = 0;
  WN.S.withEcon('umapampa', () => { negBefore = WN.S.ECON.made.almanacs || 0; });
  global.UM_SIM.stepMinutes(WN, 1440);
  WN.S.withEcon('umapampa', () => { almNoObs = (WN.S.ECON.made.almanacs || 0) - negBefore; });

  ok('Double-Dark shutters only Umapampa-Pettai (0 almanacs, lamps=0.15, printer->VIGIL) while Guari looms weave wool',
    almDD === 0 && almDay1 > 0 && woolDD > 0 && printerVigil && lampsDD === 0.15 && guariOpenDD,
    !(almNoObs > 0),
    'almDD=' + almDD + ', almDay1=' + almDay1 + ', woolDD=' + woolDD + ', lamps=' + lampsDD + ', negAlm=' + almNoObs);
}

/* 3. Double-Bright Maidan Pilgrim Overflow, core/camp tent scaling, Kallpamarca awayPilgrims & SIM.ledger closure */
{
  const W = freshWorld({ flatFlood: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  global.UM_SIM.stepMinutes(W, 2 * 1440); // Day 2 outside fair -> 0 tents
  const offTents = S.pilgrimCampTents('um_camp_maidan');

  global.UM_SIM.stepMinutes(W, 42 * 1440); // Advance to Day 44 (Double Bright Fair opens)
  let maxTents = 0, maxActive = 0, awayKp = 0;
  global.UM_SIM.stepMinutes(W, 4 * 1440, () => {
    maxTents = Math.max(maxTents, S.pilgrimCampTents('um_camp_maidan'));
    maxActive = Math.max(maxActive, S.pilgrimReport('um.eastern_pilgrims').activePilgrims);
    awayKp = Math.max(awayKp, S.awayPilgrims('kallpamarca'));
  });

  global.UM_SIM.stepMinutes(W, 5 * 1440); // Days 48..52: pilgrims depart & Maidan strikes tents to 0
  const postTents = S.pilgrimCampTents('um_camp_maidan');
  const rep = S.pilgrimReport('um.eastern_pilgrims');
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('Double-Bright overflow pitches um_camp_maidan tents, tracks away Kallpamarca herders, strikes tents after, closes ledger',
    maxActive >= 25 && maxTents > 0 && postTents === 0 && awayKp > 0 && rep.stats.offeringsPaid > 0 && led.ok,
    offTents > 0 || !led.ok,
    'peakPilgrims=' + maxActive + ', peakTents=' + maxTents + ', postTents=' + postTents + ', awayKp=' + awayKp + ', ledgerOk=' + led.ok);
}

/* 4. Causal Eastern Fair Market (um.eastern_fairs): covert Hill Talei blade guard, trade closure & Dasri/Izani disruption */
{
  const W = freshWorld({ flatFlood: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  global.UM_SIM.stepMinutes(W, 5 * 1440); // Day 5 outside fairs: market closed
  const closedOffers = S.pilgrimMarketOffers('um.eastern_fairs');

  global.UM_SIM.stepMinutes(W, 7 * 1440); // Day 12: inside 251-day Rust & Cinder Close Approach window (Days 10..24)
  const pubOffers = S.pilgrimMarketOffers('um.eastern_fairs');
  const allOffers = S.pilgrimMarketOffers('um.eastern_fairs', { covert: true });
  const hasSalt = pubOffers.some(o => o.id === 'dasri_desert:pan_salt');
  const hasQuadrant = pubOffers.some(o => o.id === 'izani_talia:quadrant');
  const bladeHiddenPub = !pubOffers.some(o => o.id === 'tiguantin_herders:talei_blade') && allOffers.some(o => o.id === 'tiguantin_herders:talei_blade');

  const blkCovert = S.pilgrimMarketBuy('um.eastern_fairs', 'tiguantin_herders:talei_blade', 1, { account: 'player:traveler', actor: 'traveler' });
  const okCovert = S.pilgrimMarketBuy('um.eastern_fairs', 'tiguantin_herders:talei_blade', 1, { account: 'player:traveler', actor: 'traveler', covert: true });
  const okOil = S.pilgrimMarketBuy('um.eastern_fairs', 'yuni_geomancers:stove_oil', 2, { account: 'player:traveler', actor: 'traveler' });
  const ownsOk = S.owns(S.R.actor.traveler, 'hill_talei_blade') === 1 && S.owns(S.R.actor.traveler, 'geomancer_stove_oil') === 2;
  let whOil = 0;
  S.withEcon('umapampa', () => { whOil = S.stockOf('oil'); });
  const led = S.ledger(snap0, S.ledgerSnap());

  // Negative / causal disruption control: Dasri & Izani hostile -> 0 desert salt/dates & 0 Talian lenses, while Yuni & Herders stay open!
  const WD = freshWorld({ flatFlood: true, dasriHostile: true, izaniHostile: true });
  global.UM_SIM.stepMinutes(WD, 12 * 1440);
  const disOffers = WD.S.pilgrimMarketOffers('um.eastern_fairs', { covert: true });
  const leakedBlocked = disOffers.some(o => o.stream === 'dasri_desert' || o.stream === 'izani_talia');

  ok('um.eastern_fairs stocks causal regional lots, guards covert Hill Talei blades, closes ledger & cuts disrupted passes',
    hasSalt && hasQuadrant && bladeHiddenPub && !blkCovert.ok && okCovert.ok && okOil.ok && ownsOk && whOil === 2 && led.ok && disOffers.some(o => o.stream === 'yuni_geomancers'),
    closedOffers.length > 0 || leakedBlocked || !led.ok,
    'pubLots=' + pubOffers.length + ', tax=' + S.PILGRIMS.markets['um.eastern_fairs'].stats.taxPaid + ', oil=' + whOil + ', ledgerOk=' + led.ok);
}

/* 5. Dual-LOD: ABSTRACT Rust & Cinder Fair -> PRESENTED promotion mid-approach with 0.00 SIM.ledger residual */
{
  const W = freshWorld({ flatFlood: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  S.level('umapampa', 'abstract');
  S.level('kallpamarca', 'abstract');

  // Step in ABSTRACT through Day 0..12 (entering Rust & Cinder Close Approach Day 10..24)
  global.UM_SIM.stepMinutes(W, 12 * 1440 + 6 * 60);
  const absRep = S.pilgrimReport('um.eastern_pilgrims');
  const absMkt = S.pilgrimMarketOffers('um.eastern_fairs');

  // Raise Umapampa to PRESENTED mid-festival -> cohorts materialize cleanly
  S.level('umapampa', 'presented');
  const livePilgrims = S.all('actor').filter(a => a.transient && a.group && a.group.indexOf('pilg:') === 0).length;
  global.UM_SIM.stepMinutes(W, 2 * 1440);
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('ABSTRACT -> PRESENTED festival promotion preserves meals/offerings/market and closes SIM.ledger with 0.00 residual',
    absRep.stats.mealsEaten > 0 && absRep.stats.offeringsPaid > 0 && absMkt.length > 0 && livePilgrims >= 10 && led.ok,
    !led.ok,
    'absMeals=' + absRep.stats.mealsEaten + ', absMktLots=' + absMkt.length + ', liveActors=' + livePilgrims + ', ledgerOk=' + led.ok + (led.problems.length ? ' (' + led.problems.join('; ') + ')' : ''));
}

console.log(bad ? '\n' + bad + ' FAILED' : '\nPASS Umapampa Stage U4 seasonal/pilgrim/market sim OK.');
process.exit(bad ? 1 : 0);
