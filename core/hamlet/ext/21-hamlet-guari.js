/* ==================== core/hamlet ext 21: the Guari's row (plain data, [G data]) ==================== */
/* Opt-in (2026-12-01, settlements/guari/PLAN.md G6c): the Guari's hamlets round their capital on the eastern highlands' puna
   (kits/guari/PLAN.md section 7: herding, chuño, wool), drawn in Godot by the kit's native builders (godot/guari/gu_arch.gd),
   so every key is a builder's piece with its box here and nothing is pending. Listed after 20 by the pages that want it (the
   pages that pool core/hamlet's own fragments do not change); the shape is 20-hamlet-cultures.js's.
     gu_cancha_*      the walled compounds (two to three houses round a courtyard, a corral): the households
     gu_shrine        a wayside shrine (a small painted house on its plinth: the Apu's)
     gu_hall_small    the hamlet's headman's hall (the bench's hall, smaller)
     gu_qollqa        a round stone storehouse
     gu_corral        a drystone llama corral
     gu_chuno         a chuño floor: the flagged ground the potatoes are trodden and frozen on */
KHAMLET.CULTURES = KHAMLET.CULTURES || {};
KHAMLET.CULTURES.guari = {
  kit: 'guari', household: 9, workShare: 0.5, slopeMax: 0.16,
  religious: 'gu_shrine', civic: 'gu_hall_small', general: 'gu_cancha_small', food: 'gu_cancha_small', warehouse: 'gu_qollqa',
  services: {religious: 1, civic: 2, general: 2, food: 2, warehouse: 1},
  houses: {
    poor: [['gu_cancha_small', 1, 3]],
    middling: [['gu_cancha_mid', 2, 2]],
    head: [['gu_cancha_lord', 1, 1]],
    middlingShare: 0.3
  },
  works: {
    ranch: [{key: 'gu_corral', jobs: 6, share: 0.7}, {key: 'gu_qollqa', jobs: 2, share: 0.3}],
    farming: [{key: 'gu_chuno', jobs: 8, share: 0.6}, {key: 'gu_qollqa', jobs: 2, share: 0.4}]
  },
  focusJobs: {ranch: 40, farming: 50},
  reach: {ranch: 520, farming: 420},
  boxes: {
    gu_cancha_small: {w: 14, d: 12, h: 5.0}, gu_cancha_mid: {w: 20, d: 16, h: 5.4}, gu_cancha_lord: {w: 28, d: 22, h: 6.2},
    gu_shrine: {w: 6.4, d: 5.4, h: 5.2}, gu_hall_small: {w: 13.2, d: 13.6, h: 6.2}, gu_qollqa: {w: 6, d: 6, h: 4.6},
    gu_corral: {w: 14, d: 10, h: 1.3}, gu_chuno: {w: 12, d: 8, h: 0.6}
  }
};
