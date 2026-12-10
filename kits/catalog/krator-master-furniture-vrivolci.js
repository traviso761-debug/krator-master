/* ======================================================================
   Vrivolci furniture: the Free Giants and emancipated human freedmen of Greenstep — Tallwalls, Rilleforge,
   Tallhouse and Cloudstep. Dual bio-scale constitutional commonwealth: 2.0x Giants (~3.56 m tall, both
   four-armed and two-armed) living as equal citizens beside 1.0x human ex-slaves who broke Dalab's chains.
   Sacred taboos: ZERO Dalab "The God" or Solar-Eye priest emblems ("Dagod no si wi; spirla si wi"), ZERO
   English text. Every shackle struck off at Rilleforge lava-tube smithy is kept as a sundered-link trophy or
   reforged into cliff-chains, four-arm hooked billhooks and anti-walker grapnels; spirals and Ogham-stave
   tallies are adopted from the highland Talovolci and turn strictly sunwise / right-handed (+1, outward
   clockwise as seen from in front or from above). Regional materials: dressed polygonal rille basalt,
   seasoned cork-oak, reforged fetter iron, West-Crater saltpeter crystals, tin hoops, bioluminescent
   Clodosriba lava-tube glow-mushrooms, and Cloudstep lotus-silk dyed in madder-crimson and weld-gold.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('vrivolci', { name: 'Vrivolci (Free Giants)', pack: null,
  influences: 'Emancipated Free-Giant & freedman dual-scale commonwealth; adopted Gaulish/Talovolci sunwise spirals; Rilleforge struck-shackle ironwork',
  materials: 'polygonal rille basalt, cork-oak, reforged shackle iron, tin, bronze, lotus-silk in madder and weld, fleece, saltpeter crystal, Clodosriba glow-mushroom',
  palette: {
    corkOak: 0x7c5a3c, corkDark: 0x4e3724, corkPale: 0xa88660, wicker: 0x9e8052,
    basalt: 0x46484e, basaltDark: 0x2e3036, basaltPale: 0x686a72, slate: 0x585c64,
    ironFetter: 0x3a3e44, ironBright: 0x6e7680, tinHoop: 0xaeb6be, bronze: 0xb28238,
    madder: 0xa42c24, madderDeep: 0x6e1c18, weld: 0xdcb83a, lotusSilk: 0xe6dcc8, fleece: 0xded4be,
    hide: 0x8c6848, nitreWhite: 0xeef2f4, nitreBrine: 0xc2d4d8, saltRock: 0xdad0c4,
    glowCap: 0x7ef0d0, glowStem: 0xb8ccb8, ember: 0xd96e26, flame: 0xff9e3c,
    boarRoast: 0x7e3226, breadLoaf: 0xc2904e, aleCap: 0x684862, mistTea: 0x7ea660
  } });
/* END PALETTE */

const VRIVOLCI_FX = {
  /* strictly sunwise / right-handed (+1) spiral: outward clockwise viewed from +Z (axis 'z') or +Y (axis 'y') */
  spiral: function (F, a, b, c, R, turns, r, col, fam, axis) {
    const n = Math.max(12, Math.round(turns * 18)), pts = [];
    for (let i = 0; i <= n; i++) {
      const t = i / n, rad = R * (0.12 + 0.88 * t), an = t * turns * F.TAU;
      pts.push(axis === 'y'
        ? [a + Math.cos(an) * rad, b, c + Math.sin(an) * rad]
        : [a + Math.cos(-an) * rad, b + Math.sin(-an) * rad, c]);
    }
    F.tube(pts, r, col, fam, { seg: 6 });
  },
  /* a sundered iron shackle half-ring struck open at the gap: sgn = -1 (left jaw) or +1 (right jaw) */
  struckHalf: function (F, cx, cy, cz, R, r, sgn, col, fam) {
    const pts = [], n = 12;
    const a0 = sgn < 0 ? Math.PI * 0.36 : -Math.PI * 0.64;
    const a1 = sgn < 0 ? Math.PI * 1.64 : Math.PI * 0.64;
    for (let i = 0; i <= n; i++) {
      const a = a0 + (a1 - a0) * (i / n);
      pts.push([cx + Math.cos(a) * R, cy + Math.sin(a) * R, cz]);
    }
    F.tube(pts, r, col, fam, { seg: 7 });
  },
  /* Ogham-stave arris ticks (1 to 5 cross-strokes, 0% English, 0% Dalab Solar-Eye) */
  ogham: function (F, x, y0, z, count, w, col, fam) {
    for (let k = 0; k < count; k++) {
      F.box(x, y0 + k * 0.036, z, w, 0.012, 0.014, 0, col, fam);
    }
  }
};

