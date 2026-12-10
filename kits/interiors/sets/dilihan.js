/* ======================== Interior set: Dilihan Province ========================
   Dilihan Province (Autonomous Veterans' Council — Iziz-by-Letter):
   1/4 Jamtokku fired oxblood/red brick + 3/4 Iziz Vernacular halls:
   Veterans' Council Charter & Memorial Hall, Aidol Seized Republican
   Clockwork Reverse-Engineering Arsenal, Salpan Dellu #1 Potash Assay
   Office & Mess, Cut Hyperbamboo & Measure-Melon Commissary Depot,
   Iziz-by-Letter Bilingual Chancery, Garrison Charpoy Barracks, and
   Veteran Settler's Zeer-Cooled Courtyard Residence — furnished from
   the 14 bespoke Dilihan catalog pieces + Iziz/Jimjam/Talia fallbacks.
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle;
  const POOR = 0.34, MID = 0.58, RICH = 0.84, CIVIC = 0.78;
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'];
  const SEATS = IX.SEAT_TYPES, ITEM = IX.ITEM_ROLES, FOOD = IX.FOOD_ROLES, SURFACE = IX.SURFACE_GROUP;
  if (!IX.CULTURE_FAMILY.dilihan) IX.CULTURE_FAMILY.dilihan = ['iziz', 'jimjam', 'talia', 'generic'];

  const dilKind = function (k, spec, alias, w) {
    if (!IX.PROGRAMS[k]) {
      IX.PROGRAMS[k] = spec;
      IX.KIND_ALIAS[k] = alias;
      IX.KIND_WEIGHT[k] = w == null ? 1.4 : w;
    }
  };
  dilKind('dil_council_hall', {
    require: [{ need: 'charter table', types: ['table'], n: 1 }, { need: 'sidkin chairs', types: SEATS, n: 2 }, { need: 'memorial shrine', types: ['shrine'], n: 1 }],
    optional: [{ types: ['screen'], max: 2 }, { types: ['desk'], max: 1 }, { types: ['lamp'], max: 2 }, SURFACE],
    extra: 6
  }, ['hall', 'study', 'committee', 'audience', 'shrine'], 1.6);
  dilKind('dil_aidol_workshop', {
    require: [{ need: 'clockwork assay bench', types: ['workstation'], n: 2 }, { need: 'parts cabinet', types: ['storage'], roles: ITEM, n: 1 }],
    optional: [{ types: SEATS, max: 2 }, { types: ['storage', 'shelf', 'rack'], max: 2 }, { types: ['lamp'], max: 1 }, SURFACE],
    extra: 6
  }, ['workshop', 'study', 'smithy', 'armoury', 'store'], 1.6);
  dilKind('dil_salpan_office', {
    require: [{ need: 'potash weigh counter', types: ['counter'], n: 1 }, { need: 'scribe desk', types: ['desk'], n: 1 }, { need: 'sample cabinet', types: ['storage'], roles: ITEM, n: 1 }],
    optional: [{ types: SEATS, max: 2 }, { types: ['lamp'], max: 1 }, SURFACE],
    extra: 5
  }, ['shop', 'study', 'store', 'market'], 1.5);
  dilKind('dil_salpan_mess', {
    require: [{ need: 'chulha hearth', types: ['stove'], n: 1 }, { need: 'zeer & larder', types: ['storage'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }, { need: 'mess table', types: ['table'], n: 1 }, { need: 'benches', types: SEATS, n: 2 }],
    optional: [{ types: ['storage'], max: 2 }, { types: ['lamp'], max: 1 }, SURFACE],
    extra: 5
  }, ['kitchen', 'living', 'tavern', 'hall'], 1.5);
  dilKind('dil_cut_depot', {
    require: [{ need: 'weigh counter', types: ['counter'], n: 1 }, { need: 'melon & bamboo racks', types: ['storage'], roles: FOOD, anchors: ['floor', 'wall'], n: 2 }],
    optional: [{ types: ['storage', 'shelf', 'rack', 'stack'], max: 3 }, { types: SEATS, max: 1 }, SURFACE],
    extra: 5
  }, ['store', 'shop', 'kitchen', 'market'], 1.5);
  dilKind('dil_veteran_home', {
    require: [{ need: 'charpoy bed', types: ['bed'], n: 1 }, { need: 'chulha hearth', types: ['stove'], n: 1 }, { need: 'kit cabinet', types: ['storage'], roles: ITEM, n: 1 }, { need: 'zeer cooler', types: ['storage'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
    optional: [{ types: ['screen'], max: 1 }, { types: ['table'], max: 1 }, { types: SEATS, max: 2 }, { types: ['lamp'], max: 1 }, SURFACE],
    extra: 5
  }, ['cottage', 'living', 'bedroom', 'kitchen'], 1.5);
  dilKind('dil_garrison_bunk', {
    require: [{ need: 'charpoy beds', types: ['bed'], n: 2 }, { need: 'kit cabinet', types: ['storage'], roles: ITEM, n: 1 }],
    optional: [{ types: ['bed'], max: 4 }, { types: SEATS, max: 2 }, { types: ['lamp'], max: 1 }],
    extra: 4
  }, ['dormitory', 'barracks', 'bedroom'], 1.4);

  const L = [];
  const add = function (it) { it.culture = 'dilihan'; L.push(it); return it; };

  const dilBody = function (id, w, d, n, program, o) {
    o = o || {};
    const cx = o.cx == null ? 0 : o.cx;
    const cz = o.cz == null ? 0 : o.cz;
    const sh = o.sh == null ? 3.3 : o.sh;
    const doorX = o.doorX == null ? 0 : o.doorX;
    const doorW = o.doorW == null ? 1.4 : o.doorW;
    return {
      id: id, poly: rect(w, d, cx, cz), y: o.G == null ? 0.45 : o.G,
      levels: Array.from({ length: n }, function () { return { h: sh }; }),
      wall: o.wall == null ? 0.28 : o.wall, roof: o.roof || 'flat',
      doors: o.doors || [{ at: [cx + doorX, cz + d / 2], w: doorW }],
      program: program
    };
  };

  add({ key: 'dil-veterans-council-hall', name: "Dilihan Autonomous Veterans' Council & Memorial Hall", wealth: RICH, types: ['civic'], residence: false, lot: [24.0, 18.0],
    bodies: [dilBody('council_hall', 16.8, 11.4, 2, [['dil_council_hall', 'dil_salpan_office'], ['dil_council_hall', 'study']], { G: 0.55, sh: 3.8, doorW: 1.8 })],
    note: "Iziz-by-Letter Autonomous Veterans' Council chamber with bilingual charter table, Jamtokku sid'kin armchairs, oxblood-brick jali screens and legion standard memorial shrine" });

  add({ key: 'dil-aidol-clockwork-arsenal', name: 'Aidol Seized Republican Clockwork & Lockplate Arsenal', wealth: CIVIC, types: ['industry', 'civic'], residence: false, lot: [20.0, 15.0],
    bodies: [dilBody('aidol_arsenal', 13.6, 9.4, 1, ['dil_aidol_workshop', 'store'], { G: 0.45, sh: 3.6, doorW: 1.6 })],
    note: 'border armoury where Dilihan gunsmiths reverse-engineer confiscated Republican flint/percussion lockplates and escapement gears' });

  add({ key: 'dil-salpan-dellu-potash-house', name: 'Salpan Dellu #1 Potash Assay Office & Crew Mess', wealth: MID, types: ['industry', 'market/shop'], residence: false, lot: [21.0, 16.0],
    bodies: [dilBody('salpan_house', 14.4, 9.8, 2, [['dil_salpan_office', 'dil_salpan_mess'], ['study', 'store']], { G: 0.4, sh: 3.4, doorW: 1.5 })],
    note: 'oxblood-brick and warm-render potash works counting-house with sample cabinets, weigh counters, chulha hearth and zeer cooling jars' });

  add({ key: 'dil-cut-hyperbamboo-depot', name: 'The Cut Hyperbamboo & Quantized Measure-Melon Commissary', wealth: POOR, types: ['market/shop', 'industry'], residence: false, lot: [17.0, 14.0],
    bodies: [dilBody('cut_depot', 11.2, 8.2, 1, ['dil_cut_depot', 'store'], { G: 0.35, sh: 3.2, doorW: 1.5 })],
    note: 'frontier commissary storing seasoned Cut hyperbamboo culms and seal-stamped quantized measure-melons on bamboo racks' });

  add({ key: 'dil-iziz-by-letter-chancery', name: 'Iziz-by-Letter Bilingual Dispatch & Seal Chancery', wealth: CIVIC, types: ['civic'], residence: false, lot: [16.0, 16.0],
    bodies: [{ id: 'chancery_oct', poly: circle(5.8, 8), y: 0.6, levels: [{ h: 3.6 }, { h: 3.4 }], wall: 0.32, roof: 'flat',
      doors: [{ at: [0, +(5.8 * Math.cos(Math.PI / 8)).toFixed(3)], w: 1.4 }],
      program: [['dil_salpan_office'], ['dil_council_hall']] }],
    note: 'octagonal bilingual chancery drafting straight-stroke Izani imperial dispatches alongside rounded Jamtokku provincial registers' });

  add({ key: 'dil-garrison-charpoy-barracks', name: 'Veteran March-Guard Charpoy Barracks', wealth: MID, types: MF, units: 2, lot: [19.0, 14.0],
    bodies: [
      dilBody('west_bunk', 7.6, 8.0, 1, ['dil_veteran_home'], { cx: -4.0, G: 0.45, sh: 3.2 }),
      dilBody('east_bunk', 7.6, 8.0, 1, ['dil_garrison_bunk', 'dil_salpan_mess'], { cx: 4.0, G: 0.45, sh: 3.2 })
    ],
    note: 'ventilated 1/4 oxblood-brick garrison ranges cooled by pierced jali screens, evaporative zeer stands and hyperbamboo charpoy beds' });

  add({ key: 'dil-veteran-courtyard-house', name: "Legion Veteran Settler's Jali-Screen House", wealth: RICH, types: SF, lot: [17.0, 15.6],
    bodies: [dilBody('veteran_house', 10.8, 8.8, 2, [['dil_salpan_mess', 'study'], ['dil_veteran_home', 'bedroom']], { G: 0.5, sh: 3.35, doorW: 1.4 })],
    note: "retired legionnaire household blending Iziz orange vernacular render with Jamtokku oxblood brick, jali screens, sid'kin chairs and zeer water coolers" });

  IX.sets.add({
    set: 'dilihan',
    title: "Dilihan Province: Autonomous Veterans' Council, Salpan Dellu Potash Works & Cut Frontier",
    culture: 'dilihan',
    items: L
  });
})(KratorInteriors);
