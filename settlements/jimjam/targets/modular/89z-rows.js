// TARGET: modular — the Jimjam modular houses (python3 tools/build.py settlements/jimjam --modular; PLAN-MODULAR-HOUSES.md J1-J3).
// [G data]. JJMOD houses (88p) laid out by JJPLAN (88q) and drawn by 88r on the Vernacular's hollow bodies: a seeded street
// per ward (the lotus and avenue wards' chawls, yards, shophouses, towers and gallery houses; the havelis and villas; the
// kiln ward; the strand by the cove; the hanḍu farm belt), then the axes (every birth-reading, the three states, a chawl
// and a tower grown by edit). The houses are hollow, their rooms drawn and furnished (?interiors=0: solid).

VERN.interiors = typeof KratorInteriors !== 'undefined' && !/[?&]interiors=0\b/.test(location.search);

function jjmRow(key, list) { return list.map(function (o, i) { return { key: key, o: o, label: (o.label || key.replace('jj_mod_', '') + ' ' + (o.frame || '') + ' #' + (o.v | 0)) }; }); }
const SHEET = {
  title: 'Jimjam Modular Houses',
  build: 'jimjam-modular',
  ground: 'dirt',
  groundRepeat: 150,
  haze: 0.00055,
  gap: 6,
  owns: function (k) { return /^jj_mod_/.test(k); },
  panes: ['vWinClear', 'vWinLit'],
  budget: { showcase: { tris: 4200000, calls: 600 } },
  rows: [
    {
      family: 'Poor - chawls of the lotus and avenue wards (galleries, an outside stair, 3 to 8 households)',
      keys: jjmRow('jj_mod_poor', [0, 1, 2, 3].map(function (v) { return { v: v, frame: 'chawl', ward: 'lotus' }; }))
    },
    {
      family: 'Poor - yard houses under a vault or a terracotta dome',
      keys: jjmRow('jj_mod_poor', [0, 1, 2, 3].map(function (v) { return { v: v, frame: 'yard', ward: 'avenue' }; }))
    },
    {
      family: 'Middle - shophouses (arcades, a glazed shop front) and towers',
      keys: jjmRow('jj_mod_middle', [0, 1, 2].map(function (v) { return { v: v, frame: 'shophouse', ward: 'avenue' }; }))
        .concat(jjmRow('jj_mod_middle', [0, 1, 2].map(function (v) { return { v: v, frame: 'tower', ward: 'lotus' }; })))
    },
    {
      family: 'Middle - gallery houses round a small court',
      keys: jjmRow('jj_mod_middle', [0, 1, 2, 3].map(function (v) { return { v: v, frame: 'gallery', ward: 'lotus' }; }))
    },
    {
      family: 'Rich - havelis (four ranges round a court, jharokhas, a marble podium) and villas (a lotus tank, chhatris)',
      keys: jjmRow('jj_mod_rich', [0, 1, 2].map(function (v) { return { v: v, frame: 'haveli' }; }))
        .concat(jjmRow('jj_mod_rich', [0, 1].map(function (v) { return { v: v, frame: 'villa' }; }))),
      gapAfter: 10
    },
    {
      family: 'The kiln ward - potters, brickmakers and glassmakers',
      keys: jjmRow('jj_mod_poor', [0, 1, 2, 3].map(function (v) { return { v: v, frame: 'kiln', ward: 'kiln' }; }))
    },
    {
      family: 'The strand - net lofts, boat sheds and ghat steps by the cove',
      keys: jjmRow('jj_mod_poor', [0, 1].map(function (v) { return { v: v, frame: 'strand', ward: 'strand' }; }))
        .concat(jjmRow('jj_mod_middle', [0, 1].map(function (v) { return { v: v, frame: 'strand', ward: 'strand' }; })))
    },
    {
      family: 'The hanḍu farm belt - farmsteads with byre, threshing floor and granary',
      keys: jjmRow('jj_mod_poor', [0, 1].map(function (v) { return { v: v, frame: 'handu', ward: 'handu' }; }))
        .concat(jjmRow('jj_mod_middle', [0, 1].map(function (v) { return { v: v, frame: 'handu', ward: 'handu' }; })))
    },
    {
      family: 'The axes - one shophouse in each birth-reading and state; a chawl and a tower grown by a storey',
      keys: jjmRow('jj_mod_middle', ['rust', 'crown', 'ash', 'veil'].map(function (f) { return { v: 0, frame: 'shophouse', fired: f, label: 'fired ' + f }; }))
        .concat(jjmRow('jj_mod_poor', ['new', 'worn'].map(function (s) { return { v: 1, frame: 'chawl', state: s, label: s + ' chawl' }; })))
        .concat([{ key: 'jj_mod_poor', o: { v: 2, frame: 'chawl', storeys: 2, grow: 1 }, label: 'chawl grown a storey' },
          { key: 'jj_mod_middle', o: { v: 1, frame: 'tower', storeys: 3, grow: 1 }, label: 'tower grown a storey' }])
    }
  ]
};