/* 1. vrv_stepmoot_equal_voice_bench — paired 2.0x Giant low seat + stepped 1.0x human seat at equal eye-height */
FURN({
  key: 'vrv_stepmoot_equal_voice_bench', name: 'Stepmoot dual-scale equal-voice bench', culture: 'vrivolci', tier: 'court',
  type: 'bench', setting: 'both', rooms: ['hall', 'court', 'audience', 'committee', 'living', 'cottage'], anchor: 'floor',
  clearance: { front: 1.2 }, materials: ['stone', 'timber', 'metal', 'bronze', 'cloth'], w: 2.8, d: 1.05, h: 1.92, variants: 1,
  build: function (F) {
    /* Left bay (x = -0.68): 2.0x Giant seat at y = 0.80 m with dual upper/lower forearm rests */
    for (const sx of [-1.24, -0.12]) {
      F.box(sx, 0, -0.06, 0.22, 0.74, 0.82, 0, F.col('basalt'), 'stone');
      F.box(sx, 0.82, -0.04, 0.16, 0.26, 0.78, 0, F.col('corkDark'), 'wood');
      F.box(sx, 1.08, -0.02, 0.18, 0.05, 0.82, 0, F.col('corkOak'), 'wood');
      F.box(sx, 1.34, -0.16, 0.16, 0.05, 0.54, 0, F.col('corkOak'), 'wood');
    }
    F.box(-0.68, 0.74, -0.06, 1.34, 0.08, 0.84, 0, F.col('corkOak'), 'wood');
    F.pillow(-0.68, 0.85, -0.04, 1.06, 0.08, 0.72, 0, F.col('madder'), 'cloth');

    /* Right bay (x = +0.74): 3-step basalt mounting stair + raised 1.0x freedman seat at y = 1.26 m (equal eye-height!) */
    F.box(0.74, 0, 0.04, 1.26, 0.28, 0.92, 0, F.col('basaltDark'), 'stone');
    F.box(0.74, 0.28, -0.08, 1.22, 0.28, 0.68, 0, F.col('basalt'), 'stone');
    F.box(0.74, 0.56, -0.18, 1.18, 0.28, 0.48, 0, F.col('basaltPale'), 'stone');
    for (const sx of [0.26, 1.22]) {
      F.lathe(sx, 0.84, -0.22, [[0.08, 0], [0.06, 0.18], [0.075, 0.36], [0.08, 0.42]], 0, F.col('corkDark'), 'wood', { nu: 12 });
      F.box(sx, 1.32, -0.22, 0.10, 0.24, 0.46, 0, F.col('corkDark'), 'wood');
    }
    F.box(0.74, 1.24, -0.22, 1.08, 0.07, 0.50, 0, F.col('corkOak'), 'wood');
    F.pillow(0.74, 1.34, -0.22, 0.86, 0.06, 0.44, 0, F.col('weld'), 'cloth');

    /* Shared constitutional back-frame & crest beam uniting Giant and Freedman at one level */
    for (const sx of [-1.26, -0.02, 1.26]) F.box(sx, 0, -0.44, 0.14, 1.84, 0.14, 0, F.col('corkDark'), 'wood');
    F.box(0, 1.78, -0.44, 2.74, 0.14, 0.16, 0, F.col('corkOak'), 'wood');
    F.box(0, 1.12, -0.44, 2.56, 0.58, 0.06, 0, F.col('corkPale'), 'wood');
    /* Sundered iron shackle crest in the centre flanked by adopted sunwise (+1) bronze spirals */
    VRIVOLCI_FX.struckHalf(F, -0.08, 1.44, -0.395, 0.11, 0.016, -1, F.col('ironFetter'), 'metal');
    VRIVOLCI_FX.struckHalf(F, 0.08, 1.44, -0.395, 0.11, 0.016, 1, F.col('ironFetter'), 'metal');
    VRIVOLCI_FX.spiral(F, -0.68, 1.44, -0.398, 0.16, 2.0, 0.012, F.col('bronze'), 'bronze', 'z');
    VRIVOLCI_FX.spiral(F, 0.74, 1.50, -0.398, 0.14, 2.0, 0.012, F.col('bronze'), 'bronze', 'z');
  }
});

/* 2. vrv_rilleforge_shackle_trophy_rack — wall-hung sundered fetter & Ogham oath trophy plaque */
FURN({
  key: 'vrv_rilleforge_shackle_trophy_rack', name: 'Rilleforge struck-shackle trophy rack', culture: 'vrivolci', tier: 'common',
  type: 'art', setting: 'indoor', rooms: ['hall', 'living', 'barracks', 'armoury', 'smithy', 'cottage'], anchor: 'wall',
  clearance: { front: 0.4 }, materials: ['timber', 'metal', 'bronze'], w: 1.7, d: 0.22, h: 1.12, variants: 1,
  build: function (F) {
    F.box(0, 0.06, -0.08, 1.66, 0.98, 0.05, 0, F.col('corkDark'), 'wood');
    F.box(0, 0.14, -0.05, 1.52, 0.82, 0.03, 0, F.col('corkOak'), 'wood');
    for (const sx of [-0.74, 0.74]) VRIVOLCI_FX.ogham(F, sx, 0.26, -0.025, 5, 0.08, F.col('bronze'), 'bronze');
    /* Three sundered Dalabite slave-collars and leg-irons hung open on forged pegs */
    for (const [cx, cy, rad] of [[-0.44, 0.56, 0.14], [0, 0.60, 0.17], [0.44, 0.56, 0.14]]) {
      F.rod(cx, cy + rad + 0.02, -0.04, cx, cy + rad + 0.02, 0.07, 0.016, F.col('ironBright'), 'metal');
      VRIVOLCI_FX.struckHalf(F, cx - 0.045, cy, 0.04, rad, 0.018, -1, F.col('ironFetter'), 'metal');
      VRIVOLCI_FX.struckHalf(F, cx + 0.045, cy, 0.04, rad, 0.018, 1, F.col('ironFetter'), 'metal');
      for (let k = 0; k < 3; k++) {
        F.box(cx - 0.05, cy - rad - 0.05 - k * 0.06, 0.03, 0.032, 0.055, 0.014, k % 2 ? 1.2 : 0, F.col('ironFetter'), 'metal');
      }
    }
    VRIVOLCI_FX.spiral(F, -0.44, 0.26, -0.02, 0.08, 1.6, 0.008, F.col('bronze'), 'bronze', 'z');
    VRIVOLCI_FX.spiral(F, 0.44, 0.26, -0.02, 0.08, 1.6, 0.008, F.col('bronze'), 'bronze', 'z');
  }
});

