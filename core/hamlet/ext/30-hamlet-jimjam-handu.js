/* ==================== core/hamlet ext 30: Jimjam's hanḍu farm belt (plain data, [G data]; opt-in) ==================== */
/* The farm belt outside Jimjam's walls (settlements/jimjam/PLAN-MODULAR-HOUSES.md, step J4; PLAN.md zone 6; the owner,
   2026-12-14: "go ahead and commence builds"): villages whose houses are JJMOD's (settlements/jimjam/extra/88p), drawn by the
   modular page's defs jj_mod_poor, jj_mod_middle and jj_mod_rich (88r), among Jimjam's own kit buildings: a household shrine of
   the Rust-and-Cinder, the beehive granary, the dairy, the oil press, the windmill, the brick kiln. The dam-bed settlers north of
   the belt are the Dilihan frontier's (ext/25); this row is the city's own country.
     jimjam_handu   foci farming (the hanḍu farmsteads round a windmill), ranch (the dairy), fishing (the strand houses by the
                    cove) and the row's own `brick` (kiln yards where the clay is)
   A modular key is a declared box at the drawer's def (its largest lot), so a page without the modular defs places the footprint
   and draws a stand-in; the kit's buildings answer the host's dims(key) (Jimjam's JJ.def boxes).
   KHAMLET.jimjamHandu(village, spec) -> the village, each modular house record given `jjmod`: {wealth, seed, ward, trade}, the
   options JJMOD.house takes to draw the same house on every build (the seed a KRAND hash of the world and the record's id, never
   a count of draws). The ward follows the focus (farming and ranch the hanḍu belt, fishing the strand, brick the kiln ward), and
   so does who lives there. Listed after 20-hamlet-cultures.js. node core/hamlet/ext/test-hamlet-jimjam-handu.js */
(function () {
  'use strict';
  /* the drawer's defs (settlements/jimjam/extra/88r-jj-mod-draw.js VERN.def jj_mod_*: w, d, h) */
  var LOT = {jj_mod_poor: [23, 21, 16], jj_mod_middle: [22, 21, 19], jj_mod_rich: [24, 30, 18]};
  var WHAT = {jj_mod_poor: 'a poor Jimjam house', jj_mod_middle: 'a middling Jimjam house', jj_mod_rich: 'a rich Jimjam house'};
  var pending = {};
  Object.keys(LOT).forEach(function (k) {
    pending[k] = {w: LOT[k][0], d: LOT[k][1], h: LOT[k][2], what: WHAT[k] + ' (settlements/jimjam ' + k + ', tools/build.py settlements/jimjam --modular)'};
  });
  KHAMLET.CULTURES.jimjam_handu = {
    kit: 'jimjam', household: 6, workShare: 0.45, slopeMax: 0.15,
    religious: 'jj_shrine_rust_cinder', civic: 'jj_granary', general: 'jj_dairy', food: 'jj_oil_press', warehouse: 'jj_granary',
    services: {religious: 3, civic: 4, general: 4, food: 4, warehouse: 4},
    houses: {
      poor: [['jj_mod_poor', 1, 1]],
      middling: [['jj_mod_middle', 1, 1]],
      head: [['jj_mod_rich', 1, 1]],
      middlingShare: 0.35
    },
    works: {
      farming: [{key: 'jj_mod_middle', jobs: 8, share: 0.75}, {key: 'jj_windmill', jobs: 4, share: 0.25}],
      ranch: [{key: 'jj_dairy', jobs: 8, share: 1}],
      fishing: [{key: 'jj_mod_poor', jobs: 5, share: 1}],
      brick: [{key: 'jj_brick_kiln', jobs: 10, share: 0.6}, {key: 'jj_mod_poor', jobs: 4, share: 0.4}]
    },
    focusJobs: {farming: 90, ranch: 40, fishing: 50, brick: 48},
    reach: {farming: 450, ranch: 520, fishing: 300, brick: 300},
    pending: pending
  };
  var WARD = {farming: 'handu', ranch: 'handu', fishing: 'strand', brick: 'kiln'};
  var TRADE = {farming: 'miller', ranch: 'butcher', fishing: 'fishmonger', brick: 'mason'};
  var WEALTH = {jj_mod_poor: 'poor', jj_mod_middle: 'middle', jj_mod_rich: 'rich'};
  function hashId(world, id, salt) {
    var s = String(id), h = KRAND.hash(world, salt, s.length);
    for (var i = 0; i < s.length; i += 4) h = KRAND.hash(h, s.charCodeAt(i), s.charCodeAt(i + 1) || 0, s.charCodeAt(i + 2) || 0, s.charCodeAt(i + 3) || 0);
    return h >>> 0;
  }
  KHAMLET.jimjamHandu = function (village, spec) {
    if (!village || !village.records || spec.culture !== 'jimjam_handu') return village;
    var world = (spec.world == null ? 0 : spec.world) >>> 0, ward = WARD[spec.focus] || 'handu', trade = TRADE[spec.focus] || null;
    village.records.forEach(function (q) {
      var w = q && WEALTH[q.key];
      if (!w) return;
      q.jjmod = {wealth: w, seed: hashId(world, q.id, 0x3a7), ward: ward};
      if (trade) q.jjmod.trade = trade;
    });
    return village;
  };
  KHAMLET.jimjamHandu.LOT = LOT;
  KHAMLET.jimjamHandu.WARD = WARD;
})();
