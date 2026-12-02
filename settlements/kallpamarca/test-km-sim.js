// node settlements/kallpamarca/test-km-sim.js — Stage K4 Kallpamarca Double Dark Hold,
// Apu's Pasture Expedition Muster camps, honey/charcoal/wool/covert-iron exchange & Dual-LOD SIM.ledger tests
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
const KM_SIM_SRC = fs.readFileSync(path.join(__dirname, 'src', '44-km-sim.js'), 'utf8');

function freshWorld(opts) {
  SIM_FILES.forEach(f => (0, eval)(fs.readFileSync(path.join(SIM_DIR, f), 'utf8')));
  (0, eval)(KM_SIM_SRC);
  return global.KM_SIM.build(global.SIM, opts);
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
  const pm8 = S.inSeason('pasture-muster', 8 * 1440 + 60);
  const pm38 = S.inSeason('pasture-muster', 38 * 1440 + 60);
  const off = S.inSeason('pasture-muster', 2 * 1440) || S.inSeason('double-dark', 15 * 1440);
  ok('Kallpamarca Double Dark (91 d) & Pasture Muster (30 d) match periods',
    dd0 && dd91 && pm8 && pm38,
    off,
    'dd=0/91, muster=8/38');
}

/* 2. Double Dark shuts Charcoal Rim (0 charcoal, ->VIGIL) while Honey Vault stays open */
{
  const W = freshWorld(), S = W.S;
  let charBefore = 0, honeyBefore = 0, charDD = 0, honeyDD = 0, charDay1 = 0, burnerVigil = false, vaultOpen = false;
  S.withEcon('kallpamarca', () => { charBefore = S.ECON.made.charcoal || 0; honeyBefore = S.ECON.made.honey || 0; });
  global.KM_SIM.stepMinutes(W, 1440, (_m, _d, h) => {
    if (Math.floor(h) === 12) {
      if (S.R.actor.burner1.activity === 'VIGIL') burnerVigil = true;
      vaultOpen = S.isOpen(S.R.place.km_honey_vault, 'WORK', 12);
    }
  });
  S.withEcon('kallpamarca', () => {
    charDD = (S.ECON.made.charcoal || 0) - charBefore;
    honeyDD = (S.ECON.made.honey || 0) - honeyBefore;
  });
  global.KM_SIM.stepMinutes(W, 1440);
  S.withEcon('kallpamarca', () => { charDay1 = (S.ECON.made.charcoal || 0) - charBefore; });

  const WN = freshWorld({ noObservance: true });
  let neg0 = 0, neg1 = 0;
  WN.S.withEcon('kallpamarca', () => { neg0 = WN.S.ECON.made.charcoal || 0; });
  global.KM_SIM.stepMinutes(WN, 1440);
  WN.S.withEcon('kallpamarca', () => { neg1 = (WN.S.ECON.made.charcoal || 0) - neg0; });

  ok('Double Dark shuts Charcoal Rim (0 charcoal, ->VIGIL) while Honey Vault stays open',
    charDD === 0 && charDay1 > 0 && honeyDD > 0 && burnerVigil && vaultOpen,
    !(neg1 > 0),
    'charDD=' + charDD + ', charDay1=' + charDay1 + ', honeyDD=' + honeyDD + ', negChar=' + neg1);
}

