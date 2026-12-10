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
  materials: ['stone', 'hide', 'metal'],
  w: 2.4, d: 0.75, h: 0.85, variants: 1,
  build: function (F) {
    const conc = F.col('concrete'), lea = F.col('orangeLeather'), gun = F.col('gunmetal');
    F.box(0, 0, -0.03, 2.34, 0.08, 0.68, 0, F.shade(conc, -0.12), 'stone');                /* recessed concrete toe-kick */
    F.box(0, 0.08, 0, 2.4, 0.22, 0.75, 0, conc, 'stone');                                 /* board-formed concrete plinth */
    F.box(0, 0.295, 0.365, 2.4, 0.02, 0.025, 0, gun, 'metal');                            /* gunmetal edge reveal */
    for (let i = 0; i < 3; i++) {
      const cx = -0.74 + i * 0.74;
      F.pillow(cx, 0.365, 0.05, 0.72, 0.13, 0.60, 0, lea, 'leather', { side: 0.5 });     /* 3 tufted leather seat cushions */
      F.pillow(cx, 0.59, -0.29, 0.72, 0.46, 0.14, 0, F.shade(lea, -0.08), 'leather', { side: 0.55 });
    }
    F.box(0, 0.30, -0.355, 2.4, 0.55, 0.04, 0, conc, 'stone');                            /* concrete wall spine */
    for (const s of [-1, 1]) {
      F.box(s * 1.15, 0.30, 0, 0.10, 0.28, 0.73, 0, conc, 'stone');                       /* plinth cheeks */
      F.bolster(s * 1.03, 0.47, 0.04, 0.54, 0.065, F.TAU / 4, F.shade(lea, -0.05), 'leather'); /* leather arm bolsters */
    }
  }
});

