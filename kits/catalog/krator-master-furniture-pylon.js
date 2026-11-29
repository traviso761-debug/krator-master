/* ======================================================================
   Pylon furniture: the signature pieces only.
   Pylon (kits/pylon), Iziz's vassal arcology city, furnishes from the Iziz
   sets outright (the owner, 2026-10-18): its interiors set chains pylon ->
   iziz -> post-apoc -> scrap -> generic (kits/interiors/sets/pylon.js), so
   every role a room needs comes from those. What is Pylon's own is what the
   owner's interior pictures show (kits/pylon/refs/pylon int*.jpg): built-in
   orange leather banquettes on concrete plinths, an orange hearth block,
   a walnut platform bed against a walnut wall, planters in orange-lined
   niches. Board-formed concrete, walnut, Iziz orange.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('pylon', { name: 'Pylon', pack: 'iziz', influences: 'neo-Ancient modernism; the Iziz Vernacular',
  materials: 'board-formed concrete, walnut, orange leather, white linen, gunmetal',
  palette: {
    concrete: 0x8e8b86, concreteLight: 0xb8b2a6, renderWhite: 0xeeebe5, orangeLeather: 0xd8702a, orangeRender: 0xe07a2a,
    walnut: 0x6e3a22, walnutDark: 0x4a2616, linenWhite: 0xece6da, gunmetal: 0x4a5058, ember: 0xd9762c, flame: 0xffb04a,
    leafGreen: 0x5a7a3a, soil: 0x4a3a2a,
    ancientPanel: 0xe8e6df, cyanCell: 0x56d8f2, copperCoil: 0xb86830, steelBright: 0x9aa0a6, brassTag: 0xc89e3c
  } });
/* END PALETTE */

