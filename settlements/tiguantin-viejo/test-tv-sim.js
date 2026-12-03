// node settlements/tiguantin-viejo/test-tv-sim.js — Stage V4 Tiguantin Viejo Archive Dig,
// Double-Dark hold, Cloud-Terrace Tea, Relic/Bootleg guard & Dual-LOD SIM.ledger tests.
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
const TV_SIM_SRC = fs.readFileSync(path.join(__dirname, 'src', '44-tv-sim.js'), 'utf8');

function freshWorld(opts) {
  SIM_FILES.forEach(f => (0, eval)(fs.readFileSync(path.join(SIM_DIR, f), 'utf8')));
  (0, eval)(TV_SIM_SRC);
  return global.TV_SIM.build(global.SIM, opts);
}

let bad = 0;
function ok(name, pass, neg, detail) {
  const good = !!(pass && !neg);
  if (!good) bad++;
  console.log((good ? 'PASS  ' : 'FAIL  ') + name + (detail ? '  (' + detail + ')' : '') + (neg ? ' [negative control passed]' : ''));
}

/* 1. Calendar */
{
  const W = freshWorld(), S = W.S;
  const dd0 = S.inSeason('double-dark', 60);
  const dd91 = S.inSeason('double-dark', 91 * 1440 + 60);
  const rel7 = S.inSeason('archive-relief', 7 * 1440 + 60);
  const rel37 = S.inSeason('archive-relief', 37 * 1440 + 60);
  const off = S.inSeason('archive-relief', 2 * 1440) || S.inSeason('double-dark', 15 * 1440);
  ok('Tiguantin Viejo Double Dark (91 d) & Archive Relief (30 d) match periods',
    dd0 && dd91 && rel7 && rel37,
    off,
    'dd=0/91, relief=7/37');
}

/* 2. Double Dark halts Skylight Dig while Cloud Terraces pick tea */
{
  const W = freshWorld(), S = W.S;
  let velBefore = 0, teaBefore = 0, velDD = 0, teaDD = 0, velDay1 = 0, digVigil = false, teaOpen = false;
  S.withEcon('tiguantin_viejo', () => { velBefore = S.ECON.made.vellum || 0; teaBefore = S.ECON.made.tea || 0; });
  global.TV_SIM.stepMinutes(W, 1440, (_m, _d, h) => {
    if (Math.floor(h) === 12) {
      if (S.R.actor.digger1.activity === 'VIGIL') digVigil = true;
      teaOpen = S.isOpen(S.R.place.tv_tea_terrace, 'WORK', 12);
    }
  });
  S.withEcon('tiguantin_viejo', () => {
    velDD = (S.ECON.made.vellum || 0) - velBefore;
    teaDD = (S.ECON.made.tea || 0) - teaBefore;
  });
  global.TV_SIM.stepMinutes(W, 1440);
  S.withEcon('tiguantin_viejo', () => { velDay1 = (S.ECON.made.vellum || 0) - velBefore; });

  const WN = freshWorld({ noObservance: true });
  let neg0 = 0, neg1 = 0;
  WN.S.withEcon('tiguantin_viejo', () => { neg0 = WN.S.ECON.made.vellum || 0; });
  global.TV_SIM.stepMinutes(WN, 1440);
  WN.S.withEcon('tiguantin_viejo', () => { neg1 = (WN.S.ECON.made.vellum || 0) - neg0; });

  ok('Double Dark shuts Skylight Dig (0 vellum, digger->VIGIL) while Cloud Terraces harvest tea',
    velDD === 0 && velDay1 > 0 && teaDD > 0 && digVigil && teaOpen,
    !(neg1 > 0),
    'velDD=' + velDD + ', velDay1=' + velDay1 + ', teaDD=' + teaDD + ', negVel=' + neg1);
}

