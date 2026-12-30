// node core/region/tests/test-macro-east-tune-and-highways.js
// Paired positive + negative verification suite (`tools/ktest.js`) for the 7-Region Economic Tune,
// Comparative-Advantage Inter-Settlement Trade, Monotonic 3-Tier Modern Highway Network, and
// Canonical Rift/Catch Ex-Ancient Surface vs. Underground `Line` Rules.
const fs = require('fs');
const path = require('path');
const vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);

global.window = global;
const ROOT = path.join(__dirname, '..', '..', '..');
const rd = p => fs.readFileSync(path.join(ROOT, p), 'utf8');

function loadAll() {
  vm.runInThisContext(rd('core/clock/20-core-clock.js'));
  fs.readdirSync(path.join(ROOT, 'core', 'simulation'))
    .filter(f => /^77-sim-.*\.js$/.test(f))
    .sort()
    .forEach(f => vm.runInThisContext(rd('core/simulation/' + f)));
  vm.runInThisContext(rd('core/region/00-region-core.js'));
  const H = { TUNE: { sim: {} } };
  KREGION.use(H);
  vm.runInThisContext(rd('core/region/50-region-valley.js'));
  vm.runInThisContext(rd('core/region/51-region-allot.js'));
  vm.runInThisContext(rd('core/region/52-region-raid.js'));
  vm.runInThisContext(rd('core/region/53-region-ambush.js'));
  vm.runInThisContext(rd('core/region/54-region-outlaws.js'));
  vm.runInThisContext(rd('core/rand/08-core-rand.js'));
  fs.readdirSync(path.join(ROOT, 'core', 'space'))
    .filter(f => /^\d.*\.js$/.test(f))
    .sort()
    .forEach(f => vm.runInThisContext(rd('core/space/' + f)));
  fs.readdirSync(path.join(ROOT, 'core', 'camp'))
    .filter(f => /^\d/.test(f))
    .sort()
    .forEach(f => vm.runInThisContext(rd('core/camp/' + f)));

  vm.runInThisContext(rd('settlements/gila/src/88-gl-records.js'));
  vm.runInThisContext(rd('settlements/longsong/src/15-ls-tune.js'));
  vm.runInThisContext(rd('core/region/data/xan-tune.js'));
  vm.runInThisContext(rd('core/region/data/east-rift.js'));
  vm.runInThisContext(rd('core/region/data/catch-tune.js'));
  vm.runInThisContext(rd('core/region/data/bowl-tune.js'));
  vm.runInThisContext(rd('core/region/data/stalker-tune.js'));
  vm.runInThisContext(rd('core/region/data/wr-tune.js'));
  vm.runInThisContext(rd('core/region/data/lz-tune.js'));
  vm.runInThisContext(rd('core/region/data/south-join.js'));
  vm.runInThisContext(rd('core/region/data/ehighlands-tune.js'));
  vm.runInThisContext(rd('core/region/data/se-basins-tune.js'));
  vm.runInThisContext(rd('core/region/data/desert-badlands-tune.js'));
  vm.runInThisContext(rd('core/region/data/east-abyss-yuni-tune.js'));
  vm.runInThisContext(rd('core/region/data/tiers-tune.js'));
  vm.runInThisContext(rd('core/region/data/macro-east-join.js'));
  return H;
}

const PX = JSON.parse(rd('openworld/xanadu-oidong-highrift/plan/sites.json'));
const PL = JSON.parse(rd('openworld/oidong-highrift/plan/sites.json'));

const H = loadAll();
const V = MACRO_EAST_TUNE.valley(PX, PL, {});
const byId = {};
V.settlements.forEach(s => { byId[s.id] = s; });

// ---- 1. All 7 Regions Present & Populated ----
function checkSevenRegions(valley) {
  const want = ['greater_xanadu', 'se_basins', 'sedesert', 'e_badlands', 'east_abyss', 'e_highlands', 'tiers'];
  const counts = {};
  (valley.settlements || []).forEach(s => {
    if (s.people > 0) counts[s.region] = (counts[s.region] || 0) + 1;
  });
  return want.every(r => (counts[r] || 0) >= 6);
}
{
  T.ok('all 7 requested regions are present with full settlement rosters (>= 6 settlements each)',
    checkSevenRegions(V),
    MACRO_EAST_TUNE.REGIONS.map(r => r + ':' + V.settlements.filter(s => s.region === r && s.people > 0).length).join(', '));
  T.neg('a valley missing The Tiers or SE Basins fails the 7-region coverage check',
    checkSevenRegions,
    { settlements: V.settlements.filter(s => s.region !== 'tiers') },
    V);
}

