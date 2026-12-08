/* ======================== Interior set: Oidong (the Order of Historians' houses) ========================
   The rooms the Order of Historians keeps at Longsong in the Oidong valley and in its chapterhouses abroad, furnished
   from the catalog's Oidong culture (kits/catalog/krator-master-furniture-oidong.js, ported 2026-12-07 from the
   Godot builders godot/tools/build_longsong_*.py): the whisper cell (the salvaged radio console, the cipher triage
   desk, the anomaly meter), the scriptorium, the map room (the Krator map table), the chrono-artisans' workshop, the
   shrine hall (the butter-lamp altar, the incense brazier, the debate carpet and bell, the tribute standards), the
   wardens' lodge (the sparring post, the polearm rack) and the customs house.
   NO BUILDING KIT DRAWS THESE YET: Longsong (settlements/longsong) plans its own rooms (src/40c-ls-rooms.js) and the
   chapterhouses are core/hall's (PLAN-CHAPTERHOUSES.md). These items are plain rectangular shells sized for the
   pieces, so the sets sheet places, audits and walks every Oidong piece; a kit that builds the Order's houses
   replaces each item's bodies with its own walls and keeps the programmes.
   Local frame: origin at the plot centre on the ground, +x right, +z front (the door), metres.
   Furniture culture: 'oidong' (its chain: 'order', 'xanadu', 'qiblai', 'yuni-court', 'generic'; src/30-programs.js),
   room kinds oi_whisper_cell, oi_scriptorium, oi_map_room, oi_chrono_works, oi_wardens_hall (src/30-programs.js).
   ====================================================================== */
(function (IX) {
  'use strict';
  if (!IX || !IX.sets || IX.sets.byName.oidong) return;
  const SH = IX.sets.shape, rect = SH.rect;
  const HOUSE = 0.72, CIV = ['civic'], REL = ['civic', 'religious'];
  const STAIR = { w: 1.0, riser: 0.19, tread: 0.26 };

  IX.sets.add({ set: 'oidong', title: 'Oidong: the Order of Historians\' houses (Longsong and the chapterhouses)', culture: 'oidong', items: [
    { key: 'oi_signal_house', name: 'Signal house (the whisper cell, its cipher room and the record store)', wealth: HOUSE, types: CIV, residence: false, lot: [12, 11],
      bodies: [{ id: 'house', poly: rect(10.4, 9.2), y: 0.45, levels: [{ h: 3.4 }], wall: 0.5, roof: 'flat', windows: false,
        doors: [{ at: [-2.6, 4.6], w: 1.0 }], program: [['oi_whisper_cell', 'study', 'store']] }],
      note: 'thick windowless walls; the radio console, the cipher desk and the anomaly meter share the cell (core/hall PLAN-CHAPTERHOUSES: the whisper cell)' },
    { key: 'oi_scriptorium', name: 'Scriptorium and library range', wealth: HOUSE, types: CIV, residence: false, lot: [18, 12],
      bodies: [{ id: 'range', poly: rect(16.4, 10.2), y: 0.5, levels: [{ h: 3.6 }, { h: 3.2 }], wall: 0.45, roof: 'flat', stair: STAIR,
        doors: [{ at: [0, 5.1], w: 1.4 }], program: [['oi_scriptorium', 'library'], ['oi_scriptorium', 'study']] }],
      note: 'copying benches on both floors, the pecha stacks beside them' },
    { key: 'oi_map_house', name: 'Map house (the Krator map table under the lantern)', wealth: 0.8, types: CIV, residence: false, lot: [14, 12],
      bodies: [{ id: 'hall', poly: rect(12.4, 10.4), y: 0.6, levels: [{ h: 4.4 }], wall: 0.5, roof: 'flat',
        doors: [{ at: [0, 5.2], w: 1.6 }], program: [['oi_map_room', 'antechamber']] }],
      note: 'one tall room round the 4.8 m table, an antechamber at the door' },
    { key: 'oi_chrono_workshop', name: 'Chrono-artisans\' workshop', wealth: HOUSE, types: ['civic', 'industry'], residence: false, lot: [12, 10],
      bodies: [{ id: 'shop', poly: rect(10.8, 8.4), y: 0.35, levels: [{ h: 3.4 }], wall: 0.4, roof: 'flat',
        doors: [{ at: [2.4, 4.2], w: 1.2 }], program: [['oi_chrono_works', 'store']] }],
      note: 'the mandrel-lathe bench, a procrastinator in its cradle, the parts store' },
    { key: 'oi_shrine_hall', name: 'Lamp shrine and debating hall', wealth: 0.8, types: REL, residence: false, lot: [16, 14],
      bodies: [{ id: 'hall', poly: rect(14.4, 12.4), y: 0.8, levels: [{ h: 4.6 }], wall: 0.55, roof: 'flat',
        doors: [{ at: [0, 6.2], w: 2.0 }], program: [['shrine', 'hall']] }],
      note: 'the butter-lamp altar and the incense brazier in the shrine; the debate carpet, its bell and the tribute standards in the hall' },
    { key: 'oi_wardens_lodge', name: 'Wardens\' lodge (armoury and guard hall)', wealth: 0.55, types: ['civic', 'military'], residence: false, lot: [14, 10],
      bodies: [{ id: 'lodge', poly: rect(12.4, 8.4), y: 0.4, levels: [{ h: 3.4 }], wall: 0.45, roof: 'flat',
        doors: [{ at: [-3.0, 4.2], w: 1.3 }], program: [['oi_wardens_hall', 'armoury']] }],
      note: 'the polearm racks and the sparring post; the wardens sleep in the barracks, not here' },
    { key: 'oi_customs_house', name: 'Customs house of the cart yard', wealth: 0.5, types: ['civic', 'market/shop'], residence: false, lot: [12, 10],
      bodies: [{ id: 'house', poly: rect(10.4, 8.4), y: 0.3, levels: [{ h: 3.6 }], wall: 0.4, roof: 'flat',
        doors: [{ at: [0, 4.2], w: 1.8 }], program: [['shop', 'store']] }],
      note: 'the canopied tally desk, the tribute chests and the sutra crates waiting for the carts' }
  ] });
})(KratorInteriors);
