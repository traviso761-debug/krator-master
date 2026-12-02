// prefix: kor
/* ======================================================================
   kits/korona 10-kor-data.js ([G data] — pure engine-neutral data & 6-tone Hām parser)
   Sub-traditions, row ordering, 6-tone Hām whistle-groove parser (lore/tongues-of-krator.html:
   0 consonants, 0 alphabet letters — register, pitch contour, vowel cupules, nasal hook,
   sentence notch), centering offsets, and Voth-census KOR_TRADES mapping.
   ====================================================================== */

const KOR_SUBTRADITIONS = {
  tepui: {
    code: 'KT7',
    name: 'Tepui Quartzite & Liana (KT7 Rim/Mesa)',
    elev: '+1,500..+3,620 m',
    rule: '0 tribal iron/copper, 0 alphabet letters; carved 6-tone Hām resonance grooves'
  },
  hoar: {
    code: 'K7',
    name: 'Hoar-Table High-Altitude Cold-Turf (+3,825 m)',
    elev: '+3,825 m (0.99 atm)',
    rule: 'battered orthoquartzite berm walls, stone-weighted sphagnum cold-turf roofs, 0 fumarolic sulfur'
  },
  toad: {
    code: 'K4-K5',
    name: 'Inner-Lake Toad-Men Stilt & Reed Pile Architecture',
    elev: '-430..-382 m (1.60+ atm)',
    rule: 'grounded hardwood piles, amphibious ramps, bundled-reed vaults & Guided Silk-Trail canoe slips'
  },
  silkhead: {
    code: 'KH6',
    name: 'Silkhead Guild Entrepôt (Carved Stone, Timber & Non-Ferrous Bronze)',
    elev: '-122 m (1.60 atm)',
    rule: 'carved ashlar/quartzite, cedar/lacquer, spider-silk cordage & non-ferrous cast bronze (0 iron fasteners in sh_magnet_assay)'
  }
};

const KOR_ROWS = [
  {
    id: 'tepui',
    title: 'KT7 · Tepui Quartzite & Liana Rim/Mesa (0 metal, 6-tone Hām grooves)',
    keys: [
      'kor_tepui_house',
      'kor_tepui_longhouse',
      'kor_reagent_dryer',
      'kor_silk_span_anchor',
      'kor_hum_shrine',
      'kor_obsidian_knapping_shelter',
      'kor_lacefan_lantern_post'
    ]
  },
  {
    id: 'hoar',
    title: 'K7 · Hoar-Table High-Altitude Cold-Turf (+3,825 m)',
    keys: [
      'kor_hoar_lodge',
      'kor_hoar_storehouse',
      'kor_orchil_shed',
      'kor_peat_smokehouse'
    ]
  },
  {
    id: 'toad',
    title: 'K4/K5 · Inner-Lake Toad-Men Stilt & Reed Pile Architecture',
    keys: [
      'kor_toad_pile_hall',
      'kor_toad_stilt_hut',
      'kor_guide_canoe_stage',
      'kor_reed_fish_weir'
    ]
  },
  {
    id: 'silkhead',
    title: 'KH6 · Silkhead Guild Entrepôt (Non-Ferrous Bronze, Stone & Spider-Silk)',
    keys: [
      'sh_silk_loft',
      'sh_magnet_assay',
      'sh_potash_works',
      'sh_highway_customs_gate',
      'sh_spider_smudge_arbor'
    ]
  }
];

/* ----------------------------------------------------------------------
   Six-Tone Hām Resonance Groove Parser (lore/tongues-of-krator.html #hum)
   Carved as pure acoustic pitch geometry relative to the moss horizon line:
     Tones (6):
       1. HL (macron \u0304, ˥)  : High register (+1), Level (dy = 0)
       2. HR (acute  \u0301, ˧˥) : High register (+1), Rising (y0 < y1)
       3. HF (circ   \u0302, ˥˧) : High register (+1), Falling (y0 > y1)
       4. LL (unmarked,      ˩)  : Low register  (-1), Level (dy = 0)
       5. LR (caron  \u030c, ˩˧) : Low register  (-1), Rising (y0 < y1)
       6. LF (grave  \u0300, ˧˩) : Low register  (-1), Falling (y0 > y1)
     Vowel cupules (drilled dots above +1 or below -1 the groove, never letters):
       a -> [], e -> [[0.5, +1]], i -> [[0.3, +1], [0.7, +1]],
       o -> [[0.5, -1]], u -> [[0.3, -1], [0.7, -1]]
     Closing nasal (m/n) -> downward-curling terminal hook; sentence end -> vertical notch.
   ---------------------------------------------------------------------- */