/* 3. vrv_giant_basalt_slab_bed — 2.0x Free-Giant basalt & cork-oak box bed */
FURN({
  key: 'vrv_giant_basalt_slab_bed', name: 'Free-Giant basalt & cork-oak bed', culture: 'vrivolci', tier: 'common',
  type: 'bed', setting: 'indoor', rooms: ['bedroom', 'living', 'cottage', 'dormitory', 'barracks'], anchor: 'wall',
  clearance: { front: 1.0, left: 0.7 }, materials: ['stone', 'timber', 'cloth', 'hide', 'bronze'], w: 2.0, d: 3.6, h: 1.46, variants: 1,
  build: function (F) {
    for (const sx of [-0.88, 0.88]) {
      for (const sz of [-1.64, 1.64]) F.box(sx, 0, sz, 0.24, 0.56, 0.28, 0, F.col('basalt'), 'stone');
      F.box(sx, 0.16, 0, 0.12, 0.36, 3.32, 0, F.col('corkOak'), 'wood');
    }
    F.box(0, 0, -1.72, 1.96, 1.42, 0.12, 0, F.col('corkDark'), 'wood');
    F.box(0, 0.14, 1.70, 1.92, 0.58, 0.10, 0, F.col('corkDark'), 'wood');
    VRIVOLCI_FX.spiral(F, -0.46, 1.06, -1.65, 0.22, 2.0, 0.014, F.col('bronze'), 'bronze', 'z');
    VRIVOLCI_FX.spiral(F, 0.46, 1.06, -1.65, 0.22, 2.0, 0.014, F.col('bronze'), 'bronze', 'z');
    VRIVOLCI_FX.struckHalf(F, -0.05, 1.06, -1.65, 0.11, 0.014, -1, F.col('ironFetter'), 'metal');
    VRIVOLCI_FX.struckHalf(F, 0.05, 1.06, -1.65, 0.11, 0.014, 1, F.col('ironFetter'), 'metal');
    F.box(0, 0.20, 0, 1.68, 0.28, 3.30, 0, F.col('fleece'), 'fur');
    F.box(0, 0.48, 0.32, 1.72, 0.07, 2.56, 0, F.col('madder'), 'cloth');
    for (let i = 0; i < 5; i++) F.box(0, 0.552, -0.64 + i * 0.48, 1.73, 0.008, 0.11, 0, F.col(i % 2 ? 'weld' : 'lotusSilk'), 'cloth');
    F.bolster(-0.42, 0.62, -1.36, 0.74, 0.16, 0, F.col('lotusSilk'), 'cloth');
    F.bolster(0.42, 0.62, -1.36, 0.74, 0.16, 0, F.col('weld'), 'cloth');
  }
});

