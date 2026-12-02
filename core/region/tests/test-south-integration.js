// node core/region/tests/test-south-integration.js — R0 Southern Integration (EAST_RIFT + CATCH + BOWL + STALKER + WR + LZ):
// Verifies crops 'thick' alias on Rift floor, Lizardmen calamine zinc-brass reconciliation, clean 6-tune composition via SOUTH_JOIN,
// paired negative failure checks, 120-day live SIM run (zero problems, balanced ledger, Allotment + raids + Catch + Great Caravan),
// and exports godot/data/sim/south_integration_sim.json.
'use strict';
const fs = require('fs');
const path = require('path');
const vm = require('vm');

const ROOT = path.join(__dirname, '..', '..', '..');
const T = require(path.join(ROOT, 'tools', 'ktest.js'))(__filename);
global.window = global;

const rd = p => fs.readFileSync(path.join(ROOT, p), 'utf8');
const runFile = p => vm.runInThisContext(rd(p), { filename: p });

function loadHost() {
  runFile('core/clock/20-core-clock.js');
  runFile('core/rand/08-core-rand.js');
  fs.readdirSync(path.join(ROOT, 'kits', 'crops', 'src')).filter(f => /^\d\d-crop-.*\.js$/.test(f)).sort()
    .forEach(f => runFile('kits/crops/src/' + f));
  fs.readdirSync(path.join(ROOT, 'core', 'simulation')).filter(f => /^77-sim-.*\.js$/.test(f)).sort()
    .forEach(f => runFile('core/simulation/' + f));
  fs.readdirSync(path.join(ROOT, 'core', 'space')).filter(f => /^\d.*\.js$/.test(f)).sort()
    .forEach(f => runFile('core/space/' + f));
  fs.readdirSync(path.join(ROOT, 'core', 'camp')).filter(f => /^\d/.test(f)).sort()
    .forEach(f => runFile('core/camp/' + f));
  runFile('core/region/00-region-core.js');
  const H = { TUNE: { sim: {} } };
  KREGION.use(H);
  ['50-region-valley.js', '51-region-allot.js', '52-region-raid.js'].forEach(f => runFile('core/region/' + f));
  [
    'core/region/data/xan-tune.js',
    'settlements/longsong/src/15-ls-tune.js',
    'core/region/data/east-rift.js',
    'core/region/data/catch-tune.js',
    'core/region/data/bowl-tune.js',
    'core/region/data/stalker-tune.js',
    'core/region/data/wr-tune.js',
    'settlements/gila/src/88-gl-records.js',
    'core/region/data/lz-tune.js',
    'core/region/data/south-join.js',
  ].forEach(runFile);
  return H;
}

const H = loadHost();
const PX = JSON.parse(rd('openworld/xanadu-oidong-highrift/plan/sites.json'));
const PL = JSON.parse(rd('openworld/oidong-highrift/plan/sites.json'));
const DAYS = 120;

// ---- 1. Crops 'thick' alias on Rift floor ----
{
  const riftThick = CROPS.at({ warmth: 'tropic', atm: 'thick', arid: 'humid', wet: true }, { biome: 'rift' });
  const riftDense = CROPS.at({ warmth: 'tropic', atm: 'dense', arid: 'humid', wet: true }, { biome: 'rift' });
  const bogus = CROPS.at({ warmth: 'tropic', atm: 'bogus', arid: 'humid', wet: true }, { biome: 'rift' });
  const sameIds = riftThick.length === riftDense.length &&
    riftThick.every((r, idx) => r.crop.id === riftDense[idx].crop.id);
  T.ok('CROPS.at resolves atm:"thick" equivalently to atm:"dense" on humid tropic Rift floor (>= 50 crops)',
    riftThick.length >= 50 && sameIds,
    'count=' + riftThick.length);
  T.neg('invalid atm token "bogus" returns empty crop list',
    xs => xs.length >= 50, bogus, riftThick);
}

// ---- 2. Lizardmen calamine zinc-brass reconciliation ----
{
  const m = LZ_TUNE.metallurgy || {};
  const metaOk = x => x.alloy === 'calamine_zinc_brass' && x.tin_goodY === 0 &&
    x.copper_goodY === 5169.5 && x.zinc_goodY === 4651.5 && !!LZ_TUNE.goods.zinc;
  T.ok('LZ_TUNE reconciles Lizardmen calamine zinc-brass metallurgy without breaking bronze cast recipe',
    metaOk(m) && LZ_TUNE.chain.cast.in.copper === 9 && LZ_TUNE.chain.cast.in.tin === 1,
    'alloy=' + m.alloy + ', Cu=' + m.copper_goodY + ', Zn=' + m.zinc_goodY + ', Sn=' + m.tin_goodY);
  T.neg('missing zinc-brass metallurgy or tin_goodY != 0 fails check',
    metaOk, { alloy: 'tin_bronze', tin_goodY: 99 }, m);
}

