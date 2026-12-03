// node settlements/chakipunku/test-ck-sim.js — Stage C4 Chakipunku Double Dark Hold,
// Autumn Dasri Salt Fair overflow camps, uncustomed pan-salt/date/hide barter & Dual-LOD SIM.ledger tests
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
const CK_SIM_SRC = fs.readFileSync(path.join(__dirname, 'src', '44-ck-sim.js'), 'utf8');

function freshWorld(opts) {
  SIM_FILES.forEach(f => (0, eval)(fs.readFileSync(path.join(SIM_DIR, f), 'utf8')));
  (0, eval)(CK_SIM_SRC);
  return global.CK_SIM.build(global.SIM, opts);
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
  const sf8 = S.inSeason('dasri-salt-fair', 8 * 1440 + 60);
  const sf38 = S.inSeason('dasri-salt-fair', 38 * 1440 + 60);
  const off = S.inSeason('dasri-salt-fair', 2 * 1440) || S.inSeason('double-dark', 15 * 1440);
  ok('Chakipunku Double Dark (91 d) & Dasri Salt Fair (30 d) match periods',
    dd0 && dd91 && sf8 && sf38,
    off,
    'dd=0/91, fair=8/38');
}

/* 2. Highland Double-Dark closes Guari Nitre Rim while Dasri Caravan Serai stays open */
{
  const W = freshWorld(), S = W.S;
  let nitreBefore = 0, woolBefore = 0, nitreDD = 0, woolDD = 0, nitreDay1 = 0, nitreVigil = false, seraiOpen = false;
  S.withEcon('chakipunku', () => { nitreBefore = S.ECON.made.saltpeter || 0; woolBefore = S.ECON.made.wool || 0; });
  global.CK_SIM.stepMinutes(W, 1440, (_m, _d, h) => {
    if (Math.floor(h) === 12) {
      if (S.R.actor.nitre1.activity === 'VIGIL') nitreVigil = true;
      seraiOpen = S.isOpen(S.R.place.ck_serai_gate, 'WORK', 12);
    }
  });
  S.withEcon('chakipunku', () => {
    nitreDD = (S.ECON.made.saltpeter || 0) - nitreBefore;
    woolDD = (S.ECON.made.wool || 0) - woolBefore;
  });
  global.CK_SIM.stepMinutes(W, 1440);
  S.withEcon('chakipunku', () => { nitreDay1 = (S.ECON.made.saltpeter || 0) - nitreBefore; });

  const WN = freshWorld({ noObservance: true });
  let neg0 = 0, neg1 = 0;
  WN.S.withEcon('chakipunku', () => { neg0 = WN.S.ECON.made.saltpeter || 0; });
  global.CK_SIM.stepMinutes(WN, 1440);
  WN.S.withEcon('chakipunku', () => { neg1 = (WN.S.ECON.made.saltpeter || 0) - neg0; });

  ok('Double Dark shuts Guari Nitre Rim (0 saltpeter, ->VIGIL) while Dasri Caravan Serai stays open',
    nitreDD === 0 && nitreDay1 > 0 && woolDD > 0 && nitreVigil && seraiOpen,
    !(neg1 > 0),
    'nitreDD=' + nitreDD + ', nitreDay1=' + nitreDay1 + ', woolDD=' + woolDD + ', negNitre=' + neg1);
}

