/* ======================== Interior set: SW Arcologies — The Drum & The Torus (kits/sw-arcology) ========================
   All 32 building definitions in kits/sw-arcology/src/{60-swa-small,62-swa-medium,64-swa-large}.js:
     - The Drum (Vinvolk, culture: 'vinvolk'): militarist Vothic-vassal vertical-shaft arcology —
       reclaimed chemical drums, Horton-sphere manors, Auxiliary Tank Barracks, Cauldron guardrooms,
       cut-boiler smithies, rotary salvage foundries & petroleum-tank bourse rotundas.
     - The Torus (Rinkvolk, culture: 'rinkvolk'): distinct sunlit Forest-Ring agricultural arcology —
       double-jacketed white-ceramic & stainless seed silos, fruitvine screw cider-presses, geodesic
       botanical ag-domes, scion grafting conservatories & multi-storey grain-silo homes.
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle;
  const STEEP = { w: 0.9, riser: 0.19, tread: 0.24 };

  const edge = function (P, x, z) {
    let best = null, bd = Infinity;
    for (let i = 0; i < P.length; i++) {
      const a = P[i], b = P[(i + 1) % P.length], dx = b[0] - a[0], dz = b[1] - a[1], L2 = dx * dx + dz * dz || 1;
      const t = Math.max(0, Math.min(1, ((x - a[0]) * dx + (z - a[1]) * dz) / L2)), q = [a[0] + dx * t, a[1] + dz * t];
      const d = Math.hypot(q[0] - x, q[1] - z);
      if (d < bd) { bd = d; best = q; }
    }
    return [Math.round(best[0] * 1000) / 1000, Math.round(best[1] * 1000) / 1000];
  };

  const drumHutPoly = circle(2.48, 12, -0.6, -0.5);
  const siloCotPoly = circle(2.52, 12, 0, -0.55);
  const tinkerDrumW = circle(1.95, 12, -2.75, -1.0);
  const twinDrumW = circle(2.38, 12, -3.4, -0.8), twinDrumE = circle(2.38, 12, 3.4, -0.8);
  const siloStackPoly = circle(2.86, 12, -1.2, -0.6);
  const smithyDrum = circle(2.46, 12, -3.0, -1.0);
  const butcherDrum = circle(2.46, 12, -2.1, -1.2);
  const mashTunPoly = circle(3.48, 8, -2.0, -0.7);
  const cutterDrum = circle(2.22, 12, 4.6, -1.4);
  const weaverDrumW = circle(2.38, 12, -3.3, -1.0), weaverDrumE = circle(2.38, 12, 3.3, -1.0);
  const apothPod = circle(2.72, 12, -1.2, -0.8);
  const seedSiloPoly = circle(2.96, 12, 0, -0.8);
  const trisiloW = circle(3.16, 12, -4.8, -2.2), trisiloE = circle(3.16, 12, 4.8, -2.2), trisiloN = circle(3.16, 12, 0, -4.4);
  const hortonSphere = circle(4.15, 12, 0, -0.6);
  const barracksGuard = circle(2.18, 12, 0, -2.2);
  const herbDomePoly = circle(6.85, 12, -0.8, -0.5);
  const boursePoly = circle(9.1, 16, 0, 0);

  const clarifierPods = [-2.25, -0.95, 0.95, 2.25].map(function (a, i) {
    const cx = Math.sin(a) * 6.8, cz = -0.3 + Math.cos(a) * 6.8;
    const poly = circle(2.15, 12, cx, cz);
    const dx = cx - Math.sin(a) * 2.15, dz = cz - Math.cos(a) * 2.15;
    return { id: 'pod' + i, kind: i % 2 === 0 ? 'swa_drum_bunkhouse' : 'cottage', poly: poly, y: 2.94, h: 2.9,
      doors: [{ at: edge(poly, dx, dz), w: 0.92 }] };
  });

  IX.sets.add({ set: 'sw-arcology', title: 'Southwest Arcologies: The Drum (Vinvolk) & The Torus (Rinkvolk)', culture: 'vinvolk', items: [
    /* ==================== CLASS S (60-swa-small.js: 7) ==================== */
    { key: 'swa-drum-hut', name: 'Drum Hut', culture: 'vinvolk', wealth: 0.35, types: ['single-family dwelling'], lot: [10, 10],
      rooms: [{ id: 'drum', kind: 'swa_drum_bunkhouse', poly: drumHutPoly, y: 0.34, h: 3.1,
        doors: [{ at: edge(drumHutPoly, -0.6, 2.0), w: 0.95 }] }],
      note: 'reclaimed Vinvolk chemical drum cabin with Horton bunk and cave-mushroom drying rack; the narrow corrugated side pantry has no street door' },
    { key: 'swa-silo-cot', name: 'Silo Cot', culture: 'rinkvolk', wealth: 0.42, types: ['single-family dwelling'], lot: [10, 10],
      rooms: [
        { id: 'ground', kind: 'swa_torus_cottage', poly: siloCotPoly, y: 0.45, h: 2.75,
          doors: [{ at: edge(siloCotPoly, 0, 2.0), w: 0.95 }] },
        { id: 'loft', kind: 'bedroom', level: 1, poly: siloCotPoly, y: 3.45, h: 2.65,
          doors: [{ at: edge(siloCotPoly, 0, 2.0), w: 0.88 }] }],
      note: 'two-storey Rinkvolk grain-silo home linked by an exterior spiral steel stair to the upper balcony' },
    { key: 'swa-tank-shack', name: 'Tank Shack', culture: 'vinvolk', wealth: 0.3, types: ['single-family dwelling'], lot: [12, 10],
      rooms: [{ id: 'tank', kind: 'swa_drum_bunkhouse', poly: rect(7.0, 2.9, -0.7, -0.8), y: 0.35, h: 2.35,
        doors: [{ at: [-1.12, 0.65], w: 0.92 }] }],
      note: 'horizontal reclaimed fuel tank entered through its grafted +z timber vestibule; the tarp deck outside holds its own tyre chair' },
    { key: 'swa-hopper-stall', name: 'Hopper Stall', culture: 'rinkvolk', wealth: 0.45, types: ['market/shop'], residence: false, lot: [10, 10],
      rooms: [{ id: 'booth', kind: 'store', poly: rect(3.2, 2.6, 0, -0.35), y: 0.16, h: 2.25,
        doors: [{ at: [1.05, 0.95], w: 0.9, swing: 'none' }] }],
      note: 'feed-hopper stall booth behind the builder\'s street serving counter, stocked with orchard sacks and seed jars' },
    { key: 'swa-drum-tinker', name: 'Drum Tinker', culture: 'vinvolk', wealth: 0.45, types: ['industry', 'market/shop'], residence: false, lot: [12, 10],
      rooms: [{ id: 'crib', kind: 'workshop', poly: tinkerDrumW, y: 0.34, h: 3.0,
        doors: [{ at: edge(tinkerDrumW, -2.75, 1.05), w: 0.95 }] }],
      bodies: [{ id: 'bay', poly: rect(3.2, 2.8, 0, 0.35), y: 0.16, levels: [{ h: 2.4 }], wall: 0.1, roof: 'flat',
        doors: [{ at: [0, 1.75], w: 1.4, swing: 'none' }], program: ['store'] }],
      note: 'west chemical-drum tinker workshop and covered salvage bay; the east drum has a barred window only' },
    { key: 'swa-pipe-shrine', name: 'Pipe Shrine', culture: 'vinvolk', types: ['religious'], lot: [8, 10],
      skip: 'open-air header-pipe organ baldachin and stepped concrete offering plinth: no enclosed room' },
    { key: 'swa-valve-well', name: 'Valve Well', culture: 'vinvolk', types: ['infrastructure'], lot: [8, 10],
      skip: 'open-air concrete cistern collar, elevated pressure header tank and street draw-off valves: hydraulic wellhead' },

    /* ==================== CLASS M (62-swa-medium.js: 13) ==================== */
    { key: 'swa-twindrum-house', name: 'Twindrum House', culture: 'vinvolk', wealth: 0.5, types: ['single-family dwelling'], lot: [14, 12],
      rooms: [
        { id: 'west-drum', kind: 'swa_drum_bunkhouse', poly: twinDrumW, y: 0.34, h: 3.0,
          doors: [{ at: edge(twinDrumW, -3.4, 1.65), w: 1.0 }, { at: edge(twinDrumW, -1.02, -0.8), w: 0.9, to: '.link', swing: 'none' }] },
        { id: 'link', kind: 'store', poly: rect(2.04, 2.8, 0, -0.8), y: 0.34, h: 2.75,
          doors: [{ at: [-1.02, -0.8], w: 0.9, to: '.west-drum', swing: 'none' }, { at: [1.02, -0.8], w: 0.9, to: '.east-drum', swing: 'none' }] },
        { id: 'east-drum', kind: 'living', poly: twinDrumE, y: 0.34, h: 3.0,
          doors: [{ at: edge(twinDrumE, 1.02, -0.8), w: 0.9, to: '.link', swing: 'none' }] }],
      note: 'paired chemical-drum residence joined through the timber vestibule; upper catwalk serves the loft hatch' },
    { key: 'swa-tank-duplex', name: 'Tank Duplex', culture: 'vinvolk', wealth: 0.45, types: ['multi-family dwelling'], units: 2, lot: [16, 12],
      bodies: [
        { id: 'boxW', poly: rect(6.06, 2.44, -2.8, -0.9), y: 0.16, levels: [{ h: 2.35 }], wall: 0.08, roof: 'flat',
          doors: [{ at: [-3.2, 0.32], w: 0.95 }], program: ['swa_drum_bunkhouse'] },
        { id: 'boxE', poly: rect(6.06, 2.44, 3.2, -0.9), y: 0.16, levels: [{ h: 2.35 }], wall: 0.08, roof: 'flat',
          doors: [{ at: [2.8, 0.32], w: 0.95 }], program: ['swa_drum_bunkhouse'] }],
      rooms: [
        { id: 'tankW', kind: 'bedroom', level: 1, poly: rect(5.6, 2.6, -3.1, -0.9), y: 3.3, h: 2.25,
          doors: [{ at: [-3.9, 0.4], w: 0.88 }] },
        { id: 'tankE', kind: 'bedroom', level: 1, poly: rect(5.6, 2.6, 3.1, -0.9), y: 3.3, h: 2.25,
          doors: [{ at: [2.3, 0.4], w: 0.88 }] }],
      note: 'two ground ISO container apartments and two upper cylindrical fuel-tank bedrooms off the exterior steel cradle deck (units = 2)' },
    { key: 'swa-silo-stack', name: 'Silo Stack', culture: 'rinkvolk', wealth: 0.46, types: ['multi-family dwelling'], units: 3, lot: [12, 12],
      rooms: [
        { id: 'flat0', kind: 'swa_torus_cottage', poly: siloStackPoly, y: 0.45, h: 2.85,
          doors: [{ at: edge(siloStackPoly, -1.2, 2.3), w: 0.95 }] },
        { id: 'flat1', kind: 'swa_torus_cottage', level: 1, poly: siloStackPoly, y: 3.65, h: 2.85,
          doors: [{ at: edge(siloStackPoly, -1.2, 2.3), w: 0.95 }] },
        { id: 'flat2', kind: 'swa_torus_cottage', level: 2, poly: siloStackPoly, y: 6.85, h: 2.85,
          doors: [{ at: edge(siloStackPoly, -1.2, 2.3), w: 0.95 }] }],
      note: 'three stacked galvanised grain-silo apartments served by the braced exterior steel stair tower (units = 3)' },
    { key: 'swa-drum-smithy', name: 'Drum Smithy', culture: 'vinvolk', wealth: 0.5, types: ['industry'], residence: false, lot: [14, 12],
      rooms: [{ id: 'boiler-forge', kind: 'smithy', poly: smithyDrum, y: 0.34, h: 3.4,
        doors: [{ at: edge(smithyDrum, -3.0, 1.5), w: 1.1 }] }],
      bodies: [{ id: 'apron', poly: rect(5.8, 7.0, 2.2, -0.2), y: 0.2, levels: [{ h: 3.1 }], wall: 0.12, roof: 'flat',
        doors: [{ at: [2.2, 3.3], w: 2.2, swing: 'none' }], program: ['workshop'] }],
      note: 'cut-down boiler forge chamber and roofed Vinvolk anvil apron' },
    { key: 'swa-still-vat', name: 'Still Vat House', culture: 'vinvolk', wealth: 0.52, types: ['industry'], residence: false, lot: [14, 12],
      bodies: [{ id: 'cabin', poly: rect(8.6, 3.6, 0, 2.3), y: 0.22, levels: [{ h: 2.85 }], wall: 0.12, roof: 'flat',
        doors: [{ at: [-0.5, 4.1], w: 1.1 }], program: ['workshop', 'store'] }],
      note: 'front barrel-dispatch and condenser cabin in front of the twin outdoor fermentation tanks' },
    { key: 'swa-drum-butcher', name: 'Drum Butcher & Smokehouse', culture: 'vinvolk', wealth: 0.45, types: ['market/shop'], residence: false, lot: [12, 12],
      rooms: [{ id: 'smokehouse', kind: 'store', poly: butcherDrum, y: 0.22, h: 3.2,
        doors: [{ at: edge(butcherDrum, 0.3, -0.5), w: 0.95, swing: 'none' }] }],
      bodies: [{ id: 'butchery', poly: rect(5.6, 5.6, 1.6, 0.9), y: 0.22, levels: [{ h: 2.8 }], wall: 0.12, roof: 'flat',
        doors: [{ at: [3.3, 3.7], w: 1.1, swing: 'none' }], program: ['kitchen'] }],
      note: 'brine-tank smokehouse drum and covered butcher block room' },
    { key: 'swa-tank-bakery', name: 'Tank Bakery', culture: 'rinkvolk', wealth: 0.5, types: ['market/shop'], residence: false, lot: [14, 12],
      bodies: [{ id: 'bakehouse', poly: rect(10.2, 3.8, 0, 1.85), y: 0.22, levels: [{ h: 2.8 }], wall: 0.12, roof: 'flat',
        doors: [{ at: [-3.5, 3.75], w: 1.1 }], program: ['kitchen', 'shop'] }],
      note: 'streetfront bakehouse and bread shop backed by the rotary-kiln drum oven' },
    { key: 'swa-drum-tavern', name: 'Mash-Tun Tavern & Inn', culture: 'vinvolk', wealth: 0.56, types: ['tavern/inn'], residence: false, lot: [16, 12],
      rooms: [
        { id: 'taproom', kind: 'tavern', poly: mashTunPoly, y: 0.34, h: 3.4,
          doors: [{ at: edge(mashTunPoly, -2.0, 2.8), w: 1.25 }] },
        { id: 'bunk-tank', kind: 'dormitory', level: 1, poly: rect(5.8, 2.6, -1.5, -0.7), y: 5.5, h: 2.25,
          doors: [{ at: [1.4, -0.7], w: 0.9 }] }],
      note: 'wide 7.2 m mash-tun taproom below and saddled horizontal bunkhouse tank reached by the rear steel stair' },
    { key: 'swa-cutter-yard', name: 'Salvage Cutter Yard', culture: 'vinvolk', wealth: 0.45, types: ['industry'], residence: false, lot: [16, 12],
      rooms: [{ id: 'tool-crib', kind: 'workshop', poly: cutterDrum, y: 0.34, h: 3.0,
        doors: [{ at: edge(cutterDrum, 4.6, 0.9), w: 0.98 }] }],
      note: 'enclosed chemical-drum tool-crib beside the open A-frame girder plate-cutting gantry' },
    { key: 'swa-weaver-drums', name: 'Weaver & Tailor Drums', culture: 'rinkvolk', wealth: 0.52, types: ['industry'], residence: false, lot: [14, 12],
      rooms: [
        { id: 'weaver-west', kind: 'workshop', poly: weaverDrumW, y: 0.45, h: 3.1,
          doors: [{ at: edge(weaverDrumW, -3.3, 1.45), w: 1.0 }, { at: edge(weaverDrumW, -0.92, -1.0), w: 0.9, to: '.gallery', swing: 'none' }] },
        { id: 'gallery', kind: 'store', poly: rect(1.84, 2.8, 0, -1.0), y: 0.45, h: 2.9,
          doors: [{ at: [-0.92, -1.0], w: 0.9, to: '.weaver-west', swing: 'none' }, { at: [0.92, -1.0], w: 0.9, to: '.tailor-east', swing: 'none' }] },
        { id: 'tailor-east', kind: 'study', poly: weaverDrumE, y: 0.45, h: 3.1,
          doors: [{ at: edge(weaverDrumE, 0.92, -1.0), w: 0.9, to: '.gallery', swing: 'none' }] }],
      note: 'skylit aluminum weaving and tailoring silos connected through the central loom gallery' },
    { key: 'swa-apothecary-pod', name: 'Apothecary Bioreactor Pod', culture: 'rinkvolk', wealth: 0.62, types: ['market/shop', 'civic'], residence: false, lot: [12, 12],
      rooms: [{ id: 'bioreactor', kind: 'swa_torus_seed_vault', poly: apothPod, y: 0.42, h: 3.2,
        doors: [{ at: edge(apothPod, -1.2, 2.0), w: 1.0 }] }],
      bodies: [{ id: 'herb-annex', poly: rect(3.2, 5.2, 2.85, -0.4), y: 0.24, levels: [{ h: 2.45 }], wall: 0.14, roof: 'flat',
        doors: [{ at: [2.85, 2.2], w: 0.95, swing: 'none' }], program: ['store'] }],
      note: 'stainless Tenders bioreactor clinic and bottle-glass medicinal herb conservatory' },
    { key: 'swa-seed-silo', name: 'Tenders Seed & Reagent Silo', culture: 'rinkvolk', wealth: 0.68, types: ['farm', 'infrastructure'], residence: false, lot: [12, 12],
      rooms: [
        { id: 'airlock', kind: 'study', poly: rect(4.2, 2.2, 0, 3.2), y: 0.3, h: 2.8,
          doors: [{ at: [0, 4.3], w: 1.2 }, { at: [0, 2.1], w: 1.0, to: '.vault', swing: 'none' }] },
        { id: 'vault', kind: 'swa_torus_seed_vault', poly: seedSiloPoly, y: 0.3, h: 3.5,
          doors: [{ at: edge(seedSiloPoly, 0, 2.16), w: 1.0, to: '.airlock', swing: 'none' }] }],
      note: 'double-jacketed stainless Forest-Ring seed vault ark silo entered through its white Ancient-ceramic assay airlock' },
    { key: 'swa-cider-press', name: 'Fruitvine Cider-Press & Vat House', culture: 'rinkvolk', wealth: 0.6, types: ['industry', 'farm'], residence: false, lot: [16, 12],
      bodies: [{ id: 'press-cellar', poly: rect(5.8, 6.6, 3.6, -0.8), y: 0.28, levels: [{ h: 2.45 }], wall: 0.14, roof: 'flat',
        doors: [{ at: [2.2, 2.5], w: 1.15 }], program: ['swa_torus_orchard_press'] }],
      note: 'Rinkvolk orchard-press cellar and grafting room beneath the outdoor screw-press deck and fermentation drums' },

    /* ==================== CLASS L & XL (64-swa-large.js: 12) ==================== */
    { key: 'swa-trisilo-tenement', name: 'Trisilo Tenement', culture: 'rinkvolk', wealth: 0.48, types: ['multi-family dwelling'], units: 5, lot: [20, 18],
      rooms: [
        { id: 'west0', kind: 'swa_torus_cottage', poly: trisiloW, y: 0.45, h: 2.9,
          doors: [{ at: edge(trisiloW, -4.8, 1.0), w: 1.05 }] },
        { id: 'east0', kind: 'swa_torus_cottage', poly: trisiloE, y: 0.45, h: 2.9,
          doors: [{ at: edge(trisiloE, 4.8, 1.0), w: 1.05 }] },
        { id: 'north1', kind: 'swa_torus_cottage', level: 1, poly: trisiloN, y: 3.65, h: 2.9,
          doors: [{ at: edge(trisiloN, 0, -1.2), w: 0.92 }] },
        { id: 'north2', kind: 'swa_torus_cottage', level: 2, poly: trisiloN, y: 6.9, h: 2.9,
          doors: [{ at: edge(trisiloN, 0, -1.2), w: 0.92 }] },
        { id: 'north3', kind: 'swa_torus_cottage', level: 3, poly: trisiloN, y: 10.15, h: 2.9,
          doors: [{ at: edge(trisiloN, 0, -1.2), w: 0.92 }] }],
      note: 'cloverleaf grain-silo tenement: ground doors on the west and east silos, and three upper landings on the central stair core into the north silo (units = 5)' },
    { key: 'swa-sphere-manor', name: 'Horton-Sphere Manor', culture: 'vinvolk', wealth: 0.85, types: ['single-family dwelling'], lot: [20, 18],
      bodies: [{ id: 'forehall', poly: rect(12.4, 9.6, 0, 1.6), y: 0.58, levels: [{ h: 3.4 }], wall: 0.24, roof: 'flat',
        doors: [{ at: [0, 6.4], w: 1.5 }], program: ['swa_cauldron_guard', 'kitchen'] }],
      rooms: [{ id: 'sphere', kind: 'swa_drum_bunkhouse', level: 1, poly: hortonSphere, y: 5.2, h: 3.5,
        doors: [{ at: edge(hortonSphere, 0, 3.6), w: 1.05 }] }],
      note: 'patrician Vinvolk compound with Ancient-bulkhead guard and kitchen forehall below and perched 9.2 m Horton-sphere residence above' },
    { key: 'swa-clarifier-court', name: 'Clarifier Cistern Court', culture: 'vinvolk', wealth: 0.45, types: ['multi-family dwelling'], units: 4, lot: [24, 18],
      rooms: clarifierPods,
      note: 'four chemical-drum family cabins perched around the concrete clarifier basin rim, linked by twin street stairs and ring-walk (units = 4)' },
    { key: 'swa-tank-barracks', name: 'Auxiliary Tank Barracks', culture: 'vinvolk', wealth: 0.6, types: ['military'], residence: false, lot: [26, 18],
      bodies: [
        { id: 'billetW', poly: rect(9.4, 6.2, -6.8, -2.2), y: 0.22, levels: [{ h: 2.95 }], wall: 0.2, roof: 'flat',
          doors: [{ at: [-9.0, 0.9], w: 1.1 }], program: ['swa_cauldron_guard'] },
        { id: 'billetE', poly: rect(9.4, 6.2, 6.8, -2.2), y: 0.22, levels: [{ h: 2.95 }], wall: 0.2, roof: 'flat',
          doors: [{ at: [4.6, 0.9], w: 1.1 }], program: ['barracks'] }],
      rooms: [{ id: 'gate-drum', kind: 'guard', poly: barracksGuard, y: 0.56, h: 3.2,
        doors: [{ at: edge(barracksGuard, 0, 0.0), w: 1.2 }] }],
      note: 'Vinvolk Scyvoi-march auxiliary barracks blocks racked with Cauldron pikes and Horton bunks beside the central watch drum' },
    { key: 'swa-silo-granary', name: 'Six-Cell Silo Granary', culture: 'rinkvolk', wealth: 0.56, types: ['farm', 'infrastructure'], residence: false, lot: [24, 18],
      bodies: [{ id: 'weigh-office', poly: rect(6.8, 2.6, -3.2, 5.6), y: 0.38, levels: [{ h: 2.75 }], wall: 0.14, roof: 'flat',
        doors: [{ at: [-3.2, 6.9], w: 1.15 }], program: ['swa_torus_seed_vault'] }],
      note: 'front Rinkvolk weigh-office and cultivar vault; the six 11.4 m grain bins behind are bulk silos loaded by bucket elevator' },
    { key: 'swa-drum-warehouse', name: 'Tank-Plate Bonded Warehouse', culture: 'vinvolk', wealth: 0.58, types: ['industry', 'infrastructure'], residence: false, lot: [26, 18],
      bodies: [{ id: 'vault-hangar', poly: rect(21.6, 11.6, 0, -1.2), y: 0.65, levels: [{ h: 4.2 }], wall: 0.18, roof: 'flat',
        doors: [{ at: [-5.8, 4.6], w: 3.4 }, { at: [0, 4.6], w: 1.15 }, { at: [5.8, 4.6], w: 3.4 }],
        program: ['magazine', 'workshop', 'store'] }],
      note: 'triple barrel-vaulted tank-plate bonded warehouse opening onto the raised concrete loading dock' },
    { key: 'swa-bath-boilers', name: 'Steam-Boiler Bathhouse', culture: 'vinvolk', wealth: 0.68, types: ['civic'], residence: false, lot: [22, 18],
      bodies: [{ id: 'thermae', poly: rect(14.6, 11.8, -1.4, 0.4), y: 0.32, levels: [{ h: 4.4 }], wall: 0.24, roof: 'flat',
        doors: [{ at: [-1.4, 6.3], w: 1.5 }], program: ['voth_hammam', 'antechamber'] }],
      note: 'plastered Vinvolk steam bathhouse heated by twin rooftop horizontal boilers' },
    { key: 'swa-beetle-kraal', name: 'Draft-Beetle Kraal & Feed Silos', culture: 'vinvolk', wealth: 0.45, types: ['farm', 'infrastructure'], residence: false, lot: [26, 18],
      bodies: [{ id: 'kraal-stalls', poly: rect(14.6, 4.8, -1.8, -4.8), y: 0.14, levels: [{ h: 3.5 }], wall: 0.16, roof: 'flat',
        doors: [{ at: [-1.8, -2.4], w: 2.6, swing: 'none' }], program: ['stable', 'store'] }],
      note: 'vaulted rear draft-beetle stalls facing the semicircular tank-plate kraal yard and feed hoppers' },
    { key: 'swa-herb-dome', name: 'Tenders Botanical Ag-Dome', culture: 'rinkvolk', wealth: 0.72, types: ['farm', 'civic'], residence: false, lot: [20, 18],
      rooms: [{ id: 'ag-dome', kind: 'swa_torus_orchard_press', poly: herbDomePoly, y: 0.24, h: 4.4,
        doors: [{ at: edge(herbDomePoly, -0.8, 6.4), w: 1.2 }] }],
      note: 'preserved Ancient polycarbonate botanical dome furnished with white-ceramic scion grafting benches, cider press and Ring hearth' },
    { key: 'swa-salvage-foundry', name: 'Rotary Salvage Foundry', culture: 'vinvolk', wealth: 0.62, types: ['industry'], residence: false, lot: [30, 22],
      bodies: [{ id: 'smelter-hall', poly: rect(12.2, 12.4, -6.8, -2.4), y: 0.38, levels: [{ h: 4.5 }], wall: 0.22, roof: 'gable', pitch: 0.35,
        doors: [{ at: [-6.8, 3.8], w: 1.6 }], program: ['smithy', 'workshop'] }],
      note: 'heavy basalt-and-corrugated smelter hall beside the inclined outdoor rotary furnace and bridge crane' },
    { key: 'swa-bourse-rotunda', name: 'Petroleum-Tank Bourse Rotunda', culture: 'vinvolk', wealth: 0.78, types: ['civic', 'market'], residence: false, lot: [28, 24],
      rooms: [{ id: 'rotunda', kind: 'voth_judgment_hall', poly: boursePoly, y: 0.35, h: 4.8,
        doors: [{ at: edge(boursePoly, 0, 9.2), w: 3.0, swing: 'none' }, { at: edge(boursePoly, 0, -9.2), w: 2.6, swing: 'none' },
                { at: edge(boursePoly, 9.2, 0), w: 2.6, swing: 'none' }, { at: edge(boursePoly, -9.2, 0), w: 2.6, swing: 'none' }] }],
      note: 'cut-down 20 m petroleum storage tank bourse with cardinal portals and central assay & tariff hall' },
    { key: 'swa-feral-dome', name: 'Quarantined Feral Ag-Dome', culture: 'vinvolk', types: ['infrastructure'], lot: [22, 20],
      skip: 'Cataclysm-cracked feral ag-dome with cross-welded I-beam bulkhead airlock and barbed quarantine wire: sealed hazard' }
  ] });
})(KratorInteriors);
