/* ======================================================================
   Painted Men (Payntja-Tuka) plateau masterwork furniture:
     Four plateau clans of the Danxia mesas, canyon alcoves & truce-rings
     (kits/painted-men; LORE.md).
   Architectural & cultural laws:
     - HARD LAW: 0 bamboo, 0 kiln-fired pottery/ceramic/terracotta/brick,
       0 Tlingit cedar/formlines/abalone (moved to timpar-kuran).
     - Plateau juniper, canyon-oak, mountain-mahogany & cured bark; pinyon-
       pitch-lined coiled willow water-jugs (tus); hollowed burl coolamon
       troughs; hot-stone willow boiling baskets; Danxia sandstone grinding
       slabs; red ochre, rabbitbrush gold, white pipeclay, lignite & celadonite
       teal body-paint; Korona bird-feather diadems & Pukamani posts; Arnhem
       rarrk cross-hatching, Wandjina cloud-spirits & hand-stencil art (0 letters).
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('painted', { name: 'Painted Men', pack: null,
  influences: 'Arnhem Land rarrk/Pukamani/Lorrkon, Kimberley Wandjina, Western Apache pitch-lined willow tus, Dogon cliff ladders, Ancestral Puebloan Danxia alcoves',
  materials: 'juniper, canyon oak, mountain mahogany, cured bark, coiled willow wicker, pinyon pitch, Danxia sandstone, pronghorn pelt, obsidian, raided iron',
  palette: {
    danxia: 0xa84834, danxiaBuff: 0xc88a5e, bentonite: 0xe6d6c2, cobble: 0x847062,
    juniper: 0x7c543a, juniperDark: 0x523624, juniperPale: 0xa8825c, canyonOak: 0x684832, mahogany: 0x58281e,
    curedBark: 0x8c664a, pitchDark: 0x2e2016, willowCoil: 0xb2925e, bunchgrass: 0xc6a058,
    ochreRed: 0xb53324, rabbitGold: 0xc98724, pipeclay: 0xf4ede0, lignite: 0x181614, celadoniteTeal: 0x267974,
    featherTeal: 0x1e8c82, featherCrimson: 0xc84628, wildSilk: 0xe8dfc8,
    pronghornPelt: 0x8c6848, rawhide: 0xa27852, boneIvory: 0xe8e0cc,
    obsidian: 0x1c1e22, raidedIron: 0x36322e, sageGreen: 0x6d7c54,
    emberGlow: 0xff6e24, lampGlow: 0xffb85c, flame: 0xffb04a, ember: 0xd9762c
  } });
/* END PALETTE */

/* Pure plateau FK.set sheets (0 bamboo, 0 fired clay/ceramic, 0 abalone/copper) */
const PNT_COMMON = {
  emblem: { field: 'ochreRed', edge: 'lignite', band: 'rabbitGold', ink: 'pipeclay', ink2: 'celadoniteTeal' },
  wood: 'juniper', woodDark: 'juniperDark', woodLight: 'juniperPale', woodFam: 'wood',
  cloth: ['ochreRed', 'celadoniteTeal', 'rabbitGold', 'wildSilk'], clothFam: 'cloth',
  accent: 'boneIvory', accentFam: 'bone', metal: 'raidedIron', metalFam: 'metal',
  clay: 'willowCoil', clayFam: 'wicker', stone: 'danxia', stoneFam: 'stone', rope: 'rawhide',
  flame: 'flame', ember: 'ember',
  legs: 'lashed', motif: 'chevron', bedBase: 'woven', seat: 'hide', finial: 'none',
  hearth: 'stone', fire: 'pit', lamp: 'torch', rug: 'hide', screen: 'hide', store: 'sacks',
  shelfFill: 'bundles', rack: 'spears', art: 'shield', art2: 'panel', statue: 'totem', tapestry: 'stripes',
  canopy: false, board: 'bark'
};
const PNT_COURT = Object.assign({}, PNT_COMMON, {
  wood: 'canyonOak', woodDark: 'mahogany', woodLight: 'juniper',
  cloth: ['celadoniteTeal', 'ochreRed', 'rabbitGold', 'pipeclay'],
  accent: 'boneIvory', accentFam: 'bone', motif: 'lozenge', finial: 'disc', rug: 'woven', screen: 'carved'
});

FK.set({ culture: 'painted', tier: 'common', S: PNT_COMMON, names: {
  bed: 'Juniper and pronghorn bed', bench: 'Canyon-oak bench', chair: 'Rawhide-strung seat', stool: 'Juniper block stool', table: 'Juniper slab table',
  low_table: 'Low juniper table', desk: 'Tally table', chest: 'Rawhide-bound bark kist', bookcase: 'Bark bundle shelves', wall_shelves: 'Wicker basket shelves',
  store: 'Coiled willow baskets', hearth: 'Danxia stone hearth', fire: 'Smudge fire ring', lamp: 'Pitch-pine torch stand', candle: 'Tallow stone dish',
  hanging: 'Hanging pitch-torch cage', rug: 'Pronghorn pelt', screen: 'Painted bark screen', counter: 'Barter counter', workbench: 'Knapper\'s bench',
  loom: 'Wild-silk frame', rack: 'Woomera and dart rack', ladder: 'Notched juniper ladder', board: 'Painted bark board', art: 'Hand-stencil bark shield', bowl: 'Burl coolamon bowl',
  jug: 'Pitch-sealed willow tus', books: 'Ochre tally sticks' } });
FK.set({ culture: 'painted', tier: 'court', S: PNT_COURT, names: {
  bed: 'Chief\'s pelt dais', throne: 'Truce-ring chief\'s seat', divan: 'Painted bark settle', table: 'Clan feast slab', low_table: 'Ochre-painted low table',
  desk: 'Elder\'s tally bench', cabinet: 'Rarrk-painted bark press', bookcase: 'Relic shelves', hearth: 'Great truce hearth', fire: 'Raided-iron fire bowl',
  lamp: 'Carved bone torch post', candelabra: 'Multi-branch pitch stand', hanging: 'Feathered torch ring', carpet: 'Woven bunchgrass and silk mat', screen: 'Wandjina bark screen',
  tapestry: 'Rarrk clan hanging', art: 'Great hand-stencil panel', statue: 'Pukamani house post', jug: 'Stoppered pitch tus', bowl: 'Carved mahogany coolamon' } });
