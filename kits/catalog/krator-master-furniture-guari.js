/* ======================================================================
   Guari furniture: the Principality of Tiguantin on the eastern frost-puna
   (kits/guari/PLAN.md; tools/names/qori.py; godot/krator/kscript_plaques.gd).
   Andean in body, crops and high-puna drystone/ashlar masonry; Moche in art,
   metal regalia and rites (the Curaca of the Four Benches, ritual combat, the
   Double Dark offering to the fanged owl-warrior face of the Lesser Throne Apu,
   and Qori khipu knot-runners).
   Strict cultural laws:
   - Zero Tabisti / Reed Lake motifs (no chakana, no step-fret, no tocapu
     checkerboard, no reed boats).
   - Strict 0% alcohol (Ruling #71): flasks and Double Dark goblets hold
     wormwick tonic or ritual offering, never chicha or beer.
   - Everyday vessels are carved stone, pyrographed warm-slope gourds, and
     imported Talia terracotta urpu jars; Guari clay is sacred fumarole white
     kaolin reserved strictly for royal ware.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('guari', { name: 'Guari', pack: null, influences: 'Moche Huaca de la Luna and Sipan; highland Andean drystone, carbonate ashlar and Qori khipu',
  materials: 'carbonate ashlar, volcanic tuff, lime plaster, white kaolin, carved stone, pyrographed gourd, Talia terracotta, sheet-silver, gilded copper, turquoise, cushion-wool, llama wool, ichu thatch, sulfur',
  palette: {
    ashlarCarb: 0xb8af9e, ashlarDark: 0x867e70, tuffVolcanic: 0x6e665c, basaltDark: 0x3b3835,
    limeWhite: 0xf2ede0, limeCream: 0xe6dec8, slakedLime: 0xf7f5ef,
    mocheRed: 0xa82c22, mocheOchre: 0xd0922e, mocheBlack: 0x221d1a, bruciteTeal: 0x2e7e7a,
    kaolinWhite: 0xf4efe4, kaolinSlip: 0x9e3224, taliaClay: 0xb86240,
    tinMirror: 0xd6dad8, silverShadow: 0x9fa5a6, giltCopper: 0xd89c36, copperTip: 0xc26836,
    izaniIron: 0x454341, turquoise: 0x2ca298,
    woolCream: 0xebe3d0, woolDun: 0x8c7358, woolDark: 0x382d26,
    crimsonCloth: 0x9e2420, sulfurCloth: 0xd9b428, woadCloth: 0x2c4e78, nettleWarp: 0xc8ba98,
    ropeHemp: 0xbca678, ichuGold: 0xc6ae6c, ichuDry: 0x9e8850,
    gourdWarm: 0xc88a3c, gourdDeep: 0x9c6226, gourdBurn: 0x2e1c12,
    ragbark: 0x6e4e36, timberDark: 0x4e3624, turfFuel: 0x4c4030,
    waxHoney: 0xdca034, sulfurBright: 0xe6cf2c,
    chunoBlack: 0x362e2a, chunoWhite: 0xe8e2d2, wormwick: 0x7c4a28,
    springWater: 0x367680, coalBed: 0x2e2622, ember: 0xe06422, flame: 0xffb240
  } });
/* END PALETTE */

/* Canonical Guari Moche & Qori canvas painters (128 px/m, zero English text, zero step-fret/chakana) */
function guariFrostScrollBand(g, W, H, y0, bh, bgCol, scrollCol, inkCol) {
  g.fillStyle = bgCol;
  g.fillRect(0, y0, W, bh);
  g.strokeStyle = inkCol;
  g.lineWidth = Math.max(1.5, bh * 0.08);
  g.beginPath();
  g.moveTo(0, y0 + bh * 0.08); g.lineTo(W, y0 + bh * 0.08);
  g.moveTo(0, y0 + bh * 0.92); g.lineTo(W, y0 + bh * 0.92);
  g.stroke();
  /* Curved Moche wave / highland frost-scroll curls (strictly curvilinear, never step-fret) */
  const step = Math.max(16, bh * 1.15);
  g.strokeStyle = scrollCol;
  g.lineWidth = Math.max(2, bh * 0.16);
  for (let x = -step * 0.5; x < W + step; x += step) {
    const cy = y0 + bh * 0.54, r = bh * 0.28;
    g.beginPath();
    g.moveTo(x, y0 + bh * 0.82);
    g.quadraticCurveTo(x + step * 0.32, y0 + bh * 0.16, x + step * 0.62, cy - r * 0.35);
    g.arc(x + step * 0.56, cy, r * 0.58, -0.4, Math.PI * 1.35, false);
    g.stroke();
  }
}

function guariOwlWarriorFace(g, cx, cy, R, redCol, ochreCol, creamCol, blackCol, tealCol) {
  /* Semicircular Moche crescent headdress plume fan above the owl-warrior's brow */
  g.fillStyle = ochreCol;
  g.beginPath();
  g.arc(cx, cy - R * 0.28, R * 0.92, Math.PI * 1.08, Math.PI * 1.92);
  g.lineTo(cx, cy - R * 0.22);
  g.closePath();
  g.fill();
  g.strokeStyle = blackCol;
  g.lineWidth = Math.max(1.5, R * 0.06);
  for (let k = -4; k <= 4; k++) {
    const a = -Math.PI * 0.5 + k * 0.21;
    g.beginPath();
    g.moveTo(cx + Math.cos(a) * R * 0.36, cy - R * 0.26 + Math.sin(a) * R * 0.36);
    g.lineTo(cx + Math.cos(a) * R * 0.90, cy - R * 0.28 + Math.sin(a) * R * 0.90);
    g.stroke();
  }
  /* Turquoise ear-spools flanking head */
  for (const sx of [-1, 1]) {
    g.fillStyle = tealCol;
    g.beginPath(); g.arc(cx + sx * R * 0.78, cy + R * 0.08, R * 0.20, 0, Math.PI * 2); g.fill();
    g.strokeStyle = blackCol; g.stroke();
    g.fillStyle = creamCol;
    g.beginPath(); g.arc(cx + sx * R * 0.78, cy + R * 0.08, R * 0.07, 0, Math.PI * 2); g.fill();
  }
  /* Shield-shaped owl-deity face mask in cochineal red */
  g.fillStyle = redCol;
  g.beginPath();
  g.moveTo(cx - R * 0.62, cy - R * 0.30);
  g.lineTo(cx + R * 0.62, cy - R * 0.30);
  g.quadraticCurveTo(cx + R * 0.66, cy + R * 0.52, cx, cy + R * 0.68);
  g.quadraticCurveTo(cx - R * 0.66, cy + R * 0.52, cx - R * 0.62, cy - R * 0.30);
  g.closePath();
  g.fill();
  g.strokeStyle = blackCol; g.stroke();
  /* Sweeping owl facial-disc brow arcs and concentric night-hunter eyes */
  for (const sx of [-1, 1]) {
    g.fillStyle = creamCol;
    g.beginPath(); g.arc(cx + sx * R * 0.28, cy - R * 0.02, R * 0.20, 0, Math.PI * 2); g.fill();
    g.stroke();
    g.fillStyle = blackCol;
    g.beginPath(); g.arc(cx + sx * R * 0.28, cy - R * 0.02, R * 0.09, 0, Math.PI * 2); g.fill();
    g.beginPath();
    g.moveTo(cx, cy - R * 0.06);
    g.quadraticCurveTo(cx + sx * R * 0.34, cy - R * 0.36, cx + sx * R * 0.60, cy - R * 0.16);
    g.stroke();
  }
  /* Hooked owl beak + crescent nose-ornament */
  g.fillStyle = ochreCol;
  g.beginPath();
  g.arc(cx, cy + R * 0.16, R * 0.18, 0.15, Math.PI - 0.15);
  g.closePath();
  g.fill();
  g.stroke();
  g.fillStyle = creamCol;
  g.beginPath();
  g.moveTo(cx - R * 0.10, cy + R * 0.02);
  g.lineTo(cx + R * 0.10, cy + R * 0.02);
  g.lineTo(cx, cy + R * 0.22);
  g.closePath();
  g.fill();
  /* Bared Moche deity mouth with interlocking upper/lower fangs */
  const mw = R * 0.68, mh = R * 0.24, mx = cx - mw * 0.5, my = cy + R * 0.34;
  g.fillStyle = blackCol;
  g.fillRect(mx, my, mw, mh);
  g.fillStyle = creamCol;
  for (const fx of [-0.22, 0.22]) {
    g.beginPath();
    g.moveTo(cx + fx * R - R * 0.07, my);
    g.lineTo(cx + fx * R + R * 0.07, my);
    g.lineTo(cx + fx * R, my + mh * 0.88);
    g.closePath();
    g.fill();
  }
  for (const fx of [-0.08, 0.08]) {
    g.beginPath();
    g.moveTo(cx + fx * R - R * 0.05, my + mh);
    g.lineTo(cx + fx * R + R * 0.05, my + mh);
    g.lineTo(cx + fx * R, my + mh * 0.25);
    g.closePath();
    g.fill();
  }
}

function guariQoriKhipuBand(g, W, H, y0, bh, groundCol, inkCol, ochreCol, redCol, tealCol) {
  /* Canonical Qori knotted-cord frieze (kscript_plaques.gd): main cord + word-knots + dyed syllable pendants */
  if (groundCol) { g.fillStyle = groundCol; g.fillRect(0, y0, W, bh); }
  const my = y0 + bh * 0.16;
  g.strokeStyle = inkCol;
  g.lineWidth = Math.max(2, bh * 0.06);
  g.beginPath(); g.moveTo(W * 0.04, my); g.lineTo(W * 0.96, my); g.stroke();
  const dyes = [ochreCol, redCol, tealCol, ochreCol, redCol, ochreCol, tealCol, redCol];
  const knots = [4, 1, 2, 0, 3, 2, 1, 2]; /* Q-o-r-i [knot] P-a-n-ch-a */
  const n = Math.max(6, Math.min(14, Math.floor(W / Math.max(12, bh * 0.34))));
  for (let i = 0; i < n; i++) {
    const x = W * (0.08 + 0.84 * (i / (n - 1)));
    if (i === Math.floor(n * 0.48)) {
      g.fillStyle = inkCol;
      g.beginPath(); g.arc(x, my, Math.max(2.5, bh * 0.07), 0, Math.PI * 2); g.fill();
      continue;
    }
    const coda = (i % 5 === 3);
    const len = bh * (coda ? 0.44 : 0.76);
    g.strokeStyle = dyes[i % dyes.length];
    g.lineWidth = Math.max(1.6, bh * 0.045);
    g.beginPath(); g.moveTo(x, my); g.lineTo(x, my + len); g.stroke();
    if (i % 4 === 2) {
      /* glide branch cord */
      g.beginPath(); g.moveTo(x, my + len * 0.38); g.lineTo(x + bh * 0.10, my + len * 0.56); g.stroke();
    }
    const nk = knots[i % knots.length];
    g.fillStyle = inkCol;
    for (let k = 0; k < nk; k++) {
      g.beginPath();
      g.arc(x, my + bh * (0.20 + k * 0.13), Math.max(1.8, bh * 0.042), 0, Math.PI * 2);
      g.fill();
    }
  }
}

