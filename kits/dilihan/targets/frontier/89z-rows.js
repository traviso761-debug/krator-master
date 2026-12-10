// TARGET: frontier — the north-basin frontier homesteads (kits/dilihan/build.py --frontier; PLAN-FRONTIER.md step D1).
// [G data]. DLFMOD houses (88s) laid out by DLFPLAN (88t) and drawn by 88u as solid masses: the steppe's vault rows, the
// claims, the bench houses near the bed (a plate scrap now and then) and the dome courts. The hulk homesteads are D2.

const SHEET = {
  title: 'Dilihan Frontier Homesteads (north basin)',
  build: 'dilihan-frontier',
  ground: 'dirt',
  groundRepeat: 150,
  haze: 0.00055,
  gap: 5,
  owns: function (k) { return /^dil_fr_/.test(k); },
  panes: [],
  budget: { showcase: { tris: 1500000, calls: 400 } },
  rows: [
    {
      family: 'Poor - vault rows on the steppe',
      keys: [0, 1, 2, 3, 4, 5].map(function (v) { return { key: 'dil_fr_poor', o: { v: v, kind: 'vaultRow', site: 'steppe' }, label: 'Vault row #' + v }; })
    },
    {
      family: 'Poor - claims of one cell in mud, reed or plate',
      keys: [0, 1, 2, 3, 4, 5].map(function (v) { return { key: 'dil_fr_poor', o: { v: v, kind: 'claim', site: 'bench' }, label: 'Claim #' + v }; })
    },
    {
      family: 'Middle - vault rows on the bench above the bed',
      keys: [0, 1, 2, 3, 4, 5].map(function (v) { return { key: 'dil_fr_middle', o: { v: v, kind: 'vaultRow', site: 'bench' }, label: 'Bench house #' + v }; })
    },
    {
      family: 'Middle and rich - dome courts',
      keys: [0, 1, 2].map(function (v) { return { key: 'dil_fr_middle', o: { v: v, kind: 'domeCourt', site: 'steppe' }, label: 'Dome court (middle) #' + v }; })
        .concat([0, 1, 2].map(function (v) { return { key: 'dil_fr_rich', o: { v: v, kind: 'domeCourt', site: 'steppe' }, label: 'Dome court (rich) #' + v }; }))
    }
  ]
};
