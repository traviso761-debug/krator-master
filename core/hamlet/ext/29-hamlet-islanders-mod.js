/* ==================== core/hamlet ext 29: the Islanders' modular rows (plain data, [G data]; opt-in) ==================== */
/* The Islanders' villages with their ordinary houses drawn from ISMOD (kits/islanders/PLAN-MODULAR-HOUSES.md, step I4; the
   owner, 2026-12-14: "go ahead and commence builds"). Two rows, beside the kit's own islander_east (20-hamlet-cultures.js), which
   they leave as it is:
     islander_west      a West village (rumah, Batak houses, tongkonan; the West's hall, shophouse, warehouse, fish dock, farm)
     islander_east_mod  a Kautoan village: islander_east's civic buildings and works, its houses mixed with modular ones
   Modular houses mix with the kit's fixed houses (core/modhouse README, the owner 2026-12-05): each class draws a modular house
   (`is-mod-<style>-<wealth>`) or a fixed one by weight, the fixed ones staying as variety. The modular keys are the drawer's defs
   (kits/islanders/extra/88r ismMakeDef), each a declared box at the def's lot (`pending`), so a page without the modular page's
   defs places the footprint and draws a stand-in; a page that reads them answers dims(key).

   KHAMLET.islanderMod(village, spec) -> the village, each modular house record given `ismod`: {style, wealth, seed, setting,
   state, trade}, the options ISMOD.house takes (88p) to draw the same house on every build (the seed a KRAND hash of the world
   and the record's id, never a count of draws). spec.setting ('inland' | 'shore' | 'water': Hook's Strand) and spec.state pass
   through; the trade follows the focus. Opt-in: the pages that pool core/hamlet's own fragments do not change. Listed after
   20-hamlet-cultures.js. node core/hamlet/ext/test-hamlet-islanders-mod.js */
(function () {
  'use strict';
  /* the drawer's lots (kits/islanders/extra/88r-is-mod-houses.js ismMakeDef: w, d, h) */
  var LOT = {
    'is-mod-west-poor': [22, 20, 9.5], 'is-mod-west-middle': [24, 24, 13.5], 'is-mod-west-rich': [36, 30, 17.5],
    'is-mod-east-poor': [17, 17.5, 9.5], 'is-mod-east-middle': [24, 23.5, 17], 'is-mod-east-rich': [34, 32, 24],
    'is-mod-west-poor-water': [18, 24, 9.5]
  };
  var WHAT = {west: 'a modular West Islander house', east: 'a modular Kautoan house'};
  function pendingOf(keys) {
    var p = {};
    keys.forEach(function (k) {
      var m = /^is-mod-(west|east)-(poor|middle|rich)/.exec(k);
      p[k] = {w: LOT[k][0], d: LOT[k][1], h: LOT[k][2], what: WHAT[m[1]] + ' (' + m[2] + '; kits/islanders ' + k + ', build.py --modular)'};
    });
    return p;
  }
  function clone(o) { return JSON.parse(JSON.stringify(o)); }
  var BASE = KHAMLET.CULTURES.islander_east;

  /* the Kautoan village: islander_east whole, its houses mixed (a modular house about half the time in each class) */
  var E = clone(BASE);
  E.houses = {
    poor: [['is-mod-east-poor', 1, 4]].concat(BASE.houses.poor.map(function (h) { return [h[0], h[1], h[2] * 0.6]; })),
    middling: [['is-mod-east-middle', 2, 5]].concat(BASE.houses.middling.map(function (h) { return [h[0], h[1], h[2] * 0.8]; })),
    head: [['is-mod-east-rich', 2, 1]],
    middlingShare: BASE.houses.middlingShare
  };
  E.pending = Object.assign({}, BASE.pending, pendingOf(['is-mod-east-poor', 'is-mod-east-middle', 'is-mod-east-rich']));
  E.islanderMod = {style: 'east'};

  /* the West village: the West's own civic buildings and works where the kit has them, the rest the islands' common works */
  var W = clone(BASE);
  W.religious = 'iw-temple'; W.civic = 'iw-hall'; W.general = 'iw-shophouse'; W.warehouse = 'iw-warehouse';
  W.houses = {
    poor: [['is-mod-west-poor', 1, 4], ['iw-hut-fisher', 1, 1], ['iw-house-shared', 2, 2]],
    middling: [['is-mod-west-middle', 2, 5], ['iw-house-rumah', 2, 2], ['iw-house-batak', 2, 1], ['iw-house-tongkonan', 2, 1]],
    head: [['is-mod-west-rich', 2, 1]],
    middlingShare: BASE.houses.middlingShare
  };
  W.works.salt = [{key: 'iw-saltworks', jobs: 12, share: 1}];
  W.works.mine = [{key: 'iw-mine', jobs: 20, share: 1}];
  W.works.quarry = [{key: 'iw-quarry', jobs: 12, share: 1}];
  W.works.ranch = [{key: 'iw-byre', jobs: 6, share: 0.5}, {key: 'iw-pens', jobs: 4, share: 0.5}];
  W.works.fishing = [{key: 'iw-fishdock', jobs: 12, share: 0.7}, {key: 'iw-canoeshed', jobs: 8, share: 0.3}];
  W.works.farming = [{key: 'iw-farm', jobs: 10, share: 0.85}, {key: 'iw-granary', jobs: 2, share: 0.15}];
  W.landing = {key: 'iw-quay', jobs: 3};
  /* the West's lots are wider (a rumah's bays, the yard, the rice barn): a farming village of 140 jobs outruns core/hamlet's lanes */
  W.focusJobs.farming = 110;
  W.pending = pendingOf(['is-mod-west-poor', 'is-mod-west-middle', 'is-mod-west-rich']);
  W.islanderMod = {style: 'west'};

  KHAMLET.CULTURES.islander_west = W;
  KHAMLET.CULTURES.islander_east_mod = E;

  var TRADE = {fishing: 'fisher', farming: 'farmer', ranch: 'farmer', lumber: 'carver', clay: 'potter', salt: 'trader', mine: 'trader', quarry: 'trader'};
  function hashId(world, id, salt) {
    var s = String(id), h = KRAND.hash(world, salt, s.length);
    for (var i = 0; i < s.length; i += 4) h = KRAND.hash(h, s.charCodeAt(i), s.charCodeAt(i + 1) || 0, s.charCodeAt(i + 2) || 0, s.charCodeAt(i + 3) || 0);
    return h >>> 0;
  }
  KHAMLET.islanderMod = function (village, spec) {
    if (!village || !village.records) return village;
    var R = KHAMLET.CULTURES[spec.culture];
    if (!R || !R.islanderMod) return village;
    var world = (spec.world == null ? 0 : spec.world) >>> 0, setting = spec.setting == null ? 'inland' : spec.setting;
    var state = spec.state == null ? null : spec.state, trade = TRADE[spec.focus] || null;
    village.records.forEach(function (q) {
      if (!q || !q.key) return;
      var m = /^is-mod-(west|east)-(poor|middle|rich)$/.exec(q.key);
      if (!m) return;
      q.ismod = {style: m[1], wealth: m[2], seed: hashId(world, q.id, 0x15d), setting: setting, trade: trade};
      if (state != null) q.ismod.state = state;
    });
    return village;
  };
  KHAMLET.islanderMod.LOT = LOT;
  KHAMLET.islanderMod.TRADE = TRADE;
})();
