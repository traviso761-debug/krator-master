/* ======================== Interior set: Dasri — Jabal & Wadi Oasis (kits/dasri) ========================
   The interiors of the Dasri building kit (kits/dasri/src/50..66): Sana'a, Shibam & Dar al-Hajar Jabal
   tower-houses, souq arcades, salt wakalas, tannur bakeries, qishr & spice khans, rock-palaces, and
   zabur/qadad wadi oasis houses. Local frame = the builders': origin at plot centre on ground, +z front.
   Furniture culture: dasri (kits/catalog/krator-master-furniture-dasri.js: mafraj diwan, double tannur oven,
   qishr brazier hearth, halite tally scale, incense sorting table, carved juss-gypsum cupboard), chained to
   eastabyss, iziz, nomad, generic and scrap.
   ====================================================================== */
(function (IX) {
  'use strict';
  if (!IX || !IX.sets || IX.sets.byName.dasri) return;
  const SH = IX.sets.shape, rect = SH.rect;
  const POOR = 0.2, MID = 0.5, RICH = 0.8, CIVIC = 0.65;
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'], CIV = ['civic'];
  const SEATS = IX.SEAT_TYPES, ITEM = IX.ITEM_ROLES, FOOD = IX.FOOD_ROLES, SURFACE = IX.SURFACE_GROUP;
  const STEEP = { w: 0.85, riser: 0.22, tread: 0.24 };

  if (!IX.CULTURE_FAMILY.dasri) IX.CULTURE_FAMILY.dasri = ['eastabyss', 'iziz', 'nomad', 'generic', 'scrap'];

  const dsKind = function (k, spec, alias, w) {
    if (!IX.PROGRAMS[k]) { IX.PROGRAMS[k] = spec; IX.KIND_ALIAS[k] = alias; IX.KIND_WEIGHT[k] = w || 1.4; }
  };
  dsKind('ds_mafraj', {
    require: [{ need: 'diwan', types: ['seating'], n: 2 }, { need: 'qishr hearth', types: ['brazier', 'stove'], n: 1 }, { need: 'cupboard', types: ['storage'], roles: ITEM, n: 1 }],
    optional: [{ types: ['table'], max: 2 }, { types: SEATS, max: 3 }, { types: ['rug', 'banner', 'art'], max: 2 }, { types: ['lamp'], max: 2 }, SURFACE],
    extra: 5
  }, ['living', 'hall', 'study', 'antechamber', 'court'], 1.6);
  dsKind('ds_tannur', {
    require: [{ need: 'tannur oven', types: ['stove'], n: 1 }, { need: 'food', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
    optional: [{ types: ['storage', 'shelf', 'rack', 'stack'], max: 3 }, { types: ['table'], max: 1 }, SURFACE],
    extra: 5
  }, ['kitchen', 'bakery', 'yard', 'cottage'], 1.2);
  dsKind('ds_spice_shop', {
    require: [{ need: 'scales and sorting', types: ['workstation'], n: 2 }, { need: 'goods', types: ['storage', 'shelf', 'stack', 'vessel'], n: 1 }],
    optional: [{ types: ['counter', 'table'], max: 1 }, { types: ['storage', 'shelf', 'stack', 'rack', 'vessel'], max: 3 }, { types: ['tool', 'supply'], max: 2 }, { types: SEATS, max: 1 }, { types: ['lamp'], max: 1 }, SURFACE],
    extra: 5
  }, ['shop', 'store', 'workshop', 'market', 'yard'], 1.5);
  dsKind('ds_wadi_cottage', {
    require: [{ need: 'bed', types: ['bed'], n: 1 }, { need: 'hearth', types: ['stove', 'brazier'], n: 1 },
              { need: 'chest', types: ['storage'], roles: ITEM, n: 1 }, { need: 'food', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
    optional: [{ types: ['vessel'], max: 2 }, { types: ['storage', 'stack'], max: 2 }, { types: ['loom', 'workstation', 'tool', 'supply'], max: 2 }, { types: SEATS, max: 2 }, { types: ['table'], max: 1 }, { types: ['rug', 'art', 'banner'], max: 1 }, { types: ['lamp'], max: 1 }, SURFACE],
    extra: 4.5
  }, ['cottage', 'hall', 'bedroom', 'kitchen'], 1.4);
  dsKind('ds_wadi_living', {
    require: [{ need: 'hearth', types: ['brazier', 'stove'], n: 1 }, { need: 'table', types: ['table'], n: 1 }, { need: 'seats', types: SEATS, n: 2 },
              { need: 'food', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
    optional: [{ types: ['vessel', 'storage', 'shelf', 'rack'], max: 2 }, { types: ['loom', 'workstation'], max: 1 }, { types: SEATS, max: 2 }, { types: ['rug', 'banner', 'art'], max: 2 }, { types: ['lamp'], max: 1 }, SURFACE],
    extra: 5
  }, ['living', 'hall', 'kitchen'], 1.6);
  dsKind('ds_wadi_bedroom', {
    require: [{ need: 'bed', types: ['bed'], n: 1 }, { need: 'chest', types: ['storage'], roles: ITEM, n: 1 }],
    optional: [{ types: ['storage', 'vessel'], max: 2 }, { types: ['rug', 'art', 'banner'], max: 1 }, { types: ['lamp'], max: 1 }, SURFACE],
    extra: 4.5
  }, ['bedroom', 'cottage'], 1.0);
  dsKind('ds_khan_dorm', {
    require: [{ need: 'khan bunks', types: ['bed'], n: 2 }, { need: 'traveller chest', types: ['storage'], roles: ITEM, n: 1 }],
    optional: [{ types: ['bed'], max: 4 }, { types: ['storage', 'vessel', 'stack'], max: 3 }, { types: ['lamp'], max: 1 }],
    extra: 4
  }, ['dormitory', 'barracks', 'bedroom'], 1.8);
  dsKind('ds_salt_works', {
    require: [{ need: 'salt scale', types: ['workstation'], n: 1 }, { need: 'salt bales and blocks', types: ['storage', 'stack', 'vessel'], n: 2 }],
    optional: [{ types: ['tool', 'supply'], max: 3 }, { types: ['storage', 'stack', 'vessel'], max: 4 }, { types: ['workstation'], max: 1 }, SURFACE],
    extra: 4
  }, ['store', 'shop', 'workshop', 'market', 'yard'], 1.6);
  dsKind('ds_gypsum_kiln', {
    require: [{ need: 'gypsum mill', types: ['workstation', 'loom'], n: 1 }, { need: 'plaster sacks', types: ['storage', 'stack'], n: 1 }],
    optional: [{ types: ['tool', 'supply'], max: 2 }, { types: ['storage', 'stack', 'vessel'], max: 3 }, { types: ['workstation'], max: 1 }, SURFACE],
    extra: 4.5
  }, ['workshop', 'store', 'yard'], 1.5);

  const L = [];
  const add = function (it) { it.culture = it.culture || 'dasri'; L.push(it); return it; };
  const skip = function (key, name, types, why) { L.push({ key: key, name: name, culture: 'dasri', types: types, skip: why }); };

  /* ---------------- URBAN JABAL TOWER-HOUSES (50-ds-jabal-dwell.js) */
  add({ key: 'ds_jabal_house_poor', name: 'Jabal artisan tower-house (4 storeys)', wealth: POOR, types: SF, lot: [9, 10],
    bodies: [{ id: 'tower', poly: rect(5.8, 6.5), y: 0.2, wall: 0.3, roof: 'flat', stair: STEEP,
      levels: [{ h: 3.0 }, { h: 2.85 }, { h: 2.85 }, { h: 2.85 }],
      doors: [{ at: [0, 3.25], w: 1.15 }],
      program: [['store'], ['ds_tannur'], ['bedroom'], ['ds_mafraj']] }],
    note: 'four-storey Sanaa/Shibam artisan tower-house: basalt store below, tannur kitchen, sleeping floor and rooftop mafraj' });

  add({ key: 'ds_jabal_house_mid', name: 'Jabal burgher tower-house (5 storeys)', wealth: MID, types: SF, lot: [11, 12],
    bodies: [{ id: 'tower', poly: rect(7.6, 8.2), y: 0.25, wall: 0.32, roof: 'flat', stair: STEEP,
      levels: [{ h: 3.1 }, { h: 2.95 }, { h: 2.95 }, { h: 2.95 }, { h: 3.0 }],
      doors: [{ at: [0, 4.1], w: 1.25 }],
      program: [['store', 'antechamber'], ['ds_tannur', 'store'], ['bedroom', 'bedroom'], ['living', 'study'], ['ds_mafraj']] }],
    note: 'five-storey burgher tower-house crowned by a qamariya-lit mafraj reception room' });

  add({ key: 'ds_jabal_house_rich', name: 'Jabal salt-merchant tower-house (6 storeys)', wealth: RICH, types: SF, lot: [14, 14],
    bodies: [{ id: 'tower', poly: rect(10.2, 10.6), y: 0.3, wall: 0.35, roof: 'flat', stair: STEEP,
      levels: [{ h: 3.3 }, { h: 3.1 }, { h: 3.1 }, { h: 3.1 }, { h: 3.1 }, { h: 3.3 }],
      doors: [{ at: [0, 5.3], w: 1.45 }],
      program: [['antechamber', 'ds_spice_shop'], ['ds_tannur', 'store'], ['living', 'bedroom'], ['bedroom', 'bedroom'], ['study', 'library'], ['ds_mafraj']] }],
    note: 'six-storey salt-merchant tower-house: ground counting room, kitchen, family floors, library and grand mafraj' });

  add({ key: 'ds_jabal_corner_tower', name: 'Jabal street-corner tower-house', wealth: MID, types: SF, lot: [12, 12],
    bodies: [{ id: 'tower', poly: rect(8.6, 8.6), y: 0.25, wall: 0.32, roof: 'flat', stair: STEEP,
      levels: [{ h: 3.1 }, { h: 2.95 }, { h: 2.95 }, { h: 3.0 }],
      doors: [{ at: [0, 4.3], w: 1.25 }, { at: [4.3, 0], w: 1.15 }],
      program: [['ds_spice_shop', 'store'], ['ds_tannur', 'living'], ['bedroom', 'bedroom'], ['ds_mafraj']] }] });

  add({ key: 'ds_jabal_mansion_stepped', name: 'Jabal stepped cliff mansion', wealth: RICH, types: SF, lot: [18, 19],
    bodies: [{ id: 'mansion', poly: rect(13.4, 14.8), y: 0.35, wall: 0.38, roof: 'flat', stair: STEEP,
      levels: [{ h: 3.5 }, { h: 3.3 }, { h: 3.3, poly: rect(13.4, 10.6, 0, -2.1) }, { h: 3.4, poly: rect(13.4, 7.2, 0, -3.8) }],
      doors: [{ at: [0, 7.4], w: 1.6 }],
      program: [['antechamber', 'ds_spice_shop', 'store'], ['ds_tannur', 'living', 'bedroom'], ['bedroom', 'bedroom', 'study'], ['ds_mafraj']] }],
    note: 'cascading Dar al-Hajar terraced cliff mansion stepping back to the high mafraj' });

  /* ---------------- URBAN JABAL TRADES & CIVIC (54-ds-jabal-trade.js, 58-ds-jabal-civic.js) */
  add({ key: 'ds_jabal_souq_row', name: 'Jabal souq arcade and flats (4 storeys)', wealth: MID, types: ['market/shop'].concat(MF), units: 2, lot: [15, 11],
    bodies: [{ id: 'souq', poly: rect(11.6, 7.2), y: 0.2, wall: 0.3, roof: 'flat', stair: STEEP,
      levels: [{ h: 3.4 }, { h: 2.9 }, { h: 2.9 }, { h: 2.9 }],
      doors: [{ at: [-3.65, 3.6], w: 1.8 }, { at: [3.65, 3.6], w: 1.8 }, { at: [5.8, 0], w: 1.1 }],
      program: [['ds_spice_shop', 'shop'], ['ds_tannur', 'living'], ['bedroom', 'bedroom'], ['ds_mafraj', 'bedroom']] }] });

  add({ key: 'ds_jabal_salt_warehouse', name: 'Train of Jabal salt factor warehouse', wealth: MID, types: ['industry', 'market/shop'], lot: [16, 14],
    bodies: [{ id: 'wakala', poly: rect(12.2, 10.4), y: 0.3, wall: 0.35, roof: 'flat',
      levels: [{ h: 4.2 }, { h: 3.2 }],
      doors: [{ at: [0, 5.2], w: 2.0 }],
      program: [['ds_salt_works', 'store', 'store'], ['study', 'ds_salt_works']] }] });

  add({ key: 'ds_jabal_brazier', name: 'Jabal copper and brass brazier', wealth: MID, types: ['industry'].concat(SF), lot: [12, 11],
    bodies: [{ id: 'shop', poly: rect(8.4, 7.8), y: 0.2, wall: 0.3, roof: 'flat', stair: STEEP,
      levels: [{ h: 3.4 }, { h: 2.9 }, { h: 2.9 }],
      doors: [{ at: [0, 3.9], w: 1.6 }],
      program: [['smithy', 'store'], ['ds_tannur', 'living'], ['bedroom', 'bedroom']] }] });

  add({ key: 'ds_jabal_bakery', name: 'Jabal tannur bakery (3 storeys)', wealth: MID, types: ['market/shop'].concat(SF), lot: [11, 11],
    bodies: [{ id: 'bakery', poly: rect(7.8, 7.6), y: 0.2, wall: 0.3, roof: 'flat', stair: STEEP,
      levels: [{ h: 3.3 }, { h: 2.9 }, { h: 2.9 }],
      doors: [{ at: [0, 3.8], w: 1.5 }],
      program: [['ds_tannur', 'shop'], ['living', 'store'], ['bedroom', 'bedroom']] }] });

  add({ key: 'ds_jabal_weaver_dyer', name: 'Jabal weaver and dyer house (4 storeys)', wealth: MID, types: ['industry'].concat(SF), lot: [13, 12],
    bodies: [{ id: 'house', poly: rect(9.2, 8.6), y: 0.2, wall: 0.3, roof: 'flat', stair: STEEP,
      levels: [{ h: 3.3 }, { h: 2.9 }, { h: 2.9 }],
      doors: [{ at: [0, 4.3], w: 1.5 }],
      program: [['workshop', 'store'], ['ds_tannur', 'living'], ['bedroom', 'bedroom']] }] });

  add({ key: 'ds_jabal_spice_khan', name: 'Jabal coffee and spice samsarah (4 storeys)', wealth: RICH, types: ['market/shop', 'tavern/inn'], lot: [15, 14],
    bodies: [{ id: 'khan', poly: rect(11.0, 10.2), y: 0.25, wall: 0.32, roof: 'flat', stair: STEEP,
      levels: [{ h: 3.6 }, { h: 3.1 }, { h: 3.1 }],
      doors: [{ at: [0, 5.1], w: 1.8 }],
      program: [['ds_spice_shop', 'tavern', 'store'], ['ds_khan_dorm', 'study'], ['ds_mafraj', 'ds_wadi_bedroom']] }] });

  add({ key: 'ds_jabal_caravanserai', name: 'Train of Jabal salt caravanserai (Funduq)', wealth: MID, types: ['tavern/inn', 'market/shop'], lot: [26, 26],
    bodies: [
      { id: 'north', poly: rect(20.4, 5.4, 0, -7.5), y: 0.25, wall: 0.34, roof: 'flat', levels: [{ h: 3.6 }, { h: 3.1 }],
        doors: [{ at: [-4, -4.8], w: 1.4 }, { at: [4, -4.8], w: 1.4 }], program: [['ds_salt_works', 'store', 'ds_tannur'], ['ds_khan_dorm', 'ds_wadi_bedroom', 'ds_wadi_bedroom']] },
      { id: 'south', poly: rect(20.4, 5.2, 0, 7.6), y: 0.25, wall: 0.34, roof: 'flat', levels: [{ h: 3.6 }, { h: 3.1 }],
        doors: [{ at: [-5.5, 5.0], w: 1.4 }, { at: [5.5, 5.0], w: 1.4 }], program: [['tavern', 'store'], ['ds_khan_dorm', 'ds_mafraj']] }] });

  add({ key: 'ds_jabal_rock_palace', name: 'Sheikh of Jabal rock-palace and mafraj citadel', wealth: RICH, types: CIV.concat(SF), lot: [22, 24],
    bodies: [{ id: 'palace', poly: rect(16.8, 18.0), y: 0.5, wall: 0.4, roof: 'flat', stair: STEEP,
      levels: [{ h: 3.9 }, { h: 3.5 }, { h: 3.6, poly: rect(16.8, 12.6, 0, -2.7) }],
      doors: [{ at: [0, 9.0], w: 2.0 }],
      program: [['antechamber', 'hall', 'ds_tannur', 'store'], ['living', 'bedroom', 'bedroom', 'study'], ['ds_mafraj', 'study']] }] });

  add({ key: 'ds_jabal_hammam_cistern', name: 'Jabal domed hammam and qadad birka cistern', wealth: CIVIC, types: CIV, lot: [17, 16],
    bodies: [{ id: 'hammam', poly: rect(13.0, 12.0), y: 0.2, wall: 0.35, roof: 'flat',
      levels: [{ h: 4.4 }], doors: [{ at: [0, 6.0], w: 1.6 }], program: ['antechamber', 'bath', 'ds_mafraj'] }] });

  skip('ds_jabal_bazaar_gate', 'Bab al-Jabal fortified bazaar gate', ['civic', 'military'], 'an open vaulted bazaar gate passage flanked by solid bastion towers');
  skip('ds_jabal_call_tower', 'Jabal brick-and-gypsum watch and call tower', ['civic'], 'a narrow vertical tower shaft served by an internal spiral climb');

  /* ---------------- WADI VILLAGE DWELLINGS & WORKS (62-ds-village-dwell.js, 66-ds-village-works.js) */
  add({ key: 'ds_vil_house_poor', name: 'Dasri village zabur house (1 storey)', wealth: POOR, types: SF, lot: [9, 9],
    bodies: [{ id: 'house', poly: rect(5.8, 6.2), y: 0.15, wall: 0.3, roof: 'flat',
      levels: [{ h: 3.1 }], doors: [{ at: [0, 3.1], w: 1.05 }], program: ['ds_wadi_cottage'] }] });

  add({ key: 'ds_vil_house_mid', name: 'Dasri stepped wadi house (2 storeys)', wealth: MID, types: SF, lot: [11, 12],
    bodies: [{ id: 'house', poly: rect(7.8, 8.4), y: 0.2, wall: 0.32, roof: 'flat',
      levels: [{ h: 3.1 }, { h: 2.9, poly: rect(7.8, 6.0, 0, -1.2) }], doors: [{ at: [0, 4.2], w: 1.15 }],
      program: [['ds_tannur', 'ds_wadi_living'], ['ds_wadi_bedroom', 'ds_wadi_bedroom']] }] });

  add({ key: 'ds_vil_house_elder', name: 'Dasri village elder house (3 storeys)', wealth: RICH, types: SF, lot: [13, 14],
    bodies: [{ id: 'house', poly: rect(9.8, 10.4), y: 0.25, wall: 0.34, roof: 'flat', stair: STEEP,
      levels: [{ h: 3.2 }, { h: 3.0 }, { h: 3.1, poly: rect(9.8, 7.6, 0, -1.4) }], doors: [{ at: [0, 5.2], w: 1.3 }],
      program: [['ds_tannur', 'store', 'ds_wadi_living'], ['ds_wadi_bedroom', 'ds_wadi_bedroom'], ['ds_mafraj']] }] });

  add({ key: 'ds_vil_compound', name: 'Dasri walled camel and goat compound', wealth: POOR, types: ['farm'].concat(SF), lot: [16, 16],
    bodies: [{ id: 'house', poly: rect(11.6, 5.6, 0, -3.2), y: 0.15, wall: 0.3, roof: 'flat',
      levels: [{ h: 3.1 }], doors: [{ at: [-2.2, -0.4], w: 1.1 }, { at: [2.8, -0.4], w: 1.4 }], program: ['ds_wadi_cottage', 'stable'] }] });

  add({ key: 'ds_vil_salt_shed', name: 'Dasri salt-drying pans and halite block shed', wealth: POOR, types: ['industry'], lot: [15, 12],
    bodies: [{ id: 'shed', poly: rect(7.4, 5.4, 0, -1.8), y: 0.15, wall: 0.28, roof: 'flat',
      levels: [{ h: 3.2 }], doors: [{ at: [0, 0.9], w: 1.5 }], program: ['ds_salt_works'] }] });

  add({ key: 'ds_vil_potter_kiln', name: 'Dasri clay and qadad-lime kiln', wealth: POOR, types: ['industry'], lot: [12, 11],
    bodies: [{ id: 'shed', poly: rect(6.2, 5.0, -1.2, -1.4), y: 0.15, wall: 0.28, roof: 'flat',
      levels: [{ h: 3.0 }], doors: [{ at: [-1.2, 1.1], w: 1.2 }], program: ['ds_gypsum_kiln'] }] });

  add({ key: 'ds_vil_oasis_qasr', name: 'Dasri fortified desert oasis qasr', wealth: RICH, types: ['civic', 'military'].concat(SF), lot: [28, 26],
    bodies: [{ id: 'qasr', poly: rect(20.0, 18.6), y: 0.4, wall: 0.42, roof: 'flat', stair: STEEP,
      levels: [{ h: 3.8 }, { h: 3.4 }], doors: [{ at: [0, 9.3], w: 2.0 }],
      program: [['antechamber', 'barracks', 'ds_tannur', 'ds_salt_works'], ['ds_mafraj', 'ds_wadi_bedroom', 'ds_wadi_bedroom', 'study']] }] });

  /* ---------------- ESPER CATCH-BOWL OASIS HOUSES, KHAN & SOLTA SALT/GYPSUM SHEDS */
  add({ key: 'esper_vern_house_poor_c', name: 'Esper oasis panel house (Dasri household)', wealth: POOR, types: SF, lot: [9, 10],
    bodies: [{ id: 'house', poly: rect(6.2, 6.0), y: 0.6, levels: [{ h: 2.7 }], wall: 0.1, roof: 'hip', pitch: 0.66,
      doors: [{ at: [-0.6, 3.0], w: 0.95 }], program: ['ds_wadi_cottage'] }],
    note: 'Esper Catch-Bowl oasis household on vern_house_poor_c: floor bed-roll, daytime mat stack, sweat-cooled zir jar stand and hearth' });

  add({ key: 'esper_vern_house_mid_a', name: 'Esper oasis plaster townhouse (Dasri household)', wealth: MID, types: SF, lot: [10, 13],
    bodies: [{ id: 'house', poly: rect(8.4, 8.8), y: 0.4, levels: [{ h: 3.35 }, { h: 3.0 }], wall: 0.3, roof: 'gable', pitch: 0.52,
      doors: [{ at: [-1.6, 4.4], w: 1.15 }], program: [['ds_wadi_living', 'ds_tannur'], ['ds_wadi_bedroom', 'ds_wadi_bedroom']] }],
    note: 'Esper Catch-Bowl two-storey plaster house on vern_house_mid_a: qishr hearth & zir jar below, Dasri sleeping rooms above' });

  add({ key: 'esper_vern_house_mid_b', name: 'Esper oasis setback house (Dasri two-unit household)', wealth: MID, types: MF, units: 2, lot: [12, 11],
    bodies: [{ id: 'lower', poly: rect(9.4, 9.0), y: 0.35, levels: [{ h: 3.4 }], wall: 0.3, roof: 'flat',
      doors: [{ at: [-2.6, 4.5], w: 1.1 }, { at: [2.6, 4.5], w: 1.1 }], program: ['ds_wadi_living', 'ds_tannur', 'ds_wadi_bedroom', 'ds_wadi_bedroom'] },
      { id: 'upper', poly: rect(6.2, 5.6, 0, -1.45), y: 4.59, levels: [{ h: 2.9 }], wall: 0.25, roof: 'hip', pitch: 0.62,
        doors: [{ at: [0, 1.35], w: 1.0 }], program: ['ds_wadi_cottage'] }],
    note: 'Esper Catch-Bowl two-unit setback house on vern_house_mid_b: family ground floor and rooftop terrace cottage' });

  add({ key: 'esper_vern_caravanserai', name: 'Esper Catch-Bowl caravan khan and serai', wealth: MID, types: ['tavern/inn', 'market/shop'], lot: [36, 30],
    bodies: [[-16.2, -9.6], [-9.6, -3.6], [-3.6, 3.6], [3.6, 9.6], [9.6, 16.2]].map(function (e, i) {
      return { id: 'lodging' + (i + 1), poly: rect(e[1] - e[0], 3.9, (e[0] + e[1]) / 2, -11.35), y: 0.4, levels: [{ h: 2.9 }], wall: 0.2, roof: 'flat',
        doors: [{ at: [[-12, -6, 0, 6, 12][i], -9.4], w: 1.1 }], program: ['ds_khan_dorm'] };
    }).concat([-1, 1].map(function (s) {
      return { id: s < 0 ? 'stores-w' : 'stores-e', poly: rect(11.3, 3.9, s * 10.45, 11.35), y: 0.4, levels: [{ h: 2.9 }], wall: 0.2, roof: 'flat',
        doors: [{ at: [s * 7.6, 9.4], w: 1.7 }, { at: [s * 12.4, 9.4], w: 1.7 }], program: ['ds_salt_works', 'store'] };
    })),
    note: 'Esper Khan & Serai on vern_caravanserai: five two-tier Dasri khan bunk cells and flanked matted-salt & caravan-pack store bays' });

  add({ key: 'solta_salt_loading_shed', name: 'Solta salt-works weighing and matted-bale warehouse', wealth: MID, types: ['industry', 'market/shop'], lot: [16, 12],
    bodies: [{ id: 'shed', poly: rect(12.4, 8.2), y: 0.2, wall: 0.3, roof: 'flat',
      levels: [{ h: 3.6 }], doors: [{ at: [-3.2, 4.1], w: 1.8 }, { at: [3.2, 4.1], w: 1.8 }],
      program: ['ds_salt_works', 'store'] }],
    note: 'Solta loading-yard salt warehouse: standing balance-beam scale, matted salt bales, squared halite blocks and hardwood pan tools' });

  add({ key: 'solta_gypsum_mill_shed', name: 'Solta calcined juss-gypsum crushing mill', wealth: MID, types: ['industry'], lot: [12, 10],
    bodies: [{ id: 'mill', poly: rect(8.4, 7.2), y: 0.2, wall: 0.28, roof: 'flat',
      levels: [{ h: 3.4 }], doors: [{ at: [0, 3.6], w: 1.8 }],
      program: ['ds_gypsum_kiln'] }],
    note: 'Solta gypsum mill shed: circular stone madar edge-runner crushing basin and chalk-white calcined juss plaster sacks' });

  /* Ready-made normalized [key, u, v, quarter_turns] interiorBox layouts for Esper's six house types
     (godot/esper/es_interiors.gd convention: u across X in [-1,1], v along Z in [-1,1], +1 = door side). */
  IX.ESPER_HOUSE_LAYOUTS = {
    ds_vil_house_poor: [
      ['dasri_floor_bed_roll', -0.58, -0.45, 0],
      ['dasri_sleeping_mat_stack', 0.56, -0.78, 0],
      ['dasri_water_jar_stand', 0.68, 0.42, 3],
      ['dasri_qishr_brazier_hearth', -0.05, 0.05, 0],
      ['dasri_packed_grain_sacks', -0.66, 0.48, 1],
      ['dasri_packed_quern_stones', 0.55, -0.10, 0]
    ],
    ds_vil_house_mid: [
      ['dasri_floor_bed_roll', -0.62, -0.52, 0],
      ['dasri_floor_bed_roll', 0.62, -0.52, 0],
      ['dasri_sleeping_mat_stack', 0.0, -0.82, 0],
      ['dasri_water_jar_stand', 0.72, 0.52, 3],
      ['dasri_qishr_brazier_hearth', 0.0, 0.02, 0],
      ['dasri_packed_travel_chest', -0.72, 0.18, 1],
      ['dasri_khurj_saddlebags', 0.70, 0.05, 3],
      ['dasri_packed_pots_net', -0.66, 0.58, 1]
    ],
    ds_vil_house_elder: [
      ['dasri_mafraj_diwan', 0.0, -0.78, 0],
      ['dasri_qishr_brazier_hearth', 0.0, -0.12, 0],
      ['dasri_gypsum_cupboard', -0.78, -0.22, 1],
      ['dasri_floor_bed_roll', 0.66, -0.32, 3],
      ['dasri_sleeping_mat_stack', 0.76, 0.22, 3],
      ['dasri_water_jar_stand', 0.74, 0.66, 3],
      ['dasri_packed_travel_chest', -0.76, 0.36, 1],
      ['dasri_packed_rug_roll', -0.52, 0.72, 2]
    ],
    vern_house_poor_c: [
      ['dasri_floor_bed_roll', -0.56, -0.44, 0],
      ['dasri_sleeping_mat_stack', 0.54, -0.76, 0],
      ['dasri_water_jar_stand', 0.66, 0.44, 3],
      ['dasri_qirba_waterskin_full', 0.64, 0.06, 3],
      ['dasri_packed_grain_sacks', -0.64, 0.42, 1],
      ['dasri_qishr_brazier_hearth', 0.02, -0.02, 0]
    ],
    vern_house_mid_a: [
      ['dasri_floor_bed_roll', -0.62, -0.54, 0],
      ['dasri_sleeping_mat_stack', 0.58, -0.80, 0],
      ['dasri_gypsum_cupboard', -0.74, 0.12, 1],
      ['dasri_water_jar_stand', 0.72, 0.48, 3],
      ['dasri_qishr_brazier_hearth', 0.04, -0.06, 0],
      ['dasri_packed_travel_chest', 0.72, -0.14, 3],
      ['dasri_packed_loom_bundle', -0.56, 0.64, 2]
    ],
    vern_house_mid_b: [
      ['dasri_floor_bed_roll', -0.66, -0.52, 0],
      ['dasri_floor_bed_roll', 0.66, -0.52, 0],
      ['dasri_sleeping_mat_stack', 0.0, -0.80, 0],
      ['dasri_water_jar_stand', 0.74, 0.48, 3],
      ['dasri_qishr_brazier_hearth', -0.08, 0.02, 0],
      ['dasri_packed_travel_chest', -0.74, 0.14, 1],
      ['dasri_khurj_saddlebags', 0.74, 0.06, 3],
      ['dasri_packed_grain_sacks', -0.68, 0.58, 1]
    ]
  };

  skip('ds_vil_granary', 'Dasri mudbrick beehive granary cluster', ['farm'], 'beehive grain silos filled through top hatches: no room a person enters');
  skip('ds_vil_shade_loggia', 'Dasri oasis way-shade loggia (Sablah)', ['infrastructure'], 'an open-arched way-shade pavilion');
  skip('ds_vil_saqiya_well', 'Dasri oasis saqiya well and water-wheel', ['infrastructure'], 'an open well-head and animal water-wheel');
  skip('ds_vil_cliff_stair', 'Dasri stone canyon-ledge stair', ['infrastructure'], 'an open canyon stair');
  skip('ds_vil_watch_post', 'Dasri battered mudbrick oasis watchtower (Burj)', ['military'], 'a narrow battered watchtower climbed by ladder');

  IX.sets.add({ set: 'dasri', title: 'Dasri: Jabal tower-houses & wadi oases (kits/dasri)', culture: 'dasri', items: L });
})(typeof KratorInteriors === 'undefined' ? null : KratorInteriors);
