// node settlements/nurzkeita/test-nk-sim.js — Stage N4 Nurzkeita Izani Tally, Pass Caravan & SIM.ledger tests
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
const NK_SIM_SRC = fs.readFileSync(path.join(__dirname, 'src', '44-nk-sim.js'), 'utf8');

function freshWorld(opts) {
  SIM_FILES.forEach(f => (0, eval)(fs.readFileSync(path.join(SIM_DIR, f), 'utf8')));
  (0, eval)(NK_SIM_SRC);
  return global.NK_SIM.build(global.SIM, opts);
}

let bad = 0;
function ok(name, pass, neg, detail) {
  const good = !!(pass && !neg);
  if (!good) bad++;
  console.log((good ? 'PASS  ' : 'FAIL  ') + name + (detail ? '  (' + detail + ')' : '') + (neg ? ' [negative control passed]' : ''));
}

{
  const W = freshWorld(), S = W.S;
  ok('Nurzkeita Izani Tally (30 d) & Pass Convoy (30 d) match calendar',
    S.inSeason('izani-tally-day', 60) && S.inSeason('pass-convoy', 6 * 1440 + 60) && S.inSeason('pass-convoy', 36 * 1440 + 60),
    S.inSeason('pass-convoy', 2 * 1440),
    'tally=0, convoy=6/36');
}

{
  const W = freshWorld(), S = W.S;
  let iron0 = 0, ch0 = 0, ironT = 0, chT = 0, ironD1 = 0, vig = false, forgeOpen = false;
  S.withEcon('nurzkeita', () => { iron0 = S.ECON.made.iron || 0; ch0 = S.ECON.made.cheese || 0; });
  global.NK_SIM.stepMinutes(W, 1440, (_m, _d, h) => {
    if (Math.floor(h) === 12) {
      if (S.R.actor.smith1.activity === 'VIGIL') vig = true;
      forgeOpen = S.isOpen(S.R.place.nk_pass_forge, 'WORK', 12);
    }
  });
  S.withEcon('nurzkeita', () => { ironT = (S.ECON.made.iron || 0) - iron0; chT = (S.ECON.made.cheese || 0) - ch0; });
  global.NK_SIM.stepMinutes(W, 1440);
  S.withEcon('nurzkeita', () => { ironD1 = (S.ECON.made.iron || 0) - iron0; });

  const WN = freshWorld({ noObservance: true });
  let n0 = 0, n1 = 0;
  WN.S.withEcon('nurzkeita', () => { n0 = WN.S.ECON.made.iron || 0; });
  global.NK_SIM.stepMinutes(WN, 1440);
  WN.S.withEcon('nurzkeita', () => { n1 = (WN.S.ECON.made.iron || 0) - n0; });

  ok('Izani Tally Day halts Talia Gate iron stamping while pass provisioning continues',
    ironT === 0 && ironD1 > 0 && chT > 0 && vig && forgeOpen,
    !(n1 > 0),
    'ironT=' + ironT + ', ironD1=' + ironD1 + ', chT=' + chT + ', neg=' + n1);
}

{
  const W = freshWorld({ flatPass: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  global.NK_SIM.stepMinutes(W, 2 * 1440);
  const offTents = S.pilgrimCampTents('nk_drove_camp');
  global.NK_SIM.stepMinutes(W, 4 * 1440);
  let maxTents = 0, maxActive = 0, awayGu = 0;
  global.NK_SIM.stepMinutes(W, 4 * 1440, () => {
    maxTents = Math.max(maxTents, S.pilgrimCampTents('nk_drove_camp'));
    maxActive = Math.max(maxActive, S.pilgrimReport('nk.pass_caravan').activePilgrims);
    awayGu = Math.max(awayGu, S.awayPilgrims('guari'));
  });
  global.NK_SIM.stepMinutes(W, 5 * 1440);
  const postTents = S.pilgrimCampTents('nk_drove_camp');
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('Pass Caravan pitches nk_drove_camp tents, tracks Guari mules, strikes tents & closes ledger',
    maxActive >= 18 && maxTents > 0 && postTents === 0 && awayGu > 0 && led.ok,
    offTents > 0 || !led.ok,
    'peakActive=' + maxActive + ', peakTents=' + maxTents + ', postTents=' + postTents + ', ledgerOk=' + led.ok);
}

{
  const W = freshWorld({ flatPass: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  global.NK_SIM.stepMinutes(W, 7 * 1440);
  const pubOffers = S.pilgrimMarketOffers('nk.pass_exchange');
  const allOffers = S.pilgrimMarketOffers('nk.pass_exchange', { covert: true });
  const blk = S.pilgrimMarketBuy('nk.pass_exchange', 'guari_mules:night_iron', 1, { account: 'player:warden', actor: 'warden' });
  const okCov = S.pilgrimMarketBuy('nk.pass_exchange', 'guari_mules:night_iron', 1, { account: 'player:warden', actor: 'warden', covert: true });
  const okSalt = S.pilgrimMarketBuy('nk.pass_exchange', 'talia_trains:salt_sack', 2, { account: 'player:warden', actor: 'warden' });
  const led = S.ledger(snap0, S.ledgerSnap());

  const WB = freshWorld({ flatPass: true, izaniBlockade: true, guariClosed: true });
  global.NK_SIM.stepMinutes(WB, 7 * 1440);
  const disOffers = WB.S.pilgrimMarketOffers('nk.pass_exchange', { covert: true });

  ok('nk.pass_exchange guards covert night iron & cuts blockaded Izani/Guari streams',
    pubOffers.some(o => o.id === 'talia_trains:salt_sack') && !pubOffers.some(o => o.id === 'guari_mules:night_iron') &&
    allOffers.some(o => o.id === 'guari_mules:night_iron') && !blk.ok && okCov.ok && okSalt.ok && led.ok &&
    disOffers.length === 0,
    !led.ok,
    'pubLots=' + pubOffers.length + ', ledgerOk=' + led.ok);
}

{
  const W = freshWorld({ flatPass: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  S.level('nurzkeita', 'abstract');
  S.level('guari', 'abstract');
  global.NK_SIM.stepMinutes(W, 7 * 1440 + 6 * 60);
  const absRep = S.pilgrimReport('nk.pass_caravan');
  S.level('nurzkeita', 'presented');
  const livePilgrims = S.all('actor').filter(a => a.transient && a.group && a.group.indexOf('pilg:') === 0).length;
  global.NK_SIM.stepMinutes(W, 2 * 1440);
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('ABSTRACT -> PRESENTED pass caravan promotion preserves accounting & 0.00 ledger residual',
    absRep.stats.mealsEaten > 0 && absRep.stats.offeringsPaid > 0 && livePilgrims >= 8 && led.ok,
    !led.ok,
    'absMeals=' + absRep.stats.mealsEaten + ', liveActors=' + livePilgrims + ', ledgerOk=' + led.ok);
}

console.log(bad ? '\n' + bad + ' FAILED' : '\nPASS Nurzkeita Stage N4 pass-gate/smuggle sim OK.');
process.exit(bad ? 1 : 0);