/* 4. vrv_four_arm_weapon_stand — floor-standing 4-arm Giant billhook, maul & anti-walker grapnel rack */
FURN({
  key: 'vrv_four_arm_weapon_stand', name: 'Four-arm Giant billhook & grapnel stand', culture: 'vrivolci', tier: 'common',
  type: 'rack', setting: 'indoor', rooms: ['barracks', 'armoury', 'guard', 'hall', 'smithy', 'workshop'], anchor: 'wall', hung: false,
  clearance: { front: 0.8 }, materials: ['stone', 'timber', 'metal', 'rope'], w: 1.75, d: 0.62, h: 2.32, variants: 1,
  build: function (F) {
    F.box(0, 0, -0.02, 1.72, 0.14, 0.56, 0, F.col('basalt'), 'stone');
    for (const sx of [-0.74, 0.74]) {
      F.box(sx, 0.14, -0.18, 0.12, 1.96, 0.14, 0, F.col('corkDark'), 'wood');
      F.beam(sx, 0.14, 0.20, sx, 1.08, -0.16, 0.09, 0.09, F.col('corkOak'), 'wood');
    }
    for (const y of [0.84, 1.66]) F.box(0, y, -0.14, 1.62, 0.09, 0.12, 0, F.col('corkOak'), 'wood');
    /* Four long Giant polearms & mauls: twin 4-arm hooked billhooks, fetter-chisel maul, boulder-sling staff */
    for (const x of [-0.48, -0.16]) {
      F.rod(x, 0.14, 0.02, x, 2.02, -0.06, 0.024, F.col('corkPale'), 'wood');
      F.tube([[x, 1.98, -0.06], [x, 2.22, -0.04], [x, 2.28, 0.10], [x, 2.20, 0.18]], 0.018, F.col('ironBright'), 'metal', { seg: 6 });
    }
    F.rod(0.18, 0.14, 0.04, 0.18, 1.54, -0.04, 0.026, F.col('corkOak'), 'wood');
    F.box(0.18, 1.46, -0.04, 0.12, 0.14, 0.28, 0, F.col('ironFetter'), 'metal');
    /* Coiled anti-walker iron grapnel resting on right plinth */
    F.cyl(0.52, 0.14, 0.06, 0.16, 0.12, 0, F.col('ironFetter'), 'metal');
    F.rod(0.52, 0.26, 0.06, 0.52, 0.78, 0.02, 0.022, F.col('ironBright'), 'metal');
    for (let k = 0; k < 4; k++) {
      const a = k * F.TAU / 4 + 0.4;
      F.tube([[0.52, 0.68, 0.02], [0.52 + Math.cos(a) * 0.13, 0.60, 0.02 + Math.sin(a) * 0.13], [0.52 + Math.cos(a) * 0.15, 0.72, 0.02 + Math.sin(a) * 0.15]], 0.014, F.col('ironBright'), 'metal', { seg: 6 });
    }
  }
});

/* 5. vrv_lava_tube_mushroom_shelf — FOOD role ('larder') floor-standing 3-tier rille mushroom & salt-crock rack */
FURN({
  key: 'vrv_lava_tube_mushroom_shelf', name: 'Lava-tube mushroom & salt-crock larder', culture: 'vrivolci', tier: 'poor',
  type: 'storage', role: 'larder', setting: 'indoor', rooms: ['kitchen', 'store', 'living', 'cottage', 'tavern'], anchor: 'wall', hung: false,
  clearance: { front: 0.6 }, materials: ['timber', 'stone', 'wicker', 'terracotta', 'food'], w: 1.6, d: 0.56, h: 1.92, variants: 1,
  build: function (F) {
    for (const sx of [-0.72, 0.72]) {
      for (const sz of [-0.20, 0.20]) F.box(sx, 0, sz, 0.10, 1.90, 0.10, 0, F.col('corkDark'), 'wood');
    }
    F.box(0, 0.16, -0.24, 1.52, 1.68, 0.03, 0, F.col('corkOak'), 'wood');
    for (const y of [0.22, 0.82, 1.42]) F.box(0, y, -0.01, 1.54, 0.05, 0.48, 0, F.col('basaltPale'), 'stone');
    /* Bottom tier: rock-salt & pickled boar crocks */
    for (const x of [-0.46, 0.02, 0.48]) {
      F.lathe(x, 0.27, 0, [[0.11, 0], [0.15, 0.16], [0.12, 0.34], [0.14, 0.38]], 0, F.col('corkPale'), 'terracotta', { nu: 14 });
      F.cyl(x, 0.64, 0, 0.11, 0.03, 0, F.col('saltRock'), 'food');
    }
    /* Middle & top tiers: woven wicker trays heaped with dark-rille alecap & pale cave mushrooms + boar hams */
    for (const [x, y] of [[-0.38, 0.87], [0.38, 0.87], [-0.36, 1.47], [0.36, 1.47]]) {
      F.frustum(x, y, 0.01, 0.22, 0.26, 0.11, 0, F.col('wicker'), 'wicker', 10);
      for (let m = 0; m < 4; m++) {
        const ma = m * 1.57 + 0.3;
        F.dome(x + Math.cos(ma) * 0.09, y + 0.11, Math.sin(ma) * 0.08, 0.08, 0.06, 0, F.col(m % 2 ? 'aleCap' : 'lotusSilk'), 'food');
      }
    }
  }
});

