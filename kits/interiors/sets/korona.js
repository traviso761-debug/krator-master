/* ======================== Interior set: Korona Tribes & Silkhead Entrepot (kits/korona) ========================
   All 24 building definitions of the Korona plateau/trench tribes (KT7, K4/K5 Toad-Men, K7 Hoar-Table)
   and the Silkhead (KH6) guild entrepot:
     - Tepui Quartzite & Liana Dwellings / Works (9): kor_tepui_house, kor_tepui_longhouse, kor_tepui_elder_hall,
       kor_reagent_dryer, kor_obsidian_knapper, kor_numbthorn_shed, kor_hum_shrine, kor_silk_span_anchor,
       kor_carnivore_milking_pen (skip)
     - K7 Hoar-Table Cold-Turf (+3,825 m) Lodges (4): kor_hoar_lodge, kor_hoar_peat_store, kor_orchil_shed,
       kor_hoar_cairn_watch (skip)
     - K4/K5 Toad-Men Inner-Lake Stilt & Reed Halls (4): kor_toad_pile_hall, kor_toad_reed_hut,
       kor_toad_spawning_bower, kor_guide_canoe_stage
     - Silkhead (KH6) Guild Entrepot & Gorge Winch Works (7): sh_silk_loft, sh_reeling_hall, sh_magnet_assay,
       sh_potash_works, sh_factor_house, sh_pack_winch_house, sh_highway_customs_gate
   Cultural laws:
     - Korona tribal ('korona'): 0 local iron/copper, 0 alphabetic script (6-tone Ham contour grooves only),
       living bioluminescent lacefan/monkeycup lamps, wild-silk basket couches, quartzite stormpod/peat hearths.
     - Silkhead guild ('silkhead'): red/black lacquer, tin-bronze bearings, lodestone compasses, potash pans & gossamer reels.
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect;
  const R3 = function (v) { return Math.round(v * 1000) / 1000; };
  const STEEP = { w: 0.88, riser: 0.2, tread: 0.22 };

  IX.sets.add({ set: 'korona', title: 'Korona: Tepui Quartzite Tribes, Hoar-Table Lodges, Toad-Men Pile Halls and the Silkhead Guild', culture: 'korona', items: [
    /* ==================== TEPUI QUARTZITE & LIANA TRIBES (KT7) ==================== */
    { key: 'kor_tepui_house', name: 'Tepui quartzite and braided-liana house', culture: 'korona', wealth: 0.45, types: ['dwelling-single'], lot: [9.6, 8.8],
      bodies: [{ id: 'house', poly: rect(8.2, 7.2), y: 0.35, levels: [{ h: 3.1 }], wall: 0.34, roof: 'hip', pitch: 0.55,
        doors: [{ at: [0, 3.6], w: 1.2, swing: 'none' }], program: ['kor_tepui_cottage'] }],
      note: 'coursed pink-quartzite and cointree-timber tepui dwelling lit by living lacefan lanterns (0 metal)' },
    { key: 'kor_tepui_longhouse', name: 'Tepui lineage liana-truss longhouse', culture: 'korona', wealth: 0.55, types: ['dwelling-multi'], units: 2, lot: [16.4, 9.6],
      bodies: [{ id: 'longhouse', poly: rect(14.8, 8.0), y: 0.4, levels: [{ h: 3.4 }], wall: 0.34, roof: 'hip', pitch: 0.58,
        doors: [{ at: [-3.6, 4.0], w: 1.3, swing: 'none' }, { at: [3.6, 4.0], w: 1.3, swing: 'none' }],
        program: ['kor_tepui_cottage', 'kor_tepui_cottage'] }],
      note: 'two-hearth tepui clan longhouse slung with wild-silk basket couches under a steep palm-and-fern thatch roof (units = 2)' },
    { key: 'kor_tepui_elder_hall', name: 'Tepui whistler-elder moot hall', culture: 'korona', wealth: 0.8, types: ['civic', 'dwelling-single'], lot: [15.2, 13.6],
      bodies: [{ id: 'moot-hall', poly: rect(13.6, 11.8), y: 0.5, levels: [{ h: 4.0 }], wall: 0.38, roof: 'hip', pitch: 0.55,
        doors: [{ at: [0, 5.9], w: 1.8, swing: 'none' }], program: ['audience', 'kor_tepui_cottage'] }],
      note: 'high-crowned quartzite moot hall with acoustic whistle-throne, 6-tone Ham contour steles and elder household' },
    { key: 'kor_reagent_dryer', name: 'Rainbowfan and botanical reagent drying pavilion', culture: 'korona', wealth: 0.5, types: ['industry', 'shop'], residence: false, lot: [11.4, 8.6],
      bodies: [{ id: 'dryer', poly: rect(9.8, 7.2), y: 0.45, levels: [{ h: 3.2 }], wall: 0.26, roof: 'gable', pitch: 0.5,
        doors: [{ at: [0, 3.6], w: 2.0, swing: 'none' }], program: ['workshop', 'store'] }],
      note: 'raised cross-ventilated cointree pavilion racked with iridescent rainbowfan fronds and stormpod baskets' },
    { key: 'kor_obsidian_knapper', name: 'Tepui black-obsidian macuahuitl and blade knappery', culture: 'korona', wealth: 0.48, types: ['industry', 'shop'], residence: false, lot: [9.8, 8.2],
      bodies: [{ id: 'knappery', poly: rect(8.4, 6.8), y: 0.3, levels: [{ h: 3.0 }], wall: 0.3, roof: 'gable', pitch: 0.45,
        doors: [{ at: [0, 3.4], w: 1.6, swing: 'none' }], program: ['workshop'] }],
      note: 'zero-metal lithic workshop where volcanic glass blades are pressure-flaked with antler tines on leather lap-pads' },
    { key: 'kor_numbthorn_shed', name: 'Hell-Trench numbthorn and pitcher-enzyme milking shed', culture: 'korona', wealth: 0.52, types: ['industry'], residence: false, lot: [10.8, 8.6],
      bodies: [{ id: 'milking-shed', poly: rect(9.2, 7.2), y: 0.35, levels: [{ h: 3.1 }], wall: 0.28, roof: 'gable', pitch: 0.5,
        doors: [{ at: [0, 3.6], w: 1.8, swing: 'none' }], program: ['workshop', 'store'] }],
      note: 'lashed cointree laboratory extracting numbthorn sap and digestive pitcher enzymes into stoppered gourds' },
    { key: 'kor_hum_shrine', name: 'Tepui-lip 6-tone Ham wind-resonance shrine', culture: 'korona', wealth: 0.76, types: ['religious'], residence: false, lot: [10.6, 10.6],
      rooms: [{ id: 'shrine', kind: 'shrine', poly: SH.circle(3.9, 12), y: 0.45, h: 3.6,
        doors: [{ at: [0, R3(3.9 * Math.cos(Math.PI / 12))], w: 1.8, swing: 'none' }] }],
      note: 'circular quartzite wind-lip sanctuary set with slotted 6-tone Ham contour steles that hum in the chasm updraught' },
    { key: 'kor_silk_span_anchor', name: 'Chasm spider-silk suspension bridge anchor house', culture: 'korona', wealth: 0.5, types: ['infrastructure'], residence: false, lot: [11.2, 9.4],
      bodies: [{ id: 'anchor-house', poly: rect(8.8, 6.8, 0, -0.8), y: 0.4, levels: [{ h: 3.1 }], wall: 0.4, roof: 'flat',
        doors: [{ at: [0, 2.6], w: 1.5, swing: 'none' }], program: ['guard', 'store'] }],
      note: 'heavy quartzite bollard and rigger shelter anchoring braided Golden-Cable spider-silk chasm hawsers' },
    { key: 'kor_carnivore_milking_pen', name: 'Staked carnivore-pitcher lure enclosure', culture: 'korona', types: ['farm', 'industry'], lot: [12.8, 11.4],
      skip: 'open staked safety ring around living Man-Eater pitcher plants: hazardous outdoor botanical enclosure' },

    /* ==================== K7 HOAR-TABLE COLD-TURF CLANS (+3,825 m) ==================== */
    { key: 'kor_hoar_lodge', name: 'Hoar-Table sunken quartzite and cryo-turf winter lodge', culture: 'korona', wealth: 0.44, types: ['dwelling-single'], lot: [10.4, 9.8],
      bodies: [{ id: 'lodge', poly: rect(8.8, 8.2), y: 0.15, levels: [{ h: 2.8 }], wall: 0.48, roof: 'hip', pitch: 0.35, windows: false,
        doors: [{ at: [0, 4.1], w: 1.05, swing: 'none' }], program: ['kor_tepui_cottage'] }],
      note: 'thick turf-banked quartzite winter lodge at +3,825 m heated by an enclosed peat-slab stove (0 metal)' },
    { key: 'kor_hoar_peat_store', name: 'Hoar-Table corbelled peat and frost-tuber storehouse', culture: 'korona', wealth: 0.4, types: ['farm', 'infrastructure'], residence: false, lot: [8.4, 7.6],
      bodies: [{ id: 'peat-store', poly: rect(7.2, 6.4), y: 0.2, levels: [{ h: 2.7 }], wall: 0.44, roof: 'flat', windows: false,
        doors: [{ at: [0, 3.2], w: 1.1, swing: 'none' }], program: ['store'] }],
      note: 'earth-bermed cold store stacked with cut Hoar-Table peat bricks and dried stormpod provisions' },
    { key: 'kor_orchil_shed', name: 'Hoar-Table violet orchil-lichen steeping shed', culture: 'korona', wealth: 0.52, types: ['industry', 'shop'], residence: false, lot: [10.6, 8.4],
      bodies: [{ id: 'orchil-shed', poly: rect(9.2, 7.0), y: 0.25, levels: [{ h: 2.9 }], wall: 0.38, roof: 'gable', pitch: 0.4,
        doors: [{ at: [0, 3.5], w: 1.5, swing: 'none' }], program: ['workshop', 'store'] }],
      note: 'quartzite-basin dye shed fermenting high-table crustose lichens into royal orchil-purple silk dye' },
    { key: 'kor_hoar_cairn_watch', name: 'Hoar-Table wind-whistle stone beacon cairn', culture: 'korona', types: ['infrastructure'], lot: [5.4, 5.4],
      skip: 'solid dry-quartzite acoustic wind-cairn on the frozen plateau rim: outdoor landmark' },

    /* ==================== K4/K5 TOAD-MEN STILT & REED PILE-HALLS ==================== */
    { key: 'kor_toad_pile_hall', name: 'Toad-Men inner-lake cointree stilt pile-hall', culture: 'korona', wealth: 0.55, types: ['dwelling-multi', 'civic'], units: 2, lot: [15.6, 12.4],
      bodies: [{ id: 'pile-hall', poly: rect(13.8, 10.4), y: 1.35, levels: [{ h: 3.4 }], wall: 0.24, roof: 'hip', pitch: 0.55,
        doors: [{ at: [-3.2, 5.2], w: 1.4, swing: 'none' }, { at: [3.2, 5.2], w: 1.4, swing: 'none' }],
        program: ['kor_tepui_cottage', 'kor_tepui_cottage'] }],
      note: 'elevated cointree-pile lake hall floored with buoyant rush mats above the tepui crater marsh (units = 2)' },
    { key: 'kor_toad_reed_hut', name: 'Toad-Men woven lake-rush stilt dwelling', culture: 'korona', wealth: 0.4, types: ['dwelling-single'], lot: [8.8, 8.4],
      rooms: [{ id: 'hut', kind: 'kor_tepui_cottage', poly: SH.circle(3.3, 12), y: 1.1, h: 3.0,
        doors: [{ at: [0, R3(3.3 * Math.cos(Math.PI / 12))], w: 1.1, swing: 'none' }] }],
      note: 'round woven-rush stilt house on a cointree pile deck' },
    { key: 'kor_toad_spawning_bower', name: 'Toad-Men sheltered reed-mat spawning and chorus bower', culture: 'korona', wealth: 0.62, types: ['religious', 'civic'], residence: false, lot: [11.8, 10.8],
      rooms: [{ id: 'bower', kind: 'shrine', poly: SH.circle(4.1, 12), y: 0.65, h: 3.3,
        doors: [{ at: [0, R3(4.1 * Math.cos(Math.PI / 12))], w: 1.8, swing: 'none' }] }],
      note: 'domed lake-rush sanctuary lined with spawning mats and lacefan lanterns for clan throat-chorus rites' },
    { key: 'kor_guide_canoe_stage', name: 'Toad-Men silk-trail reed-skiff landing and guide stage', culture: 'korona', wealth: 0.48, types: ['infrastructure', 'shop'], residence: false, lot: [13.4, 10.2],
      bodies: [{ id: 'stage', poly: rect(9.6, 6.6, 0, -1.2), y: 0.95, levels: [{ h: 3.0 }], wall: 0.24, roof: 'gable', pitch: 0.45,
        doors: [{ at: [0, 2.1], w: 2.0, swing: 'none' }], program: ['shop', 'store'] }],
      note: 'pile-supported boatmen stage and reagent barter shed behind the reed-canoe mooring ramp' },

    /* ==================== SILKHEAD (KH6) GUILD ENTREPOT ==================== */
    { key: 'sh_silk_loft', name: 'Silkhead two-storey gossamer-sorting loft and factor house', culture: 'silkhead', wealth: 0.72, types: ['dwelling-single', 'industry', 'shop'], lot: [15.4, 12.6],
      bodies: [{ id: 'silk-loft', poly: rect(13.8, 11.0), y: 0.45, levels: [{ h: 3.4 }, { h: 3.2 }], wall: 0.36, roof: 'gable', pitch: 0.42, stair: STEEP,
        doors: [{ at: [-2.4, 5.5], w: 1.6 }, { at: [3.2, 5.5], w: 1.1 }],
        program: [['sh_assay', 'shop'], ['living', 'bedroom']] }],
      note: 'lacquer-and-masonry Silkhead guild house with ground gossamer grading floor and factor residence above' },
    { key: 'sh_reeling_hall', name: 'Silkhead spider-arbor cocoon steeping and reeling hall', culture: 'silkhead', wealth: 0.65, types: ['industry'], residence: false, lot: [17.6, 12.2],
      bodies: [{ id: 'reeling-hall', poly: rect(16.0, 10.6), y: 0.35, levels: [{ h: 3.6 }], wall: 0.34, roof: 'gable', pitch: 0.45,
        doors: [{ at: [-3.4, 5.3], w: 1.8 }, { at: [3.4, 5.3], w: 1.8 }], program: ['workshop', 'sh_assay'] }],
      note: 'long ventilated reeling hall of celadon steeping basins, bronze-bearing treadle reels and calm-spider smudge pots' },
    { key: 'sh_magnet_assay', name: 'Ham-Tsek non-ferrous lodestone and compass assay house', culture: 'silkhead', wealth: 0.78, types: ['civic', 'industry', 'shop'], residence: false, lot: [13.2, 11.4],
      bodies: [{ id: 'assay', poly: rect(11.6, 9.8), y: 0.45, levels: [{ h: 3.5 }, { h: 3.0 }], wall: 0.38, roof: 'flat', stair: STEEP,
        doors: [{ at: [0, 4.9], w: 1.5 }], program: [['sh_assay', 'workshop'], ['study', 'store']] }],
      note: 'zero-iron dolomite and rosewood assay hall calibrating Silkhead lodestone pendulums and bronze azimuth rings' },
    { key: 'sh_potash_works', name: 'Silkhead dolomite potash-lye degumming works', culture: 'silkhead', wealth: 0.55, types: ['industry'], residence: false, lot: [14.8, 11.6],
      bodies: [{ id: 'potash', poly: rect(13.2, 9.8), y: 0.3, levels: [{ h: 3.4 }], wall: 0.36, roof: 'gable', pitch: 0.4,
        doors: [{ at: [0, 4.9], w: 2.0, swing: 'none' }], program: ['workshop', 'store'] }],
      note: 'tin-bronze evaporator pan furnace house boiling wood-ash potash lye to degum raw spider silk' },
    { key: 'sh_factor_house', name: 'Silkhead High Syndic lacquer-and-gilt factor residence', culture: 'silkhead', wealth: 0.86, types: ['dwelling-single', 'civic'], lot: [16.8, 14.4],
      bodies: [{ id: 'factor-house', poly: rect(15.0, 12.6), y: 0.55, levels: [{ h: 3.6 }, { h: 3.2 }], wall: 0.38, roof: 'hip', pitch: 0.42, stair: STEEP,
        doors: [{ at: [0, 6.3], w: 1.6 }], program: [['audience', 'sh_assay', 'kitchen'], ['living', 'bedroom', 'study']] }],
      note: 'grand Silkhead guild-factor mansion furnished with gossamer-canopy divans, backlighted silk tables and abacus desks' },
    { key: 'sh_pack_winch_house', name: 'Gorge-rim spider-silk basket capstan and bonded store', culture: 'silkhead', wealth: 0.62, types: ['infrastructure', 'industry'], residence: false, lot: [14.4, 12.0],
      bodies: [{ id: 'winch-store', poly: rect(12.4, 9.2, 0, -1.0), y: 0.4, levels: [{ h: 3.5 }], wall: 0.38, roof: 'gable', pitch: 0.4,
        doors: [{ at: [0, 3.6], w: 2.2, swing: 'none' }], program: ['sh_assay', 'store'] }],
      note: 'bonded cliff-head warehouse behind the gorge cargo winch, stacked with rattan silk-hoist baskets' },
    { key: 'sh_highway_customs_gate', name: 'Broken-Stair Silkhead highway customs gatehouse', culture: 'silkhead', wealth: 0.74, types: ['military', 'civic', 'market'], residence: false, lot: [18.6, 14.8],
      bodies: [
        { id: 'west-toll', poly: rect(6.2, 11.8, -5.8, 0), y: 0.4, levels: [{ h: 3.4 }, { h: 3.0 }], wall: 0.42, roof: 'hip', pitch: 0.4, stair: STEEP,
          doors: [{ at: [-2.7, 0], w: 1.3 }], program: [['sh_assay', 'shop'], ['study', 'store']] },
        { id: 'east-warden', poly: rect(6.2, 11.8, 5.8, 0), y: 0.4, levels: [{ h: 3.4 }, { h: 3.0 }], wall: 0.42, roof: 'hip', pitch: 0.4, stair: STEEP,
          doors: [{ at: [2.7, 0], w: 1.3 }], program: [['guard', 'armoury'], ['barracks']] }],
      note: 'twin guild customs towers astride the Broken-Stair trade road: silk-tariff tally office on the west, highway wardens on the east' },
    { key: 'sh_caravan_inn', name: 'Silkhead gorge-head merchant serai and tea house', culture: 'silkhead', wealth: 0.68, types: ['inn', 'tavern'], residence: false, lot: [20.4, 18.2],
      bodies: [
        { id: 'inn-hall', poly: rect(18.4, 7.2, 0, -4.6), y: 0.4, levels: [{ h: 3.4 }, { h: 3.0 }], wall: 0.38, roof: 'gable', pitch: 0.42, stair: STEEP,
          doors: [{ at: [-3.6, -1.0], w: 1.5 }, { at: [3.6, -1.0], w: 1.3 }], program: [['tavern', 'kitchen', 'store'], ['dormitory', 'dormitory']] },
        { id: 'pack-wing', poly: rect(6.0, 8.8, -6.2, 4.0), y: 0.3, levels: [{ h: 3.2 }], wall: 0.34, roof: 'flat',
          doors: [{ at: [-3.2, 4.0], w: 1.8, swing: 'none' }], program: ['store'] }],
      note: 'sheltered entrepot inn where lowland factors and Toad-Men trail guides exchange gossamer bales and lodestones' }
  ] });
})(KratorInteriors);
