/* ======================================================================
   Fellgang furniture: the Tungangs' highland branch on the rim's fells (biomes/riftrim/PLAN.md section 6; LORE.md 6.1
   and 6.20; kits/yeti/PLAN.md section 11, 2026-10-26). A more primitive, militaristic, "punk" Tungang: the union lapsed
   into wildcat bands under a big man (bigun), herding, hunting and raiding Dalab's supply trains. The same salvage of the
   Line gone raw: plate and pipe hammered into shape, bolts left proud, spikes on every edge, hide and fell-beast fur over
   scrap, bone and horn, war trophies (skulls, a Labber's helmet, a Lizard's scale), and slogans painted on plate, half
   remembered. They live in the light, so fire and tallow, not glow-cap. The poor tier is a band's camp under the cave
   mouths, the common a hold, the court the bigun's hall with its seat, trophy wall, feasting board, war standard and the
   band's own rulebook kept by rite.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('fellgang', { name: 'Fellgangs', pack: null, influences: 'the Tungangs gone wild; punk and warband; the fells\' herders and raiders',
  materials: 'raw scrap plate and pipe, proud bolts and spikes, hide and fell-beast fur, bone and horn, war trophies, tallow, fell stone',
  palette: {
    scrap: 0x6e6a62, scrapDark: 0x46443e, rust: 0x8a4a2a, rustBlack: 0x3a2a20, bolt: 0x9a9890, spike: 0xb4b0a6,
    hide: 0xb89a72, hideDark: 0x7a5a3a, fur: 0x5a4a3a, furPale: 0xc8b89a, furBlack: 0x2a2420, woolDun: 0xa8946e,
    bone: 0xe0d4b8, boneOld: 0xc4b48e, horn: 0x4a3e30, timberGrey: 0x7e7466, timberBlack: 0x3e362e,
    paintWhite: 0xd8d0bc, bloodRed: 0x7a1e18, ochre: 0xb07a3a, soot: 0x1e1c1a, stone: 0x7a7670, stoneDark: 0x58544e,
    flame: 0xffa040, ember: 0xd9762c, waxBone: 0xe8dcb4, meat: 0x8a3a30, labberGreen: 0x5a7a4a, lizardScale: 0x4a5a3a,
    /* the pueblo's (2026-11-11, Wildcat and Barricade): fired clay, the bell-seed meal, mist-frill felt, ivory */
    clay: 0x9a6a46, clayDark: 0x6e4a32, seed: 0xc8a050, meal: 0xd8c8a0, felt: 0x8a7a64, feltRed: 0x8a3a2a, ivory: 0xe8dcc0,
    /* Copper-Glacier cold-smiths, Blakhed Icegarth & Kradz cavers (Tier 4, 2026-11-29) */
    copperCold: 0xc46e3c, malachite: 0x2f8e68, azurite: 0x285a9e, glacierIce: 0xc8e8f4, coalMoss: 0x283028,
    enamelWhite: 0xeae6dc, signOchre: 0xd48c28, kradzCyan: 0x64eed8
  } });
/* END PALETTE */