function guariFineLineRunners(g, W, H, groundCol, slipCol, ochreCol, blackCol) {
  g.fillStyle = groundCol;
  g.fillRect(0, 0, W, H);
  guariFrostScrollBand(g, W, H, 0, H * 0.18, groundCol, slipCol, blackCol);
  guariFrostScrollBand(g, W, H, H * 0.82, H * 0.18, groundCol, slipCol, blackCol);
  /* Fine-line Moche knot-runners and mace-duellists with conical helmets, round shields and rattling back-flaps */
  const n = Math.max(2, Math.round(W / Math.max(36, H * 0.75)));
  for (let i = 0; i < n; i++) {
    const cx = W * (i + 0.5) / n, cy = H * 0.52, s = H * 0.26;
    g.fillStyle = slipCol;
    g.strokeStyle = blackCol;
    g.lineWidth = Math.max(1.2, s * 0.08);
    /* Trapezoidal Moche tunic + rattling sheet-metal back-flap */
    g.beginPath();
    g.moveTo(cx - s * 0.28, cy - s * 0.25);
    g.lineTo(cx + s * 0.26, cy - s * 0.25);
    g.lineTo(cx + s * 0.38, cy + s * 0.42);
    g.lineTo(cx - s * 0.36, cy + s * 0.42);
    g.closePath();
    g.fill(); g.stroke();
    g.fillStyle = ochreCol;
    g.beginPath();
    g.moveTo(cx - s * 0.34, cy - s * 0.05);
    g.lineTo(cx - s * 0.68, cy + s * 0.50);
    g.lineTo(cx - s * 0.42, cy + s * 0.56);
    g.closePath();
    g.fill(); g.stroke();
    /* Conical Moche helmet + crescent crest */
    g.fillStyle = slipCol;
    g.beginPath();
    g.moveTo(cx - s * 0.22, cy - s * 0.28);
    g.lineTo(cx + s * 0.22, cy - s * 0.28);
    g.lineTo(cx, cy - s * 0.78);
    g.closePath();
    g.fill(); g.stroke();
    g.fillStyle = ochreCol;
    g.beginPath(); g.arc(cx, cy - s * 0.82, s * 0.22, Math.PI, 0); g.fill();
    /* Round shield + raised mace-club */
    g.fillStyle = ochreCol;
    g.beginPath(); g.arc(cx + s * 0.42, cy + s * 0.02, s * 0.26, 0, Math.PI * 2); g.fill(); g.stroke();
    g.beginPath();
    g.moveTo(cx - s * 0.16, cy - s * 0.10);
    g.lineTo(cx + s * 0.48, cy - s * 0.68);
    g.stroke();
  }
}

/* ---------------------------------------------------------------- 1. Court Bench-Throne */
FURN({
  key: 'guari_court_bench_throne', name: 'Curaca battered ashlar owl-warrior bench-throne', culture: 'guari', tier: 'court',
  type: 'seating', role: 'throne', setting: 'indoor',
  rooms: ['hall', 'audience', 'court', 'antechamber', 'gu_bench_hall'], anchor: 'floor',
  clearance: { front: 1.0, left: 0.4, right: 0.4, back: 0.2 },
  materials: ['stone', 'plaster', 'cloth', 'metal', 'gold', 'jade'], w: 1.66, d: 0.94, h: 1.38, variants: 1,
  build: function (F) {
    /* Stepped & battered rectangular carbonate-ashlar platform dais */
    F.box(0, 0, 0.01, 1.64, 0.12, 0.90, 0, F.col('ashlarDark'), 'stone');
    F.box(0, 0.12, 0.01, 1.52, 0.30, 0.82, 0, F.col('ashlarCarb'), 'stone');
    for (const sx of [-0.74, 0.74]) for (const sz of [-0.38, 0.40]) {
      F.frustum(sx, 0.12, sz, 0.055, 0.038, 0.30, 0, F.col('ashlarDark'), 'stone', 4);
    }
    F.box(0, 0.42, 0.01, 1.48, 0.06, 0.82, 0, F.col('limeWhite'), 'plaster');
    /* Battered lime-plastered backrest slab with stepped Moche roof-comb crest & owl-head finials */
    F.box(0, 0.48, -0.33, 1.44, 0.66, 0.16, 0, F.col('limeCream'), 'plaster');
    F.box(0, 1.14, -0.33, 1.52, 0.07, 0.20, 0, F.col('mocheRed'), 'plaster');
    for (let i = 0; i < 5; i++) {
      const x = -0.56 + i * 0.28, ch = i === 2 ? 0.17 : 0.11;
      F.frustum(x, 1.21, -0.33, 0.065, 0.042, ch, 0, F.col(i === 2 ? 'giltCopper' : 'limeWhite'), i === 2 ? 'gold' : 'plaster', 4);
    }
    /* Sloped arm-wall bolsters in battered plaster */
    for (const sx of [-0.66, 0.66]) {
      F.box(sx, 0.48, 0.04, 0.15, 0.26, 0.68, 0, F.col('limeCream'), 'plaster');
      F.beam(sx, 0.74, 0.36, sx, 0.88, -0.25, 0.16, 0.07, F.col('mocheRed'), 'plaster');
      /* Hammered sheet-silver ("Apu's sweat") bosses & turquoise cabochons along armrests */
      for (let b = 0; b < 3; b++) {
        const bz = -0.14 + b * 0.20;
        F.lathe(sx, 0.62, bz, [[0.042, 0], [0.046, 0.012], [0.022, 0.022], [0, 0.024]], 0, F.col('tinMirror'), 'metal', { nu: 12 });
      }
      F.ell(sx, 0.66, 0.382, 0.032, 0.032, 0.012, 0, F.col('turquoise'), 'jade');
    }
    /* Cochineal-crimson llama-wool seat cushion + silver-cream piping + cylindrical bolsters */
    F.box(0, 0.48, 0.06, 1.16, 0.03, 0.68, 0, F.col('woolCream'), 'cloth');
    F.pillow(0, 0.555, 0.06, 1.12, 0.12, 0.64, 0, F.col('crimsonCloth'), 'cloth', { side: 0.5, puff: 0.42 });
    for (const sx of [-0.46, 0.46]) {
      F.bolster(sx, 0.65, 0.06, 0.56, 0.075, F.TAU / 4, F.col('woolCream'), 'cloth');
      F.bolster(sx, 0.65, 0.06, 0.56, 0.078, F.TAU / 4, F.col('crimsonCloth'), 'cloth', { from: 0.36, to: 0.64, grow: 1.03 });
    }
    /* Hammered sheet-silver & gilded-copper sun/owl boss medallions on the backrest */
    for (const sx of [-0.48, 0.48]) {
      F.cyl(sx, 0.92, -0.242, 0.065, 0.016, F.TAU / 4, F.col('tinMirror'), 'metal');
      F.ell(sx, 0.92, -0.236, 0.068, 0.068, 0.012, 0, F.col('tinMirror'), 'metal');
      F.ell(sx, 0.92, -0.226, 0.026, 0.026, 0.010, 0, F.col('turquoise'), 'jade');
    }
    /* Fanged owl-warrior relief decal on backrest (2 mm proud) and fine-line Moche duel/runner apron frieze */
    const cCream = F.css(F.col('limeCream')), cRed = F.css(F.col('mocheRed')), cOch = F.css(F.col('mocheOchre')),
      cBlk = F.css(F.col('mocheBlack')), cTeal = F.css(F.col('bruciteTeal'));
    F.decal(0, 0.63, -0.248, 0.74, 0.48, 0, 'guari-throne-owl-relief', function (g, W, H) {
      g.fillStyle = cCream; g.fillRect(0, 0, W, H);
      guariFrostScrollBand(g, W, H, 0, H * 0.16, cCream, cRed, cBlk);
      guariOwlWarriorFace(g, W * 0.5, H * 0.58, H * 0.36, cRed, cOch, cCream, cBlk, cTeal);
    }, 'plaster');
    F.decal(0, 0.15, 0.422, 1.32, 0.24, 0, 'guari-throne-apron-runners', function (g, W, H) {
      guariFineLineRunners(g, W, H, cCream, cRed, cOch, cBlk);
    }, 'plaster');
  }
});

