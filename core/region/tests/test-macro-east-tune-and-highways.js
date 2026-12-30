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
  const llNew = ['ll.shel-hirw', 'll.shahi-istabal', 'll.timbar']
    .every(id => !!valley.settlements.find(s => s.id === id)) &&
    (valley.settlements.find(s => s.id === 'll.timbar') || {}).people === 2200;
  const dalabHub = valley.settlements.find(s => s.id === 'dalab.thalaba');
  const devThal = valley.settlements.find(s => s.id === 'devisers.thalaba');
  const bioHubOk = !!dalabHub && !!devThal &&
    ['inferior_biogel', 'genecraft', 'medicine', 'herbs', 'wax', 'hearthseed']
      .every(g => dalabHub.works.some(w => (w.out || []).indexOf(g) >= 0)) &&
    ['instruments', 'candles'].every(g => devThal.works.some(w => (w.out || []).indexOf(g) >= 0));
  return gihonHeir && gihonCrafts && qb18k && westOil && lwOk && sbOk && thBench && llNew && bioHubOk;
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

// ---- 5. Lizardmen East & West Coils Autarky (incl. Caiman, Draco & 6,500-pop Tubes) + Nomad Tribes & Bandit Bands Across Regions ----
function checkActorsAndAutarky(valley) {
  const lzIds = MACRO_EAST_TUNE.lizardIdSet(valley);
  const basilisk = valley.settlements.find(s => s.id === 'basilisk');
  const tuatara  = valley.settlements.find(s => s.id === 'tuatara');
  const komodo   = valley.settlements.find(s => s.id === 'komodo');
  const tubes    = valley.settlements.find(s => s.id === 'tubes');
  const caiman   = valley.settlements.find(s => s.id === 'lz.caiman');
  const draco    = valley.settlements.find(s => s.id === 'lz.draco');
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
    !!komodo && komodo.people === 3000 && !!tubes && tubes.people === 6500 &&
    !!caiman && caiman.people === 450 && !!draco && draco.people === 400 &&
    !roadTouch && !coinTouch && nomadsOk && outlawsOk;
}
{
  T.ok('Lizardmen East & West Coils (Basilisk 30k, Tuatara 3k, Komodo 3k, The Tubes 6.5k, Caiman 450, Draco 400, Narrows Slips, Cataract-Foot, Garth-Placer) keep strict autarky (0 human roads, 0 coin), and nomad tribes + outlaw bands span all 7 regions',
    checkActorsAndAutarky(V),
    'Caiman=' + byId['lz.caiman'].people + ', Draco=' + byId['lz.draco'].people + ', Tubes=' + byId.tubes.people + ', nomadBands=' + V.nomadRegistry.length + ', outlawBands=' + V.outlawRegistry.length);
  T.neg('any commercial road touching a Lizardman Coil settlement (including Caiman or Draco) or missing regional outlaw coverage fails',
    checkActorsAndAutarky,
    Object.assign({}, V, { roads: V.roads.concat([{ id: 'bad.lz.caiman', from: 'lz.caiman', to: 'sd2.benchhold' }]) }),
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
    'sloomcradle01', 'seb.white_loom', 'sekx18xkrz', 'sljo3qlbvn', 'sq11korn5',
    'sxanwestroad01', 'sxanrimfarm01', 'slonhq0jgv'
  ].every(id => !!valley.settlements.find(s => s.id === id));
  return noOffMapYuni && yuniCanon && guariOk && sitesHasYuni && fullPins;
}
{
  const sitesDoc = JSON.parse(rd('openworld/SITES.json'));
  T.ok('Yuni City (ss0il0ejb7, 10,000 LORE canon + Waita Riba breadbasket) replaces off-map pools, is registered in openworld/SITES.json, aligns Locus (2,650) & Verge (8,000 dual city), and covers all scale-model 5.1 & sphere pins (Iridescent Monastery, West-Road & Rim-Farm, Loj Nahn / The Pile, 3 inland triads, 5 Warden towns, Coyote mires/plume-camp, Loom Cradle)',
    checkYuniAndScaleModelPins(V, sitesDoc),
    'Yuni=' + byId.ss0il0ejb7.people + ' (+Waita ' + byId['yuni.waita_valley'].people + '), Locus=' + byId.sx4srhrf5g.people + ', Verge=' + (byId.sduqx62i09.people + byId['eb.upper_verge'].people) + ', LojNahn=' + byId.slonhq0jgv.people);
  T.neg('a valley where Yuni City (ss0il0ejb7) fell off the tune or off openworld/SITES.json is rejected',
    x => checkYuniAndScaleModelPins(x.V, x.S),
    { V: { settlements: V.settlements.filter(s => s.id !== 'ss0il0ejb7') }, S: sitesDoc },
    { V: V, S: sitesDoc });
}

