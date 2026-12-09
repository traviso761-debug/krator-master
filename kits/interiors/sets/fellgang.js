/* ======================== Interior set: Fellgangs — holds, pueblo & trades (kits/tungang fg-*) ========================
   The interiors of the Fellgang clan settlements (Wildcat, Blakhed, Chimes-Gorge, Copper-Glacier, Kradz;
   kits/tungang fg-* pieces + kits/catalog/krator-master-furniture-fellgang.js). Local frame: origin at plot
   centre on ground, +z front, metres.
   Furniture culture: fellgang (poor cave/camp gear, common salvage-plate & pueblo furnishings, court Bigun
   feast/deeds/rulebook hall pieces, and Tier 4 cold-hammered copper, ropewalk, icehouse and Kradz cavern
   waymark fixtures), chained to tungang, post-apoc, scrap and generic.
   ====================================================================== */
(function (IX) {
  'use strict';
  if (!IX || !IX.sets || IX.sets.byName.fellgang) return;
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle;
  const POOR = 0.2, MID = 0.5, RICH = 0.8, CIVIC = 0.65;
  const SF = ['single-family dwelling'], MF = ['multi-family dwelling'], CIV = ['civic'];
  const SEATS = IX.SEAT_TYPES, ITEM = IX.ITEM_ROLES, FOOD = IX.FOOD_ROLES, SURFACE = IX.SURFACE_GROUP;

  if (!IX.CULTURE_FAMILY.fellgang) IX.CULTURE_FAMILY.fellgang = ['tungang', 'post-apoc', 'scrap', 'generic'];

  const fgKind = function (k, spec, alias, w) {
    if (!IX.PROGRAMS[k]) { IX.PROGRAMS[k] = spec; IX.KIND_ALIAS[k] = alias; IX.KIND_WEIGHT[k] = w || 1.4; }
  };
  fgKind('fg_hut', {
    require: [{ need: 'bed', types: ['bed'], n: 1 }, { need: 'hearth', types: ['stove', 'brazier'], n: 1 },
              { need: 'chest', types: ['storage'], roles: ITEM, n: 1 }, { need: 'food', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }],
    optional: [{ types: ['screen'], max: 1 }, { types: SEATS, max: 2 }, { types: ['shelf', 'rack'], max: 2 }, { types: ['table', 'workstation'], max: 1 }, { types: ['lamp'], max: 1 }, { types: ['art'], max: 1 }, SURFACE],
    extra: 4.5
  }, ['cottage', 'living', 'bedroom', 'kitchen', 'barracks', 'yard', 'storage'], 1.4);
  fgKind('fg_pueblo_living', {
    require: [{ need: 'corner hearth', types: ['stove'], n: 1 }, { need: 'mealing bins', types: ['workstation'], n: 1 }, { need: 'food', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 2 }],
    optional: [{ types: ['loom'], max: 1 }, { types: ['shelf', 'storage', 'rack'], max: 3 }, { types: ['table'], max: 1 }, { types: SEATS, max: 2 }, { types: ['screen', 'art'], max: 2 }, { types: ['lamp'], max: 1 }, SURFACE],
    extra: 4.5
  }, ['living', 'kitchen', 'store', 'storage', 'workshop'], 1.6);
  fgKind('fg_bigun_hall', {
    require: [{ need: 'bigun seat', types: ['chair', 'seating'], n: 2 }, { need: 'feast board', types: ['table'], n: 1 }, { need: 'benches', types: SEATS, n: 2 }, { need: 'rulebook', types: ['shrine'], n: 1 }],
    optional: [{ types: ['monument'], max: 2 }, { types: ['banner', 'art', 'board'], max: 5 }, { types: ['rack', 'weapon'], max: 4 }, { types: ['brazier', 'lamp'], max: 3 }, { types: ['storage'], max: 2 }, SURFACE],
    extra: 5
  }, ['hall', 'court', 'barracks', 'office', 'shrine'], 2.0);
  fgKind('fg_cold_smithy', {
    require: [{ need: 'malachite cold bench', types: ['workstation'], n: 1 }, { need: 'forge or hearth', types: ['stove', 'brazier'], n: 1 }],
    optional: [{ types: ['workstation'], max: 2 }, { types: ['rack', 'weapon', 'storage', 'vessel'], max: 4 }, { types: SEATS, max: 1 }, { types: ['board', 'art'], max: 1 }, SURFACE],
    extra: 5
  }, ['smithy', 'workshop', 'store', 'storage', 'yard'], 1.6);
  fgKind('fg_ropewalk', {
    require: [{ need: 'ropewalk frame', types: ['workstation'], n: 2 }, { need: 'peg and rope racks', types: ['rack'], n: 2 }],
    optional: [{ types: ['loom', 'workstation'], max: 1 }, { types: ['storage', 'shelf'], max: 3 }, { types: ['board', 'art'], max: 2 }, { types: SEATS, max: 1 }, SURFACE],
    extra: 6
  }, ['workshop', 'store', 'storage', 'hall', 'yard'], 1.8);
  fgKind('fg_icehouse', {
    require: [{ need: 'ice saw block', types: ['workstation'], n: 1 }, { need: 'cold stores', types: ['storage', 'vessel', 'stack'], n: 2 }],
    optional: [{ types: ['rack', 'shelf', 'storage'], max: 3 }, { types: ['board', 'art'], max: 1 }, { types: ['lamp'], max: 1 }],
    extra: 5
  }, ['store', 'storage', 'workshop', 'kitchen', 'yard'], 1.4);
  fgKind('fg_waystation', {
    require: [{ need: 'waymark rack', types: ['rack'], n: 2 }, { need: 'count board', types: ['board'], n: 1 }, { need: 'seats', types: SEATS, n: 2 }],
    optional: [{ types: ['weapon', 'storage', 'shelf'], max: 3 }, { types: ['table'], max: 1 }, { types: ['art', 'banner', 'monument'], max: 3 }, { types: ['brazier', 'lamp'], max: 2 }, SURFACE],
    extra: 5
  }, ['guard', 'barracks', 'hall', 'study', 'office', 'store', 'workshop'], 1.5);
  /* modular house room kinds (F-M1b; owner 2026-12-05: village head room renamed fg_hearing, keeping fg_bigun_hall for bands) */
  fgKind('fg_hearth', {
    require: [{ need: 'hearth', types: ['stove', 'brazier'], n: 1 }, { need: 'food', types: ['storage', 'vessel', 'stack'], roles: FOOD, anchors: ['floor', 'wall'], n: 1 }, { need: 'seats', types: SEATS, n: 2 }],
    optional: [{ types: ['table'], max: 1 }, { types: ['shelf', 'rack'], max: 2 }, { types: ['lamp'], max: 1 }, SURFACE],
    extra: 4.5
  }, ['living', 'kitchen', 'cottage'], 1.5);
  fgKind('fg_inner', {
    require: [{ need: 'bed', types: ['bed'], n: 1 }, { need: 'chest', types: ['storage'], roles: ITEM, n: 1 }],
    optional: [{ types: ['bed'], max: 1 }, { types: ['lamp'], max: 1 }, { types: ['shelf'], max: 1 }, SURFACE],
    extra: 4
  }, ['bedroom', 'cottage'], 1.4);
  fgKind('fg_byre', {
    require: [{ need: 'feed', types: ['storage', 'vessel', 'stack'], n: 1 }],
    optional: [{ types: ['rack', 'storage'], max: 2 }],
    extra: 5
  }, ['stable', 'store', 'storage'], 1.3);
  fgKind('fg_loft', {
    require: [{ need: 'stores', types: ['storage', 'vessel', 'stack'], n: 1 }],
    optional: [{ types: ['bed'], max: 1 }, { types: ['storage'], max: 2 }],
    extra: 4
  }, ['store', 'storage', 'bedroom'], 1.2);
  fgKind('fg_trade', {
    require: [{ need: 'counter', types: ['table', 'workstation'], n: 1 }, { need: 'goods', types: ['shelf', 'storage', 'rack'], n: 2 }],
    optional: [{ types: SEATS, max: 1 }, { types: ['lamp', 'board'], max: 2 }, SURFACE],
    extra: 4.5
  }, ['shop', 'store', 'storage'], 1.5);
  fgKind('fg_hearing', {
    require: [{ need: 'head bench', types: SEATS, n: 2 }, { need: 'table', types: ['table'], n: 1 }, { need: 'rulebook', types: ['shrine', 'board'], n: 1 }],
    optional: [{ types: ['brazier', 'lamp'], max: 2 }, { types: ['storage', 'shelf'], max: 2 }, SURFACE],
    extra: 5
  }, ['hall', 'office', 'court'], 1.8);

  const kivaRing = circle(3.2, 12);
  const roundHall = circle(9.8, 16);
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
  const add = function (it) { it.culture = it.culture || 'fellgang'; L.push(it); return it; };
  const skip = function (key, name, types, why) { L.push({ key: key, name: name, culture: 'fellgang', types: types, skip: why }); };

  /* ---------------- FELLGANG DWELLINGS & HOLDS */
  add({ key: 'fg-hut', name: 'A Fellgang hut', wealth: POOR, types: SF, lot: [9, 8],
    bodies: [{ id: 'hut', poly: rect(5.6, 4.6), y: 0.15, wall: 0.25, roof: 'gable', pitch: 0.55,
      levels: [{ h: 2.8 }], doors: [{ at: [0, 2.3], w: 0.95 }], program: ['fg_hut'] }] });

  add({ key: 'fg-house', name: 'A Fellgang house (two hearths)', wealth: MID, types: SF, lot: [12, 9],
    bodies: [{ id: 'house', poly: rect(8.6, 5.6), y: 0.2, wall: 0.28, roof: 'gable', pitch: 0.55,
      levels: [{ h: 3.0 }], doors: [{ at: [-1.2, 2.8], w: 1.05 }], program: ['fg_pueblo_living', 'bedroom'] }] });

  add({ key: 'fg-longhouse', name: 'A Fellgang longhouse (house and byre)', wealth: MID, types: SF.concat(['farm']), lot: [18, 10],
    bodies: [{ id: 'longhouse', poly: rect(14.6, 6.2), y: 0.2, wall: 0.3, roof: 'gable', pitch: 0.55,
      levels: [{ h: 3.2 }], doors: [{ at: [-3.2, 3.1], w: 1.1 }, { at: [4.2, 3.1], w: 1.4 }],
      program: ['fg_pueblo_living', 'bedroom', 'stable'] }] });

  add({ key: 'fg-headhouse', name: "The head's house", wealth: RICH, types: CIV.concat(SF), lot: [16, 11],
    bodies: [{ id: 'head', poly: rect(12.6, 7.6), y: 0.25, wall: 0.32, roof: 'gable', pitch: 0.55,
      levels: [{ h: 3.6 }], doors: [{ at: [0, 3.8], w: 1.3 }],
      program: ['fg_bigun_hall', 'fg_pueblo_living', 'bedroom'] }] });

  /* ---------------- CIVIC HALLS & MOOTS */
  add({ key: 'fg-meethall', name: 'The meeting hall', wealth: RICH, types: CIV, lot: [21, 13],
    bodies: [{ id: 'hall', poly: rect(17.4, 9.4), y: 0.25, wall: 0.35, roof: 'gable', pitch: 0.55,
      levels: [{ h: 4.2 }], doors: [{ at: [0, 4.7], w: 1.6 }], program: ['fg_bigun_hall', 'fg_waystation'] }] });

  add({ key: 'fg-doublehall', name: 'The double meeting hall', wealth: RICH, types: CIV, lot: [31, 14],
    bodies: [{ id: 'hall', poly: rect(27.0, 10.4), y: 0.3, wall: 0.35, roof: 'gable', pitch: 0.5,
      levels: [{ h: 4.5 }], doors: [{ at: [-6, 5.2], w: 1.6 }, { at: [6, 5.2], w: 1.6 }],
      program: ['fg_bigun_hall', 'fg_bigun_hall', 'fg_waystation'] }] });

  add({ key: 'fg-cairnhall', name: 'The cairn house', wealth: CIVIC, types: ['religious', 'civic'], lot: [10, 10],
    bodies: [{ id: 'cairn', poly: rect(6.6, 6.6), y: 0.2, wall: 0.35, roof: 'gable', pitch: 0.6,
      levels: [{ h: 3.6 }], doors: [{ at: [0, 3.3], w: 1.2 }], program: ['shrine'] }] });

  add({ key: 'fg-halting-house', name: 'A halting house', wealth: MID, types: ['tavern/inn'].concat(MF), units: 2, lot: [21, 13],
    bodies: [{ id: 'halt', poly: rect(17.4, 9.0), y: 0.2, wall: 0.3, roof: 'gable', pitch: 0.5,
      levels: [{ h: 3.4 }], doors: [{ at: [-4, 4.5], w: 1.3 }, { at: [4, 4.5], w: 1.3 }],
      program: ['tavern', 'fg_pueblo_living', 'dormitory'] }] });

  add({ key: 'fg-markethall', name: 'The market hall', wealth: CIVIC, types: ['market/shop', 'civic'], lot: [23, 14],
    bodies: [{ id: 'market', poly: rect(19.4, 10.0), y: 0.25, wall: 0.32, roof: 'gable', pitch: 0.5,
      levels: [{ h: 3.8 }], doors: [{ at: [-5, 5.0], w: 1.8 }, { at: [5, 5.0], w: 1.8 }],
      program: ['shop', 'fg_waystation', 'store'] }] });

  /* ---------------- WILDCAT PUEBLO ROOM-BLOCKS & KIVAS */
  add({ key: 'fg-wc-block', name: 'Wildcat: a room block', wealth: MID, types: MF, units: 3, lot: [28, 22],
    bodies: [{ id: 'pueblo', poly: rect(24.0, 8.4, 0, -2.0), y: 0.2, wall: 0.35, roof: 'flat',
      levels: [{ h: 2.9 }, { h: 2.8, poly: rect(18.0, 6.0, 0, -3.2) }],
      doors: [{ at: [-7.5, 2.2], w: 1.0 }, { at: [0, 2.2], w: 1.0 }, { at: [7.5, 2.2], w: 1.0 }],
      program: [['fg_pueblo_living', 'bedroom', 'fg_hut'], ['bedroom', 'bedroom', 'store']] }] });

  add({ key: 'fg-wc-kiva', name: 'Wildcat: a kiva', wealth: CIVIC, types: ['religious', 'civic'], lot: [10, 10],
    rooms: [{ id: 'kiva', kind: 'fg_bigun_hall', poly: kivaRing, y: 0.1, h: 3.3, doors: [{ at: edge(kivaRing, 0, 3.2), w: 1.0 }] }] });

  add({ key: 'fg-wc-round-room', name: 'Wildcat: the round room', wealth: RICH, types: CIV, lot: [25, 25],
    rooms: [{ id: 'round', kind: 'fg_bigun_hall', poly: roundHall, y: 0.2, h: 4.6, doors: [{ at: edge(roundHall, 0, 9.8), w: 1.8 }] }] });

  /* ---------------- TIER 4 REGIONAL TRADES: COPPER-GLACIER, BLAKHED, CHIMES-GORGE, KRADZ */
  add({ key: 'fg-smithy', name: 'The salvage-smithy & malachite cold-forge', wealth: MID, types: ['industry'], lot: [14, 11],
    bodies: [{ id: 'smithy', poly: rect(10.6, 7.6), y: 0.15, wall: 0.3, roof: 'gable', pitch: 0.5,
      levels: [{ h: 3.5 }], doors: [{ at: [0, 3.8], w: 1.6 }], program: ['fg_cold_smithy', 'store'] }] });

  add({ key: 'fg-ropehouse', name: 'The rope house and rope walk', wealth: MID, types: ['industry'], lot: [23, 8],
    bodies: [{ id: 'ropehouse', poly: rect(19.4, 4.8), y: 0.15, wall: 0.25, roof: 'gable', pitch: 0.45,
      levels: [{ h: 3.1 }], doors: [{ at: [-6.5, 2.4], w: 1.3 }, { at: [6.5, 2.4], w: 1.3 }], program: ['fg_ropewalk', 'store'] }] });

  add({ key: 'fg-ropewalk', name: 'A town rope-walk range', wealth: MID, types: ['industry'], lot: [46, 9],
    bodies: [{ id: 'walk', poly: rect(32.0, 5.2), y: 0.15, wall: 0.25, roof: 'gable', pitch: 0.45,
      levels: [{ h: 3.2 }], doors: [{ at: [-10, 2.6], w: 1.4 }, { at: [0, 2.6], w: 1.4 }, { at: [10, 2.6], w: 1.4 }],
      program: ['fg_ropewalk', 'fg_ropewalk', 'store'] }] });

  add({ key: 'fg-icehouse', name: 'An ice house', wealth: POOR, types: ['industry'], lot: [15, 12],
    bodies: [{ id: 'ice', poly: rect(11.4, 8.4), y: 0.1, wall: 0.4, roof: 'gable', pitch: 0.5, windows: false,
      levels: [{ h: 3.2 }], doors: [{ at: [0, 4.2], w: 1.3 }], program: ['fg_icehouse', 'store'] }] });

  add({ key: 'fg-great-icehouse', name: 'A great ice house', wealth: MID, types: ['industry'], lot: [23, 16],
    bodies: [{ id: 'ice', poly: rect(19.2, 12.2), y: 0.1, wall: 0.45, roof: 'gable', pitch: 0.5, windows: false,
      levels: [{ h: 3.8 }], doors: [{ at: [-4.5, 6.1], w: 1.5 }, { at: [4.5, 6.1], w: 1.5 }],
      program: ['fg_icehouse', 'fg_icehouse', 'store'] }] });

  add({ key: 'fg-dugout-icehouse', name: 'A dugout ice-house', wealth: POOR, types: ['industry'], lot: [14, 16],
    bodies: [{ id: 'dugout', poly: rect(10.2, 12.0), y: 0.1, wall: 0.45, roof: 'flat', windows: false,
      levels: [{ h: 2.9 }], doors: [{ at: [0, 6.0], w: 1.2 }], program: ['fg_icehouse'] }] });

  add({ key: 'fg-tannery', name: 'The tannery and felt house', wealth: MID, types: ['industry'], lot: [16, 12],
    bodies: [{ id: 'felt', poly: rect(12.4, 8.0), y: 0.15, wall: 0.28, roof: 'gable', pitch: 0.5,
      levels: [{ h: 3.3 }], doors: [{ at: [0, 4.0], w: 1.4 }], program: ['workshop', 'store'] }] });

  add({ key: 'fg-store', name: 'The store & Kradz waystation', wealth: MID, types: ['civic', 'industry'], lot: [11, 9],
    bodies: [{ id: 'store', poly: rect(7.6, 5.6), y: 0.2, wall: 0.28, roof: 'gable', pitch: 0.5,
      levels: [{ h: 3.2 }], doors: [{ at: [0, 2.8], w: 1.2 }], program: ['fg_waystation'] }] });

  add({ key: 'fg-eggstore', name: 'The egg and honey store', wealth: POOR, types: ['farm'], lot: [9, 9],
    bodies: [{ id: 'eggstore', poly: rect(5.6, 5.6), y: 0.2, wall: 0.25, roof: 'gable', pitch: 0.55,
      levels: [{ h: 3.0 }], doors: [{ at: [0, 2.8], w: 1.0 }], program: ['fg_icehouse'] }] });

  add({ key: 'fg-smokehouse', name: 'The smokehouse', wealth: POOR, types: ['farm'], lot: [9, 8],
    bodies: [{ id: 'smoke', poly: rect(5.6, 4.6), y: 0.15, wall: 0.25, roof: 'gable', pitch: 0.55,
      levels: [{ h: 3.0 }], doors: [{ at: [0, 2.3], w: 1.0 }], program: ['store'] }] });

  add({ key: 'fg-barn', name: 'The barn', wealth: POOR, types: ['farm'], lot: [15, 10],
    bodies: [{ id: 'barn', poly: rect(11.4, 6.6), y: 0.15, wall: 0.25, roof: 'gable', pitch: 0.55,
      levels: [{ h: 3.6 }], doors: [{ at: [0, 3.3], w: 1.8 }], program: ['stable', 'store'] }] });

  add({ key: 'fg-granary', name: 'A raised granary', wealth: MID, types: ['farm'], lot: [14, 10],
    bodies: [{ id: 'granary', poly: rect(10.4, 7.0), y: 0.9, wall: 0.25, roof: 'gable', pitch: 0.55,
      levels: [{ h: 3.0 }], doors: [{ at: [0, 3.5], w: 1.2 }], program: ['store', 'store'] }] });

  add({ key: 'fg-sledgeshed', name: 'The sledge shed', wealth: POOR, types: ['industry'], lot: [19, 10],
    bodies: [{ id: 'shed', poly: rect(15.4, 6.6), y: 0.15, wall: 0.25, roof: 'gable', pitch: 0.45,
      levels: [{ h: 3.1 }], doors: [{ at: [0, 3.3], w: 2.2 }], program: ['workshop', 'store'] }] });

  skip('fg-wc-greathouse', 'Wildcat: the great house', ['multi-family dwelling', 'civic'], 'compound macro-assembly composed of room blocks and kivas');
  skip('fg-wc-hamlet', 'Wildcat: a scrap-pueblo hamlet', ['multi-family dwelling'], 'hamlet cluster composed of smaller room blocks');
  skip('fg-bc-greathouse', 'Barricade: the wall across the pass', ['military', 'civic'], 'macro pass-wall compound');
  skip('fg-wc-stockade', 'Wildcat: the stockade', ['military'], 'open perimeter stockade wall');
  skip('fg-pens', 'The pens', ['farm'], 'open low-walled livestock pens');
  skip('fg-booth', 'Market booths', ['market/shop'], 'open-fronted fairground booths');
  skip('fg-fair-stand', "The Fair judges' stand", ['civic'], 'open viewing stand');

  IX.sets.add({ set: 'fellgang', title: 'Fellgangs: holds, pueblo & mountain trades (kits/tungang fg-*)', culture: 'fellgang', items: L });
})(typeof KratorInteriors === 'undefined' ? null : KratorInteriors);