/* 6. vrv_nitre_crystal_drying_table — Tallwalls West-Crater saltpeter draining & crystallization bench */
FURN({
  key: 'vrv_nitre_crystal_drying_table', name: 'Tallwalls nitre crystal drying table', culture: 'vrivolci', tier: 'common',
  type: 'workstation', job: 'salt', setting: 'both', rooms: ['workshop', 'store', 'yard', 'smithy'], anchor: 'floor',
  clearance: { front: 0.9 }, materials: ['timber', 'bronze', 'stone', 'terracotta'], w: 2.1, d: 0.98, h: 1.06, variants: 1,
  build: function (F) {
    for (const sx of [-0.88, 0.88]) {
      for (const sz of [-0.38, 0.38]) F.box(sx, 0, sz, 0.12, 0.84, 0.12, 0, F.col('corkDark'), 'wood');
      F.box(sx, 0.24, 0, 0.10, 0.08, 0.78, 0, F.col('corkOak'), 'wood');
    }
    F.box(0, 0.82, 0, 2.06, 0.08, 0.94, 0, F.col('corkOak'), 'wood');
    /* Copper-lined evaporation pan + glistening white prismatic saltpeter mounds + brine catch-jar */
    F.box(-0.06, 0.90, 0, 1.78, 0.06, 0.78, 0, F.col('bronze'), 'bronze');
    for (const [nx, nz, nr, nh] of [[-0.52, -0.06, 0.22, 0.14], [0.02, 0.05, 0.26, 0.16], [0.48, -0.04, 0.20, 0.13]]) {
      F.cone(nx, 0.94, nz, nr, nh, 0.3, F.col('nitreWhite'), 'stone');
      F.cone(nx + 0.08, 0.94, nz + 0.06, nr * 0.65, nh * 0.8, 0.9, F.col('nitreBrine'), 'stone');
    }
    F.rod(0.84, 0.88, 0, 1.02, 0.80, 0, 0.03, F.col('bronze'), 'bronze');
    F.lathe(0.98, 0, 0, [[0.12, 0], [0.18, 0.22], [0.13, 0.44], [0.15, 0.48]], 0, F.col('corkPale'), 'terracotta', { nu: 14 });
  }
});

/* 7. vrv_adopted_spiral_tapestry — top-hung Cloudstep lotus-silk & madder oath tapestry (FURN_HEM >= 1.1 m safe!) */
FURN({
  key: 'vrv_adopted_spiral_tapestry', name: 'Adopted-spiral & broken-chain lotus-silk tapestry', culture: 'vrivolci', tier: 'court',
  type: 'banner', role: 'tapestry', hung: 'top', setting: 'indoor', rooms: ['hall', 'court', 'audience', 'living', 'bedroom', 'shrine'],
  anchor: 'wall', clearance: { front: 0.3 }, materials: ['cloth', 'timber', 'bronze', 'metal'], w: 1.65, d: 0.10, h: 1.55, variants: 1,
  build: function (F) {
    F.rod(-0.80, 1.50, 0, 0.80, 1.50, 0, 0.028, F.col('corkDark'), 'wood');
    for (const sx of [-0.80, 0.80]) VRIVOLCI_FX.spiral(F, sx, 1.50, 0.02, 0.045, 1.5, 0.008, F.col('bronze'), 'bronze', 'z');
    F.box(0, 0.14, -0.015, 1.50, 1.34, 0.014, 0, F.col('madder'), 'cloth');
    const cMadder = F.css(F.col('madder')), cDeep = F.css(F.col('madderDeep')), cWeld = F.css(F.col('weld')), cSilk = F.css(F.col('lotusSilk'));
    F.decal(0, 0.16, 0.002, 1.44, 1.30, 0, 'vrivolci-oath-tapestry', function (g, W, H) {
      g.fillStyle = cMadder; g.fillRect(0, 0, W, H);
      g.strokeStyle = cWeld; g.lineWidth = Math.max(3, W * 0.022);
      g.strokeRect(W * 0.05, H * 0.05, W * 0.90, H * 0.90);
      /* Upper parted shackle arcs (ZERO Solar-Eye, 0% English) */
      g.strokeStyle = cSilk; g.lineWidth = Math.max(4, W * 0.032);
      g.beginPath(); g.arc(W * 0.39, H * 0.34, W * 0.11, Math.PI * 0.3, Math.PI * 1.7); g.stroke();
      g.beginPath(); g.arc(W * 0.61, H * 0.34, W * 0.11, -Math.PI * 0.7, Math.PI * 0.7); g.stroke();
      /* Lower triad of sunwise (+1 clockwise) weld-gold spirals */
      g.strokeStyle = cWeld; g.lineWidth = Math.max(2, W * 0.016);
      for (const cxF of [0.26, 0.50, 0.74]) {
        g.beginPath();
        for (let i = 0; i <= 36; i++) {
          const t = i / 36, an = t * 2.0 * Math.PI * 2, rr = W * 0.095 * (0.12 + 0.88 * t);
          const px = W * cxF + Math.cos(an) * rr, py = H * 0.70 + Math.sin(an) * rr;
          if (i === 0) g.moveTo(px, py); else g.lineTo(px, py);
        }
        g.stroke();
      }
      g.fillStyle = cDeep;
      for (let k = 0; k < 7; k++) g.fillRect(W * (0.12 + k * 0.12), H * 0.10, W * 0.04, H * 0.015);
    }, 'cloth');
    for (let i = 0; i < 13; i++) F.box(-0.66 + i * 0.11, 0.02, -0.015, 0.032, 0.12, 0.010, 0, F.col(i % 2 ? 'weld' : 'lotusSilk'), 'cloth');
  }
});