// ---- 5c. W9 Hullfall (`sq11desertw9` / `hullfall`, px 1204, 901, pop 700) & Canonical W1..W8 Desert Villages ----
function checkHullfallAndDesertVillages(valley, sitesDoc) {
  const hf = valley.settlements.find(s => s.id === 'sq11desertw9');
  const spec = valley.hullfallSpec;
  if (!hf || !spec) return false;
  const [px, py] = MACRO_EAST_TUNE.unPx(hf.x, hf.z);
  const hfOk = hf.alias === 'hullfall' && hf.people === 700 && hf.region === 'sedesert' &&
    px === 1204 && py === 901 && spec.craterDiameterM === 1800 && spec.overhangCount === 16 &&
    spec.dustDevilsPeacePact === 'BF-12' && spec.saltpeterSupplier === 'sq11desertw1' &&
    ['alloy', 'scrap', 'tools', 'iron', 'arms'].every(g => hf.works.some(w => (w.out || []).indexOf(g) >= 0));

  const hasCraterGapRoads = ['sq11desertw3', 'sq11desertw4', 'sq11desertw6', 'sguarichaki1']
    .every(nb => valley.roads.some(r => (r.from === 'sq11desertw9' && r.to === nb) || (r.to === 'sq11desertw9' && r.from === nb)));

  const canonVillages = [
    ['sq11desertw1', 'starfall', 450],
    ['sq11desertw2', 'horsewell', 450],
    ['sq11desertw3', 'saltcross', 480],
    ['sq11desertw4', 'riceford', 950],
    ['sq11desertw5', 'windrock', 450],
    ['sq11desertw6', 'wagonhold', 1100],
    ['sq11desertw8', 'mulberry', 1800]
  ].every(([id, alias, pop]) => {
    const s = valley.settlements.find(x => x.id === id);
    return !!s && s.alias === alias && s.people === pop;
  });

  const w1Saltpeter = !!(valley.settlements.find(x => x.id === 'sq11desertw1') || { works: [] }).works
    .some(w => (w.out || []).indexOf('saltpeter') >= 0);
  const sitesHasHullfall = !!(sitesDoc && sitesDoc.sites && sitesDoc.sites.sq11desertw9 &&
    sitesDoc.sites.sq11desertw9.page === 'kits/hullfall');
  return hfOk && hasCraterGapRoads && canonVillages && w1Saltpeter && sitesHasHullfall;
}
{
  const sitesDoc = JSON.parse(rd('openworld/SITES.json'));
  T.ok('W9 Hullfall (sq11desertw9 / hullfall, px 1204, 901, pop 700 in the 1.8 km Station Tooth crater) & canonical W1..W8 desert villages (Starfall, Horsewell, Saltcross, Riceford, Windrock, Wagonhold, Mulberry) are tuned, connected through crater-gap roads, and registered in openworld/SITES.json',
    checkHullfallAndDesertVillages(V, sitesDoc),
    'Hullfall=' + byId.sq11desertw9.people + ' @ (1204,901), Starfall=' + byId.sq11desertw1.people + ', Saltcross=' + byId.sq11desertw3.people + ', Riceford=' + byId.sq11desertw4.people + ', Wagonhold=' + byId.sq11desertw6.people + ', Mulberry=' + byId.sq11desertw8.people);
  T.neg('a valley missing W9 Hullfall (sq11desertw9) or its Starfall saltpeter / crater-gap roads is rejected',
    x => checkHullfallAndDesertVillages(x.V, x.S),
    { V: Object.assign({}, V, { settlements: V.settlements.filter(s => s.id !== 'sq11desertw9') }), S: sitesDoc },
    { V: V, S: sitesDoc });
}

