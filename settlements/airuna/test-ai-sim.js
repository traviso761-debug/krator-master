// node settlements/airuna/test-ai-sim.js — Stage A4 Pure-Node Airuna transhumance, Izani tally observance,
// autumn fair camp overflow, covert Guari iron smuggling & Dual-LOD SIM.ledger tests (with negative controls).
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
const AI_SIM_SRC = fs.readFileSync(path.join(__dirname, 'src', '44-ai-sim.js'), 'utf8');

function freshWorld(opts) {
  SIM_FILES.forEach(f => (0, eval)(fs.readFileSync(path.join(SIM_DIR, f), 'utf8')));
  (0, eval)(AI_SIM_SRC);
  return global.AI_SIM.build(global.SIM, opts);
}

let bad = 0;
function ok(name, pass, neg, detail) {
  const good = !!(pass && !neg);
  if (!good) bad++;
  console.log((good ? 'PASS  ' : 'FAIL  ') + name + (detail ? '  (' + detail + ')' : '') + (neg ? ' [negative control passed]' : ''));
}

/* 1. Transhumance pasture windows, 30-day Izani Iron Tally & nocturnal Nurzkeita night-smuggle window */
{
  const W = freshWorld(), S = W.S;
  const sumOn = S.inSeason('summer-pasture', 150 * 1440 + 60);
  const autOn = S.inSeason('autumn-fair', 242 * 1440 + 60);
  const winOn = S.inSeason('winter-pasture', 340 * 1440 + 60);
  const tally0 = S.inSeason('izani-tally-day', 0 * 1440 + 60);
  const tally30 = S.inSeason('izani-tally-day', 30 * 1440 + 60);
  const smuggleNight = S.inSeason('night-smuggle', 1380);
  const offCheck = S.inSeason('autumn-fair', 100 * 1440) || S.inSeason('izani-tally-day', 15 * 1440) || S.inSeason('night-smuggle', 600);

  ok('Hill Talei pasture windows, 30-day Izani tally & nocturnal smuggle epochs match calendar',
    sumOn && autOn && winOn && tally0 && tally30 && smuggleNight,
    offCheck,
    'sum=150, aut=242, win=340, tally=0/30');
}

/* 2. Izani Tally Day pauses unregistered Forge Quarter bloomeries while pastoral Valley Farms keep making cheese */
{
  const W = freshWorld(), S = W.S;
  let ironBefore = 0, cheeseBefore = 0, ironTally = 0, cheeseTally = 0, ironDay1 = 0, smithVigil = false, dairyOpen = false;
  S.withEcon('airuna', () => {
    ironBefore = S.ECON.made.iron || 0;
    cheeseBefore = S.ECON.made.cheese || 0;
  });
  global.AI_SIM.stepMinutes(W, 1440, (_m, _d, h) => {
    if (Math.floor(h) === 12) {
      if (S.R.actor.smith1.activity === 'VIGIL') smithVigil = true;
      dairyOpen = S.isOpen(S.R.place.ai_dairy_farm, 'WORK', 12);
    }
  });
  S.withEcon('airuna', () => {
    ironTally = (S.ECON.made.iron || 0) - ironBefore;
    cheeseTally = (S.ECON.made.cheese || 0) - cheeseBefore;
  });
  global.AI_SIM.stepMinutes(W, 1440);
  S.withEcon('airuna', () => { ironDay1 = (S.ECON.made.iron || 0) - ironBefore; });

  const WN = freshWorld({ noObservance: true });
  let negIron0 = 0, negIron1 = 0;
  WN.S.withEcon('airuna', () => { negIron0 = WN.S.ECON.made.iron || 0; });
  global.AI_SIM.stepMinutes(WN, 1440);
  WN.S.withEcon('airuna', () => { negIron1 = (WN.S.ECON.made.iron || 0) - negIron0; });

  ok('Izani Tally Day shuts Forge Quarter bloomeries (0 iron, smith->VIGIL) while Valley Farms produce cheese',
    ironTally === 0 && ironDay1 > 0 && cheeseTally > 0 && smithVigil && dairyOpen,
    !(negIron1 > 0),
    'ironTally=' + ironTally + ', ironDay1=' + ironDay1 + ', cheeseTally=' + cheeseTally + ', negIron=' + negIron1);
}

