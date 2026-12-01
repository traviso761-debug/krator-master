/* ==================== core/hamlet ext 24: the Dasri culture row (plain data, [G data]; opt-in) ==================== */
/* The Dasri's villages on the Bowl's floor and in Mantis's green pocket (openworld/catch-bowl/PLAN-BLUEPRINTS.md sections 2-5:
   "villages (core/hamlet dasri ...) on the slopes NE and S of the town"). Keys are the Dasri kit's own (kits/dasri: the oasis
   and village register `ds_vil_*`, and three of Jabal's pieces a village of a few hundred keeps: the call tower, a souq row and
   the brazier's cookhouse); every one is in kits/kits-manifest.json, so a host answers dims(key) from the manifest and nothing
   here is pending. The boxes below are the manifest's, for a host with no manifest (the generator still lays the village).
   Foci: `farming`, `ranch` and `salt` (the shared ones), and the row's own `incense`: a resin village, whose works are the
   sorting floors (shade loggias: the tears are cleaned and graded by hand in the shade), the resin stores, the carriers'
   compound and the well; its tappers work the groves round it as a farming village's hands work its fields (first used by
   settlements/mantis, the village of Jruf al-Insans).
   Opt-in (an ext/ fragment): the pages that pool core/hamlet's own fragments do not change. Listed after 20-hamlet-cultures.js.
   node core/hamlet/ext/test-hamlet-dasri.js */
KHAMLET.CULTURES.dasri = {
  kit: 'dasri', household: 6, workShare: 0.45, slopeMax: 0.2,
  religious: 'ds_jabal_call_tower', civic: 'ds_vil_watch_post', general: 'ds_jabal_souq_row', food: 'ds_jabal_brazier', warehouse: 'ds_vil_granary',
  services: {religious: 2, civic: 3, general: 3, food: 3, warehouse: 3},
  houses: {
    poor: [['ds_vil_house_poor', 1, 3], ['ds_vil_compound', 2, 1]],
    middling: [['ds_vil_house_mid', 1, 3], ['ds_vil_compound', 2, 1]],
    head: [['ds_vil_house_elder', 1, 1]],
    middlingShare: 0.35
  },
  works: {
    farming: [{key: 'ds_vil_compound', jobs: 8, share: 0.6}, {key: 'ds_vil_granary', jobs: 5, share: 0.2}, {key: 'ds_vil_saqiya_well', jobs: 3, share: 0.2}],
    ranch: [{key: 'ds_vil_compound', jobs: 6, share: 0.7}, {key: 'ds_vil_saqiya_well', jobs: 3, share: 0.3}],
    salt: [{key: 'ds_vil_salt_shed', jobs: 10, share: 0.8}, {key: 'ds_vil_shade_loggia', jobs: 5, share: 0.2}],
    incense: [{key: 'ds_vil_shade_loggia', jobs: 16, share: 0.5}, {key: 'ds_vil_granary', jobs: 8, share: 0.12},
              {key: 'ds_vil_compound', jobs: 12, share: 0.3}, {key: 'ds_vil_saqiya_well', jobs: 4, share: 0.08}]
  },
  focusJobs: {farming: 90, ranch: 40, salt: 60, incense: 130},
  reach: {farming: 450, ranch: 520, salt: 300, incense: 1500},
  /* the manifest's boxes (w, d, h), for a host without it; a host with the kit answers dims(key) and nothing is pending */
  boxes: {
    ds_jabal_call_tower: {w: 6.8, d: 6.8, h: 24.8}, ds_vil_watch_post: {w: 6.6, d: 6.6, h: 11.2}, ds_jabal_souq_row: {w: 12.6, d: 8.4, h: 14.6},
    ds_jabal_brazier: {w: 9.4, d: 8.8, h: 12.4}, ds_vil_granary: {w: 8.4, d: 7.6, h: 6.4}, ds_vil_house_poor: {w: 6.4, d: 6.8, h: 4.8},
    ds_vil_house_mid: {w: 8.6, d: 9.2, h: 7.8}, ds_vil_house_elder: {w: 10.8, d: 11.4, h: 10.6}, ds_vil_compound: {w: 13.6, d: 13.2, h: 7.6},
    ds_vil_shade_loggia: {w: 9.6, d: 6.8, h: 4.6}, ds_vil_saqiya_well: {w: 9.8, d: 9.8, h: 5.8}, ds_vil_salt_shed: {w: 12.4, d: 9.6, h: 5.6}
  }
};