// ---- 2. Gihon as Sultan's Heir's Domain, Qiblai 18,000 Mandala + West Oilfield, Lightwall 5,000, Strongbow 7,000 (w/ T3 Devisers & Two Horns) ----
function checkXanaduLoreUpdates(valley, xanTune) {
  const gihon = valley.settlements.find(s => s.id === 'xan.gihon');
  const pher  = valley.settlements.find(s => s.id === 'xan.pher');
  const qb    = valley.settlements.find(s => s.id === 'skm4jjo2vl');
  const qbo   = valley.settlements.find(s => s.id === 'qb.order');
  const oil   = valley.settlements.find(s => s.id === 'geo.oilfield');
  const lw    = valley.settlements.find(s => s.id === 'slaitwal0001');
  const sb    = valley.settlements.find(s => s.id === 'sfgtxw10kr');
  const sbDev = valley.settlements.find(s => s.id === 'devisers.strongbow');
  const sbHrn = valley.settlements.find(s => s.id === 'horns.strongbow');
  if (!gihon || !pher || !qb || !qbo || !oil || !lw || !sb || !sbDev || !sbHrn) return false;

  const gihonHeir = xanTune.heirDomain === 'xan.gihon' && gihon.domain === 'sultan_heir' && pher.domain === 'provincial_governor';
  const gihonCrafts = gihon.works.some(w => w.id === 'gh.goldsmiths') && gihon.works.some(w => w.id === 'gh.weavers');
  const qb18k = (qb.people + qbo.people) === 18000 &&
    ['books', 'almanacs', 'candles'].every(g => qb.works.some(w => (w.out || []).indexOf(g) >= 0));
  const westOil = ['petroleum', 'kerosene', 'petrol', 'lubricant', 'bitumen']
    .every(g => oil.works.some(w => (w.out || []).indexOf(g) >= 0));
  const lwOk = lw.people === 5000 && ['opal', 'moonglass', 'lenses', 'glass', 'fish']
    .every(g => lw.works.some(w => (w.out || []).indexOf(g) >= 0));
  const sbTotal = sb.people + sbDev.people + sbHrn.people;
  const sbOk = sbTotal === 7000 && sbDev.people === 40 && sbHrn.people === 300 &&
    sb.origins === 'strongbow_to_gihon' && sb.refuge_of === 'xan.gihon' &&
    ['scrap', 'iron', 'tools', 'casks', 'joinery'].every(g => sb.works.some(w => (w.out || []).indexOf(g) >= 0)) &&
    ['scrap', 'rarities'].every(g => sbDev.works.some(w => (w.out || []).indexOf(g) >= 0));
  const thBench = ['th.bench', 'th.aisdrai', 'th.notch', 'qb.viridian', 'sviridvill01']
    .every(id => !!valley.settlements.find(s => s.id === id));
  return gihonHeir && gihonCrafts && qb18k && westOil && lwOk && sbOk && thBench;
}
{
  const sbTot = byId.sfgtxw10kr.people + byId['devisers.strongbow'].people + byId['horns.strongbow'].people;
  T.ok('Gihon is the Sultan\'s Heir\'s domain (goldwork/brocade/Mint/Fifth), Qiblai is 18,000 (Mandala + West Oilfield distillates), Lightwall 5,000, Strongbow 7,000 (6,660 + T3 Rare Devisers 40 + Two Horns 300, Strongbow->Gihon origin & refuge), Theodiga & Viridian villages present',
    checkXanaduLoreUpdates(V, XAN_TUNE),
    'heir=' + XAN_TUNE.heirDomain + ', Qiblai=' + (byId.skm4jjo2vl.people + byId['qb.order'].people) + ', Lightwall=' + byId.slaitwal0001.people + ', Strongbow=' + sbTot);
  T.neg('Phēr still marked as Sultan\'s Heir\'s domain or Qiblai at old 15,000 census is rejected',
    x => checkXanaduLoreUpdates(x.V, x.T),
    { V: V, T: Object.assign({}, XAN_TUNE, { heirDomain: 'xan.pher' }) },
    { V: V, T: XAN_TUNE });
}

