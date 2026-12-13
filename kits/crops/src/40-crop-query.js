/* ==================== the Crops kit: the queries (pure functions on the records, [G data]) ==================== */
/* Ask what a place can plausibly grow (CROPS.at, CROPS.forBiome), what a recipe or a store may call (CROPS.inBucket, CROPS.pick),
   or which colours and plaids a biome can make (CROPS.palette, CROPS.canPlaid). A fit is {how, zone}: 'wild' (native there),
   'rain' (rain-fed), 'irrigated', 'bed' (a dark works the settlement has), 'node' (a mineral dye whose node is in reach),
   'trade' (a homeOnly crop the settlement imports), or 'no'. Dense air steps a crop's rain-fed aridity floor one band drier
   (it halves transpiration: biomes/crater-drylands/NOTES.md). Picks draw from core/rand (KRAND), never Math.random. */
CROPS.HOW_RANK = {wild: 6, rain: 5, irrigated: 4, node: 3, bed: 2, trade: 1, no: 0};

CROPS.isBucket = function (c, bucket) { return c.bucket === bucket || c.also.indexOf(bucket) >= 0; };
CROPS.isGroup = function (c, group) {
  if (CROPS.BUCKETS[c.bucket].group === group) return true;
  for (let i = 0; i < c.also.length; i++) if (CROPS.BUCKETS[c.also[i]].group === group) return true;
  return false;
};
CROPS.index = function (v, list) {
  if (typeof v === 'number') return v;
  if (list === CROPS.ATM && CROPS.ATM_ALIASES && CROPS.ATM_ALIASES[v] != null) return CROPS.ATM_ALIASES[v];
  return list.indexOf(v);
};

/* how crop c does in one zone ({warmth:[lo,hi], arid:[lo,hi], wet, salt, heated}) under atm (an index) */
CROPS.fitZone = function (c, z, atm, biomeId, opts) {
  opts = opts || {};
  if (c.grown === 'underground') {
    if (opts.works && opts.works.indexOf(c.works) >= 0) return 'bed';
    return biomeId && c.home.indexOf(biomeId) >= 0 ? 'wild' : 'no';
  }
  if (biomeId && c.home.indexOf(biomeId) >= 0) return 'wild';
  if (c.node && opts.nodes && opts.nodes.indexOf(c.node) >= 0) return 'node';
  if (c.homeOnly) return opts.trade && opts.trade.indexOf(c.id) >= 0 ? 'trade' : 'no';
  if (atm < c.atm[0] || atm > c.atm[1]) return 'no';
  if (z.warmth[1] < c.warmth[0] || z.warmth[0] > c.warmth[1]) return 'no';
  if (c.needs === 'salt' && !z.salt) return 'no';
  if (c.needs === 'heated' && !z.heated) return 'no';
  if (c.water === 'aquatic' && !z.wet) return 'no';
  const lo = atm === 2 && c.arid[0] > 0 ? c.arid[0] - 1 : c.arid[0], hi = c.arid[1];
  if (z.arid[0] > hi) return 'no';                              /* too wet */
  const mid = (z.arid[0] + z.arid[1]) / 2;                      /* a zone counts at its middle: a desert edge in semiarid is not rain-fed */
  if (mid >= lo) return 'rain';
  return lo - mid <= c.reach ? 'irrigated' : 'no';
};

/* every crop that fits any zone of a biome: [{crop, how, zone}] with the best fit per crop; opts: works, nodes, trade */
CROPS.forBiome = function (biomeId, opts) {
  const B = CROPS.BIOMES[biomeId];
  if (!B) throw new Error('crops: no biome ' + biomeId);
  const out = [];
  CROPS.LIST.forEach(function (c) {
    let best = null;
    for (const zid in B.zones) {
      const z = B.zones[zid], how = CROPS.fitZone(c, z, z.atm == null ? B.atm : z.atm, biomeId, opts);
      if (!best || CROPS.HOW_RANK[how] > CROPS.HOW_RANK[best.how]) best = {crop: c, how: how, zone: zid};
    }
    if (best && best.how !== 'no') out.push(best);
  });
  return out;
};

/* a point on the axes: {warmth, atm, arid} as band names or indices, with optional wet, salt, heated */
CROPS.at = function (pt, opts) {
  const w = CROPS.index(pt.warmth, CROPS.WARMTH), a = CROPS.index(pt.arid, CROPS.ARID), m = CROPS.index(pt.atm, CROPS.ATM);
  const z = {warmth: [w, w], arid: [a, a], wet: !!pt.wet, salt: !!pt.salt, heated: !!pt.heated}, out = [];
  CROPS.LIST.forEach(function (c) { const how = CROPS.fitZone(c, z, m, null, opts); if (how !== 'no') out.push({crop: c, how: how, zone: null}); });
  return out;
};

