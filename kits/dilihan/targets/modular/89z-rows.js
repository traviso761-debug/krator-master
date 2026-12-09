// TARGET: modular — the Dilihan modular dwellings showcase sheet (kits/dilihan/build.py --modular).
// [G data]. Showcases 6 deterministic seeds per wealth tier (poor, middle, rich) of DILMOD passive-cooling monsoon
// kiln-brick dwellings with hollow interiors, plus Row 4: Mixed Dilihan & Iziz Vernacular Street with detailMix grafts.

VERN.interiors = typeof KratorInteriors !== 'undefined' && !/[?&]interiors=0\b/.test(location.search);
const DLM_CITY_MIX = { rate: 0.55, donors: { 'iziz-vernacular': 0.7, pylon: 0.3 } };

const SHEET = {
  title: 'Dilihan Modular Houses',
  build: 'dilihan-modular',
  ground: 'dirt',
  groundRepeat: 150,
  haze: 0.00055,
  gap: 6,
  owns: function (k) { return /^dil_mod_/.test(k); },
  panes: ['vWinClear', 'vWinLit'],
  budget: { showcase: { tris: 4200000, calls: 500 } },
  rows: [
    {
      family: 'Poor — Dogtrot Cottages & Jali Pergola Workyards',
      keys: [
        { key: 'dil_mod_poor', o: { v: 0 }, label: 'Dilihan Poor #0' },
        { key: 'dil_mod_poor', o: { v: 1 }, label: 'Dilihan Poor #1' },
        { key: 'dil_mod_poor', o: { v: 2 }, label: 'Dilihan Poor #2' },
        { key: 'dil_mod_poor', o: { v: 3 }, label: 'Dilihan Poor #3' },
        { key: 'dil_mod_poor', o: { v: 4 }, label: 'Dilihan Poor #4' },
        { key: 'dil_mod_poor', o: { v: 5 }, label: 'Dilihan Poor #5' }
      ]
    },
    {
      family: 'Middle — Impluvium Courtyards, Sleeping Verandas & Wind-Wells',
      keys: [
        { key: 'dil_mod_middle', o: { v: 0 }, label: 'Dilihan Middle #0' },
        { key: 'dil_mod_middle', o: { v: 1 }, label: 'Dilihan Middle #1' },
        { key: 'dil_mod_middle', o: { v: 2 }, label: 'Dilihan Middle #2' },
        { key: 'dil_mod_middle', o: { v: 3 }, label: 'Dilihan Middle #3' },
        { key: 'dil_mod_middle', o: { v: 4 }, label: 'Dilihan Middle #4' },
        { key: 'dil_mod_middle', o: { v: 5 }, label: 'Dilihan Middle #5' }
      ]
    },
    {
      family: 'Rich — Peristyle Impluvium Villas & Malqaf Factor Manors',
      keys: [
        { key: 'dil_mod_rich', o: { v: 0 }, label: 'Dilihan Rich #0' },
        { key: 'dil_mod_rich', o: { v: 1 }, label: 'Dilihan Rich #1' },
        { key: 'dil_mod_rich', o: { v: 2 }, label: 'Dilihan Rich #2' },
        { key: 'dil_mod_rich', o: { v: 3 }, label: 'Dilihan Rich #3' },
        { key: 'dil_mod_rich', o: { v: 4 }, label: 'Dilihan Rich #4' },
        { key: 'dil_mod_rich', o: { v: 5 }, label: 'Dilihan Rich #5' }
      ],
      gapAfter: 16
    },
    {
      family: 'Mixed Street — Dilihan & Iziz Vernacular (detailMix)',
      keys: [
        { key: 'vern_house_poor_c', label: 'Vernacular Poor C' },
        { key: 'dil_mod_poor', o: { v: 6, detailMix: DLM_CITY_MIX }, label: 'Dilihan Modular Poor (Mixed)' },
        { key: 'vern_house_mid_a', label: 'Vernacular Mid A' },
        { key: 'dil_mod_middle', o: { v: 6, detailMix: DLM_CITY_MIX }, label: 'Dilihan Modular Middle #6 (Mixed)' },
        { key: 'dil_mod_middle', o: { v: 7, detailMix: DLM_CITY_MIX }, label: 'Dilihan Modular Middle #7 (Mixed)' },
        { key: 'vern_house_rich_a', label: 'Vernacular Rich A' },
        { key: 'dil_mod_rich', o: { v: 6, detailMix: DLM_CITY_MIX }, label: 'Dilihan Modular Rich (Mixed)' }
      ]
    }
  ]
};