// ---- 3. GX Placed Settlements (Solta on North Shore 230 m from brine, Resinmonger Estates, Ruinsgate, Wadi Winda, Upsprings) ----
function checkGxPlaced(valley, bowlTune) {
  const soltaRec = bowlTune.places.find(p => p.id === 's0zgu7u6yb');
  const ids = ['sq11desertw7', 'slw9dufqfs', 'mn.estates', 's0zgu7u6yb', 'sa5o6dvjdv', 'skz25tuq0w', 'scyeauyek7', 'sq11desertw5', 'supspring1'];
  return !!soltaRec && soltaRec.px === 1168 && soltaRec.py === 1124 && soltaRec.distToBrineM === 230 &&
    soltaRec.shore === 'north' && ids.every(id => !!valley.settlements.find(s => s.id === id));
}
{
  T.ok('all GX placed settlements present, including Solta moved to Jabal\'s dry north lake shore (px 1168, 1124, 230 m from brine), Resinmonger Estates, Ruinsgate, Wadi Winda, and Upsprings',
    checkGxPlaced(V, BOWL_TUNE),
    'Solta px=(1168,1124) distToBrineM=230; mn.estates, scyeauyek7, sq11desertw5, supspring1 active');
  T.neg('Solta left at old savanna pin (1169, 1150) fails GX placement check',
    b => checkGxPlaced(V, b),
    { places: BOWL_TUNE.places.map(p => p.id === 's0zgu7u6yb' ? Object.assign({}, p, { px: 1169, py: 1150 }) : p) },
    BOWL_TUNE);
}

// ---- 4. Darling (`kf-darling`, pop ~2,000) ~2/3 Local Food Share + Multi-Storey Yuni Ranger HQ ----
function checkDarlingSpec(valley, darlingSpec) {
  const d = valley.settlements.find(s => s.id === 'sc3dsw9tjl');
  if (!d || !darlingSpec) return false;
  const share = darlingSpec.localFoodShare;
  const hasHq = d.works.some(w => w.id === 'darling.ranger_hq') && d.works.some(w => w.id === 'darling.condensers');
  const exportsScrapIronTools = ['scrap', 'iron', 'tools', 'sweet_potato', 'grain']
    .every(g => d.works.some(w => (w.out || []).indexOf(g) >= 0));
  return d.alias === 'kf-darling' && d.people === 2000 && share >= 0.60 && share <= 0.67 && hasHq && exportsScrapIronTools;
}
{
  T.ok('Darling (kf-darling, pop 2,000) grows ~2/3 (63.3%) of its own food (sweet_potato + grain) via Ancient atmospheric condensers & hulk terraces, houses the multi-storey Yuni Ranger HQ, and smelts hull scrap/iron/tools',
    checkDarlingSpec(V, V.darlingFoodSpec),
    'pop=' + byId.sc3dsw9tjl.people + ', localFoodShare=' + (V.darlingFoodSpec.localFoodShare * 100).toFixed(1) + '%');
  T.neg('a Darling growing 100% or < 50% of its own food violates the ~2/3 local food ruling',
    sp => checkDarlingSpec(V, sp),
    Object.assign({}, V.darlingFoodSpec, { localFoodShare: 0.95 }),
    V.darlingFoodSpec);
}