/* ---------------------------------------------------------------- 2. Court Lineage Bench */
FURN({
  key: 'guari_court_lineage_bench', name: 'Four-Benches stepped plastered hall lineage bench', culture: 'guari', tier: 'court',
  type: 'bench', setting: 'indoor',
  rooms: ['hall', 'audience', 'living', 'gallery', 'antechamber', 'court', 'gu_bench_hall'], anchor: 'floor',
  clearance: { front: 0.8, back: 0.2 },
  materials: ['stone', 'plaster', 'cloth', 'metal'], w: 2.38, d: 0.68, h: 0.57, variants: 1,
  build: function (F) {
    /* Battered carbonate-ashlar end piers & recessed lime-plastered frieze plinth */
    for (const sx of [-0.92, 0, 0.92]) {
      F.frustum(sx, 0, 0, 0.26, 0.22, 0.40, 0, F.col('ashlarCarb'), 'stone', 4);
    }
    F.box(0, 0.04, 0, 1.96, 0.36, 0.50, 0, F.col('limeCream'), 'plaster');
    F.box(0, 0.40, 0, 2.22, 0.06, 0.64, 0, F.col('limeWhite'), 'plaster');
    /* Painted Qori khipu & frost-scroll front frieze (2 mm proud) */
    const cCream = F.css(F.col('limeCream')), cRed = F.css(F.col('mocheRed')), cOch = F.css(F.col('mocheOchre')),
      cBlk = F.css(F.col('mocheBlack')), cTeal = F.css(F.col('bruciteTeal'));
    F.decal(0, 0.09, 0.252, 1.72, 0.26, 0, 'guari-lineage-bench-khipu', function (g, W, H) {
      g.fillStyle = cCream; g.fillRect(0, 0, W, H);
      guariFrostScrollBand(g, W, H, 0, H * 0.34, cCream, cRed, cBlk);
      guariQoriKhipuBand(g, W, H, H * 0.36, H * 0.64, cCream, cBlk, cOch, cRed, cTeal);
    }, 'plaster');
    /* Draped silver-cream & cochineal-crimson cushion-wool runner + end bolsters + sheet-silver corner studs */
    F.box(0, 0.46, 0, 2.16, 0.025, 0.66, 0, F.col('woolCream'), 'cloth');
    F.box(0, 0.30, 0.325, 1.88, 0.16, 0.022, 0, F.col('crimsonCloth'), 'cloth');
    F.pillow(0, 0.505, 0, 2.04, 0.08, 0.56, 0, F.col('crimsonCloth'), 'cloth', { side: 0.45, puff: 0.35 });
    for (const sx of [-0.96, 0.96]) {
      F.bolster(sx, 0.51, 0, 0.52, 0.052, F.TAU / 4, F.col('woolCream'), 'cloth');
      for (const sz of [-0.26, 0.26]) {
        F.ell(sx, 0.43, sz * 1.24, 0.026, 0.026, 0.010, 0, F.col('tinMirror'), 'metal');
      }
    }
  }
});

/* ---------------------------------------------------------------- 3. Sacred Offering Altar */
FURN({
  key: 'guari_sacred_offering_altar', name: 'Stepped lime-plastered huaca Double Dark offering altar', culture: 'guari', tier: 'court',
  type: 'altar', setting: 'both',
  rooms: ['shrine', 'temple', 'hall', 'court', 'gu_huaca_shrine'], anchor: 'floor',
  clearance: { front: 1.2, left: 0.6, right: 0.6, back: 0.4 },
  materials: ['stone', 'plaster', 'ceramic', 'metal', 'gold', 'cloth', 'emissive', 'food'], w: 1.94, d: 1.14, h: 1.16, variants: 1,
  build: function (F) {
    /* Two-tier rectangular battered huaca platform with miniature ceremonial front ramp (ramps, never stairs!) */
    F.box(0, 0, -0.04, 1.92, 0.36, 1.00, 0, F.col('limeCream'), 'plaster');
    for (const sx of [-0.90, 0.90]) for (const sz of [-0.48, 0.40]) {
      F.frustum(sx, 0, sz, 0.06, 0.042, 0.36, 0, F.col('ashlarCarb'), 'stone', 4);
    }
    F.box(0, 0.36, -0.04, 1.84, 0.05, 0.98, 0, F.col('mocheRed'), 'plaster');
    F.box(0, 0.41, -0.06, 1.62, 0.42, 0.84, 0, F.col('limeWhite'), 'plaster');
    F.box(0, 0.83, -0.06, 1.66, 0.06, 0.88, 0, F.col('ashlarCarb'), 'stone');
    /* Ceremonial front ramp ascending the lower huaca tier (seated cleanly >= y=0) */
    F.box(0, 0, 0.48, 0.40, 0.06, 0.16, 0, F.col('ashlarDark'), 'stone');
    F.beam(0, 0.06, 0.50, 0, 0.38, 0.18, 0.38, 0.07, F.col('ashlarCarb'), 'stone');
    /* Polychrome Moche owl-warrior & frost-scroll altar frontals (red/ochre/white/black/brucite-teal) */
    const cCream = F.css(F.col('limeCream')), cWhite = F.css(F.col('limeWhite')), cRed = F.css(F.col('mocheRed')),
      cOch = F.css(F.col('mocheOchre')), cBlk = F.css(F.col('mocheBlack')), cTeal = F.css(F.col('bruciteTeal'));
    F.decal(0, 0.44, 0.362, 1.42, 0.36, 0, 'guari-altar-upper-owl', function (g, W, H) {
      g.fillStyle = cWhite; g.fillRect(0, 0, W, H);
      guariFrostScrollBand(g, W, H, 0, H * 0.20, cWhite, cTeal, cBlk);
      for (const fx of [0.22, 0.50, 0.78]) {
        guariOwlWarriorFace(g, W * fx, H * 0.62, H * 0.32, cRed, cOch, cCream, cBlk, cTeal);
      }
    }, 'plaster');
    for (const sx of [-0.56, 0.56]) {
      F.decal(sx, 0.05, 0.462, 0.62, 0.26, 0, 'guari-altar-lower-scroll', function (g, W, H) {
        guariFrostScrollBand(g, W, H, 0, H * 0.50, cCream, cRed, cBlk);
        guariFrostScrollBand(g, W, H, H * 0.50, H * 0.50, cCream, cOch, cBlk);
      }, 'plaster');
    }
    /* Crimson altar runner, gilded-copper Apu crescent totem, incense burners, sulfur & kaolin wormwick vessels */
    F.box(0, 0.89, -0.06, 1.36, 0.022, 0.56, 0, F.col('crimsonCloth'), 'cloth');
    /* Gilded-copper owl-crescent standard at rear of altar */
    F.lathe(0, 0.91, -0.24, [[0.09, 0], [0.06, 0.05], [0.025, 0.14], [0.032, 0.18]], 0, F.col('tinMirror'), 'metal', { nu: 14 });
    const cres = [];
    for (let i = 0; i <= 12; i++) {
      const a = Math.PI * 0.12 + (i / 12) * Math.PI * 0.76;
      cres.push([Math.cos(a) * 0.18, 1.15 - Math.sin(a) * 0.09, -0.24]);
    }
    F.tube(cres, 0.018, F.col('giltCopper'), 'gold', { seg: 8 });
    F.ell(0, 1.08, -0.23, 0.065, 0.065, 0.016, 0, F.col('giltCopper'), 'gold');
    /* Twin smoking tuff incense braziers + sulfur crystal & wormwick offerings */
    for (const sx of [-0.52, 0.52]) {
      F.lathe(sx, 0.91, -0.04, [[0.085, 0], [0.058, 0.06], [0.105, 0.13], [0.092, 0.16]], 0, F.col('tuffVolcanic'), 'stone', { nu: 14 });
      F.cyl(sx, 1.055, -0.04, 0.072, 0.022, 0, F.col('ember'), 'glow');
    }
    /* Royal white-kaolin stirrup vessel & sulfur crystals on the cloth */
    F.lathe(-0.22, 0.91, 0.06, [[0.055, 0], [0.082, 0.06], [0.068, 0.12], [0.018, 0.15]], 0, F.col('kaolinWhite'), 'ceramic', { nu: 14 });
    F.cone(0.24, 0.91, 0.06, 0.055, 0.11, 0.4, F.col('sulfurBright'), 'stone');
    F.cone(0.30, 0.91, 0.04, 0.038, 0.08, 1.1, F.col('sulfurBright'), 'stone');
    F.ell(0, 0.93, 0.10, 0.07, 0.022, 0.05, 0, F.col('wormwick'), 'food');
    F.lamp(0, 1.12, 0.04, 0.55, 5);
  }
});

/* ---------------------------------------------------------------- 4. Sacred Goblet Stand */
FURN({
  key: 'guari_sacred_goblet_stand', name: 'Hammered sheet-silver and tuff Double Dark goblet pedestal', culture: 'guari', tier: 'court',
  type: 'shrine', setting: 'indoor',
  rooms: ['shrine', 'temple', 'hall', 'audience', 'gu_huaca_shrine', 'gu_bench_hall'], anchor: 'floor',
  clearance: { front: 0.8, left: 0.6, right: 0.6, back: 0.6 },
  materials: ['stone', 'metal', 'gold', 'jade', 'ceramic', 'food'], w: 0.64, d: 0.64, h: 1.16, variants: 1,
  build: function (F) {
    /* Stepped octagonal volcanic-tuff plinth + fluted column shaft */
    F.frustum(0, 0, 0, 0.30, 0.27, 0.12, 0, F.col('tuffVolcanic'), 'stone', 8);
    F.frustum(0, 0.12, 0, 0.24, 0.21, 0.10, 0, F.col('ashlarCarb'), 'stone', 8);
    F.lathe(0, 0.22, 0, [
      [0.16, 0], [0.125, 0.08], [0.105, 0.30], [0.135, 0.44], [0.098, 0.58], [0.165, 0.68], [0.185, 0.72]
    ], 0, F.col('ashlarCarb'), 'stone', { nu: 16, flute: { n: 8, amp: 0.04 } });
    /* Hammered sheet-silver collar & 4 rattling trapezoidal Moche silver back-flap pendants + turquoise studs */
    F.lathe(0, 0.64, 0, [[0.148, 0], [0.156, 0.04], [0.142, 0.08]], 0, F.col('tinMirror'), 'metal', { nu: 16 });
    for (let k = 0; k < 4; k++) {
      const a = k * F.TAU / 4;
      const px = Math.sin(a) * 0.162, pz = Math.cos(a) * 0.162;
      F.box(px, 0.52, pz, 0.085, 0.13, 0.016, a, F.col('tinMirror'), 'metal');
      F.ell(Math.sin(a) * 0.174, 0.66, Math.cos(a) * 0.174, 0.020, 0.020, 0.010, a, F.col('turquoise'), 'jade');
    }
    /* Gilded-copper basin cradle with 3 curved owl-talon prongs */
    F.lathe(0, 0.94, 0, [[0.185, 0], [0.215, 0.03], [0.17, 0.055], [0.08, 0.06]], 0, F.col('giltCopper'), 'gold', { nu: 18, lobes: { n: 12, amp: 0.03 } });
    for (let k = 0; k < 3; k++) {
      const a = k * F.TAU / 3;
      F.tube([
        [Math.cos(a) * 0.07, 0.99, Math.sin(a) * 0.07],
        [Math.cos(a) * 0.11, 1.05, Math.sin(a) * 0.11],
        [Math.cos(a) * 0.085, 1.11, Math.sin(a) * 0.085]
      ], 0.010, F.col('tinMirror'), 'metal', { seg: 6 });
    }
    /* Sacred royal white-kaolin Double Dark flaring rattle-stem goblet filled with dark wormwick tonic (0% alcohol!) */
    F.lathe(0, 0.99, 0, [
      [0.058, 0], [0.034, 0.035], [0.048, 0.065], [0.036, 0.09], [0.082, 0.155], [0.092, 0.17]
    ], 0, F.col('kaolinWhite'), 'ceramic', { nu: 18 });
    F.lathe(0, 1.105, 0, [[0.076, 0], [0.080, 0.015]], 0, F.col('kaolinSlip'), 'ceramic', { nu: 18 });
    F.cyl(0, 1.135, 0, 0.074, 0.016, 0, F.col('wormwick'), 'food');
  }
});