const KOR_HAM_MK = {
  '\u0304': ['H', 'L', 'HL'],
  '\u0301': ['H', 'R', 'HR'],
  '\u0302': ['H', 'F', 'HF'],
  '\u030c': ['L', 'R', 'LR'],
  '\u0300': ['L', 'F', 'LF']
};
const KOR_HAM_DOTS = {
  a: [],
  e: [[0.5, 1]],
  i: [[0.3, 1], [0.7, 1]],
  o: [[0.5, -1]],
  u: [[0.3, -1], [0.7, -1]]
};

function korHamParse(text) {
  const s = String(text == null ? '' : text).normalize('NFD').toLowerCase().trim();
  const words = s.split(/\s+/).filter(Boolean);
  const items = [];
  let tonesSeen = {};
  const rx = /([ptkmnshlwy]?)([aeiou])([\u0300-\u030f]?)([iu](?![\u0300-\u030f]))?([mn](?![aeiou]))?/g;
  for (let wi = 0; wi < words.length; wi++) {
    const parts = words[wi].split('-');
    for (let pi = 0; pi < parts.length; pi++) {
      const part = parts[pi];
      const core = part.replace(/[.!?,;:]/g, '');
      rx.lastIndex = 0;
      let m;
      while ((m = rx.exec(core))) {
        if (!m[0]) { rx.lastIndex++; continue; }
        const t = KOR_HAM_MK[m[3]] || ['L', 'L', 'LL'];
        const regY = t[0] === 'H' ? 0.24 : -0.22;
        const dy = t[1] === 'R' ? 0.13 : t[1] === 'F' ? -0.13 : 0.0;
        const dots = (KOR_HAM_DOTS[m[2]] || []).slice();
        if (m[4] === 'i') dots.push([0.88, 1]);
        else if (m[4] === 'u') dots.push([0.88, -1]);
        tonesSeen[t[2]] = (tonesSeen[t[2]] || 0) + 1;
        items.push({
          kind: 'syll',
          reg: t[0],
          con: t[1],
          tone: t[2],
          vowel: m[2],
          nasal: !!m[5],
          y0: +(regY - dy).toFixed(4),
          y1: +(regY + dy).toFixed(4),
          dots: dots
        });
      }
      if (/[.!?]/.test(part)) items.push({ kind: 'stop' });
      else if (/[,;:]/.test(part)) items.push({ kind: 'pause' });
    }
    if (wi < words.length - 1 && (!items.length || items[items.length - 1].kind === 'syll')) {
      items.push({ kind: 'gap' });
    }
  }
  if (!items.length || items[items.length - 1].kind !== 'stop') items.push({ kind: 'stop' });
  return { items: items, tones: tonesSeen };
}

/* Per-variant footprint recentering offsets [cx, cz] so every build sits dead-centered at (0, 0) */
const KOR_CENTRE = {
  kor_tepui_house: [[0, 0.1], [0, 0.19]],
  kor_tepui_longhouse: [[0, 0.08], [0, 0.08]],
  kor_reagent_dryer: [[0, 0.2], [0, 0.2]],
  kor_silk_span_anchor: [[0, 0.32], [0, 0.32]],
  kor_hum_shrine: [[0, 0.19], [0, 0.2]],
  kor_obsidian_knapping_shelter: [[0, 0.32], [0, 0.32]],
  kor_hoar_lodge: [null, [0, 0.18]],
  kor_hoar_storehouse: [[0, 0.13], [0, 0.13]],
  kor_orchil_shed: [[0, 0.25], [0, 0.25]],
  kor_peat_smokehouse: [[0, 0.24], [0, 0.24]],
  kor_toad_pile_hall: [[0, 0.56], [0, 0.76]],
  kor_toad_stilt_hut: [[0, 0.82], [0.25, 0.82]],
  kor_guide_canoe_stage: [[0, 0.12], [0, 0.12]],
  kor_reed_fish_weir: [[0, -0.25], [0, -0.07]],
  sh_silk_loft: [[0.13, 0.05], [0.13, 0.05]],
  sh_magnet_assay: [[0, 0.49], [0, 0.49]],
  sh_potash_works: [[0, 0.29], [0, 0.29]],
  sh_highway_customs_gate: [[0, -0.2], [0, -0.2]],
  sh_spider_smudge_arbor: [[0, 0.34], [0, 0.35]]
};