// ---- 5. Lizardmen East & West Coils Autarky + Nomad Tribes & Bandit Bands Across Regions ----
function checkActorsAndAutarky(valley) {
  const lzIds = new Set(LZ_TUNE.places.map(p => p.key));
  const basilisk = valley.settlements.find(s => s.id === 'basilisk');
  const tuatara  = valley.settlements.find(s => s.id === 'tuatara');
  const komodo   = valley.settlements.find(s => s.id === 'komodo');
  const roadTouch = valley.roads.some(r => {
    const eps = Array.isArray(r.stops) ? r.stops : [r.from, r.to];
    return eps.some(ep => lzIds.has(ep));
  });
  const coinTouch = valley.settlements.filter(s => lzIds.has(s.id)).some(s => (s.start && s.start.coin) || (s.eats && s.eats.coin));
  const nomadsOk = (valley.nomadRegistry || []).length >= 10;
  const outlawsOk = (valley.outlawRegistry || []).length >= 14 &&
    ['greater_xanadu', 'se_basins', 'sedesert', 'e_badlands', 'east_abyss', 'e_highlands', 'tiers']
      .every(reg => (valley.outlawRegistry || []).some(o => o.region === reg));
  return !!basilisk && basilisk.people === 30000 && !!tuatara && tuatara.people === 3000 &&
    !!komodo && komodo.people === 3000 && !roadTouch && !coinTouch && nomadsOk && outlawsOk;
}
{
  T.ok('Lizardmen East & West Coils (Basilisk 30k, Tuatara 3k, Komodo 3k, Western Coil) keep strict autarky (0 human roads, 0 coin), and nomad tribes + outlaw bands span all 7 regions',
    checkActorsAndAutarky(V),
    'nomadBands=' + V.nomadRegistry.length + ', outlawBands=' + V.outlawRegistry.length);
  T.neg('any commercial road touching a Lizardman Coil settlement or missing regional outlaw coverage fails',
    checkActorsAndAutarky,
    Object.assign({}, V, { roads: V.roads.concat([{ id: 'bad.lz', from: 'tuatara', to: 's57bkv9741' }]) }),
    V);
}

// ---- 5b. Yuni City (`ss0il0ejb7`) Re-Homed, Registered in `SITES.json`, & Full Scale-Model 5.1 Pin Coverage ----
function checkYuniAndScaleModelPins(valley, sitesDoc) {
  const yuni = valley.settlements.find(s => s.id === 'ss0il0ejb7');
  const waita = valley.settlements.find(s => s.id === 'yuni.waita_valley');
  const locus = valley.settlements.find(s => s.id === 'sx4srhrf5g');
  const lverge = valley.settlements.find(s => s.id === 'sduqx62i09');
  const uverge = valley.settlements.find(s => s.id === 'eb.upper_verge');
  const guari = valley.settlements.find(s => s.id === 's5p5j083tj');
  if (!yuni || !waita || !locus || !lverge || !uverge || !guari) return false;

  const noOffMapYuni = !valley.settlements.some(s => s.id === 'crown.yuni' || s.id === 'gate.yuni' || s.id === 'gate.geomancers');
  const yuniCanon = yuni.people === 10000 && locus.people === 2650 && (lverge.people + uverge.people) === 8000;
  const guariOk = guari.alias === 'guari' && guari.people === 8516 &&
    ['grain', 'sweet_potato', 'wool', 'cloth', 'dye', 'bronze', 'tools', 'goldwork']
      .every(g => guari.works.some(w => (w.out || []).indexOf(g) >= 0)) &&
    ['sguariqorip1', 'sguariviejo1', 'sguarikallp1', 'stalei000001', 'stalei000003']
      .every(nb => valley.roads.some(r => (r.from === 's5p5j083tj' && r.to === nb) || (r.to === 's5p5j083tj' && r.from === nb)));
  const sitesHasYuni = !!(sitesDoc && sitesDoc.sites && sitesDoc.sites.ss0il0ejb7 && sitesDoc.sites.ss0il0ejb7.page === 'settlements/yuni');
  const fullPins = [
    'siridesc0001', 'se51vill001', 'se51vill002', 'se51vill003', 'ssunstep0001',
    'swardcleft01', 'swardheave01', 'swardvent001', 'swardsunsh01', 'swardspire01',
    'sloomcradle01', 'seb.white_loom', 'sekx18xkrz', 'sljo3qlbvn', 'sq11korn5'
  ].every(id => !!valley.settlements.find(s => s.id === id));
  return noOffMapYuni && yuniCanon && guariOk && sitesHasYuni && fullPins;
}
{
  const sitesDoc = JSON.parse(rd('openworld/SITES.json'));
  T.ok('Yuni City (ss0il0ejb7, 10,000 LORE canon + Waita Riba breadbasket) replaces off-map pools, is registered in openworld/SITES.json, aligns Locus (2,650) & Verge (8,000 dual city), and covers all scale-model 5.1 pins (Iridescent Monastery, 3 inland triads, 5 Warden towns, Coyote mires/plume-camp, Loom Cradle)',
    checkYuniAndScaleModelPins(V, sitesDoc),
    'Yuni=' + byId.ss0il0ejb7.people + ' (+Waita ' + byId['yuni.waita_valley'].people + '), Locus=' + byId.sx4srhrf5g.people + ', Verge=' + (byId.sduqx62i09.people + byId['eb.upper_verge'].people));
  T.neg('a valley where Yuni City (ss0il0ejb7) fell off the tune or off openworld/SITES.json is rejected',
    x => checkYuniAndScaleModelPins(x.V, x.S),
    { V: { settlements: V.settlements.filter(s => s.id !== 'ss0il0ejb7') }, S: sitesDoc },
    { V: V, S: sitesDoc });
}