/* ---------------------------------------------------------------- 5. Court Kaolin Vessels (Surface) */
FURN({
  key: 'guari_court_kaolin_vessels', name: 'Royal white-kaolin portrait-head jar, stirrup bottle and goblet', culture: 'guari', tier: 'court',
  type: 'vessel', setting: 'indoor',
  rooms: ['hall', 'shrine', 'audience', 'living', 'study', 'bedroom', 'gu_bench_hall', 'gu_huaca_shrine'], anchor: 'surface',
  clearance: { front: 0.2 },
  materials: ['ceramic', 'gold', 'jade', 'food'], w: 0.56, d: 0.34, h: 0.31, variants: 1,
  build: function (F) {
    /* 1. Left: Moche royal white-kaolin sculptural portrait-head vessel (resting exactly at y = 0) */
    const px = -0.17, pz = 0.01;
    F.lathe(px, 0, pz, [
      [0.062, 0], [0.088, 0.055], [0.094, 0.12], [0.082, 0.18], [0.058, 0.215], [0.064, 0.255], [0.058, 0.27]
    ], 0, F.col('kaolinWhite'), 'ceramic', { nu: 18 });
    /* Sculpted Moche lord nose, brow ridge, red-painted headband & turquoise ear-spools */
    F.cone(px, 0.10, pz + 0.092, 0.018, 0.048, 0, F.col('kaolinWhite'), 'ceramic');
    F.lathe(px, 0.182, pz, [[0.084, 0], [0.086, 0.026]], 0, F.col('kaolinSlip'), 'ceramic', { nu: 18 });
    F.ell(px, 0.196, pz + 0.084, 0.026, 0.018, 0.010, 0, F.col('giltCopper'), 'gold');
    for (const sx of [-1, 1]) {
      F.ell(px + sx * 0.092, 0.115, pz, 0.012, 0.022, 0.022, 0, F.col('turquoise'), 'jade');
    }

    /* 2. Center-back: Classic Moche stirrup-spout bottle with fine-line red slip bands & tubular arch spout */
    const bx = 0.03, bz = -0.04;
    F.lathe(bx, 0, bz, [
      [0.058, 0], [0.096, 0.055], [0.098, 0.115], [0.065, 0.16], [0.012, 0.175]
    ], 0, F.col('kaolinWhite'), 'ceramic', { nu: 18 });
    F.lathe(bx, 0.075, bz, [[0.099, 0], [0.101, 0.028]], 0, F.col('kaolinSlip'), 'ceramic', { nu: 18 });
    const stirrup = [];
    for (let i = 0; i <= 12; i++) {
      const a = (i / 12) * Math.PI;
      stirrup.push([bx + Math.cos(a) * 0.056, 0.145 + Math.sin(a) * 0.088, bz]);
    }
    F.tube(stirrup, 0.012, F.col('kaolinWhite'), 'ceramic', { seg: 8 });
    F.cyl(bx, 0.228, bz, 0.015, 0.075, 0, F.col('kaolinWhite'), 'ceramic');
    F.cyl(bx, 0.292, bz, 0.018, 0.012, 0, F.col('kaolinSlip'), 'ceramic');

    /* 3. Right-front: Flaring fine-line painted kaolin wormwick goblet */
    const gx = 0.19, gz = 0.04;
    F.lathe(gx, 0, gz, [
      [0.044, 0], [0.026, 0.035], [0.032, 0.065], [0.066, 0.155], [0.072, 0.18]
    ], 0, F.col('kaolinWhite'), 'ceramic', { nu: 16 });
    F.lathe(gx, 0.12, gz, [[0.056, 0], [0.064, 0.026]], 0, F.col('kaolinSlip'), 'ceramic', { nu: 16 });
    F.cyl(gx, 0.165, gz, 0.058, 0.010, 0, F.col('wormwick'), 'food');
  }
});

/* ---------------------------------------------------------------- 6. Common Engraved Gourds (Surface) */
FURN({
  key: 'guari_common_engraved_gourds', name: 'Pyrographed warm-slope gourd bowl, wormwick flask and Qori gourd', culture: 'guari', tier: 'common',
  type: 'vessel', setting: 'indoor',
  rooms: ['living', 'kitchen', 'cottage', 'hall', 'workshop', 'shop', 'tavern', 'bedroom', 'gu_gourd_shop'], anchor: 'surface',
  clearance: { front: 0.2 },
  materials: ['timber', 'rope', 'food', 'cloth'], w: 0.54, d: 0.34, h: 0.28, variants: 1,
  build: function (F) {
    /* 1. Left: Wide pyrographed warm-slope gourd bowl holding wormwick tonic brew */
    const bx = -0.15, bz = 0.02;
    F.lathe(bx, 0, bz, [
      [0.052, 0], [0.098, 0.038], [0.106, 0.082], [0.092, 0.115]
    ], 0, F.col('gourdWarm'), 'wood', { nu: 16, lobes: { n: 10, amp: 0.025 }, double: true });
    F.lathe(bx, 0.068, bz, [[0.106, 0], [0.104, 0.022]], 0, F.col('gourdBurn'), 'wood', { nu: 16 });
    F.cyl(bx, 0.085, bz, 0.082, 0.012, 0, F.col('wormwick'), 'food');

    /* 2. Center-back: Figure-eight waisted wormwick tonic gourd bottle with ragbark stopper & dyed cord */
    const fx = 0.03, fz = -0.04;
    F.lathe(fx, 0, fz, [
      [0.048, 0], [0.084, 0.055], [0.042, 0.125], [0.064, 0.175], [0.026, 0.225], [0.028, 0.245]
    ], 0, F.col('gourdDeep'), 'wood', { nu: 16 });
    F.lathe(fx, 0.12, fz, [[0.045, 0], [0.047, 0.014]], 0, F.col('crimsonCloth'), 'cloth', { nu: 14 });
    F.frustum(fx, 0.242, fz, 0.020, 0.025, 0.034, 0, F.col('ragbark'), 'wood', 8);

    /* 3. Right-front: Lidded Qori khipu-cord record gourd tied with ochre/crimson cordage */
    const lx = 0.17, lz = 0.03;
    F.lathe(lx, 0, lz, [
      [0.046, 0], [0.082, 0.045], [0.085, 0.095], [0.072, 0.13]
    ], 0, F.col('gourdWarm'), 'wood', { nu: 16 });
    F.lathe(lx, 0.126, lz, [[0.076, 0], [0.062, 0.032], [0.018, 0.046], [0, 0.048]], 0, F.col('gourdBurn'), 'wood', { nu: 16 });
    F.cyl(lx, 0.170, lz, 0.014, 0.022, 0, F.col('ragbark'), 'wood');
    F.tube([[lx - 0.084, 0.09, lz], [lx, 0.176, lz], [lx + 0.084, 0.09, lz]], 0.006, F.col('ropeHemp'), 'rope', { seg: 6 });
  }
});

/* ---------------------------------------------------------------- 7. Trade Honey-Jar Rack */
FURN({
  key: 'guari_trade_honey_jar_rack', name: 'Mortised timber rack of wax-sealed stone tower-honey jars', culture: 'guari', tier: 'common',
  type: 'storage', role: 'store', setting: 'indoor', job: 'warehousing',
  rooms: ['store', 'shop', 'kitchen', 'cottage', 'living', 'tavern', 'magazine', 'gu_storehouse'], anchor: 'floor',
  clearance: { front: 0.7 },
  materials: ['stone', 'timber', 'rope', 'food', 'cloth'], w: 1.44, d: 0.56, h: 1.48, variants: 1,
  build: function (F) {
    /* Dressed carbonate-ashlar foot blocks + mortised highland ragbark corner posts & shelf rails */
    for (const sx of [-0.62, 0.62]) for (const sz of [-0.20, 0.20]) {
      F.frustum(sx, 0, sz, 0.075, 0.062, 0.10, 0, F.col('ashlarDark'), 'stone', 4);
      F.box(sx, 0.10, sz, 0.075, 1.32, 0.075, 0, F.col('timberDark'), 'wood');
    }
    /* Diagonal timber cross-brace at back */
    F.beam(-0.58, 0.20, -0.20, 0.58, 1.30, -0.20, 0.05, 0.035, F.col('ragbark'), 'wood');
    F.beam(0.58, 0.20, -0.20, -0.58, 1.30, -0.20, 0.05, 0.035, F.col('ragbark'), 'wood');

    /* Two tiers of notched jar-cradle rails + 6 carved-stone stirrup-spout tower-honey jars sealed in golden wax */
    for (let tier = 0; tier < 2; tier++) {
      const sy = 0.24 + tier * 0.58;
      F.box(0, sy, -0.14, 1.36, 0.055, 0.08, 0, F.col('ragbark'), 'wood');
      F.box(0, sy, 0.14, 1.36, 0.055, 0.08, 0, F.col('ragbark'), 'wood');
      for (const sx of [-0.62, 0.62]) {
        F.box(sx, sy, 0, 0.09, 0.055, 0.44, 0, F.col('ragbark'), 'wood');
        F.tube([[sx - 0.048, sy + 0.03, -0.22], [sx + 0.048, sy + 0.03, -0.22], [sx + 0.048, sy + 0.03, 0.22], [sx - 0.048, sy + 0.03, 0.22]],
          0.008, F.col('ropeHemp'), 'rope', { seg: 6 });
      }
      for (let j = 0; j < 3; j++) {
        const jx = -0.40 + j * 0.40, jy = sy + 0.04;
        /* Carved carbonate-stone honey jar body */
        F.lathe(jx, jy, 0, [
          [0.075, 0], [0.132, 0.08], [0.136, 0.18], [0.092, 0.26], [0.035, 0.29]
        ], 0, F.col(j % 2 ? 'ashlarCarb' : 'ashlarDark'), 'stone', { nu: 16 });
        /* Carved stirrup-spout arch + golden tower-honey beeswax cap + dyed Qori tag cord */
        const arch = [];
        for (let a = 0; a <= 10; a++) {
          const th = (a / 10) * Math.PI;
          arch.push([jx + Math.cos(th) * 0.072, jy + 0.25 + Math.sin(th) * 0.095, 0]);
        }
        F.tube(arch, 0.015, F.col('ashlarCarb'), 'stone', { seg: 7 });
        F.cyl(jx, jy + 0.34, 0, 0.022, 0.065, 0, F.col('ashlarCarb'), 'stone');
        /* Thick golden beeswax seal over mouth + crimson cord tie */
        F.lathe(jx, jy + 0.39, 0, [[0.030, 0], [0.034, 0.022], [0.022, 0.038], [0, 0.042]], 0, F.col('waxHoney'), 'food', { nu: 12 });
        F.cyl(jx, jy + 0.375, 0, 0.026, 0.012, 0, F.col('crimsonCloth'), 'cloth');
      }
    }
    /* Top lintel shelf with coiled hemp cordage */
    F.box(0, 1.38, 0, 1.40, 0.045, 0.46, 0, F.col('timberDark'), 'wood');
    F.lathe(-0.34, 1.425, 0, [[0.06, 0], [0.11, 0.018], [0.10, 0.048], [0.05, 0.052]], 0, F.col('ropeHemp'), 'rope', { nu: 14 });
  }
});