/* Voth-census 44-trade mapping across KT7, K7, K4/K5 and KH6 Silkhead */
const KOR_TRADES = [
  { trade: 'bakers', keys: ['kor_hoar_lodge', 'kor_tepui_longhouse'], note: 'frostoat griddle-hearths and clan manioc/taro baking stones' },
  { trade: 'butchers', keys: ['kor_peat_smokehouse'], note: 'black-peat meat & lake-fish curing house' },
  { trade: 'weavers and dyers', keys: ['sh_silk_loft', 'kor_orchil_shed'], note: 'Silkhead spider-silk reeling lofts and K7 orchil lichen dye vats' },
  { trade: 'brewers', keys: ['kor_toad_pile_hall', 'kor_hoar_lodge'], note: 'fermented palm/taro croak-hall vats and cloudberry/bistort mashes' },
  { trade: 'tanners', keys: ['kor_peat_smokehouse'], note: 'peat-smoke & bark-tannin hide curing' },
  { trade: 'shipwrights and boatbuilders', keys: ['kor_guide_canoe_stage'], note: 'Toad-Men reed-lashed dugout & bundle-canoe slipways' },
  { trade: 'innkeepers and grooms', keys: ['sh_highway_customs_gate', 'kor_hoar_lodge'], note: 'Imperial Highway caravan staging court and Guided Silk-Trail way-lodges' },
  { trade: 'town guard', keys: ['sh_highway_customs_gate', 'kor_silk_span_anchor'], note: 'Silkhead guild-watch bastions and gorge-span guard anchors' },
  { trade: 'coast guard', keys: ['kor_guide_canoe_stage'], note: 'inner-ring trench-lake and Hām-Tsēk spillway pilot watches' },
  { trade: 'temple priests and servants', keys: ['kor_hum_shrine'], note: 'keepers of the six-tone Hām resonance steles' },
  { trade: 'shrine keepers', keys: ['kor_hum_shrine', 'kor_lacefan_lantern_post'], note: 'mesa-lip whistle shrines and bioluminescent way-posts' },
  { trade: 'shopkeepers and assistants', keys: ['sh_silk_loft', 'sh_potash_works'], note: 'Silkhead bale factors and alkali/salt chandlers' },
  { trade: 'smiths and craftsmen', keys: ['kor_obsidian_knapping_shelter', 'sh_magnet_assay'], note: 'KT7 has 0 metal (obsidian blade knappers); KH6 casts non-ferrous bronze scales & fittings' },
  { trade: 'innkeepers and servers', keys: ['kor_toad_pile_hall', 'kor_tepui_longhouse'], note: 'communal pile-halls and clan guest hearths' },
  { trade: 'porters and warehousemen', keys: ['kor_silk_span_anchor', 'kor_hoar_storehouse', 'sh_silk_loft'], note: '560 m cliff silk-winch hoists, Hoar-Table pack larders, and bonded silk godowns' },
  { trade: 'industrial workers', keys: ['sh_potash_works', 'kor_reagent_dryer'], note: 'potash/alkali boiling pans and pitcher-enzyme reagent dryers' },
  { trade: 'power-house stokers and engineers', na: 'Korona & Silkhead run zero electrical power-houses; hoists work by hand-capstan & counterweight and pans burn driftwood or black peat' },
  { trade: 'household service', keys: ['kor_tepui_house', 'kor_tepui_longhouse', 'kor_toad_stilt_hut'] },
  { trade: 'soldiers', keys: ['sh_highway_customs_gate'], note: 'Silkhead Guild-Guards escorting the Shell <-> Silkhead highway convoys' },
  { trade: 'teachers and scholars', keys: ['sh_magnet_assay', 'kor_hum_shrine'], note: 'lodestone compass assay masters and Hām six-tone whistle cantors' },
  { trade: 'guild officers and clerks', keys: ['sh_silk_loft', 'sh_magnet_assay', 'sh_highway_customs_gate'], note: 'Chartered Silkhead Guild-Burghers, weigh-masters and magnet assayers' },
  { trade: 'customs officers and clerks', keys: ['sh_highway_customs_gate'], note: 'Imperial Highway 4% safe-conduct & bale-weighing gatehouse' },
  { trade: 'healers and nurses', keys: ['kor_reagent_dryer'], note: 'tepui sundew/pitcher enzymatic salves and snow-lotus apothecaries' },
  { trade: 'priests and undertakers', keys: ['kor_hum_shrine'], note: 'sky-lip resonance rites' },
  { trade: 'lighthouse keepers', keys: ['kor_lacefan_lantern_post', 'kor_guide_canoe_stage'], note: 'fog-belt lace-pitcher & oiled-silk mist beacons along gorge rims and lake channels' },
  { trade: 'dockers and stevedores', keys: ['kor_guide_canoe_stage', 'kor_silk_span_anchor'], note: 'lake-barge canoe stages and cliff-rim basket-hoist landings' },
  { trade: 'river bargemen and quay hands', keys: ['kor_guide_canoe_stage'], note: 'Toad-Men river-pilots on Ràv Rìv, Hau-Kē and Tōng-Hām' },
  { trade: 'fishers', keys: ['kor_reed_fish_weir', 'kor_toad_stilt_hut'], note: 'inner-lake wattled reed funnel weirs and basket traps' },
  { trade: 'market traders', keys: ['sh_silk_loft', 'sh_highway_customs_gate'], note: 'Silkhead silk, cordage, potash and magnet entrepôt exchange' },
  { trade: 'farmhands and ploughmen', keys: ['kor_tepui_house', 'kor_hoar_lodge'], note: 'ring-valley taro/rice plots and Hoar-Table frostoat/helix-bean beds' },
  { trade: 'chinampa growers', keys: ['kor_toad_stilt_hut', 'kor_toad_pile_hall'], note: 'inner-lake floating reed-mat taro & wild-rice gardens' },
  { trade: 'orchardmen', keys: ['kor_tepui_house', 'sh_spider_smudge_arbor'], note: 'breadfruit/tamarillo ledges and tended cedar/willow spider-silk arbors' },
  { trade: 'miners', keys: ['sh_potash_works', 'sh_magnet_assay'], note: 'evaporite halite/potash/alkali pan diggers and Ham-Tsek lodestone panners' },
  { trade: 'quarrymen and masons', keys: ['kor_obsidian_knapping_shelter', 'kor_tepui_house'], note: 'pancake-dome obsidian quarriers and orthoquartzite block splitters' },
  { trade: 'granary keepers and millers', keys: ['kor_hoar_storehouse'], note: 'cold-turf frostoat & dried tuber storehouses' },
  { trade: 'beetle herders', keys: ['sh_spider_smudge_arbor'], note: 'live Arachneapolita sericifera colonial spider-silk smudge-tenders' },
  { trade: 'dairymen', na: 'dense-air pitcher trenches and sheer tepuis keep no dairy cattle; protein comes from inner-lake fisheries and floodplain fowl' },
  { trade: 'swineherds and duck keepers', keys: ['kor_toad_stilt_hut', 'kor_reed_fish_weir'], note: 'waterfowl pens and reed-margin fish ponds' },
  { trade: 'mushroom growers', keys: ['kor_reagent_dryer', 'kor_orchil_shed'], note: 'carnivorous bog-flora reagents and high-table orchil/circlelichen crusts' },
  { trade: 'envoys and embassy staff', keys: ['sh_highway_customs_gate', 'kor_tepui_longhouse'], note: 'Shell auxilia/convoy treaty factors and clan whistle-truces' },
  { trade: 'ferrymen', keys: ['kor_guide_canoe_stage', 'kor_silk_span_anchor'], note: 'Sīng-Hām / inner-lake ferries and wild-silk gorge basket spans' },
  { trade: 'elephant bug handlers and station hands', keys: ['sh_highway_customs_gate', 'kor_hoar_storehouse'], note: 'Guided Silk-Trail human/Toad-Men pack-relays and Highway mule convoys' },
  { trade: 'monks and lay brothers', keys: ['kor_hum_shrine'], note: 'cliff-lip whistle ascetics tending the resonance grooves' },
  { trade: 'palace and canton staffs', keys: ['sh_silk_loft', 'kor_toad_pile_hall', 'kor_tepui_longhouse'], note: 'Silkhead Guild-Hall syndics, Toad-Men pile elders, and tepui clan-chiefs' }
];