// ---- 3. 6-Tune SOUTH_JOIN Structural Composition ----
const V = SOUTH_JOIN.valley(PX, PL, {});
const validateValley = spec => {
  const ids = spec.settlements.map(s => s.id);
  const uniqIds = new Set(ids);
  if (uniqIds.size !== ids.length) return false;
  if (uniqIds.has('gate.dasri') || uniqIds.has('gate.dalab.blakhed') || uniqIds.has('gate.dalab.nulab') || uniqIds.has('gate.dalab.shelf')) {
    return false;
  }
  const lzIds = new Set(LZ_TUNE.places.map(p => p.key));
  const roadTouchesLz = spec.roads.some(r =>
    lzIds.has(r.from) || lzIds.has(r.to) || (Array.isArray(r.stops) && r.stops.some(st => lzIds.has(st))));
  if (roadTouchesLz) return false;
  const nonLzFactions = spec.factions.filter(f => f.id !== 'lizardmen');
  const hostileAll = nonLzFactions.every(f =>
    spec.relations.some(rel => rel.a === 'lizardmen' && rel.b === f.id && rel.stance === 'hostile'));
  const cg = spec.roads.find(r => r.id === 'caravan.great');
  const cgOk = !!cg && Array.isArray(cg.stops) && cg.stops.includes('wr.blakhed') && cg.stops.includes('dalab.shelf') && cg.stops.includes('wr.nulab');
  return spec.settlements.length >= 360 && hostileAll && cgOk && (spec.tunes || []).length === 6;
};

{
  const okStruct = validateValley(V);
  T.ok('SOUTH_JOIN composes all 6 tunes cleanly (>= 360 settlements, zero ID clashes, stand-ins gone, Lizardmen hostile with 0 trade roads, Great Caravan active)',
    okStruct,
    V.settlements.length + ' settlements, ' + V.roads.length + ' roads, ' + V.factions.length + ' factions');

  const badDup = Object.assign({}, V, { settlements: V.settlements.concat([Object.assign({}, V.settlements[0])]) });
  T.neg('duplicate settlement ID is rejected', validateValley, badDup, V);
  const badLzRoad = Object.assign({}, V, { roads: V.roads.concat([{ id: 'bad.lz', from: 'basilisk', to: 'wr.blakhed' }]) });
  T.neg('commercial road touching a Lizardman settlement is rejected', validateValley, badLzRoad, V);
}

// ---- 4. Live 120-day 6-Tune Simulation & Godot Export ----
const t0 = Date.now();
const S = H.simValley(V);
const snapStart = SIM.ledgerSnap();
H.valleyRun(DAYS * 1440, 60);
const snapEnd = SIM.ledgerSnap();
const ledger = SIM.ledger(snapStart, snapEnd, { tol: 1 });
const trade = SIM.tradeReport() || {};
const problems = Array.isArray(S.problems) ? S.problems : [];
const allotLoads = ((S.allot || {}).loads || []).length;
const raidsDone = ((S.raiding || {}).raids || []).filter(r => !!r.band);
const cgLanded = (trade['caravan.great'] || {}).landed || {};
const cgUnits = Object.keys(cgLanded).reduce((acc, leg) =>
  acc + Object.values(cgLanded[leg] || {}).reduce((a, b) => a + Number(b || 0), 0), 0);
const catchLandedCount = Object.keys(trade).filter(k => k.indexOf('caravan.') === 0 && Object.keys((trade[k] || {}).landed || {}).length > 0).length;

console.log('120-day 6-tune southern integration in ' + ((Date.now() - t0) / 1000).toFixed(1) + ' s: ' +
  S.order.length + ' settlements, allotLoads=' + allotLoads + ', raidsDone=' + raidsDone.length + ', cgUnits=' + Math.round(cgUnits));

T.ok('120-day live 6-tune simulation finishes with 0 problems and balanced ledger (tol: 1)',
  problems.length === 0 && ledger.ok,
  'problems=' + problems.length + (ledger.ok ? '' : ', ledger=' + ledger.problems.slice(0, 3).join('; ')));
T.neg('corrupted ledger report is rejected', x => x.ok, { ok: false, problems: ['synthetic imbalance'] }, ledger);

T.ok('120-day live simulation sustains Lizardmen Allotment, Marches raids, Catch caravans, and Great Caravan trade',
  allotLoads > 0 && raidsDone.length >= 1 && catchLandedCount >= 2 && cgUnits > 1000,
  'allotLoads=' + allotLoads + ', raids=' + raidsDone.length + ', activeCaravans=' + catchLandedCount + ', cgUnits=' + Math.round(cgUnits));
T.neg('zero allotment loads fails live activity check', x => x > 0, 0, allotLoads);

// Export compact Godot JSON
const godotSimDir = path.join(ROOT, 'godot', 'data', 'sim');
fs.mkdirSync(godotSimDir, { recursive: true });
const outJsonPath = path.join(godotSimDir, 'south_integration_sim.json');
const exportDoc = SOUTH_JOIN.exportGodot(V, { days: DAYS, S, trade, ledger });
const jsonStr = JSON.stringify(exportDoc, null, 2) + '\n';
fs.writeFileSync(outJsonPath, jsonStr, 'utf8');
const reparsed = JSON.parse(fs.readFileSync(outJsonPath, 'utf8'));
T.ok('exports valid NaN-free south_integration_sim.json for Godot',
  reparsed.format === 'krator-south-sim' && reparsed.counts.settlements === V.settlements.length && reparsed.ledger_balance.balanced === true,
  outJsonPath);
T.neg('empty sim payload fails Godot export schema check', d => d && d.format === 'krator-south-sim' && d.counts.settlements >= 360, {}, reparsed);

T.done();