/* 3. Autumn Fair Transhumance Overflow into ai_fair_camp, Samarfera awayPilgrims & SIM.ledger closure */
{
  const W = freshWorld({ flatFair: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  S.level('airuna', 'abstract');
  S.level('samarfera', 'abstract');
  S.level('uintarfera', 'abstract');

  global.AI_SIM.stepMinutes(W, 2 * 1440);
  const offTents = S.pilgrimCampTents('ai_fair_camp');

  global.AI_SIM.stepMinutes(W, 238 * 1440); // Advance to Day 240: autumn-fair opens
  S.level('airuna', 'presented');

  let maxTents = 0, maxActive = 0, awaySm = 0;
  global.AI_SIM.stepMinutes(W, 6 * 1440, () => {
    maxTents = Math.max(maxTents, S.pilgrimCampTents('ai_fair_camp'));
    maxActive = Math.max(maxActive, S.pilgrimReport('ai.autumn_fair').activePilgrims);
    awaySm = Math.max(awaySm, S.awayPilgrims('samarfera'));
  });
  global.AI_SIM.stepMinutes(W, 5 * 1440);
  const postTents = S.pilgrimCampTents('ai_fair_camp');
  const rep = S.pilgrimReport('ai.autumn_fair');
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('Autumn Fair pitches ai_fair_camp tents, tracks away Samarfera herders, strikes tents after, closes SIM.ledger',
    maxActive >= 20 && maxTents > 0 && postTents === 0 && awaySm > 0 && rep.stats.offeringsPaid > 0 && led.ok,
    offTents > 0 || !led.ok,
    'peakActive=' + maxActive + ', peakTents=' + maxTents + ', postTents=' + postTents + ', awaySm=' + awaySm + ', ledgerOk=' + led.ok);
}

/* 4. Autumn Fair Market: covert Guari smuggled iron guard, trade purchase & causal blockade disruption */
{
  const W = freshWorld({ flatFair: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  S.level('airuna', 'abstract');
  global.AI_SIM.stepMinutes(W, 10 * 1440); // Day 10 outside fair -> market closed
  const closedOffers = S.pilgrimMarketOffers('ai.fair_market');

  global.AI_SIM.stepMinutes(W, 232 * 1440); // Day 242: mid-Autumn Fair
  const pubOffers = S.pilgrimMarketOffers('ai.fair_market');
  const allOffers = S.pilgrimMarketOffers('ai.fair_market', { covert: true });
  const hasSalt = pubOffers.some(o => o.id === 'izani_iron_factors:salt_sack');
  const covertHidden = !pubOffers.some(o => o.id === 'guari_smugglers:smuggled_iron') && allOffers.some(o => o.id === 'guari_smugglers:smuggled_iron');

  const blk = S.pilgrimMarketBuy('ai.fair_market', 'guari_smugglers:smuggled_iron', 1, { account: 'player:trader', actor: 'trader' });
  const okIngot = S.pilgrimMarketBuy('ai.fair_market', 'guari_smugglers:smuggled_iron', 1, { account: 'player:trader', actor: 'trader', covert: true });
  const okCoch = S.pilgrimMarketBuy('ai.fair_market', 'guari_smugglers:cochineal', 2, { account: 'player:trader', actor: 'trader' });
  const ownsOk = S.owns(S.R.actor.trader, 'smuggled_iron_ingot') === 1 && S.owns(S.R.actor.trader, 'guari_cochineal') === 2;
  let whContra = 0;
  S.withEcon('airuna', () => { whContra = S.stockOf('contraband_iron'); });
  const led = S.ledger(snap0, S.ledgerSnap());

  // Negative disruption: Guari closed + Izani blockade -> 0 smuggled iron & 0 Talian salt, local cheeses remain
  const WD = freshWorld({ flatFair: true, guariClosed: true, izaniBlockade: true });
  WD.S.level('airuna', 'abstract');
  global.AI_SIM.stepMinutes(WD, 242 * 1440);
  const disOffers = WD.S.pilgrimMarketOffers('ai.fair_market', { covert: true });
  const leaked = disOffers.some(o => o.stream === 'guari_smugglers' || o.stream === 'izani_iron_factors');

  ok('ai.fair_market guards covert smuggled iron, closes SIM.ledger & cuts blockaded Guari/Izani lots',
    hasSalt && covertHidden && !blk.ok && okIngot.ok && okCoch.ok && ownsOk && whContra === 1 && led.ok && disOffers.some(o => o.stream === 'samarfera_herders'),
    closedOffers.length > 0 || leaked || !led.ok,
    'pubLots=' + pubOffers.length + ', tax=' + S.PILGRIMS.markets['ai.fair_market'].stats.taxPaid + ', ledgerOk=' + led.ok);
}

/* 5. Dual-LOD: ABSTRACT -> PRESENTED promotion mid-Autumn Fair preserves accounting & 0.00 ledger residual */
{
  const W = freshWorld({ flatFair: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  S.level('airuna', 'abstract');
  S.level('samarfera', 'abstract');
  S.level('uintarfera', 'abstract');

  global.AI_SIM.stepMinutes(W, 242 * 1440 + 6 * 60);
  const absRep = S.pilgrimReport('ai.autumn_fair');
  const absMkt = S.pilgrimMarketOffers('ai.fair_market');

  S.level('airuna', 'presented');
  const livePilgrims = S.all('actor').filter(a => a.transient && a.group && a.group.indexOf('pilg:') === 0).length;
  global.AI_SIM.stepMinutes(W, 2 * 1440);
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('ABSTRACT -> PRESENTED mid-Autumn Fair materializes transhumance cohorts with 0.00 SIM.ledger residual',
    absRep.stats.mealsEaten > 0 && absRep.stats.offeringsPaid > 0 && absMkt.length > 0 && livePilgrims >= 10 && led.ok,
    !led.ok,
    'absMeals=' + absRep.stats.mealsEaten + ', absLots=' + absMkt.length + ', liveActors=' + livePilgrims + ', ledgerOk=' + led.ok);
}

console.log(bad ? '\n' + bad + ' FAILED' : '\nPASS Airuna Stage A4 transhumance & smuggling sim OK.');
process.exit(bad ? 1 : 0);