/* ---------------------------------------------------------------- 8. Common Wall Niche (Wall, z = -d/2 flush) */
FURN({
  key: 'guari_common_wall_niche', name: 'Trapezoidal battered stone wall niche with gourds and silver regalia box', culture: 'guari', tier: 'common',
  type: 'storage', role: 'cabinet', setting: 'indoor',
  rooms: ['bedroom', 'cottage', 'living', 'hall', 'study', 'antechamber', 'store', 'gu_puna_cottage', 'gu_bench_hall'], anchor: 'wall',
  clearance: { front: 0.6 },
  materials: ['stone', 'plaster', 'timber', 'metal', 'jade', 'rope', 'cloth'], w: 1.08, d: 0.36, h: 1.46, variants: 1,
  build: function (F) {
    /* Back wall plane sits strictly at z = -0.18 (= -d/2) with zero geometry behind! */
    /* Corbelled stone wall plinth rising from floor to support the classic highland trapezoidal niche */
    F.box(0, 0, -0.06, 0.96, 0.56, 0.24, 0, F.col('ashlarDark'), 'stone');
    F.box(0, 0.56, -0.02, 1.06, 0.08, 0.32, 0, F.col('ashlarCarb'), 'stone');
    /* Lime-plastered niche backplate flush at z = -0.18 */
    F.box(0, 0.64, -0.15, 1.00, 0.72, 0.06, 0, F.col('mocheRed'), 'plaster');
    /* Battered trapezoidal ashlar jambs leaning inward toward the lintel (Andean/Guari signature!) */
    F.beam(-0.44, 0.64, -0.01, -0.35, 1.34, -0.01, 0.14, 0.32, F.col('ashlarCarb'), 'stone');
    F.beam(0.44, 0.64, -0.01, 0.35, 1.34, -0.01, 0.14, 0.32, F.col('ashlarCarb'), 'stone');
    /* Heavy stone lintel + painted frost-scroll frieze */
    F.box(0, 1.34, -0.01, 0.98, 0.11, 0.34, 0, F.col('ashlarDark'), 'stone');
    const cCream = F.css(F.col('limeCream')), cRed = F.css(F.col('mocheRed')), cBlk = F.css(F.col('mocheBlack'));
    F.decal(0, 1.355, 0.162, 0.86, 0.08, 0, 'guari-niche-lintel-scroll', function (g, W, H) {
      guariFrostScrollBand(g, W, H, 0, H, cCream, cRed, cBlk);
    }, 'plaster');
    /* Mid-height ragbark shelf inside the trapezoidal recess */
    F.box(0, 0.98, -0.02, 0.68, 0.035, 0.26, 0, F.col('timberDark'), 'wood');

    /* Lower shelf: Hammered sheet-silver plaque regalia coffer with turquoise boss */
    F.box(-0.12, 0.64, 0.01, 0.32, 0.16, 0.20, 0, F.col('ragbark'), 'wood');
    F.box(-0.12, 0.80, 0.01, 0.34, 0.04, 0.22, 0, F.col('timberDark'), 'wood');
    F.box(-0.12, 0.67, 0.112, 0.26, 0.11, 0.012, 0, F.col('tinMirror'), 'metal');
    F.ell(-0.12, 0.725, 0.122, 0.022, 0.022, 0.008, 0, F.col('turquoise'), 'jade');
    /* Rolled crimson cloth bundle beside coffer */
    F.bolster(0.18, 0.70, 0.01, 0.20, 0.055, F.TAU / 4, F.col('crimsonCloth'), 'cloth');

    /* Upper shelf: Two pyrographed gourds & knotted Qori khipu cord coil */
    F.lathe(-0.16, 1.015, 0, [[0.042, 0], [0.072, 0.05], [0.045, 0.12], [0.024, 0.16]], 0, F.col('gourdWarm'), 'wood', { nu: 14 });
    F.lathe(0.06, 1.015, 0.02, [[0.045, 0], [0.076, 0.045], [0.068, 0.095]], 0, F.col('gourdDeep'), 'wood', { nu: 14 });
    F.lathe(0.20, 1.015, 0, [[0.035, 0], [0.065, 0.015], [0.055, 0.038]], 0, F.col('ropeHemp'), 'rope', { nu: 12 });
  }
});

/* ---------------------------------------------------------------- 9. Common Sleeping Platform */
FURN({
  key: 'guari_common_sleeping_platform', name: 'Raised drystone sleeping dais with woolback and llama-wool pelts', culture: 'guari', tier: 'common',
  type: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'cottage', 'dormitory', 'barracks', 'cell', 'gu_puna_cottage'], anchor: 'floor',
  clearance: { front: 0.7, left: 0.4 },
  materials: ['stone', 'thatch', 'cloth', 'hide'], w: 1.24, d: 2.02, h: 0.64, variants: 1,
  build: function (F) {
    /* Coursed high-puna drystone dais with battered stone curb & recessed toe-kick */
    F.frustum(0, 0, 0, 0.60, 0.58, 0.30, 0, F.col('tuffVolcanic'), 'stone', 4);
    F.box(0, 0, 0, 1.18, 0.28, 1.94, 0, F.col('ashlarDark'), 'stone');
    F.box(0, 0.28, 0, 1.22, 0.05, 1.98, 0, F.col('ashlarCarb'), 'stone');
    /* Thick insulating ichu-bunchgrass under-mat */
    F.box(0, 0.33, 0, 1.14, 0.05, 1.88, 0, F.col('ichuGold'), 'thatch');
    /* Undyed silver-cream woolback ("vegetable-sheep") mattress + furry llama pelt + crimson-bordered mantle */
    F.pillow(0, 0.43, 0.02, 1.10, 0.12, 1.82, 0, F.col('woolCream'), 'cloth', { side: 0.55, puff: 0.35 });
    F.pillow(0, 0.495, 0.22, 1.04, 0.055, 1.24, 0.03, F.col('woolDun'), 'hide', { side: 0.25, puff: 0.45, round: 4 });
    F.pillow(0, 0.515, 0.34, 1.08, 0.04, 0.92, 0, F.col('crimsonCloth'), 'cloth', { side: 0.35, puff: 0.3 });
    /* Head bolster & folded cushion-wool pillow at -Z headboard end */
    F.bolster(0, 0.54, -0.68, 0.94, 0.095, 0, F.col('woolCream'), 'cloth');
    F.bolster(0, 0.54, -0.68, 0.94, 0.098, 0, F.col('crimsonCloth'), 'cloth', { from: 0.15, to: 0.30, grow: 1.02 });
    F.bolster(0, 0.54, -0.68, 0.94, 0.098, 0, F.col('crimsonCloth'), 'cloth', { from: 0.70, to: 0.85, grow: 1.02 });
  }
});

/* ---------------------------------------------------------------- 10. Common Stone Mortar (Batan) */
FURN({
  key: 'guari_common_stone_mortar', name: 'Volcanic-tuff batan rocker-grinder slab and wormwick mortar', culture: 'guari', tier: 'common',
  type: 'workstation', setting: 'both', job: 'milling',
  rooms: ['kitchen', 'cottage', 'living', 'workshop', 'yard', 'gu_puna_cottage'], anchor: 'floor',
  clearance: { front: 0.8, left: 0.4, right: 0.4 },
  materials: ['stone', 'thatch', 'food', 'timber'], w: 1.06, d: 0.78, h: 0.52, variants: 1,
  build: function (F) {
    /* Woven ichu-straw kneeling pad & meal-catching mat */
    F.box(0, 0, 0.04, 1.02, 0.03, 0.72, 0, F.col('ichuDry'), 'thatch');
    /* Heavy dished volcanic-tuff batan slab on drystone chocks */
    for (const sx of [-0.28, 0.14]) {
      F.frustum(sx, 0.03, -0.04, 0.14, 0.12, 0.12, 0.2, F.col('ashlarDark'), 'stone', 6);
    }
    F.lathe(-0.08, 0.14, -0.04, [
      [0.32, 0], [0.36, 0.06], [0.35, 0.14], [0.28, 0.15], [0.16, 0.115], [0, 0.11]
    ], 0, F.col('tuffVolcanic'), 'stone', { nu: 18, lobes: { n: 4, amp: 0.08 } });
    /* Crushed frostroot meal & crescent tunawa rocker-grinder stone poised on the batan */
    F.ell(-0.08, 0.265, -0.04, 0.16, 0.018, 0.12, 0, F.col('chunoWhite'), 'food');
    const rocker = [];
    for (let i = 0; i <= 10; i++) {
      const u = -1 + 2 * (i / 10);
      rocker.push([-0.08 + u * 0.22, 0.35 + u * u * 0.065, -0.04]);
    }
    F.tube(rocker, function (t) { return 0.052 * (1 - 0.38 * Math.pow(2 * t - 1, 2)); }, F.col('basaltDark'), 'stone', { seg: 10 });

    /* Deep cylindrical stone mortar + pestle with dried wormwick & gourd scoop on the right */
    F.lathe(0.34, 0.03, 0.02, [
      [0.12, 0], [0.155, 0.08], [0.15, 0.24], [0.12, 0.26], [0.09, 0.14], [0, 0.13]
    ], 0, F.col('ashlarDark'), 'stone', { nu: 16 });
    F.ell(0.34, 0.18, 0.02, 0.08, 0.025, 0.08, 0, F.col('wormwick'), 'food');
    F.rod(0.34, 0.17, 0.02, 0.41, 0.49, 0.08, 0.026, F.col('basaltDark'), 'stone');
    F.lathe(-0.36, 0.03, 0.22, [[0.045, 0], [0.085, 0.04], [0.078, 0.08]], 0, F.col('gourdWarm'), 'wood', { nu: 12, double: true });
  }
});

