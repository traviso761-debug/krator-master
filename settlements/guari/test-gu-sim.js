// node settlements/guari/test-gu-sim.js — Stage G7 Guari Capital Double-Dark,
// Four-Benches Fair, Covert Bootleg Spirits (Ruling #71) / Iron & Dual-LOD SIM.ledger tests.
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
const GU_SIM_SRC = fs.readFileSync(path.join(__dirname, 'src', '44-gu-sim.js'), 'utf8');

function freshWorld(opts) {
  SIM_FILES.forEach(f => (0, eval)(fs.readFileSync(path.join(SIM_DIR, f), 'utf8')));
  (0, eval)(GU_SIM_SRC);
  return global.GU_SIM.build(global.SIM, opts);
}

let bad = 0;
function ok(name, pass, neg, detail) {
  const good = !!(pass && !neg);
  if (!good) bad++;
  console.log((good ? 'PASS  ' : 'FAIL  ') + name + (detail ? '  (' + detail + ')' : '') + (neg ? ' [negative control passed]' : ''));
}

/* 1. Calendar cycles */
{
  const W = freshWorld(), S = W.S;
  const dd0 = S.inSeason('double-dark', 60);
  const dd91 = S.inSeason('double-dark', 91 * 1440 + 60);
  const fair8 = S.inSeason('capital-fair', 8 * 1440 + 60);
  const fair38 = S.inSeason('capital-fair', 38 * 1440 + 60);
  const nightRun = S.inSeason('night-smuggle', 1360);
  const offCheck = S.inSeason('capital-fair', 2 * 1440) || S.inSeason('double-dark', 15 * 1440) || S.inSeason('night-smuggle', 500);
  ok('Guari Double Dark (91 d), Capital Fair (30 d) & nocturnal smuggle match periods',
    dd0 && dd91 && fair8 && fair38 && nightRun,
    offCheck,
    'dd=0/91, fair=8/38');
}

/* 2. Double Dark shuts Assay Mint while Hatun Puna Textile Looms stay open */
{
  const W = freshWorld(), S = W.S;
  let silBefore = 0, clBefore = 0, silDD = 0, clDD = 0, silDay1 = 0, minterVigil = false, loomsOpen = false;
  S.withEcon('guari', () => { silBefore = S.ECON.made.silver || 0; clBefore = S.ECON.made.cloth || 0; });
  global.GU_SIM.stepMinutes(W, 1440, (_m, _d, h) => {
    if (Math.floor(h) === 12) {
      if (S.R.actor.minter1.activity === 'VIGIL') minterVigil = true;
      loomsOpen = S.isOpen(S.R.place.gu_textile_looms, 'WORK', 12);
    }
  });
  S.withEcon('guari', () => {
    silDD = (S.ECON.made.silver || 0) - silBefore;
    clDD = (S.ECON.made.cloth || 0) - clBefore;
  });
  global.GU_SIM.stepMinutes(W, 1440);
  S.withEcon('guari', () => { silDay1 = (S.ECON.made.silver || 0) - silBefore; });

  const WN = freshWorld({ noObservance: true });
  let neg0 = 0, neg1 = 0;
  WN.S.withEcon('guari', () => { neg0 = WN.S.ECON.made.silver || 0; });
  global.GU_SIM.stepMinutes(WN, 1440);
  WN.S.withEcon('guari', () => { neg1 = (WN.S.ECON.made.silver || 0) - neg0; });

  ok('Double Dark shuts Assay Mint (0 silver, minter->VIGIL) while Hatun Puna looms weave cloth',
    silDD === 0 && silDay1 > 0 && clDD > 0 && minterVigil && loomsOpen,
    !(neg1 > 0),
    'silDD=' + silDD + ', silDay1=' + silDay1 + ', clothDD=' + clDD + ', negSil=' + neg1);
}