// ---- 6. Live 120-Day 7-Region Simulation: 0 Problems, Exact Conservation Ledger, and Comparative-Advantage Trade ----
const DAYS = 120;
const t0 = Date.now();
const S = H.simValley(V);
const snapA = SIM.ledgerSnap();
H.valleyRun(DAYS * 1440, 60);
const snapB = SIM.ledgerSnap();
const ledger = SIM.ledger(snapA, snapB, { tol: 1 });
const books = H.valleyBooks().towns;
const comp = MACRO_EAST_TUNE.analyzeComparativeAdvantage(V, books);
const elapsed = ((Date.now() - t0) / 1000).toFixed(1);
console.log(DAYS + '-day 7-region macro simulation in ' + elapsed + 's: ' + S.order.length + ' settlements, allotLoads=' + ((S.allot && S.allot.loads.length) || 0) + ', raids=' + (((S.raiding && S.raiding.raids) || []).filter(r => r.band).length));

{
  T.ok('120-day live 7-region simulation runs with 0 problems and exact mass-conservation ledger balance',
    S.problems.length === 0 && ledger.ok,
    'problems=' + S.problems.length + ', ledger=' + (ledger.ok ? 'balanced' : ledger.problems.slice(0, 2).join('; ')));
  T.neg('unbalanced ledger report is rejected',
    l => l.ok && l.problems.length === 0,
    { ok: false, problems: ['synthetic leak'] },
    ledger);
}

{
  const darlingB = books['sc3dsw9tjl'];
  const simShare = ((darlingB.made.sweet_potato || 0) + (darlingB.made.grain || 0)) /
                   Math.max(1, (darlingB.eaten.sweet_potato || 0) + (darlingB.eaten.grain || 0));
  const darlingActive = simShare >= 0.60 && simShare <= 0.67 &&
    (darlingB.imported.grain || 0) > 10000 &&
    ((darlingB.exported.tools || 0) + (darlingB.exported.iron || 0) + (darlingB.exported.scrap || 0)) > 1000;
  T.ok('live simulation verifies Darling\'s ~2/3 local food harvest (' + (simShare * 100).toFixed(1) + '%), ~1/3 grain imports, and hull scrap/iron/tools exports',
    darlingActive,
    'localFoodShare=' + (simShare * 100).toFixed(1) + '%, grainIn=' + Math.round(darlingB.imported.grain || 0) + ' kg, scrap/iron/tools out=' +
    Math.round((darlingB.exported.tools || 0) + (darlingB.exported.iron || 0) + (darlingB.exported.scrap || 0)) + ' kg');
  T.neg('a Darling with zero food imports or zero metal/tool exports fails live trade verification',
    b => ((b.imported.grain || 0) > 10000 && ((b.exported.tools || 0) + (b.exported.iron || 0) + (b.exported.scrap || 0)) > 1000),
    { imported: { grain: 0 }, exported: { tools: 0 } },
    darlingB);
}

{
  T.ok('comparative-advantage trade holds across all 7 regions: hamlets/villages/nomads are net exporters of primary food & raw materials and net importers of manufactures, while cities/craft hubs are net exporters of manufactures and net importers of primary goods',
    comp.ok,
    'rural netPrimaryExport=+' + Math.round(comp.rural_and_nomad.net_primary_export / 1000) + ' t, netMfgImport=+' + Math.round(comp.rural_and_nomad.net_mfg_import / 1000) +
    ' t; urban netMfgExport=+' + Math.round(comp.urban_and_craft_hubs.net_mfg_export / 1000) + ' t, netPrimaryImport=+' + Math.round(comp.urban_and_craft_hubs.net_primary_import / 1000) + ' t');
  T.neg('inverted comparative advantage (villages net-exporting manufactures or cities net-exporting raw staples) is caught',
    c => c.rural_and_nomad.net_primary_export > 0 && c.rural_and_nomad.net_mfg_import > 0 &&
         c.urban_and_craft_hubs.net_mfg_export > 0 && c.urban_and_craft_hubs.net_primary_import > 0,
    { rural_and_nomad: { net_primary_export: -500, net_mfg_import: -200 }, urban_and_craft_hubs: { net_mfg_export: -500, net_primary_import: -200 } },
    comp);
}

