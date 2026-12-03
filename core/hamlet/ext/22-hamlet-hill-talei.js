/* ==================== core/hamlet ext 22: the Hill Talei's row (plain data, [G data]) ==================== */
/* Opt-in (biomes/ehighlands/PLAN-PLATEAU.md section 4; kits/hill-talei/PLAN.md): the Hill Talei (Ausari) market
   villages, hinterland farm steadings, and crest forge hamlets across the south-western upland, drawn natively
   in Godot by godot/hill_talei/ht_arch.gd and godot/hill_talei/ht_town.gd so every key matches a volumetric builder.
     ht_baserri_small   compact two-storey stone lane-house (11 x 9 m, with front lintel & door ramp)
     ht_baserri         full farmstead house with walled rear garden & circular threshing floor
     ht_baserri_lord    headman / clan-heir house (ashlar quoins, wide court)
     ht_txabola         corbelled herders' stone hut with attached pen and cheese-store
     ht_shrine          wayside Meri & Sun-and-Giant sanctuary pavilion
     ht_council_small   house-heads' meeting hall with painted-column porch
     ht_store           dry-stone iron bloom / grain storehouse
     ht_fold            drystone sheep & goat fold
     ht_threshing       flagged circular grain threshing floor
     ht_forge           burdinola water-wheel forge & bloomery yard */
KHAMLET.CULTURES = KHAMLET.CULTURES || {};
KHAMLET.CULTURES.hill_talei = {
  kit: 'hill-talei', household: 7, workShare: 0.5, slopeMax: 0.18,
  religious: 'ht_shrine', civic: 'ht_council_small', general: 'ht_baserri_small', food: 'ht_baserri_small', warehouse: 'ht_store',
  services: { religious: 1, civic: 1, general: 2, food: 2, warehouse: 1 },
  houses: {
    poor: [['ht_baserri_small', 1, 3], ['ht_txabola', 1, 1]],
    middling: [['ht_baserri', 1, 2]],
    head: [['ht_baserri_lord', 1, 1]],
    middlingShare: 0.35
  },
  works: {
    ranch: [{ key: 'ht_fold', jobs: 6, share: 0.65 }, { key: 'ht_txabola', jobs: 3, share: 0.35 }],
    farming: [{ key: 'ht_threshing', jobs: 6, share: 0.6 }, { key: 'ht_store', jobs: 2, share: 0.4 }],
    mining: [{ key: 'ht_forge', jobs: 6, share: 0.7 }, { key: 'ht_store', jobs: 2, share: 0.3 }]
  },
  focusJobs: { ranch: 36, farming: 44, mining: 38 },
  reach: { ranch: 520, farming: 440, mining: 420 },
  boxes: {
    ht_baserri_small: { w: 15, d: 12, h: 6.2 },
    ht_baserri: { w: 27, d: 28, h: 7.5 },
    ht_baserri_lord: { w: 32, d: 30, h: 8.0 },
    ht_txabola: { w: 21, d: 11, h: 3.6 },
    ht_shrine: { w: 8, d: 10, h: 5.2 },
    ht_council_small: { w: 14, d: 16, h: 6.4 },
    ht_store: { w: 7, d: 6, h: 3.8 },
    ht_fold: { w: 14, d: 12, h: 1.4 },
    ht_threshing: { w: 11, d: 11, h: 0.6 },
    ht_forge: { w: 23, d: 16, h: 5.5 }
  }
};