/* 8. vrv_cork_oak_cask_cradle — FOOD role ('barrel') twin tin-hooped Greenstep provision & braggot casks */
FURN({
  key: 'vrv_cork_oak_cask_cradle', name: 'Cork-oak twin provision cask cradle', culture: 'vrivolci', tier: 'common',
  type: 'storage', role: 'barrel', setting: 'both', rooms: ['store', 'kitchen', 'tavern', 'living', 'cottage', 'hall'], anchor: 'floor',
  clearance: { front: 0.7 }, materials: ['timber', 'metal', 'bronze', 'food'], w: 1.52, d: 0.90, h: 1.14, variants: 1,
  build: function (F) {
    for (const sz of [-0.30, 0.30]) F.box(0, 0, sz, 1.44, 0.24, 0.14, 0, F.col('corkDark'), 'wood');
    for (const sx of [-0.62, 0, 0.62]) F.box(sx, 0, 0, 0.12, 0.20, 0.74, 0, F.col('corkDark'), 'wood');
    for (const cx of [-0.36, 0.36]) {
      /* Horizontal bilged coopered cask built via stepped rings along Z */
      const pts = [];
      for (let i = 0; i <= 10; i++) pts.push([cx, 0.62, -0.38 + i * 0.076]);
      F.tube(pts, function (t) { return 0.28 + 0.06 * Math.sin(t * Math.PI); }, F.col('corkOak'), 'wood', { seg: 16 });
      for (const sz of [-0.38, 0.38]) F.cyl(cx, 0.62 - 0.27, sz, 0.27, 0.04, 0, F.col('corkDark'), 'wood');
      for (const hz of [-0.24, 0, 0.24]) {
        const hr = 0.29 + 0.055 * Math.cos(hz * 2.4);
        F.tube([[cx, 0.62, hz - 0.02], [cx, 0.62, hz + 0.02]], hr, F.col('tinHoop'), 'metal', { seg: 16 });
      }
      F.rod(cx, 0.56, 0.38, cx, 0.54, 0.45, 0.022, F.col('bronze'), 'bronze');
      F.frustum(cx, 0, 0.42, 0.09, 0.12, 0.14, 0, F.col('corkPale'), 'wood', 12);
      F.cyl(cx, 0.12, 0.42, 0.10, 0.015, 0, F.col('mistTea'), 'food');
    }
  }
});

/* 9. vrv_ironbound_freedman_chest — ITEM role ('chest') cork-oak charter chest bound in reforged shackle iron */
FURN({
  key: 'vrv_ironbound_freedman_chest', name: 'Iron-bound freedman charter chest', culture: 'vrivolci', tier: 'common',
  type: 'storage', role: 'chest', setting: 'indoor', rooms: ['bedroom', 'living', 'cottage', 'dormitory', 'store', 'hall'], anchor: 'wall',
  clearance: { front: 0.8 }, materials: ['timber', 'metal', 'bronze'], w: 1.46, d: 0.72, h: 0.84, variants: 1,
  build: function (F) {
    for (const sx of [-0.58, 0.58]) F.box(sx, 0, 0, 0.16, 0.10, 0.68, 0, F.col('corkDark'), 'wood');
    F.box(0, 0.10, 0, 1.40, 0.60, 0.68, 0, F.col('corkOak'), 'wood');
    F.box(0, 0.70, 0, 1.46, 0.12, 0.72, 0, F.col('corkDark'), 'wood');
    for (const x of [-0.52, 0, 0.52]) {
      F.box(x, 0.10, 0.345, 0.055, 0.72, 0.014, 0, F.col('ironFetter'), 'metal');
      F.box(x, 0.82, 0, 0.055, 0.014, 0.72, 0, F.col('ironFetter'), 'metal');
    }
    VRIVOLCI_FX.struckHalf(F, -0.04, 0.52, 0.362, 0.065, 0.012, -1, F.col('ironBright'), 'metal');
    VRIVOLCI_FX.struckHalf(F, 0.04, 0.52, 0.362, 0.065, 0.012, 1, F.col('ironBright'), 'metal');
    VRIVOLCI_FX.spiral(F, -0.28, 0.42, 0.352, 0.13, 1.8, 0.010, F.col('bronze'), 'bronze', 'z');
    VRIVOLCI_FX.spiral(F, 0.28, 0.42, 0.352, 0.13, 1.8, 0.010, F.col('bronze'), 'bronze', 'z');
  }
});