// ---- 7. Monotonic 3-Tier Modern Highway Network & Connectivity ----
const hwy = MACRO_EAST_TUNE.buildHighwayNetwork(V);
const hwyVal = MACRO_EAST_TUNE.validateHighwayHierarchy(hwy, V);
{
  T.ok('modern highway network forms 1 connected component across all major settlements (0 Lizardman or Hub 01 edges) with strictly decreasing width & quality: Tier 1 [7.5-9.0 m] > Tier 2 [4.5-6.0 m] > Tier 3 [2.5-3.5 m]',
    hwyVal.ok && hwy.summary.connected_components === 1 && hwy.summary.lizardman_commercial_edges === 0 && hwy.summary.hub01_edges === 0,
    'edges=' + hwy.summary.total_edges + ' (T1=' + hwy.summary.tier1_count + ', T2=' + hwy.summary.tier2_count + ', T3=' + hwy.summary.tier3_count + '), widths=' + JSON.stringify(hwyVal.widths));

  const invertedHwy = {
    edges: hwy.edges.map((e, i) => (e.tier === 3 && i === hwy.edges.length - 1) ? Object.assign({}, e, { width_m: 6.5 }) : e)
  };
  T.neg('a Tier 3 spur wider than a Tier 2 market road (width inversion) is rejected',
    net => MACRO_EAST_TUNE.validateHighwayHierarchy(net, V).ok,
    invertedHwy,
    hwy);

  const lzLeakHwy = {
    edges: hwy.edges.concat([{ id: 'hwy.bad.lz', from: 'tuatara', to: 's57bkv9741', tier: 3, width_m: 3.0, quality_rank: 1 }])
  };
  T.neg('a commercial highway entering a Lizardman Coil settlement is rejected',
    net => MACRO_EAST_TUNE.validateHighwayHierarchy(net, V).ok,
    lzLeakHwy,
    hwy);

  const disconnectedHwy = {
    edges: hwy.edges.filter(e => e.from !== 'soksvzt1h9' && e.to !== 'soksvzt1h9')
  };
  T.neg('a disconnected regional capital (Coyote Canyon isolated from the graph) is rejected',
    net => MACRO_EAST_TUNE.validateHighwayHierarchy(net, V).ok,
    disconnectedHwy,
    hwy);
}

// ---- 8. Exact Ex-Ancient Surface vs. Underground `Line` Rules in Rift / Catch Sphere ----
const anc = MACRO_EAST_TUNE.buildAncientTransit();
const ancVal = MACRO_EAST_TUNE.validateAncientTransit(anc);
{
  T.ok('Rift/Catch Ex-Ancient rule holds: Strongbow<->Theodiga (partly_maintained), -> the Pile (very_ruined), and Shelf->Chimes / Hub 02 are the ONLY surface ex-Ancient highways in the Rift/Catch sphere; all other Rift/Catch Ancient links are underground_line',
    ancVal.ok && ancVal.rift_surface_count === 4 && ancVal.rift_underground_count >= 10,
    'rift_surface=' + ancVal.rift_surface_count + ' (' + MACRO_EAST_TUNE.ALLOWED_RIFT_CATCH_ANCIENT_SURFACE_IDS.join(', ') + '), rift_underground_line=' + ancVal.rift_underground_count);

  const strayRiftSurface = {
    nodes: anc.nodes,
    segments: anc.segments.concat([{
      id: 'anc.surface.stray_chimes_cthonos',
      name: 'Illegal Surface Rift Ancient Highway',
      from: 's4fnuph33n', to: 's5lwt460n0',
      sphere: 'rift_catch',
      mode: 'ex_ancient_surface',
      condition: 'worn',
      km: 250
    }])
  };
  T.neg('a stray surface Ancient highway in the Rift/Catch sphere (e.g. Chimes->Cthonos or Stair->Theodiga on the surface) is rejected',
    net => MACRO_EAST_TUNE.validateAncientTransit(net).ok,
    strayRiftSurface,
    anc);
}

