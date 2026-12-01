/* ======================================================================
   Jimjam furniture: the kiln city by the lake north of the Cut (settlements/jimjam/DESIGN.md; LORE.md 6.14;
   kits/yeti/PLAN.md section 11, 2026-10-26). The city is brick, marble and gold: red flood-silt brick and yellow marl
   brick, white marble a rich man's trim, gold on the domes, turquoise on the awnings, the jharokha's carved timber. Its
   rooms are South Asian (the charpoy, the mora, the takht with its bolsters, the almirah, the jhula, the brass lamp of
   many wicks) with the city's own things: the palm-leaf almanacs, the day-keepers' count wheels, the household's fire
   niche (every hearth is relit from the temple at the New Fire), the Tudor chimney breast of banded brick, and the
   emblem of three interlocking wheels in gold on red. Tiers as the city's (DESIGN.md "Wealth tiers"): poor in ochre
   plaster and terracotta, no gold and little marble; common (middle) in brick, teak and marble trim; court (rich) in
   gold, marble and inlay, the sunray in red and yellow. The palette is the city's own (JPAL in its 60-jj-mat.js).
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('jimjam', { name: 'Jimjam', pack: null, influences: 'Indo-Saracenic and Tudor brick; Dravidian and Maya by way of the calendar',
  materials: 'red and yellow brick, white marble, gold, teak and rosewood, terracotta, ochre plaster, brass, cotton and silk, cane, jute rope, palm leaf',
  palette: {
    brickRed: 0xa8322a, brickDeep: 0x7e2220, brickDark: 0x3e2a26, brickYellow: 0xd9a33a, ochre: 0xe4b54a, ochreWash: 0xd8b070,
    marble: 0xf1ece2, marbleVein: 0xd8d0c4, gold: 0xd9a520, terracotta: 0xc4602f, terracottaDark: 0x9a4a28,
    canvasCream: 0xe8d7b1, canvasRed: 0xa83a30, turquoise: 0x3aa6a0, ink: 0x282321, slate: 0x2f3440,
    teak: 0x5a3a24, teakLight: 0x8a5a34, rosewood: 0x4a2418, cane: 0xc8a868, ropeJute: 0xb8a070, brass: 0xc89a3a,
    cotton: 0xf0e8d8, silkSaffron: 0xe0902a, silkIndigo: 0x2a3a6a, silkRose: 0xc04a5a, paperPalm: 0xd8c48a, pearl: 0xe8e4dc,
    flame: 0xffb04a, ember: 0xff641c, ghee: 0xf0d890, water: 0x378d94, rice: 0xf0ead8,
    emerald: 0x249664, alabaster: 0xf4eee0, electricWarm: 0xffeba8, bronzeArdent: 0xb87c2c, pulpWhite: 0xebe4d4, bambooGold: 0xc4a25a
  } });
/* END PALETTE */
/* the city's emblem, three interlocking wheels (the sun's, the Week's and the Thirteen's), painted on a canvas */
const JIMJAM_FX = {
  wheels: function (g, W, H, cx, cy, R, col, lw) {
    g.strokeStyle = col; g.lineWidth = lw;
    for (let k = 0; k < 3; k++) { const a = -Math.PI / 2 + k * Math.PI * 2 / 3, x = cx + Math.cos(a) * R * 0.55, y = cy + Math.sin(a) * R * 0.55;
      g.beginPath(); g.arc(x, y, R * 0.62, 0, Math.PI * 2); g.stroke();
      for (let s = 0; s < [8, 7, 13][k]; s++) { const b = s * Math.PI * 2 / [8, 7, 13][k]; g.beginPath(); g.moveTo(x, y); g.lineTo(x + Math.cos(b) * R * 0.62, y + Math.sin(b) * R * 0.62); g.stroke(); } }
  }
};