FK.set({ culture: 'painted', tier: 'common', roles: 'trade', prefix: 'painted_trade_', S: PNT_COMMON, names: {
  forge: 'Charcoal cold-forge pit', anvil: 'Danxia boulder anvil', trough: 'Hollowed juniper trough', stall: 'Pronghorn pen', hayrack: 'Bunchgrass rack', display: 'Barter steps', armour_stand: 'Cured-bark cuirass post', weapon_rack: 'Woomera and club rack', vat: 'Celadonite steeping vat', still: 'Pitch-distilling pot', bin: 'Wicker amaranth bins', larder: 'Bark cache box', bunk: 'Alcove rawhide bunk', locker: 'Bound bark chest', lathe: 'Bow drill bench', press: 'Pinyon-nut press', kiln: 'Earth-mound roasting pit', grindstone: 'Danxia whetstone', barrel: 'Pitch-tus cradle', altar: 'Ochre clan altar' } });
FK.set({ culture: 'painted', tier: 'common', roles: 'training', prefix: 'painted_training_', S: PNT_COMMON, names: {
  training_dummy: 'Bark-wrapped practice post', archery_butt: 'Bunchgrass dart target' } });

/* Payntja-Tuka rarrk cross-hatching, hand-stencil & Wandjina painters (0 alphabetic letters) */
function pmf_rarrkPaint(g, W, H, barkCol, redCol, pipeCol, tealCol, goldCol, ligCol, mode) {
  g.fillStyle = barkCol;
  g.fillRect(0, 0, W, H);
  const pad = Math.max(3, Math.min(W, H) * 0.07);
  g.strokeStyle = pipeCol;
  g.lineWidth = Math.max(1.5, Math.min(W, H) * 0.03);
  g.strokeRect(pad, pad, W - pad * 2, H - pad * 2);
  /* fine Arnhem rarrk diagonal cross-hatched registers */
  const cols = [redCol, goldCol, tealCol, ligCol];
  const bands = 4, bh = (H - pad * 2) / bands;
  for (let b = 0; b < bands; b++) {
    const y0 = pad + b * bh;
    g.fillStyle = cols[b % cols.length];
    g.fillRect(pad * 1.2, y0 + 2, W - pad * 2.4, bh - 4);
    g.strokeStyle = pipeCol;
    g.lineWidth = 1.2;
    g.beginPath();
    const step = Math.max(6, Math.round(W * 0.05));
    for (let x = -H; x < W + H; x += step) {
      if (b % 2 === 0) { g.moveTo(x, y0 + 2); g.lineTo(x + bh, y0 + bh - 2); }
      else { g.moveTo(x + bh, y0 + 2); g.lineTo(x, y0 + bh - 2); }
    }
    g.stroke();
  }
  const cx = W * 0.5, cy = H * 0.5, R = Math.min(W, H) * 0.28;
  if (mode === 'wandjina') {
    /* haloed mouthless cloud-spirit Wandjina face */
    g.fillStyle = pipeCol;
    g.beginPath(); g.arc(cx, cy, R * 1.15, 0, Math.PI * 2); g.fill();
    g.strokeStyle = redCol; g.lineWidth = Math.max(2, R * 0.14);
    g.beginPath(); g.arc(cx, cy, R * 1.24, Math.PI * 0.85, Math.PI * 2.15); g.stroke();
    for (let ray = 0; ray <= 12; ray++) {
      const a = Math.PI * 0.85 + (ray / 12) * Math.PI * 1.30;
      g.beginPath();
      g.moveTo(cx + Math.cos(a) * R * 1.24, cy + Math.sin(a) * R * 1.24);
      g.lineTo(cx + Math.cos(a) * R * 1.52, cy + Math.sin(a) * R * 1.52);
      g.stroke();
    }
    g.fillStyle = ligCol;
    for (const sx of [-0.42, 0.42]) {
      g.beginPath(); g.ellipse(cx + sx * R, cy - R * 0.10, R * 0.26, R * 0.34, 0, 0, Math.PI * 2); g.fill();
    }
    g.fillStyle = tealCol;
    g.fillRect(cx - R * 0.09, cy - R * 0.12, R * 0.18, R * 0.62);
  } else {
    /* Payntja-Tuka blown pipeclay & ochre hand-stencil medallion */
    g.fillStyle = redCol;
    g.beginPath(); g.arc(cx, cy, R * 1.12, 0, Math.PI * 2); g.fill();
    g.fillStyle = pipeCol;
    g.beginPath(); g.ellipse(cx, cy + R * 0.18, R * 0.34, R * 0.38, 0, 0, Math.PI * 2); g.fill();
    const fings = [[-0.48, -0.05, -0.5], [-0.24, -0.42, -0.2], [0, -0.52, 0], [0.24, -0.44, 0.2], [0.46, -0.18, 0.45]];
    for (const [fx, fy, rot] of fings) {
      g.save(); g.translate(cx + fx * R, cy + fy * R); g.rotate(rot);
      g.beginPath(); g.ellipse(0, 0, R * 0.10, R * 0.34, 0, 0, Math.PI * 2); g.fill();
      g.restore();
    }
  }
}

function pmf_ring(F, x, y, z, R, rTube, col, fam, segs) {
  const n = segs || 14, pts = [];
  for (let i = 0; i <= n; i++) {
    const a = (i / n) * F.TAU;
    pts.push([x + Math.cos(a) * R, y, z + Math.sin(a) * R]);
  }
  F.tube(pts, rTube, col, fam, { seg: 7 });
}

/* ================================================================ 15 PROMOTED PLATEAU PIECES (upgraded from 39-pm-furn.js) */