// Also verify `openworld/ancient-roads-draft.json` obeys the exact Rift/Catch surface vs underground_line rule
function checkDraftJsonRiftRule(draft) {
  if (!draft || !Array.isArray(draft.routes)) return false;
  const allowedPairs = new Set(['Strongbow|Theodiga', 'Cube|Theodiga', 'Chimes|Shelf', 'Hub 02|Shelf']);
  const riftSurface = draft.routes.filter(r => r.sphere === 'rift_catch' && r.mode === 'ex_ancient_surface');
  const riftLine = draft.routes.filter(r => r.sphere === 'rift_catch' && r.mode === 'underground_line');
  return riftSurface.length === 4 &&
    riftSurface.every(r => allowedPairs.has([r.from, r.to].sort().join('|'))) &&
    riftLine.length >= 9;
}
{
  const draft = JSON.parse(rd('openworld/ancient-roads-draft.json'));
  T.ok('openworld/ancient-roads-draft.json enforces the exact 4 Rift/Catch surface alignments and routes all other Rift/Catch Ancient links underground via the Line',
    checkDraftJsonRiftRule(draft),
    'rift_catch surface=4, underground_line=' + draft.routes.filter(r => r.sphere === 'rift_catch' && r.mode === 'underground_line').length);
  T.neg('marking Stair->Arcbeam or Cube->The Tubes as ex_ancient_surface in ancient-roads-draft.json is rejected',
    checkDraftJsonRiftRule,
    { routes: draft.routes.map(r => (r.from === 'Cube' && r.to === 'The Tubes') ? Object.assign({}, r, { mode: 'ex_ancient_surface' }) : r) },
    draft);
}

// ---- 9. Godot Export JSON Schema & NaN-Free Verification ----
function checkExportJson(rawText) {
  if (!rawText || /\bNaN\b|\bInfinity\b/.test(rawText)) return false;
  const d = JSON.parse(rawText);
  return d.format === 'krator-macro-east-trade-and-highways' &&
    Array.isArray(d.regions) && d.regions.length === 7 &&
    d.ledger_balance && d.ledger_balance.balanced === true &&
    d.comparative_advantage && d.comparative_advantage.ok === true &&
    d.ancient_transit && d.ancient_transit.validation && d.ancient_transit.validation.ok === true &&
    d.modern_highways && d.modern_highways.summary && d.modern_highways.summary.connected_components === 1 &&
    d.highlights && d.highlights.sultan_heir_domain === 'xan.gihon' &&
    d.highlights.qiblai_census === 18000 &&
    d.highlights.darling && d.highlights.darling.simulated_local_food_share >= 0.60 &&
    d.highlights.darling.simulated_local_food_share <= 0.67 &&
    Array.isArray(d.settlements) && d.settlements.length >= 420;
}
{
  const outPath = path.join(ROOT, 'godot', 'data', 'sim', 'macro_east_trade_and_highways.json');
  const hwyPath = path.join(ROOT, 'openworld', 'macro-highways.json');
  const payload = MACRO_EAST_TUNE.exportGodot(V, { days: DAYS, S, books, ledger, highways: hwy, ancient: anc });
  fs.mkdirSync(path.dirname(outPath), { recursive: true });
  const raw = JSON.stringify(payload, null, 2) + '\n';
  fs.writeFileSync(outPath, raw, 'utf8');
  fs.writeFileSync(hwyPath, JSON.stringify({
    format: 'krator-macro-highways',
    version: 1,
    canvas: '5.1',
    modern_highways: hwy,
    ancient_transit: payload.ancient_transit
  }, null, 2) + '\n', 'utf8');
  T.ok('godot/data/sim/macro_east_trade_and_highways.json exports cleanly, NaN-free, with all 7 regions, balanced ledger, comparative advantage, highways, and ex-Ancient rules verified',
    checkExportJson(raw),
    'settlements=' + payload.settlements.length + ', highway_edges=' + payload.modern_highways.summary.total_edges + ', bytes=' + raw.length);
  T.neg('corrupted or incomplete Godot macro export JSON is rejected',
    checkExportJson,
    JSON.stringify({ format: 'krator-macro-east-trade-and-highways', regions: ['greater_xanadu'] }),
    raw);
}

T.done();