/* ---------------------------------------------------------------- 11. Common Water Jar (Urpu) */
FURN({
  key: 'guari_common_water_jar', name: 'Imported Talia terracotta urpu water jar in carved stone floor ring', culture: 'guari', tier: 'common',
  type: 'vessel', role: 'pots', setting: 'both',
  rooms: ['kitchen', 'cottage', 'living', 'store', 'hall', 'yard', 'antechamber', 'gu_puna_cottage'], anchor: 'floor',
  clearance: { front: 0.6 },
  materials: ['stone', 'terracotta', 'rope', 'timber', 'glass'], w: 0.72, d: 0.72, h: 1.08, variants: 1,
  build: function (F) {
    /* Carved carbonate-stone floor ring cradle supporting the pointed-bottom highland urpu */
    F.lathe(0, 0, 0, [
      [0.31, 0], [0.33, 0.08], [0.29, 0.20], [0.22, 0.22], [0.18, 0.08], [0, 0.06]
    ], 0, F.col('ashlarCarb'), 'stone', { nu: 18, flute: { n: 12, amp: 0.03 } });
    /* Large Talia terracotta pointed-base amphora/urpu jar */
    F.lathe(0, 0.08, 0, [
      [0.05, 0], [0.19, 0.16], [0.30, 0.38], [0.29, 0.56], [0.17, 0.74], [0.125, 0.84], [0.165, 0.94], [0.15, 0.96]
    ], 0, F.col('taliaClay'), 'terracotta', { nu: 20 });
    /* Twin low-slung lug handles + braided hemp tumpline carrying-rope harness */
    for (const sx of [-1, 1]) {
      F.tube([
        [sx * 0.28, 0.42, 0], [sx * 0.345, 0.48, 0], [sx * 0.27, 0.55, 0]
      ], 0.018, F.col('taliaClay'), 'terracotta', { seg: 8 });
    }
    F.lathe(0, 0.62, 0, [[0.275, 0], [0.268, 0.025]], 0, F.col('ropeHemp'), 'rope', { nu: 20 });
    /* Clear canal water inside neck + pyrographed gourd dipper resting on rim */
    F.cyl(0, 0.92, 0, 0.115, 0.016, 0, F.col('springWater'), 'glass');
    F.lathe(0.08, 0.98, 0.06, [[0.035, 0], [0.068, 0.03], [0.062, 0.065]], 0.3, F.col('gourdWarm'), 'wood', { nu: 12, double: true });
    F.rod(0.12, 1.02, 0.09, 0.24, 1.06, 0.18, 0.010, F.col('ragbark'), 'wood');
  }
});

/* ---------------------------------------------------------------- 12. Work Gourd Bench */
FURN({
  key: 'guari_work_gourd_bench', name: 'Gourd-burner low pyrography workbench with glowing brazier and needles', culture: 'guari', tier: 'common',
  type: 'workstation', role: 'workbench', setting: 'both', job: 'scribing',
  rooms: ['workshop', 'study', 'shop', 'cottage', 'living', 'gu_gourd_shop'], anchor: 'floor',
  clearance: { front: 0.9, back: 0.4 },
  materials: ['timber', 'stone', 'terracotta', 'metal', 'bronze', 'emissive', 'cloth'], w: 1.48, d: 0.78, h: 0.84, variants: 1,
  build: function (F) {
    /* Low Andean mortised ragbark workbench (artisans sit on a wool-draped stone stool) */
    for (const sx of [-0.62, 0.62]) for (const sz of [-0.28, 0.20]) {
      F.frustum(sx, 0, sz, 0.055, 0.045, 0.50, 0, F.col('timberDark'), 'wood', 4);
    }
    for (const sz of [-0.28, 0.20]) F.box(0, 0.16, sz, 1.24, 0.05, 0.05, 0, F.col('ragbark'), 'wood');
    F.box(0, 0.50, -0.04, 1.44, 0.06, 0.66, 0, F.col('ragbark'), 'wood');
    /* Artisan's low stone stool with crimson wool pad in front-right */
    F.frustum(0.32, 0, 0.28, 0.16, 0.14, 0.22, 0, F.col('ashlarDark'), 'stone', 8);
    F.pillow(0.32, 0.245, 0.28, 0.26, 0.05, 0.26, 0, F.col('crimsonCloth'), 'cloth', { round: 2.2, puff: 0.5 });

    /* Left: Perforated terracotta charcoal brazier pot heating bronze & Izani-steel pyrography needles */
    F.frustum(-0.42, 0.56, -0.06, 0.16, 0.16, 0.03, 0, F.col('tuffVolcanic'), 'stone', 8);
    F.lathe(-0.42, 0.59, -0.06, [
      [0.11, 0], [0.155, 0.08], [0.145, 0.18], [0.115, 0.22]
    ], 0, F.col('taliaClay'), 'terracotta', { nu: 16 });
    F.cyl(-0.42, 0.78, -0.06, 0.095, 0.025, 0, F.col('ember'), 'glow');
    for (let n = 0; n < 4; n++) {
      const a = -0.5 + n * 0.35;
      F.rod(-0.42 + Math.cos(a) * 0.03, 0.79, -0.06 + Math.sin(a) * 0.03,
        -0.18 + n * 0.02, 0.64, 0.12 + n * 0.02, 0.007,
        F.col(n % 2 ? 'izaniIron' : 'copperTip'), n % 2 ? 'metal' : 'bronze');
    }

    /* Center & Right: Padded leather work-ring cradling a large half-engraved narrative gourd + finished gourds */
    F.lathe(0.08, 0.56, -0.04, [[0.09, 0], [0.11, 0.025], [0.08, 0.04]], 0, F.col('crimsonCloth'), 'cloth', { nu: 14 });
    F.lathe(0.08, 0.58, -0.04, [
      [0.06, 0], [0.125, 0.07], [0.128, 0.14], [0.082, 0.21], [0.035, 0.24]
    ], 0.4, F.col('gourdWarm'), 'wood', { nu: 18 });
    F.lathe(0.08, 0.67, -0.04, [[0.129, 0], [0.126, 0.045]], 0.4, F.col('gourdBurn'), 'wood', { nu: 18 });
    /* Stack of cured raw & burned gourds on right + soot/chalk rubbing bowl */
    F.lathe(0.46, 0.56, -0.12, [[0.055, 0], [0.105, 0.05], [0.095, 0.11]], 0, F.col('gourdDeep'), 'wood', { nu: 14, double: true });
    F.lathe(0.48, 0.56, 0.08, [[0.045, 0], [0.082, 0.045], [0.052, 0.11], [0.025, 0.15]], 0, F.col('gourdWarm'), 'wood', { nu: 14 });
    F.lamp(-0.42, 0.82, -0.06, 0.35, 3.5);
  }
});

/* ---------------------------------------------------------------- 13. Work Weaving Corner */
FURN({
  key: 'guari_work_weaving_corner', name: 'Cochineal, sulfur and woad stone dye vats with cushion-wool cones and warp frame', culture: 'guari', tier: 'common',
  type: 'loom', setting: 'indoor', job: 'weaving',
  rooms: ['workshop', 'living', 'cottage', 'store', 'shop', 'gu_weaver_shop'], anchor: 'floor',
  clearance: { front: 0.9, left: 0.4 },
  materials: ['stone', 'timber', 'cloth', 'wicker', 'rope'], w: 1.50, d: 1.04, h: 1.52, variants: 1,
  build: function (F) {
    F.shift(0, 0.055);
    /* Upright ragbark cairn-nettle warp-winding frame & draped crimson/cream Moche cloth on back side */
    for (const sx of [-0.66, 0.24]) {
      F.frustum(sx, 0, -0.34, 0.08, 0.065, 0.12, 0, F.col('ashlarDark'), 'stone', 4);
      F.cyl(sx, 0.12, -0.34, 0.042, 1.38, 0, F.col('timberDark'), 'wood');
      /* Braided hemp warp-beam lashing at top join */
      F.tube([
        [sx - 0.052, 1.40, -0.39], [sx + 0.052, 1.44, -0.29],
        [sx - 0.052, 1.44, -0.29], [sx + 0.052, 1.40, -0.39]
      ], 0.010, F.col('ropeHemp'), 'rope', { seg: 6 });
    }
    F.rod(-0.72, 1.42, -0.34, 0.32, 1.42, -0.34, 0.032, F.col('ragbark'), 'wood');
    F.rod(-0.70, 0.48, -0.34, 0.30, 0.48, -0.34, 0.028, F.col('ragbark'), 'wood');
    /* Stretched cairn-nettle warp sheet & woven crimson/cream frost-scroll textile panel */
    F.box(-0.21, 0.50, -0.34, 0.78, 0.90, 0.022, 0, F.col('nettleWarp'), 'cloth');
    F.box(-0.21, 0.50, -0.325, 0.76, 0.42, 0.024, 0, F.col('crimsonCloth'), 'cloth');
    const cCream = F.css(F.col('woolCream')), cRed = F.css(F.col('crimsonCloth')), cBlk = F.css(F.col('mocheBlack')), cYel = F.css(F.col('sulfurCloth'));
    F.decal(-0.21, 0.54, -0.311, 0.72, 0.34, 0, 'guari-weaving-warp-band', function (g, W, H) {
      g.fillStyle = cRed; g.fillRect(0, 0, W, H);
      guariFrostScrollBand(g, W, H, H * 0.12, H * 0.36, cCream, cRed, cBlk);
      guariFrostScrollBand(g, W, H, H * 0.56, H * 0.32, cYel, cRed, cBlk);
    }, 'cloth');
    /* Skeins of dyed yarn hung over top bar */
    F.rod(0.24, 1.42, -0.34, 0.68, 1.42, -0.34, 0.026, F.col('ragbark'), 'wood');
    for (let s = 0; s < 3; s++) {
      const sx = 0.42 + s * 0.10;
      F.bolster(sx, 1.18, -0.34, 0.44, 0.036, F.TAU / 4, F.col(['crimsonCloth', 'sulfurCloth', 'woadCloth'][s]), 'cloth');
    }

    /* Three carved volcanic-tuff stone dye vats: cochineal-crimson, sulfur-yellow, and woad-blue */
    const vats = [[-0.50, 0.20, 'crimsonCloth'], [-0.04, 0.24, 'sulfurCloth'], [0.42, 0.18, 'woadCloth']];
    for (const [vx, vz, dcol] of vats) {
      F.lathe(vx, 0, vz, [
        [0.17, 0], [0.21, 0.10], [0.20, 0.34], [0.165, 0.36], [0.145, 0.26], [0, 0.25]
      ], 0, F.col('tuffVolcanic'), 'stone', { nu: 16 });
      F.cyl(vx, 0.28, vz, 0.152, 0.025, 0, F.col(dcol), 'cloth');
    }
    F.rod(-0.50, 0.28, 0.20, -0.38, 0.62, 0.28, 0.015, F.col('ragbark'), 'wood');

    /* Coiled basket overflowing with spun cushion-wool cones & drop-spindles */
    F.lathe(0.54, 0, -0.18, [[0.14, 0], [0.19, 0.10], [0.18, 0.24], [0.15, 0.25]], 0, F.col('ichuGold'), 'wicker', { nu: 14, double: true });
    for (let c = 0; c < 4; c++) {
      const a = c * F.TAU / 4 + 0.3;
      F.cone(0.54 + Math.cos(a) * 0.07, 0.18, -0.18 + Math.sin(a) * 0.07, 0.055, 0.18, 0,
        F.col(c % 2 ? 'woolCream' : 'crimsonCloth'), 'cloth');
    }
  }
});

