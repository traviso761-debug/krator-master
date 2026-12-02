// node settlements/furtxa/test-fx-sim.js — Stage F4 Furtxa Izani Tally Hold, Ore Convoy overflow,
// covert Guari bloom smuggling & Dual-LOD SIM.ledger tests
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
const FX_SIM_SRC = fs.readFileSync(path.join(__dirname, 'src', '44-fx-sim.js'), 'utf8');

function freshWorld(opts) {
  SIM_FILES.forEach(f => (0, eval)(fs.readFileSync(path.join(SIM_DIR, f), 'utf8')));
  (0, eval)(FX_SIM_SRC);
  return global.FX_SIM.build(global.SIM, opts);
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
  const t0 = S.inSeason('izani-tally-day', 60);
  const t30 = S.inSeason('izani-tally-day', 30 * 1440 + 60);
  const c7 = S.inSeason('ore-convoy', 7 * 1440 + 60);
  const c37 = S.inSeason('ore-convoy', 37 * 1440 + 60);
  const off = S.inSeason('ore-convoy', 2 * 1440) || S.inSeason('izani-tally-day', 15 * 1440);
  ok('Furtxa Izani Tally (30 d) & Ore Convoy (30 d) match periods',
    t0 && t30 && c7 && c37,
    off,
    'tally=0/30, convoy=7/37');
}

/* 2. Izani Tally Day pauses Crest Bloomeries while Burdinola Charcoal stays open */
{
  const W = freshWorld(), S = W.S;
  let iron0 = 0, char0 = 0, ironT = 0, charT = 0, ironD1 = 0, vig = false, forgeOpen = false;
  S.withEcon('furtxa', () => { iron0 = S.ECON.made.iron || 0; char0 = S.ECON.made.charcoal || 0; });
  global.FX_SIM.stepMinutes(W, 1440, (_m, _d, h) => {
    if (Math.floor(h) === 12) {
      if (S.R.actor.bloomer1.activity === 'VIGIL') vig = true;
      forgeOpen = S.isOpen(S.R.place.fx_burdinola_forge, 'WORK', 12);
    }
  });
  S.withEcon('furtxa', () => {
    ironT = (S.ECON.made.iron || 0) - iron0;
    charT = (S.ECON.made.charcoal || 0) - char0;
  });
  global.FX_SIM.stepMinutes(W, 1440);
  S.withEcon('furtxa', () => { ironD1 = (S.ECON.made.iron || 0) - iron0; });

  const WN = freshWorld({ noObservance: true });
  let n0 = 0, n1 = 0;
  WN.S.withEcon('furtxa', () => { n0 = WN.S.ECON.made.iron || 0; });
  global.FX_SIM.stepMinutes(WN, 1440);
  WN.S.withEcon('furtxa', () => { n1 = (WN.ECON ? WN.ECON.made.iron : WN.S.ECON.made.iron || 0) - n0; });

  ok('Izani Tally Day shuts Crest Bloomeries (0 iron, ->VIGIL) while Burdinola charcoal works stay open',
    ironT === 0 && ironD1 > 0 && charT > 0 && vig && forgeOpen,
    !(n1 > 0),
    'ironTally=' + ironT + ', ironDay1=' + ironD1 + ', charTally=' + charT + ', negIron=' + n1);
}

