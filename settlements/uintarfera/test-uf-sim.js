// node settlements/uintarfera/test-uf-sim.js — Stage Uf4 Uintarfera Izani Tally, Winter Fair camp overflow & SIM.ledger tests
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
const UF_SIM_SRC = fs.readFileSync(path.join(__dirname, 'src', '44-uf-sim.js'), 'utf8');

function freshWorld(opts) {
  SIM_FILES.forEach(f => (0, eval)(fs.readFileSync(path.join(SIM_DIR, f), 'utf8')));
  (0, eval)(UF_SIM_SRC);
  return global.UF_SIM.build(global.SIM, opts);
}

let bad = 0;
function ok(name, pass, neg, detail) {
  const good = !!(pass && !neg);
  if (!good) bad++;
  console.log((good ? 'PASS  ' : 'FAIL  ') + name + (detail ? '  (' + detail + ')' : '') + (neg ? ' [negative control passed]' : ''));
}

{
  const W = freshWorld(), S = W.S;
  ok('Uintarfera Izani Tally (30 d) & Winter Fair (30 d) match calendar',
    S.inSeason('izani-tally-day', 60) && S.inSeason('winter-fair', 10 * 1440 + 60) && S.inSeason('winter-fair', 40 * 1440 + 60),
    S.inSeason('winter-fair', 2 * 1440),
    'tally=0, fair=10/40');
}

{
  const W = freshWorld(), S = W.S;
  let iron0 = 0, ch0 = 0, ironT = 0, chT = 0, ironD1 = 0, vig = false, foldOpen = false;
  S.withEcon('uintarfera', () => { iron0 = S.ECON.made.iron || 0; ch0 = S.ECON.made.cheese || 0; });
  global.UF_SIM.stepMinutes(W, 1440, (_m, _d, h) => {
    if (Math.floor(h) === 12) {
      if (S.R.actor.smith1.activity === 'VIGIL') vig = true;
      foldOpen = S.isOpen(S.R.place.uf_fold_dairy, 'WORK', 12);
    }
  });
  S.withEcon('uintarfera', () => { ironT = (S.ECON.made.iron || 0) - iron0; chT = (S.ECON.made.cheese || 0) - ch0; });
  global.UF_SIM.stepMinutes(W, 1440);
  S.withEcon('uintarfera', () => { ironD1 = (S.ECON.made.iron || 0) - iron0; });

  const WN = freshWorld({ noObservance: true });
  let n0 = 0, n1 = 0;
  WN.S.withEcon('uintarfera', () => { n0 = WN.S.ECON.made.iron || 0; });
  global.UF_SIM.stepMinutes(WN, 1440);
  WN.S.withEcon('uintarfera', () => { n1 = (WN.S.ECON.made.iron || 0) - n0; });

  ok('Izani Tally Day shuts Uintarfera forge while winter stockyards keep producing cheese',
    ironT === 0 && ironD1 > 0 && chT > 0 && vig && foldOpen,
    !(n1 > 0),
    'ironT=' + ironT + ', ironD1=' + ironD1 + ', chT=' + chT + ', neg=' + n1);
}

{
  const W = freshWorld({ flatFair: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  global.UF_SIM.stepMinutes(W, 2 * 1440);
  const offTents = S.pilgrimCampTents('uf_fair_camp');
  global.UF_SIM.stepMinutes(W, 8 * 1440);
  let maxTents = 0, maxActive = 0, awayAi = 0;
  global.UF_SIM.stepMinutes(W, 4 * 1440, () => {
    maxTents = Math.max(maxTents, S.pilgrimCampTents('uf_fair_camp'));
    maxActive = Math.max(maxActive, S.pilgrimReport('uf.winter_fair').activePilgrims);
    awayAi = Math.max(awayAi, S.awayPilgrims('airuna'));
  });
  global.UF_SIM.stepMinutes(W, 5 * 1440);
  const postTents = S.pilgrimCampTents('uf_fair_camp');
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('Winter Fair pitches uf_fair_camp tents, tracks Airuna herds, strikes tents & closes ledger',
    maxActive >= 18 && maxTents > 0 && postTents === 0 && awayAi > 0 && led.ok,
    offTents > 0 || !led.ok,
    'peakActive=' + maxActive + ', peakTents=' + maxTents + ', postTents=' + postTents + ', ledgerOk=' + led.ok);
}

{
  const W = freshWorld({ flatFair: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  global.UF_SIM.stepMinutes(W, 11 * 1440);
  const pubOffers = S.pilgrimMarketOffers('uf.winter_exchange');
  const allOffers = S.pilgrimMarketOffers('uf.winter_exchange', { covert: true });
  const blk = S.pilgrimMarketBuy('uf.winter_exchange', 'airuna_herds:smuggled_bar', 1, { account: 'player:herder', actor: 'herder' });
  const okCov = S.pilgrimMarketBuy('uf.winter_exchange', 'airuna_herds:smuggled_bar', 1, { account: 'player:herder', actor: 'herder', covert: true });
  const okSalt = S.pilgrimMarketBuy('uf.winter_exchange', 'izani_salt:salt_lick', 2, { account: 'player:herder', actor: 'herder' });
  const led = S.ledger(snap0, S.ledgerSnap());

  const WB = freshWorld({ flatFair: true, izaniBlockade: true });
  global.UF_SIM.stepMinutes(WB, 11 * 1440);
  const disOffers = WB.S.pilgrimMarketOffers('uf.winter_exchange', { covert: true });

  ok('uf.winter_exchange guards covert bar & cuts blockaded Izani salt licks',
    pubOffers.some(o => o.id === 'izani_salt:salt_lick') && !pubOffers.some(o => o.id === 'airuna_herds:smuggled_bar') &&
    allOffers.some(o => o.id === 'airuna_herds:smuggled_bar') && !blk.ok && okCov.ok && okSalt.ok && led.ok &&
    !disOffers.some(o => o.stream === 'izani_salt'),
    !led.ok,
    'pubLots=' + pubOffers.length + ', ledgerOk=' + led.ok);
}

{
  const W = freshWorld({ flatFair: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  S.level('uintarfera', 'abstract');
  S.level('airuna', 'abstract');
  global.UF_SIM.stepMinutes(W, 11 * 1440 + 6 * 60);
  const absRep = S.pilgrimReport('uf.winter_fair');
  S.level('uintarfera', 'presented');
  const livePilgrims = S.all('actor').filter(a => a.transient && a.group && a.group.indexOf('pilg:') === 0).length;
  global.UF_SIM.stepMinutes(W, 2 * 1440);
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('ABSTRACT -> PRESENTED winter fair promotion preserves accounting & 0.00 ledger residual',
    absRep.stats.mealsEaten > 0 && absRep.stats.offeringsPaid > 0 && livePilgrims >= 8 && led.ok,
    !led.ok,
    'absMeals=' + absRep.stats.mealsEaten + ', liveActors=' + livePilgrims + ', ledgerOk=' + led.ok);
}

console.log(bad ? '\n' + bad + ' FAILED' : '\nPASS Uintarfera Stage Uf4 winter-fair sim OK.');
process.exit(bad ? 1 : 0);