/* 3. Autumn Dasri Salt Fair overflows serai into ck_fair_camp, tracks Guari wool trains & closes ledger */
{
  const W = freshWorld({ flatCaravan: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  global.CK_SIM.stepMinutes(W, 2 * 1440);
  const offTents = S.pilgrimCampTents('ck_fair_camp');

  global.CK_SIM.stepMinutes(W, 6 * 1440); // Advance to Day 8 (dasri-salt-fair opens)
  let maxTents = 0, maxActive = 0, awayGu = 0;
  global.CK_SIM.stepMinutes(W, 4 * 1440, () => {
    maxTents = Math.max(maxTents, S.pilgrimCampTents('ck_fair_camp'));
    maxActive = Math.max(maxActive, S.pilgrimReport('ck.autumn_salt_fair').activePilgrims);
    awayGu = Math.max(awayGu, S.awayPilgrims('guari'));
  });
  global.CK_SIM.stepMinutes(W, 5 * 1440);
  const postTents = S.pilgrimCampTents('ck_fair_camp');
  const rep = S.pilgrimReport('ck.autumn_salt_fair');
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('Autumn Dasri Salt Fair pitches ck_fair_camp tents, tracks Guari trains, strikes tents after, closes ledger',
    maxActive >= 18 && maxTents > 0 && postTents === 0 && awayGu > 0 && rep.stats.offeringsPaid > 0 && led.ok,
    offTents > 0 || !led.ok,
    'peakActive=' + maxActive + ', peakTents=' + maxTents + ', postTents=' + postTents + ', awayGu=' + awayGu + ', ledgerOk=' + led.ok);
}

/* 4. Uncustomed Pan-Salt/Date/Hide Market & Dasri Border Closure */
{
  const W = freshWorld({ flatCaravan: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  global.CK_SIM.stepMinutes(W, 3 * 1440);
  const early = S.pilgrimMarketOffers('ck.salt_fair_exchange');

  global.CK_SIM.stepMinutes(W, 6 * 1440);
  const pubOffers = S.pilgrimMarketOffers('ck.salt_fair_exchange');
  const allOffers = S.pilgrimMarketOffers('ck.salt_fair_exchange', { covert: true });
  const hasSalt = pubOffers.some(o => o.id === 'dasri_camel:pan_salt_block');
  const hasDates = pubOffers.some(o => o.id === 'dasri_camel:date_bale');
  const covertHidden = !pubOffers.some(o => o.id === 'yuni_smuggle:smuggled_steel') && allOffers.some(o => o.id === 'yuni_smuggle:smuggled_steel');

  const blk = S.pilgrimMarketBuy('ck.salt_fair_exchange', 'yuni_smuggle:smuggled_steel', 1, { account: 'player:factor', actor: 'factor' });
  const okSteel = S.pilgrimMarketBuy('ck.salt_fair_exchange', 'yuni_smuggle:smuggled_steel', 1, { account: 'player:factor', actor: 'factor', covert: true });
  const okSalt = S.pilgrimMarketBuy('ck.salt_fair_exchange', 'dasri_camel:pan_salt_block', 3, { account: 'player:factor', actor: 'factor' });
  const ownsOk = S.owns(S.R.actor.factor, 'izani_smuggled_blade') === 1 && S.owns(S.R.actor.factor, 'dasri_salt_block') === 3;
  let whSalt = 0;
  S.withEcon('chakipunku', () => { whSalt = S.stockOf('salt'); });
  const led = S.ledger(snap0, S.ledgerSnap());

  const WD = freshWorld({ flatCaravan: true, dasriClosed: true });
  global.CK_SIM.stepMinutes(WD, 9 * 1440);
  const disOffers = WD.S.pilgrimMarketOffers('ck.salt_fair_exchange', { covert: true });
  const leaked = disOffers.some(o => o.stream === 'dasri_camel');

  ok('ck.salt_fair_exchange exchanges pan-salt/dates/hides, guards covert steel, closes ledger & cuts closed Dasri pass',
    hasSalt && hasDates && covertHidden && !blk.ok && okSteel.ok && okSalt.ok && ownsOk && whSalt === 3 && led.ok && disOffers.some(o => o.stream === 'guari_wool'),
    early.length > 0 || leaked || !led.ok,
    'pubLots=' + pubOffers.length + ', tax=' + S.PILGRIMS.markets['ck.salt_fair_exchange'].stats.taxPaid + ', ledgerOk=' + led.ok);
}

/* 5. Dual-LOD ABSTRACT -> PRESENTED mid-fair + deterministic replay */
{
  const W = freshWorld({ flatCaravan: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  S.level('chakipunku', 'abstract');
  S.level('guari', 'abstract');

  global.CK_SIM.stepMinutes(W, 9 * 1440 + 6 * 60);
  const absRep = S.pilgrimReport('ck.autumn_salt_fair');
  const absMkt = S.pilgrimMarketOffers('ck.salt_fair_exchange');

  S.level('chakipunku', 'presented');
  const livePilgrims = S.all('actor').filter(a => a.transient && a.group && a.group.indexOf('pilg:') === 0).length;
  global.CK_SIM.stepMinutes(W, 2 * 1440);
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('ABSTRACT -> PRESENTED fair promotion preserves accounting & closes SIM.ledger with 0.00 residual',
    absRep.stats.mealsEaten > 0 && absRep.stats.offeringsPaid > 0 && absMkt.length > 0 && livePilgrims >= 8 && led.ok,
    !led.ok,
    'absMeals=' + absRep.stats.mealsEaten + ', liveActors=' + livePilgrims + ', ledgerOk=' + led.ok);
}

console.log(bad ? '\n' + bad + ' FAILED' : '\nPASS Chakipunku Stage C4 seasonal/nitre/salt-fair sim OK.');
process.exit(bad ? 1 : 0);
