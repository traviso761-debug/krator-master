// TARGET: frontier — the north-basin frontier homesteads (kits/dilihan/build.py --frontier; PLAN-FRONTIER.md step D1).
// [G data]. DLFMOD houses (88s) laid out by DLFPLAN (88t) and drawn by 88u: the steppe's vault rows, the
// claims, the bench houses near the bed (a plate scrap now and then), the dome courts (D1); the hulk steads on the
// strandline and the reed houses by the lake (D2); the wind and muster towers and the four civic buildings (D3); Boatmurder and the
// wreck camps (D5). The houses are hollow, their rooms drawn and furnished (?interiors=0: solid, as before).

VERN.interiors = typeof KratorInteriors !== 'undefined' && !/[?&]interiors=0\b/.test(location.search);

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
    },
    {
      family: 'Hulk steads on the strandline',
      keys: [0, 1].map(function (v) { return { key: 'dil_fr_poor', o: { v: v, kind: 'hulkStead', site: 'strand' }, label: 'Hulk stead (poor) #' + v }; })
        .concat([0, 1].map(function (v) { return { key: 'dil_fr_middle', o: { v: v, kind: 'hulkStead', site: 'strand' }, label: 'Hulk stead (middle) #' + v }; }))
        .concat([0, 1].map(function (v) { return { key: 'dil_fr_rich', o: { v: v, kind: 'hulkStead', site: 'strand' }, label: 'Hulk stead (rich) #' + v }; }))
    },
    {
      family: 'Wind towers on the east bed and muster towers on the bench',
      keys: [0, 1].map(function (v) { return { key: 'dil_fr_middle', o: { v: v, kind: 'windTower', site: 'bed' }, label: 'Wind tower (middle) #' + v }; })
        .concat([0].map(function (v) { return { key: 'dil_fr_rich', o: { v: v, kind: 'windTower', site: 'bed' }, label: 'Wind tower (rich) #' + v }; }))
        .concat([0, 1].map(function (v) { return { key: 'dil_fr_middle', o: { v: v, kind: 'musterTower', site: 'bench' }, label: 'Muster tower (middle) #' + v }; }))
        .concat([0].map(function (v) { return { key: 'dil_fr_rich', o: { v: v, kind: 'musterTower', site: 'bench' }, label: 'Muster tower (rich) #' + v }; }))
    },
    {
      family: 'Civic - fire house, muster hall, granary yard, hulk hall',
      keys: ['fireHouse', 'musterHall', 'granaryYard', 'hulkHall'].map(function (k) { return { key: 'dil_fr_civic', o: { kind: k }, label: k }; })
    },
    {
      family: 'Reed houses by the lake',
      keys: [0, 1, 2, 3, 4, 5].map(function (v) { return { key: 'dil_fr_poor', o: { v: v, kind: 'reedHouse', site: 'lake' }, label: 'Reed house #' + v }; })
    },
    {
      family: 'Hull-Breaker wreck camps',
      keys: [1, 2].map(function (s) { return { key: 'dil_fr_wreckcamp', o: { seed: s }, label: 'Wreck camp #' + s }; })
    },
    {
      family: 'Boatmurder in the boat graveyard',
      keys: [{ key: 'dil_fr_boatmurder', o: { seed: 1 }, label: 'Boatmurder and the graveyard' }]
    }
  ]
};