FURN({
  key: 'pylon_common_banquette', name: 'Leather banquette', culture: 'pylon', tier: 'common', type: 'bench', setting: 'indoor',
  rooms: ['living', 'hall', 'tavern', 'antechamber'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['stone', 'cloth'],
  w: 2.4, d: 0.75, h: 0.85, variants: 1,
  build: function (F) {
    const conc = F.col('concrete'), lea = F.col('orangeLeather');
    F.box(0, 0, 0, 2.4, 0.3, 0.75, 0, conc, 'stone');                                   /* the concrete plinth */
    F.box(0, 0.3, 0.04, 2.36, 0.14, 0.62, 0, lea, 'cloth');                             /* the seat cushion */
    F.box(0, 0.3, -0.3, 2.36, 0.55, 0.15, 0, F.shade(lea, -0.08), 'cloth');             /* the back, against the wall */
    for (const s of [-1, 1]) F.box(s * 1.15, 0.3, 0, 0.1, 0.28, 0.72, 0, conc, 'stone'); /* the plinth's cheeks */
  }
});

FURN({
  key: 'pylon_common_hearth_block', name: 'Orange hearth block', culture: 'pylon', tier: 'common', type: 'stove', setting: 'indoor',
  rooms: ['living', 'hall', 'kitchen'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['stone', 'emissive'],
  w: 1.8, d: 0.92, h: 1.5, variants: 1,
  build: function (F) {
    const ren = F.col('orangeRender'), dark = F.col('walnutDark');
    F.box(0, 0, -0.11, 1.6, 1.5, 0.7, 0, ren, 'stone');                                     /* the rendered block */
    F.box(0, 0.25, 0.19, 0.9, 0.6, 0.12, 0, F.shade(dark, -0.4), 'stone');               /* the firebox mouth */
    F.box(0, 0.25, 0.25, 0.7, 0.12, 0.05, 0, F.col('ember'), 'glow');                   /* the embers */
    F.box(0, 0, 0.31, 1.8, 0.12, 0.3, 0, F.col('concrete'), 'stone');                   /* the hearth slab */
  }
});

FURN({
  key: 'pylon_court_platform_bed', name: 'Walnut platform bed', culture: 'pylon', tier: 'court', type: 'bed', setting: 'indoor',
  rooms: ['bedroom'], anchor: 'wall', clearance: { front: 0.9, left: 0.5, right: 0.5 },
  materials: ['timber', 'stone', 'cloth'],
  w: 2.0, d: 2.3, h: 1.2, variants: 1,
  build: function (F) {
    const wal = F.col('walnut');
    F.box(0, 0, 0.05, 1.8, 0.18, 2.1, 0, F.col('concrete'), 'stone');                   /* the concrete plinth */
    F.box(0, 0.18, 0.05, 2.0, 0.12, 2.2, 0, wal, 'wood');                               /* the walnut platform */
    F.box(0, 0.3, 0.1, 1.8, 0.2, 2.0, 0, F.col('linenWhite'), 'cloth');                  /* the mattress */
    F.box(0, 0.5, 0.55, 1.8, 0.04, 0.9, 0, F.col('orangeLeather'), 'cloth');            /* the throw */
    F.box(0, 0, -1.1, 2.0, 1.2, 0.08, 0, F.shade(wal, -0.1), 'wood');                   /* the walnut headboard wall */
    for (const s of [-1, 1]) F.blob(s * 0.45, 0.6, -0.8, 0.28, 0.1, 0, F.col('linenWhite'), 'cloth');
  }
});

FURN({
  key: 'pylon_common_niche_planter', name: 'Niche planter', culture: 'pylon', tier: 'common', type: 'vessel', setting: 'indoor',
  rooms: ['living', 'hall', 'antechamber', 'court'], anchor: 'wall', clearance: { front: 0.4 },
  materials: ['stone', 'foliage'],
  w: 0.7, d: 0.45, h: 1.8, variants: 1,
  build: function (F) {
    const conc = F.col('concrete'), ren = F.col('orangeRender');
    F.box(0, 0, 0, 0.7, 1.8, 0.45, 0, conc, 'stone');                                   /* the concrete pier */
    F.box(0, 0.25, 0.12, 0.5, 1.3, 0.24, 0, ren, 'stone');                              /* the orange-lined niche */
    F.box(0, 0.25, 0.12, 0.44, 0.3, 0.2, 0, F.col('soil'), 'stone');                    /* the soil */
    for (let i = 0; i < 3; i++) F.blob(-0.1 + i * 0.1, 0.65 + i * 0.12, 0.14, 0.14, 0.12, 0, F.col('leafGreen'), 'plant');
  }
});

/* ======== Pylon Governor's Palace & Salvage Assay Pieces (kits/pylon/palace/FURNITURE.md NEW) ======== */
FURN({
  key: 'pylon_parts_rack', name: 'Graded Ancient salvage parts rack', culture: 'pylon', tier: 'common', type: 'shelf', role: 'rack', setting: 'indoor',
  rooms: ['store', 'workshop', 'study', 'shop'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['metal', 'plastic', 'emissive', 'bronze', 'cloth'], w: 1.56, d: 0.52, h: 1.94, variants: 1,
  build: function (F) {
    /* slotted gunmetal industrial uprights, diagonal rear X-brace and flanged steel shelves */
    for (const sx of [-0.72, 0.72]) for (const sz of [-0.22, 0.20]) {
      F.box(sx, 0, sz, 0.055, 1.92, 0.055, 0, F.col('gunmetal'), 'metal');
      F.box(sx, 0, sz, 0.085, 0.03, 0.085, 0, F.col('steelBright'), 'metal');
    }
    F.box(0, 0.08, -0.235, 1.48, 1.80, 0.02, 0, F.col('gunmetal'), 'metal');
    F.beam(-0.68, 0.12, -0.22, 0.68, 1.82, -0.22, 0.035, 0.015, F.col('steelBright'), 'metal');
    F.beam(0.68, 0.12, -0.22, -0.68, 1.82, -0.22, 0.035, 0.015, F.col('steelBright'), 'metal');
    for (const sy of [0.10, 0.68, 1.26, 1.84]) {
      F.box(0, sy, 0, 1.52, 0.04, 0.48, 0, F.col('steelBright'), 'metal');
      F.box(0, sy - 0.02, 0.225, 1.52, 0.03, 0.02, 0, F.col('gunmetal'), 'metal');
    }
    /* shelf 1: cream-polymer Ancient hull sub-assemblies & stencilled inventory board */
    const pan = F.css(F.col('ancientPanel')), org = F.css(F.col('orangeRender')), gun = F.css(F.col('gunmetal'));
    for (let i = 0; i < 4; i++) {
      const bx = -0.50 + i * 0.33;
      F.box(bx, 0.14, 0.01, 0.24, 0.42, 0.34, 0.04 * (i % 2 ? 1 : -1), F.col('ancientPanel'), 'plastic');
      F.box(bx, 0.50, 0.01, 0.26, 0.04, 0.36, 0.04 * (i % 2 ? 1 : -1), F.col('gunmetal'), 'metal');
    }
    F.decal(-0.50, 0.20, 0.19, 0.18, 0.24, 0, 'pylon-salvage-bin-tag', function (g, W, H) {
      g.fillStyle = pan; g.fillRect(0, 0, W, H);
      g.fillStyle = org; g.fillRect(0, 0, W, H * 0.26);
      g.strokeStyle = gun; g.lineWidth = 3;
      for (let r = 0; r < 3; r++) { g.beginPath(); g.moveTo(W * 0.15, H * (0.45 + r * 0.18)); g.lineTo(W * 0.85, H * (0.45 + r * 0.18)); g.stroke(); }
    }, 'plastic');
    /* shelf 2: glowing cyan capacitor cells with busbar terminals and looped conduit */
    for (let c = 0; c < 3; c++) {
      const cx = -0.44 + c * 0.44;
      F.lathe(cx, 0.72, 0, [[0.105, 0], [0.095, 0.05], [0.098, 0.34], [0.075, 0.38]], 0, F.col('gunmetal'), 'metal', { nu: 14 });
      F.cyl(cx, 1.10, 0, 0.082, 0.045, 0, F.col('cyanCell'), 'glow');
      for (const tx of [-0.035, 0.035]) F.cyl(cx + tx, 1.145, 0, 0.014, 0.035, 0, F.col('brassTag'), 'bronze');
    }
    F.tube([[-0.44, 1.17, 0], [-0.22, 1.22, 0.08], [0, 1.17, 0], [0.22, 1.22, -0.06], [0.44, 1.17, 0]], 0.010, F.col('copperCoil'), 'bronze', { seg: 6 });
    /* shelf 3: wound copper stator coils with orange Salvagers' Guild lot tags */
    for (let k = 0; k < 3; k++) {
      const kx = -0.42 + k * 0.42;
      F.lathe(kx, 1.30, 0, [[0.11, 0], [0.12, 0.06], [0.09, 0.16], [0.12, 0.28], [0.10, 0.34]], 0, F.col('copperCoil'), 'bronze', { nu: 14, flute: { n: 12, amp: 0.03 } });
      F.box(kx, 1.36, 0.16, 0.10, 0.14, 0.018, 0, F.col('orangeLeather'), 'cloth');
    }
    F.lamp(0, 1.12, 0.18, 0.45, 4);
  }
});

FURN({
  key: 'pylon_city_banner', name: "Salvagers' Guild gantry and Monolith banner", culture: 'pylon', tier: 'court', type: 'banner', role: 'banner', setting: 'indoor',
  rooms: ['hall', 'court', 'study', 'antechamber'], anchor: 'wall', hung: 'top', clearance: { front: 0.3 },
  materials: ['cloth', 'metal', 'timber', 'bronze'], w: 1.16, d: 0.10, h: 2.18, variants: 1,
  build: function (F) {
    /* gunmetal gantry crossbar with wall brackets, turned walnut finials and brass suspension rings */
    for (const sx of [-0.42, 0.42]) F.box(sx, 2.08, -0.03, 0.06, 0.08, 0.04, 0, F.col('gunmetal'), 'metal');
    F.rod(-0.54, 2.12, -0.005, 0.54, 2.12, -0.005, 0.022, F.col('gunmetal'), 'metal');
    for (const sx of [-0.55, 0.55]) F.lathe(sx, 2.09, -0.005, [[0.02, 0], [0.036, 0.03], [0.02, 0.06]], 0, F.col('walnut'), 'wood', { nu: 10 });
    for (let r = 0; r < 5; r++) F.cyl(-0.38 + r * 0.19, 2.09, -0.005, 0.028, 0.016, Math.PI / 2, F.col('brassTag'), 'bronze');
    F.box(0, 0.18, -0.018, 0.98, 1.90, 0.018, 0, F.col('orangeRender'), 'cloth');
    for (let i = 0; i < 4; i++) {
      const x = -0.36 + i * 0.24;
      F.box(x, 0.06, -0.018, 0.17, 0.12, 0.018, 0, F.col('orangeLeather'), 'cloth');
      F.cyl(x, 0.03, -0.018, 0.018, 0.03, 0, F.col('brassTag'), 'bronze');
    }
    const org = F.css(F.col('orangeRender')), wht = F.css(F.col('renderWhite')), gun = F.css(F.col('gunmetal')), cyn = F.css(F.col('cyanCell'));
    F.decal(0, 0.22, -0.004, 0.92, 1.82, 0, 'pylon-salvagers-banner', function (g, W, H) {
      g.fillStyle = org; g.fillRect(0, 0, W, H);
      g.strokeStyle = wht; g.lineWidth = W * 0.035; g.strokeRect(W * 0.06, H * 0.04, W * 0.88, H * 0.92);
      /* stepped Izani chevron header & footer */
      g.fillStyle = gun; g.fillRect(W * 0.10, H * 0.07, W * 0.80, H * 0.04); g.fillRect(W * 0.10, H * 0.89, W * 0.80, H * 0.04);
      /* Monolith tower & twin salvage gantry crane silhouette */
      g.fillStyle = wht;
      g.fillRect(W * 0.41, H * 0.16, W * 0.18, H * 0.68);
      g.fillRect(W * 0.18, H * 0.24, W * 0.64, H * 0.055);
      g.fillRect(W * 0.20, H * 0.24, W * 0.055, H * 0.60);
      g.fillRect(W * 0.745, H * 0.24, W * 0.055, H * 0.60);
      /* diagonal gantry truss & hoist hook */
      g.strokeStyle = wht; g.lineWidth = W * 0.022;
      g.beginPath(); g.moveTo(W * 0.255, H * 0.24); g.lineTo(W * 0.41, H * 0.36); g.moveTo(W * 0.745, H * 0.24); g.lineTo(W * 0.59, H * 0.36); g.stroke();
      g.fillStyle = gun; g.fillRect(W * 0.47, H * 0.28, W * 0.06, H * 0.40);
      g.fillStyle = cyn; g.beginPath(); g.arc(W * 0.50, H * 0.22, W * 0.045, 0, Math.PI * 2); g.fill();
    }, 'cloth');
  }
});

FURN({
  key: 'pylon_assay_scale', name: 'Salvage tithe steel beam balance', culture: 'pylon', tier: 'common', type: 'workstation', setting: 'indoor', job: 'customs',
  rooms: ['study', 'shop', 'store', 'workshop'], anchor: 'floor', clearance: { front: 0.8, back: 0.6 },
  materials: ['stone', 'timber', 'metal', 'bronze', 'emissive'], w: 1.44, d: 0.72, h: 1.54, variants: 1,
  build: function (F) {
    /* board-formed concrete pedestal with recessed orange-rendered front niche & walnut top */
    F.box(0, 0, 0, 1.40, 0.72, 0.68, 0, F.col('concrete'), 'stone');
    F.box(0, 0.14, 0.325, 1.12, 0.46, 0.03, 0, F.col('orangeRender'), 'stone');
    const org = F.css(F.col('orangeRender')), wht = F.css(F.col('renderWhite')), gun = F.css(F.col('gunmetal'));
    F.decal(0, 0.20, 0.344, 0.96, 0.34, 0, 'pylon-assay-plaque', function (g, W, H) {
      g.fillStyle = org; g.fillRect(0, 0, W, H);
      g.strokeStyle = wht; g.lineWidth = 3; g.strokeRect(6, 6, W - 12, H - 12);
      /* imperial ten-percent tithe sun-and-scale emblem */
      g.fillStyle = wht; g.beginPath(); g.arc(W * 0.5, H * 0.5, H * 0.26, 0, Math.PI * 2); g.fill();
      g.fillStyle = gun; g.fillRect(W * 0.28, H * 0.46, W * 0.44, H * 0.08);
    }, 'stone');
    F.box(0, 0.72, 0, 1.44, 0.06, 0.72, 0, F.col('walnut'), 'wood');
    /* machined gunmetal balance column, pointer dial, steel crossbeam & twin suspended pans */
    F.lathe(0, 0.78, -0.04, [[0.11, 0], [0.06, 0.08], [0.038, 0.58], [0.075, 0.66]], 0, F.col('gunmetal'), 'metal', { nu: 14 });
    F.rod(-0.48, 1.44, -0.04, 0.48, 1.44, -0.04, 0.018, F.col('steelBright'), 'metal');
    F.cone(0, 1.46, -0.04, 0.04, 0.08, 0, F.col('brassTag'), 'bronze');
    for (const sx of [-0.46, 0.46]) {
      for (const sz of [-0.09, 0.09]) F.rod(sx, 1.44, -0.04, sx, 1.02, -0.04 + sz, 0.007, F.col('steelBright'), 'metal');
      F.rod(sx, 1.44, -0.04, sx - 0.09, 1.02, -0.04, 0.007, F.col('steelBright'), 'metal');
      F.lathe(sx, 0.98, -0.04, [[0.11, 0], [0.155, 0.025], [0.145, 0.04]], 0, F.col('steelBright'), 'metal', { nu: 14 });
    }
    /* glowing salvage cell on left pan, calibrated brass weights on right pan + fitted walnut weight block */
    F.cyl(-0.46, 1.01, -0.04, 0.065, 0.12, 0, F.col('cyanCell'), 'glow');
    F.cyl(0.46, 1.01, -0.04, 0.055, 0.09, 0, F.col('brassTag'), 'bronze');
    F.box(0.42, 0.78, 0.20, 0.36, 0.05, 0.12, 0, F.col('walnutDark'), 'wood');
    for (let w = 0; w < 4; w++) F.cyl(0.30 + w * 0.08, 0.83, 0.20, 0.028 - w * 0.003, 0.06 - w * 0.008, 0, F.col('brassTag'), 'bronze');
  }
});

FURN({
  key: 'pylon_council_table', name: "Guild masters' concrete-and-walnut council table", culture: 'pylon', tier: 'court', type: 'table', role: 'table', setting: 'indoor',
  rooms: ['hall', 'study', 'court'], anchor: 'floor', clearance: { front: 0.9, back: 0.9, left: 0.7, right: 0.7 },
  materials: ['stone', 'timber', 'cloth', 'metal', 'emissive', 'bronze'], w: 3.4, d: 1.68, h: 0.88, variants: 1,
  build: function (F) {
    /* twin fluted brutalist concrete drum piers & steel stretcher beam */
    for (const sx of [-1.05, 1.05]) {
      F.box(sx, 0, 0, 0.38, 0.72, 0.76, 0, F.col('concrete'), 'stone');
      for (const sz of [-0.38, 0.38]) F.lathe(sx, 0, sz, [[0.19, 0], [0.18, 0.72]], 0, F.col('concrete'), 'stone', { nu: 14, flute: { n: 8, amp: 0.04 } });
    }
    F.box(0, 0.34, 0, 1.80, 0.08, 0.16, 0, F.col('gunmetal'), 'metal');
    /* bevelled walnut slab top, inlaid concrete salvage-zone trough, Monolith scale marker & desk lamps */
    F.box(0, 0.70, 0, 3.16, 0.04, 1.18, 0, F.col('walnutDark'), 'wood');
    F.box(0, 0.74, 0, 3.26, 0.06, 1.26, 0, F.col('walnut'), 'wood');
    F.box(0, 0.80, 0, 2.56, 0.02, 0.40, 0, F.col('concreteLight'), 'stone');
    F.frustum(0, 0.82, 0, 0.06, 0.035, 0.06, 0, F.col('brassTag'), 'bronze', 4);
    for (const lx of [-0.86, 0.86]) {
      F.cyl(lx, 0.82, 0, 0.045, 0.02, 0, F.col('gunmetal'), 'metal');
      F.cyl(lx, 0.84, 0, 0.035, 0.035, 0, F.col('flame'), 'glow');
    }
    /* eight swivel gunmetal-and-walnut council chairs with stuffed orange leather cushions */
    for (const sx of [-1.10, -0.36, 0.36, 1.10]) {
      for (const sz of [-1, 1]) {
        const z = sz * 0.64;
        F.lathe(sx, 0, z, [[0.17, 0], [0.05, 0.04], [0.035, 0.40]], 0, F.col('gunmetal'), 'metal', { nu: 12 });
        F.pillow(sx, 0.45, z, 0.44, 0.09, 0.40, 0, F.col('orangeLeather'), 'cloth', { side: 0.45 });
        F.box(sx, 0.48, z + sz * 0.16, 0.42, 0.34, 0.06, 0, F.col('walnutDark'), 'wood');
        F.pillow(sx, 0.65, z + sz * 0.125, 0.36, 0.24, 0.06, 0, F.col('orangeLeather'), 'cloth', { side: 0.35 });
      }
    }
  }
});