FURN({
  key: 'pylon_common_hearth_block', name: 'Orange hearth block', culture: 'pylon', tier: 'common', type: 'stove', setting: 'indoor',
  rooms: ['living', 'hall', 'kitchen'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['stone', 'timber', 'metal', 'emissive'],
  w: 1.8, d: 0.92, h: 1.5, variants: 1,
  build: function (F) {
    const ren = F.col('orangeRender'), dark = F.col('walnutDark'), conc = F.col('concrete'), gun = F.col('gunmetal');
    F.box(0, 0, 0.28, 1.80, 0.12, 0.36, 0, conc, 'stone');                                /* cantilevered concrete hearth slab */
    F.box(0, 0, -0.11, 1.60, 1.44, 0.70, 0, ren, 'stone');                                /* rendered chimney breast */
    F.box(0, 1.44, -0.09, 1.68, 0.06, 0.74, 0, F.col('walnut'), 'wood');                  /* walnut top cornice */
    F.box(0, 0.96, 0.25, 1.48, 0.06, 0.14, 0, F.col('walnut'), 'wood');                   /* walnut mantel shelf */
    F.box(0, 0.14, 0.18, 0.96, 0.68, 0.14, 0, gun, 'metal');                              /* gunmetal firebox surround */
    F.box(0, 0.18, 0.14, 0.82, 0.58, 0.16, 0, F.shade(dark, -0.45), 'stone');             /* recessed dark firebox */
    for (const gx of [-0.26, -0.09, 0.09, 0.26]) F.rod(gx, 0.20, 0.22, gx, 0.30, 0.22, 0.012, gun, 'metal');
    F.rod(-0.24, 0.26, 0.16, 0.24, 0.30, 0.18, 0.042, dark, 'wood');                      /* split walnut hearth logs */
    F.rod(0.22, 0.26, 0.19, -0.20, 0.33, 0.15, 0.038, dark, 'wood');
    F.pillow(0, 0.22, 0.17, 0.58, 0.07, 0.14, 0, F.col('ember'), 'glow');                 /* glowing ember bed */
    for (const [fx, fh] of [[-0.14, 0.20], [0.02, 0.26], [0.15, 0.18]]) F.cone(fx, 0.28, 0.17, 0.065, fh, 0, F.col('flame'), 'glow');
    const org = F.css(ren), wht = F.css(F.col('renderWhite')), gcss = F.css(gun);
    F.decal(0, 1.08, 0.244, 1.24, 0.26, 0, 'pylon-hearth-frieze', function (g, W, H) {
      g.fillStyle = org; g.fillRect(0, 0, W, H);
      g.strokeStyle = wht; g.lineWidth = 3; g.strokeRect(6, 6, W - 12, H - 12);
      g.fillStyle = gcss;
      for (let i = 0; i < 7; i++) { const x = W * (0.12 + i * 0.126); g.fillRect(x - 6, H * 0.34, 12, H * 0.32); }
    }, 'stone');
    F.lamp(0, 0.42, 0.34, 0.65, 5);
  }
});

FURN({
  key: 'pylon_court_platform_bed', name: 'Walnut platform bed', culture: 'pylon', tier: 'court', type: 'bed', setting: 'indoor',
  rooms: ['bedroom'], anchor: 'wall', clearance: { front: 0.9, left: 0.5, right: 0.5 },
  materials: ['timber', 'stone', 'cloth', 'hide', 'bronze'],
  w: 2.0, d: 2.3, h: 1.2, variants: 1,
  build: function (F) {
    const wal = F.col('walnut'), dk = F.col('walnutDark');
    F.box(0, 0, 0.05, 1.76, 0.18, 2.06, 0, F.col('concrete'), 'stone');                   /* recessed concrete plinth */
    F.box(0, 0.18, 0.05, 2.0, 0.12, 2.20, 0, wal, 'wood');                                /* cantilevered walnut platform */
    for (const sx of [-1, 1]) F.box(sx * 0.985, 0.22, 0.05, 0.02, 0.04, 2.16, 0, F.col('brassTag'), 'bronze');
    F.pillow(0, 0.40, 0.09, 1.78, 0.22, 1.98, 0, F.col('linenWhite'), 'cloth', { side: 0.55 });
    F.pillow(0, 0.525, 0.52, 1.80, 0.06, 0.92, 0, F.col('orangeLeather'), 'leather', { side: 0.5 });
    F.box(0, 0, -1.10, 2.0, 1.20, 0.08, 0, dk, 'wood');                                   /* walnut headboard wall */
    for (let i = 0; i < 9; i++) F.box(-0.84 + i * 0.21, 0.32, -1.05, 0.12, 0.82, 0.025, 0, wal, 'wood');
    for (const s of [-1, 1]) {
      F.pillow(s * 0.44, 0.57, -0.74, 0.64, 0.14, 0.36, 0, F.col('linenWhite'), 'cloth');
      F.bolster(s * 0.44, 0.56, -0.48, 0.56, 0.075, F.TAU / 4, F.col('orangeLeather'), 'leather');
    }
  }
});

FURN({
  key: 'pylon_common_niche_planter', name: 'Niche planter', culture: 'pylon', tier: 'common', type: 'vessel', setting: 'indoor',
  rooms: ['living', 'hall', 'antechamber', 'court'], anchor: 'wall', clearance: { front: 0.4 },
  materials: ['stone', 'terracotta', 'foliage', 'timber'],
  w: 0.7, d: 0.45, h: 1.8, variants: 1,
  build: function (F) {
    const conc = F.col('concrete'), ren = F.col('orangeRender');
    F.box(0, 0, -0.14, 0.70, 1.80, 0.17, 0, conc, 'stone');                               /* rear pier spine */
    for (const sx of [-0.29, 0.29]) F.box(sx, 0, 0.04, 0.12, 1.80, 0.37, 0, conc, 'stone');
    F.box(0, 0, 0.04, 0.46, 0.28, 0.37, 0, conc, 'stone');                                /* lower niche sill */
    F.box(0, 1.58, 0.04, 0.46, 0.22, 0.37, 0, conc, 'stone');                             /* upper niche lintel */
    F.box(0, 0.28, -0.04, 0.46, 1.30, 0.04, 0, ren, 'stone');                             /* orange-lined niche back */
    F.box(0, 0.28, 0.05, 0.48, 0.035, 0.36, 0, F.col('walnut'), 'wood');                  /* walnut sill board */
    F.lathe(0, 0.315, 0.06, [[0.09, 0], [0.15, 0.14], [0.16, 0.28], [0.14, 0.32]], 0, F.col('orangeLeather'), 'terracotta', { nu: 14 });
    F.cyl(0, 0.61, 0.06, 0.13, 0.025, 0, F.col('soil'), 'stone');
    for (const [dx, dz, hy] of [[-0.08, 0.03, 1.12], [0.07, 0.08, 1.28], [-0.02, -0.02, 1.40]]) {
      F.tube([[0, 0.62, 0.06], [dx * 0.6, 0.86, 0.06 + dz * 0.5], [dx, hy, 0.06 + dz]], 0.012, F.col('walnutDark'), 'wood', { seg: 6 });
      F.ell(dx, hy + 0.04, 0.06 + dz, 0.11, 0.07, 0.09, dx * 2, F.col('leafGreen'), 'plant');
      F.ell(dx * 0.7, hy - 0.14, 0.06 + dz * 0.7, 0.09, 0.055, 0.08, -dx * 2, F.shade(F.col('leafGreen'), -0.1), 'plant');
    }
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

/* ======== Wave #3 Pylon Arcology & Monolith Salvage Expansion (+8 pieces -> 16 total) ======== */

/* 9. Salvage Capsule-Tank Double Bunk */
FURN({
  key: 'pylon_capsule_tank_bunk', name: 'Salvaged Ancient capsule-tank double bunk',
  culture: 'pylon', tier: 'common', type: 'bed', role: 'bunk', setting: 'indoor',
  rooms: ['bedroom', 'dormitory', 'barracks', 'cottage'], anchor: 'wall', clearance: { front: 0.65 },
  materials: ['stone', 'plastic', 'metal', 'timber', 'cloth'],
  w: 2.08, d: 0.96, h: 1.82, variants: 1,
  build: function (F) {
    const conc = F.col('concrete'), pan = F.col('ancientPanel'), gun = F.col('gunmetal'), org = F.col('orangeRender');
    /* Board-formed concrete end bulkheads flush to z = -0.48 + orange berth liners */
    for (const sx of [-0.97, 0.97]) {
      F.box(sx, 0, 0, 0.14, 1.82, 0.96, 0, conc, 'stone');
      F.box(sx * 0.92, 0.28, 0, 0.04, 0.56, 0.84, 0, org, 'stone');
      F.box(sx * 0.92, 1.06, 0, 0.04, 0.56, 0.84, 0, org, 'stone');
    }
    F.box(0, 0, -0.45, 1.80, 1.80, 0.06, 0, pan, 'plastic');
    for (const by of [0.28, 1.06]) {
      F.box(0, by, 0.02, 1.80, 0.08, 0.88, 0, pan, 'plastic');
      F.box(0, by + 0.08, 0.44, 1.24, 0.09, 0.035, 0, F.col('walnut'), 'wood');
      F.pillow(0, by + 0.13, 0.02, 1.74, 0.10, 0.80, 0, F.col('linenWhite'), 'cloth', { side: 0.55 });
      F.pillow(0.24, by + 0.18, 0.02, 1.16, 0.05, 0.78, 0, F.col('orangeLeather'), 'cloth', { side: 0.5 });
      F.bolster(-0.66, by + 0.22, 0.02, 0.68, 0.075, F.TAU / 4, F.col('orangeLeather'), 'cloth');
    }
    for (const lx of [0.54, 0.82]) F.rod(lx, 0.04, 0.47, lx, 1.56, 0.47, 0.016, gun, 'metal');
    for (const ry of [0.34, 0.64, 0.94, 1.24]) F.rod(0.54, ry, 0.47, 0.82, ry, 0.47, 0.013, F.col('steelBright'), 'metal');
  }
});

/* 10. Neo-Ancient Orange Pill-Niche Shelving */
FURN({
  key: 'pylon_pill_niche_shelving', name: 'Neo-Ancient orange pill-niche shelving wall',
  culture: 'pylon', tier: 'common', type: 'shelf', role: 'bookcase', setting: 'indoor',
  rooms: ['living', 'study', 'library', 'hall', 'shop', 'store'], anchor: 'wall', clearance: { front: 0.55 },
  materials: ['stone', 'timber', 'cloth', 'bronze'],
  w: 1.68, d: 0.46, h: 1.96, variants: 1,
  build: function (F) {
    const wht = F.col('renderWhite'), org = F.col('orangeRender'), wal = F.col('walnut');
    /* Monolithic #EEEBE5 render surround flush to z = -0.23 framing twin orange pill-niches */
    F.box(0, 0, -0.19, 1.68, 1.96, 0.08, 0, wht, 'stone');
    F.box(0, 0, 0.04, 1.68, 0.24, 0.38, 0, wht, 'stone');
    F.box(0, 1.76, 0.04, 1.68, 0.20, 0.38, 0, wht, 'stone');
    for (const px of [-0.76, 0, 0.76]) F.box(px, 0.24, 0.04, 0.16, 1.52, 0.38, 0, wht, 'stone');
    for (const nx of [-0.38, 0.38]) {
      F.box(nx, 0.24, -0.13, 0.60, 1.52, 0.04, 0, org, 'stone');
      for (const sy of [0.62, 1.02, 1.42]) F.box(nx, sy, 0.03, 0.60, 0.035, 0.34, 0, wal, 'wood');
      for (let b = 0; b < 4; b++) {
        F.box(nx - 0.18 + b * 0.11, 0.655, 0.03, 0.085, 0.28, 0.24, 0, b % 2 === 0 ? F.col('orangeLeather') : F.col('linenWhite'), 'cloth');
      }
      F.lathe(nx, 1.055, 0.04, [[0.07, 0], [0.11, 0.14], [0.08, 0.26]], 0, F.col('copperCoil'), 'bronze', { nu: 12 });
    }
  }
});

/* 11. Monolith Relic Assay Vitrine (Court Electric/Cyan Tier) */
FURN({
  key: 'pylon_monolith_relic_vitrine', name: 'Monolith relic assay vitrine pedestal',
  culture: 'pylon', tier: 'court', type: 'workstation', job: 'customs', setting: 'indoor',
  rooms: ['study', 'hall', 'shop', 'workshop', 'library'], anchor: 'floor', clearance: { front: 0.65, back: 0.55 },
  materials: ['stone', 'timber', 'metal', 'glass', 'emissive', 'bronze'],
  w: 0.96, d: 0.72, h: 1.52, variants: 1,
  build: function (F) {
    const conc = F.col('concrete'), wal = F.col('walnut'), gun = F.col('gunmetal');
    F.box(0, 0, 0, 0.92, 0.82, 0.68, 0, conc, 'stone');
    F.box(0, 0.16, 0.33, 0.68, 0.48, 0.03, 0, F.col('orangeRender'), 'stone');
    F.box(0, 0.82, 0, 0.96, 0.06, 0.72, 0, wal, 'wood');
    /* Gunmetal corner mullions, glass vitrine hood & glowing cyan Monolith core relic on brass cradle */
    for (const sx of [-0.42, 0.42]) for (const sz of [-0.30, 0.30]) F.box(sx, 0.88, sz, 0.035, 0.58, 0.035, 0, gun, 'metal');
    F.box(0, 1.46, 0, 0.90, 0.05, 0.66, 0, gun, 'metal');
    F.box(0, 0.88, 0, 0.82, 0.58, 0.58, 0, F.col('cyanCell'), 'glass');
    F.lathe(0, 0.88, 0, [[0.14, 0], [0.09, 0.08], [0.12, 0.12]], 0, F.col('brassTag'), 'bronze', { nu: 12 });
    F.lathe(0, 1.00, 0, [[0.08, 0], [0.13, 0.16], [0.08, 0.32]], 0, F.col('cyanCell'), 'glow', { nu: 12 });
    F.lamp(0, 1.16, 0, 0.55, 4);
  }
});

/* 12. Crawler Mechanic's Standing Hex-Grille Tool Rack */
FURN({
  key: 'pylon_crawler_mechanic_tool_rack', name: "Crawler mechanic's gunmetal tool rack",
  culture: 'pylon', tier: 'common', type: 'rack', role: 'rack', job: 'smithing', setting: 'indoor',
  rooms: ['workshop', 'smithy', 'store', 'barracks'], anchor: 'wall', hung: false, clearance: { front: 0.65 },
  materials: ['metal', 'stone', 'bronze'],
  w: 1.46, d: 0.42, h: 1.72, variants: 1,
  build: function (F) {
    const gun = F.col('gunmetal'), stl = F.col('steelBright'), org = F.col('orangeRender');
    /* Standing concrete foot-blocks & gunmetal tool frame flush to z = -0.21 */
    for (const sx of [-0.64, 0.64]) {
      F.box(sx, 0, 0, 0.14, 0.12, 0.42, 0, F.col('concrete'), 'stone');
      F.box(sx, 0.12, -0.15, 0.06, 1.58, 0.08, 0, gun, 'metal');
    }
    F.box(0, 0.42, -0.02, 1.38, 0.06, 0.36, 0, gun, 'metal');
    F.box(0, 0.72, -0.18, 1.32, 0.96, 0.04, 0, gun, 'metal');
    F.box(0, 1.56, -0.15, 1.32, 0.12, 0.05, 0, org, 'stone');
    /* Hung torque spanners, copper coils & hydraulic cylinders (0% English) */
    for (let i = 0; i < 5; i++) {
      const tx = -0.48 + i * 0.24;
      F.rod(tx, 0.92, -0.14, tx, 1.44, -0.14, 0.016, stl, 'metal');
      F.cyl(tx, 1.42, -0.14, 0.036, 0.04, Math.PI / 2, stl, 'metal');
    }
    for (const cx of [-0.36, 0, 0.36]) F.cyl(cx, 0.48, 0.0, 0.085, 0.18, 0, F.col('copperCoil'), 'bronze');
  }
});

/* 13. Board-Formed Concrete & Walnut Dining Table */
FURN({
  key: 'pylon_concrete_dining_table', name: 'Board-formed concrete and walnut dining table',
  culture: 'pylon', tier: 'common', type: 'table', setting: 'indoor',
  rooms: ['hall', 'living', 'kitchen', 'tavern', 'cottage'], anchor: 'floor',
  clearance: { front: 0.65, back: 0.65, left: 0.55, right: 0.55 },
  materials: ['stone', 'timber', 'metal'],
  w: 2.10, d: 0.98, h: 0.78, variants: 1,
  build: function (F) {
    const conc = F.col('concrete'), wal = F.col('walnut');
    for (const sx of [-0.74, 0.74]) {
      F.box(sx, 0, 0, 0.18, 0.70, 0.74, 0, conc, 'stone');
      F.box(sx, 0, 0, 0.26, 0.08, 0.82, 0, F.col('concreteLight'), 'stone');
    }
    F.box(0, 0.28, 0, 1.48, 0.08, 0.12, 0, F.col('gunmetal'), 'metal');
    F.box(0, 0.70, 0, 2.10, 0.08, 0.98, 0, wal, 'wood');
  }
});

/* 14. Salvaged Hex-Grille Floor Brazier */
FURN({
  key: 'pylon_hex_grille_brazier', name: 'Salvaged Ancient hex-grille brazier',
  culture: 'pylon', tier: 'common', type: 'brazier', setting: 'both',
  rooms: ['living', 'hall', 'tavern', 'antechamber', 'workshop'], anchor: 'floor',
  clearance: { front: 0.45, back: 0.45, left: 0.45, right: 0.45 },
  materials: ['stone', 'metal', 'emissive'],
  w: 0.84, d: 0.84, h: 0.62, variants: 1,
  build: function (F) {
    F.frustum(0, 0, 0, 0.40, 0.34, 0.16, 0, F.col('concrete'), 'stone', 6);
    F.frustum(0, 0.16, 0, 0.32, 0.40, 0.36, 0, F.col('gunmetal'), 'metal', 6);
    F.frustum(0, 0.52, 0, 0.42, 0.42, 0.04, 0, F.col('steelBright'), 'metal', 6);
    F.pillow(0, 0.53, 0, 0.48, 0.08, 0.48, 0, F.col('ember'), 'glow');
    for (const fx of [-0.10, 0.08]) F.cone(fx, 0.56, 0, 0.06, 0.08, 0, F.col('flame'), 'glow');
  }
});

/* 15. Board-Formed Concrete Plinth Bench */
FURN({
  key: 'pylon_concrete_plinth_bench', name: 'Board-formed concrete and orange-leather bench',
  culture: 'pylon', tier: 'common', type: 'bench', setting: 'both',
  rooms: ['hall', 'living', 'tavern', 'antechamber', 'barracks'], anchor: 'floor',
  clearance: { front: 0.5 },
  materials: ['stone', 'timber', 'hide'],
  w: 1.64, d: 0.50, h: 0.50, variants: 1,
  build: function (F) {
    for (const sx of [-0.62, 0.62]) F.box(sx, 0, 0, 0.18, 0.38, 0.46, 0, F.col('concrete'), 'stone');
    F.box(0, 0.38, 0, 1.64, 0.05, 0.50, 0, F.col('walnut'), 'wood');
    F.pillow(0, 0.465, 0, 1.54, 0.07, 0.44, 0, F.col('orangeLeather'), 'leather', { side: 0.5 });
  }
});

/* 16. Repurposed Ancient Bulkhead Larder Locker (FOOD Role: 'larder') */
FURN({
  key: 'pylon_salvage_larder_locker', name: 'Repurposed Ancient bulkhead larder locker',
  culture: 'pylon', tier: 'common', type: 'storage', role: 'larder', setting: 'indoor',
  rooms: ['kitchen', 'living', 'cottage', 'store', 'tavern'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['stone', 'plastic', 'metal', 'timber'],
  w: 1.16, d: 0.56, h: 1.68, variants: 1,
  build: function (F) {
    const conc = F.col('concrete'), pan = F.col('ancientPanel'), gun = F.col('gunmetal');
    /* Concrete plinth & walnut cap flush to z = -0.28 */
    F.box(0, 0, 0, 1.16, 0.14, 0.56, 0, conc, 'stone');
    F.box(0, 0.14, -0.02, 1.10, 1.46, 0.52, 0, pan, 'plastic');
    F.box(0, 1.60, 0, 1.16, 0.08, 0.56, 0, F.col('walnut'), 'wood');
    for (const sy of [0.18, 0.88]) {
      F.box(0, sy, 0.25, 1.00, 0.64, 0.03, 0, F.col('orangeRender'), 'stone');
      F.cyl(0.36, sy + 0.32, 0.275, 0.055, 0.025, Math.PI / 2, gun, 'metal');
    }
  }
});