/* 10. vrv_basalt_hearth_cauldron — polygonal basalt hearth & chain-suspended Giant bronze cauldron */
FURN({
  key: 'vrv_basalt_hearth_cauldron', name: 'Polygonal basalt hearth & chain cauldron', culture: 'vrivolci', tier: 'common',
  type: 'stove', role: 'hearth', setting: 'indoor', rooms: ['kitchen', 'living', 'cottage', 'hall', 'tavern'], anchor: 'floor',
  clearance: { front: 1.0, back: 0.9, left: 0.9, right: 0.9 }, materials: ['stone', 'metal', 'bronze', 'timber', 'emissive', 'food'],
  w: 1.84, d: 1.84, h: 1.96, variants: 1,
  build: function (F) {
    F.frustum(0, 0, 0, 0.90, 0.86, 0.20, 0, F.col('basalt'), 'stone', 8);
    F.frustum(0, 0.20, 0, 0.72, 0.72, 0.03, 0, F.col('basaltDark'), 'stone', 8);
    for (let i = 0; i < 4; i++) {
      const a = i * 1.57 + 0.35;
      F.rod(Math.cos(a) * 0.44, 0.23, Math.sin(a) * 0.44, -Math.cos(a) * 0.10, 0.34, -Math.sin(a) * 0.10, 0.055, F.col('corkDark'), 'wood');
    }
    F.cyl(0, 0.23, 0, 0.34, 0.03, 0, F.col('ember'), 'glow');
    F.cone(0, 0.26, 0, 0.24, 0.36, 0, F.col('flame'), 'glow');
    for (let i = 0; i < 3; i++) {
      const a = i * F.TAU / 3 + 0.2;
      F.rod(Math.cos(a) * 0.78, 0.18, Math.sin(a) * 0.78, Math.cos(a) * 0.05, 1.92, Math.sin(a) * 0.05, 0.036, F.col('ironFetter'), 'metal');
    }
    for (let k = 0; k < 6; k++) F.box(0, 1.18 + k * 0.12, 0, 0.045, 0.08, 0.016, k % 2 ? 1.57 : 0, F.col('ironBright'), 'metal');
    F.lathe(0, 0.56, 0, [[0.18, 0], [0.44, 0.14], [0.52, 0.38], [0.48, 0.58], [0.53, 0.64]], 0, F.col('bronze'), 'bronze', { nu: 22 });
    F.cyl(0, 1.14, 0, 0.47, 0.016, 0, F.col('boarRoast'), 'food');
  }
});

/* 11. vrv_giant_feast_trestle_table — communal Greenstep feast board set with roast boar & mist-tea tankards */
FURN({
  key: 'vrv_giant_feast_trestle_table', name: 'Greenstep communal feast trestle table', culture: 'vrivolci', tier: 'court',
  type: 'table', setting: 'indoor', rooms: ['hall', 'tavern', 'living', 'kitchen', 'court'], anchor: 'floor',
  clearance: { front: 1.0, back: 1.0 }, materials: ['timber', 'metal', 'bronze', 'food'], w: 3.4, d: 1.24, h: 0.98, variants: 1,
  build: function (F) {
    F.box(0, 0.66, 0, 3.4, 0.10, 1.24, 0, F.col('corkOak'), 'wood');
    for (const sx of [-1.26, 0, 1.26]) {
      F.beam(sx, 0, -0.46, sx, 0.66, -0.22, 0.14, 0.14, F.col('corkDark'), 'wood');
      F.beam(sx, 0, 0.46, sx, 0.66, 0.22, 0.14, 0.14, F.col('corkDark'), 'wood');
      F.box(sx, 0.24, 0, 0.14, 0.10, 0.86, 0, F.col('corkDark'), 'wood');
    }
    F.rod(-1.38, 0.28, 0, 1.38, 0.28, 0, 0.04, F.col('corkDark'), 'wood');
    F.box(-0.15, 0.76, 0, 1.04, 0.03, 0.56, 0, F.col('corkPale'), 'wood');
    F.ell(-0.15, 0.86, 0, 0.38, 0.11, 0.22, 0.12, F.col('boarRoast'), 'food');
    for (const [tx, tz] of [[-1.12, 0.30], [-0.88, -0.32], [0.76, 0.28], [1.14, -0.26]]) {
      F.lathe(tx, 0.76, tz, [[0.065, 0], [0.058, 0.18], [0.062, 0.20]], 0, F.col('corkOak'), 'wood', { nu: 12 });
      F.cyl(tx, 0.82, tz, 0.063, 0.018, 0, F.col('tinHoop'), 'metal');
      F.blob(tx + 0.22, 0.81, tz * 0.6, 0.11, 0.08, 0, F.col('breadLoaf'), 'food');
    }
  }
});

/* 12. vrv_rille_glow_fungus_cresset — wrought-iron tripod cresset of bioluminescent Clodosriba cave-mushrooms */
FURN({
  key: 'vrv_rille_glow_fungus_cresset', name: 'Rille Clodosriba glow-fungus cresset', culture: 'vrivolci', tier: 'poor',
  type: 'lamp', setting: 'both', rooms: ['living', 'cottage', 'hall', 'bedroom', 'dormitory', 'barracks', 'workshop', 'smithy'],
  anchor: 'floor', clearance: { front: 0.4 }, materials: ['metal', 'stone', 'emissive'], w: 0.68, d: 0.68, h: 1.82, variants: 1,
  build: function (F) {
    for (let i = 0; i < 3; i++) {
      const a = i * F.TAU / 3 + 0.4;
      F.rod(Math.cos(a) * 0.30, 0, Math.sin(a) * 0.30, 0, 0.36, 0, 0.020, F.col('ironFetter'), 'metal');
    }
    F.rod(0, 0.34, 0, 0, 1.48, 0, 0.022, F.col('ironFetter'), 'metal');
    VRIVOLCI_FX.struckHalf(F, -0.035, 1.04, 0, 0.07, 0.012, -1, F.col('ironBright'), 'metal');
    VRIVOLCI_FX.struckHalf(F, 0.035, 1.04, 0, 0.07, 0.012, 1, F.col('ironBright'), 'metal');
    F.frustum(0, 1.46, 0, 0.12, 0.24, 0.12, 0, F.col('basalt'), 'stone', 10);
    for (const [mx, mz, mr, mh] of [[0, 0, 0.11, 0.22], [-0.09, 0.06, 0.07, 0.15], [0.08, -0.07, 0.075, 0.16]]) {
      F.rod(mx * 0.6, 1.56, mz * 0.6, mx, 1.56 + mh * 0.7, mz, 0.016, F.col('glowStem'), 'stone');
      F.dome(mx, 1.56 + mh * 0.68, mz, mr, mh * 0.36, 0, F.col('glowCap'), 'glow');
    }
  }
});