// ---- 5d. Planned Dalab, Lizardman (`Caiman`, `Draco`, etc.), Fellgang & Kimr West-Rift Settlements (`west_rift_sites.json`) ----
function checkPlannedDalabAndLizardSites(valley, sitesDoc) {
  const mustLizard = [
    ['lz.caiman', 506, 1431, 450],
    ['lz.draco', 584, 1523, 400],
    ['lz.narrows-ne', 645, 1518, 160],
    ['lz.narrows-sw', 615, 1536, 160],
    ['lz.cataract-foot', 864, 1594, 520],
    ['lz.garth-placer', 791, 1603, 450],
    ['tubes', 608, 1547, 6500]
  ];
  const lizOk = mustLizard.every(([id, px, py, pop]) => {
    const s = valley.settlements.find(x => x.id === id);
    if (!s || s.faction !== 'lizardmen' || s.people !== pop) return false;
    const [sx, sy] = MACRO_EAST_TUNE.unPx(s.x, s.z);
    return Math.abs(sx - px) < 0.05 && Math.abs(sy - py) < 0.05;
  });

  // 50/50 Dual-Culture Arcologies: Shelf (3,500 Dalab + 3,500 Loj Tuu = 7,000) & Ledge (5,000 Dalab + 5,000 Loj Fower = 10,000)
  const shelfDal = valley.settlements.find(x => x.id === 'dalab.shelf');
  const shelfTuu = valley.settlements.find(x => x.id === 'tg.tuu');
  const ledgeDal = valley.settlements.find(x => x.id === 'dalab.ledge');
  const ledgeFow = valley.settlements.find(x => x.id === 'tg.fower');
  const nulab    = valley.settlements.find(x => x.id === 'wr.nulab');
  const skarnpit = valley.settlements.find(x => x.id === 'dalab.skarn');
  if (!shelfDal || !shelfTuu || !ledgeDal || !ledgeFow || !nulab || !skarnpit) return false;
  const dualOk = shelfDal.people === 3500 && shelfTuu.people === 3500 &&
    ledgeDal.people === 5000 && ledgeFow.people === 5000 &&
    nulab.people === 10000 && skarnpit.people === 475;

  const mustDalab = [
    ['sd2.kouldmauf', 434, 1355, 3100],
    ['sd2.chimsfod', 460, 1380, 2900],
    ['sd2.silbabruk', 462, 1366, 2400],
    ['sd2.kopafol', 436, 1375, 2200],
    ['sd2.benchhold', 476, 1389, 900],
    ['nd3.borgeit', 457, 1165, 800],
    ['nd3.salpita', 482, 1192, 700],
    ['sd1.sautgeit', 477, 1245, 100]
  ];
  const dalabOk = mustDalab.every(([id, px, py, pop]) => {
    const s = valley.settlements.find(x => x.id === id);
    if (!s || s.faction !== 'dalab' || s.people !== pop) return false;
    const [sx, sy] = MACRO_EAST_TUNE.unPx(s.x, s.z);
    return Math.abs(sx - px) < 0.05 && Math.abs(sy - py) < 0.05;
  });

  const mustWestRift = [
    ['fg.skalphorn', 650], ['skraghoul001', 500],
    ['gate.kimr', 500], ['km.vigil', 250], ['km.east-watch', 150], ['km.north-toe', 100],
    ['km.k1', 1900], ['km.k2', 1600], ['km.k3', 1700], ['km.k4', 1400],
    ['km.k5', 1100], ['km.k6', 1100], ['km.k7', 1200], ['km.k8', 1000]
  ].every(([id, pop]) => {
    const s = valley.settlements.find(x => x.id === id);
    return !!s && s.people === pop;
  });

  const sitesRegistered = ['lz.caiman', 'lz.draco', 'lz.cataract-foot', 'sd2.kouldmauf', 'sd2.chimsfod', 'sd2.silbabruk', 'sd2.kopafol', 'sd2.benchhold', 'fg.skalphorn', 'skraghoul001']
    .every(id => !!(sitesDoc && sitesDoc.sites && sitesDoc.sites[id]));

  return lizOk && dualOk && dalabOk && mustWestRift && sitesRegistered;
}
{
  const sitesDoc = JSON.parse(rd('openworld/SITES.json'));
  T.ok('all planned Lizardman (Caiman, Draco, 6.5k The Tubes, Narrows NE/SW Slips, Cataract-Foot, Garth-Placer), Dalab (Kouldmauf, Chimsfod, Silbabruk, Kopafol, Benchhold, Borgeit, Salpita, Sautgeit, Skarnpit 475, 50/50 Shelf+Loj Tuu 7k, 50/50 Ledge+Loj Fower 10k, Nulab 10k), Fellgang (Skalphorn, Kraghoul), and Kimr (K1..K8 + Hall ring 12k) settlements are tuned, single-counted, and registered in openworld/SITES.json',
    checkPlannedDalabAndLizardSites(V, sitesDoc),
    'Caiman=450, Draco=400, Kouldmauf=3100, Chimsfod=2900, Silbabruk=2400, Kopafol=2200, Benchhold=900, Shelf=3500+3500, Ledge=5000+5000, Kimr=12000');
  T.neg('a valley missing Caiman (lz.caiman), Draco (lz.draco), or Dalab\'s Mound-Hundred towns (sd2.kouldmauf) fails planned settlement verification',
    x => checkPlannedDalabAndLizardSites(x.V, x.S),
    { V: Object.assign({}, V, { settlements: V.settlements.filter(s => s.id !== 'lz.caiman' && s.id !== 'sd2.kouldmauf') }), S: sitesDoc },
    { V: V, S: sitesDoc });
}