/* ---------------------------------------------------------------- 14. Work Blowpipe Furnace (Huayra) */
FURN({
  key: 'guari_work_blowpipe_furnace', name: 'Perforated clay-and-tuff huayra silver-smelting brazier and blowpipe rack', culture: 'guari', tier: 'common',
  type: 'stove', role: 'forge', setting: 'both', job: 'smithing',
  rooms: ['smithy', 'workshop', 'kitchen', 'cottage', 'yard', 'gu_smelter'], anchor: 'floor',
  clearance: { front: 1.0, left: 0.7, right: 0.7, back: 0.6 },
  materials: ['stone', 'terracotta', 'emissive', 'bamboo', 'bronze', 'metal'], w: 1.06, d: 1.04, h: 1.28, variants: 1,
  build: function (F) {
    /* Circular battered volcanic-tuff smelter hearth pad with charcoal rim */
    F.frustum(-0.02, 0, 0, 0.48, 0.44, 0.22, 0, F.col('tuffVolcanic'), 'stone', 8);
    F.cyl(-0.02, 0.22, 0, 0.40, 0.04, 0, F.col('coalBed'), 'stone');

    /* Flaring perforated terracotta-and-tuff Moche/Andean huayra wind-brazier chimney */
    F.lathe(-0.08, 0.26, -0.02, [
      [0.26, 0], [0.31, 0.18], [0.28, 0.42], [0.24, 0.68], [0.29, 0.84], [0.26, 0.88]
    ], 0, F.col('taliaClay'), 'terracotta', { nu: 18, flute: { n: 6, amp: 0.03 } });
    /* Glowing draft-hole windows around the huayra belly (stepped proud by 4 mm) */
    for (let ring = 0; ring < 2; ring++) {
      const wy = 0.42 + ring * 0.24, wr = ring === 0 ? 0.298 : 0.262;
      for (let k = 0; k < 6; k++) {
        const a = k * F.TAU / 6 + ring * 0.52;
        F.box(-0.08 + Math.sin(a) * wr, wy, -0.02 + Math.cos(a) * wr, 0.055, 0.075, 0.02, a, F.col('ember'), 'glow');
      }
    }
    /* Glowing silver-ore crucible nested in white-hot embers at the open top */
    F.cyl(-0.08, 1.10, -0.02, 0.21, 0.03, 0, F.col('ember'), 'glow');
    F.lathe(-0.08, 1.08, -0.02, [[0.09, 0], [0.12, 0.08], [0.11, 0.12]], 0, F.col('ashlarDark'), 'stone', { nu: 12 });
    F.cyl(-0.08, 1.185, -0.02, 0.088, 0.02, 0, F.col('flame'), 'glow');
    F.cone(-0.08, 1.20, -0.02, 0.065, 0.075, 0, F.col('flame'), 'glow');

    /* Side stone rack holding 4 copper-tuyere-tipped cane blowpipes (pucuna) + silver ingots */
    F.box(0.42, 0, 0.04, 0.18, 0.48, 0.64, 0, F.col('ashlarDark'), 'stone');
    for (let p = 0; p < 4; p++) {
      const pz = -0.18 + p * 0.12;
      F.rod(0.42, 0.48, pz, 0.14, 1.12, pz * 0.5, 0.015, F.col('ichuGold'), 'bamboo');
      /* Tuyere ceramic/copper fire-nozzle tip */
      F.rod(0.20, 0.98, pz * 0.62, 0.11, 1.18, pz * 0.45, 0.021, F.col('copperTip'), 'bronze');
    }
    /* Cooled hammered silver buns ("Apu's sweat") on hearth stone */
    for (let s = 0; s < 2; s++) {
      F.ell(-0.34 + s * 0.13, 0.275, 0.30, 0.052, 0.022, 0.042, 0.3 * s, F.col('tinMirror'), 'metal');
    }
    F.lamp(-0.08, 1.22, -0.02, 0.75, 6);
  }
});

/* ---------------------------------------------------------------- 15. Work Anvil Stone */
FURN({
  key: 'guari_work_anvil_stone', name: 'Polished dark crystalline anvil-stone with planishing hammers and silver plaques', culture: 'guari', tier: 'common',
  type: 'workstation', role: 'anvil', setting: 'both', job: 'smithing',
  rooms: ['smithy', 'workshop', 'armoury', 'yard', 'gu_smelter'], anchor: 'floor',
  clearance: { front: 0.9, left: 0.6, right: 0.6 },
  materials: ['stone', 'metal', 'gold', 'bronze', 'timber', 'jade'], w: 1.06, d: 0.92, h: 0.86, variants: 1,
  build: function (F) {
    /* Heavy battered drystone plinth */
    F.frustum(-0.06, 0, 0, 0.44, 0.39, 0.48, 0, F.col('ashlarDark'), 'stone', 6);
    F.box(-0.12, 0.48, 0, 0.72, 0.06, 0.58, 0, F.col('ashlarCarb'), 'stone');
    /* Domed mirror-polished black basalt/andesite Moche silversmith's anvil-stone (tas) */
    F.lathe(-0.14, 0.54, 0, [
      [0.24, 0], [0.27, 0.08], [0.25, 0.22], [0.20, 0.28], [0, 0.295]
    ], 0, F.col('basaltDark'), 'stone', { nu: 20 });

    /* Half-planished trapezoidal Moche warrior silver back-flap & gilded crescent nose-ornament on the anvil */
    F.box(-0.14, 0.835, 0.02, 0.20, 0.014, 0.26, 0.18, F.col('tinMirror'), 'metal');
    F.ell(-0.06, 0.848, -0.06, 0.055, 0.010, 0.042, -0.3, F.col('giltCopper'), 'gold');

    /* Silversmith's tool tray on right: spherical stone planishing cobbles + hafted bronze chasing hammer + turquoise beads */
    F.box(0.32, 0, 0, 0.34, 0.56, 0.52, 0, F.col('tuffVolcanic'), 'stone');
    F.box(0.32, 0.56, 0, 0.38, 0.04, 0.56, 0, F.col('ragbark'), 'wood');
    F.ell(0.28, 0.635, -0.12, 0.045, 0.038, 0.045, 0, F.col('basaltDark'), 'stone');
    F.ell(0.37, 0.628, -0.04, 0.036, 0.032, 0.036, 0, F.col('basaltDark'), 'stone');
    /* Bronze repoussé hammer */
    F.rod(0.30, 0.61, 0.02, 0.36, 0.62, 0.24, 0.012, F.col('timberDark'), 'wood');
    F.cyl(0.30, 0.595, 0.02, 0.024, 0.085, 0, F.col('copperTip'), 'bronze');
    /* Sewn sheet-silver plaques & turquoise inlay bowl */
    for (let i = 0; i < 3; i++) {
      F.box(0.26 + i * 0.05, 0.60, 0.16, 0.04, 0.010, 0.06, 0.1 * i, F.col('tinMirror'), 'metal');
    }
    F.ell(0.38, 0.615, -0.18, 0.024, 0.016, 0.024, 0, F.col('turquoise'), 'jade');
  }
});