/* ---------------------------------------------------------------- poor: a band's camp under the cave mouth */
FURN({
  key: 'fellgang_poor_fur_bed', name: 'Fur heap on a plate pallet', culture: 'fellgang', tier: 'poor', type: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'barracks', 'living', 'dormitory'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['metal', 'hide'], w: 2.0, d: 1.1, h: 0.42, variants: 2, variantNames: ['one sleeper', 'two, head to foot'],
  variantDims: [{ w: 2.0, d: 1.1, h: 0.42 }, { w: 2.0, d: 1.7, h: 0.42 }],
  build: function (F) {
    const D = (F.variant | 0) === 1 ? 1.7 : 1.1;
    F.box(0, 0, 0, 1.9, 0.12, D - 0.1, 0, F.col('scrapDark'), 'metal');                              /* a door of plate off its hinges */
    F.box(0, 0.12, 0, 1.86, 0.08, D - 0.14, 0, F.col('hideDark'), 'leather');
    F.box(0.1, 0.2, 0.02, 1.7, 0.08, D - 0.2, 0, F.pick(['fur', 'furBlack', 'woolDun']), 'fur');
    F.bolster(-0.7, 0.32, 0, D * 0.7, 0.09, F.TAU / 4, F.col('furPale'), 'fur');                    /* the rolled pelt for a pillow */
    F.blob(0.5, 0.3, D * 0.2, 0.3, 0.12, 0.5, F.col('fur'), 'fur');                                  /* a thrown-back pelt */
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) F.ball(sx * 0.9, 0.12, sz * (D / 2 - 0.08), 0.02, F.col('bolt'), 'metal');
  }
});
FURN({
  key: 'fellgang_poor_stool', name: 'Hub stool', culture: 'fellgang', tier: 'poor', type: 'chair', setting: 'both',
  rooms: ['living', 'barracks', 'yard', 'workshop', 'kitchen'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['metal', 'rustSteel', 'hide', 'bone'], w: 0.5, d: 0.5, h: 0.5, variants: 2, variantNames: ['three pipe legs', 'three bone legs'],
  build: function (F) {
    const bone = (F.variant | 0) === 1;
    for (let i = 0; i < 3; i++) { const a = i * F.TAU / 3 + 0.3;
      F.rod(Math.cos(a) * 0.2, 0, Math.sin(a) * 0.2, Math.cos(a) * 0.12, 0.4, Math.sin(a) * 0.12, bone ? 0.025 : 0.02, F.col(bone ? 'boneOld' : 'scrap'), bone ? 'bone' : 'metal');
      if (bone) F.ball(Math.cos(a) * 0.2, 0.02, Math.sin(a) * 0.2, 0.035, F.col('boneOld'), 'bone'); }      /* the knuckle ends */
    F.cyl(0, 0.4, 0, 0.2, 0.05, 0, F.col('rust'), 'rust');                                            /* a wheel hub off the Line */
    F.cyl(0, 0.45, 0, 0.17, 0.04, 0, F.col('hide'), 'hide');
    for (let i = 0; i < 6; i++) { const a = i * F.TAU / 6; F.ball(Math.cos(a) * 0.185, 0.45, Math.sin(a) * 0.185, 0.016, F.col('bolt'), 'metal'); }
  }
});
FURN({
  key: 'fellgang_poor_fire_ring', name: 'Fire ring with its spit', culture: 'fellgang', tier: 'poor', type: 'stove', setting: 'both',
  rooms: ['yard', 'living', 'kitchen', 'barracks'], anchor: 'floor', clearance: { front: 0.8, back: 0.8, left: 0.6, right: 0.6 },
  materials: ['stone', 'metal', 'emissive', 'food', 'timber'], w: 1.4, d: 1.1, h: 0.9, variants: 1,
  build: function (F) {
    for (let i = 0; i < 10; i++) { const a = i * F.TAU / 10, s = F.rr(0.09, 0.13);
      F.blob(Math.cos(a) * 0.42, s * 0.4, Math.sin(a) * 0.36, s, s * 0.8, a, F.col(i % 3 ? 'stone' : 'stoneDark'), 'stone'); }
    F.cyl(0, 0, 0, 0.3, 0.03, 0, F.col('soot'), 'stone');
    for (let i = 0; i < 4; i++) { const a = i * 1.7; F.rod(Math.cos(a) * 0.2, 0.03, Math.sin(a) * 0.2, -Math.cos(a) * 0.05, 0.12, -Math.sin(a) * 0.05, 0.03, F.col('timberBlack'), 'wood'); }
    F.cone(0, 0.04, 0, 0.16, 0.24, 0, F.col('flame'), 'glow'); F.cyl(0, 0.03, 0, 0.2, 0.03, 0, F.col('ember'), 'glow');
    for (const sx of [-1, 1]) { F.rod(sx * 0.6, 0, -0.06, sx * 0.6, 0.72, 0, 0.022, F.col('scrap'), 'metal'); F.rod(sx * 0.6, 0, 0.06, sx * 0.6, 0.72, 0, 0.022, F.col('scrap'), 'metal'); }
    F.rod(-0.66, 0.7, 0, 0.66, 0.7, 0, 0.018, F.col('bolt'), 'metal');                                /* the spit, a length of rail rod */
    F.ell(0, 0.62, 0, 0.22, 0.1, 0.11, 0, F.col('meat'), 'food');                                      /* a haunch turning */
    F.box(-0.66, 0.7, 0, 0.02, 0.16, 0.14, 0, F.col('scrapDark'), 'metal');                           /* the crank */
  }
});
FURN({
  key: 'fellgang_poor_meat_rack', name: 'Drying rack of meat and hides', culture: 'fellgang', tier: 'poor', type: 'rack', setting: 'outdoor',
  rooms: ['yard', 'kitchen', 'store'], anchor: 'floor', clearance: { front: 0.6, back: 0.6 },
  materials: ['timber', 'metal', 'food', 'hide'], w: 1.8, d: 0.6, h: 1.8, variants: 1,
  build: function (F) {
    for (const sx of [-1, 1]) { F.rod(sx * 0.85, 0, -0.26, sx * 0.85, 1.75, 0, 0.025, F.col('timberGrey'), 'wood');
      F.rod(sx * 0.85, 0, 0.26, sx * 0.85, 1.75, 0, 0.025, F.col('timberGrey'), 'wood'); }
    F.rod(-0.88, 1.7, 0, 0.88, 1.7, 0, 0.022, F.col('scrap'), 'metal');                               /* a pipe for the ridge */
    F.rod(-0.82, 1.3, 0, 0.82, 1.3, 0, 0.018, F.col('timberGrey'), 'wood');
    for (let i = 0; i < 7; i++) { const x = -0.66 + i * 0.22, L = F.rr(0.25, 0.45);
      F.box(x, 1.7 - L, 0, 0.06, L, 0.012, 0, F.col(i % 2 ? 'meat' : 'bloodRed'), 'food'); }        /* strips of meat */
    F.box(-0.3, 0.5, 0.02, 0.8, 0.8, 0.012, 0.05, F.col('hide'), 'hide');                            /* a hide drying */
    F.box(0.45, 0.6, 0.02, 0.5, 0.7, 0.012, -0.08, F.col('hideDark'), 'hide');
  }
});
FURN({
  key: 'fellgang_poor_hide_sacks', name: 'Hide sacks', culture: 'fellgang', tier: 'poor', type: 'storage', setting: 'both',
  rooms: ['store', 'living', 'yard', 'barracks'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['hide', 'rope'], w: 0.9, d: 0.6, h: 0.7, variants: 1,
  build: function (F) {
    F.ell(-0.2, 0.3, 0, 0.24, 0.3, 0.22, 0, F.col('hide'), 'leather');
    F.cyl(-0.2, 0.55, 0, 0.1, 0.12, 0, F.col('hideDark'), 'leather'); F.cyl(-0.2, 0.6, 0, 0.11, 0.025, 0, F.col('timberBlack'), 'rope');
    F.ell(0.25, 0.22, 0.04, 0.2, 0.22, 0.2, 0.4, F.col('hideDark'), 'leather');
    F.cyl(0.25, 0.4, 0.04, 0.08, 0.1, 0, F.col('hide'), 'leather'); F.cyl(0.25, 0.44, 0.04, 0.09, 0.025, 0, F.col('timberBlack'), 'rope');
    F.box(-0.2, 0.25, 0.215, 0.14, 0.14, 0.01, 0, F.col('paintWhite'), 'leather');                   /* the band's mark, daubed */
  }
});
FURN({
  key: 'fellgang_poor_tallow_lamp', name: 'Tallow lamp in a helmet shell', culture: 'fellgang', tier: 'poor', type: 'lamp', setting: 'indoor',
  rooms: ['living', 'bedroom', 'barracks', 'hall', 'shrine'], anchor: 'surface', clearance: {},
  materials: ['metal', 'food', 'emissive'], w: 0.3, d: 0.3, h: 0.24, variants: 1,
  build: function (F) {
    F.cyl(0, 0, 0, 0.08, 0.03, 0, F.col('scrapDark'), 'metal');                                        /* the foot, a pipe collar */
    F.frustum(0, 0.03, 0, 0.09, 0.14, 0.08, 0, F.col('rust'), 'metal', 12);                            /* the upturned helmet */
    F.cyl(0, 0.1, 0, 0.13, 0.012, 0, F.col('waxBone'), 'food');                                         /* the tallow */
    F.rod(0.02, 0.1, 0, 0.03, 0.15, 0, 0.005, F.col('soot'), 'metal');
    F.cone(0.03, 0.15, 0, 0.022, 0.08, 0, F.col('flame'), 'glow');
  }
});
FURN({
  key: 'fellgang_poor_windbreak', name: 'Hide windbreak on a scrap frame', culture: 'fellgang', tier: 'poor', type: 'screen', setting: 'both',
  rooms: ['yard', 'living', 'barracks', 'bedroom'], anchor: 'floor', clearance: { front: 0.3, back: 0.3 },
  materials: ['metal', 'hide', 'rope'], w: 2.0, d: 0.3, h: 1.6, variants: 1,
  build: function (F) {
    for (let p = 0; p < 2; p++) { const x = -0.5 + p * 1.0, ry = (p ? -1 : 1) * 0.2;
      for (const sx of [-1, 1]) F.rod(x + sx * 0.46 * Math.cos(ry), 0, -sx * 0.46 * Math.sin(ry), x + sx * 0.46 * Math.cos(ry), 1.55, -sx * 0.46 * Math.sin(ry), 0.02, F.col('scrap'), 'metal');
      F.box(x, 0.15, 0, 0.88, 1.35, 0.012, ry, F.col(p ? 'hideDark' : 'hide'), 'hide');
      for (let k = 0; k < 4; k++) F.box(x, 0.3 + k * 0.38, 0.0, 0.94, 0.012, 0.03, ry, F.col('timberBlack'), 'rope'); }   /* the lacing */
  }
});

/* ---------------------------------------------------------------- common: a band's hold */
FURN({
  key: 'fellgang_common_plate_table', name: 'Plate table on bolted legs', culture: 'fellgang', tier: 'common', type: 'table', setting: 'indoor',
  rooms: ['hall', 'living', 'kitchen', 'barracks', 'tavern'], anchor: 'floor', clearance: { front: 0.7, back: 0.7 },
  materials: ['metal', 'rustSteel', 'bone', 'food'], w: 1.6, d: 0.8, h: 0.9, variants: 1,
  build: function (F) {
    F.box(0, 0.68, 0, 1.6, 0.05, 0.8, 0, F.col('rust'), 'rust');
    F.box(-0.3, 0.73, -0.1, 0.7, 0.008, 0.5, 0.05, F.col('scrap'), 'metal');                          /* a patch plate, bolted over a hole */
    for (let i = 0; i < 6; i++) F.ball(-0.62 + i * 0.25, 0.7, 0.4, 0.016, F.col('bolt'), 'metal');
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) { F.rod(sx * 0.68, 0, sz * 0.32, sx * 0.7, 0.68, sz * 0.34, 0.03, F.col('scrapDark'), 'metal');
      F.cone(sx * 0.7, 0.73, sz * 0.34, 0.025, 0.14, 0, F.col('spike'), 'metal'); }                 /* a spike on every corner */
    F.ell(0.2, 0.76, 0.05, 0.15, 0.04, 0.1, 0.3, F.col('meat'), 'food');
    F.rod(0.45, 0.74, -0.1, 0.62, 0.74, 0.1, 0.02, F.col('bone'), 'bone');                            /* a gnawed bone */
    F.frustum(-0.5, 0.73, 0.15, 0.04, 0.06, 0.14, 0, F.col('horn'), 'bone', 8);                         /* a drinking horn's cup */
  }
});
FURN({
  key: 'fellgang_common_bench', name: 'Spiked bench', culture: 'fellgang', tier: 'common', type: 'bench', setting: 'both',
  rooms: ['hall', 'barracks', 'yard', 'living', 'tavern'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['metal', 'hide'], w: 1.8, d: 0.45, h: 0.62, variants: 1,
  build: function (F) {
    F.box(0, 0.38, 0, 1.8, 0.05, 0.42, 0, F.col('scrap'), 'metal');
    F.box(0, 0.43, 0, 1.6, 0.04, 0.38, 0, F.col('hide'), 'hide');
    for (const sx of [-1, 1]) { F.box(sx * 0.75, 0, 0, 0.08, 0.38, 0.38, 0, F.col('scrapDark'), 'metal');
      F.cone(sx * 0.86, 0.38, 0, 0.03, 0.24, 0, F.col('spike'), 'metal');
      for (const y of [0.1, 0.28]) F.ball(sx * 0.795, y, 0.12, 0.016, F.col('bolt'), 'metal'); }
  }
});
FURN({
  key: 'fellgang_common_trophy_pole', name: 'Trophy pole', culture: 'fellgang', tier: 'common', type: 'monument', setting: 'both',
  rooms: ['yard', 'hall', 'street', 'plaza', 'barracks'], anchor: 'floor', clearance: { front: 0.6, back: 0.6, left: 0.4, right: 0.4 },
  materials: ['metal', 'bone', 'stone', 'hide'], w: 0.9, d: 0.7, h: 2.6, variants: 2, variantNames: ['beast skulls', "a Labber's helmet and a Lizard's scale"],
  build: function (F) {
    const v = F.variant | 0;
    for (let i = 0; i < 5; i++) { const a = i * F.TAU / 5; F.blob(Math.cos(a) * 0.2, 0.07, Math.sin(a) * 0.18, 0.1, 0.14, a, F.col('stone'), 'stone'); }   /* the cairn it stands in */
    F.rod(0, 0, 0, 0, 2.3, 0, 0.04, F.col('scrap'), 'metal');
    F.rod(-0.35, 1.9, 0, 0.35, 1.9, 0, 0.025, F.col('scrap'), 'metal');                                /* the crossbar */
    F.cone(0, 2.3, 0, 0.035, 0.28, 0, F.col('spike'), 'metal');
    F.ball(0, 2.15, 0.02, 0.1, F.col('bone'), 'bone'); F.ell(0, 2.12, 0.1, 0.05, 0.05, 0.08, 0, F.col('boneOld'), 'bone');   /* the topmost skull */
    for (const sx of [-1, 1]) F.box(sx * 0.035, 2.17, 0.1, 0.03, 0.03, 0.01, 0, F.col('soot'), 'bone');
    if (v === 0) {
      for (const sx of [-1, 1]) { F.ell(sx * 0.3, 1.74, 0.04, 0.07, 0.1, 0.1, 0, F.col('bone'), 'bone');      /* beasts' skulls hung from the bar */
        F.rod(sx * 0.3, 1.82, 0, sx * 0.42, 1.98, -0.02, 0.022, F.col('horn'), 'bone'); F.rod(sx * 0.3, 1.82, 0, sx * 0.18, 1.98, -0.02, 0.022, F.col('horn'), 'bone'); }
      F.ell(0, 1.3, 0.05, 0.08, 0.11, 0.12, 0, F.col('boneOld'), 'bone');
    } else {
      F.dome(-0.3, 1.66, 0.0, 0.13, 0.12, 0, F.col('labberGreen'), 'metal');                         /* a Labber's helmet */
      F.box(-0.3, 1.64, 0.0, 0.27, 0.03, 0.27, 0, F.col('scrapDark'), 'metal');
      for (let k = 0; k < 3; k++) F.box(0.3, 1.5 + k * 0.1, 0.01, 0.2 - k * 0.04, 0.09, 0.02, 0, F.shade('lizardScale', k * 0.08), 'hide');   /* a Lizard's scale plates */
      F.box(0, 1.1, 0.05, 0.3, 0.4, 0.012, 0, F.col('hide'), 'hide');
    }
    F.box(0, 0.7, 0.045, 0.2, 0.3, 0.01, 0, F.col('bloodRed'), 'metal');                             /* the band's mark */
  }
});
FURN({
  key: 'fellgang_common_slogan_plate', name: 'Stencil clan-mark plate', culture: 'fellgang', tier: 'common', type: 'art', setting: 'both',
  rooms: ['hall', 'barracks', 'yard', 'street', 'living'], anchor: 'wall', clearance: { front: 0.4 },
  materials: ['rustSteel', 'metal'], w: 1.3, d: 0.06, h: 0.7, variants: 2, variantNames: ['barred-wheel mark', 'horned-chevron tally'],
  build: function (F) {
    const v = F.variant | 0;
    F.box(0, 0, -0.025, 1.3, 0.7, 0.02, 0, F.col('rust'), 'rust');
    F.box(0, 0.66, -0.018, 1.3, 0.04, 0.028, 0, F.col('scrapDark'), 'metal');
    F.box(0, 0, -0.018, 1.3, 0.04, 0.028, 0, F.col('scrapDark'), 'metal');
    for (const [x, y] of [[-0.6, 0.62], [0.6, 0.62], [-0.6, 0.08], [0.6, 0.08], [0, 0.65]]) F.ball(x, y, -0.008, 0.02, F.col('bolt'), 'metal');
    const white = F.css(F.col('paintWhite')), red = F.css(F.col('bloodRed')), soot = F.css(F.col('soot')), rust = F.css(F.col('rust')), och = F.css(F.col('signOchre'));
    F.decal(0, 0.05, -0.012, 1.2, 0.60, 0, 'fellgang-slogan-' + v, function (g, W, H) {
      const r = FK.paintRng(29 + v);
      g.fillStyle = rust; g.fillRect(0, 0, W, H);
      g.fillStyle = soot; for (let i = 0; i < 10; i++) g.fillRect(r() * W, r() * H, W * (0.04 + r() * 0.1), H * (0.02 + r() * 0.08));
      /* Canonical Tungang / Fellgang angular stencil runes, barred wheel & toll-slash tallies (zero English words!) */
      g.strokeStyle = v ? och : red; g.lineWidth = Math.max(4, H * 0.055);
      g.strokeRect(W * 0.04, H * 0.08, W * 0.92, H * 0.84);
      const cx = W * 0.22, cy = H * 0.50, R = H * 0.28;
      g.strokeStyle = v ? white : red; g.lineWidth = Math.max(4, H * 0.06);
      g.beginPath(); g.arc(cx, cy, R, 0, Math.PI * 2); g.stroke();
      g.beginPath(); g.moveTo(cx - R * 0.85, cy - R * 0.85); g.lineTo(cx + R * 0.85, cy + R * 0.85); g.stroke();
      for (let s = 0; s < 4; s++) { const a = s * Math.PI / 2; g.beginPath(); g.moveTo(cx, cy); g.lineTo(cx + Math.cos(a) * R, cy + Math.sin(a) * R); g.stroke(); }
      /* Angular Tungang rune strokes across right field */
      const runes = v ? [1, 3, 0, 2, 4, 1] : [2, 0, 4, 1, 3, 2];
      g.strokeStyle = v ? white : och; g.lineWidth = Math.max(4, H * 0.052);
      for (let i = 0; i < runes.length; i++) {
        const rx = W * (0.40 + i * 0.09), ry = H * 0.20, rw = W * 0.065, rh = H * 0.34, k = runes[i];
        g.beginPath();
        if (k === 0) { g.moveTo(rx, ry + rh); g.lineTo(rx, ry); g.lineTo(rx + rw, ry + rh * 0.45); g.lineTo(rx, ry + rh * 0.65); }
        else if (k === 1) { g.moveTo(rx, ry); g.lineTo(rx + rw, ry + rh); g.moveTo(rx + rw, ry); g.lineTo(rx, ry + rh); }
        else if (k === 2) { g.moveTo(rx + rw * 0.5, ry); g.lineTo(rx + rw * 0.5, ry + rh); g.moveTo(rx, ry + rh * 0.28); g.lineTo(rx + rw, ry + rh * 0.12); g.moveTo(rx, ry + rh * 0.68); g.lineTo(rx + rw, ry + rh * 0.52); }
        else if (k === 3) { g.moveTo(rx, ry + rh * 0.5); g.lineTo(rx + rw * 0.5, ry); g.lineTo(rx + rw, ry + rh * 0.5); g.lineTo(rx + rw * 0.5, ry + rh); g.closePath(); }
        else { g.moveTo(rx, ry); g.lineTo(rx + rw, ry); g.lineTo(rx + rw * 0.3, ry + rh); g.moveTo(rx, ry + rh * 0.55); g.lineTo(rx + rw * 0.85, ry + rh * 0.55); }
        g.stroke();
      }
      /* Five-bar gate tally strokes along bottom band */
      g.strokeStyle = white; g.lineWidth = Math.max(3, H * 0.038);
      for (let g0 = 0; g0 < 3; g0++) {
        const bx = W * (0.42 + g0 * 0.18), by = H * 0.66, bh = H * 0.18;
        for (let t = 0; t < 4; t++) { g.beginPath(); g.moveTo(bx + t * W * 0.028, by); g.lineTo(bx + t * W * 0.028, by + bh); g.stroke(); }
        g.beginPath(); g.moveTo(bx - W * 0.01, by + bh * 0.82); g.lineTo(bx + W * 0.10, by + bh * 0.18); g.stroke();
      }
      g.fillStyle = rust; for (let i = 0; i < 18; i++) g.fillRect(r() * W, r() * H, W * (0.005 + r() * 0.025), H * (0.01 + r() * 0.035));
    }, 'rust');
  }
});
FURN({
  key: 'fellgang_common_chest', name: 'Spiked scrap chest', culture: 'fellgang', tier: 'common', type: 'storage', setting: 'indoor',
  rooms: ['living', 'bedroom', 'store', 'hall', 'barracks'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['metal', 'rustSteel', 'hide', 'bone'], w: 1.0, d: 0.55, h: 0.72, variants: 1,
  build: function (F) {
    F.box(0, 0, 0, 1.0, 0.5, 0.55, 0, F.col('scrapDark'), 'metal');
    F.box(0, 0.5, 0, 1.0, 0.06, 0.55, 0, F.col('rust'), 'rust');
    F.box(0, 0.56, 0.02, 0.9, 0.04, 0.5, 0, F.col('furBlack'), 'fur');                                /* a pelt thrown over the lid */
    for (const sx of [-1, 1]) F.cone(sx * 0.46, 0.56, 0.22, 0.025, 0.16, 0, F.col('spike'), 'metal');
    for (let i = 0; i < 5; i++) for (const y of [0.06, 0.44]) F.ball(-0.4 + i * 0.2, y, 0.275, 0.018, F.col('bolt'), 'metal');
    F.ell(0, 0.28, 0.28, 0.06, 0.07, 0.03, 0, F.col('bone'), 'bone');                                  /* a jawbone for the hasp */
    F.box(0.28, 0.2, 0.276, 0.26, 0.14, 0.006, 0, F.col('paintWhite'), 'metal');
  }
});
FURN({
  key: 'fellgang_common_war_drum', name: 'War drum', culture: 'fellgang', tier: 'common', type: 'art', setting: 'both',
  rooms: ['hall', 'yard', 'barracks', 'plaza'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['rustSteel', 'hide', 'bone', 'metal'], w: 0.8, d: 0.8, h: 1.1, variants: 1,
  build: function (F) {
    F.cyl(0, 0, 0, 0.3, 0.86, 0, F.col('rust'), 'rust');                                              /* an oil drum, the hide stretched over it */
    for (const y of [0.15, 0.7]) F.cyl(0, y, 0, 0.306, 0.025, 0, F.col('rustBlack'), 'rust');
    F.cyl(0, 0.86, 0, 0.31, 0.03, 0, F.col('hide'), 'hide');
    for (let i = 0; i < 10; i++) { const a = i * F.TAU / 10; F.rod(Math.cos(a) * 0.31, 0.88, Math.sin(a) * 0.31, Math.cos(a) * 0.305, 0.55, Math.sin(a) * 0.305, 0.006, F.col('hideDark'), 'hide'); }   /* the lacing */
    F.box(0, 0.35, 0.3, 0.26, 0.2, 0.01, 0, F.col('paintWhite'), 'metal');                           /* a skull daubed in white */
    for (const sx of [-1, 1]) F.rod(sx * 0.12, 0.89, 0.12, sx * 0.3, 1.08, 0.3, 0.02, F.col('bone'), 'bone');   /* thighbone beaters */
  }
});
FURN({
  key: 'fellgang_common_tanning_frame', name: 'Tanning frame', culture: 'fellgang', tier: 'common', type: 'workstation', setting: 'outdoor', job: 'tanning',
  rooms: ['yard', 'workshop'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['timber', 'metal', 'hide', 'rope', 'bone'], w: 1.8, d: 0.7, h: 1.9, variants: 1,
  build: function (F) {
    for (const sx of [-1, 1]) { F.rod(sx * 0.8, 0, -0.1, sx * 0.8, 1.85, -0.2, 0.03, F.col('timberGrey'), 'wood');
      F.rod(sx * 0.8, 0, 0.3, sx * 0.8, 1.2, -0.12, 0.025, F.col('timberGrey'), 'wood'); }            /* the props */
    F.rod(-0.86, 1.8, -0.19, 0.86, 1.8, -0.19, 0.025, F.col('scrap'), 'metal');
    F.rod(-0.8, 0.2, -0.11, 0.8, 0.2, -0.11, 0.025, F.col('timberGrey'), 'wood');
    F.beam(0, 0.3, -0.12, 0, 1.7, -0.18, 1.3, 0.012, F.col('hide'), 'hide');                         /* the hide, laced out */
    for (let i = 0; i < 8; i++) { const y = 0.3 + i * 0.2; F.rod(-0.78, y, -0.12, -0.65, y, -0.13, 0.005, F.col('hideDark'), 'rope'); F.rod(0.65, y, -0.13, 0.78, y, -0.12, 0.005, F.col('hideDark'), 'rope'); }
    F.box(0, 0, 0.18, 0.5, 0.24, 0.3, 0, F.col('rust'), 'metal');                                     /* the bark-and-urine tub, a cut drum */
    F.rod(0.4, 0.02, 0.2, 0.55, 0.3, 0.25, 0.015, F.col('bone'), 'bone');                              /* a bone scraper */
  }
});
FURN({
  key: 'fellgang_common_brazier', name: 'Spiked drum brazier', culture: 'fellgang', tier: 'common', type: 'brazier', setting: 'both',
  rooms: ['hall', 'yard', 'barracks', 'street', 'plaza'], anchor: 'floor', clearance: { front: 0.7, back: 0.7, left: 0.7, right: 0.7 },
  materials: ['rustSteel', 'metal', 'emissive'], w: 0.7, d: 0.7, h: 1.25, variants: 1,
  build: function (F) {
    for (let i = 0; i < 3; i++) { const a = i * F.TAU / 3; F.rod(Math.cos(a) * 0.3, 0, Math.sin(a) * 0.3, Math.cos(a) * 0.2, 0.4, Math.sin(a) * 0.2, 0.025, F.col('scrapDark'), 'metal'); }
    F.cyl(0, 0.4, 0, 0.26, 0.5, 0, F.col('rust'), 'rust');
    for (let i = 0; i < 8; i++) { const a = i * F.TAU / 8; F.box(Math.cos(a) * 0.255, 0.5 + (i % 2) * 0.16, Math.sin(a) * 0.255, 0.05, 0.1, 0.02, -a + F.TAU / 4, F.col('ember'), 'glow');   /* the punched holes */
      F.cone(Math.cos(a) * 0.24, 0.9, Math.sin(a) * 0.24, 0.025, 0.2, 0, F.col('spike'), 'metal'); }   /* spikes round the rim */
    F.cyl(0, 0.86, 0, 0.23, 0.04, 0, F.col('ember'), 'glow');
    F.cone(0, 0.88, 0, 0.18, 0.36, 0, F.col('flame'), 'glow');
  }
});
FURN({
  key: 'fellgang_common_bed', name: 'Raised bed with a bone headboard', culture: 'fellgang', tier: 'common', type: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'living'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['metal', 'rustSteel', 'hide', 'bone', 'cloth'], w: 1.4, d: 2.1, h: 1.2, variants: 1,
  build: function (F) {
    F.box(0, 0, 0.02, 1.36, 0.35, 2.0, 0, F.col('scrap'), 'metal');
    F.box(0, 0.35, 0.03, 1.3, 0.1, 1.96, 0, F.col('woolDun'), 'cloth');                               /* the wool-stuffed pallet */
    F.box(0, 0.45, 0.25, 1.32, 0.07, 1.4, 0, F.pick(['fur', 'furBlack']), 'fur');
    F.box(0, 0.45, -0.78, 1.0, 0.12, 0.34, 0, F.col('furPale'), 'fur');
    F.box(0, 0, -1.03, 1.4, 1.0, 0.04, 0, F.col('rust'), 'rust');                                     /* the headboard plate */
    for (let i = 0; i < 7; i++) { const x = -0.6 + i * 0.2;                                           /* ribs and long bones lashed upright */
      F.rod(x, 0.6, -0.99, x + (i % 2 ? 0.02 : -0.02), 1.18, -0.99, 0.02, F.col(i % 2 ? 'bone' : 'boneOld'), 'bone'); }
    F.rod(-0.68, 0.98, -0.97, 0.68, 0.98, -0.97, 0.015, F.col('hideDark'), 'hide');
    for (const sx of [-1, 1]) F.cone(sx * 0.68, 1.0, -1.02, 0.02, 0.2, 0, F.col('spike'), 'metal');
  }
});

/* ---------------------------------------------------------------- court: the bigun's hall */
FURN({
  key: 'fellgang_court_bigun_seat', name: "The bigun's seat", culture: 'fellgang', tier: 'court', type: 'chair', setting: 'indoor',
  rooms: ['hall', 'court'], anchor: 'wall', clearance: { front: 1.3 },
  materials: ['metal', 'rustSteel', 'hide', 'bone'], w: 1.4, d: 1.0, h: 2.1, variants: 1,
  build: function (F) {
    F.box(0, 0, 0, 1.2, 0.42, 0.9, 0, F.col('scrapDark'), 'metal');
    for (let i = 0; i < 6; i++) F.ball(-0.5 + i * 0.2, 0.36, 0.45, 0.02, F.col('bolt'), 'metal');
    F.box(0, 0.42, 0.05, 1.04, 0.1, 0.8, 0, F.col('fur'), 'fur');
    F.box(0, 0.1, 0.45, 0.9, 0.36, 0.03, 0, F.col('fur'), 'fur');                                    /* the pelt hanging down the front */
    F.box(0, 0.42, -0.45, 1.2, 1.3, 0.1, 0, F.col('rust'), 'rust');                                  /* the back: plates welded on plates */
    F.box(-0.25, 0.7, -0.39, 0.5, 0.5, 0.02, 0.04, F.col('scrap'), 'metal');
    F.box(0.22, 1.05, -0.39, 0.6, 0.42, 0.02, -0.03, F.col('scrapDark'), 'metal');
    for (let i = 0; i < 7; i++) F.cone(-0.54 + i * 0.18, 1.72, -0.45, 0.035, 0.2, 0, F.col('spike'), 'metal');
    F.ball(0, 1.8, -0.38, 0.11, F.col('bone'), 'bone'); F.ell(0, 1.76, -0.28, 0.06, 0.06, 0.08, 0, F.col('boneOld'), 'bone');   /* the horned skull */
    for (const sx of [-1, 1]) { F.box(sx * 0.04, 1.82, -0.28, 0.035, 0.035, 0.01, 0, F.col('soot'), 'bone');
      F.rod(sx * 0.08, 1.86, -0.4, sx * 0.4, 2.06, -0.38, 0.03, F.col('horn'), 'bone');
      F.box(sx * 0.6, 0.42, 0, 0.14, 0.32, 0.8, 0, F.col('scrapDark'), 'metal');                    /* the arms */
      F.box(sx * 0.6, 0.74, 0, 0.16, 0.04, 0.82, 0, F.col('hideDark'), 'hide');
      F.rod(sx * 0.6, 0.66, 0.4, sx * 0.6, 0.66, 0.5, 0.02, F.col('spike'), 'metal'); }
  }
});
FURN({
  key: 'fellgang_court_trophy_wall', name: 'Trophy wall', culture: 'fellgang', tier: 'court', type: 'art', setting: 'indoor',
  rooms: ['hall', 'court', 'barracks'], anchor: 'wall', clearance: { front: 0.5 },
  materials: ['rustSteel', 'metal', 'bone', 'hide'], w: 1.6, d: 0.3, h: 1.0, variants: 1,
  build: function (F) {
    F.box(0, 0, -0.135, 1.6, 1.0, 0.03, 0, F.col('rust'), 'rust');
    for (const [x, y] of [[-0.74, 0.92], [0.74, 0.92], [-0.74, 0.08], [0.74, 0.08]]) F.ball(x, y, -0.115, 0.02, F.col('bolt'), 'metal');
    for (const sx of [-1, 1]) F.rod(sx * 0.7, 0.1, -0.1, -sx * 0.7, 0.9, -0.1, 0.018, F.col('scrap'), 'metal');   /* two spears crossed behind */
    F.ell(0, 0.6, -0.04, 0.1, 0.1, 0.1, 0, F.col('bone'), 'bone'); F.ell(0, 0.55, 0.06, 0.05, 0.05, 0.06, 0, F.col('boneOld'), 'bone');   /* a fell beast's skull */
    for (const sx of [-1, 1]) F.rod(sx * 0.07, 0.66, -0.06, sx * 0.34, 0.86, -0.08, 0.025, F.col('horn'), 'bone');
    F.dome(-0.5, 0.36, -0.04, 0.13, 0.12, 0, F.col('labberGreen'), 'metal');                          /* a Labber's helmet */
    F.box(-0.5, 0.33, -0.04, 0.27, 0.03, 0.2, 0, F.col('scrapDark'), 'metal');
    for (let k = 0; k < 4; k++) F.box(0.5, 0.25 + k * 0.1, -0.1, 0.24 - k * 0.04, 0.09, 0.02, 0, F.shade('lizardScale', k * 0.06), 'hide');   /* a Lizard's scales */
    F.box(0.5, 0.65, -0.11, 0.34, 0.2, 0.01, 0, F.col('bloodRed'), 'metal');
    F.box(-0.5, 0.65, -0.11, 0.3, 0.24, 0.012, 0, F.col('hide'), 'hide');                             /* a scalp of fur */
  }
});
FURN({
  key: 'fellgang_court_feast_board', name: 'Feasting board', culture: 'fellgang', tier: 'court', type: 'table', setting: 'indoor',
  rooms: ['hall', 'court', 'tavern'], anchor: 'floor', clearance: { front: 0.8, back: 0.8 },
  materials: ['metal', 'rustSteel', 'food', 'bone', 'hide'], w: 3.0, d: 1.0, h: 0.95, variants: 1,
  build: function (F) {
    for (const x of [-1.15, 0, 1.15]) { F.cyl(x, 0, 0, 0.28, 0.68, 0, F.col('rust'), 'rust');          /* drums for trestles */
      F.cyl(x, 0.3, 0, 0.286, 0.025, 0, F.col('rustBlack'), 'rust'); }
    F.box(0, 0.68, 0, 3.0, 0.05, 1.0, 0, F.col('scrap'), 'metal');
    F.box(0, 0.73, 0, 2.6, 0.01, 0.4, 0, F.col('hide'), 'hide');                                       /* a hide runner */
    F.ell(-0.6, 0.83, 0, 0.3, 0.1, 0.16, 0.2, F.col('meat'), 'food');                                    /* the champion's haunch */
    F.rod(-0.92, 0.84, 0, -0.98, 0.84, 0.02, 0.025, F.col('bone'), 'bone');
    F.cyl(0.4, 0.74, 0.1, 0.2, 0.03, 0, F.col('scrapDark'), 'metal');
    for (const [x, z] of [[0.36, 0.08], [0.46, 0.13]]) F.ell(x, 0.8, z, 0.06, 0.04, 0.05, 0, F.col('bloodRed'), 'food');
    for (const [x, z] of [[1.1, -0.25], [-1.2, 0.3], [0.9, 0.3], [-0.1, -0.3]]) F.frustum(x, 0.73, z, 0.035, 0.055, 0.16, 0, F.col('horn'), 'bone', 8);   /* horn cups */
    for (let i = 0; i < 4; i++) F.cone(-1.35 + i * 0.9, 0.73, -0.47, 0.02, 0.2, 0, F.col('spike'), 'metal');
  }
});
FURN({
  key: 'fellgang_court_war_standard', name: 'War standard', culture: 'fellgang', tier: 'court', type: 'banner', setting: 'both',
  rooms: ['hall', 'court', 'yard', 'plaza', 'barracks'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['metal', 'hide', 'bone', 'stone'], w: 1.2, d: 0.6, h: 3.0, variants: 1,
  build: function (F) {
    F.cyl(0, 0, 0, 0.26, 0.24, 0, F.col('stoneDark'), 'stone');                                       /* the socket stone */
    F.rod(0, 0.2, 0, 0, 2.75, 0, 0.035, F.col('scrap'), 'metal');
    F.rod(-0.52, 2.55, 0, 0.52, 2.55, 0, 0.025, F.col('scrap'), 'metal');
    F.box(0, 1.25, 0.03, 0.98, 1.28, 0.012, 0, F.col('hide'), 'hide');                                /* the hide, hung from the bar */
    const white = F.css(F.col('paintWhite')), red = F.css(F.col('bloodRed')), hide = F.css(F.col('hide')), soot = F.css(F.col('soot'));
    F.decal(0, 1.3, 0.046, 0.9, 1.18, 0, 'fellgang-standard', function (g, W, H) {
      g.fillStyle = hide; g.fillRect(0, 0, W, H);
      g.fillStyle = red; g.beginPath(); g.arc(W / 2, H * 0.42, W * 0.32, 0, Math.PI * 2); g.fill();     /* a red sun, and a broken wheel on it */
      g.strokeStyle = soot; g.lineWidth = W * 0.04; g.beginPath(); g.arc(W / 2, H * 0.42, W * 0.22, 0.6, Math.PI * 2 - 0.3); g.stroke();
      for (let i = 0; i < 5; i++) { const a = i * 1.1 + 0.3; g.beginPath(); g.moveTo(W / 2, H * 0.42); g.lineTo(W / 2 + Math.cos(a) * W * 0.22, H * 0.42 + Math.sin(a) * W * 0.22); g.stroke(); }
      /* Clan claw-slashes & Tungang chevron runes along lower field (zero English words!) */
      g.strokeStyle = white; g.lineWidth = Math.max(4, W * 0.032);
      for (let i = 0; i < 4; i++) {
        const sx0 = W * (0.20 + i * 0.18), sy0 = H * 0.72;
        g.beginPath(); g.moveTo(sx0, sy0); g.lineTo(sx0 + W * 0.06, sy0 + H * 0.17); g.lineTo(sx0 + W * 0.12, sy0 + H * 0.05); g.stroke();
      }
      g.fillStyle = red; g.fillRect(W * 0.12, H * 0.92, W * 0.76, H * 0.035);
    }, 'hide');
    F.ball(0, 2.85, 0, 0.11, F.col('bone'), 'bone');                                                    /* a skull on the spike */
    F.cone(0, 2.75, 0, 0.03, 0.25, 0, F.col('spike'), 'metal');
    for (const sx of [-1, 1]) { F.rod(sx * 0.08, 2.9, 0, sx * 0.3, 2.98, 0.02, 0.025, F.col('horn'), 'bone');
      for (let k = 0; k < 3; k++) F.rod(sx * 0.52, 2.55, 0, sx * (0.5 - k * 0.03), 2.2 - k * 0.1, 0.02, 0.006, F.col('hideDark'), 'hide'); }   /* tails and thongs */
  }
});
FURN({
  key: 'fellgang_court_rulebook', name: "The band's own rulebook", culture: 'fellgang', tier: 'court', type: 'shrine', setting: 'indoor',
  rooms: ['hall', 'shrine', 'court'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['metal', 'rustSteel', 'hide', 'bone', 'food', 'emissive'], w: 1.1, d: 0.3, h: 1.9, variants: 1,
  build: function (F) {
    F.shift(0, 0.05);
    F.box(0, 0, -0.18, 1.1, 1.9, 0.04, 0, F.col('rust'), 'rust');                                   /* a plate door from the Line */
    F.box(0, 0.8, -0.155, 0.8, 0.8, 0.01, 0, F.col('scrap'), 'metal');
    for (let i = 0; i < 6; i++) { const x = -0.28 + (i % 3) * 0.28, y = 0.86 + Math.floor(i / 3) * 0.36;   /* the rules: hide leaves nailed on */
      F.box(x, y, -0.145, 0.22, 0.3, 0.008, F.rr(-0.06, 0.06), F.col(i % 2 ? 'hide' : 'hideDark'), 'hide');
      F.ball(x, y + 0.27, -0.138, 0.012, F.col('bolt'), 'metal'); }
    F.ball(0, 1.72, -0.08, 0.1, F.col('bone'), 'bone');                                               /* a skull over them */
    for (const sx of [-1, 1]) F.box(sx * 0.035, 1.74, 0.01, 0.03, 0.03, 0.01, 0, F.col('soot'), 'bone');
    F.box(0, 0.45, -0.06, 0.9, 0.04, 0.24, 0, F.col('scrapDark'), 'metal');                             /* the ledge */
    for (const sx of [-1, 1]) { F.frustum(sx * 0.3, 0.49, -0.06, 0.05, 0.07, 0.05, 0, F.col('rust'), 'metal', 10);
      F.cyl(sx * 0.3, 0.54, -0.06, 0.065, 0.01, 0, F.col('waxBone'), 'food'); F.cone(sx * 0.3, 0.55, -0.06, 0.015, 0.06, 0, F.col('flame'), 'glow'); }
    F.rod(-0.4, 0.2, -0.155, 0.4, 0.2, -0.155, 0.02, F.col('scrap'), 'metal');
  }
});

/* ---------------------------------------------------------------- the fell villages and Wildcat (kits/tungang/PLAN.md section 4, 2026-11-11):
   the Fowlers' rope wall, egg basket and peg rack, the Ice-cutters' tally board and ice sledge; Wildcat's Deeds, its horn
   helmet and its shield rack (the bands' pieces, for the scrap pueblo) */
FURN({
  key: 'fellgang_common_ice_sledge', name: 'Ice sledge on tyre runners', culture: 'fellgang', tier: 'common', type: 'vessel', setting: 'outdoor',
  rooms: ['yard', 'workshop', 'storage'], anchor: 'floor', clearance: { front: 0.6, back: 0.6 },
  materials: ['timber', 'metal', 'hide', 'rope'], w: 0.9, d: 2.6, h: 0.8, variants: 2, variantNames: ['painted red and white', 'painted blue and ochre'],
  build: function (F) {
    const c = (F.variant | 0) === 1 ? ['blue', 'ochre'] : ['bloodRed', 'paintWhite'], paint = k => F.col(k === 'blue' ? 'labberGreen' : k);
    for (const sx of [-1, 1]) { const x = sx * 0.36;
      F.box(x, 0, -0.1, 0.1, 0.05, 2.2, 0, F.col('soot'), 'leather');                                           /* the runners: strips of tyre */
      F.box(x, 0.05, -0.1, 0.07, 0.08, 2.2, 0, F.col('timberGrey'), 'wood');
      F.rod(x, 0.1, 1.0, x, 0.45, 1.28, 0.04, F.col('timberGrey'), 'wood');                              /* curled up at the front */
      for (const z of [-0.9, 0, 0.8]) F.rod(x, 0.13, z, x, 0.42, z, 0.025, F.col('scrap'), 'metal'); }
    for (let k = 0; k < 6; k++) F.box(0, 0.42, -1.05 + k * 0.36, 0.86, 0.04, 0.33, 0, paint(c[k % 2]), 'wood');   /* the bed of painted boards */
    for (const sx of [-1, 1]) F.box(sx * 0.42, 0.46, -0.1, 0.04, 0.2, 2.2, 0, paint(c[0]), 'wood');
    F.rod(-0.3, 0.6, 1.25, 0.3, 0.6, 1.25, 0.02, F.col('hideDark'), 'rope');                                  /* the drag rope's bar */
  }
});
FURN({
  key: 'fellgang_poor_egg_basket', name: "Fowler's cliff basket", culture: 'fellgang', tier: 'poor', type: 'storage', setting: 'both',
  rooms: ['storage', 'kitchen', 'yard'], anchor: 'floor', clearance: { front: 0.3 },
  materials: ['wicker', 'rope', 'food'], w: 0.5, d: 0.5, h: 0.4, variants: 2, variantNames: ['eggs in moss', 'empty, its line coiled'],
  build: function (F) {
    F.lathe(0, 0, 0, [[0.14, 0], [0.22, 0.08], [0.24, 0.26], [0.22, 0.3]], 0, F.col('woolDun'), 'wicker');
    for (let i = 0; i < 3; i++) { const a = i * F.TAU / 3; F.rod(Math.cos(a) * 0.22, 0.3, Math.sin(a) * 0.22, 0, 0.4, 0, 0.008, F.col('hideDark'), 'rope'); }
    if ((F.variant | 0) === 0) { F.blob(0, 0.26, 0, 0.18, 0.04, 0, F.col('labberGreen'), 'food');
      for (let i = 0; i < 5; i++) { const a = i * 1.3; F.ell(Math.cos(a) * 0.09, 0.3, Math.sin(a) * 0.09, 0.03, 0.04, 0.03, 0, F.col('bone'), 'food'); } }
    else for (let k = 0; k < 3; k++) F.cyl(0, 0.24 + k * 0.03, 0, 0.16 - k * 0.025, 0.03, 0, F.col('hideDark'), 'rope');
  }
});
FURN({
  key: 'fellgang_common_wall_peg_rack', name: 'Peg rack: hooks, coils and a ladder', culture: 'fellgang', tier: 'common', type: 'rack', setting: 'both',
  rooms: ['workshop', 'storage', 'yard', 'living'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['timber', 'metal', 'rope'], w: 1.2, d: 0.3, h: 1.8, variants: 1,
  build: function (F) {
    F.box(0, 0.2, -0.13, 1.2, 0.12, 0.04, 0, F.col('timberGrey'), 'wood'); F.box(0, 1.5, -0.13, 1.2, 0.12, 0.04, 0, F.col('timberGrey'), 'wood');
    for (let i = 0; i < 4; i++) { const x = -0.45 + i * 0.3; F.rod(x, 1.56, -0.11, x, 1.6, 0.08, 0.018, F.col('scrap'), 'metal');
      if (i !== 2) for (let k = 0; k < 3; k++) F.cyl(x, 1.25 + k * 0.02, -0.02, 0.12, 0.025, 0, F.col(i % 2 ? 'hide' : 'woolDun'), 'rope'); }
    for (const sx of [-1, 1]) F.rod(0.42 + sx * 0.12, 0, 0.05, 0.42 + sx * 0.12, 1.2, -0.08, 0.02, F.col('scrap'), 'metal');    /* a short pipe ladder leaned on it */
    for (let k = 1; k < 5; k++) F.rod(0.3, k * 0.24, 0.05 - k * 0.026, 0.54, k * 0.24, 0.05 - k * 0.026, 0.012, F.col('timberGrey'), 'wood');
  }
});
FURN({
  key: 'fellgang_common_rope_wall', name: 'The rope wall (a rope is a vote)', culture: 'fellgang', tier: 'common', type: 'rack', setting: 'indoor',
  rooms: ['hall', 'court'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['timber', 'metal', 'rope', 'emissive'], w: 4.0, d: 0.4, h: 2.4, variants: 2, variantNames: ['every peg held', 'one family\'s peg empty'],
  build: function (F) {
    const cols = ['bloodRed', 'ochre', 'paintWhite', 'labberGreen', 'soot', 'hide'];
    for (const y of [0.95, 1.85]) F.box(0, y, -0.17, 4.0, 0.1, 0.05, 0, F.col('timberGrey'), 'wood');
    for (let i = 0; i < 14; i++) { const row = i < 7 ? 0 : 1, x = -1.65 + (i % 7) * 0.55, y = row ? 1.9 : 1.0;
      F.rod(x, y + 0.05, -0.15, x, y + 0.08, 0.12, 0.02, F.col('scrap'), 'metal');
      F.box(x, y + 0.22, -0.14, 0.14, 0.14, 0.01, 0, F.col(cols[i % 6]), 'metal');                      /* the family's mark over its peg */
      if (!((F.variant | 0) === 1 && i === 9)) for (let k = 0; k < 4; k++) F.cyl(x, y - 0.32 + k * 0.03, 0.02, 0.17 - k * 0.012, 0.028, 0, F.col(k % 2 ? 'woolDun' : 'hide'), 'rope'); }
  }
});
FURN({
  key: 'fellgang_common_tally_board', name: "The Ice-cutters' tally board", culture: 'fellgang', tier: 'common', type: 'art', setting: 'indoor',
  rooms: ['hall', 'storage', 'office'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['timber', 'stone'], w: 3.0, d: 0.1, h: 1.4, variants: 1,
  build: function (F) {
    F.box(0, 0, -0.03, 3.0, 1.4, 0.03, 0, F.col('timberBlack'), 'wood');
    for (let i = 0; i < 18; i++) { const x = -1.4 + i * 0.165, n = 3 + Math.floor(F.rr(0, 7));
      F.box(x, 0.08, 0.0, 0.11, 1.2, 0.03, 0, F.col('timberGrey'), 'wood');
      for (let k = 0; k < n; k++) F.box(x + 0.02, 0.2 + k * 0.13, 0.016, 0.07, 0.025, 0.006, 0, F.col('soot'), 'wood'); }
  }
});
FURN({
  key: 'fellgang_court_deeds_wall', name: "Wildcat's Deeds (boasts and their outcomes)", culture: 'fellgang', tier: 'court', type: 'art', setting: 'indoor',
  rooms: ['hall', 'court'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['metal', 'rustSteel', 'bone'], w: 4.0, d: 0.25, h: 2.4, variants: 1,
  build: function (F) {
    F.box(0, 0, -0.11, 4.0, 2.4, 0.03, 0, F.col('rust'), 'rust');
    for (let r = 0; r < 4; r++) for (let i = 0; i < 6; i++) { const x = -1.6 + i * 0.64, y = 0.3 + r * 0.52, good = F.chance(0.65);
      F.box(x - 0.08, y, -0.09, 0.38, 0.08, 0.006, 0, F.col('paintWhite'), 'metal');                        /* the boast, a painted bar */
      if (good) F.box(x + 0.2, y - 0.04, -0.09, 0.1, 0.16, 0.006, 0, F.col('ochre'), 'metal');             /* made good: a tally (flat on the plate: a turn about y pushed it through the wall) */
      else F.box(x + 0.2, y - 0.04, -0.09, 0.14, 0.03, 0.006, 0, F.col('bloodRed'), 'metal'); }          /* not: a red stroke */
    F.ball(0, 2.25, -0.03, 0.08, F.col('bone'), 'bone');
  }
});
FURN({
  key: 'fellgang_court_horn_helmet_stand', name: 'Aurochs-horn helmet on its stand', culture: 'fellgang', tier: 'court', type: 'rack', setting: 'indoor',
  rooms: ['hall', 'court', 'bedroom'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['metal', 'bone', 'timber', 'stone'], w: 0.6, d: 0.6, h: 1.8, variants: 1,
  build: function (F) {
    F.cyl(0, 0, 0, 0.26, 0.06, 0, F.col('stoneDark'), 'stone'); F.rod(0, 0.06, 0, 0, 1.45, 0, 0.035, F.col('timberBlack'), 'wood');
    F.ell(0, 1.5, 0, 0.13, 0.12, 0.15, 0, F.col('scrap'), 'metal');                                          /* the cap of plate */
    for (const sx of [-1, 1]) { F.rod(sx * 0.1, 1.55, 0, sx * 0.24, 1.66, 0.02, 0.04, F.col('horn'), 'bone'); F.rod(sx * 0.24, 1.66, 0.02, sx * 0.26, 1.8, 0.1, 0.022, F.col('boneOld'), 'bone'); }
  }
});
FURN({
  key: 'fellgang_common_shell_shield_rack', name: 'Shield rack: glyptodont shell and Ancient plate', culture: 'fellgang', tier: 'common', type: 'rack', setting: 'both',
  rooms: ['barracks', 'hall', 'yard'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['timber', 'metal', 'bone'], w: 2.0, d: 0.5, h: 1.6, variants: 1,
  build: function (F) {
    for (const sx of [-1, 1]) F.rod(sx * 0.9, 0, 0.1, sx * 0.9, 1.5, -0.18, 0.04, F.col('timberGrey'), 'wood');
    F.rod(-0.95, 1.2, -0.12, 0.95, 1.2, -0.12, 0.035, F.col('timberGrey'), 'wood');
    for (let i = 0; i < 3; i++) { const x = -0.6 + i * 0.6;
      if (i === 1) F.ell(x, 0.8, -0.05, 0.3, 0.34, 0.1, 0, F.col('paintWhite'), 'metal');                    /* an Ancient plate shield */
      else F.ell(x, 0.78, -0.04, 0.32, 0.36, 0.14, 0, F.col('boneOld'), 'bone'); }                      /* glyptodont shell, domed */
  }
});
/* ---------------------------------------------------------------- the pueblo (2026-11-11): Wildcat's and Barricade's rooms
   (kits/tungang PLAN.md 1.3.1 and 1.3.2; core/pueblo places them by a room's use: kits/tungang/src/45-fg-wc-furn.js). A room
   in a scrap pueblo is small (about 3 x 3.5 m inside), entered by a hatch and its ladder or a T-door: the bed is a platform
   along the back wall, the hearth a raised box in a corner, the meal ground in slab bins; stores below hold bins and jars. */
FURN({
  key: 'fellgang_common_sleeping_platform', name: 'Sleeping platform of plate on drystone', culture: 'fellgang', tier: 'common', type: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'living'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['stone', 'metal', 'hide'], w: 2.0, d: 1.0, h: 0.75, variants: 2, variantNames: ['dun furs', 'black furs'],
  build: function (F) {
    for (const sx of [-0.75, 0, 0.75]) for (let k = 0; k < 3; k++) F.box(sx, k * 0.12, 0, 0.32, 0.12, 0.84, F.rr(-0.1, 0.1), F.col(k % 2 ? 'stoneDark' : 'stone'), 'stone');   /* drystone piers */
    F.box(0, 0.36, 0, 1.96, 0.05, 0.96, 0, F.col('scrap'), 'metal');                                   /* a deck of Line plate */
    F.box(0, 0.41, 0.02, 1.9, 0.1, 0.9, 0, F.col('hideDark'), 'hide');
    const fur = (F.variant | 0) === 1 ? 'furBlack' : 'woolDun';
    F.box(0.15, 0.51, 0.04, 1.5, 0.08, 0.84, 0.02, F.col(fur), 'fur');
    F.bolster(-0.78, 0.6, 0, 0.7, 0.1, F.TAU / 4, F.col('furPale'), 'fur');                             /* the rolled pelt */
    F.blob(0.55, 0.6, 0.15, 0.28, 0.1, 0.4, F.col('fur'), 'fur');
    for (const sx of [-1, 1]) F.ball(sx * 0.95, 0.38, 0.46, 0.02, F.col('bolt'), 'metal');
  }
});
FURN({
  key: 'fellgang_common_mealing_bins', name: 'Mealing bins with their grinding slabs', culture: 'fellgang', tier: 'common', type: 'workstation', job: 'milling', setting: 'indoor',
  rooms: ['kitchen', 'living', 'workshop'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['stone', 'metal', 'food'], w: 1.6, d: 0.6, h: 0.5, variants: 1,
  build: function (F) {
    for (let i = 0; i < 4; i++) F.box(-0.76 + i * 0.507, 0, 0, 0.05, 0.42, 0.58, 0, F.col(i % 3 ? 'scrapDark' : 'rust'), 'metal');   /* plate slabs between the bins */
    F.box(0, 0, -0.27, 1.56, 0.42, 0.04, 0, F.col('stoneDark'), 'stone');
    for (let i = 0; i < 3; i++) { const x = -0.507 + i * 0.507;
      F.box(x, 0.06, 0, 0.42, 0.06, 0.5, 0, F.col('soot'), 'stone');
      F.box(x, 0.1, -0.02, 0.4, 0.06, 0.46, 0, F.col('stone'), 'stone', 0.25);                            /* the metate, tilted toward the kneeler */
      F.ell(x, 0.22, 0.06, 0.12, 0.04, 0.06, 0.2, F.col('stoneDark'), 'stone');                            /* the mano */
      F.blob(x, 0.08, 0.2, 0.09, 0.04, 0, F.col(i === 2 ? 'seed' : 'meal'), 'food'); }                     /* the meal heaped at the foot */
  }
});
FURN({
  key: 'fellgang_common_corner_hearth', name: 'Corner hearth under a plate hood', culture: 'fellgang', tier: 'common', type: 'stove', role: 'hearth', setting: 'indoor',
  rooms: ['living', 'kitchen'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['stone', 'metal', 'rustSteel', 'emissive', 'food'], w: 0.9, d: 0.9, h: 1.7, variants: 1,
  build: function (F) {
    F.box(0, 0, 0, 0.86, 0.32, 0.86, 0, F.col('stone'), 'stone');                                       /* the raised firebox */
    F.box(0, 0.32, -0.3, 0.86, 0.36, 0.22, 0, F.col('stoneDark'), 'stone');
    for (const sx of [-1, 1]) F.box(sx * 0.33, 0.32, 0, 0.18, 0.36, 0.86, 0, F.col('stoneDark'), 'stone');
    F.box(0, 0.32, 0.05, 0.46, 0.02, 0.5, 0, F.col('soot'), 'stone');
    F.cone(0, 0.34, 0.05, 0.12, 0.22, 0, F.col('flame'), 'glow'); F.cyl(0, 0.33, 0.05, 0.16, 0.02, 0, F.col('ember'), 'glow');
    F.cone(0, 0.68, -0.05, 0.42, 0.55, 0, F.col('rust'), 'rust');                                        /* the hood, a cut tank end */
    F.cyl(0, 1.2, -0.05, 0.1, 0.5, 0, F.col('scrapDark'), 'metal');
    F.rod(-0.2, 0.62, 0.36, 0.2, 0.62, 0.36, 0.015, F.col('bolt'), 'metal');                              /* the pot rail */
    F.ell(0.05, 0.5, 0.36, 0.11, 0.09, 0.11, 0, F.col('rustBlack'), 'metal');
  }
});
FURN({
  key: 'fellgang_common_wall_niche', name: 'Wall shelves of pipe and plank', culture: 'fellgang', tier: 'common', type: 'shelf', setting: 'indoor',
  rooms: ['living', 'kitchen', 'store', 'bedroom'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['metal', 'timber', 'terracotta', 'food', 'bone'], w: 0.9, d: 0.35, h: 1.4, variants: 2, variantNames: ['pots and cans', 'a skull among the cans'],
  build: function (F) {
    for (const sx of [-1, 1]) F.rod(sx * 0.42, 0, -0.12, sx * 0.42, 1.38, -0.12, 0.016, F.col('scrap'), 'metal');
    for (const y of [0.35, 0.8, 1.22]) { F.box(0, y, -0.02, 0.88, 0.035, 0.3, 0, F.col('timberGrey'), 'wood');
      for (let k = 0; k < 4; k++) { const x = -0.3 + k * 0.2;
        if ((k + y * 10 | 0) % 3) F.cyl(x, y + 0.035, -0.02, 0.055, F.rr(0.1, 0.18), 0, F.pick(['rust', 'scrap', 'clay']), 'metal');
        else F.ell(x, y + 0.11, -0.02, 0.07, 0.08, 0.07, 0, F.col('clay'), 'terracotta'); } }
    if ((F.variant | 0) === 1) F.ball(0.3, 1.33, 0, 0.08, F.col('bone'), 'bone');
  }
});
FURN({
  key: 'fellgang_poor_grain_bin', name: 'Grain bin of slab and plate', culture: 'fellgang', tier: 'poor', type: 'storage', setting: 'indoor',
  rooms: ['store', 'kitchen'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['stone', 'metal', 'rustSteel', 'food', 'bone'], w: 1.4, d: 0.8, h: 0.9, variants: 2, variantNames: ['bell seed', 'pine nuts'],
  build: function (F) {
    F.box(0, 0, -0.36, 1.4, 0.88, 0.08, 0, F.col('stone'), 'stone');
    for (const sx of [-1, 1]) F.box(sx * 0.66, 0, 0, 0.08, 0.88, 0.8, 0, F.col('stoneDark'), 'stone');
    F.box(0, 0, 0.36, 1.4, 0.7, 0.06, 0, F.col('rust'), 'rust');                                         /* a plate front, lower */
    for (const sx of [-0.33, 0.33]) F.blob(sx, 0.62, 0, 0.32, 0.18, 0, F.col((F.variant | 0) === 1 ? 'hideDark' : 'seed'), 'food');   /* the seed heaped in the bin */
    F.ell(0.3, 0.8, 0.1, 0.09, 0.03, 0.14, 0.4, F.col('horn'), 'bone');                                  /* a horn scoop */
  }
});
FURN({
  key: 'fellgang_poor_storage_jars', name: 'Storage jars and a lidded drum', culture: 'fellgang', tier: 'poor', type: 'storage', setting: 'indoor',
  rooms: ['store', 'kitchen', 'living'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['terracotta', 'metal', 'rustSteel', 'stone'], w: 0.9, d: 0.7, h: 0.8, variants: 1,
  build: function (F) {
    F.ell(-0.22, 0.33, -0.1, 0.2, 0.33, 0.2, 0, F.col('clay'), 'terracotta');
    F.cyl(-0.22, 0.6, -0.1, 0.09, 0.08, 0, F.col('clayDark'), 'terracotta');
    F.ell(0.05, 0.24, 0.2, 0.15, 0.24, 0.15, 0, F.col('clayDark'), 'terracotta');
    F.cyl(0.26, 0, -0.08, 0.17, 0.6, 0, F.col('rust'), 'rust');                                          /* a cut drum */
    F.cyl(0.26, 0.6, -0.08, 0.19, 0.03, 0, F.col('scrap'), 'metal');
    F.box(-0.22, 0.68, -0.1, 0.22, 0.02, 0.22, 0.3, F.col('scrap'), 'metal');
  }
});
FURN({
  key: 'fellgang_poor_water_jar', name: 'Water jar on its ring with a horn dipper', culture: 'fellgang', tier: 'poor', type: 'vessel', setting: 'indoor',
  rooms: ['kitchen', 'living', 'store'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['terracotta', 'stone', 'bone'], w: 0.5, d: 0.5, h: 0.8, variants: 1,
  build: function (F) {
    for (let i = 0; i < 6; i++) { const a = i * F.TAU / 6; F.ball(Math.cos(a) * 0.18, 0.04, Math.sin(a) * 0.18, 0.06, F.col('stoneDark'), 'stone'); }
    F.ell(0, 0.38, 0, 0.22, 0.3, 0.22, 0, F.col('clay'), 'terracotta');
    F.cyl(0, 0.64, 0, 0.1, 0.12, 0, F.col('clayDark'), 'terracotta');
    F.rod(0.04, 0.7, 0, 0.16, 0.78, 0.08, 0.018, F.col('horn'), 'bone');
  }
});
FURN({
  key: 'fellgang_common_felt_loom', name: 'Felting frame of pipe', culture: 'fellgang', tier: 'common', type: 'loom', job: 'weaving', setting: 'indoor',
  rooms: ['workshop', 'living'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['metal', 'timber', 'cloth', 'hide'], w: 1.4, d: 0.6, h: 1.8, variants: 2, variantNames: ['dun felt', 'red felt'],
  build: function (F) {
    for (const sx of [-1, 1]) { F.rod(sx * 0.65, 0, -0.25, sx * 0.62, 1.78, -0.05, 0.022, F.col('scrap'), 'metal'); F.rod(sx * 0.65, 0, 0.25, sx * 0.62, 1.78, -0.05, 0.02, F.col('scrap'), 'metal'); }
    F.rod(-0.64, 1.7, -0.05, 0.64, 1.7, -0.05, 0.02, F.col('bolt'), 'metal'); F.rod(-0.64, 0.3, -0.12, 0.64, 0.3, -0.12, 0.025, F.col('timberGrey'), 'wood');
    F.box(0, 0.36, -0.1, 1.15, 1.25, 0.02, 0, F.col((F.variant | 0) === 1 ? 'feltRed' : 'felt'), 'cloth', 0.06);   /* the felt, half made */
    F.box(0, 1.2, -0.08, 1.15, 0.12, 0.04, 0, F.col('woolDun'), 'cloth');
    F.blob(0.45, 0.06, 0.12, 0.18, 0.1, 0, F.col('furPale'), 'fur');                                     /* fleece waiting */
  }
});
FURN({
  key: 'fellgang_court_horned_seat', name: "The hero's horned seat", culture: 'fellgang', tier: 'court', type: 'chair', role: 'throne', setting: 'indoor',
  rooms: ['hall', 'court', 'living'], anchor: 'floor', clearance: { front: 1.0 },
  materials: ['metal', 'rustSteel', 'hide', 'bone'], w: 1.2, d: 1.0, h: 1.9, variants: 1,
  build: function (F) {
    F.box(0, 0, 0, 0.9, 0.42, 0.8, 0, F.col('scrapDark'), 'metal');
    F.box(0, 0.42, 0.02, 0.86, 0.08, 0.74, 0, F.col('fur'), 'fur');
    F.box(0, 0.42, -0.36, 0.9, 0.95, 0.08, 0, F.col('rust'), 'rust');                                     /* a plate back */
    for (const sx of [-1, 1]) { F.box(sx * 0.43, 0.42, 0, 0.06, 0.3, 0.76, 0, F.col('scrap'), 'metal');
      F.rod(sx * 0.4, 1.3, -0.36, sx * 0.58, 1.55, -0.3, 0.07, F.col('ivory'), 'bone');                     /* the aurochs horns */
      F.rod(sx * 0.58, 1.55, -0.3, sx * 0.48, 1.88, -0.32, 0.04, F.col('ivory'), 'bone'); }
    F.ball(0, 1.32, -0.33, 0.14, F.col('bone'), 'bone');
    F.box(0, 0.5, 0.15, 0.8, 0.03, 0.55, 0, F.col('furPale'), 'fur');
  }
});
FURN({
  key: 'fellgang_court_spear_rack', name: 'Rack of ivory spears and plate shields', culture: 'fellgang', tier: 'court', type: 'weapon', setting: 'indoor',
  rooms: ['hall', 'living', 'barracks'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['metal', 'bone', 'hide'], w: 1.6, d: 0.4, h: 2.1, variants: 1,
  build: function (F) {
    for (const y of [0.3, 1.5]) F.rod(-0.75, y, -0.14, 0.75, y, -0.14, 0.02, F.col('scrap'), 'metal');
    for (let i = 0; i < 5; i++) { const x = -0.6 + i * 0.3;
      F.rod(x, 0.05, -0.1, x + 0.02, 2.0, -0.16, 0.022, F.col('ivory'), 'bone'); F.cone(x + 0.02, 1.98, -0.16, 0.03, 0.12, 0, F.col('spike'), 'metal'); }
    for (const sx of [-1, 1]) { F.box(sx * 0.42, 0.25, -0.03, 0.5, 0.72, 0.04, 0, F.col('paintWhite'), 'metal'); F.ball(sx * 0.42, 0.61, 0.0, 0.05, F.col('bolt'), 'metal'); }   /* Ancient white plate shields, leaned */
  }
});
FURN({
  key: 'fellgang_common_count_board', name: 'The count board: the tolls tallied', culture: 'fellgang', tier: 'common', type: 'board', job: 'customs', setting: 'indoor',
  rooms: ['hall', 'office', 'store'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['metal', 'timber', 'hide'], w: 1.8, d: 0.25, h: 1.8, variants: 1,
  build: function (F) {
    F.box(0, 0.2, -0.1, 1.8, 1.55, 0.04, 0, F.col('timberGrey'), 'wood');
    for (let r = 0; r < 6; r++) for (let i = 0; i < 14; i++) { const x = -0.78 + i * 0.12, y = 0.36 + r * 0.22;
      if ((i * 7 + r * 3) % 5) F.box(x, y, -0.075, 0.025, 0.14, 0.01, 0, F.col(i % 5 === 4 ? 'bloodRed' : 'paintWhite'), 'wood'); }   /* tallies in fives */
    F.box(0, 1.62, -0.07, 1.2, 0.1, 0.01, 0, F.col('bloodRed'), 'wood');
    F.blob(0.7, 0.02, -0.03, 0.09, 0.18, 0, F.col('hide'), 'hide');                                       /* the toll bag */
  }
});
FURN({
  key: 'fellgang_poor_salvage_bin', name: 'Bin of sorted salvage', culture: 'fellgang', tier: 'poor', type: 'storage', setting: 'indoor',
  rooms: ['store', 'workshop'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['metal', 'rustSteel'], w: 1.2, d: 0.7, h: 0.7, variants: 1,
  build: function (F) {
    F.box(0, 0, 0, 1.2, 0.5, 0.7, 0, F.col('rust'), 'rust');
    for (let i = 0; i < 6; i++) F.rod(-0.5 + i * 0.18, 0.45, -0.2, -0.45 + i * 0.18, 0.62, 0.15, 0.02, F.col(i % 2 ? 'scrap' : 'bolt'), 'metal');   /* pipe offcuts */
    F.box(0.25, 0.5, 0, 0.5, 0.04, 0.4, 0.3, F.col('scrapDark'), 'metal');
    F.cyl(-0.3, 0.5, 0.05, 0.16, 0.08, 0, F.col('rustBlack'), 'metal');                                  /* a coil of cable */
  }
});

/* ---------------------------------------------------------------- Tier 4 specialist Fellgang trades (Copper-Glacier cold-smiths, Blakhed ropewalk & Icegarth, Kradz cavers) */
FURN({
  key: 'fellgang_common_malachite_cold_bench', name: 'Copper-Glacier malachite cold-smithing bench and stake anvil', culture: 'fellgang', tier: 'common', type: 'workstation', role: 'workbench', job: 'smithing', setting: 'both',
  rooms: ['smithy', 'workshop', 'yard'], anchor: 'wall', clearance: { front: 0.85 },
  materials: ['timber', 'stone', 'metal', 'rustSteel', 'bronze', 'jade'], w: 1.78, d: 0.76, h: 1.24, variants: 1,
  build: function (F) {
    /* Heavy bell-fir & bolted highway-sign bench of the Copper-Glacier "smiths of the cold work": stone stake-block, hammered copper sheet & malachite/azurite ore bin */
    for (const sx of [-0.78, 0.78]) {
      F.box(sx, 0, -0.26, 0.10, 0.76, 0.10, 0, F.col('timberGrey'), 'wood');
      F.box(sx, 0, 0.26, 0.10, 0.76, 0.10, 0, F.col('timberGrey'), 'wood');
    }
    F.box(0, 0.76, 0, 1.76, 0.07, 0.74, 0, F.col('timberBlack'), 'wood');
    F.box(0, 0.58, 0.365, 1.66, 0.18, 0.02, 0, F.col('signOchre'), 'metal');
    for (let i = 0; i < 6; i++) F.ball(-0.70 + i * 0.28, 0.67, 0.38, 0.016, F.col('bolt'), 'metal');
    /* Fell-granite stake block + polished bog-iron raising horn + hammered copper cauldron half-raised */
    F.frustum(-0.42, 0.83, -0.02, 0.18, 0.15, 0.16, 0, F.col('stoneDark'), 'stone', 6);
    F.beam(-0.56, 1.03, -0.02, -0.24, 1.05, -0.02, 0.06, 0.07, F.col('scrap'), 'metal');
    F.lathe(0.06, 0.83, 0.04, [[0.11, 0], [0.19, 0.08], [0.17, 0.17]], 0, F.col('copperCold'), 'bronze', { nu: 16, lobes: { n: 12, amp: 0.03 } });
    /* Cold-planishing hammer, plate shears & riveted copper sheet */
    F.rod(-0.18, 0.85, 0.20, -0.02, 0.85, 0.14, 0.012, F.col('timberGrey'), 'wood');
    F.box(-0.02, 0.84, 0.14, 0.04, 0.04, 0.10, 0.3, F.col('bolt'), 'metal');
    F.box(0.46, 0.83, 0.12, 0.32, 0.02, 0.24, -0.1, F.col('copperCold'), 'bronze');
    /* Back tool-board + floor ore box heaped with raw green malachite & blue azurite nodules */
    F.box(0, 0.83, -0.34, 1.70, 0.38, 0.04, 0, F.col('rust'), 'rust');
    for (let k = 0; k < 5; k++) F.rod(-0.60 + k * 0.30, 0.90, -0.31, -0.60 + k * 0.30, 1.14, -0.31, 0.012, F.col('scrap'), 'metal');
    F.box(0.44, 0, 0.04, 0.52, 0.34, 0.44, 0, F.col('scrapDark'), 'metal');
    for (let m = 0; m < 7; m++) {
      const a = m * 1.1;
      F.blob(0.44 + Math.cos(a) * 0.13, 0.36, 0.04 + Math.sin(a) * 0.10, 0.065, 0.07, a, F.col(m % 3 === 0 ? 'azurite' : 'malachite'), 'jade');
    }
  }
});

FURN({
  key: 'fellgang_common_ropewalk_frame', name: 'Blakhed ropewalk strand-twister jack and laying top', culture: 'fellgang', tier: 'common', type: 'workstation', job: 'ropemaking', setting: 'both',
  rooms: ['workshop', 'yard', 'store'], anchor: 'floor', clearance: { front: 0.75, back: 0.75 },
  materials: ['timber', 'metal', 'rustSteel', 'rope'], w: 2.36, d: 0.78, h: 1.38, variants: 1,
  build: function (F) {
    /* Bell-fir trestle bed, riveted highway-sign headstock with 3 planetary strand hooks, sliding 4-grooved wooden laying-top cone & coiled hemp hawser */
    for (const sx of [-0.98, 0.98]) {
      F.beam(sx, 0, -0.32, sx, 0.86, -0.10, 0.08, 0.08, F.col('timberGrey'), 'wood');
      F.beam(sx, 0, 0.32, sx, 0.86, 0.10, 0.08, 0.08, F.col('timberGrey'), 'wood');
      F.box(sx, 0.84, 0, 0.12, 0.08, 0.48, 0, F.col('timberBlack'), 'wood');
    }
    for (const sz of [-0.14, 0.14]) F.box(0, 0.82, sz, 2.16, 0.06, 0.07, 0, F.col('timberGrey'), 'wood');
    /* Left headstock gear housing cut from yellow hazard roadsign plate + iron crank & 3 strand hooks */
    F.box(-0.98, 0.92, 0, 0.14, 0.42, 0.44, 0, F.col('signOchre'), 'metal');
    F.cyl(-1.06, 1.08, 0, 0.12, 0.03, 0, F.col('rust'), 'rust');
    F.rod(-1.14, 1.10, 0, -1.14, 0.92, 0.14, 0.016, F.col('scrapDark'), 'metal');
    /* Three stretched hemp strands converging into the grooved wooden laying-top cone, emerging as a thick tarred hawser */
    const hooks = [[0.14, 1.24], [-0.14, 1.24], [0, 1.02]];
    for (const [hz, hy] of hooks) {
      F.rod(-0.90, hy, hz, -0.80, hy, hz, 0.012, F.col('bolt'), 'metal');
      F.rod(-0.80, hy, hz, 0.18, 1.12, hz * 0.22, 0.011, F.col('woolDun'), 'rope');
    }
    F.lathe(0.24, 1.02, 0, [[0.035, 0], [0.095, 0.08], [0.085, 0.18]], F.TAU / 4, F.col('timberBlack'), 'wood', { nu: 12, flute: { n: 4, amp: 0.08 } });
    F.rod(0.24, 1.12, 0, 0.98, 1.12, 0, 0.024, F.col('hideDark'), 'rope');
    /* Coiled family "vote-rope" hawser under the bed */
    for (let c = 0; c < 4; c++) {
      const ring = [];
      for (let i = 0; i <= 16; i++) { const a = i * F.TAU / 16; ring.push([0.36 + Math.cos(a) * (0.22 - c * 0.015), 0.03 + c * 0.042, Math.sin(a) * (0.22 - c * 0.015)]); }
      F.tube(ring, 0.022, F.col(c % 2 ? 'woolDun' : 'hideDark'), 'rope', { seg: 6 });
    }
  }
});

FURN({
  key: 'fellgang_common_icehouse_saw_block', name: 'Chimes-Gorge glacier ice sawbuck, tongs and coal-moss chest', culture: 'fellgang', tier: 'common', type: 'workstation', role: 'cold', job: 'warehousing', setting: 'both',
  rooms: ['store', 'workshop', 'yard', 'kitchen'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['timber', 'metal', 'rustSteel', 'glass', 'foliage', 'stone'], w: 1.72, d: 0.86, h: 1.16, variants: 1,
  build: function (F) {
    /* Slate-and-plate insulated coal-moss cold bin ("the Cold is owed") + heavy timber sawbuck clamping a translucent glacier ice block under a toothed bog-iron saw */
    F.box(-0.38, 0, 0, 0.86, 0.62, 0.78, 0, F.col('stoneDark'), 'stone');
    F.box(-0.38, 0, 0.395, 0.82, 0.56, 0.02, 0, F.col('rust'), 'rust');
    F.box(-0.38, 0.56, 0, 0.78, 0.05, 0.70, 0, F.col('coalMoss'), 'plant');
    for (const dx of [-0.54, -0.22]) F.box(dx, 0.60, 0, 0.28, 0.22, 0.44, 0.04, F.col('glacierIce'), 'glass');
    /* Crossed bell-fir sawbuck on the right with a translucent 12 kg glacier ice block half-sawn */
    for (const dz of [-0.28, 0.28]) {
      F.beam(0.24, 0, dz, 0.68, 0.72, dz, 0.06, 0.06, F.col('timberGrey'), 'wood');
      F.beam(0.68, 0, dz, 0.24, 0.72, dz, 0.06, 0.06, F.col('timberGrey'), 'wood');
    }
    F.box(0.46, 0.54, 0, 0.42, 0.30, 0.52, 0, F.col('glacierIce'), 'glass');
    /* Long toothed bog-iron ice-saw biting into the kerf + scissor-hinged iron ice tongs */
    F.box(0.46, 0.82, 0.04, 0.015, 0.12, 0.76, 0, F.col('scrap'), 'metal');
    F.rod(0.46, 0.80, 0.42, 0.46, 0.98, 0.44, 0.020, F.col('timberBlack'), 'wood');
    for (const sx of [-1, 1]) {
      F.tube([[0.12 + sx * 0.08, 0.88, -0.18], [0.12 + sx * 0.14, 1.02, -0.18], [0.12, 1.14, -0.18]], 0.012, F.col('scrapDark'), 'metal', { seg: 6 });
    }
  }
});

FURN({
  key: 'fellgang_common_kradz_waymark_rack', name: 'Kradz cavern-porter enamel waymap rack and fungus lamps', culture: 'fellgang', tier: 'common', type: 'rack', setting: 'indoor',
  rooms: ['hall', 'barracks', 'store', 'study', 'workshop', 'guard'], anchor: 'wall', clearance: { front: 0.65 },
  materials: ['timber', 'metal', 'rustSteel', 'bone', 'rope', 'emissive'], w: 1.56, d: 0.38, h: 1.84, variants: 1,
  build: function (F) {
    /* Dark-clan Kradz shaft-porter wall rack: scratched white-enamel cavern map plates with chalk turn-tallies, abseil coils, and cybercyan glow-fungus bone lanterns */
    for (const sx of [-0.70, 0.70]) F.rod(sx, 0, -0.10, sx, 1.80, -0.10, 0.024, F.col('scrapDark'), 'metal');
    for (const y of [0.36, 1.18, 1.72]) F.box(0, y, -0.06, 1.50, 0.06, 0.18, 0, F.col('timberBlack'), 'wood');
    /* Scratched white-enamel Kradz cavern-branch map plate with chalk directional arrows & bad-air cross marks */
    const ew = F.css(F.col('enamelWhite')), st = F.css(F.col('soot')), rd = F.css(F.col('bloodRed')), cy = F.css(F.col('kradzCyan'));
    F.box(-0.24, 0.52, -0.13, 0.84, 0.58, 0.02, 0, F.col('enamelWhite'), 'metal');
    F.decal(-0.24, 0.54, -0.115, 0.78, 0.54, 0, 'fell-kradz-waymap', function (g, W, H) {
      g.fillStyle = ew; g.fillRect(0, 0, W, H);
      g.strokeStyle = st; g.lineWidth = 3; g.strokeRect(4, 4, W - 8, H - 8);
      /* Branching shaft & cavern gallery lines + turn-tally strokes */
      g.lineWidth = 4;
      g.beginPath();
      g.moveTo(W * 0.14, H * 0.18); g.lineTo(W * 0.48, H * 0.48); g.lineTo(W * 0.86, H * 0.30);
      g.moveTo(W * 0.48, H * 0.48); g.lineTo(W * 0.48, H * 0.84); g.lineTo(W * 0.78, H * 0.84);
      g.stroke();
      /* Bad-air red cross warning on blind branch + cyan safe-vent ring */
      g.strokeStyle = rd; g.beginPath();
      g.moveTo(W * 0.78, H * 0.22); g.lineTo(W * 0.90, H * 0.38);
      g.moveTo(W * 0.90, H * 0.22); g.lineTo(W * 0.78, H * 0.38); g.stroke();
      g.strokeStyle = cy; g.beginPath(); g.arc(W * 0.22, H * 0.74, H * 0.12, 0, Math.PI * 2); g.stroke();
      g.strokeStyle = st; g.lineWidth = 2.5;
      for (let t = 0; t < 5; t++) { g.beginPath(); g.moveTo(W * (0.12 + t * 0.04), H * 0.42); g.lineTo(W * (0.12 + t * 0.04), H * 0.56); g.stroke(); }
    }, 'metal');
    /* Coiled abseil hemp line on iron peg + 2 cave-bone & pierced-tin cage lanterns glowing pale cybercyan fungus light */
    for (let k = 0; k < 3; k++) F.cyl(0.44, 0.74 + k * 0.03, -0.02, 0.14 - k * 0.015, 0.028, 0, F.col('woolDun'), 'rope');
    for (const x of [-0.44, 0.36]) {
      F.rod(x, 1.56, 0.04, x, 1.72, 0.04, 0.008, F.col('scrap'), 'metal');
      F.frustum(x, 1.34, 0.04, 0.08, 0.10, 0.22, 0, F.col('rust'), 'rust', 8);
      for (let r = 0; r < 4; r++) {
        const a = r * F.TAU / 4;
        F.rod(x + Math.cos(a) * 0.085, 1.34, 0.04 + Math.sin(a) * 0.085, x + Math.cos(a) * 0.095, 1.55, 0.04 + Math.sin(a) * 0.095, 0.009, F.col('bone'), 'bone');
      }
      F.ball(x, 1.44, 0.04, 0.055, F.col('kradzCyan'), 'glow');
    }
    F.lamp(0, 1.46, 0.12, 0.5, 4);
  }
});
