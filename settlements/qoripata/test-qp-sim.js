// node settlements/qoripata/test-qp-sim.js — Stage Q4 Qoripata Silver-Smelter Double Dark,
// Talia Caravan overflow, covert Hill Talei iron trade & Dual-LOD SIM.ledger tests (with negative controls).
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
const QP_SIM_SRC = fs.readFileSync(path.join(__dirname, 'src', '44-qp-sim.js'), 'utf8');

function freshWorld(opts) {
  SIM_FILES.forEach(f => (0, eval)(fs.readFileSync(path.join(SIM_DIR, f), 'utf8')));
  (0, eval)(QP_SIM_SRC);
  return global.QP_SIM.build(global.SIM, opts);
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
  const car8 = S.inSeason('talia-caravan', 8 * 1440 + 60);
  const car38 = S.inSeason('talia-caravan', 38 * 1440 + 60);
  const nightRun = S.inSeason('night-iron-run', 1360);
  const offCheck = S.inSeason('talia-caravan', 2 * 1440) || S.inSeason('double-dark', 15 * 1440) || S.inSeason('night-iron-run', 500);
  ok('Qoripata Double Dark (91 d), Talia Caravan (30 d) & nocturnal iron run match periods',
    dd0 && dd91 && car8 && car38 && nightRun,
    offCheck,
    'dd=0/91, caravan=8/38');
}

/* 2. Double Dark shuts Smelters Quarter (0 silver made) while Tollhouse Yard packers stay open */
{
  const W = freshWorld(), S = W.S;
  let silBefore = 0, woolBefore = 0, silDD = 0, woolDD = 0, silDay1 = 0, smelterVigil = false, packerOpen = false;
  S.withEcon('qoripata', () => { silBefore = S.ECON.made.silver || 0; woolBefore = S.ECON.made.wool || 0; });
  global.QP_SIM.stepMinutes(W, 1440, (_m, _d, h) => {
    if (Math.floor(h) === 12) {
      if (S.R.actor.smelter1.activity === 'VIGIL') smelterVigil = true;
      packerOpen = S.isOpen(S.R.place.qp_toll_packing, 'WORK', 12);
    }
  });
  S.withEcon('qoripata', () => {
    silDD = (S.ECON.made.silver || 0) - silBefore;
    woolDD = (S.ECON.made.wool || 0) - woolBefore;
  });
  global.QP_SIM.stepMinutes(W, 1440);
  S.withEcon('qoripata', () => { silDay1 = (S.ECON.made.silver || 0) - silBefore; });

  const WN = freshWorld({ noObservance: true });
  let neg0 = 0, neg1 = 0;
  WN.S.withEcon('qoripata', () => { neg0 = WN.S.ECON.made.silver || 0; });
  global.QP_SIM.stepMinutes(WN, 1440);
  WN.S.withEcon('qoripata', () => { neg1 = (WN.S.ECON.made.silver || 0) - neg0; });

  ok('Double Dark shuts Smelters Quarter (0 silver smelted, smelter->VIGIL) while Tollhouse Yard packs wool',
    silDD === 0 && silDay1 > 0 && woolDD > 0 && smelterVigil && packerOpen,
    !(neg1 > 0),
    'silDD=' + silDD + ', silDay1=' + silDay1 + ', woolDD=' + woolDD + ', negSil=' + neg1);
}

