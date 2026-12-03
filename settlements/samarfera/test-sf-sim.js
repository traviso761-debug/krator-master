// node settlements/samarfera/test-sf-sim.js — Stage S4 Samarfera Izani Tally, Summer Fair camp overflow & SIM.ledger tests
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
const SF_SIM_SRC = fs.readFileSync(path.join(__dirname, 'src', '44-sf-sim.js'), 'utf8');

function freshWorld(opts) {
  SIM_FILES.forEach(f => (0, eval)(fs.readFileSync(path.join(SIM_DIR, f), 'utf8')));
  (0, eval)(SF_SIM_SRC);
  return global.SF_SIM.build(global.SIM, opts);
}

let bad = 0;
function ok(name, pass, neg, detail) {
  const good = !!(pass && !neg);
  if (!good) bad++;
  console.log((good ? 'PASS  ' : 'FAIL  ') + name + (detail ? '  (' + detail + ')' : '') + (neg ? ' [negative control passed]' : ''));
}

{
  const W = freshWorld(), S = W.S;
  ok('Samarfera Izani Tally (30 d) & Summer Fair (30 d) match calendar',
    S.inSeason('izani-tally-day', 60) && S.inSeason('summer-fair', 9 * 1440 + 60) && S.inSeason('summer-fair', 39 * 1440 + 60),
    S.inSeason('summer-fair', 2 * 1440),
    'tally=0, fair=9/39');
}

{
  const W = freshWorld(), S = W.S;
  let iron0 = 0, cheese0 = 0, ironT = 0, cheeseT = 0, ironD1 = 0, vig = false, dairyOpen = false;
  S.withEcon('samarfera', () => { iron0 = S.ECON.made.iron || 0; cheese0 = S.ECON.made.cheese || 0; });
  global.SF_SIM.stepMinutes(W, 1440, (_m, _d, h) => {
    if (Math.floor(h) === 12) {
      if (S.R.actor.smith1.activity === 'VIGIL') vig = true;
      dairyOpen = S.isOpen(S.R.place.sf_dairy, 'WORK', 12);
    }
  });
  S.withEcon('samarfera', () => { ironT = (S.ECON.made.iron || 0) - iron0; cheeseT = (S.ECON.made.cheese || 0) - cheese0; });
  global.SF_SIM.stepMinutes(W, 1440);
  S.withEcon('samarfera', () => { ironD1 = (S.ECON.made.iron || 0) - iron0; });

  const WN = freshWorld({ noObservance: true });
  let n0 = 0, n1 = 0;
  WN.S.withEcon('samarfera', () => { n0 = WN.S.ECON.made.iron || 0; });
  global.SF_SIM.stepMinutes(WN, 1440);
  WN.S.withEcon('samarfera', () => { n1 = (WN.S.ECON.made.iron || 0) - n0; });

  ok('Izani Tally Day shuts Samarfera forge while summer dairy keeps producing cheese',
    ironT === 0 && ironD1 > 0 && cheeseT > 0 && vig && dairyOpen,
    !(n1 > 0),
    'ironT=' + ironT + ', ironD1=' + ironD1 + ', cheeseT=' + cheeseT + ', neg=' + n1);
}

{
  const W = freshWorld({ flatFair: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  global.SF_SIM.stepMinutes(W, 2 * 1440);
  const offTents = S.pilgrimCampTents('sf_fair_camp');
  global.SF_SIM.stepMinutes(W, 7 * 1440);
  let maxTents = 0, maxActive = 0, awayAi = 0;
  global.SF_SIM.stepMinutes(W, 4 * 1440, () => {
    maxTents = Math.max(maxTents, S.pilgrimCampTents('sf_fair_camp'));
    maxActive = Math.max(maxActive, S.pilgrimReport('sf.summer_fair').activePilgrims);
    awayAi = Math.max(awayAi, S.awayPilgrims('airuna'));
  });
  global.SF_SIM.stepMinutes(W, 5 * 1440);
  const postTents = S.pilgrimCampTents('sf_fair_camp');
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('Summer Fair pitches sf_fair_camp tents, tracks Airuna herders, strikes tents after & closes ledger',
    maxActive >= 18 && maxTents > 0 && postTents === 0 && awayAi > 0 && led.ok,
    offTents > 0 || !led.ok,
    'peakActive=' + maxActive + ', peakTents=' + maxTents + ', postTents=' + postTents + ', ledgerOk=' + led.ok);
}

{
  const W = freshWorld({ flatFair: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  global.SF_SIM.stepMinutes(W, 10 * 1440);
  const pubOffers = S.pilgrimMarketOffers('sf.summer_exchange');
  const allOffers = S.pilgrimMarketOffers('sf.summer_exchange', { covert: true });
  const blk = S.pilgrimMarketBuy('sf.summer_exchange', 'guari_traders:smuggled_bar', 1, { account: 'player:herder', actor: 'herder' });
  const okCov = S.pilgrimMarketBuy('sf.summer_exchange', 'guari_traders:smuggled_bar', 1, { account: 'player:herder', actor: 'herder', covert: true });
  const okWool = S.pilgrimMarketBuy('sf.summer_exchange', 'airuna_flocks:fleece_bale', 2, { account: 'player:herder', actor: 'herder' });
  const led = S.ledger(snap0, S.ledgerSnap());

  const WG = freshWorld({ flatFair: true, guariClosed: true });
  global.SF_SIM.stepMinutes(WG, 10 * 1440);
  const disOffers = WG.S.pilgrimMarketOffers('sf.summer_exchange', { covert: true });

  ok('sf.summer_exchange guards covert bar & cuts closed Guari trader lots',
    pubOffers.some(o => o.id === 'airuna_flocks:fleece_bale') && !pubOffers.some(o => o.id === 'guari_traders:smuggled_bar') &&
    allOffers.some(o => o.id === 'guari_traders:smuggled_bar') && !blk.ok && okCov.ok && okWool.ok && led.ok &&
    !disOffers.some(o => o.stream === 'guari_traders'),
    !led.ok,
    'pubLots=' + pubOffers.length + ', ledgerOk=' + led.ok);
}

{
  const W = freshWorld({ flatFair: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  S.level('samarfera', 'abstract');
  S.level('airuna', 'abstract');
  global.SF_SIM.stepMinutes(W, 10 * 1440 + 6 * 60);
  const absRep = S.pilgrimReport('sf.summer_fair');
  S.level('samarfera', 'presented');
  const livePilgrims = S.all('actor').filter(a => a.transient && a.group && a.group.indexOf('pilg:') === 0).length;
  global.SF_SIM.stepMinutes(W, 2 * 1440);
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('ABSTRACT -> PRESENTED summer fair promotion preserves accounting & 0.00 ledger residual',
    absRep.stats.mealsEaten > 0 && absRep.stats.offeringsPaid > 0 && livePilgrims >= 8 && led.ok,
    !led.ok,
    'absMeals=' + absRep.stats.mealsEaten + ', liveActors=' + livePilgrims + ', ledgerOk=' + led.ok);
}

console.log(bad ? '\n' + bad + ' FAILED' : '\nPASS Samarfera Stage S4 summer-fair sim OK.');
process.exit(bad ? 1 : 0);