/* 13. vrv_walker_plate_anvil_bench — Rilleforge chain-breaker anvil & walker-armor cold-chisel workbench */
FURN({
  key: 'vrv_walker_plate_anvil_bench', name: 'Rilleforge walker-plate anvil bench', culture: 'vrivolci', tier: 'common',
  type: 'workstation', role: 'anvil', job: 'smithing', setting: 'both', rooms: ['smithy', 'workshop', 'armoury', 'yard'], anchor: 'floor',
  clearance: { front: 0.9 }, materials: ['stone', 'timber', 'metal', 'bronze'], w: 1.88, d: 0.88, h: 1.04, variants: 1,
  build: function (F) {
    /* Left basalt-bedded chain-breaker anvil; right heavy cork-oak bench holding salvaged walker armour plate */
    F.frustum(-0.52, 0, 0, 0.34, 0.30, 0.62, 0, F.col('basalt'), 'stone', 8);
    F.box(-0.52, 0.62, 0, 0.66, 0.24, 0.28, 0, F.col('ironFetter'), 'metal');
    F.cone(-0.92, 0.74, 0, 0.10, 0.22, 0, F.col('ironBright'), 'metal');
    for (const sx of [0.02, 0.82]) {
      for (const sz of [-0.34, 0.34]) F.box(sx, 0, sz, 0.12, 0.82, 0.12, 0, F.col('corkDark'), 'wood');
    }
    F.box(0.42, 0.82, 0, 0.98, 0.10, 0.82, 0, F.col('corkOak'), 'wood');
    F.box(0.40, 0.92, -0.04, 0.52, 0.05, 0.42, 0.18, F.col('tinHoop'), 'metal');
    F.rod(0.68, 0.94, 0.18, 0.82, 1.02, -0.12, 0.022, F.col('corkDark'), 'wood');
    F.box(0.82, 0.96, -0.14, 0.08, 0.08, 0.16, -0.4, F.col('ironFetter'), 'metal');
  }
});

/* 14. vrv_lotus_silk_dye_loom — Cloudstep upright warp-weighted lotus-silk & madder-weld loom */
FURN({
  key: 'vrv_lotus_silk_dye_loom', name: 'Cloudstep lotus-silk & madder warp-weighted loom', culture: 'vrivolci', tier: 'common',
  type: 'loom', job: 'weaving', setting: 'indoor', rooms: ['workshop', 'living', 'cottage', 'shop'], anchor: 'wall',
  clearance: { front: 1.2 }, materials: ['timber', 'cloth', 'stone', 'bronze'], w: 2.06, d: 0.86, h: 2.52, variants: 1,
  build: function (F) {
    const zAt = function (y) { return 0.34 - 0.29 * y; };
    for (const sx of [-0.92, 0.92]) {
      F.rod(sx, 0, zAt(0), sx, 2.48, zAt(2.48), 0.048, F.col('corkDark'), 'wood');
      VRIVOLCI_FX.spiral(F, sx, 2.44, zAt(2.44) + 0.05, 0.06, 1.6, 0.008, F.col('bronze'), 'bronze', 'z');
    }
    F.rod(-1.0, 2.40, zAt(2.40), 1.0, 2.40, zAt(2.40), 0.052, F.col('corkOak'), 'wood');
    F.beam(0, 2.36, zAt(2.36), 0, 1.18, zAt(1.18), 1.66, 0.014, F.col('madder'), 'cloth');
    for (let i = 0; i < 5; i++) {
      const y = 2.22 - i * 0.22;
      F.beam(0, y, zAt(y) + 0.010, 0, y - 0.07, zAt(y - 0.07) + 0.010, 1.66, 0.008, F.col(i % 2 ? 'weld' : 'lotusSilk'), 'cloth');
    }
    F.rod(-0.94, 1.12, zAt(1.12) + 0.05, 0.94, 1.12, zAt(1.12) + 0.05, 0.026, F.col('corkPale'), 'wood');
    for (let i = 0; i < 13; i++) {
      const x = -0.72 + i * 0.12;
      F.rod(x, 1.18, zAt(1.18), x, 0.38, zAt(1.18) + 0.02, 0.005, F.col('lotusSilk'), 'cloth');
      F.frustum(x, 0.26, zAt(1.18) + 0.02, 0.042, 0.028, 0.12, 0, F.col('basalt'), 'stone', 6);
    }
  }
});
