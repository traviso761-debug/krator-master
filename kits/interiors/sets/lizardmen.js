/* ======================== Interior set: the Lizardmen (kits/lizardmen) ========================
   The interiors of the Rift Lizardmen's villages, camps, and stone capital Basilisk (`kits/lizardmen`,
   src/50-66, `DESIGN.md`): one item per `defBuilding` key (`lz-*`, `lc-*`, `lk-*`, plus the two fauna
   herd defs `frilled` and `burden` skipped as livestock). Local frame = the builder's: origin at the
   plot centre on the ground, +z the front, metres.

   CASTE & MATERIAL LAWS (kits/lizardmen/DESIGN.md):
   - Six physiological castes in a 1.25x geometric sequence (1.22 m Tenders -> 3.74 m Bulwarks); doors
     are caste-sized triangles (`swing: 'none'`: there are no hinged leaves).
   - Zero iron/steel, zero woven cloth, zero banners, zero clappers; reed, cane, cured hide, hexapod
     bone/ivory, black & oxblood lacquer, and Shang piece-mould bronze (`lizardmen` catalog pieces).
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle;
  const r3 = function (v) { return Math.round(v * 1000) / 1000; };
  const POOR = 0.28, MID = 0.54, COURT = 0.86;
  const SF = ['dwelling-single'], MF = ['dwelling-multi'];

  if (!IX.CULTURE_FAMILY.lizardmen) IX.CULTURE_FAMILY.lizardmen = ['beast-rider', 'generic'];

  /* Custom room kinds showcasing Lizardmen caste troughs, nested armour, Shang bronze, and nursery cradles */
  if (!IX.PROGRAMS.lz_nursery) {
    const P = IX.PROGRAMS, A = IX.KIND_ALIAS, W = IX.KIND_WEIGHT;
    A.lz_nursery = ['shrine', 'bedroom', 'hall'];
    A.lz_seer_hall = ['shrine', 'study', 'hall'];
    A.lz_foundry = ['smithy', 'workshop', 'store'];
    A.lz_butchery = ['workshop', 'store', 'kitchen'];
    A.lz_garrison = ['barracks', 'armoury', 'hall'];
    W.lz_nursery = 1.8; W.lz_seer_hall = 1.6; W.lz_foundry = 1.8; W.lz_butchery = 1.6; W.lz_garrison = 1.7;

    P.lz_nursery = {
      require: [
        { need: 'egg cradles or beds', types: ['bed'], n: 2 },
        { need: 'hearth', types: ['stove', 'brazier'], n: 1 }
      ],
      optional: [
        { types: ['bed'], max: 4 },
        { types: ['rug'], max: 2 },
        { types: ['lamp'], max: 2 },
        { types: ['art'], max: 2 }
      ],
      extra: 5
    };

    P.lz_seer_hall = {
      require: [
        { need: 'model or shrine', types: ['shrine', 'altar', 'desk'], n: 1 },
        { need: 'seats', types: IX.SEAT_TYPES, roles: ['stool', 'bench'], n: 2 }
      ],
      optional: [
        { types: ['desk', 'shelf'], max: 2 },
        { types: ['lamp'], max: 2 },
        { types: ['statue', 'art', 'board'], max: 3 },
        IX.SURFACE_GROUP
      ],
      extra: 5.5
    };

    P.lz_foundry = {
      require: [
        { need: 'casting moulds or bench', types: ['workstation'], n: 2 },
        { need: "armourer's lamellae drying rack", types: ['rack'], roles: ['lamellae_rack'], n: 1 }
      ],
      optional: [
        { types: ['rack', 'weapon'], max: 2 },
        { types: ['storage', 'stack', 'vessel'], max: 3 },
        { types: ['shrine'], max: 1 },
        IX.SURFACE_GROUP
      ],
      extra: 6
    };

    P.lz_butchery = {
      require: [
        { need: 'bench', types: ['workstation'], n: 1 },
        { need: 'hide-stretching frame', types: ['workstation'], roles: ['hide_frame'], n: 1 },
        { need: 'bone sorting bin', types: ['storage'], roles: ['bone_bin'], n: 1 },
        { need: 'bins', types: ['storage', 'vessel', 'stack'], n: 2 }
      ],
      optional: [
        { types: ['rack'], max: 2 },
        { types: ['storage', 'vessel'], max: 2 },
        IX.SURFACE_GROUP
      ],
      extra: 5.5
    };

    P.lz_garrison = {
      require: [
        { need: 'beds', types: ['bed'], n: 2 },
        { need: 'weapons and armour', types: ['rack', 'weapon'], n: 2 },
        { need: 'chest', types: ['storage'], roles: IX.ITEM_ROLES, n: 1 },
        { need: 'food', types: ['storage', 'vessel', 'stack'], roles: IX.FOOD_ROLES, anchors: ['floor', 'wall'], n: 1 }
      ],
      optional: [
        { types: ['bed'], max: 2 },
        { types: ['rack', 'weapon'], max: 3 },
        { types: ['stove', 'brazier'], max: 1 },
        { types: ['bench'], max: 2 }
      ],
      extra: 5
    };

    /* Modular house room kinds (PLAN-MODULAR-HOUSES.md L-M1b; stools allowed per owner ruling #4) */
    A.lz_bask = ['cottage', 'bedroom', 'living', 'hall'];
    A.lz_work = ['workshop', 'store'];
    A.lz_store = ['store', 'larder'];
    A.lz_eye = ['study', 'shrine', 'hall'];
    W.lz_bask = 1.8; W.lz_work = 1.6; W.lz_store = 1.3; W.lz_eye = 1.7;

    const LZ_STOOLS = ['stool', 'bench'];
    P.lz_bask = {
      require: [
        { need: 'sleeping troughs', types: ['bed'], n: 2 },
        { need: 'warming hearth', types: ['stove', 'brazier'], n: 1 },
        { need: 'stool', types: IX.SEAT_TYPES, roles: LZ_STOOLS, n: 1 },
        { need: 'chest', types: ['storage'], roles: IX.ITEM_ROLES, n: 1 },
        { need: 'food', types: ['storage', 'vessel', 'stack'], roles: IX.FOOD_ROLES, anchors: ['floor', 'wall'], n: 1 }
      ],
      optional: [
        { types: ['bed'], max: 3 },
        { types: ['bench'], max: 2 },
        { types: ['lamp'], max: 2 },
        { types: ['rug'], max: 2 },
        IX.SURFACE_GROUP
      ],
      extra: 5
    };

    P.lz_work = {
      require: [
        { need: 'craft bench', types: ['workstation'], n: 1 },
        { need: 'stool', types: IX.SEAT_TYPES, roles: LZ_STOOLS, n: 1 },
        { need: 'bins', types: ['storage', 'vessel', 'stack'], n: 1 }
      ],
      optional: [
        { types: ['workstation'], max: 2 },
        { types: ['bench'], max: 2 },
        { types: ['rack', 'shelf'], max: 2 },
        IX.SURFACE_GROUP
      ],
      extra: 5
    };

    P.lz_store = {
      require: [
        { need: 'food stores', types: ['storage', 'vessel', 'stack'], roles: IX.FOOD_ROLES, anchors: ['floor', 'wall'], n: 2 },
        { need: 'item chest', types: ['storage'], roles: IX.ITEM_ROLES, n: 1 }
      ],
      optional: [
        { types: ['storage', 'vessel', 'stack'], max: 3 },
        { types: ['rack', 'shelf'], max: 2 }
      ],
      extra: 4.5
    };

    P.lz_eye = {
      require: [
        { need: 'seal desk or shrine', types: ['shrine', 'altar', 'desk'], n: 1 },
        { need: 'stools', types: IX.SEAT_TYPES, roles: LZ_STOOLS, n: 2 }
      ],
      optional: [
        { types: ['desk', 'shelf'], max: 2 },
        { types: ['statue', 'art', 'board'], max: 2 },
        { types: ['lamp'], max: 2 },
        IX.SURFACE_GROUP
      ],
      extra: 5
    };
  }

  /* The Rift war's rooms (settlements/marches/RIFT-WAR-PROPS-SCOPE.md 2.4, 2026-12-07): the medicine hut, round its basking slab
     for the wounded and its lacquer shelf, and the plunder store, round the shelves of Vale steel they keep and never mend */
  if (!IX.PROGRAMS.lz_medicine) {
    const P = IX.PROGRAMS, A = IX.KIND_ALIAS, W = IX.KIND_WEIGHT;
    A.lz_medicine = ['clinic', 'hospice', 'study'];
    A.lz_plunder = ['store', 'warehouse', 'armoury'];
    A.lz_barracks = A.lz_garrison.slice();
    W.lz_medicine = 1.6; W.lz_plunder = 1.5; W.lz_barracks = W.lz_garrison;
    /* the walled barracks and armouries: lz_garrison plus the caste shield wall (2.9 m: the round tents keep lz_garrison) */
    P.lz_barracks = {
      require: P.lz_garrison.require.slice(0, 2).concat([{ need: 'caste shield wall', types: ['weapon'], roles: ['shield_wall'], n: 1 }], P.lz_garrison.require.slice(2)),
      optional: P.lz_garrison.optional.slice(),
      extra: P.lz_garrison.extra
    };
    P.lz_medicine = {
      require: [
        { need: 'basking slab for the wounded', types: ['bed'], roles: ['medicine_slab'], n: 1 }
      ],
      optional: [
        { types: ['workstation', 'storage', 'shelf'], max: 2 },
        { types: IX.SEAT_TYPES, max: 1 },
        { types: ['lamp'], max: 1 },
        IX.SURFACE_GROUP
      ],
      extra: 5
    };
    P.lz_plunder = {
      require: [
        { need: 'plunder shelves', types: ['shelf'], roles: ['plunder_shelf'], n: 2 },
        { need: 'stores', types: ['storage', 'stack', 'vessel'], n: 1 }
      ],
      optional: [
        { types: ['storage', 'stack', 'vessel'], max: 3 },
        { types: ['rack', 'weapon'], max: 2 }
      ],
      extra: 4.5
    };
  }

  function domeRoom(id, kind, cx, cz, rInner, y, h, doorA, doorW, o) {
    const sx = Math.sin(doorA || 0), cz0 = Math.cos(doorA || 0);
    return Object.assign({
      id: id, kind: kind,
      poly: circle(rInner, 12, cx, cz),
      y: r3(y), h: h,
      doors: [{ at: [r3(cx + sx * rInner), r3(cz + cz0 * rInner)], w: doorW || 1.2, swing: 'none' }]
    }, o || {});
  }

  function hallRoom(id, kind, wInner, dInner, cx, cz, y, h, doors, o) {
    return Object.assign({
      id: id, kind: kind,
      poly: rect(wInner, dInner, cx, cz),
      y: r3(y), h: h,
      doors: doors
    }, o || {});
  }

  const L = [];
  const add = function (it) {
    if (!it.culture) it.culture = 'lizardmen';
    L.push(it);
    return it;
  };
  const skip = function (key, name, why, types, lot) {
    return add({ key: key, name: name, types: types || ['civic'], lot: lot, skip: why });
  };

  /* ================================================================ 1. VILLAGE DWELLINGS (50-lz-dwell.js) */
  add({
    key: 'lz-warren', name: "Tenders' cell-warren", wealth: MID, types: MF, units: 1, lot: [22, 19],
    rooms: [domeRoom('big_cell', 'cottage', -1.8, 3.6, 3.5, 0.06, 3.8, 0, 0.9)],
    note: 'the largest front earth dome of the seven-cell Tender whorl (1.4 m slit door); smaller blind cells left out'
  });
  add({
    key: 'lz-makers', name: "Makers' quarters", wealth: MID, types: MF, units: 1, lot: [11, 9],
    rooms: [hallRoom('carapace', 'cottage', 7.4, 4.8, 0, 0, 0.12, 3.2, [{ at: [0.9, 2.4], w: 1.1, swing: 'none' }])],
    note: 'woven-cane hut under a seven-ribbed hide carapace with spiked ridge horns'
  });
  add({
    key: 'lz-longhouse', name: "Drovers' long house", wealth: MID, types: MF, units: 2, lot: [20, 10],
    bodies: [{
      id: 'rib_house', poly: rect(16.0, 6.0), y: 0.14, levels: [{ h: 3.8 }], wall: 0.3, roof: 'gable', pitch: 0.9,
      doors: [{ at: [0, 3.0], w: 1.35, swing: 'none' }], program: ['cottage', 'cottage']
    }],
    note: 'eleven-bay hexapod-ribbed reed and hide longhouse with Drover 2.2 m triangular portal'
  });
  add({
    key: 'lz-lodge', name: "Warriors' lodge", wealth: MID, types: ['dwelling-multi', 'military'], units: 1, lot: [14, 20],
    rooms: [hallRoom('tusk_vault', 'lz_barracks', 8.4, 13.8, 0, 0, 0.2, 5.0,
      [{ at: [-2.35, 6.9], w: 1.5, swing: 'none' }, { at: [1.45, 6.9], w: 2.2, swing: 'none' }])],
    note: 'seven-pair tusk vault turned along z with dual Line-warrior (2.8 m) and Bulwark (4.4 m) portals'
  });
  add({
    key: 'lz-tower', name: "Interpreters' house", wealth: COURT, types: ['dwelling-single', 'civic'], lot: [11, 11],
    rooms: [hallRoom('tower_hall', 'cottage', 6.8, 6.8, 0, 0, 0.32, 4.1, [{ at: [0, 3.4], w: 1.8, swing: 'none' }])],
    note: 'battered earth-and-brick ground hall under the five twisted lantern courses'
  });

  /* ================================================================ 2. NURSERY, TRADES, SPECIALISTS, MILITARY (52-57) */
  add({
    key: 'lz-nest', name: 'Nest hall and hospice', wealth: COURT, types: ['religious', 'civic'], lot: [54, 50],
    rooms: [
      domeRoom('egg_centre', 'lz_nursery', 0, 0, 6.2, 0.1, 6.5, 0.4, 2.2),
      domeRoom('in_mouth', 'antechamber', 14.5, 9.2, 2.9, 0.1, 3.2, 0.95, 1.8),
      domeRoom('out_mouth', 'antechamber', -14.5, -9.2, 2.9, 0.1, 3.2, -2.19, 1.8)
    ],
    note: 'central clutch dome and twin nested-portal mouths of the Fermat-spiral spore nursery'
  });
  add({
    key: 'lz-hall-bronze', name: 'Bronze and stone hall', wealth: MID, types: ['industry'], lot: [19, 13],
    rooms: [hallRoom('bronze_hall', 'lz_foundry', 13.0, 7.5, 0, 0, 0.14, 4.5, [{ at: [0, 3.75], w: 2.2, swing: 'none' }])],
    note: 'piece-mould Shang bronze casting, stonecutting, and lamellar armour hall; outdoor furnaces stand in the forecourt'
  });
  add({
    key: 'lz-hall-reed', name: 'Reed, weaving and lacquer hall', wealth: MID, types: ['industry'], lot: [19, 13],
    rooms: [hallRoom('reed_hall', 'workshop', 13.0, 7.5, 0, 0, 0.14, 4.3, [{ at: [0, 3.75], w: 2.2, swing: 'none' }])],
    note: 'cane-and-reed craft hall for mats, screens, baskets, and black/oxblood lacquerware'
  });
  add({
    key: 'lz-hall-bone', name: 'Bone hall', wealth: MID, types: ['industry'], lot: [19, 14],
    rooms: [hallRoom('bone_hall', 'lz_butchery', 13.0, 8.0, 0, 0, 0.14, 4.5, [{ at: [0, 4.0], w: 2.2, swing: 'none' }])],
    note: 'black-lacquer and bone-ribbed butchery, hide-curing, and length-sorted bone stock hall'
  });
  add({
    key: 'lz-granary', name: 'Granary', wealth: MID, types: ['industry', 'infrastructure'], lot: [14, 11],
    rooms: [hallRoom('granary', 'store', 8.8, 5.8, 0, 0, 2.08, 3.8, [{ at: [2.2, 2.9], w: 1.35, swing: 'none' }])],
    note: 'reed superstructure raised on eleven ventilated Mohenjo-daro brick podium blocks'
  });
  skip('lz-windmill', 'Panemone windmill', 'vertical-axis reed-mat rotor turning inside an unroofed wind-slot wall', ['industry', 'infrastructure'], [13, 13]);
  skip('lz-farm', 'Farm', 'open Rift yam beds and fenced frilled-lizard pen', ['farm'], [26, 20]);
  add({
    key: 'lz-seer', name: "Seer's hall", wealth: COURT, types: ['civic', 'religious'], lot: [15, 13],
    rooms: [hallRoom('seer_hall', 'lz_seer_hall', 10.0, 7.5, 0, 0, 0.22, 5.2, [{ at: [0, 3.75], w: 1.8, swing: 'none' }])],
    note: 'polished basalt hall of the Interpreters with recursive village model plinth and seven spiral eyes'
  });
  add({
    key: 'lz-medicine', name: 'Medicine hut', wealth: MID, types: ['civic'], lot: [9, 8],
    rooms: [hallRoom('medicine', 'lz_medicine', 4.9, 3.7, 0, 0, 0.12, 2.8, [{ at: [-0.6, 1.85], w: 0.9, swing: 'none' }])],
    note: 'small five-ribbed cane carapace hut hung with spore gourds and herb bundles'
  });
  add({
    key: 'lz-warehouse', name: 'Warehouse', wealth: MID, types: ['industry', 'infrastructure'], lot: [17, 13],
    rooms: [hallRoom('warehouse', 'lz_plunder', 11.5, 7.5, 0, 0, 0.3, 4.6, [{ at: [0, 3.75], w: 2.2, swing: 'none' }])],
    note: 'brick-on-basalt plunder storehouse where unused Vale salvage sits along a squared spiral'
  });
  add({
    key: 'lz-barracks', name: 'Barracks', wealth: MID, types: ['military', 'dwelling-multi'], units: 1, lot: [21, 14],
    rooms: [hallRoom('barracks', 'lz_barracks', 14.8, 8.0, 0, 0, 0.2, 5.0, [{ at: [0, 4.0], w: 2.2, swing: 'none' }])],
    note: 'eleven-ribbed polygonal basalt barracks housing six graduated caste armour suits and bronze ge/ji racks'
  });
  skip('lz-muster', 'Mustering ground', 'open packed-earth squared-spiral rank grid with no signal gear', ['military', 'civic'], [24, 38]);
  add({
    key: 'lz-lookout', name: 'Lookout', wealth: MID, types: ['military'], lot: [9, 9],
    rooms: [hallRoom('watch_hut', 'guard', 2.9, 2.9, 0, 0, 11.34, 2.6, [{ at: [0, 1.45], w: 1.2, swing: 'none' }])],
    note: 'elevated cane-and-hide watch cab perched 11.3 m up on seven hexapod leg-bones'
  });
  skip('frilled', 'Frilled lizard', 'fauna livestock def (kits/fauna), not a building', ['livestock'], [2.5, 2.5]);
  skip('burden', 'Burden beast', 'fauna draught hexapod def (kits/fauna), not a building', ['livestock'], [4.5, 4.5]);
  add({
    key: 'lc-hide', name: 'Hide tent', wealth: POOR, types: ['dwelling-multi', 'military'], units: 1, lot: [9.4, 9.4],
    rooms: [domeRoom('tent', 'cottage', 0, 0, 2.8, 0, 2.8, 0, 1.4)],
    note: 'Line warriors\' seven-ribbed hide cone tent'
  });
  add({
    key: 'lc-shield', name: 'Pole-and-shield tent', wealth: MID, types: ['dwelling-multi', 'military'], units: 1, lot: [12.6, 12.6],
    rooms: [domeRoom('tent', 'lz_garrison', 0, 0, 4.1, 0, 3.8, 0, 1.9,
      { fixtures: [{ id: 'mast', kind: 'post', x: 0, z: 0, w: 0.42, d: 0.42, h: 3.8, reach: false }] })],
    note: 'Bulwarks\' central leg-bone mast tent ringed by thirteen lacquered bronze-boss shields'
  });
  add({
    key: 'lc-seer', name: "Interpreters' tent", wealth: COURT, types: ['dwelling-single', 'religious'], lot: [8.6, 8.6],
    rooms: [domeRoom('tent', 'cottage', 0, 0, 2.55, 0, 4.2, 0, 1.5)],
    note: 'tall twisted five-ribbed black-lacquered hide cone of a camp Interpreter'
  });
  add({
    key: 'lc-sail', name: 'Great sail tent', wealth: MID, types: ['dwelling-multi', 'military', 'civic'], residence: false, lot: [15, 19],
    rooms: [hallRoom('sail_hall', 'hall', 7.8, 13.8, 0, 0, 0.08, 5.4, [{ at: [0, 6.9], w: 2.2, swing: 'none' }], {
      fixtures: [-5, 0, 5].map(function (z, i) {
        return { id: 'mast' + i, kind: 'post', x: 0, z: z, w: 0.36, d: 0.36, h: 5.4, reach: false };
      })
    })],
    note: 'camp shared hall under three unequal bone masts and two sagging hide sails'
  });

  /* ================================================================ 3. MONUMENTS, WORKS, RELIQUARY (58-60) */
  skip('lz-stela-pair', 'Stela pair', 'open-air pair of carved basalt stelae', ['religious'], [7, 7]);
  skip('lz-stela-turned', 'Turned and wrapped stelae', 'open-air upright and reed-mat-bound retroactive stelae', ['religious'], [9, 9]);
  skip('lz-obelisk', 'Twisted obelisk', 'solid twisted basalt obelisk monument', ['religious'], [4, 4]);
  skip('lz-circle', 'Stone circle', 'open ring of standing basalt megaliths', ['religious'], [22, 22]);
  skip('lz-ley', 'Ley line shrine', 'open sightline slot alignment of standing stones', ['religious'], [6, 22]);
  skip('lz-bells', 'Bell rack', 'outdoor bronze bianzhong bell frame', ['religious', 'civic'], [8, 4]);
  skip('lz-mine', 'Mine head', 'open timber-and-bone shaft headframe and ore heaps', ['industry'], [16, 14]);
  skip('lz-weir', 'Fishing weir and drying racks', 'open river weir traps and shore drying racks', ['industry'], [18, 14]);
  skip('lz-placer', 'Placer washing floor', 'open sluice troughs and stone washing apron', ['industry'], [18, 10]);
  skip('lz-cistern', 'Cistern', 'open sunken stepped stone water basin', ['infrastructure'], [12, 12]);
  skip('lz-fungus', 'Fungus beds', 'open shaded Rift spore-bed trenches', ['farm', 'industry'], [20, 14]);
  skip('lz-quarry', 'Basalt quarry and splitting yard', 'open stepped quarry face and splitting wedges', ['industry'], [20, 18]);
  add({
    key: 'lz-bakehouse', name: 'Earth-oven and yam bakehouse', wealth: MID, types: ['industry'], lot: [17, 16],
    rooms: [hallRoom('bake_hall', 'kitchen', 10.6, 6.2, 0, -1.6, 0.14, 3.9, [{ at: [0, 1.5], w: 2.0, swing: 'none' }])],
    note: 'battered brick-and-earth dough and tuber hall; the three domed beehive ovens stand in the +z forecourt'
  });
  add({
    key: 'lz-fermentery', name: 'Spore-and-yam fermenting house', wealth: MID, types: ['industry'], lot: [18, 15],
    rooms: [hallRoom('ferment_hall', 'workshop', 11.4, 6.4, 0, -1.2, 0.14, 4.1, [{ at: [0, 2.0], w: 2.1, swing: 'none' }])],
    note: 'thick-walled rammed-earth fermenting hall housing seven sunken lacquer mash vats'
  });
  skip('lz-orchard', 'Walled Rift fruit and pod grove', 'open drystone-walled grove of seven Rift fruit trees', ['industry', 'farm'], [24, 18]);
  skip('lz-skimmer', 'Lakecake skimming jetty and presses', 'open brine jetty, stone-weighted algal presses, and drying racks', ['industry'], [16, 14]);
  skip('lz-waystone', 'Coil waystone and haul sledge', 'open roadside twisted milestone cairn, jar shelter, and haul sledge', ['infrastructure', 'religious'], [8, 7]);
  skip('lz-barge', 'Reed barge (eleven ribs)', 'open-decked eleven-ribbed triple-bundle reed watercraft', ['cargo', 'barge', 'ferry'], [5.4, 21]);
  add({
    key: 'lz-wayhalt', name: 'Coil Round staging halt', wealth: MID, types: ['infrastructure', 'civic'], lot: [24, 18],
    rooms: [hallRoom('tally_store', 'store', 8.4, 6.8, -5.2, -1.2, 0.16, 3.8, [{ at: [-5.2, 2.2], w: 1.4, swing: 'none' }])],
    note: 'the enclosed Allotment tally and ration storehouse on -x; the five-rib unyoking shed and watering trough on +x are open'
  });
  add({
    key: 'lz-reliquary', name: 'The reliquary', wealth: COURT, types: ['religious'], lot: [46, 40],
    rooms: [hallRoom('antechamber', 'shrine', 13.4, 19.4, 0, 0, 3.06, 9.5, [{ at: [0, 9.7], w: 3.2, swing: 'none' }])],
    note: 'vast windowless cyclopean basalt antechamber holding the pre-fracture bronze relics before the shut inner door'
  });

  /* ================================================================ 4. BASILISK STONE CAPITAL (62-66: lk-*) */
  add({
    key: 'lk-greathall', name: 'Hall of Intention', wealth: COURT, types: ['civic', 'military'], lot: [22, 30],
    rooms: [hallRoom('intention_hall', 'audience', 11.2, 20.6, 0, 0, 0.4, 8.0, [{ at: [0, 10.3], w: 2.6, swing: 'none' }])],
    note: 'nine-pair polished basalt tusk vault of the Interpreters in concert with throne dais at the far end'
  });
  add({
    key: 'lk-longhouse', name: 'Stone rib house', wealth: COURT, types: MF, units: 2, lot: [22, 11],
    bodies: [{
      id: 'stone_rib', poly: rect(17.4, 6.8), y: 0.4, levels: [{ h: 3.8 }], wall: 0.36, roof: 'gable', pitch: 0.85,
      doors: [{ at: [0, 3.4], w: 1.4, swing: 'none' }], program: ['cottage', 'cottage']
    }],
    note: 'Basilisk stone-and-brick Drover rib house on a bronze-inlaid plinth'
  });
  add({
    key: 'lk-warren', name: 'Stone cell-warren', wealth: COURT, types: MF, units: 1, lot: [24, 21],
    rooms: [domeRoom('stone_cell', 'cottage', -1.8, 2.4, 3.8, 0.2, 4.2, 0, 0.95)],
    note: 'largest front dome of the seven-dome polygonal basalt and baked-brick Tender whorl'
  });
  add({
    key: 'lk-nest', name: 'Stone nest hall', wealth: COURT, types: ['religious', 'civic'], lot: [52, 48],
    rooms: [
      domeRoom('stone_egg_centre', 'lz_nursery', 0, 0, 6.0, 0.2, 6.4, 0.4, 2.2),
      domeRoom('stone_in_mouth', 'antechamber', 13.8, 8.4, 2.9, 0.2, 3.2, 0.95, 1.8),
      domeRoom('stone_out_mouth', 'antechamber', -13.8, -8.4, 2.9, 0.2, 3.2, -2.19, 1.8)
    ],
    note: 'fitted-basalt Fermat-spiral nursery hall of Basilisk with bronze crown eyes'
  });
  add({
    key: 'lk-college', name: "Interpreters' college", wealth: COURT, types: ['civic', 'religious'], lot: [24, 16],
    rooms: [hallRoom('college_hall', 'lz_seer_hall', 13.0, 6.2, 0, 0, 0.4, 5.0, [{ at: [0, 3.1], w: 1.8, swing: 'none' }])],
    note: 'battered basalt hall linking the three twisted towers of nine, eleven, and thirteen courses'
  });
  skip('lk-gate', 'Capital gate', 'full-height 6 m triangular basalt tunnel between two solid battered pylons', ['military', 'infrastructure'], [22, 12]);
  skip('lk-wall', 'Capital wall', '20 m cyclopean curtain wall run with open horn-crowned parapet walk', ['military', 'infrastructure'], [22, 17]);
  add({
    key: 'lk-watchtower', name: 'Stone watchtower', wealth: COURT, types: ['military'], lot: [12, 12],
    rooms: [hallRoom('guard_room', 'guard', 6.2, 6.2, 0, 0, 0.3, 3.1, [{ at: [0, 3.1], w: 1.5, swing: 'none' }])],
    note: 'hollow lower two courses of the eleven-course twisted basalt watchtower'
  });
  add({
    key: 'lk-tower', name: "Stone Interpreters' house", wealth: COURT, types: ['dwelling-single', 'civic'], lot: [11, 11],
    rooms: [hallRoom('interpreter_room', 'cottage', 6.4, 6.4, 0, 0, 0.25, 3.8, [{ at: [0, 3.2], w: 1.8, swing: 'none' }])],
    note: 'hollow lower courses of Basilisk\'s twisted stone Interpreter tower'
  });
  add({
    key: 'lk-makers', name: "Stone Makers' house", wealth: COURT, types: MF, units: 1, lot: [12, 10],
    rooms: [hallRoom('makers_room', 'cottage', 8.2, 5.6, 0, 0, 0.35, 3.2, [{ at: [0.8, 2.8], w: 1.15, swing: 'none' }])],
    note: 'stone, baked-brick, and lacquer Makers\' carapace house on a bronze-inlaid plinth'
  });
  add({
    key: 'lk-lodge', name: "Stone warriors' lodge", wealth: COURT, types: ['dwelling-multi', 'military'], units: 1, lot: [15, 21],
    rooms: [hallRoom('stone_vault', 'lz_barracks', 9.0, 14.6, 0, 0, 0.35, 5.4,
      [{ at: [-2.45, 7.3], w: 1.5, swing: 'none' }, { at: [1.55, 7.3], w: 2.2, swing: 'none' }])],
    note: 'Basilisk tusk-vault garrison lodge with dual caste-4 and caste-6 portals'
  });
  add({
    key: 'lk-granary', name: 'Stone Allotment granary', wealth: COURT, types: ['industry', 'infrastructure'], lot: [15, 12],
    rooms: [hallRoom('stone_granary', 'store', 9.4, 6.2, 0, 0, 2.15, 3.8, [{ at: [2.3, 3.1], w: 1.4, swing: 'none' }])],
    note: 'elevated basalt-and-brick Allotment granary on eleven sabkha-ventilated piers'
  });
  add({
    key: 'lk-bronzehall', name:'Great Bronze Hall', wealth: COURT, types: ['industry', 'civic'], lot: [45, 27],
    rooms: [hallRoom('foundry_floor', 'lz_foundry', 36.4, 17.6, 0, 0, 0.45, 6.5,
      [{ at: [0, 8.8], w: 2.6, swing: 'none' }, { at: [-11.0, 8.8], w: 1.2, swing: 'none' }, { at: [11.0, 8.8], w: 1.2, swing: 'none' }])],
    note: 'eleven-bay basalt foundry housing seven reverberatory bronze furnaces and sand bell-casting pits'
  });
  add({
    key: 'lk-dockstore', name: 'Stone dock store', wealth: COURT, types: ['industry', 'infrastructure'], lot: [33, 21],
    rooms: [hallRoom('dock_vault', 'store', 25.2, 12.8, 0, 0, 2.44, 5.0, [{ at: [0, 6.4], w: 2.6, swing: 'none' }])],
    note: 'nine-ribbed basalt warehouse raised on thirteen Lothal ventilation piers with bronze quay crane'
  });
  skip('lk-boil', 'Salt boiling floor', 'open-sided seven-rib basalt pavilion over five brine-boiling flues', ['industry'], [27, 15]);
  skip('lk-slot', 'Ley Slot wall wicket', 'cyclopean curtain wall pierced by an open 1.2 m Tender sightline wicket', ['military', 'infrastructure', 'religious'], [20, 12]);
  add({
    key: 'lk-insula', name: "Stone Makers' courtyard insula", wealth: COURT, types: ['dwelling-multi', 'industry'], units: 3, lot: [26, 22],
    rooms: [
      hallRoom('rear_workshop', 'cottage', 14.6, 5.4, 3.2, -6.0, 0.35, 4.4, [{ at: [3.2, -3.3], w: 1.15, swing: 'none' }]),
      hallRoom('west_wing', 'cottage', 4.6, 10.4, -8.5, 2.8, 0.35, 4.0, [{ at: [-6.2, 2.8], w: 1.15, swing: 'none' }]),
      hallRoom('east_wing', 'cottage', 4.6, 10.4, 8.5, 2.8, 0.35, 4.0, [{ at: [6.2, 2.8], w: 1.15, swing: 'none' }])
    ],
    note: 'Mohenjo-daro Makers\' courtyard insula with rear kiln-hall and facing side wings round a glaze-vat court'
  });
  add({
    key: 'lk-caravanserai', name: "Stone Drovers' sledge court", wealth: COURT, types: ['dwelling-multi', 'infrastructure'], units: 2, lot: [28, 22],
    rooms: [
      hallRoom('west_range', 'cottage', 5.8, 17.2, -9.1, -0.4, 0.35, 4.2, [{ at: [-6.2, -4.0], w: 1.4, swing: 'none' }, { at: [-6.2, 3.6], w: 1.4, swing: 'none' }]),
      hallRoom('east_range', 'cottage', 5.8, 17.2, 9.1, -0.4, 0.35, 4.2, [{ at: [6.2, -4.0], w: 1.4, swing: 'none' }, { at: [6.2, 3.6], w: 1.4, swing: 'none' }]),
      hallRoom('rear_store', 'store', 10.4, 4.0, 0, -7.0, 0.35, 3.6, [{ at: [0, -5.0], w: 1.4, swing: 'none' }])
    ],
    note: 'Drovers\' sledge courtyard with twin residential ranges and rear Allotment store'
  });
  add({
    key: 'lk-terrace', name: 'Stepped brick terrace house', wealth: COURT, types: MF, units: 2, lot: [18, 14],
    rooms: [
      hallRoom('lower_terrace', 'cottage', 14.0, 9.4, 0, 0, 0.35, 3.4, [{ at: [-2.4, 4.7], w: 1.15, swing: 'none' }]),
      hallRoom('upper_terrace', 'cottage', 7.6, 8.2, 3.1, -0.4, 4.25, 3.1, [{ at: [3.1, 3.7], w: 1.15, swing: 'none' }])
    ],
    note: 'asymmetric two-level Mohenjo-daro brick terrace house with rooftop bone-and-mat basking pergola'
  });
  add({
    key: 'lk-kilnhouse', name: 'Three-dome kiln house', wealth: COURT, types: ['dwelling-multi', 'industry'], units: 1, lot: [16, 14],
    rooms: [hallRoom('moulding_wing', 'cottage', 11.6, 4.8, 0, 2.6, 0.3, 2.7, [{ at: [1.6, 5.0], w: 1.15, swing: 'none' }])],
    note: 'front moulding and Makers\' living wing; the three smoking beehive kiln domes stand behind it'
  });
  add({
    key: 'lk-archive', name: 'Stepped seal and stela archive', wealth: COURT, types: ['civic', 'religious'], lot: [17, 15],
    rooms: [hallRoom('seal_vault', 'lz_seer_hall', 13.0, 8.4, 0, 0, 0.38, 4.4, [{ at: [-1.8, 4.2], w: 1.8, swing: 'none' }])],
    note: 'verdigris-bronze-roofed seal and stela archive with twisted five-course corner lantern'
  });
  add({
    key: 'lk-guildhall', name: 'Capital lacquer and craft hall', wealth: COURT, types: ['industry', 'civic'], lot: [21, 14],
    rooms: [hallRoom('lacquer_hall', 'workshop', 15.4, 8.4, 0, 0, 0.36, 4.8, [{ at: [0, 4.2], w: 2.6, swing: 'none' }])],
    note: 'eleven-ribbed bone-and-ivory craft hall of Basilisk with oxblood/jade carapace'
  });
  add({
    key: 'lk-rowhouse', name: 'Two-storey Drover townhouse', wealth: COURT, types: MF, units: 2, lot: [15, 12],
    rooms: [
      hallRoom('ground_flat', 'cottage', 11.4, 7.6, 0, 0, 0.35, 2.6, [{ at: [-1.65, 3.8], w: 1.4, swing: 'none' }]),
      hallRoom('upper_flat', 'cottage', 11.1, 7.3, 0, 0, 3.15, 2.5, [{ at: [0, 3.65], w: 1.4, swing: 'none' }])
    ],
    note: 'two-storey brick-over-basalt Drover townhouse with cantilevered stone basking balcony'
  });
  add({
    key: 'lk-bastion', name: 'Twin-towered warrior bastion', wealth: COURT, types: ['dwelling-multi', 'military'], units: 1, lot: [18, 16],
    rooms: [hallRoom('armoury_hall', 'lz_barracks', 13.0, 9.8, 0, 0, 0.38, 5.4,
      [{ at: [-2.4, 4.9], w: 2.2, swing: 'none' }, { at: [2.8, 4.9], w: 1.5, swing: 'none' }])],
    note: 'urban garrison lodge flanked by 1.25x-stepped asymmetric bastion towers'
  });

  /* Capital monumental statuary & street planters (65-lk-statuary.js, 66-lk-planters.js) */
  skip('lk-colossus-watcher', 'Colossus of the Watcher', 'solid monumental basalt-and-bronze colossus', ['religious', 'civic'], [12, 12]);
  skip('lk-statue-phalanx', 'Phalanx of the Six Castes', 'outdoor stepped statuary group of the six castes', ['civic'], [14, 9]);
  skip('lk-statue-conclave', 'The Silent Concert', 'outdoor ring of monumental Interpreter statues', ['religious', 'civic'], [13, 13]);
  skip('lk-statue-rebirth', 'The Husk and the Return', 'solid monumental basalt sculpture', ['religious'], [11, 11]);
  skip('lk-colossus-coil', 'Monument of the Fractured Coil', 'solid monumental bronze-and-basalt coil monument', ['religious'], [14, 14]);
  skip('lk-statue-ouroboros', 'Twin Serpents of Recurrence', 'solid outdoor twin-serpent sculpture', ['religious'], [11, 11]);
  skip('lk-statue-gyre', 'The Astrolabe of Recurrence', 'open bronze-ringed monumental astrolabe', ['religious', 'civic'], [13, 13]);
  skip('lk-statue-chronicle', 'The Bound Retroactive Stele', 'solid monumental bound stele', ['religious'], [10, 10]);
  skip('lk-statue-manifold', 'The Sheared Manifold', 'solid geometric basalt monument', ['religious'], [13, 13]);
  skip('lk-statue-paradox', 'The Impossible Tusk-Frame', 'open monumental tusk-frame sculpture', ['religious'], [12, 12]);
  skip('lk-statue-tesseract', 'The Hyper-Rhombic Cage', 'open bronze-and-basalt geometric cage monument', ['religious'], [13, 13]);
  skip('lk-statue-chorus', 'The Thirteen Witnesses', 'outdoor group of thirteen standing stone witnesses', ['religious'], [12, 12]);
  skip('lk-planter-helix', 'Spiral Rift-Fern Planter', 'street planter, not an enclosed building', ['civic'], [8, 8]);
  skip('lk-shrubbery-coil', 'Leiwen Rift Shrubbery', 'trimmed leiwen planter bed, not an enclosed building', ['civic'], [12, 10]);
  skip('lk-planter-urn', 'Bronze Fangding Rift Urn', 'monumental bronze street urn planter', ['civic'], [6, 6]);

  IX.sets.add({ set: 'lizardmen', title: 'Lizardmen: Rift Villages, Camps, and Stone Capital Basilisk', culture: 'lizardmen', items: L });
})(KratorInteriors);