/* 3. Pasture Muster overflows Gate Hostel into km_muster_camp, tracks Guari expeditions & closes ledger */
{
  const W = freshWorld({ flatMuster: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  global.KM_SIM.stepMinutes(W, 2 * 1440);
  const offTents = S.pilgrimCampTents('km_muster_camp');

  global.KM_SIM.stepMinutes(W, 6 * 1440);
  let maxTents = 0, maxActive = 0, awayGu = 0;
  global.KM_SIM.stepMinutes(W, 4 * 1440, () => {
    maxTents = Math.max(maxTents, S.pilgrimCampTents('km_muster_camp'));
    maxActive = Math.max(maxActive, S.pilgrimReport('km.pasture_expedition').activePilgrims);
    awayGu = Math.max(awayGu, S.awayPilgrims('guari'));
  });
  global.KM_SIM.stepMinutes(W, 5 * 1440);
  const postTents = S.pilgrimCampTents('km_muster_camp');
  const rep = S.pilgrimReport('km.pasture_expedition');
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('Pasture Expedition Muster pitches km_muster_camp tents, tracks Guari harvesters, strikes tents after, closes ledger',
    maxActive >= 18 && maxTents > 0 && postTents === 0 && awayGu > 0 && rep.stats.offeringsPaid > 0 && led.ok,
    offTents > 0 || !led.ok,
    'peakActive=' + maxActive + ', peakTents=' + maxTents + ', postTents=' + postTents + ', awayGu=' + awayGu + ', ledgerOk=' + led.ok);
}

/* 4. Muster Exchange trades charcoal/wool/honey, guards covert Talei iron & cuts closed Talei pass */
{
  const W = freshWorld({ flatMuster: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  global.KM_SIM.stepMinutes(W, 3 * 1440);
  const early = S.pilgrimMarketOffers('km.muster_exchange');

  global.KM_SIM.stepMinutes(W, 6 * 1440);
  const pubOffers = S.pilgrimMarketOffers('km.muster_exchange');
  const allOffers = S.pilgrimMarketOffers('km.muster_exchange', { covert: true });
  const hasCharcoal = pubOffers.some(o => o.id === 'guari_harvesters:charcoal_bundle');
  const hasHoney = pubOffers.some(o => o.id === 'pasture_scouts:sealed_honey_jar');
  const covertHidden = !pubOffers.some(o => o.id === 'talei_smugglers:smuggled_bloom') && allOffers.some(o => o.id === 'talei_smugglers:smuggled_bloom');

  const blk = S.pilgrimMarketBuy('km.muster_exchange', 'talei_smugglers:smuggled_bloom', 1, { account: 'player:warden', actor: 'warden' });
  const okIron = S.pilgrimMarketBuy('km.muster_exchange', 'talei_smugglers:smuggled_bloom', 1, { account: 'player:warden', actor: 'warden', covert: true });
  const okHoney = S.pilgrimMarketBuy('km.muster_exchange', 'pasture_scouts:sealed_honey_jar', 2, { account: 'player:warden', actor: 'warden' });
  const ownsOk = S.owns(S.R.actor.warden, 'contraband_iron_bloom') === 1 && S.owns(S.R.actor.warden, 'tower_honey_jar') === 2;
  const led = S.ledger(snap0, S.ledgerSnap());

  const WT = freshWorld({ flatMuster: true, taleiClosed: true });
  global.KM_SIM.stepMinutes(WT, 9 * 1440);
  const closedOffers = WT.S.pilgrimMarketOffers('km.muster_exchange', { covert: true });
  const leaked = closedOffers.some(o => o.stream === 'talei_smugglers');

  ok('km.muster_exchange trades charcoal/wool/honey, guards covert iron, closes ledger & cuts closed Talei pass',
    hasCharcoal && hasHoney && covertHidden && !blk.ok && okIron.ok && okHoney.ok && ownsOk && led.ok && closedOffers.some(o => o.stream === 'guari_harvesters'),
    early.length > 0 || leaked || !led.ok,
    'pubLots=' + pubOffers.length + ', tax=' + S.PILGRIMS.markets['km.muster_exchange'].stats.taxPaid + ', ledgerOk=' + led.ok);
}

/* 5. Dual-LOD ABSTRACT -> PRESENTED muster promotion + deterministic replay */
{
  const W = freshWorld({ flatMuster: true }), S = W.S;
  const snap0 = S.ledgerSnap();
  S.level('kallpamarca', 'abstract');
  S.level('guari', 'abstract');

  global.KM_SIM.stepMinutes(W, 9 * 1440 + 6 * 60);
  const absRep = S.pilgrimReport('km.pasture_expedition');
  const absMkt = S.pilgrimMarketOffers('km.muster_exchange');

  S.level('kallpamarca', 'presented');
  const livePilgrims = S.all('actor').filter(a => a.transient && a.group && a.group.indexOf('pilg:') === 0).length;
  global.KM_SIM.stepMinutes(W, 2 * 1440);
  const led = S.ledger(snap0, S.ledgerSnap());

  ok('ABSTRACT -> PRESENTED muster promotion preserves accounting & closes SIM.ledger with 0.00 residual',
    absRep.stats.mealsEaten > 0 && absRep.stats.offeringsPaid > 0 && absMkt.length > 0 && livePilgrims >= 8 && led.ok,
    !led.ok,
    'absMeals=' + absRep.stats.mealsEaten + ', liveActors=' + livePilgrims + ', ledgerOk=' + led.ok);
}

console.log(bad ? '\n' + bad + ' FAILED' : '\nPASS Kallpamarca Stage K4 seasonal/charcoal/pasture-muster sim OK.');
process.exit(bad ? 1 : 0);