/* 3. Monthly Capital Fair overflows into gu_caravan_camp */
{
  const W = freshWorld({ flatFair: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  global.GU_SIM.stepMinutes(W, 2 * 1440);
  const offTents = S.pilgrimCampTents('gu_caravan_camp');

  global.GU_SIM.stepMinutes(W, 6 * 1440);
  let maxTents = 0, maxActive = 0, awayQp = 0;
  global.GU_SIM.stepMinutes(W, 4 * 1440, () => {
    maxTents = Math.max(maxTents, S.pilgrimCampTents('gu_caravan_camp'));
    maxActive = Math.max(maxActive, S.pilgrimReport('gu.capital_fair').activePilgrims);
    awayQp = Math.max(awayQp, S.awayPilgrims('qoripata'));
  });
  global.GU_SIM.stepMinutes(W, 5 * 1440);
  const postTents = S.pilgrimCampTents('gu_caravan_camp');
  const rep = S.pilgrimReport('gu.capital_fair');
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('Capital Fair pitches gu_caravan_camp tents, tracks away Qoripata traders, strikes tents after & closes ledger',
    maxActive >= 18 && maxTents > 0 && postTents === 0 && awayQp > 0 && rep.stats.offeringsPaid > 0 && led.ok,
    offTents > 0 || !led.ok,
    'peakActive=' + maxActive + ', peakTents=' + maxTents + ', postTents=' + postTents + ', awayQp=' + awayQp + ', ledgerOk=' + led.ok);
}

/* 4. Capital Exchange guards covert contraband_spirits & contraband_iron, cuts blockaded streams */
{
  const W = freshWorld({ flatFair: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  global.GU_SIM.stepMinutes(W, 3 * 1440);
  const early = S.pilgrimMarketOffers('gu.capital_market');

  global.GU_SIM.stepMinutes(W, 6 * 1440);
  const pubOffers = S.pilgrimMarketOffers('gu.capital_market');
  const allOffers = S.pilgrimMarketOffers('gu.capital_market', { covert: true });
  const covertHidden = !pubOffers.some(o => o.id === 'talia_merch:bootleg_spirits') &&
    allOffers.some(o => o.id === 'talia_merch:bootleg_spirits') &&
    allOffers.some(o => o.id === 'talei_smuggle:talei_iron');

  const blk = S.pilgrimMarketBuy('gu.capital_market', 'talia_merch:bootleg_spirits', 1, { account: 'player:factor', actor: 'factor' });
  const okSpirits = S.pilgrimMarketBuy('gu.capital_market', 'talia_merch:bootleg_spirits', 1, { account: 'player:factor', actor: 'factor', covert: true });
  const okSalt = S.pilgrimMarketBuy('gu.capital_market', 'talia_merch:salt_pack', 2, { account: 'player:factor', actor: 'factor' });
  const ownsOk = S.owns(S.R.actor.factor, 'izani_bootleg_brandy') === 1 && S.owns(S.R.actor.factor, 'talian_salt_pack') === 2;
  const led = S.ledger(snap0, S.ledgerSnap());

  const WD = freshWorld({ flatFair: true, izaniHostile: true, taleiClosed: true });
  global.GU_SIM.stepMinutes(WD, 9 * 1440);
  const disOffers = WD.S.pilgrimMarketOffers('gu.capital_market', { covert: true });
  const leaked = disOffers.some(o => o.stream === 'talia_merch' || o.stream === 'talei_smuggle');

  ok('gu.capital_market enforces Guari alcohol ban & covert iron, closes ledger & cuts hostile streams',
    pubOffers.some(o => o.id === 'talia_merch:salt_pack') && covertHidden && !blk.ok && okSpirits.ok && okSalt.ok && ownsOk && led.ok && disOffers.some(o => o.stream === 'qoripata_silver'),
    early.length > 0 || leaked || !led.ok,
    'pubLots=' + pubOffers.length + ', tax=' + S.PILGRIMS.markets['gu.capital_market'].stats.taxPaid + ', ledgerOk=' + led.ok);
}

/* 5. Dual-LOD ABSTRACT -> PRESENTED mid-fair */
{
  const W = freshWorld({ flatFair: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  S.level('guari', 'abstract');
  S.level('qoripata', 'abstract');

  global.GU_SIM.stepMinutes(W, 9 * 1440 + 6 * 60);
  const absRep = S.pilgrimReport('gu.capital_fair');
  const absMkt = S.pilgrimMarketOffers('gu.capital_market');

  S.level('guari', 'presented');
  const livePilgrims = S.all('actor').filter(a => a.transient && a.group && a.group.indexOf('pilg:') === 0).length;
  global.GU_SIM.stepMinutes(W, 2 * 1440);
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('ABSTRACT -> PRESENTED capital fair promotion preserves accounting & closes SIM.ledger with 0.00 residual',
    absRep.stats.mealsEaten > 0 && absRep.stats.offeringsPaid > 0 && absMkt.length > 0 && livePilgrims >= 8 && led.ok,
    !led.ok,
    'absMeals=' + absRep.stats.mealsEaten + ', liveActors=' + livePilgrims + ', ledgerOk=' + led.ok);
}

if (bad) {
  console.error('\nFAILED: ' + bad + ' Guari Stage G7 sim check(s)');
  process.exit(1);
}
console.log('\nPASS Guari Stage G7 capital/mint/bootleg-ban sim OK.');
