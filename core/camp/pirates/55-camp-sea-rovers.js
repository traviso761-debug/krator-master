/* ==================== core/camp pirates 55: PF-02 Tei Lete's skiff posts (plain data, [G data]) ==================== */
/* The Kautoan Sea-Rovers' skiff-post row (kits/islanders/PLAN-SEA-ROVERS.md section 3), beside the shared pirate cove
   (core/camp/53-camp-pirate-cove.js) as the lake pirates' rows are (pirates/54). Opt-in: loaded only by the rovers' page
   (kits/islanders/build.py --rovers) and its tests; it adds the one KCAMP.CULTURES row kautoan_rovers. */
(function () {
  'use strict';
  /* PF-02 Tei Lete's skiff posts (kits/islanders/PLAN-SEA-ROVERS.md section 3): a boat's crew and its relief on a headland,
     pitched by KCAMP.outlawCamp; the huts and the canoe rack are KRMOD's (kits/islanders/extra/88t), boxes until drawn */
  KCAMP.CULTURES.kautoan_rovers = {
    kind: function (k) {
      if (/^kr_post_chief/.test(k)) return 'chief';
      if (/^kr_post_(hut|leanto)$/.test(k)) return 'sleep';
      if (/^kr_post_cache/.test(k)) return 'council';
      if (/^kr_post_rack/.test(k)) return 'pen';
      return null;
    },
    households: {kr_post_chief: 1},
    household: [2, 3], chiefHousehold: [2, 3], sleepers: [2, 3],
    work: {kr_post_cache: {role: 'quartermaster', n: 1}, kr_post_rack: {role: 'boatkeeper', n: 1}},
    elderShare: 0, mountsPer: 0.2, wind: [0.7071, 0.7071], formation: 'ring',
    band: [8, 16], idle: [['oar', 0.7], ['scout', 0.3]],
    program: {tents: [{key: 'kr_post_chief', n: 1}, {key: 'kr_post_hut', n: 2}, {key: 'kr_post_leanto', n: 2}, {key: 'kr_post_cache', n: 1}],
              pens: [{key: 'kr_post_rack', n: 1}]},
    pending: {
      kr_post_chief: {w: 5, d: 4, h: 3.2, what: 'the post captain\'s hut on piles'},
      kr_post_hut: {w: 4, d: 3.5, h: 2.8, what: 'a sleeping hut on piles'},
      kr_post_leanto: {w: 3, d: 2.4, h: 1.8, what: 'a thatched lean-to over mats'},
      kr_post_cache: {w: 2.5, d: 2.5, h: 1.6, what: 'the take, under mats'},
      kr_post_rack: {w: 12, d: 5, h: 1.6, what: 'a canoe rack at the water'}
    }
  };
})();