/* the crops of a bucket (or a group when group:true) among a result of forBiome or at */
CROPS.inBucket = function (results, name, asGroup) {
  return results.filter(function (r) { return asGroup ? CROPS.isGroup(r.crop, name) : CROPS.isBucket(r.crop, name); });
};

/* an FNV-1a hash of a string, for core/rand's integer arguments */
CROPS.strHash = function (s) { let h = 2166136261; for (let i = 0; i < s.length; i++) { h ^= s.charCodeAt(i); h = Math.imul(h, 16777619); } return h >>> 0; };

/* One crop for a recipe or a store: results from forBiome/at, a bucket or group name, o {seed, salt, prefer: [ids], asGroup, rainOnly}.
   A preferred crop that fits wins, in the order given; otherwise a seeded draw among the fits that need no trade, else any. */
CROPS.pick = function (results, name, o) {
  o = o || {};
  if (typeof KRAND === 'undefined') throw new Error('crops: CROPS.pick needs core/rand (KRAND)');
  let cand = CROPS.inBucket(results, name, o.asGroup);
  if (o.rainOnly) cand = cand.filter(function (r) { return r.how === 'wild' || r.how === 'rain'; });
  if (!cand.length) return null;
  const pref = o.prefer || [];
  for (let i = 0; i < pref.length; i++) for (let j = 0; j < cand.length; j++) if (cand[j].crop.id === pref[i]) return cand[j];
  let own = cand.filter(function (r) { return r.how !== 'trade'; });
  if (!own.length) own = cand;
  own = own.slice().sort(function (a, b) { return a.crop.id < b.crop.id ? -1 : a.crop.id > b.crop.id ? 1 : 0; });
  const seed = o.seed == null ? 0 : o.seed, h = KRAND.hash(seed, CROPS.strHash(name), CROPS.strHash(o.salt == null ? '' : String(o.salt)));
  return own[h % own.length];
};

/* dye colours to the families a plaid counts */
CROPS.COLOUR_FAMILY = {'pale blue': 'blue', slate: 'blue', crimson: 'red', terracotta: 'red', 'red-brown': 'brown', gold: 'yellow', saffron: 'orange', ochre: 'yellow', rust: 'red'};

/* the colour families a biome has: its own dyes (wild or native there, a mineral dye whose node it can reach, a dye it trades for), and
   with opts.grow also what its climate would let it grow (rain-fed or irrigated). opts as forBiome (trade: ids, nodes: kinds). */
CROPS.palette = function (biomeId, opts) {
  opts = opts || {};
  const fam = {}, srcs = {}, own = {wild: 1, node: 1, trade: 1, bed: 1};
  CROPS.inBucket(CROPS.forBiome(biomeId, opts), 'dye').forEach(function (r) {
    if (!r.crop.colour || (!opts.grow && !own[r.how])) return;
    const f = CROPS.COLOUR_FAMILY[r.crop.colour] || r.crop.colour;
    fam[f] = true; (srcs[f] = srcs[f] || []).push(r.crop.id + ':' + r.how);
  });
  return {colours: Object.keys(fam).sort(), sources: srcs};
};

/* a plaid: three colour families or more, and cloth (a spinning crop that fits, or wool, which is animal and not tracked here) */
CROPS.canPlaid = function (biomeId, opts) {
  opts = opts || {};
  const p = CROPS.palette(biomeId, opts);
  const cloth = opts.wool !== false || CROPS.inBucket(CROPS.forBiome(biomeId, opts), 'spinning').length > 0;
  return cloth && p.colours.length >= 3;
};

/* ==================== economic roles, trade-good IDs, physical cargo props & workshop chains ([G data]) ==================== */
/* Maps every CROPS bucket (and specialty crop override) onto KratorItemCatalog trade-good IDs, res://data/props/trade/<prop>.glb,
   and workshop production chains so settlement & open-world economies bind plant products directly to physical cargo. */