/* ---------------------------------------------------------------- poor: ochre plaster and terracotta */
FURN({
  key: 'jimjam_poor_charpoy', name: 'Charpoy', culture: 'jimjam', tier: 'poor', type: 'bed', setting: 'both',
  rooms: ['bedroom', 'living', 'yard', 'rooftop', 'cottage'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'rope', 'cloth'], w: 1.0, d: 2.0, h: 0.52, variants: 2, variantNames: ['made up', 'bare, stood out in the yard'],
  variantDims: [{ w: 1.0, d: 2.0, h: 0.52 }, { w: 1.0, d: 2.0, h: 0.47 }],
  build: function (F) {
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) { const x = sx * 0.45, z = sz * 0.95;
      F.cyl(x, 0, z, 0.04, 0.42, 0, F.col('teakLight'), 'wood'); F.ball(x, 0.2, z, 0.055, F.col('teakLight'), 'wood'); F.cyl(x, 0.42, z, 0.045, 0.05, 0, F.col('teak'), 'wood'); }
    for (const sx of [-1, 1]) F.box(sx * 0.45, 0.36, 0, 0.06, 0.06, 1.84, 0, F.col('teak'), 'wood');   /* the side rails */
    for (const sz of [-1, 1]) F.box(0, 0.36, sz * 0.95, 0.84, 0.06, 0.06, 0, F.col('teak'), 'wood');
    for (let i = 0; i < 11; i++) { const t = -0.85 + i * 0.17;                                            /* the jute, woven on the diagonal */
      F.rod(-0.42, 0.4, t - 0.1, 0.42, 0.4, t + 0.1, 0.007, F.col('ropeJute'), 'rope'); F.rod(-0.42, 0.405, t + 0.1, 0.42, 0.405, t - 0.1, 0.007, F.col('ropeJute'), 'rope'); }
    if ((F.variant | 0) === 1) { F.box(0, 0.41, -0.2, 0.7, 0.012, 1.2, 0, F.col('canvasCream'), 'cloth'); return; }   /* a dhurrie and nothing else */
    F.box(0.05, 0.42, 0.45, 0.8, 0.04, 0.6, 0.06, F.pick(['canvasRed', 'silkIndigo', 'canvasCream']), 'cloth');   /* a folded razai */
    F.bolster(0, 0.47, -0.75, 0.6, 0.06, 0, F.col('cotton'), 'cloth');
  }
});
FURN({
  key: 'jimjam_poor_mora', name: 'Cane mora', culture: 'jimjam', tier: 'poor', type: 'chair', setting: 'both',
  rooms: ['living', 'yard', 'kitchen', 'shop', 'rooftop', 'cottage'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['wicker', 'rope', 'hide'], w: 0.46, d: 0.46, h: 0.46, variants: 1,
  build: function (F) {
    F.frustum(0, 0, 0, 0.22, 0.13, 0.22, 0, F.col('cane'), 'wicker', 12);                                /* the waisted reed drum */
    F.frustum(0, 0.22, 0, 0.13, 0.21, 0.2, 0, F.col('cane'), 'wicker', 12);
    for (let i = 0; i < 6; i++) { const a = i * F.TAU / 6; F.rod(Math.cos(a) * 0.21, 0.02, Math.sin(a) * 0.21, Math.cos(-a - 0.9) * 0.21, 0.42, Math.sin(-a - 0.9) * 0.21, 0.006, F.col('ropeJute'), 'rope'); }   /* the crossed binding */
    F.cyl(0, 0.42, 0, 0.21, 0.04, 0, F.col('terracottaDark'), 'leather');                                  /* the goatskin seat */
  }
});
FURN({
  key: 'jimjam_poor_chulha', name: 'Clay chulha', culture: 'jimjam', tier: 'poor', type: 'stove', setting: 'both',
  rooms: ['kitchen', 'yard', 'cottage', 'rooftop'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['terracotta', 'emissive', 'metal', 'food', 'timber'], w: 0.8, d: 0.6, h: 0.62, variants: 1,
  build: function (F) {
    F.box(0, 0, 0, 0.8, 0.06, 0.6, 0, F.col('ochreWash'), 'terracotta');
    for (const sx of [-1, 1]) F.box(sx * 0.27, 0.06, -0.02, 0.18, 0.26, 0.48, 0, F.col('terracotta'), 'terracotta');   /* the two horseshoe cheeks */
    F.box(0, 0.06, -0.2, 0.36, 0.26, 0.1, 0, F.col('terracotta'), 'terracotta');
    F.box(0, 0.06, 0.08, 0.34, 0.06, 0.3, 0, F.col('ember'), 'glow'); F.cone(0, 0.08, 0.04, 0.1, 0.18, 0, F.col('flame'), 'glow');
    F.rod(-0.1, 0.07, 0.3, 0.05, 0.1, 0.1, 0.025, F.col('teakLight'), 'wood');                              /* a stick fed in */
    F.frustum(0, 0.32, -0.02, 0.15, 0.2, 0.18, 0, F.col('slate'), 'metal', 12);                            /* the pot */
    F.cyl(0, 0.5, -0.02, 0.19, 0.012, 0, F.col('rice'), 'food');
    F.cyl(0.32, 0.06, 0.18, 0.06, 0.03, 0, F.col('terracottaDark'), 'terracotta');                         /* a clay tawa stand */
  }
});
FURN({
  key: 'jimjam_poor_water_jars', name: 'Water jars on a stand', culture: 'jimjam', tier: 'poor', type: 'vessel', setting: 'both',
  rooms: ['kitchen', 'yard', 'living', 'cottage', 'shop'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['terracotta', 'timber', 'glass', 'cloth'], w: 1.0, d: 0.5, h: 0.95, variants: 1,
  build: function (F) {
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) F.box(sx * 0.44, 0, sz * 0.19, 0.06, 0.32, 0.06, 0, F.col('teak'), 'wood');
    F.box(0, 0.32, 0, 1.0, 0.04, 0.46, 0, F.col('teak'), 'wood');
    for (const x of [-0.25, 0.25]) {
      F.lathe(x, 0.36, 0, [[0.08, 0], [0.19, 0.12], [0.2, 0.26], [0.12, 0.42], [0.07, 0.48], [0.085, 0.52]], 0, F.col('terracotta'), 'terracotta', { nu: 16 });   /* a matka */
      F.cyl(x, 0.86, 0, 0.08, 0.012, 0, F.col('water'), 'glass'); }
    F.cyl(0.25, 0.88, 0, 0.1, 0.02, 0, F.col('terracottaDark'), 'terracotta');                             /* its clay lid */
    F.box(-0.25, 0.6, 0.0, 0.42, 0.18, 0.012, 0, F.col('canvasRed'), 'cloth');                            /* a wet cloth round the first */
  }
});
FURN({
  key: 'jimjam_poor_kist', name: 'Painted box', culture: 'jimjam', tier: 'poor', type: 'storage', setting: 'indoor',
  rooms: ['bedroom', 'living', 'store', 'cottage'], anchor: 'wall', clearance: { front: 0.5 },
  materials: ['timber', 'metal'], w: 0.9, d: 0.5, h: 0.55, variants: 1,
  build: function (F) {
    F.box(0, 0.05, 0, 0.9, 0.42, 0.5, 0, F.col('turquoise'), 'wood');                                      /* a pine box painted turquoise */
    F.box(0, 0.47, 0, 0.92, 0.07, 0.5, 0, F.col('teak'), 'wood');
    for (const sx of [-1, 1]) F.box(sx * 0.38, 0, 0, 0.1, 0.05, 0.46, 0, F.col('teak'), 'wood');
    F.box(0, 0.16, 0.252, 0.6, 0.2, 0.004, 0, F.col('ochre'), 'wood');                                     /* a painted band of flowers */
    for (let i = 0; i < 5; i++) F.ball(-0.24 + i * 0.12, 0.26, 0.256, 0.022, F.col(i % 2 ? 'canvasRed' : 'canvasCream'), 'wood');
    F.box(0, 0.38, 0.256, 0.08, 0.08, 0.012, 0, F.col('slate'), 'metal');
  }
});
FURN({
  key: 'jimjam_poor_diya_stand', name: 'Clay lamp on its stand', culture: 'jimjam', tier: 'poor', type: 'lamp', setting: 'both',
  rooms: ['living', 'bedroom', 'shrine', 'yard', 'shop', 'cottage'], anchor: 'floor', clearance: { front: 0.3 },
  materials: ['terracotta', 'emissive', 'food'], w: 0.36, d: 0.36, h: 0.78, variants: 1,
  build: function (F) {
    F.lathe(0, 0, 0, [[0.17, 0], [0.16, 0.05], [0.06, 0.1], [0.045, 0.55], [0.08, 0.62], [0.14, 0.66]], 0, F.col('terracotta'), 'terracotta', { nu: 14 });
    F.cyl(0, 0.66, 0, 0.14, 0.02, 0, F.col('terracottaDark'), 'terracotta');
    for (let i = 0; i < 3; i++) { const a = i * F.TAU / 3, x = Math.cos(a) * 0.08, z = Math.sin(a) * 0.08;
      F.ell(x, 0.7, z, 0.04, 0.02, 0.03, a, F.col('terracotta'), 'terracotta');                            /* the diyas */
      F.cyl(x, 0.705, z, 0.025, 0.012, 0, F.col('ghee'), 'food'); F.cone(x + Math.cos(a) * 0.02, 0.715, z + Math.sin(a) * 0.02, 0.012, 0.06, 0, F.col('flame'), 'glow'); }
  }
});
FURN({
  key: 'jimjam_poor_fire_niche', name: 'Fire niche of the house', culture: 'jimjam', tier: 'poor', type: 'shrine', setting: 'indoor',
  rooms: ['living', 'kitchen', 'shrine', 'cottage'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['plaster', 'terracotta', 'emissive', 'food', 'foliage'], w: 0.8, d: 0.3, h: 1.5, variants: 1,
  build: function (F) {
    F.box(0, 0, -0.1, 0.8, 1.5, 0.1, 0, F.col('ochreWash'), 'plaster');                                    /* the plastered surround */
    F.box(0, 0.7, -0.05, 0.46, 0.56, 0.01, 0, F.col('brickDark'), 'plaster');                              /* the niche's sooted back */
    F.box(0, 0.65, -0.05, 0.56, 0.05, 0.2, 0, F.col('ochre'), 'plaster');                                  /* its sill */
    F.box(0, 1.26, -0.05, 0.56, 0.06, 0.12, 0, F.col('ochre'), 'plaster');
    for (let i = 0; i < 5; i++) F.box(-0.2 + i * 0.1, 1.32 + (i % 2) * 0.03, -0.03, 0.06, 0.08, 0.02, 0, F.col(i % 2 ? 'canvasRed' : 'brickYellow'), 'plaster');   /* the stepped crest */
    F.ell(0, 0.72, 0.0, 0.07, 0.03, 0.05, 0, F.col('terracotta'), 'terracotta');
    F.cyl(0, 0.73, 0.0, 0.04, 0.012, 0, F.col('ghee'), 'food'); F.cone(0.03, 0.74, 0.0, 0.016, 0.08, 0, F.col('flame'), 'glow');   /* the house fire, from the New Fire */
    for (let i = 0; i < 9; i++) F.ball(-0.2 + i * 0.05, 0.7, 0.07 + Math.sin(i) * 0.01, 0.018, F.col(i % 2 ? 'silkSaffron' : 'ochre'), 'leafy');   /* marigolds */
    F.box(0, 0.3, -0.045, 0.3, 0.24, 0.006, 0, F.col('canvasCream'), 'plaster');                           /* the birth-day's glyph, chalked */
  }
});

/* ---------------------------------------------------------------- common: brick, teak and marble trim */
FURN({
  key: 'jimjam_common_takht', name: 'Takht with bolsters', culture: 'jimjam', tier: 'common', type: 'seating', setting: 'indoor',
  rooms: ['living', 'hall', 'antechamber', 'shop', 'study'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['timber', 'cloth'], w: 1.9, d: 1.1, h: 0.75, variants: 1,
  build: function (F) {
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) { F.cyl(sx * 0.86, 0, sz * 0.48, 0.05, 0.3, 0, F.col('teak'), 'wood'); F.ball(sx * 0.86, 0.12, sz * 0.48, 0.065, F.col('teakLight'), 'wood'); }
    F.box(0, 0.3, 0, 1.9, 0.08, 1.1, 0, F.col('teak'), 'wood');
    F.box(0, 0.38, 0, 1.84, 0.08, 1.04, 0, F.col('cotton'), 'cloth');                                       /* the white gadda */
    F.box(0, 0.46, 0, 1.84, 0.006, 1.04, 0, F.col('canvasCream'), 'cloth');
    F.bolster(0, 0.58, -0.4, 1.7, 0.13, 0, F.col('silkIndigo'), 'cloth');                                  /* the long bolster against the wall */
    for (const sx of [-1, 1]) F.bolster(sx * 0.8, 0.54, 0.05, 0.6, 0.09, F.TAU / 4, F.col('silkSaffron'), 'cloth');
    F.box(0, 0.3, 0.552, 1.9, 0.08, 0.004, 0, F.col('brass'), 'wood');
  }
});
FURN({
  key: 'jimjam_common_chimney_hearth', name: 'Banded-brick hearth and chimney breast', culture: 'jimjam', tier: 'common', type: 'stove', setting: 'indoor',
  rooms: ['living', 'hall', 'kitchen', 'study'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['stone', 'emissive', 'timber', 'metal'], w: 1.6, d: 0.6, h: 2.4, variants: 1,
  build: function (F) {
    for (const sx of [-1, 1]) F.box(sx * 0.58, 0, -0.06, 0.44, 0.95, 0.48, 0, F.col('brickRed'), 'stone');   /* the jambs */
    F.box(0, 0, -0.27, 0.72, 0.95, 0.06, 0, F.col('brickDark'), 'stone');                                  /* the sooted back */
    F.box(0, 0, -0.06, 0.72, 0.04, 0.48, 0, F.col('brickDark'), 'stone');
    F.box(0, 0.95, -0.06, 1.6, 0.12, 0.5, 0, F.col('marble'), 'stone');                                    /* the marble lintel */
    F.box(0, 1.07, -0.02, 1.53, 0.06, 0.56, 0, F.col('marbleVein'), 'stone');                          /* the mantel shelf */
    F.box(0, 1.13, -0.12, 1.3, 1.27, 0.36, 0, F.col('brickRed'), 'stone');                                 /* the breast, narrowing to the stack */
    for (let k = 0; k < 5; k++) F.box(0, 1.25 + k * 0.24, -0.12, 1.31, 0.05, 0.37, 0, F.col('brickYellow'), 'stone');   /* the yellow header courses */
    for (const sx of [-1, 1]) for (let k = 0; k < 4; k++) F.box(sx * 0.58, 0.12 + k * 0.22, 0.18, 0.45, 0.04, 0.01, 0, F.col('brickYellow'), 'stone');
    F.box(0, 1.8, 0.065, 0.36, 0.36, 0.01, 0, F.col('marble'), 'stone');                                    /* a marble lozenge with the wheels */
    for (let i = 0; i < 3; i++) { const a = -Math.PI / 2 + i * F.TAU / 3; F.cyl(Math.cos(a) * 0.06, 1.98 + Math.sin(a) * 0.06, 0.075, 0.07, 0.008, 0, F.col('gold'), 'stone'); }
    for (let i = 0; i < 3; i++) F.rod(-0.25, 0.08 + i * 0.03, -0.1 + i * 0.08, 0.25, 0.08 + i * 0.03, -0.05 + i * 0.08, 0.04, F.col('teakLight'), 'wood');
    F.box(0, 0.04, -0.06, 0.6, 0.04, 0.36, 0, F.col('ember'), 'glow'); F.cone(0, 0.08, -0.06, 0.2, 0.34, 0, F.col('flame'), 'glow');
    F.frustum(0.5, 1.13, 0.05, 0.06, 0.08, 0.16, 0, F.col('brass'), 'metal', 12);                          /* a brass lota on the mantel */
  }
});
FURN({
  key: 'jimjam_common_almanac_shelf', name: 'Shelf of palm-leaf almanacs', culture: 'jimjam', tier: 'common', type: 'shelf', setting: 'indoor',
  rooms: ['study', 'library', 'shop', 'school', 'living'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['timber', 'cloth', 'rope'], w: 1.4, d: 0.4, h: 1.8, variants: 1,
  build: function (F) {
    for (const sx of [-1, 1]) F.box(sx * 0.66, 0, -0.01, 0.08, 1.8, 0.38, 0, F.col('teak'), 'wood');
    F.box(0, 0.05, -0.185, 1.24, 1.7, 0.03, 0, F.col('teakLight'), 'wood');
    F.box(0, 1.74, -0.01, 1.4, 0.06, 0.4, 0, F.col('teak'), 'wood');
    for (const y of [0.05, 0.45, 0.85, 1.25]) {
      F.box(0, y, -0.01, 1.24, 0.04, 0.36, 0, F.col('teak'), 'wood');
      for (let i = 0; i < 7; i++) { const x = -0.5 + i * 0.165, n = 2 + ((i + Math.round(y * 10)) % 2);
        for (let k = 0; k < n; k++) { const yy = y + 0.04 + k * 0.07;                                         /* a bundle: the leaves between two boards, tied */
          F.box(x, yy, 0, 0.14, 0.05, 0.3, 0, F.col('paperPalm'), 'cloth');
          F.box(x, yy + 0.05, 0, 0.145, 0.012, 0.31, 0, F.col(k % 2 ? 'teakLight' : 'rosewood'), 'wood');
          F.box(x, yy, 0.02, 0.15, 0.064, 0.01, 0, F.col('canvasRed'), 'rope'); } }
    }
  }
});
FURN({
  key: 'jimjam_common_count_wheels', name: "The day-keeper's count wheels", culture: 'jimjam', tier: 'common', type: 'board', setting: 'indoor',
  rooms: ['study', 'shop', 'temple', 'library', 'school'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['timber', 'bronze', 'cloth'], w: 1.2, d: 0.5, h: 1.45, variants: 1,
  build: function (F) {
    F.box(0, 0, 0, 1.1, 0.12, 0.5, 0, F.col('teak'), 'wood');
    for (const sx of [-1, 1]) F.box(sx * 0.5, 0.12, -0.05, 0.08, 1.1, 0.08, 0, F.col('teak'), 'wood');
    F.box(0, 1.2, -0.05, 1.1, 0.06, 0.1, 0, F.col('teak'), 'wood');
    const centres = [[0, 0.95, 0.24, 7], [-0.22, 0.6, 0.24, 13], [0.22, 0.6, 0.24, 8]];                     /* the Week, the Thirteen, the sun */
    for (let k = 0; k < 3; k++) { const [cx, cy, R, n] = centres[k], ring = [], z = -0.04 + k * 0.03;
      for (let i = 0; i <= 26; i++) { const a = i * F.TAU / 26; ring.push([cx + Math.cos(a) * R, cy + Math.sin(a) * R, z]); }
      F.tube(ring, 0.014, F.col('brass'), 'bronze');
      for (let s = 0; s < n; s++) { const a = s * F.TAU / n; F.rod(cx, cy, z, cx + Math.cos(a) * R, cy + Math.sin(a) * R, z, 0.005, F.col('brass'), 'bronze');
        F.box(cx + Math.cos(a) * (R + 0.03), cy + Math.sin(a) * (R + 0.03) - 0.012, z, 0.02, 0.024, 0.006, 0, F.col(s === 0 ? 'canvasRed' : 'ink'), 'cloth'); }   /* each day's tick */
      F.rod(cx, cy, z - 0.03, cx, cy, z + 0.03, 0.025, F.col('gold'), 'bronze'); }
    F.rod(-0.5, 1.2, -0.05, -0.36, 0.95, -0.04, 0.012, F.col('teakLight'), 'wood'); F.rod(0.5, 1.2, -0.05, 0.38, 0.62, -0.02, 0.012, F.col('teakLight'), 'wood');   /* the stays */
    F.box(0, 0.12, 0.12, 0.7, 0.03, 0.24, 0, F.col('paperPalm'), 'cloth');                                  /* this year's almanac, open on the foot */
  }
});
FURN({
  key: 'jimjam_common_brass_lamp', name: 'Brass lamp of five wicks', culture: 'jimjam', tier: 'common', type: 'lamp', setting: 'indoor',
  rooms: ['living', 'hall', 'shrine', 'temple', 'study'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['bronze', 'emissive', 'food'], w: 0.5, d: 0.5, h: 1.4, variants: 1,
  build: function (F) {
    F.lathe(0, 0, 0, [[0.22, 0], [0.22, 0.04], [0.12, 0.1], [0.04, 0.16], [0.035, 0.6], [0.06, 0.64], [0.03, 0.7], [0.03, 1.05], [0.06, 1.1], [0.16, 1.12], [0.17, 1.17]], 0, F.col('brass'), 'bronze', { nu: 16 });
    F.cyl(0, 1.12, 0, 0.15, 0.02, 0, F.col('ghee'), 'food');
    for (let i = 0; i < 5; i++) { const a = i * F.TAU / 5; F.cone(Math.cos(a) * 0.17, 1.15, Math.sin(a) * 0.17, 0.014, 0.08, 0, F.col('flame'), 'glow'); }
    F.rod(0, 1.17, 0, 0, 1.3, 0, 0.012, F.col('brass'), 'bronze');
    F.ell(0, 1.34, 0, 0.04, 0.05, 0.02, 0, F.col('brass'), 'bronze');                                    /* the peacock crest, a flat leaf of brass */
  }
});
FURN({
  key: 'jimjam_common_almirah', name: 'Teak almirah', culture: 'jimjam', tier: 'common', type: 'storage', setting: 'indoor',
  rooms: ['bedroom', 'living', 'store', 'study'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['timber', 'bronze', 'stone'], w: 1.2, d: 0.55, h: 2.0, variants: 1,
  build: function (F) {
    F.box(0, 0, 0, 1.2, 0.12, 0.55, 0, F.col('rosewood'), 'wood');
    F.box(0, 0.12, -0.01, 1.14, 1.72, 0.52, 0, F.col('teak'), 'wood');
    F.box(0, 1.84, 0, 1.22, 0.06, 0.55, 0, F.col('marble'), 'stone');                                       /* a marble top */
    F.box(0, 1.9, -0.02, 1.0, 0.1, 0.4, 0, F.col('rosewood'), 'wood');                                      /* the cresting */
    for (const sx of [-1, 1]) { F.box(sx * 0.28, 0.2, 0.256, 0.5, 1.56, 0.02, 0, F.col('teakLight'), 'wood');   /* the doors */
      F.box(sx * 0.28, 1.1, 0.268, 0.36, 0.56, 0.006, 0, F.col('teak'), 'wood');
      F.box(sx * 0.28, 0.4, 0.268, 0.36, 0.56, 0.006, 0, F.col('teak'), 'wood');
      for (const y of [0.32, 1.6]) F.box(sx * 0.53, y, 0.268, 0.04, 0.1, 0.008, 0, F.col('brass'), 'bronze');   /* the hinges */
      F.ball(sx * 0.06, 1.0, 0.27, 0.02, F.col('brass'), 'bronze'); }
    F.box(0, 0.95, 0.27, 0.08, 0.12, 0.006, 0, F.col('brass'), 'bronze');
  }
});
FURN({
  key: 'jimjam_common_bed', name: 'Teak bed with a turquoise canopy', culture: 'jimjam', tier: 'common', type: 'bed', setting: 'indoor',
  rooms: ['bedroom'], anchor: 'wall', clearance: { front: 0.8, left: 0.5, right: 0.5 },
  materials: ['timber', 'cloth', 'rope'], w: 1.5, d: 2.1, h: 2.2, variants: 1,
  build: function (F) {
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) { const x = sx * 0.7, z = sz * 0.99;
      F.cyl(x, 0, z, 0.045, 2.15, 0, F.col('teak'), 'wood');
      for (const y of [0.3, 1.0, 1.7]) F.ball(x, y, z, 0.06, F.col('teakLight'), 'wood'); }
    for (const sx of [-1, 1]) F.box(sx * 0.7, 0.3, 0, 0.06, 0.12, 1.9, 0, F.col('teak'), 'wood');
    F.box(0, 0.3, -1.0, 1.36, 0.6, 0.05, 0, F.col('teakLight'), 'wood');                                   /* the headboard */
    F.box(0, 0.42, 0, 1.36, 0.16, 1.9, 0, F.col('cotton'), 'cloth');
    F.box(0.05, 0.58, 0.3, 1.36, 0.05, 1.2, 0, F.pick(['silkRose', 'silkSaffron', 'canvasRed']), 'cloth');
    F.bolster(0, 0.66, -0.75, 1.1, 0.09, 0, F.col('cotton'), 'cloth');
    F.box(0, 2.1, 0, 1.46, 0.05, 2.04, 0, F.col('teak'), 'wood');                                           /* the canopy frame */
    F.box(0, 2.06, 0, 1.38, 0.02, 1.96, 0, F.col('turquoise'), 'cloth');
    for (const sx of [-1, 1]) F.box(sx * 0.67, 1.4, 0.0, 0.02, 0.66, 1.9, 0, F.col('turquoise'), 'cloth');  /* the curtains, looped up */
    for (const sx of [-1, 1]) F.rod(sx * 0.66, 1.42, -0.98, sx * 0.66, 1.42, 0.98, 0.012, F.col('ropeJute'), 'rope');
  }
});
FURN({
  key: 'jimjam_common_brick_mould', name: 'Brick-moulding table', culture: 'jimjam', tier: 'common', type: 'workstation', setting: 'outdoor', job: 'pottery',
  rooms: ['yard', 'workshop'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['timber', 'stone', 'terracotta', 'food'], w: 1.8, d: 0.8, h: 0.98, variants: 1,
  build: function (F) {
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) F.box(sx * 0.6, 0, sz * 0.32, 0.08, 0.72, 0.08, 0, F.col('teakLight'), 'wood');
    F.box(-0.25, 0.72, 0, 1.3, 0.05, 0.8, 0, F.col('teakLight'), 'wood');
    F.blob(-0.45, 0.85, 0.0, 0.26, 0.2, 0.3, F.col('brickDeep'), 'stone');                                  /* the flood silt, wedged */
    F.box(0.05, 0.77, 0.05, 0.3, 0.1, 0.4, 0, F.col('teak'), 'wood');                                       /* the two-brick mould */
    F.box(0.05, 0.78, 0.05, 0.26, 0.09, 0.17, 0, F.col('brickDeep'), 'stone');
    F.box(-0.4, 0.77, -0.3, 0.3, 0.012, 0.14, 0, F.col('rice'), 'food');                                    /* the sand for the mould */
    for (let r = 0; r < 3; r++) for (let i = 0; i < 4; i++) F.box(0.68 + (r % 2) * 0.02, r * 0.09, -0.3 + i * 0.2, 0.24, 0.08, 0.12, 0, F.col(r === 2 && i % 2 ? 'brickYellow' : 'terracotta'), 'terracotta');   /* green bricks, drying */
  }
});
FURN({
  key: 'jimjam_common_carved_screen', name: 'Carved timber screen', culture: 'jimjam', tier: 'common', type: 'screen', setting: 'indoor',
  rooms: ['living', 'hall', 'bedroom', 'antechamber', 'court'], anchor: 'floor', clearance: { front: 0.3, back: 0.3 },
  materials: ['timber'], w: 1.8, d: 0.2, h: 1.9, variants: 1,
  build: function (F) {
    for (let p = 0; p < 3; p++) { const x = -0.6 + p * 0.6, ry = (p - 1) * 0.22;
      F.box(x, 0.02, 0, 0.56, 1.86, 0.04, ry, F.col('teak'), 'wood');
      for (let r = 0; r < 6; r++) for (let c = 0; c < 3; c++) F.box(x + (c - 1) * 0.15 * Math.cos(ry), 0.5 + r * 0.2, (c - 1) * -0.15 * Math.sin(ry) + 0.022, 0.1, 0.13, 0.006, ry, F.col('rosewood'), 'wood');   /* the jali's pierced lozenges */
      F.box(x, 1.72, 0.022, 0.46, 0.12, 0.006, ry, F.col('teakLight'), 'wood');                            /* the cusped arch over */
      F.box(x, 0.12, 0.022, 0.46, 0.3, 0.006, ry, F.col('teakLight'), 'wood'); }
  }
});

/* ---------------------------------------------------------------- court: gold, marble and inlay */
FURN({
  key: 'jimjam_court_jharokha_seat', name: 'Jharokha window seat', culture: 'jimjam', tier: 'court', type: 'seating', setting: 'indoor',
  rooms: ['hall', 'court', 'bedroom', 'living'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['stone', 'timber', 'cloth', 'gold'], w: 1.6, d: 0.9, h: 2.45, variants: 1,
  build: function (F) {
    F.box(0, 0, -0.43, 1.6, 2.0, 0.04, 0, F.col('marble'), 'stone');                                       /* the window's marble frame */
    F.box(0, 0.62, -0.4, 1.2, 1.2, 0.01, 0, F.col('slate'), 'stone');                                       /* the opening, shuttered dark */
    for (let k = 0; k < 3; k++) F.box(0, 0.12 + k * 0.12, -0.25 + k * 0.08, 1.4 - k * 0.1, 0.12, 0.3 + k * 0.16, 0, F.col(k % 2 ? 'teakLight' : 'teak'), 'wood');   /* the stepped brackets */
    F.box(0, 0.48, 0, 1.6, 0.08, 0.9, 0, F.col('teak'), 'wood');
    F.box(0, 0.56, -0.02, 1.44, 0.1, 0.76, 0, F.col('silkSaffron'), 'cloth');
    F.bolster(0, 0.74, -0.32, 1.3, 0.1, 0, F.col('canvasRed'), 'cloth');
    F.box(0, 0.56, 0.41, 1.5, 0.3, 0.05, 0, F.col('teak'), 'wood');                                         /* the balustrade */
    for (let i = 0; i < 7; i++) F.box(-0.6 + i * 0.2, 0.62, 0.44, 0.1, 0.18, 0.006, 0, F.col('rosewood'), 'wood');
    for (const sx of [-1, 1]) F.box(sx * 0.76, 0.56, 0, 0.05, 0.3, 0.86, 0, F.col('teak'), 'wood');
    for (const sx of [-1, 1]) for (const sz of [-0.38, 0.38]) { F.cyl(sx * 0.72, 0.56, sz, 0.035, 1.42, 0, F.col('teakLight'), 'wood');   /* the slender posts */
      F.ball(sx * 0.72, 1.98, sz, 0.05, F.col('gold'), 'gold'); }
    F.box(0, 1.98, 0, 1.6, 0.06, 0.9, 0, F.col('teak'), 'wood');
    for (let i = 0; i < 9; i++) F.box(-0.64 + i * 0.16, 1.9, 0.43, 0.06, 0.08, 0.02, 0, F.col('teakLight'), 'wood');   /* the cusped valance */
    F.hipRoof(0, 2.04, 0, 1.6, 0.3, 0.9, 0, F.col('gold'), 'gold');                                       /* the curved bangla roof, gilt */
    F.ball(0, 2.36, 0, 0.05, F.col('gold'), 'gold'); F.rod(0, 2.36, 0, 0, 2.45, 0, 0.01, F.col('gold'), 'gold');
  }
});
FURN({
  key: 'jimjam_court_gaddi', name: 'Gilded gaddi with its bolsters', culture: 'jimjam', tier: 'court', type: 'chair', setting: 'indoor',
  rooms: ['hall', 'court'], anchor: 'wall', clearance: { front: 1.4 },
  materials: ['stone', 'gold', 'cloth', 'nacre', 'timber'], w: 2.0, d: 1.4, h: 1.6, variants: 1,
  build: function (F) {
    F.box(0, 0, 0, 2.0, 0.24, 1.4, 0, F.col('marble'), 'stone');                                            /* the marble dais */
    for (let i = 0; i < 9; i++) F.box(-0.8 + i * 0.2, 0.06, 0.701, 0.1, 0.1, 0.006, 0, F.col(i % 2 ? 'brickRed' : 'brickYellow'), 'stone');   /* the inlaid riser */
    F.box(0, 0.24, -0.05, 1.7, 0.2, 1.1, 0, F.col('rosewood'), 'wood');
    for (let i = 0; i < 6; i++) F.box(-0.7 + i * 0.28, 0.3, 0.502, 0.12, 0.08, 0.006, 0, F.col('pearl'), 'nacre');   /* pearl inlay */
    F.box(0, 0.44, -0.05, 1.64, 0.14, 1.04, 0, F.col('silkRose'), 'cloth');
    F.box(0, 0.24, -0.62, 1.8, 1.25, 0.1, 0, F.col('gold'), 'gold');                                        /* the gilt back */
    F.box(0, 0.72, -0.565, 1.4, 0.7, 0.01, 0, F.col('canvasRed'), 'cloth');
    const red = F.css(F.col('canvasRed')), gold = F.css(F.col('gold'));
    F.decal(0, 0.78, -0.548, 0.56, 0.56, 0, 'jimjam-gaddi-wheels', function (g, W, H) { g.fillStyle = red; g.fillRect(0, 0, W, H); JIMJAM_FX.wheels(g, W, H, W / 2, H / 2, W * 0.44, gold, W * 0.03); }, 'cloth');
    for (let i = 0; i < 5; i++) { const a = Math.PI * (0.15 + i * 0.175); F.ball(Math.cos(a) * 0.7, 1.3 + Math.sin(a) * 0.22, -0.62, 0.06, F.col('gold'), 'gold'); }   /* the scalloped crest */
    F.bolster(0, 0.66, -0.45, 1.5, 0.14, 0, F.col('silkSaffron'), 'cloth');
    for (const sx of [-1, 1]) F.bolster(sx * 0.72, 0.62, 0.05, 0.75, 0.11, F.TAU / 4, F.col('silkIndigo'), 'cloth');
  }
});
FURN({
  key: 'jimjam_court_sunray_table', name: 'Marble table with the sunray', culture: 'jimjam', tier: 'court', type: 'table', setting: 'indoor',
  rooms: ['hall', 'court', 'living', 'study'], anchor: 'floor', clearance: { front: 0.7, back: 0.7, left: 0.7, right: 0.7 },
  materials: ['stone', 'gold', 'timber'], w: 1.2, d: 1.2, h: 0.78, variants: 1,
  build: function (F) {
    F.cyl(0, 0, 0, 0.32, 0.06, 0, F.col('rosewood'), 'wood');
    F.lathe(0, 0.06, 0, [[0.14, 0], [0.08, 0.12], [0.06, 0.4], [0.11, 0.5], [0.07, 0.62], [0.2, 0.68]], 0, F.col('gold'), 'gold', { nu: 14 });
    F.cyl(0, 0.72, 0, 0.6, 0.05, 0, F.col('marble'), 'stone');
    F.cyl(0, 0.77, 0, 0.09, 0.008, 0, F.col('gold'), 'stone');                                               /* the sun at the hub */
    for (let i = 0; i < 24; i++) { const a = i * F.TAU / 24, r = 0.3;
      F.box(Math.cos(a) * r, 0.77, Math.sin(a) * r, 0.4, 0.006, 0.035, -a, F.col(i % 2 ? 'brickRed' : 'brickYellow'), 'stone'); }   /* the sunray inlay */
    const rim = []; for (let i = 0; i <= 32; i++) { const a = i * F.TAU / 32; rim.push([Math.cos(a) * 0.56, 0.772, Math.sin(a) * 0.56]); }
    F.tube(rim, 0.012, F.col('gold'), 'gold');
  }
});
FURN({
  key: 'jimjam_court_jhula', name: 'Gilt jhula swing', culture: 'jimjam', tier: 'court', type: 'seating', setting: 'both',
  rooms: ['hall', 'court', 'garden', 'rooftop', 'living'], anchor: 'floor', clearance: { front: 1.2, back: 1.0 },
  materials: ['timber', 'gold', 'metal', 'cloth', 'stone'], w: 2.0, d: 1.0, h: 2.4, variants: 1,
  build: function (F) {
    for (const sx of [-1, 1]) { F.box(sx * 0.92, 0, 0, 0.16, 0.12, 0.9, 0, F.col('marble'), 'stone');
      F.cyl(sx * 0.92, 0.12, 0, 0.05, 2.16, 0, F.col('rosewood'), 'wood');
      for (const y of [0.6, 1.4]) F.ball(sx * 0.92, y, 0, 0.07, F.col('gold'), 'gold');
      F.ball(sx * 0.92, 2.32, 0, 0.07, F.col('gold'), 'gold');
      F.rod(sx * 0.92, 0.12, 0.4, sx * 0.92, 1.2, 0.02, 0.025, F.col('rosewood'), 'wood'); F.rod(sx * 0.92, 0.12, -0.4, sx * 0.92, 1.2, -0.02, 0.025, F.col('rosewood'), 'wood'); }
    F.box(0, 2.2, 0, 2.0, 0.1, 0.14, 0, F.col('gold'), 'gold');                                               /* the beam */
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) F.rod(sx * 0.6, 2.2, sz * 0.05, sx * 0.62, 0.62, sz * 0.24, 0.01, F.col('brass'), 'metal');   /* the chains */
    F.box(0, 0.5, 0, 1.4, 0.08, 0.6, 0, F.col('teak'), 'wood');                                              /* the swinging seat */
    F.box(0, 0.58, 0, 1.34, 0.08, 0.56, 0, F.col('silkSaffron'), 'cloth');
    F.box(0, 0.58, -0.28, 1.4, 0.36, 0.04, 0, F.col('teakLight'), 'wood');
    F.bolster(0, 0.74, -0.2, 1.2, 0.08, 0, F.col('silkIndigo'), 'cloth');
    for (let i = 0; i < 7; i++) F.box(-0.6 + i * 0.2, 0.5, 0.302, 0.08, 0.06, 0.006, 0, F.col('gold'), 'gold');
  }
});
FURN({
  key: 'jimjam_court_new_fire_bowl', name: 'Bowl of the New Fire', culture: 'jimjam', tier: 'court', type: 'brazier', setting: 'both',
  rooms: ['temple', 'hall', 'court', 'shrine', 'plaza'], anchor: 'floor', clearance: { front: 1.0, back: 1.0, left: 1.0, right: 1.0 },
  materials: ['stone', 'bronze', 'emissive', 'gold'], w: 0.9, d: 0.9, h: 1.5, variants: 1,
  build: function (F) {
    F.box(0, 0, 0, 0.8, 0.1, 0.8, 0, F.col('marble'), 'stone');
    F.lathe(0, 0.1, 0, [[0.3, 0], [0.26, 0.08], [0.14, 0.14], [0.12, 0.6], [0.18, 0.7], [0.22, 0.74]], 0, F.col('marbleVein'), 'stone', { nu: 16 });
    for (let i = 0; i < 3; i++) F.cyl(0, 0.28 + i * 0.16, 0, 0.13, 0.03, 0, F.col(i % 2 ? 'brickYellow' : 'brickRed'), 'stone');   /* banded like the city's brick */
    F.lathe(0, 0.84, 0, [[0.12, 0], [0.32, 0.08], [0.42, 0.22], [0.44, 0.26]], 0, F.col('brass'), 'bronze', { nu: 20 });
    const rim = []; for (let i = 0; i <= 24; i++) { const a = i * F.TAU / 24; rim.push([Math.cos(a) * 0.44, 1.1, Math.sin(a) * 0.44]); }
    F.tube(rim, 0.016, F.col('gold'), 'gold');
    F.cyl(0, 1.05, 0, 0.38, 0.03, 0, F.col('ember'), 'glow');
    F.cone(0, 1.06, 0, 0.26, 0.42, 0, F.col('flame'), 'glow'); F.cone(0.12, 1.06, 0.05, 0.1, 0.26, 0, F.col('ember'), 'glow');
  }
});
FURN({
  key: 'jimjam_court_banner', name: 'Banner of the three wheels', culture: 'jimjam', tier: 'court', type: 'banner', setting: 'indoor',
  rooms: ['hall', 'court', 'temple'], anchor: 'wall', hung: 'top', clearance: { front: 0.3 },
  materials: ['cloth', 'gold', 'timber'], w: 1.2, d: 0.08, h: 2.2, variants: 1,
  build: function (F) {
    F.rod(-0.56, 2.14, 0, 0.56, 2.14, 0, 0.025, F.col('rosewood'), 'wood');
    for (const sx of [-1, 1]) F.ball(sx * 0.57, 2.14, 0, 0.03, F.col('gold'), 'gold');
    F.box(0, 0.3, -0.012, 1.0, 1.82, 0.012, 0, F.col('canvasRed'), 'cloth');
    for (let i = 0; i < 5; i++) { const x = -0.4 + i * 0.2; F.box(x, 0.12, -0.012, 0.12, 0.18, 0.01, 0, F.col('canvasRed'), 'cloth'); F.ball(x, 0.1, -0.012, 0.02, F.col('gold'), 'gold'); }   /* the dagged foot */
    const red = F.css(F.col('canvasRed')), gold = F.css(F.col('gold')), turq = F.css(F.col('turquoise'));
    F.decal(0, 0.36, 0.001, 0.94, 1.7, 0, 'jimjam-banner', function (g, W, H) {
      g.fillStyle = red; g.fillRect(0, 0, W, H);
      g.fillStyle = turq; g.fillRect(0, H * 0.04, W, H * 0.025); g.fillRect(0, H * 0.93, W, H * 0.025);
      JIMJAM_FX.wheels(g, W, H, W / 2, H * 0.45, W * 0.42, gold, W * 0.022);
      g.fillStyle = gold; for (let i = 0; i < 3; i++) { g.beginPath(); g.arc(W * (0.38 + i * 0.12), H * 0.82, W * 0.03, 0, Math.PI * 2); g.fill(); }   /* the three small wheels that end a sentence */
    }, 'cloth');
  }
});

/* ---------------------------------------------------------------- landmarks, palace and observatories (FURNITURE.md NEW) */
function jjJamtokkuGrid(g, x0, y0, w, h, cols, rows, col, lw) {
  g.strokeStyle = col; g.lineWidth = lw;
  const cw = w / cols, ch = h / rows;
  for (let r = 0; r < rows; r++) for (let c = 0; c < cols; c++) {
    const bx = x0 + c * cw + cw * 0.12, by = y0 + r * ch + ch * 0.12, bw = cw * 0.76, bh = ch * 0.76;
    g.strokeRect(bx, by, bw, bh);
    g.beginPath();
    g.arc(bx + bw * 0.5, by + bh * 0.5, Math.min(bw, bh) * 0.26, 0.3, 4.9);
    g.stroke();
  }
}

FURN({
  key: 'jimjam_common_desk', name: 'Sloped Jamtokku reckoning desk', culture: 'jimjam', tier: 'common', type: 'desk', role: 'desk', setting: 'indoor',
  rooms: ['study', 'library', 'school', 'hall', 'living'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['timber', 'bronze', 'cloth', 'rope'], w: 1.15, d: 0.65, h: 0.82, variants: 1,
  build: function (F) {
    /* turned teak legs, mortised stretcher rails, pigeonhole gallery, sloped reckoning lid, palm-leaf ola bundle & brass inkwell */
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) {
      F.lathe(sx * 0.50, 0, sz * 0.25, [[0.042, 0], [0.028, 0.09], [0.044, 0.28], [0.032, 0.48], [0.042, 0.54]], 0, F.col('teak'), 'wood', { nu: 10 });
    }
    for (const sx of [-1, 1]) F.rod(sx * 0.50, 0.14, -0.25, sx * 0.50, 0.14, 0.25, 0.018, F.col('teakLight'), 'wood');
    F.rod(-0.50, 0.14, 0, 0.50, 0.14, 0, 0.020, F.col('teakLight'), 'wood');
    F.box(0, 0.54, 0, 1.12, 0.12, 0.60, 0, F.col('teak'), 'wood');
    const rw = F.css(F.col('rosewood')), br = F.css(F.col('brass')), tq = F.css(F.col('turquoise'));
    F.decal(0, 0.555, 0.304, 0.86, 0.09, 0, 'jj-desk-apron-wheels', function (g, W, H) {
      g.fillStyle = rw; g.fillRect(0, 0, W, H);
      g.strokeStyle = tq; g.lineWidth = 2; g.strokeRect(3, 3, W - 6, H - 6);
      JIMJAM_FX.wheels(g, W, H, W * 0.5, H * 0.52, H * 0.36, br, 1.8);
    }, 'wood');
    F.box(0, 0.66, -0.20, 1.14, 0.12, 0.22, 0, F.col('rosewood'), 'wood');
    for (let p = -2; p <= 2; p++) F.box(p * 0.21, 0.67, -0.18, 0.018, 0.10, 0.18, 0, F.col('teakLight'), 'wood');
    F.beam(0, 0.74, -0.09, 0, 0.66, 0.29, 1.12, 0.036, F.col('teakLight'), 'wood');
    F.box(0, 0.665, 0.285, 1.12, 0.024, 0.02, 0, F.col('brass'), 'bronze');
    /* corded palm-leaf almanac bundle, brass inkpot and stylus */
    F.box(-0.16, 0.71, 0.08, 0.50, 0.032, 0.18, 0.04, F.col('paperPalm'), 'cloth');
    F.box(-0.16, 0.742, 0.08, 0.51, 0.012, 0.02, 0.04, F.col('canvasRed'), 'rope');
    F.lathe(0.38, 0.78, -0.20, [[0.036, 0], [0.042, 0.025], [0.026, 0.04]], 0, F.col('brass'), 'bronze', { nu: 10 });
    F.rod(0.24, 0.785, -0.18, 0.44, 0.815, -0.15, 0.006, F.col('brass'), 'bronze');
  }
});
FURN({
  key: 'jimjam_common_counter', name: 'Banded-brick and marble assay counter', culture: 'jimjam', tier: 'common', type: 'counter', role: 'counter', setting: 'both',
  rooms: ['shop', 'market', 'hall', 'store'], anchor: 'floor', clearance: { front: 0.9, back: 0.8 },
  materials: ['stone', 'timber', 'bronze'], w: 2.2, d: 0.76, h: 1.04, variants: 1,
  build: function (F) {
    /* stepped Cut-marble plinth, Tudor/Indo-Saracenic banded flood-brick body, cusped marble arch panels, coin board & brass assay balance */
    F.box(0, 0, 0, 2.18, 0.08, 0.74, 0, F.col('marbleVein'), 'stone');
    F.box(0, 0.08, 0, 2.12, 0.80, 0.68, 0, F.col('brickRed'), 'stone');
    for (let k = 0; k < 4; k++) F.box(0, 0.16 + k * 0.19, 0, 2.14, 0.042, 0.70, 0, F.col('brickYellow'), 'stone');
    F.box(0, 0.88, 0, 2.20, 0.065, 0.76, 0, F.col('marble'), 'stone');
    const mrb = F.css(F.col('marble')), brk = F.css(F.col('brickDeep')), brs = F.css(F.col('brass'));
    for (let i = 0; i < 5; i++) {
      const x = -0.80 + i * 0.40;
      F.box(x, 0.24, 0.344, 0.24, 0.46, 0.016, 0, F.col('marble'), 'stone');
    }
    F.decal(0, 0.28, 0.355, 0.20, 0.38, 0, 'jj-assay-counter-seal', function (g, W, H) {
      g.fillStyle = mrb; g.fillRect(0, 0, W, H);
      g.strokeStyle = brk; g.lineWidth = 3;
      g.beginPath(); g.moveTo(6, H - 6); g.lineTo(6, H * 0.38); g.quadraticCurveTo(W * 0.5, 6, W - 6, H * 0.38); g.lineTo(W - 6, H - 6); g.closePath(); g.stroke();
      JIMJAM_FX.wheels(g, W, H, W * 0.5, H * 0.58, W * 0.26, brs, 2.2);
    }, 'stone');
    /* grooved teak coin-reckoning board, stacked brass weights & two-pan balance */
    F.box(-0.56, 0.945, 0.02, 0.46, 0.03, 0.30, 0, F.col('teak'), 'wood');
    for (let c = 0; c < 4; c++) F.cyl(-0.70 + c * 0.09, 0.975, 0.02, 0.022, 0.02, 0, F.col('brass'), 'bronze');
    F.lathe(0.56, 0.945, 0, [[0.055, 0], [0.02, 0.03], [0.014, 0.09]], 0, F.col('brass'), 'bronze', { nu: 12 });
    F.rod(0.38, 1.03, 0, 0.74, 1.03, 0, 0.008, F.col('brass'), 'bronze');
    for (const sx of [0.38, 0.74]) F.cyl(sx, 0.975, 0, 0.06, 0.015, 0, F.col('brass'), 'bronze');
  }
});
FURN({
  key: 'jimjam_common_table', name: 'Carved monsoon-timber dining table', culture: 'jimjam', tier: 'common', type: 'table', role: 'table', setting: 'both',
  rooms: ['living', 'hall', 'kitchen', 'tavern', 'study'], anchor: 'floor', clearance: { front: 0.7, back: 0.7, left: 0.6, right: 0.6 },
  materials: ['timber', 'bronze', 'stone'], w: 1.9, d: 0.96, h: 0.78, variants: 1,
  build: function (F) {
    /* fluted turned monsoon-teak legs with brass collars, carved lotus-frieze rosewood apron, marble hot-trivet & fluted brass lota */
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) {
      const lx = sx * 0.82, lz = sz * 0.38;
      F.cyl(lx, 0, lz, 0.052, 0.05, 0, F.col('brass'), 'bronze');
      F.lathe(lx, 0.05, lz, [[0.058, 0], [0.038, 0.12], [0.066, 0.32], [0.044, 0.52], [0.06, 0.65]], 0, F.col('teak'), 'wood', { nu: 14, flute: { n: 8, amp: 0.04 } });
      F.box(sx * 0.92, 0.715, sz * 0.45, 0.065, 0.055, 0.065, 0, F.col('brass'), 'bronze');
    }
    F.box(0, 0.62, 0, 1.72, 0.09, 0.82, 0, F.col('rosewood'), 'wood');
    const rw = F.css(F.col('rosewood')), tk = F.css(F.col('teakLight')), br = F.css(F.col('brass'));
    F.decal(0, 0.63, 0.414, 1.56, 0.07, 0, 'jj-dining-lotus-apron', function (g, W, H) {
      g.fillStyle = rw; g.fillRect(0, 0, W, H);
      g.strokeStyle = tk; g.lineWidth = 2;
      for (let x = 16; x < W - 16; x += 26) { g.beginPath(); g.arc(x, H * 0.65, H * 0.42, Math.PI, 0); g.stroke(); }
      g.fillStyle = br; for (let x = 16; x < W - 16; x += 52) { g.beginPath(); g.arc(x, H * 0.45, 3, 0, Math.PI * 2); g.fill(); }
    }, 'wood');
    F.box(0, 0.71, 0, 1.90, 0.065, 0.96, 0, F.col('teakLight'), 'wood');
    F.box(0, 0.772, 0, 0.96, 0.008, 0.28, 0, F.col('marble'), 'stone');
  }
});
FURN({
  key: 'jimjam_common_electric_lamp', name: 'Caged brass vault electric lamp', culture: 'jimjam', tier: 'common', type: 'lamp', role: 'lamp', setting: 'indoor',
  rooms: ['study', 'library', 'store', 'hall'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['bronze', 'stone', 'glass', 'emissive', 'metal'], w: 0.46, d: 0.46, h: 1.56, variants: 1,
  build: function (F) {
    /* stepped Cut-marble & brass foot, turned standard with rotary switch box, 6-rib wire cage, quartz cylinder & scalloped lampshade */
    F.box(0, 0, 0, 0.42, 0.07, 0.42, 0, F.col('marble'), 'stone');
    F.box(0, 0.07, 0, 0.32, 0.03, 0.32, 0, F.col('marbleVein'), 'stone');
    F.lathe(0, 0.10, 0, [[0.14, 0], [0.08, 0.09], [0.032, 0.20], [0.028, 1.08], [0.095, 1.15]], 0, F.col('brass'), 'bronze', { nu: 14 });
    F.box(0, 0.92, 0.035, 0.06, 0.08, 0.04, 0, F.col('slate'), 'metal');
    F.cyl(0, 1.25, 0, 0.075, 0.20, 0, F.col('electricWarm'), 'glow');
    F.cyl(0, 1.24, 0, 0.095, 0.22, 0, F.col('pearl'), 'glass');
    for (const ry of [1.25, 1.45]) {
      const ring = [];
      for (let i = 0; i <= 16; i++) { const a = i * F.TAU / 16; ring.push([Math.cos(a) * 0.125, ry, Math.sin(a) * 0.125]); }
      F.tube(ring, 0.006, F.col('brass'), 'bronze', { seg: 6 });
    }
    for (let k = 0; k < 6; k++) {
      const a = k * F.TAU / 6;
      F.rod(Math.cos(a) * 0.125, 1.24, Math.sin(a) * 0.125, Math.cos(a) * 0.125, 1.47, Math.sin(a) * 0.125, 0.006, F.col('brass'), 'bronze');
    }
    F.lathe(0, 1.46, 0, [[0.19, 0], [0.13, 0.05], [0.04, 0.09], [0.02, 0.10]], 0, F.col('brass'), 'bronze', { nu: 16, lobes: { n: 8, amp: 0.04 } });
    F.lamp(0, 1.35, 0, 0.75, 7);
  }
});
FURN({
  key: 'jimjam_common_paper_vat', name: 'Monsoon rag-pulp vat and bamboo deckles', culture: 'jimjam', tier: 'common', type: 'workstation', setting: 'both', job: 'scribing',
  rooms: ['workshop', 'yard', 'court'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['stone', 'timber', 'bamboo', 'cloth', 'bronze'], w: 1.65, d: 1.05, h: 0.96, variants: 1,
  build: function (F) {
    /* banded flood-brick maceration vat with bronze drain cock, teak coping, milky rag-pulp bath, bamboo deckle & couched paper post */
    F.box(0, 0, 0, 1.58, 0.74, 0.98, 0, F.col('brickRed'), 'stone');
    for (const by of [0.20, 0.48]) F.box(0, by, 0, 1.60, 0.045, 1.00, 0, F.col('brickYellow'), 'stone');
    F.rod(0, 0.18, 0.48, 0, 0.16, 0.52, 0.024, F.col('brass'), 'bronze');
    F.box(0, 0.74, 0, 1.65, 0.065, 1.05, 0, F.col('teak'), 'wood');
    F.box(0, 0.72, 0, 1.40, 0.06, 0.80, 0, F.col('pulpWhite'), 'cloth');
    F.rod(-0.56, 0.76, -0.34, -0.18, 0.92, 0.12, 0.018, F.col('teakLight'), 'wood');
    /* bamboo laid-mould deckle resting on bridge slats + felt-interleaved kauntavan stack under marble stone */
    F.box(-0.22, 0.805, 0, 0.12, 0.025, 1.02, 0, F.col('teakLight'), 'wood');
    F.box(-0.22, 0.83, 0, 0.54, 0.045, 0.42, 0.08, F.col('bambooGold'), 'bamboo');
    for (let s = -3; s <= 3; s++) F.rod(-0.44, 0.86, s * 0.05, 0.0, 0.86, s * 0.05 + 0.03, 0.005, F.col('bambooGold'), 'bamboo');
    F.box(-0.22, 0.875, 0, 0.44, 0.016, 0.34, 0.08, F.col('cotton'), 'cloth');
    for (let p = 0; p < 4; p++) {
      F.box(0.48, 0.805 + p * 0.03, 0, 0.44, 0.022, 0.62, 0, F.col(p % 2 ? 'canvasRed' : 'paperPalm'), 'cloth');
    }
    F.box(0.48, 0.925, 0, 0.24, 0.03, 0.34, 0, F.col('marble'), 'stone');
  }
});
FURN({
  key: 'jimjam_common_almanac_press', name: 'Royal Almanac woodblock screw press', culture: 'jimjam', tier: 'common', type: 'workstation', setting: 'indoor', job: 'scribing',
  rooms: ['workshop', 'study', 'library', 'temple'], anchor: 'floor', clearance: { front: 1.0, left: 0.5, right: 0.5 },
  materials: ['timber', 'bronze', 'stone', 'cloth'], w: 1.45, d: 1.05, h: 1.92, variants: 1,
  build: function (F) {
    /* mortised teak press cheeks with winter-stay braces, rosewood coffin bed, Cut-marble stone, inked Jamtokku block & bronze screw */
    for (const sx of [-1, 1]) {
      F.box(sx * 0.56, 0, 0, 0.14, 0.10, 0.98, 0, F.col('teak'), 'wood');
      F.box(sx * 0.56, 0.10, -0.06, 0.13, 1.72, 0.15, 0, F.col('teak'), 'wood');
      F.beam(sx * 0.56, 0.10, 0.38, sx * 0.56, 0.72, -0.02, 0.08, 0.08, F.col('teakLight'), 'wood');
    }
    F.box(0, 0.74, 0.04, 1.34, 0.08, 0.92, 0, F.col('rosewood'), 'wood');
    F.box(-0.08, 0.82, 0.08, 0.74, 0.05, 0.54, 0, F.col('marble'), 'stone');
    F.box(-0.08, 0.87, 0.08, 0.60, 0.03, 0.42, 0, F.col('paperPalm'), 'cloth');
    /* carved Jamtokku woodblock & थ्री-व्हील्स banner header on crosshead */
    const tk = F.css(F.col('teak')), gd = F.css(F.col('gold')), pm = F.css(F.col('paperPalm'));
    F.box(0, 1.70, -0.06, 1.38, 0.15, 0.22, 0, F.col('teak'), 'wood');
    F.box(0, 1.85, -0.06, 0.84, 0.06, 0.24, 0, F.col('rosewood'), 'wood');
    F.decal(0, 1.715, 0.054, 0.92, 0.12, 0, 'jj-almanac-press-head', function (g, W, H) {
      g.fillStyle = tk; g.fillRect(0, 0, W, H);
      jjJamtokkuGrid(g, W * 0.08, H * 0.12, W * 0.34, H * 0.76, 4, 1, pm, 2);
      JIMJAM_FX.wheels(g, W, H, W * 0.5, H * 0.52, H * 0.38, gd, 2);
      jjJamtokkuGrid(g, W * 0.58, H * 0.12, W * 0.34, H * 0.76, 4, 1, pm, 2);
    }, 'wood');
    F.lathe(0, 1.12, -0.06, [[0.065, 0], [0.048, 0.12], [0.062, 0.24], [0.048, 0.36], [0.062, 0.48], [0.055, 0.58]], 0, F.col('brass'), 'bronze', { nu: 14 });
    F.box(0, 1.06, -0.06, 0.68, 0.06, 0.50, 0, F.col('teakLight'), 'wood');
    F.rod(-0.62, 1.34, -0.18, 0.62, 1.34, 0.18, 0.022, F.col('brass'), 'bronze');
    for (const sx of [-1, 1]) F.ball(sx * 0.62, 1.34, sx * 0.18, 0.048, F.col('brass'), 'bronze');
    /* ink brayer & freshly pulled almanac sheets */
    F.rod(0.46, 0.84, 0.18, 0.46, 0.84, 0.36, 0.028, F.col('ink'), 'cloth');
    F.box(0.46, 0.24, 0.06, 0.34, 0.16, 0.44, 0, F.col('paperPalm'), 'cloth');
  }
});
FURN({
  key: 'jimjam_court_strongbox', name: 'Double-keyed teak and brass treasury strongbox', culture: 'jimjam', tier: 'court', type: 'storage', role: 'strongbox', setting: 'indoor',
  rooms: ['store', 'study', 'hall'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['timber', 'bronze', 'metal', 'gold'], w: 1.18, d: 0.64, h: 0.72, variants: 1,
  build: function (F) {
    /* forged iron corner feet, rosewood chest bound in 5 riveted slate-iron straps, brass handles & twin-keyed Three-Wheels lockplate */
    for (const sx of [-0.50, 0.50]) for (const sz of [-0.24, 0.24]) F.box(sx, 0, sz, 0.14, 0.08, 0.14, 0, F.col('slate'), 'metal');
    F.box(0, 0.08, -0.01, 1.12, 0.53, 0.60, 0, F.col('rosewood'), 'wood');
    F.box(0, 0.61, -0.01, 1.16, 0.09, 0.62, 0, F.col('teak'), 'wood');
    for (const x of [-0.48, -0.24, 0, 0.24, 0.48]) {
      F.box(x, 0.08, -0.01, 0.042, 0.63, 0.625, 0, F.col('slate'), 'metal');
      for (let r = 0; r < 4; r++) F.ball(x, 0.15 + r * 0.13, 0.305, 0.012, F.col('brass'), 'bronze');
    }
    for (const sx of [-1, 1]) {
      const hnd = [];
      for (let i = 0; i <= 12; i++) { const a = i * F.TAU / 12; hnd.push([sx * 0.57, 0.36 + Math.sin(a) * 0.06, Math.cos(a) * 0.06]); }
      F.tube(hnd, 0.012, F.col('brass'), 'bronze', { seg: 6 });
    }
    const br = F.css(F.col('brass')), gd = F.css(F.col('gold')), sl = F.css(F.col('slate'));
    F.box(0, 0.30, 0.295, 0.42, 0.24, 0.02, 0, F.col('brass'), 'bronze');
    F.decal(0, 0.31, 0.308, 0.38, 0.22, 0, 'jj-strongbox-double-lock', function (g, W, H) {
      g.fillStyle = br; g.fillRect(0, 0, W, H);
      g.strokeStyle = gd; g.lineWidth = 3; g.strokeRect(4, 4, W - 8, H - 8);
      JIMJAM_FX.wheels(g, W, H, W * 0.5, H * 0.52, H * 0.30, gd, 2.2);
      g.fillStyle = sl;
      for (const kx of [0.22, 0.78]) {
        g.beginPath(); g.arc(W * kx, H * 0.44, 5, 0, Math.PI * 2); g.fill();
        g.fillRect(W * kx - 2.5, H * 0.44, 5, 12);
      }
    }, 'bronze');
  }
});
FURN({
  key: 'jimjam_court_dream_jali', name: 'Pierced Vellai-kal alabaster whispering jali', culture: 'jimjam', tier: 'court', type: 'screen', setting: 'indoor',
  rooms: ['shrine', 'temple', 'hall', 'court'], anchor: 'floor', clearance: { front: 0.6, back: 0.6 },
  materials: ['stone', 'gold', 'timber', 'bronze'], w: 2.1, d: 0.38, h: 2.28, variants: 1,
  build: function (F) {
    /* Cut-marble plinth, fluted rosewood piers, gilded Indo-Saracenic chhajja cornice & twin pierced alabaster whispering jali panels */
    F.box(0, 0, 0, 2.08, 0.16, 0.36, 0, F.col('marble'), 'stone');
    F.box(0, 0.16, 0, 2.00, 0.04, 0.30, 0, F.col('gold'), 'gold');
    for (const sx of [-0.96, 0, 0.96]) {
      F.box(sx, 0.20, 0, 0.12, 1.88, 0.16, 0, F.col('rosewood'), 'wood');
      F.lathe(sx, 1.96, 0, [[0.08, 0], [0.11, 0.07], [0.09, 0.12]], 0, F.col('gold'), 'gold', { nu: 12 });
    }
    F.box(0, 2.08, 0, 2.10, 0.10, 0.28, 0, F.col('gold'), 'gold');
    for (const kx of [-0.90, 0, 0.90]) F.lathe(kx, 2.18, 0, [[0.04, 0], [0.055, 0.04], [0.015, 0.10]], 0, F.col('gold'), 'gold', { nu: 10 });
    const alb = F.css(F.col('alabaster')), drk = F.css(F.col('brickDark')), gld = F.css(F.col('gold'));
    for (const sx of [-0.48, 0.48]) {
      F.box(sx, 0.20, 0, 0.82, 1.86, 0.045, 0, F.col('alabaster'), 'stone');
      for (const fz of [-1, 1]) {
        F.decal(sx, 0.24, fz * 0.026, 0.76, 1.78, fz < 0 ? Math.PI : 0, 'jj-dream-jali-lattice', function (g, W, H) {
          g.fillStyle = alb; g.fillRect(0, 0, W, H);
          /* scalloped Mughal arch head & pierced octagonal star jali */
          g.strokeStyle = gld; g.lineWidth = 4; g.strokeRect(6, 6, W - 12, H - 12);
          g.fillStyle = drk;
          for (let r = 0; r < 7; r++) for (let c = 0; c < 4; c++) {
            const cx = W * (0.17 + c * 0.22), cy = H * (0.12 + r * 0.125);
            if (Math.hypot(cx - W * 0.5, cy - H * 0.52) < W * 0.18) continue;
            g.beginPath();
            for (let k = 0; k < 8; k++) {
              const a = k * Math.PI / 4, rad = k % 2 ? W * 0.042 : W * 0.075;
              if (k === 0) g.moveTo(cx + Math.cos(a) * rad, cy + Math.sin(a) * rad);
              else g.lineTo(cx + Math.cos(a) * rad, cy + Math.sin(a) * rad);
            }
            g.closePath(); g.fill();
          }
        }, 'stone');
      }
      /* brass whispering-aperture bezel at chest height */
      F.cyl(sx, 1.16, 0, 0.11, 0.065, Math.PI / 2, F.col('brass'), 'bronze');
    }
  }
});
FURN({
  key: 'jimjam_court_armillary', name: 'Brass and emerald Kauntavan armillary sphere', culture: 'jimjam', tier: 'court', type: 'monument', setting: 'both',
  rooms: ['study', 'library', 'temple', 'hall', 'court'], anchor: 'floor', clearance: { front: 0.7, back: 0.7, left: 0.7, right: 0.7 },
  materials: ['stone', 'bronze', 'gold', 'jade'], w: 1.05, d: 1.05, h: 1.86, variants: 1,
  build: function (F) {
    /* stepped marble & gold plinth, fluted baluster column, 4 scrolled horizon brackets, graduated celestial rings & emerald Kauntavan globe */
    F.box(0, 0, 0, 0.80, 0.12, 0.80, 0, F.col('marble'), 'stone');
    F.box(0, 0.12, 0, 0.64, 0.05, 0.64, 0, F.col('gold'), 'gold');
    F.lathe(0, 0.17, 0, [[0.26, 0], [0.16, 0.14], [0.12, 0.58], [0.22, 0.72]], 0, F.col('marbleVein'), 'stone', { nu: 16, flute: { n: 12, amp: 0.03 } });
    const cy = 1.34, R = 0.41;
    for (let b = 0; b < 4; b++) {
      const a = b * F.TAU / 4;
      F.tube([[Math.cos(a) * 0.16, 0.89, Math.sin(a) * 0.16], [Math.cos(a) * 0.36, 1.06, Math.sin(a) * 0.36], [Math.cos(a) * (R + 0.06), cy, Math.sin(a) * (R + 0.06)]], 0.016, F.col('bronzeArdent'), 'bronze', { seg: 6 });
    }
    const eq = [];
    for (let i = 0; i <= 28; i++) { const a = i * F.TAU / 28; eq.push([Math.cos(a) * (R + 0.06), cy, Math.sin(a) * (R + 0.06)]); }
    F.tube(eq, 0.020, F.col('brass'), 'bronze', { seg: 6 });
    for (let m = 0; m < 4; m++) {
      const pts = [], tilt = m * 0.48, rad = m === 3 ? R * 0.72 : R;
      for (let i = 0; i <= 24; i++) {
        const a = i * F.TAU / 24, x0 = Math.cos(a) * rad, y0 = Math.sin(a) * rad;
        pts.push([x0 * Math.cos(tilt), cy + y0 * (m === 3 ? 0.82 : 1), x0 * Math.sin(tilt)]);
      }
      F.tube(pts, m === 0 ? 0.018 : 0.013, m === 0 ? F.col('gold') : F.col('brass'), m === 0 ? 'gold' : 'bronze', { seg: 6 });
    }
    F.rod(-0.24, cy - 0.36, 0, 0.24, cy + 0.47, 0, 0.012, F.col('gold'), 'gold');
    F.ball(0.24, cy + 0.47, 0, 0.032, F.col('gold'), 'gold');
    F.ball(0, cy, 0, 0.085, F.col('emerald'), 'jade');
  }
});
FURN({
  key: 'jimjam_court_map_table', name: 'Inlaid stone table of the handu land grid', culture: 'jimjam', tier: 'court', type: 'table', setting: 'indoor',
  rooms: ['study', 'library', 'hall', 'court'], anchor: 'floor', clearance: { front: 0.8, back: 0.8, left: 0.7, right: 0.7 },
  materials: ['stone', 'timber', 'bronze', 'gold', 'ceramic'], w: 2.2, d: 1.35, h: 0.88, variants: 1,
  build: function (F) {
    /* fluted rosewood legs on marble shoes, carved teak frieze, Cut-marble top inlaid with turquoise Lake, brass handu grid & gold landmarks */
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) {
      const lx = sx * 0.92, lz = sz * 0.50;
      F.box(lx, 0, lz, 0.20, 0.08, 0.20, 0, F.col('marble'), 'stone');
      F.lathe(lx, 0.08, lz, [[0.085, 0], [0.06, 0.16], [0.082, 0.38], [0.065, 0.58], [0.09, 0.62]], 0, F.col('rosewood'), 'wood', { nu: 14, flute: { n: 8, amp: 0.04 } });
    }
    F.box(0, 0.68, 0, 2.08, 0.10, 1.24, 0, F.col('teak'), 'wood');
    const tk = F.css(F.col('teak')), gd = F.css(F.col('gold')), tq = F.css(F.col('turquoise'));
    F.decal(0, 0.69, 0.624, 1.84, 0.08, 0, 'jj-handu-frieze', function (g, W, H) {
      g.fillStyle = tk; g.fillRect(0, 0, W, H);
      g.strokeStyle = gd; g.lineWidth = 2; g.strokeRect(4, 4, W - 8, H - 8);
      jjJamtokkuGrid(g, W * 0.08, H * 0.12, W * 0.84, H * 0.76, 12, 1, tq, 1.8);
    }, 'wood');
    F.box(0, 0.78, 0, 2.20, 0.065, 1.35, 0, F.col('marble'), 'stone');
    F.box(-0.38, 0.845, 0, 1.10, 0.015, 0.98, 0, F.col('turquoise'), 'ceramic');
    F.box(0.54, 0.845, 0, 0.76, 0.018, 0.98, 0, F.col('ochreWash'), 'stone');
    for (let gx = -3; gx <= 3; gx++) F.box(gx * 0.28, 0.862, 0, 0.016, 0.01, 1.08, 0, F.col('brass'), 'bronze');
    for (let gz = -2; gz <= 2; gz++) F.box(0, 0.862, gz * 0.24, 1.98, 0.01, 0.016, 0, F.col('brass'), 'bronze');
    for (const [px, pz] of [[0.42, 0.12], [0.68, -0.18], [-0.14, 0.24]]) {
      F.cone(px, 0.865, pz, 0.028, 0.015, 0, F.col('gold'), 'gold');
    }
    F.rod(-0.82, 0.868, -0.44, -0.42, 0.868, -0.36, 0.012, F.col('brass'), 'bronze');
  }
});
FURN({
  key: 'jimjam_court_gnomon_pillar', name: 'Cut-marble meridian gnomon and shadow-scale', culture: 'jimjam', tier: 'court', type: 'monument', setting: 'both',
  rooms: ['plaza', 'court', 'temple', 'rooftop'], anchor: 'floor', clearance: { front: 0.9, back: 0.9 },
  materials: ['stone', 'bronze', 'gold'], w: 1.1, d: 2.4, h: 2.65, variants: 1,
  build: function (F) {
    /* Cut-marble meridian shadow-bed with brass rule & 13 ticks, banded-brick pedestal w/ Jamtokku plaque, tapered marble obelisk & pierced gold sphere */
    F.box(0, 0, 0, 1.06, 0.16, 2.36, 0, F.col('marble'), 'stone');
    F.box(0, 0.16, 0.20, 0.36, 0.05, 1.88, 0, F.col('marbleVein'), 'stone');
    F.box(0, 0.21, 0.20, 0.03, 0.012, 1.82, 0, F.col('brass'), 'bronze');
    for (let i = 0; i < 13; i++) F.box(0, 0.21, -0.66 + i * 0.145, i % 3 === 0 ? 0.28 : 0.18, 0.012, 0.016, 0, F.col(i === 6 ? 'gold' : 'brass'), i === 6 ? 'gold' : 'bronze');
    F.box(0, 0.16, -0.82, 0.66, 0.36, 0.66, 0, F.col('brickRed'), 'stone');
    F.box(0, 0.32, -0.82, 0.68, 0.05, 0.68, 0, F.col('brickYellow'), 'stone');
    const br = F.css(F.col('brass')), gd = F.css(F.col('gold')), ik = F.css(F.col('ink'));
    F.decal(0, 0.19, -0.485, 0.46, 0.26, 0, 'jj-gnomon-ephemeris-plate', function (g, W, H) {
      g.fillStyle = br; g.fillRect(0, 0, W, H);
      g.strokeStyle = gd; g.lineWidth = 3; g.strokeRect(4, 4, W - 8, H - 8);
      jjJamtokkuGrid(g, W * 0.10, H * 0.16, W * 0.80, H * 0.68, 5, 2, ik, 2);
    }, 'bronze');
    F.frustum(0, 0.52, -0.82, 0.24, 0.14, 1.80, 0, F.col('marble'), 'stone', 8);
    F.lathe(0, 2.32, -0.82, [[0.18, 0], [0.13, 0.06], [0.16, 0.10]], 0, F.col('gold'), 'gold', { nu: 14, lobes: { n: 8, amp: 0.05 } });
    const ring = [];
    for (let i = 0; i <= 20; i++) { const a = i * F.TAU / 20; ring.push([Math.cos(a) * 0.11, 2.53 + Math.sin(a) * 0.11, -0.82]); }
    F.tube(ring, 0.016, F.col('gold'), 'gold', { seg: 6 });
    F.rod(-0.12, 2.53, -0.82, 0.12, 2.53, -0.82, 0.008, F.col('brass'), 'bronze');
  }
});
FURN({
  key: 'jimjam_court_bath_pool', name: 'Stepped brick-and-marble lotus bath basin', culture: 'jimjam', tier: 'court', type: 'fountain', setting: 'both',
  rooms: ['bath', 'court', 'garden', 'hall'], anchor: 'floor', clearance: { front: 0.9, back: 0.6, left: 0.6, right: 0.6 },
  materials: ['stone', 'glass', 'foliage', 'gold', 'bronze'], w: 2.8, d: 2.2, h: 0.68, variants: 1,
  build: function (F) {
    /* banded red/yellow brick & Cut-marble ghat tank, 4 gold kalasha corner finials, submerged steps, bronze makara spout & floating lotuses */
    for (const sx of [-1, 1]) {
      F.box(sx * 1.24, 0, 0, 0.32, 0.52, 2.20, 0, F.col('brickRed'), 'stone');
      F.box(sx * 1.24, 0.26, 0, 0.33, 0.05, 2.21, 0, F.col('brickYellow'), 'stone');
      F.box(sx * 1.24, 0.52, 0, 0.36, 0.07, 2.20, 0, F.col('marble'), 'stone');
    }
    for (const sz of [-1, 1]) {
      F.box(0, 0, sz * 0.94, 2.16, 0.52, 0.32, 0, F.col('brickRed'), 'stone');
      F.box(0, 0.26, sz * 0.94, 2.17, 0.05, 0.33, 0, F.col('brickYellow'), 'stone');
      F.box(0, 0.52, sz * 0.94, 2.80, 0.07, 0.36, 0, F.col('marble'), 'stone');
    }
    for (const sx of [-1.24, 1.24]) for (const sz of [-0.94, 0.94]) {
      F.lathe(sx, 0.59, sz, [[0.05, 0], [0.065, 0.04], [0.02, 0.085]], 0, F.col('gold'), 'gold', { nu: 12 });
    }
    F.box(0, 0.12, 0.52, 2.02, 0.14, 0.34, 0, F.col('marbleVein'), 'stone');
    F.box(0, 0.26, 0.66, 2.02, 0.10, 0.18, 0, F.col('marble'), 'stone');
    F.box(0, 0.38, 0, 2.14, 0.06, 1.54, 0, F.col('water'), 'glass');
    F.tube([[0, 0.59, -0.94], [0, 0.64, -0.82], [0, 0.52, -0.68]], 0.032, F.col('brass'), 'bronze', { seg: 8 });
    for (const [lx, lz] of [[-0.56, -0.18], [0.48, -0.12], [-0.12, 0.22]]) {
      F.cyl(lx, 0.44, lz, 0.13, 0.016, 0, F.col('turquoise'), 'leafy');
      F.lathe(lx, 0.455, lz, [[0.02, 0], [0.065, 0.035], [0.03, 0.06]], 0, F.col('silkRose'), 'leafy', { nu: 10, lobes: { n: 8, amp: 0.15 } });
    }
  }
});
FURN({
  key: 'jimjam_court_chronograph', name: 'Electric-regulated quartz astronomical chronograph', culture: 'jimjam', tier: 'court', type: 'workstation', setting: 'indoor',
  rooms: ['study', 'library', 'hall'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['timber', 'bronze', 'glass', 'emissive', 'stone', 'gold'], w: 0.96, d: 0.54, h: 1.98, variants: 1,
  build: function (F) {
    /* Cut-marble foot, rosewood regulator case, 13-hour Companion & Three-Wheels astronomical dial decal, gridiron pendulum & quartz coil */
    F.box(0, 0, -0.02, 0.94, 0.16, 0.50, 0, F.col('marble'), 'stone');
    F.box(0, 0.16, -0.04, 0.86, 1.66, 0.44, 0, F.col('rosewood'), 'wood');
    for (const sx of [-0.40, 0.40]) F.lathe(sx, 0.20, 0.18, [[0.035, 0], [0.028, 1.56], [0.04, 1.60]], 0, F.col('teakLight'), 'wood', { nu: 10 });
    /* lower pendulum chamber: quartz impulse solenoid, brass gridiron rods, bob & glass door */
    F.box(0, 0.24, 0.02, 0.24, 0.08, 0.14, 0, F.col('brass'), 'bronze');
    for (const rx of [-0.025, 0, 0.025]) F.rod(rx, 1.18, 0.02, rx + 0.04, 0.44, 0.02, 0.006, F.col('brass'), 'bronze');
    F.ell(0.04, 0.42, 0.02, 0.095, 0.095, 0.024, 0, F.col('gold'), 'gold');
    F.box(0, 0.26, 0.19, 0.64, 0.88, 0.015, 0, F.col('pearl'), 'glass');
    /* upper 13-division Jamtokku astronomical dial */
    const alb = F.css(F.col('alabaster')), brs = F.css(F.col('brass')), gld = F.css(F.col('gold')),
      idg = F.css(F.col('silkIndigo')), tq = F.css(F.col('turquoise'));
    F.decal(0, 1.22, 0.19, 0.56, 0.54, 0, 'jj-chronograph-13-dial', function (g, W, H) {
      g.fillStyle = idg; g.fillRect(0, 0, W, H);
      const cx = W * 0.5, cy = H * 0.5, R = W * 0.44;
      g.fillStyle = alb; g.beginPath(); g.arc(cx, cy, R, 0, Math.PI * 2); g.fill();
      g.strokeStyle = brs; g.lineWidth = 4; g.beginPath(); g.arc(cx, cy, R, 0, Math.PI * 2); g.stroke();
      for (let h = 0; h < 13; h++) {
        const a = -Math.PI / 2 + h * Math.PI * 2 / 13;
        g.beginPath(); g.moveTo(cx + Math.cos(a) * R * 0.78, cy + Math.sin(a) * R * 0.78);
        g.lineTo(cx + Math.cos(a) * R * 0.95, cy + Math.sin(a) * R * 0.95); g.stroke();
      }
      g.fillStyle = tq; g.beginPath(); g.arc(cx, cy, R * 0.52, 0, Math.PI * 2); g.fill();
      JIMJAM_FX.wheels(g, W, H, cx, cy, R * 0.36, gld, 2.2);
      g.strokeStyle = idg; g.lineWidth = 3;
      g.beginPath(); g.moveTo(cx, cy); g.lineTo(cx + R * 0.62, cy - R * 0.28); g.stroke();
    }, 'stone');
    F.box(0, 1.82, -0.02, 0.96, 0.09, 0.52, 0, F.col('teak'), 'wood');
    F.ball(0, 1.935, -0.02, 0.042, F.col('electricWarm'), 'glow');
    F.lamp(0, 1.90, 0.18, 0.55, 4);
  }
});
FURN({
  key: 'jimjam_court_telescope', name: "The Raja's Eye brass and emerald refractor", culture: 'jimjam', tier: 'court', type: 'monument', setting: 'indoor',
  rooms: ['study', 'library', 'rooftop'], anchor: 'floor', clearance: { front: 1.2, back: 1.2, left: 1.0, right: 1.0 },
  materials: ['stone', 'bronze', 'gold', 'jade'], w: 1.8, d: 2.35, h: 2.38, variants: 1,
  build: function (F) {
    /* stepped Cut-marble pier, octagonal Ardent-bronze equatorial mount, fork cradle, graduated gold setting circles, counterweight & emerald doublet refractor */
    F.cyl(0, 0, 0, 0.66, 0.14, 0, F.col('marble'), 'stone');
    F.cyl(0, 0.14, 0, 0.54, 0.06, 0, F.col('marbleVein'), 'stone');
    F.frustum(0, 0.20, 0, 0.40, 0.25, 1.04, 0, F.col('bronzeArdent'), 'bronze', 8);
    const ra = [];
    for (let i = 0; i <= 20; i++) { const a = i * F.TAU / 20; ra.push([Math.cos(a) * 0.32, 1.25, Math.sin(a) * 0.32]); }
    F.tube(ra, 0.016, F.col('gold'), 'gold', { seg: 6 });
    for (const sx of [-0.23, 0.23]) F.box(sx, 1.24, 0, 0.09, 0.48, 0.28, 0, F.col('bronzeArdent'), 'bronze');
    const dec = [];
    for (let i = 0; i <= 20; i++) { const a = i * F.TAU / 20; dec.push([0.28, 1.56 + Math.sin(a) * 0.26, Math.cos(a) * 0.26]); }
    F.tube(dec, 0.015, F.col('gold'), 'gold', { seg: 6 });
    /* counterweight shaft & Ardent-bronze disc weight */
    F.rod(0, 1.56, 0, -0.58, 1.18, 0, 0.022, F.col('brass'), 'bronze');
    F.rod(-0.46, 1.26, 0, -0.38, 1.31, 0, 0.11, F.col('bronzeArdent'), 'bronze');
    /* main brass optical tube, tube cradle rings, micrometer eyepiece, gold finder scope & emerald objective lens */
    F.rod(0, 1.12, -1.00, 0, 2.22, 0.96, 0.135, F.col('brass'), 'bronze');
    F.rod(0, 2.08, 0.71, 0, 2.25, 1.01, 0.15, F.col('bronzeArdent'), 'bronze');
    F.rod(0, 1.12, -1.00, 0, 1.04, -1.12, 0.055, F.col('gold'), 'gold');
    for (const [ty, tz] of [[1.44, -0.43], [1.72, 0.07]]) F.rod(0, ty - 0.02, tz - 0.035, 0, ty + 0.02, tz + 0.035, 0.152, F.col('gold'), 'gold');
    F.rod(0.18, 1.32, -0.68, 0.18, 1.92, 0.42, 0.032, F.col('gold'), 'gold');
    F.ball(0, 2.24, 1.00, 0.125, F.col('emerald'), 'jade');
  }
});
FURN({
  key: 'jimjam_court_bell_wheel', name: '13-hour Companion bronze gong-wheel and clepsydra', culture: 'jimjam', tier: 'court', type: 'monument', setting: 'indoor',
  rooms: ['temple', 'hall', 'court'], anchor: 'floor', clearance: { front: 1.0, back: 0.8 },
  materials: ['stone', 'timber', 'bronze', 'gold', 'glass'], w: 1.95, d: 1.15, h: 2.48, variants: 1,
  build: function (F) {
    /* Cut-marble plinth, carved teak temple standards with lotus corbels, 13-spoked bronze wheel of 13 tuned bells & brass clepsydra float-clock */
    F.box(0, 0, 0, 1.92, 0.18, 1.12, 0, F.col('marble'), 'stone');
    for (const sx of [-0.68, 0.68]) {
      F.box(sx, 0.18, -0.04, 0.14, 2.10, 0.22, 0, F.col('teak'), 'wood');
      F.beam(sx, 0.18, 0.32, sx, 0.66, 0.04, 0.09, 0.09, F.col('rosewood'), 'wood');
      F.lathe(sx, 2.16, -0.04, [[0.10, 0], [0.14, 0.08], [0.11, 0.12]], 0, F.col('gold'), 'gold', { nu: 12 });
    }
    F.box(0, 2.28, -0.04, 1.68, 0.14, 0.28, 0, F.col('rosewood'), 'wood');
    F.lathe(0, 2.42, -0.04, [[0.05, 0], [0.06, 0.03], [0.015, 0.06]], 0, F.col('gold'), 'gold', { nu: 10 });
    const cy = 1.42, R = 0.56, ring = [], inner = [];
    for (let i = 0; i <= 26; i++) {
      const a = i * F.TAU / 26;
      ring.push([Math.cos(a) * R, cy + Math.sin(a) * R, -0.04]);
      inner.push([Math.cos(a) * 0.22, cy + Math.sin(a) * 0.22, -0.04]);
    }
    F.tube(ring, 0.030, F.col('bronzeArdent'), 'bronze', { seg: 8 });
    F.tube(inner, 0.016, F.col('gold'), 'gold', { seg: 6 });
    F.cyl(0, cy, -0.04, 0.09, 0.14, Math.PI / 2, F.col('gold'), 'gold');
    for (let k = 0; k < 13; k++) {
      const a = k * F.TAU / 13, x = Math.cos(a) * R, y = cy + Math.sin(a) * R;
      F.rod(0, cy, -0.04, x, y, -0.04, 0.011, F.col('brass'), 'bronze');
      F.lathe(x, y - 0.09, 0.05, [[0.052, 0], [0.04, 0.05], [0.018, 0.09]], 0, F.col('gold'), 'gold', { nu: 10 });
    }
    /* fluted brass clepsydra water-vessel & float rack driving the escapement */
    F.lathe(0.66, 0.18, 0.30, [[0.18, 0], [0.23, 0.18], [0.21, 0.46], [0.24, 0.54]], 0, F.col('brass'), 'bronze', { nu: 16, flute: { n: 12, amp: 0.03 } });
    F.cyl(0.66, 0.68, 0.30, 0.20, 0.025, 0, F.col('water'), 'glass');
    F.rod(0.66, 0.68, 0.30, 0.56, 1.42, 0.02, 0.010, F.col('gold'), 'gold');
  }
});
FURN({
  key: 'jimjam_heretic_wheel_81', name: '81-count heresy wheel and hooded Second-Fire lamp', culture: 'jimjam', tier: 'common', type: 'shrine', setting: 'indoor',
  rooms: ['shrine', 'study', 'store'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['stone', 'timber', 'bronze', 'emissive', 'cloth'], w: 1.55, d: 0.72, h: 1.88, variants: 1,
  build: function (F) {
    /* dark clinker-brick plinth, mortised teak frame w/ red veil cloth, 9x9 (81-count) concentric bronze heresy wheel & hooded Second-Fire lamp */
    F.box(0, 0, 0, 1.52, 0.18, 0.68, 0, F.col('brickDark'), 'stone');
    for (const sx of [-0.58, 0.58]) F.box(sx, 0.18, -0.06, 0.10, 1.52, 0.12, 0, F.col('teak'), 'wood');
    F.box(0, 1.66, -0.06, 1.32, 0.08, 0.16, 0, F.col('teak'), 'wood');
    F.box(0, 0.24, -0.14, 1.04, 1.38, 0.02, 0, F.col('canvasRed'), 'cloth');
    const red = F.css(F.col('canvasRed')), brs = F.css(F.col('brass')), ink = F.css(F.col('ink'));
    F.decal(0, 0.30, -0.125, 0.92, 0.34, 0, 'jj-heretic-81-cipher', function (g, W, H) {
      g.fillStyle = red; g.fillRect(0, 0, W, H);
      jjJamtokkuGrid(g, W * 0.06, H * 0.12, W * 0.88, H * 0.76, 9, 3, brs, 1.8);
      g.strokeStyle = ink; g.lineWidth = 2; g.strokeRect(3, 3, W - 6, H - 6);
    }, 'cloth');
    const cy = 1.12;
    for (const [R, col, w] of [[0.51, 'brass', 0.022], [0.35, 'bronzeArdent', 0.016], [0.19, 'brass', 0.014]]) {
      const pts = [];
      for (let i = 0; i <= 27; i++) { const a = i * F.TAU / 27; pts.push([Math.cos(a) * R, cy + Math.sin(a) * R, -0.02]); }
      F.tube(pts, w, F.col(col), 'bronze', { seg: 6 });
    }
    for (let k = 0; k < 9; k++) {
      const a = k * F.TAU / 9;
      F.rod(0, cy, -0.02, Math.cos(a) * 0.51, cy + Math.sin(a) * 0.51, -0.02, 0.010, F.col('brass'), 'bronze');
    }
    for (let n = 0; n < 27; n++) {
      const a = n * F.TAU / 27;
      F.ball(Math.cos(a) * 0.51, cy + Math.sin(a) * 0.51, 0.008, 0.014, F.col('bronzeArdent'), 'bronze');
    }
    /* hooded clinker-brick Second-Fire oil lamp */
    F.lathe(0.46, 0.18, 0.16, [[0.13, 0], [0.15, 0.14], [0.10, 0.34], [0.12, 0.40]], 0, F.col('brickDark'), 'stone', { nu: 12 });
    F.cone(0.46, 0.58, 0.16, 0.045, 0.12, 0, F.col('ember'), 'glow');
    F.lamp(0.46, 0.62, 0.18, 0.45, 3);
  }
});
FURN({
  key: 'jimjam_republic_collimator', name: 'Iron Republic Guild battery collimator bench', culture: 'jimjam', tier: 'court', type: 'workstation', setting: 'indoor',
  rooms: ['study', 'library', 'workshop'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['timber', 'metal', 'bronze', 'emissive', 'cloth', 'glass'], w: 1.75, d: 0.82, h: 1.42, variants: 1,
  build: function (F) {
    /* riveted slate-iron Guild leg frames, teak worktop, 2 lead-acid accumulator cells w/ braided bus cables, optical collimator rail & voltmeter decal */
    for (const sx of [-1, 1]) {
      for (const sz of [-1, 1]) F.box(sx * 0.78, 0, sz * 0.34, 0.075, 0.78, 0.075, 0, F.col('slate'), 'metal');
      F.box(sx * 0.78, 0.16, 0, 0.06, 0.05, 0.62, 0, F.col('slate'), 'metal');
    }
    F.box(0, 0.16, -0.26, 1.50, 0.05, 0.05, 0, F.col('slate'), 'metal');
    F.box(0, 0.78, 0, 1.74, 0.06, 0.80, 0, F.col('teak'), 'wood');
    for (const bx of [-0.52, -0.20]) {
      F.box(bx, 0.18, -0.06, 0.24, 0.32, 0.34, 0, F.col('slate'), 'metal');
      for (const tz of [-0.08, 0.08]) F.cyl(bx, 0.50, -0.06 + tz, 0.024, 0.045, 0, F.col('brass'), 'bronze');
    }
    F.tube([[-0.52, 0.54, 0.02], [-0.36, 0.60, 0.02], [-0.20, 0.54, 0.02], [-0.64, 0.72, -0.08], [-0.66, 1.06, -0.10]], 0.011, F.col('brass'), 'bronze', { seg: 6 });
    /* machined optical rail, 3 adjustable brass lens carriers, glowing arc-lamp house & voltmeter instrument box */
    F.box(-0.18, 0.84, -0.10, 1.12, 0.055, 0.16, 0, F.col('slate'), 'metal');
    F.rod(-0.68, 1.14, -0.10, 0.34, 1.14, -0.10, 0.052, F.col('brass'), 'bronze');
    for (const lx of [-0.52, -0.16, 0.20]) {
      F.box(lx, 0.895, -0.10, 0.055, 0.22, 0.10, 0, F.col('brass'), 'bronze');
      F.cyl(lx, 1.14, -0.10, 0.064, 0.025, Math.PI / 2, F.col('bronzeArdent'), 'bronze');
    }
    F.ell(0.34, 1.14, -0.10, 0.015, 0.05, 0.05, 0, F.col('pearl'), 'glass');
    F.ball(-0.70, 1.14, -0.10, 0.046, F.col('electricWarm'), 'glow');
    F.box(0.56, 0.84, -0.18, 0.32, 0.24, 0.18, 0, F.col('slate'), 'metal');
    const sl = F.css(F.col('slate')), cr = F.css(F.col('cotton')), rd = F.css(F.col('canvasRed'));
    F.decal(0.56, 0.87, -0.085, 0.26, 0.18, 0, 'jj-republic-voltmeter', function (g, W, H) {
      g.fillStyle = sl; g.fillRect(0, 0, W, H);
      g.fillStyle = cr; g.beginPath(); g.arc(W * 0.5, H * 0.78, W * 0.38, Math.PI, 0); g.closePath(); g.fill();
      g.strokeStyle = rd; g.lineWidth = 2.5; g.beginPath(); g.moveTo(W * 0.5, H * 0.78); g.lineTo(W * 0.68, H * 0.34); g.stroke();
    }, 'metal');
    F.box(0.54, 0.84, 0.16, 0.38, 0.05, 0.28, 0.08, F.col('canvasRed'), 'cloth');
    F.lamp(-0.70, 1.16, -0.08, 0.65, 5);
  }
});