/* 1. painted_pitch_tus_rack */
FURN({
  key: 'painted_pitch_tus_rack', name: 'Pinyon-pitch coiled willow tus water-jug rack',
  culture: 'painted', tier: 'common', type: 'vessel', role: 'pots', setting: 'both',
  rooms: ['kitchen', 'larder', 'storage', 'hall', 'cottage', 'yard'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['timber', 'wicker', 'rope'], w: 1.28, d: 0.52, h: 1.18, variants: 2,
  build: function (F) {
    for (const sx of [-0.54, 0.54]) for (const sz of [-0.19, 0.19]) {
      F.cyl(sx, 0, sz, 0.036, 0.94, 0, F.col('juniperDark'), 'wood');
    }
    F.box(0, 0.24, 0, 1.20, 0.05, 0.44, 0, F.col('juniper'), 'wood');
    F.box(0, 0.72, 0, 1.20, 0.05, 0.42, 0, F.col('juniper'), 'wood');
    /* five sculpted biconical Apache-style coiled willow tus jugs glazed in dark pinyon pitch */
    for (const [jx, jy] of [[-0.34, 0.29], [0, 0.29], [0.34, 0.29], [-0.20, 0.77], [0.20, 0.77]]) {
      F.lathe(jx, jy, 0, [
        [0.045, 0], [0.135, 0.12], [0.128, 0.24], [0.055, 0.33], [0.072, 0.39]
      ], 0, F.col('pitchDark'), 'wicker', { nu: 14 });
      pmf_ring(F, jx, jy + 0.26, 0, 0.105, 0.011, F.col('rawhide'), 'rope', 12);
      F.cyl(jx, jy + 0.39, 0, 0.048, 0.025, 0, F.col('bunchgrass'), 'wicker');
    }
  }
});

/* 2. painted_burl_coolamon_set */
FURN({
  key: 'painted_burl_coolamon_set', name: 'Nested carved canyon-oak burl coolamon winnowing troughs',
  culture: 'painted', tier: 'poor', type: 'vessel', role: 'basket', setting: 'both',
  rooms: ['kitchen', 'larder', 'hall', 'cottage', 'workshop', 'yard'], anchor: 'floor', clearance: { front: 0.45 },
  materials: ['stone', 'timber', 'food'], w: 0.96, d: 0.56, h: 0.44, variants: 2,
  build: function (F) {
    F.box(0, 0, 0, 0.88, 0.10, 0.48, 0, F.col('danxiaBuff'), 'stone');
    /* two curved hollowed burl coolamon troughs via F.tube + gathered seeds */
    for (const [cx, cz, len, r, col] of [[-0.14, -0.02, 0.52, 0.14, 'canyonOak'], [0.22, 0.04, 0.38, 0.11, 'juniper']]) {
      F.tube([
        [cx - len * 0.46, 0.24, cz], [cx, 0.15, cz], [cx + len * 0.46, 0.24, cz]
      ], (t) => r * (0.55 + Math.sin(t * Math.PI) * 0.55), F.col(col), 'wood', { seg: 10 });
    }
    F.ell(-0.14, 0.23, -0.02, 0.14, 0.035, 0.08, 0, F.col('rabbitGold'), 'food');
    F.ell(0.22, 0.22, 0.04, 0.10, 0.03, 0.06, 0, F.col('ochreRed'), 'food');
  }
});

/* 3. painted_rarrk_bark_screen */
FURN({
  key: 'painted_rarrk_bark_screen', name: 'Cured canyon-oak bark screen painted in five-colour rarrk',
  culture: 'painted', tier: 'common', type: 'screen', role: 'screen', setting: 'both',
  rooms: ['hall', 'bedroom', 'shrine', 'living', 'cottage'], anchor: 'floor', clearance: { front: 0.45 },
  materials: ['stone', 'timber', 'bark', 'rope'], w: 1.46, d: 0.38, h: 1.76, variants: 2,
  build: function (F) {
    for (const sx of [-0.58, 0.58]) {
      F.box(sx, 0, 0, 0.14, 0.10, 0.36, 0, F.col('danxia'), 'stone');
      F.cyl(sx, 0.10, 0, 0.042, 1.62, 0, F.col('juniperDark'), 'wood');
      pmf_ring(F, sx, 1.64, 0, 0.050, 0.014, F.col('rawhide'), 'rope', 10);
    }
    F.rod(-0.66, 1.66, 0, 0.66, 1.66, 0, 0.034, F.col('juniper'), 'wood');
    F.rod(-0.64, 0.24, 0, 0.64, 0.24, 0, 0.028, F.col('juniper'), 'wood');
    F.box(0, 0.26, 0, 1.06, 1.36, 0.035, 0, F.col('curedBark'), 'bark');
    const cBark = F.css(F.col('curedBark')), cRed = F.css(F.col('ochreRed')), cPipe = F.css(F.col('pipeclay')),
      cTeal = F.css(F.col('celadoniteTeal')), cGold = F.css(F.col('rabbitGold')), cLig = F.css(F.col('lignite'));
    F.decal(0, 0.30, 0.022, 0.98, 1.28, 0, 'pm_rarrk_screen_' + F.variant, function (g, W, H) {
      pmf_rarrkPaint(g, W, H, cBark, cRed, cPipe, cTeal, cGold, cLig, F.variant ? 'wandjina' : 'hand');
    }, 'bark');
  }
});

/* 4. painted_ochre_grinding_slab */
FURN({
  key: 'painted_ochre_grinding_slab', name: 'Hollowed Danxia pigment-grinding slab and four-colour cakes',
  culture: 'painted', tier: 'common', type: 'workstation', role: 'mill', setting: 'both', job: 'dyeing',
  rooms: ['workshop', 'shrine', 'yard', 'hall', 'cottage'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['stone', 'wicker'], w: 1.12, d: 0.74, h: 0.46, variants: 2,
  build: function (F) {
    F.box(0, 0, 0, 1.04, 0.20, 0.66, 0, F.col('danxia'), 'stone');
    F.lathe(-0.10, 0.20, 0, [[0.34, 0], [0.36, 0.08], [0.28, 0.08], [0.24, 0.03]], 0, F.col('danxiaBuff'), 'stone', { nu: 16 });
    const cols = ['ochreRed', 'rabbitGold', 'pipeclay', 'celadoniteTeal'];
    for (let i = 0; i < 4; i++) {
      const a = i * F.TAU / 4 + 0.4;
      F.lathe(-0.10 + Math.cos(a) * 0.14, 0.24, Math.sin(a) * 0.14, [[0.055, 0], [0.060, 0.04], [0.048, 0.055]], 0, F.col(cols[i]), 'stone', { nu: 12 });
    }
    F.lathe(-0.10, 0.25, 0, [[0.045, 0], [0.055, 0.09], [0.035, 0.16]], 0, F.col('cobble'), 'stone', { nu: 12 });
    F.lathe(0.36, 0.20, 0.04, [[0.09, 0], [0.13, 0.10], [0.12, 0.18]], 0, F.col('willowCoil'), 'wicker', { nu: 12 });
  }
});

/* 5. painted_woomera_dart_rack */
FURN({
  key: 'painted_woomera_dart_rack', name: 'Mountain-mahogany woomera spear-thrower and obsidian dart rack',
  culture: 'painted', tier: 'common', type: 'rack', role: 'weapon_rack', setting: 'both', job: 'knapping',
  rooms: ['hall', 'barracks', 'workshop', 'cottage', 'yard'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['stone', 'timber', 'obsidian', 'bone'], w: 1.34, d: 0.48, h: 1.78, variants: 2,
  build: function (F) {
    for (const sx of [-0.54, 0.54]) {
      F.box(sx, 0, 0, 0.15, 0.10, 0.42, 0, F.col('danxia'), 'stone');
      F.cyl(sx, 0.10, 0, 0.040, 1.38, 0, F.col('juniperDark'), 'wood');
    }
    F.box(0, 0.28, 0, 1.20, 0.055, 0.28, 0, F.col('juniper'), 'wood');
    F.box(0, 1.18, 0, 1.20, 0.055, 0.18, 0, F.col('juniper'), 'wood');
    for (let i = -2; i <= 2; i++) {
      const x = i * 0.20;
      F.rod(x, 0.34, -0.03, x, 1.62, 0.02, 0.013, F.col('willowCoil'), 'wood');
      F.cone(x, 1.62, 0.02, 0.026, 0.13, 0, F.col('obsidian'), 'obsidian');
    }
    /* two sculpted leaf-curved mahogany woomera spear-throwers with bone pegs */
    for (const sx of [-0.32, 0.32]) {
      F.tube([[sx, 0.34, 0.09], [sx + 0.02, 0.76, 0.12], [sx, 1.14, 0.08]],
        (t) => 0.020 + Math.sin(t * Math.PI) * 0.032, F.col('mahogany'), 'wood', { seg: 8 });
      F.cone(sx, 1.14, 0.06, 0.014, 0.04, 0, F.col('boneIvory'), 'bone');
    }
  }
});

/* 6. painted_bark_shield_stand */
FURN({
  key: 'painted_bark_shield_stand', name: 'Hand-stencilled bark shield and whirling bullroarer stand',
  culture: 'painted', tier: 'common', type: 'rack', role: 'rack', setting: 'both',
  rooms: ['hall', 'barracks', 'shrine', 'cottage', 'yard'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['timber', 'bark', 'rope'], w: 1.26, d: 0.48, h: 1.54, variants: 2,
  build: function (F) {
    F.box(0, 0, 0, 1.18, 0.10, 0.42, 0, F.col('juniperDark'), 'wood');
    for (const sx of [-0.48, 0.48]) F.cyl(sx, 0.10, -0.08, 0.040, 1.34, 0, F.col('juniper'), 'wood');
    F.rod(-0.56, 1.40, -0.08, 0.56, 1.40, -0.08, 0.032, F.col('juniperDark'), 'wood');
    const cBark = F.css(F.col('curedBark')), cRed = F.css(F.col('ochreRed')), cPipe = F.css(F.col('pipeclay')),
      cTeal = F.css(F.col('celadoniteTeal')), cGold = F.css(F.col('rabbitGold')), cLig = F.css(F.col('lignite'));
    for (const sx of [-0.30, 0.30]) {
      F.ell(sx, 0.74, 0.04, 0.20, 0.50, 0.03, 0, F.col('curedBark'), 'bark');
      F.decal(sx, 0.38, 0.072, 0.28, 0.72, 0, 'pm_shield_stencil_' + (sx < 0 ? 0 : 1), function (g, W, H) {
        pmf_rarrkPaint(g, W, H, cBark, sx < 0 ? cRed : cTeal, cPipe, cTeal, cGold, cLig, 'hand');
      }, 'bark');
    }
    F.rod(0, 0.90, -0.02, 0, 1.39, -0.02, 0.007, F.col('rawhide'), 'rope');
    F.ell(0, 0.68, -0.02, 0.048, 0.22, 0.014, 0, F.col('mahogany'), 'wood');
  }
});

/* 7. painted_pukamani_indoor_post */
FURN({
  key: 'painted_pukamani_indoor_post', name: 'Carved and Korona-feathered Pukamani clan post',
  culture: 'painted', tier: 'court', type: 'shrine', role: 'shrine', setting: 'both', job: 'worship',
  rooms: ['hall', 'shrine', 'temple', 'court', 'yard'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['stone', 'timber', 'cloth', 'rope'], w: 0.68, d: 0.68, h: 2.08, variants: 2,
  build: function (F) {
    F.cyl(0, 0, 0, 0.28, 0.14, 0, F.col('danxia'), 'stone');
    /* waisted carved Pukamani ironwood post with geometric ochre/pipeclay/teal rings */
    F.lathe(0, 0.14, 0, [
      [0.15, 0], [0.15, 0.52], [0.085, 0.64], [0.085, 0.78], [0.155, 0.90],
      [0.155, 1.34], [0.09, 1.44], [0.16, 1.56], [0.145, 1.70]
    ], 0, F.col('canyonOak'), 'wood', { nu: 18 });
    for (const [ry, col] of [[0.42, 'ochreRed'], [1.08, 'pipeclay'], [1.30, 'celadoniteTeal'], [1.62, 'rabbitGold']]) {
      pmf_ring(F, 0, ry, 0, 0.158, 0.018, F.col(col), 'rope', 16);
    }
    for (let i = 0; i < 8; i++) {
      const a = (i / 8) * F.TAU;
      F.tube([
        [Math.cos(a) * 0.11, 1.82, Math.sin(a) * 0.11],
        [Math.cos(a) * 0.24, 2.05, Math.sin(a) * 0.24]
      ], 0.022, F.col(i % 2 === 0 ? 'featherTeal' : 'featherCrimson'), 'cloth', { seg: 6 });
    }
  }
});

/* 8. painted_feather_diadem_perch */
FURN({
  key: 'painted_feather_diadem_perch', name: 'Iridescent Korona-feather diadem and body-stamp perch',
  culture: 'painted', tier: 'court', type: 'shrine', role: 'shrine', setting: 'indoor',
  rooms: ['bedroom', 'hall', 'shrine', 'court'], anchor: 'floor', clearance: { front: 0.45 },
  materials: ['stone', 'timber', 'bark', 'cloth'], w: 0.78, d: 0.52, h: 1.44, variants: 2,
  build: function (F) {
    F.box(0, 0, 0, 0.64, 0.10, 0.44, 0, F.col('danxiaBuff'), 'stone');
    F.lathe(0, 0.10, 0, [[0.06, 0], [0.04, 0.45], [0.045, 0.88]], 0, F.col('mahogany'), 'wood', { nu: 12 });
    F.lathe(0, 0.98, 0, [[0.14, 0], [0.17, 0.10], [0.15, 0.20]], 0, F.col('curedBark'), 'bark', { nu: 16 });
    for (let i = 0; i < 8; i++) {
      const a = (i / 8) * F.TAU;
      F.tube([
        [Math.cos(a) * 0.14, 1.18, Math.sin(a) * 0.14],
        [Math.cos(a) * 0.23, 1.41, Math.sin(a) * 0.23]
      ], 0.020, F.col(i % 2 === 0 ? 'featherTeal' : 'featherCrimson'), 'cloth', { seg: 6 });
    }
    for (const [sx, col] of [[-0.20, 'ochreRed'], [0.20, 'celadoniteTeal']]) {
      F.box(sx, 0.10, 0.08, 0.14, 0.07, 0.14, 0, F.col(col), 'wood');
    }
  }
});

/* 9. painted_sage_smudge_pit */
FURN({
  key: 'painted_sage_smudge_pit', name: 'Danxia-slab plateau sage and juniper smudge hearth',
  culture: 'painted', tier: 'common', type: 'stove', role: 'hearth', setting: 'both',
  rooms: ['hall', 'shrine', 'kitchen', 'cottage', 'living', 'yard'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['stone', 'timber', 'foliage', 'emissive'], w: 1.36, d: 1.36, h: 0.48, variants: 2,
  build: function (F) {
    F.lathe(0, 0, 0, [[0.64, 0], [0.66, 0.14], [0.56, 0.20], [0.44, 0.10]], 0, F.col('danxia'), 'stone', { nu: 18 });
    F.ell(0, 0.18, 0, 0.36, 0.06, 0.36, 0, F.col('emberGlow'), 'glow');
    F.rod(-0.22, 0.22, -0.08, 0.22, 0.28, 0.10, 0.048, F.col('sageGreen'), 'plant');
    F.rod(-0.18, 0.24, 0.12, 0.20, 0.22, -0.10, 0.042, F.col('juniper'), 'wood');
    F.cone(0, 0.26, 0, 0.11, 0.18, 0, F.col('lampGlow'), 'glow');
    F.lamp(0, 0.38, 0, 1.0, 8);
  }
});

/* 10. painted_pronghorn_pelt_bed */
FURN({
  key: 'painted_pronghorn_pelt_bed', name: 'Juniper rawhide-webbed and pronghorn-pelt sleeping berth',
  culture: 'painted', tier: 'common', type: 'bed', role: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'cottage', 'living', 'hall', 'barracks', 'dormitory'], anchor: 'floor', clearance: { front: 0.55 },
  materials: ['timber', 'bark', 'thatch', 'hide', 'cloth'], w: 1.14, d: 1.88, h: 0.74, variants: 2,
  build: function (F) {
    for (const sx of [-0.48, 0.48]) for (const sz of [-0.82, 0.82]) {
      F.cyl(sx, 0, sz, 0.048, sz < 0 ? 0.70 : 0.34, 0, F.col('juniperDark'), 'wood');
    }
    F.box(0, 0.28, 0, 1.06, 0.07, 1.78, 0, F.col('juniper'), 'wood');
    F.box(0, 0.35, 0, 0.98, 0.05, 1.68, 0, F.col('bunchgrass'), 'thatch');
    F.pillow(0, 0.46, 0.02, 0.94, 0.12, 1.58, 0, F.col('pronghornPelt'), 'hide', { side: 0.4, puff: 0.4 });
    F.bolster(0, 0.56, -0.64, 0.80, 0.09, 0, F.col(F.variant ? 'celadoniteTeal' : 'ochreRed'), 'cloth');
    F.box(0, 0.36, -0.84, 1.00, 0.34, 0.045, 0, F.col('curedBark'), 'bark');
  }
});

/* 11. painted_hotstone_boiling_basket */
FURN({
  key: 'painted_hotstone_boiling_basket', name: 'Watertight coiled willow hot-stone boiling basket and tongs',
  culture: 'painted', tier: 'poor', type: 'workstation', role: 'vat', setting: 'both', job: 'baking',
  rooms: ['kitchen', 'hall', 'cottage', 'yard', 'tavern'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['stone', 'wicker', 'timber', 'emissive'], w: 1.16, d: 0.76, h: 0.62, variants: 2,
  build: function (F) {
    F.box(0, 0, 0, 1.08, 0.09, 0.68, 0, F.col('danxiaBuff'), 'stone');
    F.lathe(-0.22, 0.09, 0, [[0.20, 0], [0.27, 0.22], [0.28, 0.46], [0.25, 0.48]], 0, F.col('willowCoil'), 'wicker', { nu: 16 });
    pmf_ring(F, -0.22, 0.56, 0, 0.26, 0.022, F.col('pitchDark'), 'wicker', 16);
    /* heated glowing river cobbles & forked hardwood stone-lifting tongs */
    F.lathe(0.26, 0.09, 0, [[0.22, 0], [0.20, 0.10], [0.14, 0.10]], 0, F.col('cobble'), 'stone', { nu: 12 });
    for (let c = 0; c < 3; c++) {
      const a = c * 2.1;
      F.ball(0.26 + Math.cos(a) * 0.07, 0.21, Math.sin(a) * 0.07, 0.048, F.col('emberGlow'), 'glow');
    }
    F.rod(0.06, 0.26, 0.14, 0.46, 0.34, 0.04, 0.016, F.col('mahogany'), 'wood');
    F.rod(0.06, 0.24, 0.10, 0.46, 0.34, 0.04, 0.016, F.col('mahogany'), 'wood');
  }
});

/* 12. painted_amaranth_mano_metate */
FURN({
  key: 'painted_amaranth_mano_metate', name: 'Basin-amaranth and pinyon Danxia mano-and-metate trough',
  culture: 'painted', tier: 'poor', type: 'workstation', role: 'mill', setting: 'both', job: 'milling',
  rooms: ['kitchen', 'larder', 'workshop', 'cottage', 'yard', 'storage'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['stone', 'wicker', 'food'], w: 0.98, d: 0.68, h: 0.42, variants: 2,
  build: function (F) {
    F.box(-0.14, 0, 0, 0.58, 0.16, 0.48, 0.06, F.col('danxia'), 'stone');
    F.beam(-0.14, 0.22, -0.18, -0.14, 0.14, 0.18, 0.46, 0.06, F.col('danxiaBuff'), 'stone');
    F.rod(-0.30, 0.23, -0.02, 0.02, 0.23, -0.02, 0.045, F.col('cobble'), 'stone');
    F.lathe(0.28, 0, 0.04, [[0.11, 0], [0.16, 0.14], [0.15, 0.26]], 0, F.col('willowCoil'), 'wicker', { nu: 14 });
    F.ell(0.28, 0.25, 0.04, 0.12, 0.04, 0.12, 0, F.col('rabbitGold'), 'food');
  }
});

/* 13. painted_raided_iron_kettle */
FURN({
  key: 'painted_raided_iron_kettle', name: 'Raided lowland iron cauldron on peeled juniper tripod',
  culture: 'painted', tier: 'common', type: 'stove', role: 'hearth', setting: 'both',
  rooms: ['kitchen', 'hall', 'cottage', 'yard', 'tavern'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['stone', 'timber', 'metal', 'rope', 'emissive'], w: 1.28, d: 1.28, h: 1.52, variants: 2,
  build: function (F) {
    F.lathe(0, 0, 0, [[0, 0], [0.48, 0], [0.50, 0.12], [0.38, 0.14], [0.33, 0.04], [0, 0.04]], 0, F.col('cobble'), 'stone', { nu: 16 });
    F.ell(0, 0.14, 0, 0.30, 0.05, 0.30, 0, F.col('emberGlow'), 'glow');
    for (let i = 0; i < 3; i++) {
      const a = (i / 3) * F.TAU;
      F.rod(Math.cos(a) * 0.54, 0, Math.sin(a) * 0.54, Math.cos(a) * 0.05, 1.46, Math.sin(a) * 0.05, 0.032, F.col('juniper'), 'wood');
    }
    pmf_ring(F, 0, 1.36, 0, 0.07, 0.016, F.col('rawhide'), 'rope', 10);
    F.rod(0, 0.74, 0, 0, 1.36, 0, 0.010, F.col('raidedIron'), 'metal');
    F.lathe(0, 0.40, 0, [[0, 0], [0.14, 0], [0.25, 0.12], [0.23, 0.28], [0.25, 0.33], [0.225, 0.33], [0.205, 0.27], [0.22, 0.12], [0.12, 0.025], [0, 0.025]], 0, F.col('raidedIron'), 'metal', { nu: 16 });
    F.lamp(0, 0.34, 0, 1.0, 8);
  }
});

/* 14. painted_dogon_notched_ladder */
FURN({
  key: 'painted_dogon_notched_ladder', name: 'Notched single-trunk Dogon juniper cliff-and-loft ladder',
  culture: 'painted', tier: 'poor', type: 'ladder', role: 'ladder', setting: 'both',
  rooms: ['hall', 'storage', 'cottage', 'yard', 'barracks'], anchor: 'wall', clearance: { front: 0.6 },
  materials: ['timber'], w: 0.54, d: 0.62, h: 2.18, variants: 1,
  build: function (F) {
    /* heavy V-forked juniper trunk leaning from floor (+z) against cliff/loft ledge (-z) */
    F.tube([[0, 0.04, 0.22], [0, 1.05, 0.02], [0, 1.92, -0.18]], 0.075, F.col('juniper'), 'wood', { seg: 10 });
    F.box(0, 0, 0.22, 0.24, 0.06, 0.14, 0, F.col('juniperDark'), 'wood');
    for (let i = 1; i <= 5; i++) {
      const f = i / 6, y = f * 1.86, z = 0.22 * (1 - f) - 0.18 * f + 0.05;
      F.box(0, y, z, 0.24, 0.055, 0.10, 0, F.col('juniperDark'), 'wood');
    }
    for (const sx of [-1, 1]) {
      F.rod(0, 1.90, -0.18, sx * 0.18, 2.15, -0.26, 0.042, F.col('juniper'), 'wood');
    }
    F.box(0, 1.82, -0.27, 0.44, 0.16, 0.05, 0, F.col('juniperDark'), 'wood');
  }
});

/* 15. painted_drone_pipe_rack */
FURN({
  key: 'painted_drone_pipe_rack', name: 'Ochre-painted hollow canyon-hardwood drone-pipe and bullroarer rack',
  culture: 'painted', tier: 'common', type: 'rack', role: 'rack', setting: 'both', job: 'worship',
  rooms: ['shrine', 'hall', 'living', 'cottage', 'yard'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['stone', 'timber', 'rope'], w: 1.36, d: 0.52, h: 1.74, variants: 2,
  build: function (F) {
    for (const sx of [-0.56, 0.56]) {
      F.box(sx, 0, 0, 0.16, 0.10, 0.44, 0, F.col('danxiaBuff'), 'stone');
      F.cyl(sx, 0.10, 0, 0.042, 1.36, 0, F.col('juniperDark'), 'wood');
    }
    F.box(0, 0.28, 0, 1.06, 0.055, 0.28, 0, F.col('juniper'), 'wood');
    F.box(0, 1.18, 0, 1.06, 0.055, 0.18, 0, F.col('juniper'), 'wood');
    const pipeCols = ['ochreRed', 'celadoniteTeal', 'rabbitGold', 'canyonOak'];
    for (let i = 0; i < 4; i++) {
      const px = -0.33 + i * 0.22;
      /* sculpted flaring hollow eucalyptus/canyon-oak drone-pipes with beeswax mouthpieces */
      F.tube([
        [px, 0.34, 0.07], [px, 0.96, 0.02], [px, 1.68, -0.04]
      ], (t) => 0.046 - 0.020 * t, F.col(pipeCols[i]), 'wood', { seg: 10 });
      pmf_ring(F, px, 1.67, -0.04, 0.028, 0.009, F.col('pitchDark'), 'rope', 10);
    }
    for (const bx of [-0.22, 0.22]) {
      F.rod(bx, 0.88, 0.13, bx, 1.18, 0.13, 0.007, F.col('rawhide'), 'rope');
      F.ell(bx, 0.68, 0.13, 0.042, 0.18, 0.014, 0, F.col('mahogany'), 'wood');
    }
  }
});

/* ================================================================ 6 NEW PLATEAU COURT & CRAFT PIECES */

/* 16. painted_court_wandjina_screen_altar */
FURN({
  key: 'painted_court_wandjina_screen_altar', name: 'Danxia-slab shrine altar with haloed Wandjina cloud-spirit bark screen',
  culture: 'painted', tier: 'court', type: 'altar', role: 'altar', setting: 'indoor', job: 'worship',
  rooms: ['temple', 'shrine', 'court', 'hall'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['stone', 'timber', 'bark', 'foliage', 'emissive'], w: 1.64, d: 0.72, h: 1.88, variants: 2,
  build: function (F) {
    F.box(0, 0, -0.01, 1.60, 0.18, 0.68, 0, F.col('danxia'), 'stone');
    for (const sx of [-0.56, 0.56]) F.box(sx, 0.18, -0.02, 0.32, 0.52, 0.56, 0, F.col('danxiaBuff'), 'stone');
    F.box(0, 0.70, 0, 1.62, 0.09, 0.70, 0, F.col('danxia'), 'stone');
    /* cured canyon-oak Wandjina screen framed in juniper posts */
    for (const sx of [-0.72, 0.72]) F.cyl(sx, 0.79, -0.26, 0.042, 1.06, 0, F.col('juniperDark'), 'wood');
    F.rod(-0.78, 1.82, -0.26, 0.78, 1.82, -0.26, 0.036, F.col('juniper'), 'wood');
    F.box(0, 0.80, -0.26, 1.36, 1.00, 0.04, 0, F.col('curedBark'), 'bark');
    const cBark = F.css(F.col('curedBark')), cRed = F.css(F.col('ochreRed')), cPipe = F.css(F.col('pipeclay')),
      cTeal = F.css(F.col('celadoniteTeal')), cGold = F.css(F.col('rabbitGold')), cLig = F.css(F.col('lignite'));
    F.decal(0, 0.84, -0.235, 1.28, 0.92, 0, 'pm_wandjina_altar_' + F.variant, function (g, W, H) {
      pmf_rarrkPaint(g, W, H, cBark, cRed, cPipe, cTeal, cGold, cLig, 'wandjina');
    }, 'bark');
    /* hollowed stone smudge bowl & pigment offering cakes (0 fired pottery!) */
    F.lathe(0, 0.79, 0.10, [[0.10, 0], [0.16, 0.07], [0.14, 0.12]], 0, F.col('cobble'), 'stone', { nu: 14 });
    F.ell(0, 0.90, 0.10, 0.09, 0.03, 0.09, 0, F.col('emberGlow'), 'glow');
    F.ell(0.02, 0.92, 0.10, 0.08, 0.03, 0.05, 0.3, F.col('sageGreen'), 'plant');
    for (const [sx, col] of [[-0.48, 'ochreRed'], [0.48, 'celadoniteTeal']]) {
      F.lathe(sx, 0.79, 0.08, [[0.07, 0], [0.075, 0.04], [0.06, 0.055]], 0, F.col(col), 'stone', { nu: 12 });
    }
    F.lamp(0, 1.04, 0.14, 0.75, 6);
  }
});

/* 17. painted_court_truce_ring_chief_seat */
FURN({
  key: 'painted_court_truce_ring_chief_seat', name: 'Clan chief truce-ring throne with Pukamani posts and pronghorn pelts',
  culture: 'painted', tier: 'court', type: 'seating', role: 'throne', setting: 'indoor',
  rooms: ['court', 'hall', 'shrine', 'antechamber'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['stone', 'timber', 'bark', 'hide', 'cloth'], w: 1.52, d: 0.86, h: 1.72, variants: 2,
  build: function (F) {
    F.box(0, 0, -0.01, 1.50, 0.14, 0.84, 0, F.col('danxia'), 'stone');
    F.box(0, 0.14, -0.02, 1.36, 0.28, 0.74, 0, F.col('canyonOak'), 'wood');
    F.pillow(0, 0.47, 0.02, 1.18, 0.12, 0.64, 0, F.col('pronghornPelt'), 'hide', { side: 0.45, puff: 0.4 });
    /* waisted Pukamani front arm-posts & curved mahogany armrests */
    for (const sx of [-0.60, 0.60]) {
      F.lathe(sx, 0.42, 0.28, [[0.055, 0], [0.035, 0.12], [0.052, 0.26]], 0, F.col('mahogany'), 'wood', { nu: 12 });
      F.tube([[sx, 0.68, -0.30], [sx * 1.04, 0.74, 0], [sx, 0.68, 0.34]], 0.040, F.col('mahogany'), 'wood', { seg: 8 });
      F.lathe(sx * 1.04, 0.42, -0.30, [[0.06, 0], [0.04, 0.55], [0.065, 1.08]], 0, F.col('canyonOak'), 'wood', { nu: 12 });
      for (let f = 0; f < 5; f++) {
        const a = (f / 5) * F.TAU;
        F.tube([
          [sx * 1.04 + Math.cos(a) * 0.03, 1.50, -0.30 + Math.sin(a) * 0.03],
          [sx * 1.04 + Math.cos(a) * 0.08, 1.69, -0.30 + Math.sin(a) * 0.08]
        ], 0.016, F.col(f % 2 ? 'featherCrimson' : 'featherTeal'), 'cloth', { seg: 5 });
      }
    }
    F.box(0, 0.42, -0.39, 1.24, 1.06, 0.05, 0, F.col('curedBark'), 'bark');
    const cBark = F.css(F.col('curedBark')), cRed = F.css(F.col('ochreRed')), cPipe = F.css(F.col('pipeclay')),
      cTeal = F.css(F.col('celadoniteTeal')), cGold = F.css(F.col('rabbitGold')), cLig = F.css(F.col('lignite'));
    F.decal(0, 0.52, -0.32, 1.10, 0.88, 0, 'pm_chief_throne_back_' + F.variant, function (g, W, H) {
      pmf_rarrkPaint(g, W, H, cBark, cRed, cPipe, cTeal, cGold, cLig, 'hand');
    }, 'bark');
  }
});

/* 18. painted_court_lorrkon_bone_ossuary */
FURN({
  key: 'painted_court_lorrkon_bone_ossuary', name: 'Hollow painted Lorrkon log-coffin ossuary post',
  culture: 'painted', tier: 'court', type: 'shrine', role: 'shrine', setting: 'both', job: 'worship',
  rooms: ['shrine', 'temple', 'graveyard', 'hall', 'court'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['stone', 'timber', 'bark', 'bone', 'cloth'], w: 0.76, d: 0.72, h: 1.96, variants: 2,
  build: function (F) {
    F.frustum(0, 0, 0, 0.34, 0.28, 0.18, 0, F.col('danxia'), 'stone', 8);
    /* hollow termite-cored eucalyptus/canyon-oak ossuary trunk with soul-aperture & rarrk wrap */
    F.lathe(0, 0.18, 0, [
      [0.20, 0], [0.21, 0.55], [0.19, 1.15], [0.18, 1.56], [0.13, 1.56], [0.12, 1.20]
    ], 0, F.col('canyonOak'), 'wood', { nu: 18 });
    const cBark = F.css(F.col('ochreRed')), cRed = F.css(F.col('ochreRed')), cPipe = F.css(F.col('pipeclay')),
      cTeal = F.css(F.col('celadoniteTeal')), cGold = F.css(F.col('rabbitGold')), cLig = F.css(F.col('lignite'));
    F.decal(0, 0.38, 0.205, 0.28, 1.12, 0, 'pm_lorrkon_front_' + F.variant, function (g, W, H) {
      pmf_rarrkPaint(g, W, H, cBark, cRed, cPipe, cTeal, cGold, cLig, 'hand');
    }, 'bark');
    F.ell(0, 1.38, 0.19, 0.055, 0.08, 0.04, 0, F.col('lignite'), 'wood');
    F.ball(0, 1.76, 0, 0.065, F.col('boneIvory'), 'bone');
    for (let i = 0; i < 6; i++) {
      const a = (i / 6) * F.TAU;
      F.rod(Math.cos(a) * 0.14, 1.74, Math.sin(a) * 0.14, Math.cos(a) * 0.22, 1.93, Math.sin(a) * 0.22, 0.014, F.col('featherTeal'), 'cloth');
    }
  }
});

/* 19. painted_common_celadonite_cake_drying_board */
FURN({
  key: 'painted_common_celadonite_cake_drying_board', name: 'Slanted juniper drying rack of celadonite, ochre and pipeclay pigment cakes',
  culture: 'painted', tier: 'common', type: 'workstation', role: 'workbench', setting: 'both', job: 'dyeing',
  rooms: ['workshop', 'yard', 'shrine', 'storage'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['timber', 'stone', 'rope'], w: 1.38, d: 0.72, h: 0.82, variants: 2,
  build: function (F) {
    for (const sx of [-0.58, 0.58]) {
      F.cyl(sx, 0, 0.26, 0.036, 0.64, 0, F.col('juniperDark'), 'wood');
      F.cyl(sx, 0, -0.26, 0.036, 0.78, 0, F.col('juniperDark'), 'wood');
      pmf_ring(F, sx, 0.60, 0.26, 0.042, 0.012, F.col('rawhide'), 'rope', 10);
    }
    F.beam(0, 0.78, -0.28, 0, 0.64, 0.28, 1.32, 0.05, F.col('juniper'), 'wood');
    /* 3x4 grid of moulded sun-drying mineral pigment cakes */
    const cols = ['celadoniteTeal', 'ochreRed', 'rabbitGold', 'pipeclay'];
    for (let r = 0; r < 3; r++) for (let c = 0; c < 4; c++) {
      const x = -0.45 + c * 0.30, z = -0.18 + r * 0.18, y = 0.73 - r * 0.045;
      F.lathe(x, y, z, [[0.065, 0], [0.068, 0.035], [0.055, 0.048]], 0, F.col(cols[(r + c) % 4]), 'stone', { nu: 12 });
    }
  }
});

/* 20. painted_common_camas_roasting_earth_oven */
FURN({
  key: 'painted_common_camas_roasting_earth_oven', name: 'Cobble-rimmed camas-bulb earth roasting pit and willow basket (0 fired brick)',
  culture: 'painted', tier: 'common', type: 'stove', role: 'oven', setting: 'both', job: 'baking',
  rooms: ['kitchen', 'yard', 'cottage', 'bakery'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['stone', 'thatch', 'wicker', 'food', 'emissive'], w: 1.44, d: 1.38, h: 0.58, variants: 2,
  build: function (F) {
    /* mounded bentonite-and-cobble earth-oven ring (strictly 0 kiln brick!) */
    F.lathe(-0.08, 0, 0, [[0.62, 0], [0.64, 0.16], [0.50, 0.28], [0.36, 0.26], [0.32, 0.14]], 0, F.col('cobble'), 'stone', { nu: 18 });
    F.ell(-0.08, 0.20, 0, 0.34, 0.06, 0.34, 0, F.col('emberGlow'), 'glow');
    /* bunchgrass steam-thatch cover mat & peeled camas bulbs in coiled willow basket */
    F.pillow(-0.08, 0.31, -0.04, 0.58, 0.09, 0.54, 0.2, F.col('bunchgrass'), 'thatch', { puff: 0.5 });
    F.lathe(0.46, 0, 0.22, [[0.14, 0], [0.20, 0.16], [0.21, 0.32]], 0, F.col('willowCoil'), 'wicker', { nu: 14 });
    F.ell(0.46, 0.32, 0.22, 0.15, 0.06, 0.15, 0, F.col('rabbitGold'), 'food');
    F.lamp(-0.08, 0.42, 0, 0.75, 6);
  }
});

/* 21. painted_common_sinew_woomera_bench */
FURN({
  key: 'painted_common_sinew_woomera_bench', name: 'Straddle bench for sinew-wrapping woomeras and flaking obsidian points',
  culture: 'painted', tier: 'common', type: 'workstation', role: 'workbench', setting: 'both', job: 'knapping',
  rooms: ['workshop', 'barracks', 'cottage', 'hall', 'yard'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['timber', 'hide', 'obsidian', 'bone', 'rope'], w: 1.42, d: 0.74, h: 0.86, variants: 2,
  build: function (F) {
    for (const sx of [-0.58, 0.58]) for (const sz of [-0.28, 0.28]) {
      F.cyl(sx, 0, sz, 0.038, 0.54, 0, F.col('juniperDark'), 'wood');
    }
    F.box(0, 0.54, 0, 1.38, 0.07, 0.68, 0, F.col('juniper'), 'wood');
    F.pillow(-0.42, 0.64, 0, 0.38, 0.07, 0.48, 0, F.col('pronghornPelt'), 'hide', { puff: 0.35 });
    /* clamped woomera blank, pitch-pot, sinew spool & flaked Korona obsidian points */
    F.box(0.02, 0.61, 0.10, 0.12, 0.18, 0.10, 0, F.col('canyonOak'), 'wood');
    F.tube([[-0.18, 0.78, 0.10], [0.16, 0.82, 0.10], [0.46, 0.77, 0.10]],
      (t) => 0.018 + Math.sin(t * Math.PI) * 0.028, F.col('mahogany'), 'wood', { seg: 8 });
    pmf_ring(F, 0.18, 0.65, -0.14, 0.075, 0.020, F.col('rawhide'), 'rope', 12);
    F.rod(0.32, 0.62, -0.18, 0.48, 0.64, -0.06, 0.016, F.col('boneIvory'), 'bone');
    for (let k = 0; k < 4; k++) {
      F.cone(-0.10 + k * 0.09, 0.61, -0.14, 0.026, 0.07, k * 0.4, F.col('obsidian'), 'obsidian');
    }
  }
});