CROPS.BUCKET_ECONOMY = {
  grain:          {role: 'staple-food',       goods: ['food', 'flour'],      prop: 'rice_sack',                              chains: ['mill_granary_bakery', 'brewery_fermentation']},
  pulse:          {role: 'staple-food',       goods: ['food'],               prop: 'rice_sack',                              chains: ['mill_granary_bakery']},
  tuber:          {role: 'staple-food',       goods: ['food', 'snowpotato'], prop: 'snowpotato_basket',                      chains: ['mill_granary_bakery', 'spirit_distillery']},
  'starch-fruit': {role: 'staple-food',       goods: ['food', 'fruit'],      prop: 'orchard_citrus_fruit_crate',             chains: ['orchard_drying']},
  nut:            {role: 'fruit-nut',         goods: ['food', 'cookingoil'], prop: 'cookingoil_jar_crate',                   chains: ['orchard_drying', 'oil_press']},
  oil:            {role: 'oil-crop',          goods: ['cookingoil'],         prop: 'cookingoil_jar_crate',                   chains: ['oil_press']},
  alga:           {role: 'staple-food',       goods: ['food', 'potash'],     prop: 'farside_kelp_potash_coral_lime_barrel',  chains: ['mill_granary_bakery', 'kelp_glass_optics']},
  vegetable:      {role: 'staple-food',       goods: ['food'],               prop: 'snowpotato_basket',                      chains: ['mill_granary_bakery']},
  greens:         {role: 'staple-food',       goods: ['food'],               prop: 'snowpotato_basket',                      chains: ['mill_granary_bakery']},
  mushroom:       {role: 'staple-food',       goods: ['fungal'],             prop: 'zeijani_alecap_fungal_crock_rack',       chains: ['fungal_cellar']},
  fruit:          {role: 'fruit-nut',         goods: ['fruit'],              prop: 'orchard_citrus_fruit_crate',             chains: ['orchard_drying', 'brewery_fermentation']},
  berry:          {role: 'fruit-nut',         goods: ['fruit', 'dried-fruit'], prop: 'date_dragonblood_fardel',              chains: ['orchard_drying', 'brewery_fermentation']},
  'dried-fruit':  {role: 'fruit-nut',         goods: ['dried-fruit'],        prop: 'date_dragonblood_fardel',                chains: ['orchard_drying']},
  spice:          {role: 'narcotic-incense',  goods: ['spice-tropical'],     prop: 'throne_clove_cacao_fardel',              chains: ['orchard_drying']},
  herb:           {role: 'medicine-physic',   goods: ['reagent', 'medicine'], prop: 'korona_reagent_herb_bale',              chains: ['apothecary_medicine', 'tea_curing']},
  sweetener:      {role: 'sugar-nectar',      goods: ['sugar'],              prop: 'cane_sugarloaf_manna_crate',             chains: ['sugar_boiling', 'spirit_distillery']},
  beverage:       {role: 'beverage-brew',     goods: ['tea', 'wine'],        prop: 'tea_chest',                              chains: ['tea_curing', 'brewery_fermentation']},
  spinning:       {role: 'cloth-spinning',    goods: ['cloth'],              prop: 'kalamkari_cloth_bolt',                   chains: ['loom_spinning_cloth']},
  cordage:        {role: 'fiber-cordage',     goods: ['cordage'],            prop: 'spinner_cord_cable_reel',                chains: ['ropewalk_cordage']},
  weaving:        {role: 'weaving-thatch',    goods: ['thatch', 'cordage'],  prop: 'frostoat_sheaf',                         chains: ['basketry_thatch']},
  sheet:          {role: 'paper-pulp',        goods: ['paper'],              prop: 'palm_paper_ream',                        chains: ['papermill_scriptoria']},
  thatch:         {role: 'weaving-thatch',    goods: ['thatch'],             prop: 'frostoat_sheaf',                         chains: ['basketry_thatch']},
  dye:            {role: 'dye-pigment',       goods: ['dye-temperate'],      prop: 'blitrit_purple_dye_vat_cask',            chains: ['dyeworks_plaid']},
  reagent:        {role: 'alchemical-reagent', goods: ['reagent'],           prop: 'korona_reagent_herb_bale',               chains: ['alchemical_reagents']},
  fuel:           {role: 'fuel-charcoal',     goods: ['charcoal', 'fuelwood'], prop: 'charcoal_bundle',                      chains: ['kiln_charcoal_fuel']},
  medicine:       {role: 'medicine-physic',   goods: ['medicine'],           prop: 'apothecary_antiscurvy_chest',            chains: ['apothecary_medicine']}
};

