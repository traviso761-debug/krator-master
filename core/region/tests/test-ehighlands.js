// node core/region/tests/test-ehighlands.js — Eastern Highlands 11-settlement unified economic tune test.
// Runs a full 365-day year across all 6 Guari towns + all 5 Hill Talei settlements + 4 border gateways,
// verifying SIM.ledger mass conservation (0.00 residual), < 1% hunger/thirst at all 11 settlements,
// healthy cross-plateau industrial clearing (silver, iron, tools, salt, charcoal, almanacs, tea, nitre),
// and negative controls for dry wells, Dasri blockade, and Talia tally closure.
const fs = require('fs'), path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
global.window = global;
const ROOT = path.join(__dirname, '..', '..', '..');
const rd = p => fs.readFileSync(path.join(ROOT, p), 'utf8');

function load() {
  (0, eval)(rd('core/clock/20-core-clock.js'));
  fs.readdirSync(path.join(ROOT, 'core', 'simulation'))
    .filter(f => /^77-sim-.*\.js$/.test(f))
    .sort()
    .forEach(f => (0, eval)(rd('core/simulation/' + f)));
  (0, eval)(rd('core/region/00-region-core.js'));
  const H = { TUNE: { sim: {} } };
  KREGION.use(H);
  (0, eval)(rd('core/region/50-region-valley.js'));
  (0, eval)(rd('core/region/data/ehighlands-tune.js'));
  return H;
}

function run(days, opts) {
  const H = load();
  const V = EHIGHLANDS_TUNE.valley(opts || {});
  const S = H.simValley(V);
  const a = SIM.ledgerSnap();
  H.valleyRun(days * 1440, 60);
  const b = SIM.ledgerSnap();
  return {
    H: H, V: V, S: S,
    B: H.valleyBooks().towns,
    trade: SIM.tradeReport() || {},
    ledger: SIM.ledger(a, b, { tol: 1 }),
  };
}

const t0 = Date.now();
const Y = run(365);
const B = Y.B;
const totalPop = EHIGHLANDS_TUNE.places.reduce((n, p) => n + p.people, 0);
console.log('a year of the Eastern Highlands in ' + ((Date.now() - t0) / 1000).toFixed(1) + ' s: ' +
  Y.S.order.length + ' settlements/gates, ' + totalPop + ' highland people');

// 1. All 11 inhabited settlements + 4 gateways declared cleanly
{
  const problems = Y.S.problems || [];
  T.ok('all 11 Eastern Highlands settlements + 4 gateways declared cleanly (0 problems)',
    Y.S.order.length === 15 && problems.length === 0 && totalPop === 23702,
    Y.S.order.length + ' entries, pop=' + totalPop + ', problems=' + (problems.slice(0, 3).join('; ') || 'none'));
}

// 2. Exact SIM.ledger conservation across the whole year
T.ok('full 365-day SIM.ledger balances across all 11 settlements, 4 gates & 17 goods',
  Y.ledger.ok,
  Y.ledger.ok ? 'residual=0.00' : Y.ledger.problems.slice(0, 4).join('; '));

// 3. Every settlement fed and watered all year (< 1% short) + dry-well negative control
const fedCheck = Bk => {
  const bad = [];
  EHIGHLANDS_TUNE.places.forEach(p => {
    const x = Bk[p.id];
    if (!x || !x.people) return;
    ['grain', 'water'].forEach(g => {
      const e = x.eaten[g] || 0, h = x.hungry[g] || 0;
      if (e + h <= 0 || h > (e + h) * 0.01) {
        bad.push(p.id + ' ' + g + ' short ' + Math.round(h) + ' / ' + Math.round(e + h));
      }
    });
  });
  return { ok: !bad.length, bad: bad };
};

{
  const fc = fedCheck(B);
  T.ok('all 11 settlements fed & watered all year (< 1% short)',
    fc.ok,
    fc.bad.slice(0, 4).join('; ') || 'all 11 < 1% short');

  const dry = run(30, { drySpring: 'stalei000005' });
  T.neg('a settlement whose spring dries goes thirsty (Furtxa dry test)',
    Bk => fedCheck(Bk).ok,
    dry.B,
    B);
}

// 4. Industrial specialization & cross-plateau clearing checks
{
  const qSil = (B.sguariqorip1.made.silver || 0);
  const gCloth = (B.s5p5j083tj.made.cloth || 0);
  const kpChar = (B.sguarikallp1.made.charcoal || 0);
  const ckSalt = (B.sguarichaki1.made.salt || 0);
  const ckNitre = (B.sguarichaki1.made.nitre || 0);
  const umAlm = (B.sguariumapa1.made.almanacs || 0);
  const tvTea = (B.sguariviejo1.made.tea || 0);
  const aiTools = (B.stalei000001.made.tools || 0);
  const fxOre = (B.stalei000005.made.iron_ore || 0);

  const goodProd = qSil > 15000 && gCloth > 40000 && kpChar > 200000 &&
    ckSalt > 200000 && ckNitre > 80000 && umAlm > 25000 && tvTea > 35000 && aiTools > 30000 && fxOre > 120000;
  T.ok('highland workshops hit annual specialization targets',
    goodProd,
    'silver=' + Math.round(qSil) + ' cloth=' + Math.round(gCloth) + ' char=' + Math.round(kpChar) +
    ' salt=' + Math.round(ckSalt) + ' nitre=' + Math.round(ckNitre) + ' alm=' + Math.round(umAlm) +
    ' tea=' + Math.round(tvTea) + ' tools=' + Math.round(aiTools) + ' ore=' + Math.round(fxOre));
}

// 5. Cross-settlement & gateway flow checks + blockade negative controls
{
  const guImp = B.s5p5j083tj.imported || {};
  const umImp = B.sguariumapa1.imported || {};
  const gTaliaImp = (B['gate.talia'].imported || {});
  const gDasriImp = (B['gate.dasri'].imported || {});
  const flowOk = (guImp.silver || 0) > 1000 && (guImp.charcoal || 0) > 5000 && (guImp.salt || 0) > 2000 &&
    (umImp.grain || 0) > 5000 && (gTaliaImp.iron || 0) > 1000 && (gDasriImp.nitre || 0) > 1000;
  T.ok('cross-plateau caravans supply Guari, Umapampa pilgrim deficit, Talia iron & Dasri nitre gates',
    flowOk,
    'gu[sil=' + Math.round(guImp.silver || 0) + ',char=' + Math.round(guImp.charcoal || 0) + ',salt=' + Math.round(guImp.salt || 0) +
    '] um[grain=' + Math.round(umImp.grain || 0) + '] talia[iron=' + Math.round(gTaliaImp.iron || 0) + '] dasri[nitre=' + Math.round(gDasriImp.nitre || 0) + ']');

  const closedTalia = run(90, { taliaClosed: true });
  T.neg('Talia blockade halts iron exports to gate.talia',
    Bk => ((Bk['gate.talia'].imported || {}).iron || 0) > 100,
    closedTalia.B,
    B);

  const closedDasri = run(90, { dasriClosed: true });
  T.neg('Dasri blockade halts nitre exports to gate.dasri',
    Bk => ((Bk['gate.dasri'].imported || {}).nitre || 0) > 100,
    closedDasri.B,
    B);
}

T.done();
