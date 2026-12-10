/* ======================== Interior set: Kraghoul Raider Pueblo ========================
   SW Labyrinth-Rim Saddle Raider Pueblo (st_kraghoul, px 372, 1514, +2,450 m;
   openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md section 2):
   Hybrid Kimr megafauna-hunting pueblo & Fellgang salvaged Ancient plate stronghold
   guarding the southern Labyrinth bypass, welcoming escaped Dalab refugees including
   mpfb_giant (2.0x) Giants, herding on Sunstep Bench, and brewing spiced fermented
   melon beer ('melinbru'). Furnished from the 12 bespoke Kraghoul catalog pieces.
   ====================================================================== */
(function (IX) {
  'use strict';
  if (!IX || !IX.sets || IX.sets.byName.kraghoul) return;
  const SH = IX.sets.shape, rect = SH.rect;
  const SEATS = IX.SEAT_TYPES, ITEM = IX.ITEM_ROLES, FOOD = IX.FOOD_ROLES, SURFACE = IX.SURFACE_GROUP;
  const POOR = 0.28, MID = 0.54, RICH = 0.82, CIVIC = 0.76;
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'];

  if (!IX.CULTURE_FAMILY.kraghoul) IX.CULTURE_FAMILY.kraghoul = ['fellgang', 'kimr', 'post-apoc', 'scrap'];

  const krgKind = function (k, spec, alias, w) {
    if (!IX.PROGRAMS[k]) {
      IX.PROGRAMS[k] = spec;
      IX.KIND_ALIAS[k] = alias;
      IX.KIND_WEIGHT[k] = w == null ? 1.5 : w;
    }
  };

  krgKind('krg_pueblo_home', {
    require: [
      { need: 'bunk', types: ['bed'], n: 1 },
      { need: 'cauldron', types: ['stove', 'brazier'], n: 1 },
      { need: 'strongbox', types: ['storage'], roles: ITEM, n: 1 },
      { need: 'granary', types: ['storage'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }
    ],
    optional: [
      { types: SEATS, max: 2 },
      { types: ['rack'], max: 1 },
      { types: ['workstation'], max: 1 },
      { types: ['lamp'], max: 1 },
      { types: ['art'], max: 1 },
      SURFACE
    ],
    extra: 5
  }, ['cottage', 'living', 'bedroom', 'kitchen', 'barracks'], 1.6);

  krgKind('krg_giant_hall', {
    require: [
      { need: 'giant_seat', types: ['chair'], n: 2 },
      { need: 'feast_fire', types: ['stove'], n: 1 },
      { need: 'braziers', types: ['brazier'], n: 2 }
    ],
    optional: [
      { types: ['rack'], max: 2 },
      { types: ['storage'], max: 2 },
      { types: ['lamp'], max: 2 },
      { types: ['art'], max: 2 }
    ],
    extra: 6
  }, ['hall', 'court', 'living', 'barracks', 'tavern'], 2.0);

  krgKind('krg_melinbru_taproom', {
    require: [
      { need: 'ferment_tuns', types: ['storage'], roles: FOOD, anchors: ['floor', 'wall'], n: 2 },
      { need: 'cauldron', types: ['stove', 'brazier'], n: 1 },
      { need: 'seats', types: SEATS, n: 2 }
    ],
    optional: [
      { types: ['lamp', 'brazier'], max: 2 },
      { types: ['rack', 'art'], max: 2 },
      SURFACE
    ],
    extra: 5.5
  }, ['tavern', 'kitchen', 'store', 'living', 'hall'], 1.7);

  krgKind('krg_knapping_works', {
    require: [
      { need: 'knapping_metate', types: ['workstation'], n: 2 },
      { need: 'weapon_rack', types: ['rack'], n: 1 }
    ],
    optional: [
      { types: ['storage'], max: 2 },
      { types: ['lamp', 'brazier'], max: 1 },
      { types: SEATS, max: 1 }
    ],
    extra: 5.5
  }, ['workshop', 'store', 'armoury', 'living'], 1.6);

  krgKind('krg_notch_guard', {
    require: [
      { need: 'armoury_rack', types: ['rack'], n: 2 },
      { need: 'watch_brazier', types: ['brazier'], n: 1 },
      { need: 'strongbox', types: ['storage'], roles: ITEM, n: 1 }
    ],
    optional: [
      { types: SEATS, max: 2 },
      { types: ['bed'], max: 1 },
      { types: ['lamp'], max: 1 },
      { types: ['art'], max: 1 }
    ],
    extra: 5.5
  }, ['barracks', 'armoury', 'guard', 'hall', 'store'], 1.7);

  const L = [];
  const add = function (it) { it.culture = 'kraghoul'; L.push(it); return it; };

  const krgBody = function (id, w, d, n, program, o) {
    o = o || {};
    const cx = o.cx == null ? 0 : o.cx;
    const cz = o.cz == null ? 0 : o.cz;
    const sh = o.sh == null ? 3.2 : o.sh;
    const doorX = o.doorX == null ? 0 : o.doorX;
    const doorW = o.doorW == null ? 1.3 : o.doorW;
    return {
      id: id,
      poly: rect(w, d, cx, cz),
      y: o.G == null ? 0.35 : o.G,
      levels: Array.from({ length: n }, function () { return { h: sh }; }),
      wall: o.wall == null ? 0.34 : o.wall,
      roof: o.roof || 'flat',
      doors: o.doors || [{ at: [cx + doorX, cz + d / 2], w: doorW }],
      program: program
    };
  };

  add({
    key: 'krg-saddle-pueblo-house',
    name: 'Kraghoul Scrap-and-Basalt Raider Pueblo House',
    wealth: MID, types: SF, lot: [14.0, 11.0],
    bodies: [krgBody('pueblo_cell', 9.6, 7.2, 1, ['krg_pueblo_home'], { G: 0.4, sh: 3.1 })],
    note: 'tiered basalt and salvaged-plate pueblo room with mammoth-rib bunk, feast cauldron, carapace-lidded barley bin, and salvage strongbox'
  });

  add({
    key: 'krg-clan-compound',
    name: 'Two-Storey Fellgang-Kimr Raider Clan Block',
    wealth: RICH, types: MF, units: 2, lot: [17.0, 13.0],
    bodies: [krgBody('clan_block', 12.4, 8.6, 2, [['krg_pueblo_home', 'krg_knapping_works'], ['krg_pueblo_home']], { G: 0.45, sh: 3.2, doorW: 1.4 })],
    note: 'stepped multi-household saddle pueblo block pairing obsidian/pelt craft below with mammoth-rib sleeping vaults above'
  });

  add({
    key: 'krg-giant-refugee-hearth-hall',
    name: 'Dalab Giant Refugee & Raider War-Hearth Great Hall',
    wealth: CIVIC, types: ['civic'], residence: false, lot: [22.0, 16.0],
    bodies: [krgBody('giant_hall', 15.8, 10.8, 1, ['krg_giant_hall', 'krg_melinbru_taproom'], { G: 0.5, sh: 4.5, doorW: 2.1 })],
    note: 'high-clearance 4.5 m raider council hall with 2.0x Giant-scaled salvage-plate hearth seats for escaped Dalab Giant gate-breakers'
  });

  add({
    key: 'krg-melinbru-brew-taproom',
    name: 'Sunstep Melinbru Spiced Melon-Beer Fermentary & Taproom',
    wealth: MID, types: ['tavern', 'industry'], residence: false, lot: [17.0, 13.0],
    bodies: [krgBody('fermentary', 12.2, 8.4, 1, ['krg_melinbru_taproom'], { G: 0.35, sh: 3.3, doorW: 1.45 })],
    note: 'warm fermenting hall lined with salvage-hooped larch melinbru tuns, sloth-tallow cressets, and feast cauldrons'
  });

  add({
    key: 'krg-obsidian-and-pelt-workshop',
    name: 'SW-Labyrinth Obsidian Knapping & Pelt-Stretching Shed',
    wealth: POOR, types: ['industry'], residence: false, lot: [15.0, 12.0],
    bodies: [krgBody('knap_shed', 10.8, 7.6, 1, ['krg_knapping_works'], { G: 0.3, sh: 3.1, doorW: 1.35 })],
    note: 'raider craft shed flaking prismatic black obsidian macana teeth beside taut beast-pelt stretching frames'
  });

  add({
    key: 'krg-saddle-notch-gatehouse',
    name: 'Kraghoul Fortified Saddle-Notch Watch & Carapace Armoury',
    wealth: CIVIC, types: ['military', 'infrastructure'], residence: false, lot: [16.0, 13.0],
    bodies: [krgBody('notch_guard', 11.6, 8.2, 1, ['krg_notch_guard'], { G: 0.5, sh: 3.6, wall: 0.42, doorW: 1.6 })],
    note: 'southern Labyrinth bypass guardhouse racking glyptodont-carapace pavises, obsidian macanas, and notch braziers'
  });

  add({
    key: 'krg-sunstep-drover-granary',
    name: 'Sunstep Bench Winter Barley & Melinbru Storehouse',
    wealth: MID, types: ['farm', 'market/shop'], residence: false, lot: [16.0, 12.0],
    bodies: [krgBody('granary', 11.4, 7.8, 1, ['krg_melinbru_taproom', 'krg_notch_guard'], { G: 0.4, sh: 3.2, doorW: 1.45 })],
    note: 'fortified seasonal drover storehouse holding Sunstep barley granary bins and sealed melinbru casks'
  });

  IX.sets.add({
    set: 'kraghoul',
    title: 'Kraghoul Pueblo: SW-Labyrinth Obsidian, Glyptodont Carapace, Dalab Giant Hearths & Melinbru Halls',
    culture: 'kraghoul',
    items: L
  });
})(KratorInteriors);