CROPS.CROP_ECONOMY = {
  cotton:             {goods: ['cotton', 'cloth'],         prop: 'cotton_bale',                              chains: ['loom_spinning_cloth']},
  mulberry:           {goods: ['silk', 'mulberry-paper'],  prop: 'spider_silk_hawser_reel',                  chains: ['loom_spinning_cloth', 'papermill_scriptoria']},
  'mulberry-paper':   {goods: ['mulberry-paper', 'paper'], prop: 'eternian_mulberry_paper_ream_bale',        chains: ['papermill_scriptoria']},
  'lotus-silk':       {goods: ['lotus-silk', 'silk'],      prop: 'spider_silk_hawser_reel',                  chains: ['loom_spinning_cloth']},
  qiviut:             {goods: ['qiviut'],                  prop: 'qiviut_fleece_bale',                       chains: ['loom_spinning_cloth']},
  frostoat:           {goods: ['frostoat', 'whiskey'],     prop: 'frostoat_sheaf',                           chains: ['mill_granary_bakery', 'spirit_distillery']},
  saltrice:           {goods: ['saltrice', 'sake'],        prop: 'saltrice_reed_sack',                       chains: ['mill_granary_bakery', 'brewery_fermentation']},
  'maar-yam':         {goods: ['maar-yam', 'food'],        prop: 'snowpotato_basket',                        chains: ['mill_granary_bakery']},
  snowpotato:         {goods: ['snowpotato', 'arrack'],    prop: 'snowpotato_basket',                        chains: ['mill_granary_bakery', 'spirit_distillery']},
  tea:                {goods: ['tea'],                     prop: 'tea_chest',                                chains: ['tea_curing']},
  coffee:             {goods: ['coffee'],                  prop: 'roasted_coffee_burlap_sack',               chains: ['tea_curing']},
  cacao:              {goods: ['cacao'],                   prop: 'throne_clove_cacao_fardel',                chains: ['orchard_drying']},
  'wine-grape':       {goods: ['wine', 'champagne'],       prop: 'mepe_qvevri_wax_amphora',                  chains: ['brewery_fermentation']},
  sugarcane:          {goods: ['sugar', 'rum'],            prop: 'cane_sugarloaf_manna_crate',               chains: ['sugar_boiling', 'spirit_distillery']},
  'vale-lacquer':     {goods: ['lacquersap', 'lacquer', 'lacquerware'], prop: 'lacquer_sap_tapping_cask',   chains: ['lacquerware_craft']},
  'lacquer-tree':     {goods: ['lacquersap', 'lacquer', 'lacquerware'], prop: 'lacquer_sap_tapping_cask',   chains: ['lacquerware_craft']},
  'abyss-lac':        {goods: ['abyss-lac'],               prop: 'east_abyss_lac_amber_crate',               chains: ['lacquerware_craft', 'dyeworks_plaid']},
  'kelp-ash':         {goods: ['potash', 'glass', 'lenses'], prop: 'farside_kelp_potash_coral_lime_barrel', chains: ['kelp_glass_optics']},
  'coral-lime':       {goods: ['coral-lime', 'potash'],    prop: 'farside_kelp_potash_coral_lime_barrel',    chains: ['kelp_glass_optics']},
  'pycnandra-sap':    {goods: ['nickel', 'paktong'],       prop: 'pycnandra_nickel_bioash_cask',             chains: ['phytomining_paktong']},
  'hearth-wax':       {goods: ['machine-wax', 'hearth-wax'], prop: 'machine_wax_ingot_crate',                chains: ['alchemical_reagents', 'kiln_charcoal_fuel']},
  'stone-honey':      {goods: ['honey', 'tower-honey'],    prop: 'stone_honey_jar_crate',                    chains: ['apiary_mead', 'apothecary_medicine']},
  wormwick:           {goods: ['wormwick', 'medicine'],    prop: 'wormwick_fungus_lacquer_caddy',            chains: ['apothecary_medicine']},
  alecap:             {goods: ['fungal', 'alecap-mushroom'], prop: 'zeijani_alecap_fungal_crock_rack',       chains: ['fungal_cellar', 'brewery_fermentation']},
  'hive-comb':        {goods: ['fungal', 'comb-cake'],     prop: 'zeijani_alecap_fungal_crock_rack',         chains: ['fungal_cellar', 'apothecary_medicine']},
  'birch-tar':        {goods: ['birch-tar', 'pitch-tar'],  prop: 'birch_tar_cask',                           chains: ['birch_tar_distillery', 'caulking_pitch_tar']},
  bloodwood:          {goods: ['bloodwood', 'dye-tropical'], prop: 'bay_murex_royal_dye_amphora',            chains: ['dyeworks_plaid']},
  'dragons-blood':    {goods: ['dragons-blood', 'dried-fruit'], prop: 'date_dragonblood_fardel',             chains: ['dyeworks_plaid', 'apothecary_medicine']},
  'bay-purple':       {goods: ['dye-tropical', 'murex-purple'], prop: 'bay_murex_royal_dye_amphora',         chains: ['dyeworks_plaid']},
  'slickrock-orchil': {goods: ['orchil', 'spice-highland'], prop: 'saffron_lichen_dye_bale',                 chains: ['dyeworks_plaid']},
  'bandlichen-orchil': {goods: ['orchil', 'spice-highland'], prop: 'saffron_lichen_dye_bale',                chains: ['dyeworks_plaid']},
  'cave-madder':      {goods: ['madder', 'dye-temperate'], prop: 'saffron_lichen_dye_bale',                  chains: ['dyeworks_plaid']},
  woad:               {goods: ['woad', 'dye-temperate'],   prop: 'blitrit_purple_dye_vat_cask',              chains: ['dyeworks_plaid']},
  indigo:             {goods: ['indigo', 'dye-tropical'],  prop: 'blitrit_purple_dye_vat_cask',              chains: ['dyeworks_plaid']},
  'larch-bark':       {goods: ['tanbark', 'leather'],      prop: 'korona_reagent_herb_bale',                 chains: ['tannery_leather', 'dyeworks_plaid']},
  'shelfoak-tannin':  {goods: ['tanbark', 'leather'],      prop: 'korona_reagent_herb_bale',                 chains: ['tannery_leather', 'dyeworks_plaid']},
  'flametip-tanbark': {goods: ['tanbark', 'leather'],      prop: 'korona_reagent_herb_bale',                 chains: ['tannery_leather', 'dyeworks_plaid']},
  'ironbark-tannin':  {goods: ['tanbark', 'leather'],      prop: 'korona_reagent_herb_bale',                 chains: ['tannery_leather', 'dyeworks_plaid']},
  'sky-poppy':        {goods: ['opium', 'reagent'],        prop: 'xanadu_skypoppy_opium_chest',              chains: ['apothecary_medicine', 'dyeworks_plaid']},
  wallhemp:           {goods: ['cordage', 'cookingoil', 'hashish'], prop: 'spinner_cord_cable_reel',         chains: ['ropewalk_cordage', 'oil_press']},
  'rock-bottle':      {goods: ['canyon-poison', 'reagent'], prop: 'canyon_poison_and_plum_gourds',           chains: ['alchemical_reagents']},
  'ember-plum':       {goods: ['ember-plum', 'medicine'],  prop: 'canyon_poison_and_plum_gourds',            chains: ['apothecary_medicine', 'orchard_drying']},
  goldroot:           {goods: ['goldroot', 'medicine'],    prop: 'goldroot_bundle',                          chains: ['apothecary_medicine']},
  'lung-salt':        {goods: ['lung-salt'],               prop: 'goldroot_bundle',                          chains: ['apothecary_medicine']},
  'gallows-cord':     {goods: ['gallows-cord', 'cordage'], prop: 'spinner_cord_cable_reel',                  chains: ['ropewalk_cordage']},
  'sundew-mucilage':  {goods: ['sundew-mucilage', 'reagent'], prop: 'theodiga_reagent_case',                 chains: ['alchemical_reagents', 'apothecary_medicine']},
  'smudge-myrtle':    {goods: ['smudge-myrtle', 'reagent'], prop: 'korona_reagent_herb_bale',                chains: ['apothecary_medicine']}
};

CROPS.economyOf = function (cropOrId) {
  const c = typeof cropOrId === 'string' ? CROPS.BY_ID[cropOrId] : cropOrId;
  if (!c) return null;
  const base = CROPS.BUCKET_ECONOMY[c.bucket] || CROPS.BUCKET_ECONOMY.reagent;
  const ov = CROPS.CROP_ECONOMY[c.id] || null;
  const roles = [base.role];
  const goods = (ov ? ov.goods : base.goods).slice();
  const chains = (ov ? ov.chains : base.chains).slice();
  for (let i = 0; i < c.also.length; i++) {
    const ab = CROPS.BUCKET_ECONOMY[c.also[i]];
    if (!ab) continue;
    if (roles.indexOf(ab.role) < 0) roles.push(ab.role);
    for (let j = 0; j < ab.goods.length; j++) if (goods.indexOf(ab.goods[j]) < 0) goods.push(ab.goods[j]);
    for (let k = 0; k < ab.chains.length; k++) if (chains.indexOf(ab.chains[k]) < 0) chains.push(ab.chains[k]);
  }
  return {id: c.id, roles: roles, goods: goods, prop: ov ? ov.prop : base.prop, chains: chains};
};
