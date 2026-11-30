/* ======================== Interior set: Jimjam & Skywatch (settlements/jimjam, skywatch) ========================
   Canonical interior set for the Raja's solar capital of Jimjam (43 `jj_*` defs) and the high-altitude
   astronomical sanctuary & moot of Skywatch (`sw_*` defs). Local frame = the builders': origin at plot
   centre on ground, +z front, metres.
   Furniture culture: jimjam (kits/catalog/krator-master-furniture-jimjam.js: poor charpoy, mora, chulha,
   water jars, kist, diya stand & fire niche; common takht, chimney hearth, almanac shelf, 82-day count
   wheels, brass & electric lamps, almirah, carved bed & screen, clerk desk, bazaar counter, trestle table,
   rag-paper vat & almanac block-press; court jharokha seat, gaddi cushion-throne, sunray table, jhula swing,
   New-Fire bowl, banner, strongbox, dream-jali screen, armillary, Handu map table, gnomon pillar, royal
   bath pool, drum chronograph, brass telescope & bell-wheel; plus the 81-day Heretic Wheel shrine and the
   Republic Minder's Collimator), chained to order, talia, iziz, generic and scrap.
   ====================================================================== */
(function (IX) {
  'use strict';
  if (!IX || !IX.sets || IX.sets.byName.jimjam) return;
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle;
  const POOR = 0.2, MID = 0.5, RICH = 0.8, CIVIC = 0.65;
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'], CIV = ['civic'];
  const SEATS = IX.SEAT_TYPES, ITEM = IX.ITEM_ROLES, FOOD = IX.FOOD_ROLES, SURFACE = IX.SURFACE_GROUP;
  const STEEP = { w: 0.9, riser: 0.22, tread: 0.24 };

  if (!IX.CULTURE_FAMILY.jimjam) IX.CULTURE_FAMILY.jimjam = ['order', 'talia', 'iziz', 'generic', 'scrap'];

  const jjKind = function (k, spec, alias, w) {
    if (!IX.PROGRAMS[k]) { IX.PROGRAMS[k] = spec; IX.KIND_ALIAS[k] = alias; IX.KIND_WEIGHT[k] = w || 1.4; }
  };
  jjKind('jj_cottage', {
    require: [{ need: 'charpoy', types: ['bed'], n: 1 }, { need: 'chulha', types: ['stove', 'brazier'], n: 1 },
              { need: 'kist', types: ['storage'], roles: ITEM, n: 1 }, { need: 'water jars', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
    optional: [{ types: ['shrine'], max: 1 }, { types: SEATS, max: 2 }, { types: ['table'], max: 1 }, { types: ['lamp'], max: 2 }, { types: ['screen', 'shelf'], max: 1 }, SURFACE],
    extra: 4.5
  }, ['cottage', 'living', 'bedroom', 'kitchen', 'shrine'], 1.4);
  jjKind('jj_living', {
    require: [{ need: 'hearth', types: ['stove', 'brazier'], n: 1 }, { need: 'takht and seats', types: SEATS, n: 2 },
              { need: 'table', types: ['table'], n: 1 }, { need: 'jars', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
    optional: [{ types: ['shrine'], max: 1 }, { types: ['screen'], max: 2 }, { types: ['storage', 'shelf'], max: 2 }, { types: ['desk'], max: 1 }, { types: SEATS, max: 2 }, { types: ['lamp'], max: 2 }, SURFACE],
    extra: 5
  }, ['living', 'hall', 'kitchen', 'study', 'antechamber'], 1.6);
  jjKind('jj_shop', {
    require: [{ need: 'bazaar counter', types: ['counter'], n: 1 }, { need: 'goods and shelves', types: ['shelf', 'storage', 'vessel', 'stack', 'rack', 'weapon'], n: 2 }],
    optional: [{ types: ['board'], max: 1 }, { types: SEATS, max: 2 }, { types: ['table', 'desk'], max: 1 }, { types: ['lamp'], max: 2 }, { types: ['screen', 'banner'], max: 1 }, SURFACE],
    extra: 5
  }, ['shop', 'market', 'store', 'hall', 'study'], 1.5);
  jjKind('jj_paper_works', {
    require: [{ need: 'vat and almanac press', types: ['workstation'], n: 2 }, { need: 'almanac shelves', types: ['shelf', 'storage'], n: 1 }],
    optional: [{ types: ['board'], max: 1 }, { types: ['table', 'desk'], max: 2 }, { types: SEATS, max: 1 }, { types: ['lamp'], max: 2 }, SURFACE],
    extra: 5
  }, ['workshop', 'study', 'library', 'temple', 'yard'], 1.6);
  jjKind('jj_temple', {
    require: [{ need: 'New-Fire bowl', types: ['brazier', 'altar'], n: 1 }, { need: 'solar monuments', types: ['monument'], n: 2 }, { need: 'dream-jali', types: ['screen'], n: 1 }],
    optional: [{ types: ['monument'], max: 2 }, { types: ['board'], max: 2 }, { types: ['banner'], max: 3 }, { types: ['workstation'], max: 1 }, { types: SEATS, max: 4 }, { types: ['lamp', 'brazier'], max: 4 }, { types: ['shrine'], max: 1 }, SURFACE],
    extra: 6
  }, ['temple', 'shrine', 'hall', 'court', 'plaza', 'rooftop'], 2.2);
  jjKind('jj_heretic_cellar', {
    require: [{ need: '81-day heretic wheel', types: ['shrine'], n: 1 }, { need: 'clerk desk', types: ['desk'], n: 1 }],
    optional: [{ types: ['board'], max: 1 }, { types: ['shelf', 'storage'], max: 3 }, { types: ['workstation'], max: 1 }, { types: ['lamp'], max: 2 }, { types: SEATS, max: 2 }, SURFACE],
    extra: 5
  }, ['shrine', 'study', 'store', 'library'], 1.3);
  jjKind('jj_darbar', {
    require: [{ need: 'gaddi throne', types: ['chair'], n: 1 }, { need: 'jharokha and jhula seats', types: ['seating'], n: 2 }, { need: 'sunray and map tables', types: ['table'], n: 2 }],
    optional: [{ types: ['screen'], max: 2 }, { types: ['banner'], max: 3 }, { types: ['brazier', 'lamp'], max: 4 }, { types: ['monument'], max: 2 }, { types: ['workstation'], max: 1 }, { types: ['storage'], max: 2 }, { types: SEATS, max: 3 }, SURFACE],
    extra: 6
  }, ['court', 'hall', 'living', 'study', 'garden', 'rooftop'], 2.4);
  jjKind('jj_hammam', {
    require: [{ need: 'stepped bath pool', types: ['fountain'], n: 1 }, { need: 'seats', types: SEATS, n: 2 }],
    optional: [{ types: ['screen'], max: 2 }, { types: ['brazier', 'lamp'], max: 3 }, { types: ['vessel', 'storage', 'rack'], max: 2 }],
    extra: 6
  }, ['bath', 'court', 'garden', 'hall'], 1.6);
  jjKind('jj_observatory', {
    require: [{ need: 'telescope and armillary', types: ['monument'], n: 2 }, { need: 'collimator and chronograph', types: ['workstation'], n: 2 }, { need: 'chart table', types: ['table'], n: 1 }],
    optional: [{ types: ['board'], max: 2 }, { types: ['desk'], max: 2 }, { types: ['shelf', 'storage'], max: 3 }, { types: ['lamp'], max: 2 }, { types: SEATS, max: 2 }, SURFACE],
    extra: 5
  }, ['study', 'library', 'rooftop', 'workshop', 'temple', 'court'], 2.0);

  const elderRing = circle(4.6, 12);
  const hideRing = circle(3.6, 12);
  const edge = function (P, x, z) {
    let best = null, bd = Infinity;
    for (let i = 0; i < P.length; i++) {
      const a = P[i], b = P[(i + 1) % P.length], dx = b[0] - a[0], dz = b[1] - a[1], L2 = dx * dx + dz * dz || 1;
      const t = Math.max(0, Math.min(1, ((x - a[0]) * dx + (z - a[1]) * dz) / L2)), q = [a[0] + dx * t, a[1] + dz * t];
      const d = Math.hypot(q[0] - x, q[1] - z); if (d < bd) { bd = d; best = q; }
    }
    return [Math.round(best[0] * 1000) / 1000, Math.round(best[1] * 1000) / 1000];
  };

  const L = [];
  const add = function (it) { it.culture = it.culture || 'jimjam'; L.push(it); return it; };
  const skip = function (key, name, types, why) { L.push({ key: key, name: name, culture: 'jimjam', types: types, skip: why }); };

  /* ---------------- JIMJAM DWELLINGS (70-jj-housing.js) */
  add({ key: 'jj_house_poor_a', name: 'Poor houses A — party-wall pair', wealth: POOR, types: MF, units: 2, lot: [11, 10],
    bodies: [
      { id: 'left', poly: rect(4.0, 7.0, -2.0, 0), y: 0.2, wall: 0.28, roof: 'flat', levels: [{ h: 2.85 }, { h: 2.7 }], doors: [{ at: [-2.0, 3.5], w: 0.95 }], program: [['jj_cottage'], ['bedroom']] },
      { id: 'right', poly: rect(4.0, 7.0, 2.0, 0), y: 0.2, wall: 0.28, roof: 'flat', levels: [{ h: 2.95 }], doors: [{ at: [2.0, 3.5], w: 0.95 }], program: ['jj_cottage'] }] });

  add({ key: 'jj_house_poor_b', name: 'Poor house B — outside stair', wealth: POOR, types: SF, lot: [9, 11],
    bodies: [{ id: 'house', poly: rect(5.6, 7.8), y: 0.2, wall: 0.28, roof: 'flat', stair: STEEP,
      levels: [{ h: 2.9 }, { h: 2.8 }], doors: [{ at: [0, 3.9], w: 1.0 }], program: [['jj_living'], ['bedroom']] }] });

  add({ key: 'jj_house_poor_c', name: 'Poor house C — yard and dome', wealth: POOR, types: SF, lot: [11, 11],
    bodies: [{ id: 'house', poly: rect(7.4, 5.2, 0, -1.2), y: 0.2, wall: 0.28, roof: 'flat',
      levels: [{ h: 3.1 }], doors: [{ at: [0, 1.4], w: 1.05 }], program: ['jj_cottage'] }] });

  add({ key: 'jj_house_mid_a', name: 'Middle house A — stepped terraces', wealth: MID, types: SF, lot: [13, 14],
    bodies: [{ id: 'house', poly: rect(9.8, 10.4), y: 0.3, wall: 0.3, roof: 'flat', stair: STEEP,
      levels: [{ h: 3.3 }, { h: 3.1, poly: rect(9.8, 8.2, 0, -1.1) }, { h: 3.0, poly: rect(7.6, 6.2, -1.1, -2.1) }],
      doors: [{ at: [0, 5.2], w: 1.25 }],
      program: [['jj_living', 'kitchen'], ['bedroom', 'bedroom'], ['study']] }] });

  add({ key: 'jj_house_mid_b', name: 'Middle house B — tower house', wealth: MID, types: SF, lot: [14, 11],
    bodies: [{ id: 'tower', poly: rect(10.6, 7.2), y: 0.3, wall: 0.3, roof: 'flat', stair: STEEP,
      levels: [{ h: 3.3 }, { h: 3.1 }, { h: 3.0 }, { h: 3.0, poly: rect(6.2, 6.2, -2.2, -0.5) }],
      doors: [{ at: [1.2, 3.6], w: 1.2 }],
      program: [['jj_living', 'store'], ['bedroom', 'bedroom'], ['study', 'jj_heretic_cellar'], ['study']] }] });

  add({ key: 'jj_house_mid_c', name: 'Middle house C — shop-house', wealth: MID, types: ['market/shop'].concat(SF), lot: [15, 15],
    bodies: [{ id: 'shophouse', poly: rect(12.0, 11.4), y: 0.3, wall: 0.3, roof: 'flat', stair: STEEP,
      levels: [{ h: 3.5 }, { h: 3.1 }, { h: 3.0 }], doors: [{ at: [0, 5.7], w: 1.5 }],
      program: [['jj_shop', 'store'], ['jj_living', 'kitchen'], ['bedroom', 'bedroom']] }] });

  add({ key: 'jj_house_rich_a', name: 'Rich house A — courtyard mansion', wealth: RICH, types: SF, lot: [27, 27],
    bodies: [
      { id: 'north', poly: rect(22.0, 7.2, 0, -7.6), y: 0.4, wall: 0.35, roof: 'flat', levels: [{ h: 4.0 }, { h: 3.6 }],
        doors: [{ at: [0, -4.0], w: 1.8 }], program: [['jj_darbar', 'jj_living', 'kitchen'], ['bedroom', 'bedroom', 'study']] },
      { id: 'south', poly: rect(22.0, 5.8, 0, 8.3), y: 0.4, wall: 0.34, roof: 'flat', levels: [{ h: 3.8 }, { h: 3.4 }],
        doors: [{ at: [0, 11.2], w: 2.0 }, { at: [0, 5.4], w: 1.6 }], program: [['antechamber', 'store', 'jj_hammam'], ['bedroom', 'library']] }] });

  add({ key: 'jj_house_rich_b', name: 'Rich house B — pavilion villa', wealth: RICH, types: SF, lot: [21, 27],
    bodies: [{ id: 'villa', poly: rect(16.4, 20.6), y: 0.6, wall: 0.36, roof: 'flat',
      levels: [{ h: 4.2 }, { h: 3.8 }], doors: [{ at: [0, 10.3], w: 2.0 }],
      program: [['jj_darbar', 'jj_living', 'kitchen', 'jj_hammam'], ['bedroom', 'bedroom', 'jj_observatory', 'bedroom']] }] });

  add({ key: 'jj_house_rich_c', name: 'Rich house C — tower compound', wealth: RICH, types: SF, lot: [26, 26],
    bodies: [{ id: 'compound', poly: rect(20.4, 10.6, 0, -5.2), y: 0.45, wall: 0.36, roof: 'flat', stair: STEEP,
      levels: [{ h: 4.0 }, { h: 3.6 }, { h: 3.8, poly: rect(9.6, 9.6, -5.4, -5.7) }],
      doors: [{ at: [0, 0.1], w: 1.8 }],
      program: [['jj_living', 'kitchen', 'store'], ['bedroom', 'bedroom', 'library'], ['jj_observatory']] }] });

  /* ---------------- JIMJAM SHOPS (71-jj-shops.js) */
  const shopItem = function (key, name, w, d, workKind, wealth) {
    add({ key: key, name: name, wealth: wealth || MID, types: ['market/shop'].concat(SF), lot: [Math.ceil(w) + 3, Math.ceil(d) + 3],
      bodies: [{ id: 'shop', poly: rect(w - 0.4, d - 0.4), y: 0.3, wall: 0.28, roof: 'flat', stair: STEEP,
        levels: [{ h: 3.4 }, { h: 3.0 }], doors: [{ at: [0, (d - 0.4) / 2], w: 1.3 }],
        program: [[workKind || 'jj_shop', 'store'], ['jj_living', 'bedroom']] }] });
  };
  shopItem('jj_shop_weapons', 'Weaponsmith', 8.4, 9.0, 'smithy', MID);
  shopItem('jj_shop_armor', 'Armourer', 10.2, 8.6, 'smithy', MID);
  shopItem('jj_shop_general', 'General goods', 10.0, 8.4, 'jj_shop', MID);
  shopItem('jj_shop_food', 'Grocer and baker', 9.6, 9.2, 'jj_shop', MID);
  shopItem('jj_shop_alchemy', 'Alchemist & Heretic book-room', 6.4, 8.0, 'jj_heretic_cellar', MID);
  shopItem('jj_shop_textiles', 'Cloth and carpet merchant', 10.0, 8.6, 'jj_shop', MID);
  shopItem('jj_shop_jeweler', 'Jeweller', 6.0, 7.6, 'jj_shop', RICH);
  shopItem('jj_shop_spice', 'Spice and pottery', 8.0, 8.2, 'jj_shop', MID);

  /* ---------------- HOSPITALITY, CIVIC & CELESTIAL (72..75) */
  add({ key: 'jj_inn', name: 'Inn', wealth: MID, types: ['tavern/inn'].concat(MF), units: 3, lot: [36, 40],
    bodies: [
      { id: 'front', poly: rect(30.0, 8.4, 0, 12.0), y: 0.35, wall: 0.34, roof: 'flat', levels: [{ h: 3.8 }, { h: 3.3 }],
        doors: [{ at: [0, 16.2], w: 2.2 }, { at: [0, 7.8], w: 1.8 }], program: [['tavern', 'kitchen', 'jj_shop'], ['dormitory', 'bedroom', 'bedroom']] },
      { id: 'rear', poly: rect(30.0, 8.4, 0, -12.0), y: 0.35, wall: 0.34, roof: 'flat', levels: [{ h: 3.8 }, { h: 3.3 }],
        doors: [{ at: [-6, -7.8], w: 1.6 }, { at: [6, -7.8], w: 1.6 }], program: [['jj_living', 'store', 'stable'], ['dormitory', 'bedroom', 'bedroom']] }] });

  add({ key: 'jj_tavern', name: 'Tavern', wealth: MID, types: ['tavern/inn'], lot: [19, 30],
    bodies: [{ id: 'tavern', poly: rect(14.8, 24.0), y: 0.3, wall: 0.32, roof: 'flat',
      levels: [{ h: 3.8 }, { h: 3.3 }], doors: [{ at: [0, 12.0], w: 1.8 }],
      program: [['tavern', 'kitchen', 'store'], ['dormitory', 'bedroom', 'jj_heretic_cellar']] }] });

  add({ key: 'jj_caravanserai', name: 'Caravanserai', wealth: MID, types: ['tavern/inn', 'market/shop'], lot: [60, 74],
    bodies: [
      { id: 'north', poly: rect(48.0, 7.6, 0, -28.0), y: 0.4, wall: 0.4, roof: 'flat', levels: [{ h: 4.0 }, { h: 3.4 }],
        doors: [{ at: [-12, -24.2], w: 1.8 }, { at: [0, -24.2], w: 1.8 }, { at: [12, -24.2], w: 1.8 }],
        program: [['jj_shop', 'store', 'tavern', 'kitchen'], ['dormitory', 'dormitory', 'bedroom', 'bedroom']] },
      { id: 'south', poly: rect(48.0, 7.6, 0, 28.0), y: 0.4, wall: 0.4, roof: 'flat', levels: [{ h: 4.0 }, { h: 3.4 }],
        doors: [{ at: [-12, 24.2], w: 1.8 }, { at: [12, 24.2], w: 1.8 }],
        program: [['stable', 'store', 'store', 'stable'], ['dormitory', 'dormitory', 'study']] }] });

  add({ key: 'jj_court', name: 'High Law & Handu Land-Tax Court', wealth: RICH, types: CIV, lot: [37, 29],
    bodies: [{ id: 'court', poly: rect(31.0, 22.0), y: 0.6, wall: 0.4, roof: 'flat',
      levels: [{ h: 4.6 }, { h: 4.0 }], doors: [{ at: [0, 11.0], w: 2.4 }],
      program: [['jj_darbar', 'study', 'store'], ['library', 'jj_paper_works', 'study']] }] });

  add({ key: 'jj_library', name: 'Royal Almanac Library & Paper Press', wealth: RICH, types: CIV, lot: [48, 34],
    bodies: [{ id: 'library', poly: rect(42.0, 26.0), y: 0.6, wall: 0.42, roof: 'flat',
      levels: [{ h: 4.6 }, { h: 4.2 }], doors: [{ at: [0, 13.0], w: 2.4 }],
      program: [['library', 'jj_paper_works', 'jj_paper_works'], ['jj_observatory', 'library', 'jj_heretic_cellar']] }] });

  add({ key: 'jj_school', name: 'School of Reckoning', wealth: CIVIC, types: CIV, lot: [34, 32],
    bodies: [{ id: 'school', poly: rect(28.0, 10.0, 0, -7.5), y: 0.4, wall: 0.35, roof: 'flat',
      levels: [{ h: 3.9 }, { h: 3.6 }], doors: [{ at: [0, -2.5], w: 1.8 }],
      program: [['school', 'school', 'jj_paper_works'], ['library', 'jj_observatory']] }] });

  add({ key: 'jj_temple_sun', name: 'Solstice Temple', wealth: RICH, types: ['religious', 'civic'], lot: [54, 90],
    bodies: [{ id: 'sanctuary', poly: rect(36.0, 44.0, 0, -12.0), y: 1.2, wall: 0.5, roof: 'flat', stair: STEEP,
      levels: [{ h: 4.4 }, { h: 4.2, poly: rect(36.0, 26.0, 0, -21.0) }], doors: [{ at: [0, 10.0], w: 3.0 }],
      program: [['jj_temple', 'jj_temple', 'antechamber'], ['jj_observatory', 'jj_paper_works']] }] });

  add({ key: 'jj_palace', name: "Raja's Palace", wealth: 0.92, types: CIV.concat(SF), lot: [116, 94],
    bodies: [{ id: 'palace', poly: rect(68.0, 46.0, 0, -8.0), y: 1.5, wall: 0.55, roof: 'flat', stair: STEEP,
      levels: [{ h: 4.4 }, { h: 4.2, poly: rect(68.0, 32.0, 0, -15.0) }], doors: [{ at: [0, 15.0], w: 3.2 }],
      program: [['jj_darbar', 'jj_darbar', 'jj_hammam', 'kitchen', 'store'], ['jj_darbar', 'jj_observatory', 'bedroom', 'bedroom', 'library']] }] });

  /* ---------------- MILITARY & AGRICULTURE (76..77) */
  add({ key: 'jj_barracks', name: 'Barracks', wealth: CIVIC, types: ['military'], lot: [66, 54],
    bodies: [
      { id: 'west', poly: rect(9.0, 38.0, -22.0, 0), y: 0.4, wall: 0.38, roof: 'flat', levels: [{ h: 3.8 }, { h: 3.4 }],
        doors: [{ at: [-17.5, -8], w: 1.5 }, { at: [-17.5, 8], w: 1.5 }], program: [['barracks', 'armoury', 'kitchen'], ['barracks', 'barracks', 'study']] },
      { id: 'east', poly: rect(9.0, 38.0, 22.0, 0), y: 0.4, wall: 0.38, roof: 'flat', levels: [{ h: 3.8 }, { h: 3.4 }],
        doors: [{ at: [17.5, -8], w: 1.5 }, { at: [17.5, 8], w: 1.5 }], program: [['barracks', 'hall', 'store'], ['barracks', 'barracks', 'store']] }] });

  add({ key: 'jj_fortress', name: 'Fortress — citadel', wealth: CIVIC, types: ['military', 'civic'], lot: [106, 102],
    bodies: [{ id: 'keep', poly: rect(38.0, 28.0, 0, -10.0), y: 1.2, wall: 0.55, roof: 'flat',
      levels: [{ h: 4.8 }, { h: 4.2 }], doors: [{ at: [0, 4.0], w: 2.4 }],
      program: [['jj_darbar', 'barracks', 'armoury', 'store'], ['jj_observatory', 'barracks', 'study', 'store']] }] });

  add({ key: 'jj_farmhouse_a', name: 'Farmhouse A — courtyard and pens', wealth: POOR, types: ['farm'].concat(SF), lot: [24, 22],
    bodies: [{ id: 'house', poly: rect(14.0, 6.8, 0, -4.5), y: 0.2, wall: 0.3, roof: 'flat',
      levels: [{ h: 3.2 }], doors: [{ at: [-2.5, -1.1], w: 1.1 }, { at: [3.5, -1.1], w: 1.4 }], program: ['jj_cottage', 'stable'] }] });

  add({ key: 'jj_farmhouse_b', name: 'Farmhouse B — dome and roof terrace', wealth: MID, types: ['farm'].concat(SF), lot: [22, 18],
    bodies: [{ id: 'house', poly: rect(13.6, 9.6), y: 0.25, wall: 0.3, roof: 'flat',
      levels: [{ h: 3.3 }, { h: 3.0, poly: rect(8.4, 6.8, -2.6, -1.4) }], doors: [{ at: [0, 4.8], w: 1.2 }],
      program: [['jj_living', 'store'], ['bedroom', 'bedroom']] }] });

  add({ key: 'jj_warehouse_a', name: 'Warehouse A — barrel vault', wealth: MID, types: ['industry'], lot: [38, 26],
    bodies: [{ id: 'vault', poly: rect(34.0, 21.0), y: 0.35, wall: 0.4, roof: 'flat',
      levels: [{ h: 5.2 }], doors: [{ at: [-10, 10.5], w: 2.4 }, { at: [0, 10.5], w: 2.4 }, { at: [10, 10.5], w: 2.4 }],
      program: ['store', 'jj_paper_works', 'store'] }] });

  add({ key: 'jj_warehouse_b', name: 'Warehouse B — row of domes', wealth: MID, types: ['industry'], lot: [40, 26],
    bodies: [{ id: 'domes', poly: rect(36.0, 21.0), y: 0.35, wall: 0.4, roof: 'flat',
      levels: [{ h: 5.0 }], doors: [{ at: [-10, 10.5], w: 2.4 }, { at: [10, 10.5], w: 2.4 }],
      program: ['store', 'jj_shop', 'store'] }] });

  skip('jj_amphitheater', 'Amphitheater', ['civic'], 'open tiered stone cavea and stage');
  skip('jj_palace_plaza', 'Great sunray plaza', ['civic'], 'open paved ceremonial plaza and gnomon court');
  skip('jj_wall_seg', 'Wall segment (12 m)', ['military'], 'curtain wall segment');
  skip('jj_wall_tower', 'Wall tower', ['military'], 'bastion tower');
  skip('jj_wall_run', 'Wall run (demo)', ['military'], 'curtain wall run');
  skip('jj_wall_gate', 'Wall gate (2 segments)', ['military'], 'gatehouse carriageway');
  skip('jj_wall_watergate', 'Fortified water-gate & iron sluice portal', ['military'], 'water-gate sluice portal');
  skip('jj_wall_corner', 'Wall corner tower', ['military'], 'bastion corner tower');
  skip('jj_farm_field', 'Farm field', ['farm'], 'irrigated field strips');
  skip('jj_granary', 'Granary — beehive silos', ['farm'], 'beehive grain silos filled from roof hatches');
  skip('jj_windmill', 'Windmill', ['farm'], 'solid cylindrical wind-tower drum');
  skip('jj_furn_market_stall', 'Jimjam market stall frame', ['market/shop'], 'open-sided street bazaar stall');

  /* ---------------- SKYWATCH SANCTUARY, OBSERVATORY & MOOT CHAMBERS (settlements/skywatch) */
  add({ key: 'sw_solstice_sanctuary', name: 'Skywatch Solstice Sanctuary & Collimator Hall', wealth: RICH, types: ['religious', 'civic'], lot: [31, 49],
    bodies: [{ id: 'sanctuary', poly: rect(24.0, 38.0, 0, -2.0), y: 0.6, wall: 0.5, roof: 'flat', stair: STEEP,
      levels: [{ h: 4.4 }, { h: 4.0, poly: rect(24.0, 22.0, 0, -10.0) }], doors: [{ at: [0, 17.0], w: 2.4 }],
      program: [['jj_temple', 'jj_observatory'], ['jj_observatory', 'jj_heretic_cellar']] }] });

  add({ key: 'sw_salvage_assay', name: 'Skywatch Salvage Assay and Optical Yard', wealth: CIVIC, types: ['industry', 'civic'], lot: [25, 21],
    bodies: [{ id: 'assay', poly: rect(19.6, 11.4, 0, -2.2), y: 0.25, wall: 0.38, roof: 'flat',
      levels: [{ h: 4.2 }], doors: [{ at: [0, 3.5], w: 1.8 }], program: ['jj_observatory', 'jj_paper_works', 'store'] }] });

  add({ key: 'sw_beacon_tower', name: 'Skywatch Signal Beacon Tower', wealth: CIVIC, types: ['military', 'civic'], lot: [13, 13],
    bodies: [{ id: 'base', poly: rect(8.6, 8.6), y: 0.4, wall: 0.45, roof: 'flat',
      levels: [{ h: 3.8 }], doors: [{ at: [0, 4.3], w: 1.2 }], program: ['jj_observatory'] }] });

  add({ key: 'sw_convoy_pavilion', name: 'Caravan Factor Pavilion', wealth: MID, types: ['market/shop'].concat(SF), lot: [12, 10],
    bodies: [{ id: 'tent', poly: rect(8.2, 6.8), y: 0.1, wall: 0.15, roof: 'gable', pitch: 0.45,
      levels: [{ h: 3.2 }], doors: [{ at: [0, 3.4], w: 1.4 }], program: ['jj_cottage'] }] });

  add({ key: 'sw_sq_elder_lodge', name: 'Sasquatch Elder Lodge', culture: 'fellgang', wealth: MID, types: SF, lot: [13, 12],
    rooms: [{ id: 'lodge', kind: 'cottage', poly: elderRing, y: 0.1, h: 3.8, doors: [{ at: edge(elderRing, 0, 4.6), w: 1.3 }] }] });

  add({ key: 'sw_sq_hide_lodge', name: 'Sasquatch Hide Lodge', culture: 'fellgang', wealth: POOR, types: SF, lot: [11, 11],
    rooms: [{ id: 'lodge', kind: 'cottage', poly: hideRing, y: 0.1, h: 3.2, doors: [{ at: edge(hideRing, 0, 3.6), w: 1.1 }] }] });

  skip('sw_horizon_ring', '360-Degree Basalt Horizon Ring', ['religious'], 'open megalithic sighting ring');
  skip('sw_step_cistern', 'Vaulted Rock-Cut Step-Cistern', ['infrastructure'], 'stepped water basin');
  skip('sw_wind_furnace', 'Katabatic Wind-Furnace', ['industry'], 'outdoor wind-draft smelter');
  skip('sw_skarn_adit', 'Skarn Mine Adit', ['industry'], 'mine portal headframe');

  IX.sets.add({ set: 'jimjam', title: 'Jimjam & Skywatch: solar courts, almanac presses & observatories', culture: 'jimjam', items: L });
})(typeof KratorInteriors === 'undefined' ? null : KratorInteriors);