/* 3. Relief train overflows Monk Hall into tv_dig_camp */
{
  const W = freshWorld({ flatFair: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  global.TV_SIM.stepMinutes(W, 2 * 1440);
  const offTents = S.pilgrimCampTents('tv_dig_camp');

  global.TV_SIM.stepMinutes(W, 6 * 1440);
  let maxTents = 0, maxActive = 0, awayGu = 0;
  global.TV_SIM.stepMinutes(W, 4 * 1440, () => {
    maxTents = Math.max(maxTents, S.pilgrimCampTents('tv_dig_camp'));
    maxActive = Math.max(maxActive, S.pilgrimReport('tv.archive_relief').activePilgrims);
    awayGu = Math.max(awayGu, S.awayPilgrims('guari'));
  });
  global.TV_SIM.stepMinutes(W, 5 * 1440);
  const postTents = S.pilgrimCampTents('tv_dig_camp');
  const rep = S.pilgrimReport('tv.archive_relief');
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('Archive Relief pitches tv_dig_camp tents, tracks Guari drovers, strikes tents after & closes ledger',
    maxActive >= 18 && maxTents > 0 && postTents === 0 && awayGu > 0 && rep.stats.offeringsPaid > 0 && led.ok,
    offTents > 0 || !led.ok,
    'peakActive=' + maxActive + ', peakTents=' + maxTents + ', postTents=' + postTents + ', awayGu=' + awayGu + ', ledgerOk=' + led.ok);
}

/* 4. Monk Exchange guards covert relics/spirits & cuts blockaded Talei pass */
{
  const W = freshWorld({ flatFair: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  global.TV_SIM.stepMinutes(W, 3 * 1440);
  const early = S.pilgrimMarketOffers('tv.monk_exchange');

  global.TV_SIM.stepMinutes(W, 6 * 1440);
  const pubOffers = S.pilgrimMarketOffers('tv.monk_exchange');
  const allOffers = S.pilgrimMarketOffers('tv.monk_exchange', { covert: true });
  const covertHidden = !pubOffers.some(o => o.id === 'umapampa_monks:vault_shard') &&
    allOffers.some(o => o.id === 'umapampa_monks:vault_shard');

  const blk = S.pilgrimMarketBuy('tv.monk_exchange', 'umapampa_monks:vault_shard', 1, { account: 'player:novice', actor: 'novice' });
  const okShard = S.pilgrimMarketBuy('tv.monk_exchange', 'umapampa_monks:vault_shard', 1, { account: 'player:novice', actor: 'novice', covert: true });
  const okOil = S.pilgrimMarketBuy('tv.monk_exchange', 'guari_train:lantern_oil', 2, { account: 'player:novice', actor: 'novice' });
  const ownsOk = S.owns(S.R.actor.novice, 'vault_capacitor_shard') === 1 && S.owns(S.R.actor.novice, 'monk_lantern_oil') === 2;
  const led = S.ledger(snap0, S.ledgerSnap());

  const WD = freshWorld({ flatFair: true, taleiClosed: true });
  global.TV_SIM.stepMinutes(WD, 9 * 1440);
  const disOffers = WD.S.pilgrimMarketOffers('tv.monk_exchange', { covert: true });
  const leaked = disOffers.some(o => o.stream === 'talei_smuggle');

  ok('tv.monk_exchange guards covert vault relics/spirits, closes ledger & cuts blockaded Talei pass',
    pubOffers.some(o => o.id === 'guari_train:lantern_oil') && covertHidden && !blk.ok && okShard.ok && okOil.ok && ownsOk && led.ok,
    early.length > 0 || leaked || !led.ok,
    'pubLots=' + pubOffers.length + ', tax=' + S.PILGRIMS.markets['tv.monk_exchange'].stats.taxPaid + ', ledgerOk=' + led.ok);
}

/* 5. Dual-LOD ABSTRACT -> PRESENTED mid-relief */
{
  const W = freshWorld({ flatFair: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  S.level('tiguantin_viejo', 'abstract');
  S.level('guari', 'abstract');

  global.TV_SIM.stepMinutes(W, 8 * 1440 + 6 * 60);
  const absRep = S.pilgrimReport('tv.archive_relief');
  const absMkt = S.pilgrimMarketOffers('tv.monk_exchange');

  S.level('tiguantin_viejo', 'presented');
  const livePilgrims = S.all('actor').filter(a => a.transient && a.group && a.group.indexOf('pilg:') === 0).length;
  global.TV_SIM.stepMinutes(W, 2 * 1440);
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('ABSTRACT -> PRESENTED relief promotion preserves accounting & closes SIM.ledger with 0.00 residual',
    absRep.stats.mealsEaten > 0 && absRep.stats.offeringsPaid > 0 && absMkt.length > 0 && livePilgrims >= 8 && led.ok,
    !led.ok,
    'absMeals=' + absRep.stats.mealsEaten + ', liveActors=' + livePilgrims + ', ledgerOk=' + led.ok);
}

if (bad) {
  console.error('\nFAILED: ' + bad + ' Tiguantin Viejo Stage V4 sim check(s)');
  process.exit(1);
}
console.log('\nPASS Tiguantin Viejo Stage V4 cloud-terrace/archive-dig/smuggle sim OK.');
