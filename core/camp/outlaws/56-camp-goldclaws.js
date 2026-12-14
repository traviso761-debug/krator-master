/* ==================== core/camp 56 (opt-in): the Goldclaws (BF-13), their sub-camp row and their HQ (plain data, [G data]) ==================== */
/* kits/lizardmen/PLAN-GOLDCLAWS.md F3; core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md BF-13. OPT-IN: sits in core/camp/outlaws/
   so no page changes bytes unless its build lists this file after 10-camp-cultures.js, 50-camp-outlaw.js, 52-camp-outlaw-hq.js
   and 54-camp-detachment.js. The Goldclaws are a Lizardman detachment, not an outlaw band: Komodo sends them, sizes them by
   caste and sends them again when they are broken (KCAMP.detachment). Their HQ is the shared outlaw HQ with what they lack
   left absent: no cages (they take no captives), no fence (they never trade), no tribute (they keep no toll), no mounts (they
   go on foot; the Drovers haul). Registers at load:
     KCAMP.CULTURES.goldclaws      a sub-camp of 12 to 30 lying up by the Gihon road below sea level: a Bulwark's hide tent,
                                   ambush blinds to sleep in, the cache, the haul racks. No fire, no banner, no pen. The keys
                                   are the kit's own (kits/lizardmen 57 and 57f), boxed here at the kit's declared sizes
     KCAMP.goldclaws.hq(o)         KCAMP.outlawHQ with the detachment's programme: faction BF-13, prefix lf_, the ravine shelf
                                   by default (open ground on a stream: water 0), the fills (the lf-* pieces), the kit's
                                   slots (the larder, the cache, the haul racks), the census by caste (o.castes, or
                                   o.detachment's census), the vault holding the hoard's gold on the laying floor's trays
     KCAMP.goldclaws.rolesOf(castes) -> the outlaw HQ's roles from a caste census (boss = the Interpreter, lieutenants = the
                                   Bulwarks, raiders = the Line, scouts = half the Drovers, smiths = the Makers, followers =
                                   the other Drovers and the Tenders; no cooks, no captives)
     KCAMP.goldclaws.FILLS, KIT, ABSENT, CONTAINERS, containers(id, vaultKg)
   Numbers marked (guess) are first guesses, to be measured when the HQ is drawn on its ground. */