/* 3. Monthly Talia Caravan overflows tollhouse into qp_caravan_camp, tracks Guari awayPilgrims & closes ledger */
{
  const W = freshWorld({ flatCaravan: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  global.QP_SIM.stepMinutes(W, 2 * 1440);
  const offTents = S.pilgrimCampTents('qp_caravan_camp');

  global.QP_SIM.stepMinutes(W, 6 * 1440); // Advance to Day 8 (talia-caravan opens)
  let maxTents = 0, maxActive = 0, awayGu = 0;
  global.QP_SIM.stepMinutes(W, 4 * 1440, () => {
    maxTents = Math.max(maxTents, S.pilgrimCampTents('qp_caravan_camp'));
    maxActive = Math.max(maxActive, S.pilgrimReport('qp.talia_caravan').activePilgrims);
    awayGu = Math.max(awayGu, S.awayPilgrims('guari'));
  });
  global.QP_SIM.stepMinutes(W, 5 * 1440);
  const postTents = S.pilgrimCampTents('qp_caravan_camp');
  const rep = S.pilgrimReport('qp.talia_caravan');
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('Talia Caravan pitches qp_caravan_camp tents, tracks away Guari drovers, strikes tents after, closes ledger',
    maxActive >= 18 && maxTents > 0 && postTents === 0 && awayGu > 0 && rep.stats.offeringsPaid > 0 && led.ok,
    offTents > 0 || !led.ok,
    'peakActive=' + maxActive + ', peakTents=' + maxTents + ', postTents=' + postTents + ', awayGu=' + awayGu + ', ledgerOk=' + led.ok);
}

/* 4. Causal Toll Exchange Market & Disruption */
{
  const W = freshWorld({ flatCaravan: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  global.QP_SIM.stepMinutes(W, 3 * 1440);
  const early = S.pilgrimMarketOffers('qp.toll_exchange');

  global.QP_SIM.stepMinutes(W, 6 * 1440); // Day 9 mid-caravan
  const pubOffers = S.pilgrimMarketOffers('qp.toll_exchange');
  const allOffers = S.pilgrimMarketOffers('qp.toll_exchange', { covert: true });
  const hasSalt = pubOffers.some(o => o.id === 'talia_Merch:salt_pack');
  const covertHidden = !pubOffers.some(o => o.id === 'talei_smuggle:talei_iron') && allOffers.some(o => o.id === 'talei_smuggle:talei_iron');

  const blk = S.pilgrimMarketBuy('qp.toll_exchange', 'talei_smuggle:talei_iron', 1, { account: 'player:factor', actor: 'factor' });
  const okIron = S.pilgrimMarketBuy('qp.toll_exchange', 'talei_smuggle:talei_iron', 1, { account: 'player:factor', actor: 'factor', covert: true });
  const okSalt = S.pilgrimMarketBuy('qp.toll_exchange', 'talia_Merch:salt_pack', 2, { account: 'player:factor', actor: 'factor' });
  const ownsOk = S.owns(S.R.actor.factor, 'hill_talei_iron_bar') === 1 && S.owns(S.R.actor.factor, 'talian_salt_pack') === 2;
  let whSalt = 0;
  S.withEcon('qoripata', () => { whSalt = S.stockOf('salt'); });
  const led = S.ledger(snap0, S.ledgerSnap());

  const WD = freshWorld({ flatCaravan: true, izaniHostile: true, taleiClosed: true });
  global.QP_SIM.stepMinutes(WD, 9 * 1440);
  const disOffers = WD.S.pilgrimMarketOffers('qp.toll_exchange', { covert: true });
  const leaked = disOffers.some(o => o.stream === 'talia_Merch' || o.stream === 'talei_smuggle');

  ok('qp.toll_exchange guards covert Hill Talei iron, closes ledger & cuts hostile Izani/Talei lots',
    hasSalt && covertHidden && !blk.ok && okIron.ok && okSalt.ok && ownsOk && whSalt === 2 && led.ok && disOffers.some(o => o.stream === 'guari_train'),
    early.length > 0 || leaked || !led.ok,
    'pubLots=' + pubOffers.length + ', tax=' + S.PILGRIMS.markets['qp.toll_exchange'].stats.taxPaid + ', ledgerOk=' + led.ok);
}

/* 5. Dual-LOD ABSTRACT -> PRESENTED mid-caravan */
{
  const W = freshWorld({ flatCaravan: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  S.level('qoripata', 'abstract');
  S.level('guari', 'abstract');

  global.QP_SIM.stepMinutes(W, 9 * 1440 + 6 * 60);
  const absRep = S.pilgrimReport('qp.talia_caravan');
  const absMkt = S.pilgrimMarketOffers('qp.toll_exchange');

  S.level('qoripata', 'presented');
  const livePilgrims = S.all('actor').filter(a => a.transient && a.group && a.group.indexOf('pilg:') === 0).length;
  global.QP_SIM.stepMinutes(W, 2 * 1440);
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('ABSTRACT -> PRESENTED caravan promotion preserves accounting & closes SIM.ledger with 0.00 residual',
    absRep.stats.mealsEaten > 0 && absRep.stats.offeringsPaid > 0 && absMkt.length > 0 && livePilgrims >= 8 && led.ok,
    !led.ok,
    'absMeals=' + absRep.stats.mealsEaten + ', liveActors=' + livePilgrims + ', ledgerOk=' + led.ok);
}

console.log(bad ? '\n' + bad + ' FAILED' : '\nPASS Qoripata Stage Q4 seasonal/smelting/caravan sim OK.');
process.exit(bad ? 1 : 0);