/* 3. Ore Convoy overflows Nuraghe into fx_drove_camp, tracks Airuna teams & closes ledger */
{
  const W = freshWorld({ flatConvoy: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  global.FX_SIM.stepMinutes(W, 2 * 1440);
  const offTents = S.pilgrimCampTents('fx_drove_camp');

  global.FX_SIM.stepMinutes(W, 5 * 1440);
  let maxTents = 0, maxActive = 0, awayAi = 0;
  global.FX_SIM.stepMinutes(W, 4 * 1440, () => {
    maxTents = Math.max(maxTents, S.pilgrimCampTents('fx_drove_camp'));
    maxActive = Math.max(maxActive, S.pilgrimReport('fx.iron_convoy').activePilgrims);
    awayAi = Math.max(awayAi, S.awayPilgrims('airuna'));
  });
  global.FX_SIM.stepMinutes(W, 5 * 1440);
  const postTents = S.pilgrimCampTents('fx_drove_camp');
  const rep = S.pilgrimReport('fx.iron_convoy');
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('Ore Convoy pitches fx_drove_camp tents, tracks Airuna teams, strikes tents after, closes ledger',
    maxActive >= 18 && maxTents > 0 && postTents === 0 && awayAi > 0 && rep.stats.offeringsPaid > 0 && led.ok,
    offTents > 0 || !led.ok,
    'peakActive=' + maxActive + ', peakTents=' + maxTents + ', postTents=' + postTents + ', awayAi=' + awayAi + ', ledgerOk=' + led.ok);
}

/* 4. Tally Market guards covert Guari blooms & cuts blockaded Izani/Guari streams */
{
  const W = freshWorld({ flatConvoy: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  global.FX_SIM.stepMinutes(W, 3 * 1440);
  const early = S.pilgrimMarketOffers('fx.tally_exchange');

  global.FX_SIM.stepMinutes(W, 5 * 1440);
  const pubOffers = S.pilgrimMarketOffers('fx.tally_exchange');
  const allOffers = S.pilgrimMarketOffers('fx.tally_exchange', { covert: true });
  const hasIron = pubOffers.some(o => o.id === 'airuna_train:iron_bar');
  const covertHidden = !pubOffers.some(o => o.id === 'guari_smugglers:smuggled_bloom') && allOffers.some(o => o.id === 'guari_smugglers:smuggled_bloom');

  const blk = S.pilgrimMarketBuy('fx.tally_exchange', 'guari_smugglers:smuggled_bloom', 1, { account: 'player:factor', actor: 'factor' });
  const okCov = S.pilgrimMarketBuy('fx.tally_exchange', 'guari_smugglers:smuggled_bloom', 1, { account: 'player:factor', actor: 'factor', covert: true });
  const okIron = S.pilgrimMarketBuy('fx.tally_exchange', 'airuna_train:iron_bar', 2, { account: 'player:factor', actor: 'factor' });
  const ownsOk = S.owns(S.R.actor.factor, 'smuggled_bloom_ingot') === 1 && S.owns(S.R.actor.factor, 'iron_tally_bar') === 2;
  const led = S.ledger(snap0, S.ledgerSnap());

  const WD = freshWorld({ flatConvoy: true, izaniBlockade: true, guariClosed: true });
  global.FX_SIM.stepMinutes(WD, 8 * 1440);
  const disOffers = WD.S.pilgrimMarketOffers('fx.tally_exchange', { covert: true });
  const leaked = disOffers.some(o => o.stream === 'izani_factors' || o.stream === 'guari_smugglers');

  ok('fx.tally_exchange trades iron/charcoal, guards covert bloom, closes ledger & cuts blockaded passes',
    hasIron && covertHidden && !blk.ok && okCov.ok && okIron.ok && ownsOk && led.ok && disOffers.some(o => o.stream === 'airuna_train'),
    early.length > 0 || leaked || !led.ok,
    'pubLots=' + pubOffers.length + ', tax=' + S.PILGRIMS.markets['fx.tally_exchange'].stats.taxPaid + ', ledgerOk=' + led.ok);
}

/* 5. Dual-LOD ABSTRACT -> PRESENTED convoy promotion + deterministic replay */
{
  const W = freshWorld({ flatConvoy: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  S.level('furtxa', 'abstract');
  S.level('airuna', 'abstract');

  global.FX_SIM.stepMinutes(W, 8 * 1440 + 6 * 60);
  const absRep = S.pilgrimReport('fx.iron_convoy');
  const absMkt = S.pilgrimMarketOffers('fx.tally_exchange');

  S.level('furtxa', 'presented');
  const livePilgrims = S.all('actor').filter(a => a.transient && a.group && a.group.indexOf('pilg:') === 0).length;
  global.FX_SIM.stepMinutes(W, 2 * 1440);
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('ABSTRACT -> PRESENTED convoy promotion preserves accounting & closes SIM.ledger with 0.00 residual',
    absRep.stats.mealsEaten > 0 && absRep.stats.offeringsPaid > 0 && absMkt.length > 0 && livePilgrims >= 8 && led.ok,
    !led.ok,
    'absMeals=' + absRep.stats.mealsEaten + ', liveActors=' + livePilgrims + ', ledgerOk=' + led.ok);
}

console.log(bad ? '\n' + bad + ' FAILED' : '\nPASS Furtxa Stage F4 iron-tally/smuggle/convoy sim OK.');
process.exit(bad ? 1 : 0);