(function () {
  'use strict';
  if (typeof KCAMP === 'undefined' || !KCAMP.CULTURES || !KCAMP.outlawHQ) throw new Error('core/camp/outlaws/56: load core/camp 10, 50 and 52 first');

  KCAMP.CULTURES.goldclaws = {
    kind: function (k) {
      if (k === 'lc-hide') return 'chief';                 /* the Bulwark who leads the sub-camp */
      if (k === 'lf-blind') return 'sleep';                /* they lie up in the blinds they strike from */
      if (k === 'lf-cache') return 'council';
      if (k === 'lf-haulrack') return 'trade';             /* the Drovers' carrying frames: the take goes back to the Coil on their backs */
      return null;
    },
    households: {'lc-hide': 1},
    household: [1, 1], chiefHousehold: [1, 1], sleepers: [3, 5],     /* no families on a detachment: a body a berth, odd counts */
    work: {'lf-cache': {role: 'quartermaster', n: 1}, 'lf-haulrack': {role: 'porter', n: 3}},
    elderShare: 0, mountsPer: 0, wind: [0.7071, 0.7071], formation: 'ring',
    band: [12, 30], idle: [['raider', 0.7], ['scout', 0.3]],
    fires: 0,                                              /* they light none (LORE 6.20): a host that draws camp fires reads this */
    program: {tents: [{key: 'lc-hide', n: 1}, {key: 'lf-blind', n: 7}, {key: 'lf-cache', n: 1}, {key: 'lf-haulrack', n: 1}], pens: []},
    pending: {
      'lc-hide': {w: 9.4, d: 9.4, h: 6.8, what: 'a Bulwark\'s hide tent (kits/lizardmen 57)'},
      'lf-blind': {w: 6.4, d: 4.4, h: 3, what: 'an ambush blind of reed and hide on bone ribs (kits/lizardmen 57f)'},
      'lf-cache': {w: 4, d: 4, h: 3, what: 'the cache pit under a lacquered lid (kits/lizardmen 57f)'},
      'lf-haulrack': {w: 9, d: 3, h: 3.2, what: 'the Drovers\' carrying frames on their rack (kits/lizardmen 57f)'}
    }
  };

  /* ---- the HQ */
  /* the required slots' fills: the kit's pieces (kits/lizardmen 57f) */
  var FILLS = {
    boss: {fill: 'piece', key: 'lf-seat'},                 /* the Recurrent Interdictor's seat, the gorget on its stand */
    vault: {fill: 'piece', key: 'lf-weighfloor'},          /* the laying floor: the gold by weight, before the Coil carry */
    store: {fill: 'piece', key: 'lf-granary'},
    forge: {fill: 'piece', key: 'lf-mend'},                /* the cold mending bench: no hearth */
    beds: {fill: 'piece', key: 'lf-coil'},
    lookouts: {fill: 'piece', key: 'lf-perch'},
    gate: {fill: 'piece', key: 'lf-gate'}
  };
  /* what they have none of (KCAMP.outlawHQ.MAY_BE_ABSENT) */
  var ABSENT = {cages: 'they take no captives', fence: 'they never trade', tribute: 'they keep no toll', mounts: 'they go on foot; the Drovers haul'};
  /* the kit's own slots */
  var KIT = [
    {kind: 'lf_larder', need: {area: 66}, fill: {fill: 'piece', key: 'lf-larder'}},     /* meat: they hunt the ravine (guess) */
    {kind: 'lf_cache', need: {area: 16}, fill: {fill: 'piece', key: 'lf-cache'}},
    {kind: 'lf_haulrack', need: {area: 27}, fill: {fill: 'piece', key: 'lf-haulrack'}}
  ];
  /* the bench has no fire: no gap to keep */
  var HAZARDS = {forge: false};
  /* what the HQ holds, drawn as containers: the granary's five reed baskets (a basket 1.2 m across, 1.5 m tall: 1.5 m3 of
     grain and dried meat, its weave good for 600 kg, guess) and the laying floor's nine bronze-bound trays (0.62 m by 0.42 m,
     a tray's lot at most 40 kg of gold, guess: 360 kg, a year's take on the Gihon road) */
  var CONTAINERS = {
    store: [{good: 'grain', cap_kg: 600, cap_m3: 1.5, n: 5}],
    vault: [{good: 'gold', cap_kg: 40, cap_m3: 0.018, n: 9}]
  };
  var containers = function (id) { var C = {}; C[id + ':store'] = CONTAINERS.store; C[id + ':vault'] = CONTAINERS.vault; return C; };

  /* each fill's own footprint (kits/lizardmen 57f's declared w x d), as the circle round it (pi x half the diagonal squared),
     so a slot laid as a circle holds its piece whole */
  var DIMS = {boss: [11, 12], vault: [12, 12], store: [8, 6], forge: [7, 6], beds: [80, 62], gate: [26, 4],
              lf_larder: [11, 6], lf_cache: [4, 4], lf_haulrack: [9, 3]};
  var AREAS = {};
  Object.keys(DIMS).forEach(function (k) { var r = Math.hypot(DIMS[k][0], DIMS[k][1]) / 2; AREAS[k] = Math.PI * r * r; });

  var rolesOf = function (c) {
    var dr = c.drover || 0, sc = Math.floor(dr / 2);
    return {boss: c.interpreter || 0, lieutenants: c.bulwark || 0, raiders: c.line || 0, scouts: sc, smiths: c.maker || 0, cooks: 0,
            followers: dr - sc + (c.tender || 0), captives: 0};
  };
  var sum = function (c) { var s = 0; Object.keys(c).forEach(function (k) { s += c[k]; }); return s; };

  /* o.detachment: a KCAMP.detachment record (its census, its stage, its hoard's gold and its state); or o.castes directly */
  var hq = function (o) {
    o = o || {};
    var D = o.detachment, id = o.id == null ? (D ? D.id + ':hq' : 'lf-hq') : o.id;
    var castes = o.castes || (D && D.census.total ? D.census.castes : null), stage = o.stage, vaultKg = o.vaultKg;
    if (stage == null) stage = !D ? 'established' : D.state === 'active' ? D.stage : 'reforming';
    if (stage === 'reforming' || stage === 'shattered') castes = null;
    if (vaultKg == null) vaultKg = D && D.hoard && D.hoard.now ? (D.hoard.now.gold || 0) : 0;
    var site = Object.assign({form: 'open', x: 0, z: 0, wind: [0, -1]}, o.site || {});
    var p = Object.assign({faction: 'BF-13', prefix: 'lf_', fills: FILLS, kit: KIT, hazards: HAZARDS, absent: ABSENT,
                           mountsPer: 0, water: 0, grain: 0.4, areas: AREAS, vault: [['gold', vaultKg]], containers: containers(id)},
                          o, {id: id, site: site, stage: stage});
    delete p.detachment;
    if (castes) { p.castes = castes; p.census = {total: sum(castes), roles: rolesOf(castes)}; }
    else { delete p.castes; }
    return KCAMP.outlawHQ(p);
  };

  KCAMP.goldclaws = {hq: hq, rolesOf: rolesOf, DIMS: DIMS, AREAS: AREAS, FILLS: FILLS, KIT: KIT, ABSENT: ABSENT, HAZARDS: HAZARDS, CONTAINERS: CONTAINERS, containers: containers};
})();