/* ---------------------------------------------------------------- 16. Work Lime-Kiln Set */
FURN({
  key: 'guari_work_lime_kiln_set', name: 'Slaked-lime stone trough, ragbark-turf fuel basket and mural pigment bowls', culture: 'guari', tier: 'common',
  type: 'workstation', setting: 'both', job: 'masonry',
  rooms: ['workshop', 'store', 'yard', 'gu_lime_works'], anchor: 'floor',
  clearance: { front: 0.9, left: 0.5 },
  materials: ['stone', 'plaster', 'timber', 'wicker', 'bark', 'ceramic'], w: 1.62, d: 0.88, h: 1.16, variants: 1,
  build: function (F) {
    /* Carved rectangular carbonate-stone slaking trough with battered corner buttresses */
    F.box(-0.24, 0, 0.02, 1.06, 0.40, 0.68, 0, F.col('ashlarCarb'), 'stone');
    for (const sx of [-0.73, 0.25]) for (const sz of [-0.29, 0.33]) {
      F.frustum(sx, 0, sz, 0.065, 0.048, 0.40, 0, F.col('ashlarDark'), 'stone', 4);
    }
    /* Raised trough walls around creamy slaked-lime putty */
    for (const sz of [-0.28, 0.32]) F.box(-0.24, 0.40, sz, 1.06, 0.10, 0.09, 0, F.col('ashlarCarb'), 'stone');
    for (const sx of [-0.72, 0.24]) F.box(sx, 0.40, 0.02, 0.10, 0.10, 0.54, 0, F.col('ashlarCarb'), 'stone');
    F.box(-0.24, 0.38, 0.02, 0.88, 0.08, 0.48, 0, F.col('slakedLime'), 'plaster');
    F.lathe(-0.34, 0.46, 0.02, [[0.22, 0], [0.16, 0.025], [0.06, 0.04], [0, 0.042]], 0, F.col('limeWhite'), 'plaster', { nu: 14 });

    /* Two long-handled wooden lime-mixing paddles leaning against the trough */
    F.rod(-0.12, 0.46, 0.02, 0.18, 1.14, -0.26, 0.018, F.col('ragbark'), 'wood');
    F.box(-0.14, 0.44, 0.04, 0.12, 0.16, 0.028, 0.25, F.col('slakedLime'), 'plaster');
    F.rod(-0.46, 0.46, 0.06, -0.58, 1.10, -0.24, 0.018, F.col('timberDark'), 'wood');

    /* Right rear: Woven ichu/wicker basket heaped with gnarled ragbark billets & puna turf fuel clods */
    F.lathe(0.54, 0, -0.14, [[0.18, 0], [0.24, 0.14], [0.25, 0.36], [0.22, 0.38]], 0, F.col('ichuDry'), 'wicker', { nu: 16, double: true });
    for (let b = 0; b < 4; b++) {
      const a = -0.4 + b * 0.42;
      F.rod(0.50 + Math.cos(a) * 0.06, 0.24, -0.14 + Math.sin(a) * 0.06,
        0.56 + Math.cos(a) * 0.12, 0.58, -0.14 + Math.sin(a) * 0.10, 0.032, F.col('ragbark'), 'bark');
    }
    F.ell(0.48, 0.38, -0.10, 0.09, 0.055, 0.08, 0.2, F.col('turfFuel'), 'stone');

    /* Right front: Stone bench holding 3 mineral mural-pigment bowls (cochineal red, ochre, brucite teal) */
    F.box(0.54, 0, 0.24, 0.46, 0.22, 0.30, 0, F.col('ashlarDark'), 'stone');
    const pigs = [[0.40, 'mocheRed'], [0.54, 'mocheOchre'], [0.68, 'bruciteTeal']];
    for (const [px, pcol] of pigs) {
      F.lathe(px, 0.22, 0.24, [[0.042, 0], [0.062, 0.04], [0.056, 0.075]], 0, F.col('tuffVolcanic'), 'stone', { nu: 12 });
      F.cyl(px, 0.28, 0.24, 0.046, 0.014, 0, F.col(pcol), 'ceramic');
    }
  }
});

/* ---------------------------------------------------------------- 17. Work Chuno Mat */
FURN({
  key: 'guari_work_chuno_mat', name: 'Ichu-thatch freeze-drying mat spread with black and white chuno frostroots', culture: 'guari', tier: 'common',
  type: 'stack', role: 'store', setting: 'both', job: 'farming',
  rooms: ['store', 'kitchen', 'cottage', 'living', 'shop', 'yard', 'gu_storehouse', 'gu_puna_cottage'], anchor: 'floor',
  clearance: { front: 0.6 },
  materials: ['thatch', 'rope', 'food', 'cloth', 'wicker'], w: 1.56, d: 1.16, h: 0.44, variants: 1,
  build: function (F) {
    /* Thick bound ichu-thatch freeze-drying mat with rolled straw curb */
    F.box(0, 0, 0, 1.50, 0.045, 1.10, 0, F.col('ichuGold'), 'thatch');
    F.tube([[-0.73, 0.035, -0.53], [0.73, 0.035, -0.53], [0.73, 0.035, 0.53], [-0.73, 0.035, 0.53], [-0.73, 0.035, -0.53]],
      0.026, F.col('ichuDry'), 'thatch', { seg: 8 });
    /* Divider rope separating sorted black chuno (left) from leached white tunta/moraya (right) */
    F.rod(-0.04, 0.05, -0.48, -0.04, 0.05, 0.48, 0.014, F.col('ropeHemp'), 'rope');

    /* Sorted heaps & individual tubers of black chuno on left half */
    F.lathe(-0.38, 0.045, -0.06, [[0.26, 0], [0.20, 0.06], [0.08, 0.11], [0, 0.12]], 0, F.col('chunoBlack'), 'food', { nu: 14 });
    for (let i = 0; i < 9; i++) {
      const a = i * 0.72, r = 0.12 + (i % 3) * 0.08;
      F.ell(-0.38 + Math.cos(a) * r, 0.085 + (i % 2) * 0.03, -0.06 + Math.sin(a) * r * 1.2,
        0.042, 0.028, 0.032, a, F.col('chunoBlack'), 'food');
    }
    /* Sorted heaps & tubers of chalk-white leached chuno on right half */
    F.lathe(0.26, 0.045, 0.08, [[0.24, 0], [0.18, 0.055], [0.07, 0.10], [0, 0.11]], 0, F.col('chunoWhite'), 'food', { nu: 14 });
    for (let i = 0; i < 9; i++) {
      const a = i * 0.68 + 0.4, r = 0.11 + (i % 3) * 0.075;
      F.ell(0.26 + Math.cos(a) * r, 0.082 + (i % 2) * 0.028, 0.08 + Math.sin(a) * r * 1.2,
        0.040, 0.026, 0.030, a, F.col('chunoWhite'), 'food');
    }

    /* Open cushion-wool harvest sack & sorting basket at back-right corner */
    F.pillow(0.46, 0.21, -0.28, 0.36, 0.34, 0.32, -0.2, F.col('woolDun'), 'cloth', { side: 0.6, puff: 0.5, round: 3 });
    F.cyl(0.46, 0.36, -0.28, 0.12, 0.04, 0, F.col('chunoWhite'), 'food');
    F.lathe(-0.46, 0.045, 0.32, [[0.11, 0], [0.15, 0.08], [0.14, 0.15]], 0, F.col('ichuGold'), 'wicker', { nu: 12, double: true });
  }
});

/* ---------------------------------------------------------------- 18. Sacred Apu Cairn (Apacheta) */
FURN({
  key: 'guari_sacred_apu_cairn', name: 'High-puna apacheta stacked-stone Apu cairn with sulfur and Qori cords', culture: 'guari', tier: 'common',
  type: 'monument', setting: 'both', job: 'worship',
  rooms: ['shrine', 'antechamber', 'hall', 'yard', 'court', 'gu_huaca_shrine'], anchor: 'floor',
  clearance: { front: 0.7, left: 0.6, right: 0.6, back: 0.6 },
  materials: ['stone', 'cloth', 'rope', 'timber', 'gold'], w: 1.08, d: 1.04, h: 1.44, variants: 1,
  build: function (F) {
    /* Broad base ring of dry-laid puna fieldstones & volcanic tuff boulders */
    F.frustum(0, 0, 0, 0.50, 0.42, 0.26, 0.2, F.col('tuffVolcanic'), 'stone', 7);
    const ringStones = [[-0.36, 0.24], [0.38, 0.20], [-0.30, -0.32], [0.32, -0.30], [0.02, 0.40], [-0.04, -0.38]];
    for (let i = 0; i < ringStones.length; i++) {
      const [sx, sz] = ringStones[i];
      F.ell(sx, 0.11, sz, 0.14, 0.10, 0.12, i * 0.6, F.col(i % 2 ? 'ashlarDark' : 'tuffVolcanic'), 'stone');
    }
    /* Tapering stacked apacheta stone courses rising toward the Lesser Throne */
    F.frustum(0.02, 0.24, -0.01, 0.38, 0.30, 0.26, 0.5, F.col('ashlarDark'), 'stone', 6);
    F.frustum(-0.02, 0.48, 0.01, 0.29, 0.22, 0.24, 1.1, F.col('ashlarCarb'), 'stone', 6);
    F.frustum(0.01, 0.70, -0.01, 0.21, 0.15, 0.22, 0.3, F.col('tuffVolcanic'), 'stone', 5);
    F.frustum(0, 0.90, 0, 0.14, 0.09, 0.20, 0.9, F.col('ashlarCarb'), 'stone', 5);
    /* Crowned with a carved owl-warrior finial block & gilded-copper Apu crescent */
    F.frustum(0, 1.08, 0, 0.095, 0.075, 0.18, 0, F.col('basaltDark'), 'stone', 4);
    const cres = [];
    for (let i = 0; i <= 10; i++) {
      const a = Math.PI * 0.15 + (i / 10) * Math.PI * 0.70;
      cres.push([Math.cos(a) * 0.12, 1.38 - Math.sin(a) * 0.07, 0]);
    }
    F.tube(cres, 0.014, F.col('giltCopper'), 'gold', { seg: 8 });
    F.cyl(0, 1.26, 0, 0.022, 0.08, 0, F.col('ragbark'), 'wood');

    /* Bright yellow Lesser-Throne volcanic sulfur crystal clusters nestled on ledges */
    const sulfurs = [[0.22, 0.48, 0.18, 0.058, 0.13], [0.27, 0.48, 0.13, 0.040, 0.09], [-0.20, 0.70, 0.12, 0.048, 0.11]];
    for (const [sx, sy, sz, sr, sh] of sulfurs) {
      F.cone(sx, sy, sz, sr, sh, sx * 2, F.col('sulfurBright'), 'stone');
    }
    /* Dyed Qori khipu prayer-cord ties & crimson/cream cushion-wool tufts wrapped around the cairn */
    F.lathe(0, 0.88, 0, [[0.152, 0], [0.148, 0.028]], 0, F.col('ropeHemp'), 'rope', { nu: 14 });
    for (let k = 0; k < 5; k++) {
      const a = -0.9 + k * 0.45;
      const cx = Math.sin(a) * 0.16, cz = Math.cos(a) * 0.16;
      F.rod(cx, 0.89, cz, cx * 1.45, 0.60, cz * 1.45, 0.008,
        F.col(['crimsonCloth', 'sulfurCloth', 'woadCloth', 'woolCream', 'crimsonCloth'][k]), 'cloth');
    }
    F.ell(-0.24, 0.51, 0.16, 0.055, 0.042, 0.055, 0, F.col('woolCream'), 'cloth');
    F.ell(-0.18, 0.51, 0.21, 0.045, 0.036, 0.045, 0, F.col('crimsonCloth'), 'cloth');
  }
});