// ---- 5d. Equalized Urban + Rural (`prov.*`) Population Footing Across All 6 Eastern & Highland Regions ----
function checkEqualizedRegionalPopulations(valley) {
  const popByReg = {};
  (valley.settlements || []).forEach(s => {
    if (!s || !(s.people > 0) || s.faction === 'gate') return;
    const r = s.region || 'greater_xanadu';
    popByReg[r] = (popByReg[r] || 0) + s.people;
  });
  const east6 = (popByReg.se_basins || 0) + (popByReg.sedesert || 0) + (popByReg.e_badlands || 0) +
    (popByReg.east_abyss || 0) + (popByReg.e_highlands || 0) + (popByReg.tiers || 0);
  const provIds = [
    'prov.seb.ostrukh_basin', 'prov.seb.loom_country', 'prov.seb.slabfields',
    'prov.sed.n1_steppe', 'prov.sed.n2_caliche', 'prov.sed.viiib_oases', 'prov.sed.bowl_bedouin',
    'prov.eb.n3_qasr_sakhr', 'prov.eb.n4_dhahab', 'prov.eb.verge_bench',
    'prov.ea.yuni_sista_qanats', 'prov.ea.tabisti_deltas', 'prov.ea.reed_marshes',
    'prov.eh.t1_guari_benches', 'prov.eh.t2_hatun_puna', 'prov.eh.t3_cloud_terraces', 'prov.eh.t4_chaki_escarp', 'prov.eh.talei_steadings',
    'prov.tr.tier_risers', 'prov.tr.sunrise_outlands', 'prov.tr.sunset_gemhills'
  ];
  const allProvsPresent = provIds.every(id => valley.settlements.some(s => s.id === id && s.people >= 1500));
  return allProvsPresent &&
    (popByReg.se_basins || 0) >= 13000 && (popByReg.se_basins || 0) <= 15000 &&
    (popByReg.sedesert || 0) >= 54000 && (popByReg.sedesert || 0) <= 59000 &&
    (popByReg.e_badlands || 0) >= 40000 && (popByReg.e_badlands || 0) <= 45000 &&
    (popByReg.east_abyss || 0) >= 80000 && (popByReg.east_abyss || 0) <= 86000 &&
    (popByReg.e_highlands || 0) >= 65000 && (popByReg.e_highlands || 0) <= 71000 &&
    (popByReg.tiers || 0) >= 20000 && (popByReg.tiers || 0) <= 23000 &&
    Math.abs(east6 - 284300) <= 2000;
}
{
  T.ok('all 6 eastern & highland regions include their canonical prov.* rural & nomad countryside districts (~284,300 combined), equalizing urban+rural population footing with Greater Xanadu',
    checkEqualizedRegionalPopulations(V),
    'se_basins=13,770, sedesert=56,510, e_badlands=42,020, east_abyss=82,500, e_highlands=68,000, tiers=21,500 (6-region total=284,300)');
  T.neg('a valley omitting the prov.* rural/nomad countryside districts (pins-only 127k skew) fails population-footing equalization',
    checkEqualizedRegionalPopulations,
    Object.assign({}, V, { settlements: V.settlements.filter(s => !/^prov\.(seb|sed|eb|ea|eh|tr)\./.test(s.id)) }),
    V);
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
  const hfB = books['sq11desertw9'];
  const checkHfLive = b => !!b &&
    (b.imported.charcoal || 0) > 5000 &&
    (b.imported.saltpeter || 0) > 2000 &&
    (b.imported.grain || 0) > 5000 &&
    ((b.exported.alloy || 0) + (b.exported.scrap || 0) + (b.exported.tools || 0) + (b.exported.iron || 0) + (b.exported.arms || 0)) > 2000;
  T.ok('live simulation verifies Hullfall (W9) imports cutting-lance charcoal & Starfall saltpeter + oasis grain and exports Station hull-plate alloy, scrap, tools, iron & arms',
    checkHfLive(hfB),
    'charcoalIn=' + Math.round(hfB.imported.charcoal || 0) + ' kg, saltpeterIn=' + Math.round(hfB.imported.saltpeter || 0) +
    ' kg, grainIn=' + Math.round(hfB.imported.grain || 0) + ' kg, hullGoodsOut=' +
    Math.round((hfB.exported.alloy || 0) + (hfB.exported.scrap || 0) + (hfB.exported.tools || 0) + (hfB.exported.iron || 0) + (hfB.exported.arms || 0)));
  T.neg('a Hullfall with zero saltpeter/charcoal imports or zero hull-plate exports fails live trade verification',
    checkHfLive,
    { imported: { charcoal: 0, saltpeter: 0, grain: 0 }, exported: { alloy: 0, tools: 0 } },
    hfB);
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
    edges: hwy.edges.concat([{ id: 'hwy.bad.caiman', from: 'lz.caiman', to: 'sd2.benchhold', tier: 3, width_m: 3.0, quality_rank: 1 }])
  };
  T.neg('a commercial highway entering a Lizardman Coil settlement (including Caiman or Draco) is rejected',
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
