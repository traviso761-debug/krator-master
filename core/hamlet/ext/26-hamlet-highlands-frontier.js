/* ==================== core/hamlet ext 26: the highlander frontier row (plain data, [G data]; opt-in) ==================== */
/* The highlander settlers of the north basin (the west basin's south shore, the scablands' coulees, the uplands): Republic
   colonists, Free Clan veterans and Broken-Kin outlaws (kits/highlands/PLAN-FRONTIER.md, HF4; the owner, 2026-12-09). Keys are
   the frontier ASSETs of the Highlands kit (kits/highlands/extra/88r: hl_fr_poor, hl_fr_middle, hl_fr_rich, hl_fr_civic); their
   w and d are HLFR_MOD's lots (88p WEALTH[...].lot) and the civic def's, their h the ASSET's. The biome pages do not carry the
   kit, so every key is a declared box (`pending`) and the host draws a stand-in; a page that reads the kit answers dims(key).

   KHAMLET.highlandsFrontier(village, spec) -> the village, each house and civic record given `frontier`: the options that draw
   the same house on every build of every page, whatever else the page holds (the owner: "a lot draws the same house build
   after build"):
     a house:  {wealth, seed, occupant, ground, wet, lean}   -> HLFR_MOD.house(frontier) (88p), its key HLFR_MOD.keyOf(H)
     a civic:  {kind, seed}                                    -> HLFRCIVIC.civic(kind, seed) (88s)
   The seed is KRAND.hash of the world and the record's id (the village's id and the record's place in its plan), never of how
   many draws came before it; who lives there follows the village's focus (spec.frontier may pin ground, wet and lean, else the
   focus's defaults). Opt-in (an ext/ fragment): the pages that pool core/hamlet's own fragments do not change. Listed after
   20-hamlet-cultures.js. node core/hamlet/ext/test-hamlet-highlands-frontier.js */
KHAMLET.CULTURES.highlands_frontier = {
  kit: 'highlands', household: 6, workShare: 0.5, slopeMax: 0.25,
  religious: 'hl_fr_civic', civic: 'hl_fr_civic', general: 'hl_fr_civic', food: 'hl_fr_civic', warehouse: 'hl_fr_civic',
  services: {religious: 6, civic: 6, general: 8, food: 10, warehouse: 5},
  houses: {
    poor: [['hl_fr_poor', 1, 1]],
    middling: [['hl_fr_middle', 1, 1]],
    head: [['hl_fr_rich', 1, 1]],
    middlingShare: 0.3
  },
  works: {
    farming: [{key: 'hl_fr_middle', jobs: 6, share: 0.75}, {key: 'hl_fr_civic', jobs: 4, share: 0.25}],
    ranch: [{key: 'hl_fr_middle', jobs: 5, share: 0.8}, {key: 'hl_fr_poor', jobs: 3, share: 0.2}],
    fishing: [{key: 'hl_fr_poor', jobs: 4, share: 0.8}, {key: 'hl_fr_middle', jobs: 5, share: 0.2}],
    salvage: [{key: 'hl_fr_poor', jobs: 4, share: 0.7}, {key: 'hl_fr_middle', jobs: 5, share: 0.3}]
  },
  focusJobs: {farming: 60, ranch: 30, fishing: 30, salvage: 24},
  reach: {farming: 450, ranch: 520, fishing: 400, salvage: 600},
  pending: {
    'hl_fr_poor': {w: 20, d: 16, h: 7, what: 'a frontier claim: a burdei, soddy or khata (kits/highlands 88r)'},
    'hl_fr_middle': {w: 24, d: 22, h: 9, what: 'a frontier homestead: a soddy, khata, izba, dvor or koshki of cells (kits/highlands 88r)'},
    'hl_fr_rich': {w: 30, d: 28, h: 12, what: 'a frontier big house: an izba, dvor or koshki, often with a tower (kits/highlands 88r)'},
    'hl_fr_civic': {w: 40, d: 34, h: 14, what: 'a frontier civic building: waystation, muster house, shrine grove or post mill (kits/highlands 88s)'}
  },
  frontier: {
    /* who works each focus, and the share of the poor who are Broken-Kin outlaws or the rich who are Free Clan veterans */
    occupant: {farming: 'farmer', ranch: 'herder', fishing: 'fisher', salvage: 'salvager'},
    outlawShare: 0.15, veteranShare: 0.35,
    /* the focus's ground and wetness when the spec does not pin them (88p GROUNDS: basalt, silt, upland) */
    site: {farming: {ground: 'silt', wet: 0.3}, ranch: {ground: 'upland', wet: 0.6}, fishing: {ground: 'silt', wet: 0.2}, salvage: {ground: 'basalt', wet: 0.4}},
    /* the civic kind each service draws (88s KINDS) */
    civic: {religious: 'shrine', civic: 'muster', general: 'waystation', food: 'waystation', warehouse: 'mill', farming: 'mill'},
    wealth: {hl_fr_poor: 'poor', hl_fr_middle: 'middle', hl_fr_rich: 'rich'}
  }
};
KHAMLET.highlandsFrontier = function (village, spec) {
  var row = KHAMLET.CULTURES.highlands_frontier, F = row.frontier, P = spec.frontier || {};
  if (!village || !village.records) return village;
  var world = (spec.world == null ? 0 : spec.world) >>> 0;
  var seedOf = function (id, salt) {
    var s = String(id), h = KRAND.hash(world, salt, s.length);
    for (var i = 0; i < s.length; i += 4) h = KRAND.hash(h, s.charCodeAt(i), s.charCodeAt(i + 1) || 0, s.charCodeAt(i + 2) || 0, s.charCodeAt(i + 3) || 0);
    return h >>> 0;
  };
  var site = F.site[spec.focus] || F.site.farming;
  var ground = P.ground == null ? site.ground : P.ground, wet = P.wet == null ? site.wet : P.wet, lean = P.lean == null ? 'none' : P.lean;
  village.records.forEach(function (r) {
    if (!r || !r.key) return;
    if (r.key === 'hl_fr_civic') {
      r.frontier = {kind: F.civic[r.role] || F.civic[spec.focus] || 'waystation', seed: seedOf(r.id, 2)};
      return;
    }
    var wealth = F.wealth[r.key];
    if (!wealth) return;
    var seed = seedOf(r.id, 1), u = KRAND.unit(KRAND.hash(seed, 7));
    var occupant = F.occupant[spec.focus] || 'farmer';
    if (wealth === 'poor' && u < F.outlawShare) occupant = 'outlaw';
    if (wealth === 'rich' && u < F.veteranShare) occupant = 'veteran';
    r.frontier = {wealth: wealth, seed: seed, occupant: occupant, ground: ground, wet: wet, lean: lean};
  });
  return village;
};
