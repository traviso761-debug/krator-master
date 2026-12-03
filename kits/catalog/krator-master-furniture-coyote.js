/* ======================================================================
   Coyote masterwork furniture (28 pieces):
     The digitigrade Coyote Men of the canyon-tiers, peaks, and high herder
     ranges (kits/coyote; LORE.md).
   Architectural & cultural laws:
     - Adobe banco / mudbrick benches & hooded hearths, Catalhoyuk roof-entry
       0.30 m digitigrade ladders & plastered bucrania, square 1.35x1.35 m
       curled-sleeping fleece beds, tin-bronze tripod braziers with coyote
       protomes, beryl/emerald & turquoise inlay, saffron & orchil-purple
       goat-wool kilims, ostrich-egg canteens & black/white ostrich plumes.
     - HARD LAW: 0 golden feathers (goldbird) anywhere; Runnerbird motifs ONLY
       on coyote_court_runnerbird_throne_bench and coyote_sacred_runner_shrine_altar.
     - Script law: carved/painted Ham tonal pitch-contour grooves ending in an
       upward howl sweep — 0 alphabetic letters.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('coyote', { name: 'Coyote', pack: null,
  influences: 'Taos Pueblo banco, Catalhoyuk roof-entry cells & bucrania, Mycenaean megaron hearths, Navajo/Anatolian kilims, Luristan/Urartian tin-bronze protomes',
  materials: 'adobe banco, limewash, juniper, pine viga, basalt, schist, tin-bronze, turquoise, emerald, terracotta, ostrich eggshell, sheepskin fleece, saffron/lichen-purple goat wool',
  palette: {
    bancoWarm: 0xc59264, bancoDeep: 0x9b6b44, limeCream: 0xefe7d6, plasterBuff: 0xdccbb2,
    juniperDark: 0x563926, juniperMid: 0x7b5338, pinePeeled: 0xa87e54, willowRod: 0x967248,
    basaltDark: 0x423e3b, schistGrey: 0x76756e, schistPale: 0xa6a398,
    bronzeCast: 0xa87c3e, bronzeDark: 0x6e4e26, bronzeBright: 0xc89b52, moltenBronze: 0xff9a2e,
    turquoise: 0x32a6a8, turquoiseDeep: 0x1d7076, emeraldRaw: 0x2a8e58, emeraldBright: 0x42b874,
    saffron: 0xdca028, saffronDeep: 0xb67c18, lichenPurple: 0x6c3268, madderRed: 0xa43828,
    woolIvory: 0xeee6d4, woolCharcoal: 0x2e2926, fleeceCream: 0xf2ead8, fleeceTan: 0xc8b08c,
    rawhide: 0xb69062, leatherDark: 0x5a3822, goatskin: 0x8e623c,
    terracottaSlip: 0xb85c3c, terracottaBuff: 0xcf845c, sootBlack: 0x26211e,
    eggShell: 0xf4eee0, hornBone: 0xdcd0b8, skullWhite: 0xf1ece0, plumeWhite: 0xf5f2ea, plumeBlack: 0x242120,
    emberGlow: 0xe26422, flameAmber: 0xffaa38, grainGold: 0xd4b058, springWater: 0x3b808c
  } });
/* END PALETTE */

/* Deterministic Ham tonal pitch-contour groove painter (0 alphabetic letters) */
function cyf_contourPaint(g, W, H, bgCol, grooveCol, accentCol, seed0) {
  g.fillStyle = bgCol;
  g.fillRect(0, 0, W, H);
  let st = ((seed0 || 23) * 2654435761) >>> 0;
  const rnd = () => { st = (Math.imul(st, 1664525) + 1013904223) >>> 0; return st / 4294967296; };
  const pad = Math.max(3, Math.min(W, H) * 0.10);
  g.strokeStyle = accentCol;
  g.lineWidth = Math.max(1.5, Math.min(W, H) * 0.045);
  g.strokeRect(pad * 0.7, pad * 0.7, W - pad * 1.4, H - pad * 1.4);
  const rows = H > W * 0.75 ? 3 : 2;
  for (let r = 0; r < rows; r++) {
    const yc = pad * 1.5 + (H - pad * 3.0) * ((r + 0.5) / rows);
    const amp = (H - pad * 2.6) / (rows * 3.1);
    g.strokeStyle = grooveCol;
    g.lineWidth = Math.max(2, Math.min(W, H) * 0.06);
    g.lineCap = 'round';
    g.beginPath();
    const segs = 7;
    const x0 = pad * 1.4, x1 = W - pad * 1.4;
    for (let s = 0; s <= segs; s++) {
      const t = s / segs;
      const x = x0 + (x1 - x0) * t;
      const howl = t > 0.78 ? -amp * 1.45 * ((t - 0.78) / 0.22) : Math.sin(t * Math.PI * 3 + r * 1.4 + rnd() * 0.5) * amp * 0.75;
      if (s === 0) g.moveTo(x, yc + howl); else g.lineTo(x, yc + howl);
    }
    g.stroke();
    g.fillStyle = accentCol;
    for (let d = 0; d < 4; d++) {
      const dx = x0 + (x1 - x0) * (0.16 + d * 0.21);
      g.beginPath();
      g.arc(dx, yc - amp * 0.9, Math.max(1.8, amp * 0.28), 0, Math.PI * 2);
      g.fill();
    }
  }
}

function cyf_kilimPaint(g, W, H, cBg, cSaf, cPurp, cRed, cIvory) {
  g.fillStyle = cBg;
  g.fillRect(0, 0, W, H);
  const bw = Math.max(4, Math.min(W, H) * 0.08);
  g.strokeStyle = cSaf;
  g.lineWidth = bw * 0.55;
  g.strokeRect(bw * 0.7, bw * 0.7, W - bw * 1.4, H - bw * 1.4);
  const cols = [cSaf, cPurp, cRed, cIvory];
  const nd = 3;
  for (let i = 0; i < nd; i++) {
    const cx = W * ((i + 0.5) / nd), cy = H * 0.5;
    const rx = (W / nd) * 0.40, ry = H * 0.34;
    for (let k = 3; k >= 1; k--) {
      const s = k / 3;
      g.fillStyle = cols[(i + k) % cols.length];
      g.beginPath();
      g.moveTo(cx, cy - ry * s);
      g.lineTo(cx + rx * s, cy);
      g.lineTo(cx, cy + ry * s);
      g.lineTo(cx - rx * s, cy);
      g.closePath();
      g.fill();
    }
  }
}

function cyf_runnerbirdRelief(g, W, H, bgCol, birdCol, turqCol, contourCol) {
  g.fillStyle = bgCol;
  g.fillRect(0, 0, W, H);
  const cx = W * 0.5, cy = H * 0.52;
  g.strokeStyle = contourCol;
  g.lineWidth = Math.max(2, Math.min(W, H) * 0.035);
  g.strokeRect(W * 0.06, H * 0.06, W * 0.88, H * 0.88);
  g.fillStyle = birdCol;
  g.beginPath();
  g.ellipse(cx, cy, W * 0.16, H * 0.13, -0.18, 0, Math.PI * 2);
  g.fill();
  for (const dir of [-1, 1]) {
    g.beginPath();
    g.moveTo(cx + dir * W * 0.06, cy - H * 0.04);
    g.quadraticCurveTo(cx + dir * W * 0.36, cy - H * 0.28, cx + dir * W * 0.40, cy - H * 0.06);
    g.quadraticCurveTo(cx + dir * W * 0.26, cy + H * 0.06, cx + dir * W * 0.06, cy + H * 0.04);
    g.closePath();
    g.fill();
  }
  g.lineWidth = Math.max(3, W * 0.055);
  g.strokeStyle = birdCol;
  g.beginPath();
  g.moveTo(cx + W * 0.05, cy - H * 0.06);
  g.quadraticCurveTo(cx + W * 0.12, cy - H * 0.28, cx + W * 0.04, cy - H * 0.35);
  g.stroke();
  g.beginPath();
  g.moveTo(cx + W * 0.04, cy - H * 0.35);
  g.lineTo(cx + W * 0.18, cy - H * 0.34);
  g.lineTo(cx + W * 0.05, cy - H * 0.30);
  g.closePath();
  g.fill();
  g.lineWidth = Math.max(2, W * 0.025);
  for (let p = 0; p < 3; p++) {
    const a = -2.4 - p * 0.28;
    g.beginPath();
    g.moveTo(cx + W * 0.02, cy - H * 0.35);
    g.lineTo(cx + W * 0.02 + Math.cos(a) * W * 0.13, cy - H * 0.35 + Math.sin(a) * H * 0.13);
    g.stroke();
  }
  g.lineWidth = Math.max(2.5, W * 0.032);
  for (const lx of [-0.05, 0.07]) {
    g.beginPath();
    g.moveTo(cx + W * lx, cy + H * 0.10);
    g.lineTo(cx + W * (lx - 0.04), cy + H * 0.25);
    g.lineTo(cx + W * (lx + 0.05), cy + H * 0.38);
    g.stroke();
  }
  g.fillStyle = turqCol;
  g.beginPath(); g.arc(cx + W * 0.06, cy - H * 0.34, Math.max(2, W * 0.018), 0, Math.PI * 2); g.fill();
  g.beginPath(); g.arc(cx, cy, Math.max(3, W * 0.035), 0, Math.PI * 2); g.fill();
}

function cyf_ring(F, x, y, z, R, rTube, col, fam, segs) {
  const n = segs || 16, pts = [];
  for (let i = 0; i <= n; i++) {
    const a = (i / n) * F.TAU;
    pts.push([x + Math.cos(a) * R, y, z + Math.sin(a) * R]);
  }
  F.tube(pts, rTube, col, fam, { seg: 8 });
}

/* 1. coyote_common_mud_banquette */
FURN({
  key: 'coyote_common_mud_banquette', name: 'Limewashed adobe banco banquette with saffron runner',
  culture: 'coyote', tier: 'common', type: 'seating', role: 'bench', setting: 'indoor',
  rooms: ['living', 'hall', 'cottage', 'kitchen', 'antechamber'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['plaster', 'stone', 'cloth', 'timber'], w: 1.90, d: 0.72, h: 0.78, variants: 2,
  build: function (F) {
    F.box(0, 0, -0.02, 1.88, 0.10, 0.68, 0, F.col('basaltDark'), 'stone');
    F.box(0, 0.10, -0.01, 1.90, 0.28, 0.68, 0, F.col('limeCream'), 'plaster');
    F.box(0, 0.38, -0.28, 1.90, 0.38, 0.14, 0, F.col('plasterBuff'), 'plaster');
    /* rounded adobe bullnose lip & juniper viga end-pegs */
    F.rod(-0.93, 0.37, 0.33, 0.93, 0.37, 0.33, 0.028, F.col('bancoWarm'), 'plaster');
    for (const sx of [-0.84, 0.84]) F.rod(sx, 0.70, -0.28, sx, 0.70, -0.14, 0.024, F.col('juniperDark'), 'wood');
    /* stuffed woven kilim seat pad & striped front valance */
    F.pillow(0, 0.42, 0.05, 1.78, 0.08, 0.52, 0, F.col(F.variant ? 'lichenPurple' : 'saffron'), 'cloth', { side: 0.45, puff: 0.35 });
    const cBg = F.css(F.col('woolCharcoal')), cSaf = F.css(F.col('saffron')),
      cPurp = F.css(F.col('lichenPurple')), cRed = F.css(F.col('madderRed')), cIv = F.css(F.col('woolIvory'));
    F.decal(0, 0.44, -0.205, 1.72, 0.30, 0, 'cy_banq_kilim_' + F.variant, function (g, W, H) {
      cyf_kilimPaint(g, W, H, cBg, cSaf, cPurp, cRed, cIv);
    }, 'cloth');
    const cLime = F.css(F.col('limeCream')), cBanco = F.css(F.col('bancoDeep')), cTurq = F.css(F.col('turquoise'));
    F.decal(0, 0.13, 0.335, 1.74, 0.20, 0, 'cy_banq_contour', function (g, W, H) {
      cyf_contourPaint(g, W, H, cLime, cBanco, cTurq, 11);
    }, 'plaster');
    for (let i = 0; i < 3; i++) {
      const x = -0.54 + i * 0.54;
      F.pillow(x, 0.57, -0.12, 0.44, 0.28, 0.16, 0, F.col(i === 1 ? 'lichenPurple' : 'madderRed'), 'cloth', { rx: -1.32, side: 0.35 });
    }
    F.bolster(-0.74, 0.50, 0.06, 0.44, 0.075, F.TAU / 4, F.col('saffronDeep'), 'cloth');
    F.bolster(0.74, 0.50, 0.06, 0.44, 0.075, F.TAU / 4, F.col('saffronDeep'), 'cloth');
  }
});

/* 2. coyote_common_curled_fleece_bed — HARD LAW: square 1.35x1.35 m digitigrade curled sleeping bed */
FURN({
  key: 'coyote_common_curled_fleece_bed', name: 'Square curled-sleeping sheepskin bedstead',
  culture: 'coyote', tier: 'common', type: 'bed', role: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'cottage', 'living', 'barracks', 'inn'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'hide', 'cloth', 'rope'], w: 1.35, d: 1.35, h: 0.52, variants: 2,
  build: function (F) {
    for (const sx of [-0.58, 0.58]) for (const sz of [-0.58, 0.58]) {
      F.lathe(sx, 0, sz, [[0.060, 0], [0.046, 0.06], [0.064, 0.12], [0.054, 0.17]], 0, F.col('juniperDark'), 'wood', { nu: 12 });
    }
    F.box(0, 0.13, 0, 1.30, 0.11, 1.30, 0, F.col('juniperMid'), 'wood');
    for (let i = 0; i < 5; i++) {
      const o = -0.44 + i * 0.22;
      F.box(o, 0.19, 0.65, 0.05, 0.05, 0.02, 0, F.col('rawhide'), 'rope');
      F.box(0.65, 0.19, o, 0.02, 0.05, 0.05, 0, F.col('rawhide'), 'rope');
    }
    /* circular curled fleece nest & 3-sided bolster rim */
    F.lathe(0, 0.24, 0, [[0.58, 0], [0.61, 0.07], [0.56, 0.15], [0.36, 0.13], [0.18, 0.05], [0.01, 0.04]], 0,
      F.col(F.variant ? 'fleeceTan' : 'fleeceCream'), 'fur', { nu: 20, lobes: { n: 8, amp: 0.03 } });
    F.pillow(0, 0.30, 0.02, 0.84, 0.10, 0.84, 0, F.col('fleeceCream'), 'fur', { puff: 0.45 });
    const rimPts = [];
    for (let k = 0; k <= 12; k++) {
      const a = -0.78 * Math.PI + (k / 12) * 1.56 * Math.PI;
      rimPts.push([Math.sin(a) * 0.49, 0.41, -Math.cos(a) * 0.49]);
    }
    F.tube(rimPts, 0.088, F.col(F.variant ? 'lichenPurple' : 'saffron'), 'cloth', { seg: 10 });
    for (const sx of [-0.60, 0.60]) {
      F.lathe(sx, 0.24, -0.60, [[0.042, 0], [0.035, 0.16], [0.046, 0.23], [0.016, 0.27]], 0, F.col('juniperDark'), 'wood', { nu: 12 });
    }
    F.pillow(0.26, 0.36, 0.36, 0.46, 0.07, 0.34, 0.35, F.col('madderRed'), 'cloth', { puff: 0.4 });
  }
});

/* 3. coyote_common_hooded_hearth */
FURN({
  key: 'coyote_common_hooded_hearth', name: 'Parabolic banco hooded hearth and bronze stew-pot',
  culture: 'coyote', tier: 'common', type: 'stove', role: 'hearth', setting: 'indoor',
  rooms: ['kitchen', 'living', 'cottage', 'hall', 'inn'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['stone', 'plaster', 'emissive', 'bronze', 'timber'], w: 1.24, d: 0.84, h: 1.68, variants: 2,
  build: function (F) {
    F.box(0, 0, -0.01, 1.20, 0.16, 0.80, 0, F.col('basaltDark'), 'stone');
    F.box(0, 0.16, -0.33, 1.18, 1.50, 0.16, 0, F.col('limeCream'), 'plaster');
    /* tapered adobe cheek walls & parabolic hood */
    for (const sx of [-0.46, 0.46]) {
      F.box(sx, 0.16, -0.02, 0.22, 0.66, 0.62, 0, F.col('limeCream'), 'plaster');
    }
    F.hipRoof(0, 0.82, -0.06, 1.08, 0.52, 0.68, 0, F.col('limeCream'), 'plaster');
    F.box(0, 1.28, -0.22, 0.48, 0.38, 0.34, 0, F.col('limeCream'), 'plaster');
    F.box(0, 0.16, -0.18, 0.70, 0.66, 0.16, 0, F.col('sootBlack'), 'stone');
    /* glowing juniper logs & embers */
    F.ell(0, 0.21, 0.06, 0.26, 0.05, 0.18, 0, F.col('emberGlow'), 'glow');
    F.rod(-0.18, 0.22, 0.02, 0.18, 0.25, 0.12, 0.032, F.col('juniperDark'), 'wood');
    F.rod(-0.14, 0.24, 0.14, 0.16, 0.22, -0.02, 0.030, F.col('juniperDark'), 'wood');
    F.cone(0, 0.25, 0.06, 0.09, 0.17, 0, F.col('flameAmber'), 'glow');
    /* tin-bronze tripod cooking pot */
    F.lathe(0.02, 0.28, 0.12, [[0.06, 0], [0.13, 0.07], [0.11, 0.16], [0.125, 0.19]], 0, F.col('bronzeCast'), 'bronze', { nu: 14 });
    for (let k = 0; k < 3; k++) {
      const a = k * F.TAU / 3 + 0.3;
      F.cyl(0.02 + Math.cos(a) * 0.09, 0.16, 0.12 + Math.sin(a) * 0.09, 0.012, 0.14, 0, F.col('bronzeDark'), 'bronze');
    }
    F.box(0, 0.80, 0.20, 1.06, 0.06, 0.12, 0, F.col('juniperMid'), 'wood');
    const cLime = F.css(F.col('plasterBuff')), cGrv = F.css(F.col('bancoDeep')), cTurq = F.css(F.col('turquoise'));
    F.decal(0, 0.88, 0.22, 0.82, 0.16, 0, 'cy_hearth_contour', function (g, W, H) {
      cyf_contourPaint(g, W, H, cLime, cGrv, cTurq, 31);
    }, 'plaster');
  }
});

/* 4. coyote_common_roof_hatch_ladder — HARD LAW: 0.30 m digitigrade rung spacing */
FURN({
  key: 'coyote_common_roof_hatch_ladder', name: 'Catalhoyuk roof-entry juniper ladder (0.30 m rungs)',
  culture: 'coyote', tier: 'common', type: 'ladder', role: 'ladder', setting: 'both',
  rooms: ['living', 'hall', 'cottage', 'storage', 'yard'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['timber', 'rope', 'hide'], w: 0.68, d: 0.56, h: 2.38, variants: 1,
  build: function (F) {
    const zBot = 0.21, zTop = -0.23, hMax = 2.33;
    for (const sx of [-0.24, 0.24]) {
      F.cyl(sx * 1.06, 0, zBot, 0.042, 0.03, 0, F.col('leatherDark'), 'hide');
      F.tube([
        [sx * 1.06, 0.03, zBot],
        [sx * 1.02, 1.15, (zBot + zTop) * 0.5],
        [sx * 0.96, hMax, zTop]
      ], (t) => 0.036 - 0.006 * t, F.col('pinePeeled'), 'wood', { seg: 8 });
      F.cone(sx * 0.96, hMax - 0.01, zTop, 0.032, 0.05, 0, F.col('juniperDark'), 'wood');
    }
    /* wall hatch bearing cleats contacting z = -d/2 */
    F.box(0, 2.04, -0.25, 0.60, 0.16, 0.05, 0, F.col('juniperDark'), 'wood');
    F.box(0, 1.38, -0.25, 0.58, 0.12, 0.05, 0, F.col('juniperMid'), 'wood');
    /* exact 0.30 m digitigrade rung spacing: y = 0.30, 0.60, 0.90, 1.20, 1.50, 1.80, 2.10 */
    for (let r = 1; r <= 7; r++) {
      const y = r * 0.30;
      const t = y / hMax;
      const zr = zBot + (zTop - zBot) * t;
      const hw = 0.25 * (1.06 - 0.10 * t);
      F.rod(-hw - 0.04, y, zr, hw + 0.04, y, zr, 0.021, F.col('juniperMid'), 'wood');
      for (const s of [-1, 1]) {
        F.ball(s * hw, y, zr, 0.032, F.col('rawhide'), 'rope');
      }
    }
  }
});

/* 5. coyote_common_sunken_grain_bin */
FURN({
  key: 'coyote_common_sunken_grain_bin', name: 'Twin banco-and-schist grain storage bin',
  culture: 'coyote', tier: 'common', type: 'storage', role: 'bin', setting: 'indoor',
  rooms: ['kitchen', 'larder', 'storage', 'cottage', 'living', 'bedroom', 'bakery'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['plaster', 'stone', 'timber', 'food'], w: 1.18, d: 0.78, h: 0.76, variants: 2,
  build: function (F) {
    F.box(0, 0, 0, 1.16, 0.10, 0.76, 0, F.col('schistGrey'), 'stone');
    F.box(0, 0.10, 0, 1.16, 0.56, 0.74, 0, F.col('bancoWarm'), 'plaster');
    F.box(-0.27, 0.58, 0, 0.46, 0.09, 0.58, 0, F.col('sootBlack'), 'stone');
    F.ell(-0.27, 0.65, 0, 0.21, 0.07, 0.26, 0, F.col('grainGold'), 'food');
    F.box(0.27, 0.66, 0, 0.50, 0.05, 0.62, 0, F.col('schistPale'), 'stone');
    F.rod(0.16, 0.73, 0, 0.38, 0.73, 0, 0.022, F.col('juniperDark'), 'wood');
    F.lathe(-0.24, 0.68, 0.04, [[0.04, 0], [0.065, 0.03], [0.055, 0.07]], 0.4, F.col('pinePeeled'), 'wood', { nu: 12 });
    const cBg = F.css(F.col('limeCream')), cGrv = F.css(F.col('bancoDeep')), cTurq = F.css(F.col('saffronDeep'));
    F.decal(0, 0.22, 0.375, 1.02, 0.30, 0, 'cy_grain_bin_tally', function (g, W, H) {
      cyf_contourPaint(g, W, H, cBg, cGrv, cTurq, 41);
    }, 'plaster');
  }
});

/* 6. coyote_work_mealing_stone_trio */
FURN({
  key: 'coyote_work_mealing_stone_trio', name: 'Three-grade slab mealing-bin trio (metate & mano)',
  culture: 'coyote', tier: 'common', type: 'workstation', role: 'mill', setting: 'both', job: 'milling',
  rooms: ['kitchen', 'bakery', 'cottage', 'workshop', 'yard'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['stone', 'plaster', 'wicker', 'food'], w: 1.56, d: 0.76, h: 0.54, variants: 1,
  build: function (F) {
    F.box(0, 0, 0, 1.54, 0.14, 0.74, 0, F.col('bancoDeep'), 'plaster');
    for (let s = 0; s < 4; s++) {
      F.box(-0.73 + s * 0.487, 0.14, 0, 0.06, 0.30, 0.72, 0, F.col('schistGrey'), 'stone');
    }
    F.box(0, 0.14, -0.33, 1.52, 0.34, 0.07, 0, F.col('schistGrey'), 'stone');
    F.box(0, 0.14, 0.33, 1.52, 0.18, 0.07, 0, F.col('bancoWarm'), 'plaster');
    const stoneCols = ['basaltDark', 'schistGrey', 'schistPale'];
    for (let i = 0; i < 3; i++) {
      const cx = -0.49 + i * 0.49;
      F.beam(cx, 0.31, -0.24, cx, 0.19, 0.18, 0.38, 0.07, F.col(stoneCols[i]), 'stone');
      F.rod(cx - 0.15, 0.29, -0.04, cx + 0.15, 0.29, -0.04, 0.040, F.col('schistPale'), 'stone');
      F.ell(cx, 0.18, 0.22, 0.14, 0.04, 0.08, 0, F.col('woolIvory'), 'food');
    }
    F.lathe(0.50, 0.38, -0.14, [[0.10, 0], [0.15, 0.08], [0.16, 0.15]], 0, F.col('rawhide'), 'wicker', { nu: 14 });
  }
});

/* 7. coyote_sacred_skull_horn_pillar */
FURN({
  key: 'coyote_sacred_skull_horn_pillar', name: 'Catalhoyuk whitewashed bucranium skull-and-horn pillar',
  culture: 'coyote', tier: 'common', type: 'shrine', role: 'shrine', setting: 'indoor', job: 'worship',
  rooms: ['temple', 'shrine', 'hall', 'living', 'cottage'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['plaster', 'stone', 'bone', 'terracotta', 'emissive'], w: 0.88, d: 0.58, h: 1.82, variants: 2,
  build: function (F) {
    F.box(0, 0, -0.03, 0.84, 0.20, 0.50, 0, F.col('basaltDark'), 'stone');
    F.box(0, 0.20, -0.10, 0.64, 1.54, 0.36, 0, F.col('limeCream'), 'plaster');
    F.box(0, 1.72, -0.08, 0.72, 0.09, 0.40, 0, F.col('bancoWarm'), 'plaster');
    F.box(0, 0.20, 0.15, 0.72, 0.24, 0.22, 0, F.col('plasterBuff'), 'plaster');
    F.lathe(0, 0.44, 0.15, [[0.055, 0], [0.08, 0.035], [0.065, 0.06]], 0, F.col('terracottaSlip'), 'terracotta', { nu: 12 });
    F.cone(0, 0.50, 0.15, 0.026, 0.06, 0, F.col('flameAmber'), 'glow');
    /* plastered bighorn/ibex bucranium skull & sweeping ridged horns */
    F.ell(0, 1.26, 0.11, 0.11, 0.17, 0.10, 0, F.col('skullWhite'), 'bone');
    F.ell(0, 1.13, 0.15, 0.065, 0.09, 0.08, 0, F.col('skullWhite'), 'bone');
    for (const s of [-1, 1]) {
      F.tube([
        [s * 0.07, 1.37, 0.11],
        [s * 0.22, 1.50, 0.15],
        [s * 0.36, 1.44, 0.06],
        [s * 0.40, 1.26, 0.14]
      ], (t) => 0.048 - 0.026 * t, F.col('hornBone'), 'bone', { seg: 9 });
    }
    const cLime = F.css(F.col('limeCream')), cRed = F.css(F.col('madderRed')), cSaf = F.css(F.col('saffron'));
    F.decal(0, 0.62, 0.085, 0.54, 0.34, 0, 'cy_bucranium_contour', function (g, W, H) {
      cyf_contourPaint(g, W, H, cLime, cRed, cSaf, 53);
    }, 'plaster');
  }
});

/* 8. coyote_common_wall_niche_shelf */
FURN({
  key: 'coyote_common_wall_niche_shelf', name: 'Stepped adobe and juniper wall-niche cupboard',
  culture: 'coyote', tier: 'common', type: 'storage', role: 'cupboard', setting: 'indoor',
  rooms: ['bedroom', 'living', 'kitchen', 'cottage', 'study', 'storage'], anchor: 'wall', clearance: { front: 0.5 },
  materials: ['plaster', 'timber', 'terracotta', 'jade'], w: 1.12, d: 0.38, h: 1.26, variants: 2,
  build: function (F) {
    F.box(0, 0, -0.01, 1.08, 0.14, 0.34, 0, F.col('bancoDeep'), 'plaster');
    F.box(0, 0.14, -0.01, 1.10, 0.96, 0.34, 0, F.col('limeCream'), 'plaster');
    F.box(0, 1.10, -0.01, 0.88, 0.09, 0.34, 0, F.col('bancoWarm'), 'plaster');
    F.box(0, 1.19, -0.01, 0.56, 0.07, 0.32, 0, F.col('bancoWarm'), 'plaster');
    for (const sx of [-0.24, 0.24]) {
      F.box(sx, 0.18, 0.165, 0.42, 0.42, 0.03, 0, F.col('juniperMid'), 'wood');
      F.rod(sx * 0.35, 0.39, 0.16, sx * 0.35, 0.39, 0.19, 0.018, F.col('juniperDark'), 'wood');
    }
    F.box(0, 0.63, 0.00, 1.04, 0.04, 0.34, 0, F.col('juniperDark'), 'wood');
    F.box(0, 0.67, 0.01, 0.92, 0.36, 0.26, 0, F.col('bancoDeep'), 'plaster');
    F.lathe(-0.24, 0.68, 0.03, [[0.06, 0], [0.10, 0.08], [0.07, 0.18], [0.08, 0.22]], 0, F.col('terracottaSlip'), 'terracotta', { nu: 12 });
    F.box(0.20, 0.68, 0.03, 0.22, 0.12, 0.16, 0, F.col('juniperDark'), 'wood');
    F.ell(0.20, 0.81, 0.03, 0.035, 0.018, 0.025, 0, F.col('turquoise'), 'jade');
  }
});

/* 9. coyote_common_terracotta_jar_stand */
FURN({
  key: 'coyote_common_terracotta_jar_stand', name: 'Burnished red-slip terracotta water ollas in juniper stand',
  culture: 'coyote', tier: 'common', type: 'vessel', role: 'pots', setting: 'both',
  rooms: ['kitchen', 'larder', 'cottage', 'living', 'yard', 'inn'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['timber', 'terracotta', 'rope'], w: 0.96, d: 0.52, h: 0.92, variants: 2,
  build: function (F) {
    for (const sx of [-0.41, 0.41]) for (const sz of [-0.19, 0.19]) {
      F.cyl(sx, 0, sz, 0.032, 0.48, 0, F.col('juniperDark'), 'wood');
    }
    F.box(0, 0.14, 0, 0.88, 0.05, 0.42, 0, F.col('juniperMid'), 'wood');
    F.box(0, 0.44, 0, 0.92, 0.06, 0.46, 0, F.col('juniperMid'), 'wood');
    for (const sx of [-0.22, 0.22]) {
      cyf_ring(F, sx, 0.51, 0, 0.13, 0.024, F.col('rawhide'), 'rope', 14);
      F.lathe(sx, 0.34, 0, [[0.05, 0], [0.18, 0.16], [0.19, 0.32], [0.10, 0.46], [0.125, 0.53]],
        0, F.col(sx < 0 ? 'terracottaSlip' : 'terracottaBuff'), 'terracotta', { nu: 16 });
      F.cyl(sx, 0.87, 0, 0.11, 0.035, 0, F.col('pinePeeled'), 'wood');
    }
  }
});

/* 10. coyote_common_ostrich_egg_flask_rack */
FURN({
  key: 'coyote_common_ostrich_egg_flask_rack', name: 'Netted ostrich-egg water canteen rack',
  culture: 'coyote', tier: 'common', type: 'vessel', role: 'store', setting: 'both',
  rooms: ['kitchen', 'larder', 'storage', 'cottage', 'stable', 'yard'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['timber', 'bone', 'rope', 'hide'], w: 0.94, d: 0.46, h: 0.96, variants: 1,
  build: function (F) {
    for (const sx of [-0.40, 0.40]) {
      F.rod(sx, 0, -0.18, sx, 0.92, 0, 0.026, F.col('juniperDark'), 'wood');
      F.rod(sx, 0, 0.18, sx, 0.92, 0, 0.026, F.col('juniperDark'), 'wood');
      F.box(sx, 0.22, 0, 0.04, 0.04, 0.32, 0, F.col('juniperMid'), 'wood');
    }
    F.rod(-0.44, 0.88, 0, 0.44, 0.88, 0, 0.024, F.col('pinePeeled'), 'wood');
    F.rod(-0.43, 0.46, 0, 0.43, 0.46, 0, 0.022, F.col('pinePeeled'), 'wood');
    for (let row = 0; row < 2; row++) {
      const yBase = row === 0 ? 0.56 : 0.14;
      const yBar = row === 0 ? 0.88 : 0.46;
      for (let i = 0; i < 3; i++) {
        const x = -0.25 + i * 0.25;
        const z = row === 0 ? 0.03 : -0.03;
        F.lathe(x, yBase, z, [[0.03, 0], [0.078, 0.07], [0.082, 0.14], [0.055, 0.21], [0.022, 0.25]],
          0, F.col('eggShell'), 'bone', { nu: 14 });
        F.cyl(x, yBase + 0.24, z, 0.016, 0.045, 0, F.col('juniperDark'), 'wood');
        cyf_ring(F, x, yBase + 0.12, z, 0.082, 0.009, F.col('goatskin'), 'hide', 12);
        F.rod(x, yBase + 0.26, z, x, yBar, 0, 0.008, F.col('rawhide'), 'rope');
      }
    }
  }
});

/* 11. coyote_work_goatskin_tripod_churn */
FURN({
  key: 'coyote_work_goatskin_tripod_churn', name: 'Lashed juniper tripod and goatskin butter churn',
  culture: 'coyote', tier: 'common', type: 'workstation', role: 'vat', setting: 'both', job: 'dairy',
  rooms: ['kitchen', 'dairy', 'yard', 'cottage', 'barn'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['timber', 'hide', 'rope', 'terracotta'], w: 1.08, d: 1.02, h: 1.64, variants: 1,
  build: function (F) {
    for (let k = 0; k < 3; k++) {
      const a = k * F.TAU / 3 + 0.52;
      F.tube([
        [Math.cos(a) * 0.46, 0, Math.sin(a) * 0.44],
        [Math.cos(a) * 0.22, 0.85, Math.sin(a) * 0.20],
        [Math.cos(a) * 0.06, 1.60, Math.sin(a) * 0.06]
      ], (t) => 0.032 - 0.010 * t, F.col('pinePeeled'), 'wood', { seg: 8 });
    }
    cyf_ring(F, 0, 1.44, 0, 0.075, 0.020, F.col('rawhide'), 'rope', 12);
    F.tube([
      [-0.28, 0.78, 0],
      [-0.14, 0.68, 0.02],
      [0.10, 0.67, -0.01],
      [0.29, 0.79, 0]
    ], (t) => 0.055 + Math.sin(t * Math.PI) * 0.105, F.col('goatskin'), 'hide', { seg: 12 });
    for (const sx of [-0.24, 0.24]) {
      F.rod(sx, 0.80, 0, sx * 0.25, 1.43, 0, 0.010, F.col('rawhide'), 'rope');
      F.cyl(sx, 0.80, 0, 0.022, 0.06, 0, F.col('juniperDark'), 'wood');
    }
    F.lathe(0, 0, 0.02, [[0.11, 0], [0.16, 0.12], [0.14, 0.24], [0.155, 0.28]], 0, F.col('terracottaSlip'), 'terracotta', { nu: 14 });
  }
});

/* 12. coyote_work_ostrich_pack_saddle_stand */
FURN({
  key: 'coyote_work_ostrich_pack_saddle_stand', name: 'Running-bird pack-saddle trestle and pannier',
  culture: 'coyote', tier: 'common', type: 'rack', role: 'rack', setting: 'both', job: 'herding',
  rooms: ['stable', 'barn', 'yard', 'storage', 'workshop'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'hide', 'cloth', 'wicker', 'bronze'], w: 1.16, d: 0.72, h: 1.14, variants: 1,
  build: function (F) {
    for (const sx of [-0.46, 0.46]) {
      F.rod(sx, 0, -0.28, sx, 0.78, 0, 0.030, F.col('juniperDark'), 'wood');
      F.rod(sx, 0, 0.28, sx, 0.78, 0, 0.030, F.col('juniperDark'), 'wood');
      F.box(sx, 0.24, 0, 0.05, 0.05, 0.44, 0, F.col('juniperMid'), 'wood');
    }
    F.rod(-0.54, 0.78, 0, 0.54, 0.78, 0, 0.052, F.col('pinePeeled'), 'wood');
    F.pillow(0, 0.84, 0, 0.76, 0.12, 0.54, 0, F.col('saffron'), 'cloth', { puff: 0.45 });
    for (const sx of [-0.22, 0.22]) {
      F.tube([
        [sx, 0.68, -0.24],
        [sx, 0.98, -0.12],
        [sx, 1.09, 0],
        [sx, 0.98, 0.12],
        [sx, 0.68, 0.24]
      ], 0.026, F.col('juniperDark'), 'wood', { seg: 8 });
    }
    for (const sz of [-0.14, 0.14]) {
      F.box(0, 0.94, sz, 0.56, 0.04, 0.05, 0, F.col('rawhide'), 'hide');
      cyf_ring(F, 0, 0.72, sz * 1.75, 0.032, 0.008, F.col('bronzeCast'), 'bronze', 10);
    }
    F.box(0.02, 0.42, 0.24, 0.44, 0.28, 0.18, 0, F.col('willowRod'), 'wicker');
  }
});

/* 13. coyote_work_upright_warp_loom */
FURN({
  key: 'coyote_work_upright_warp_loom', name: 'Upright juniper kilim loom with schist warp-weights',
  culture: 'coyote', tier: 'common', type: 'loom', role: 'loom', setting: 'both', job: 'weaving',
  rooms: ['workshop', 'living', 'cottage', 'yard', 'hall'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['timber', 'cloth', 'rope', 'stone'], w: 1.38, d: 0.64, h: 1.88, variants: 2,
  build: function (F) {
    for (const sx of [-0.58, 0.58]) {
      F.box(sx, 0, 0, 0.12, 0.09, 0.58, 0, F.col('juniperDark'), 'wood');
      F.cyl(sx, 0.09, -0.04, 0.042, 1.76, 0, F.col('juniperMid'), 'wood');
      F.rod(sx, 0.09, 0.24, sx, 0.92, -0.03, 0.025, F.col('juniperDark'), 'wood');
    }
    F.rod(-0.66, 1.78, -0.04, 0.66, 1.78, -0.04, 0.040, F.col('pinePeeled'), 'wood');
    F.rod(-0.64, 0.42, -0.04, 0.64, 0.42, -0.04, 0.032, F.col('pinePeeled'), 'wood');
    F.rod(-0.62, 1.08, 0.05, 0.62, 1.08, 0.05, 0.018, F.col('willowRod'), 'wood');
    F.box(0, 1.12, -0.04, 0.98, 0.64, 0.025, 0, F.col('saffron'), 'cloth');
    const cBg = F.css(F.col('woolCharcoal')), cSaf = F.css(F.col('saffron')),
      cPurp = F.css(F.col('lichenPurple')), cRed = F.css(F.col('madderRed')), cIv = F.css(F.col('woolIvory'));
    F.decal(0, 1.14, -0.022, 0.94, 0.60, 0, 'cy_loom_kilim_' + F.variant, function (g, W, H) {
      cyf_kilimPaint(g, W, H, cBg, cSaf, cPurp, cRed, cIv);
    }, 'cloth');
    for (let w = 0; w < 7; w++) {
      const x = -0.42 + w * 0.14;
      F.cyl(x, 0.22, -0.04, 0.007, 0.90, 0, F.col('woolIvory'), 'rope');
      F.lathe(x, 0.16, -0.04, [[0.022, 0], [0.038, 0.03], [0.024, 0.07]], 0, F.col('schistGrey'), 'stone', { nu: 10 });
    }
  }
});

/* 14. coyote_work_spindle_wool_basket */
FURN({
  key: 'coyote_work_spindle_wool_basket', name: 'Coiled willow basket of dyed fleece and stone-whorl spindles',
  culture: 'coyote', tier: 'common', type: 'vessel', role: 'basket', setting: 'both', job: 'weaving',
  rooms: ['living', 'cottage', 'workshop', 'bedroom', 'storage'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['wicker', 'hide', 'cloth', 'timber', 'stone'], w: 0.72, d: 0.66, h: 0.68, variants: 2,
  build: function (F) {
    F.lathe(0, 0, 0, [[0.18, 0], [0.27, 0.16], [0.32, 0.36], [0.30, 0.42]], 0, F.col('willowRod'), 'wicker', { nu: 16 });
    cyf_ring(F, 0, 0.42, 0, 0.30, 0.022, F.col('rawhide'), 'wicker', 16);
    F.ell(-0.08, 0.42, -0.04, 0.15, 0.10, 0.14, 0, F.col('fleeceCream'), 'fur');
    F.ell(0.11, 0.44, 0.05, 0.13, 0.09, 0.12, 0, F.col('saffron'), 'cloth');
    F.ell(0.02, 0.45, -0.09, 0.11, 0.09, 0.11, 0, F.col('lichenPurple'), 'cloth');
    for (let s = 0; s < 3; s++) {
      const sx = -0.08 + s * 0.09, sz = 0.04 * (s - 1);
      F.rod(sx, 0.36, sz, sx + (s - 1) * 0.08, 0.66, sz + 0.04, 0.010, F.col('juniperDark'), 'wood');
      F.cyl(sx + (s - 1) * 0.04, 0.50, sz + 0.02, 0.036, 0.022, 0, F.col('schistPale'), 'stone');
    }
  }
});

/* 15. coyote_common_bronze_tool_peg_rack */
FURN({
  key: 'coyote_common_bronze_tool_peg_rack', name: 'Juniper peg-rail with tin-bronze crook, adze and slings',
  culture: 'coyote', tier: 'common', type: 'rack', role: 'rack', setting: 'indoor',
  rooms: ['cottage', 'workshop', 'hall', 'stable', 'storage'], anchor: 'wall', clearance: { front: 0.4 },
  materials: ['timber', 'bone', 'bronze', 'rope', 'hide'], w: 1.18, d: 0.24, h: 0.76, variants: 1,
  build: function (F) {
    F.box(0, 0.56, -0.09, 1.14, 0.13, 0.05, 0, F.col('juniperMid'), 'wood');
    for (const sx of [-0.46, 0.46]) {
      F.box(sx, 0, -0.095, 0.09, 0.74, 0.04, 0, F.col('juniperDark'), 'wood');
    }
    for (let p = 0; p < 4; p++) {
      const x = -0.42 + p * 0.28;
      F.rod(x, 0.62, -0.09, x, 0.62, 0.05, 0.015, F.col('hornBone'), 'bone');
    }
    /* 1: tin-bronze shepherd crook */
    F.cyl(-0.42, 0.03, 0.02, 0.014, 0.57, 0, F.col('pinePeeled'), 'wood');
    F.tube([[-0.42, 0.60, 0.02], [-0.36, 0.72, 0.02], [-0.30, 0.65, 0.02]], 0.014, F.col('bronzeCast'), 'bronze', { seg: 7 });
    /* 2: hafted flat-cast bronze adze */
    F.cyl(-0.14, 0.16, 0.02, 0.016, 0.46, 0, F.col('juniperDark'), 'wood');
    F.box(-0.14, 0.56, 0.05, 0.07, 0.04, 0.11, 0, F.col('bronzeBright'), 'bronze');
    /* 3: coiled goat-hair sling */
    F.tube([[0.08, 0.60, 0.02], [0.06, 0.44, 0.03], [0.14, 0.34, 0.03], [0.22, 0.44, 0.03], [0.20, 0.60, 0.02]], 0.016, F.col('rawhide'), 'rope', { seg: 7 });
    /* 4: bronze knife in rawhide sheath */
    F.box(0.42, 0.28, 0.02, 0.07, 0.30, 0.04, 0.12, F.col('leatherDark'), 'hide');
    F.cyl(0.42, 0.58, 0.02, 0.020, 0.10, 0, F.col('bronzeCast'), 'bronze');
  }
});

/* 16. coyote_common_ostrich_plume_fan_stand — HARD LAW: black & white ostrich plumes ONLY (0 golden feathers!) */
FURN({
  key: 'coyote_common_ostrich_plume_fan_stand', name: 'Stepped basalt standard with black-and-white ostrich sun-fan',
  culture: 'coyote', tier: 'common', type: 'statue', role: 'plume_stand', setting: 'both',
  rooms: ['hall', 'living', 'antechamber', 'court', 'shrine'], anchor: 'floor', clearance: { front: 0.4 },
  materials: ['stone', 'timber', 'bronze', 'jade', 'hide'], w: 0.68, d: 0.56, h: 1.66, variants: 2,
  build: function (F) {
    F.box(0, 0, 0, 0.48, 0.12, 0.44, 0, F.col('basaltDark'), 'stone');
    F.lathe(0, 0.12, 0, [[0.18, 0], [0.14, 0.14], [0.09, 0.26], [0.06, 0.32]], 0, F.col('schistGrey'), 'stone', { nu: 14 });
    F.cyl(0, 0.42, 0, 0.052, 0.10, 0, F.col('bronzeCast'), 'bronze');
    F.cyl(0, 0.44, 0, 0.022, 0.76, 0, F.col('juniperDark'), 'wood');
    F.box(0, 1.16, 0, 0.22, 0.12, 0.08, 0, F.col('bronzeBright'), 'bronze');
    F.ell(0, 1.22, 0.05, 0.035, 0.035, 0.015, 0, F.col('turquoise'), 'jade');
    /* radiating black and ivory-white ostrich plumes (strictly 0 gold!) */
    for (let i = -3; i <= 3; i++) {
      const ang = i * 0.21;
      const len = 0.39 - Math.abs(i) * 0.022;
      const xTip = Math.sin(ang) * len, yTip = 1.24 + Math.cos(ang) * len;
      const isWhite = (Math.abs(i) % 2 === 0);
      F.tube([
        [Math.sin(ang) * 0.06, 1.24 + Math.cos(ang) * 0.06, 0],
        [xTip * 0.6, 1.24 + (yTip - 1.24) * 0.6, (i % 2) * 0.02],
        [xTip, yTip, (i % 2) * 0.03]
      ], (t) => 0.014 + Math.sin(t * Math.PI) * 0.034, F.col(isWhite ? 'plumeWhite' : 'plumeBlack'), 'fur', { seg: 8 });
    }
  }
});

/* 17. coyote_common_kilim_rug_saffron */
FURN({
  key: 'coyote_common_kilim_rug_saffron', name: 'Saffron and lichen-purple canyon-diamond goat-wool kilim',
  culture: 'coyote', tier: 'common', type: 'rug', role: 'rug', setting: 'indoor',
  rooms: ['living', 'bedroom', 'hall', 'study', 'cottage', 'court', 'shrine'], anchor: 'floor', clearance: {},
  materials: ['cloth', 'rope'], w: 2.10, d: 1.42, h: 0.04, variants: 2,
  build: function (F) {
    F.box(0, 0, 0, 1.96, 0.018, 1.38, 0, F.col(F.variant ? 'lichenPurple' : 'woolCharcoal'), 'cloth');
    F.box(0, 0.018, 0, 1.76, 0.008, 1.18, 0, F.col('saffron'), 'cloth');
    F.box(0, 0.026, 0, 1.56, 0.006, 0.98, 0, F.col('woolIvory'), 'cloth');
    /* three woven stepped canyon-tier diamonds down the central axis */
    for (let i = 0; i < 3; i++) {
      const cx = -0.50 + i * 0.50;
      F.box(cx, 0.032, 0, 0.28, 0.005, 0.28, F.TAU / 8, F.col(i === 1 ? 'lichenPurple' : 'madderRed'), 'cloth');
      F.box(cx, 0.036, 0, 0.14, 0.004, 0.14, F.TAU / 8, F.col('saffron'), 'cloth');
    }
    for (const sx of [-1.01, 1.01]) {
      for (let f = 0; f < 9; f++) {
        F.box(sx, 0.003, -0.60 + f * 0.15, 0.08, 0.012, 0.035, 0, F.col('woolIvory'), 'rope');
      }
    }
  }
});

/* 18. coyote_common_tipi_dew_backrest */
FURN({
  key: 'coyote_common_tipi_dew_backrest', name: 'Peeled-willow slat camp backrest and fleece mat',
  culture: 'coyote', tier: 'common', type: 'chair', role: 'seat', setting: 'both',
  rooms: ['living', 'bedroom', 'cottage', 'yard', 'hall'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'hide', 'cloth'], w: 0.76, d: 0.92, h: 0.94, variants: 2,
  build: function (F) {
    F.box(0, 0, 0.10, 0.68, 0.05, 0.66, 0, F.col('fleeceCream'), 'fur');
    F.pillow(0, 0.08, 0.14, 0.58, 0.07, 0.52, 0, F.col(F.variant ? 'saffron' : 'fleeceTan'), 'cloth', { puff: 0.35 });
    for (const sx of [-0.26, 0, 0.26]) {
      F.rod(sx, 0, -0.40, sx * 0.65, 0.91, -0.14, 0.020, F.col('pinePeeled'), 'wood');
    }
    for (let s = 0; s < 8; s++) {
      const t = s / 7;
      const y = 0.08 + t * 0.80;
      const z = 0.18 - t * 0.32;
      const hw = 0.34 - t * 0.11;
      F.rod(-hw, y, z, hw, y, z, 0.015, F.col('willowRod'), 'wood');
    }
    for (const side of [-1, 1]) {
      F.rod(side * 0.34, 0.06, 0.19, side * 0.23, 0.90, -0.14, 0.018, F.col('madderRed'), 'cloth');
    }
  }
});

/* 19. coyote_work_emerald_sorting_table */
FURN({
  key: 'coyote_work_emerald_sorting_table', name: 'Schist-topped beryl and emerald assay sorting table',
  culture: 'coyote', tier: 'common', type: 'table', role: 'workbench', setting: 'both', job: 'mining',
  rooms: ['workshop', 'study', 'shop', 'hall', 'living', 'cottage'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['timber', 'stone', 'jade', 'bronze', 'terracotta', 'hide'], w: 1.54, d: 0.82, h: 0.96, variants: 2,
  build: function (F) {
    for (const sx of [-0.66, 0.66]) for (const sz of [-0.32, 0.32]) {
      F.lathe(sx, 0, sz, [[0.046, 0], [0.038, 0.32], [0.048, 0.68], [0.042, 0.74]], 0, F.col('juniperDark'), 'wood', { nu: 10 });
    }
    F.box(0, 0.22, 0, 1.38, 0.05, 0.64, 0, F.col('juniperMid'), 'wood');
    F.box(0, 0.72, 0, 1.50, 0.07, 0.78, 0, F.col('juniperMid'), 'wood');
    F.box(-0.14, 0.79, 0, 0.96, 0.025, 0.64, 0, F.col('schistPale'), 'stone');
    for (let c = 0; c < 5; c++) {
      const cx = -0.44 + c * 0.13, cz = (c % 2 ? 0.10 : -0.10);
      F.cone(cx, 0.815, cz, 0.032, 0.06, c * 0.6, F.col(c % 2 ? 'emeraldBright' : 'emeraldRaw'), 'jade');
    }
    F.lathe(0.42, 0.79, -0.12, [[0.07, 0], [0.11, 0.04], [0.10, 0.08]], 0, F.col('terracottaSlip'), 'terracotta', { nu: 12 });
    F.cyl(0.42, 0.79, 0.16, 0.012, 0.14, 0, F.col('bronzeCast'), 'bronze');
    F.rod(0.31, 0.92, 0.16, 0.53, 0.92, 0.16, 0.008, F.col('bronzeBright'), 'bronze');
    F.ell(-0.48, 0.835, 0.18, 0.07, 0.04, 0.06, 0, F.col('leatherDark'), 'hide');
  }
});

/* 20. coyote_work_bronze_crucible_bellows */
FURN({
  key: 'coyote_work_bronze_crucible_bellows', name: 'Tin-bronze pit-furnace, glowing crucible and twin goatskin bellows',
  culture: 'coyote', tier: 'common', type: 'stove', role: 'forge', setting: 'both', job: 'smithing',
  rooms: ['smithy', 'workshop', 'yard'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['stone', 'plaster', 'terracotta', 'emissive', 'hide', 'bronze', 'timber'], w: 1.38, d: 0.96, h: 0.92, variants: 1,
  build: function (F) {
    F.lathe(-0.22, 0, 0, [[0.42, 0], [0.44, 0.28], [0.40, 0.48], [0.30, 0.48], [0.26, 0.30]], 0, F.col('basaltDark'), 'stone', { nu: 16 });
    F.ell(-0.22, 0.38, 0, 0.28, 0.08, 0.28, 0, F.col('emberGlow'), 'glow');
    F.lathe(-0.22, 0.42, 0, [[0.08, 0], [0.13, 0.12], [0.12, 0.24]], 0, F.col('sootBlack'), 'terracotta', { nu: 12 });
    F.cyl(-0.22, 0.64, 0, 0.095, 0.03, 0, F.col('moltenBronze'), 'glow');
    F.box(0.38, 0, 0, 0.54, 0.26, 0.72, 0, F.col('bancoDeep'), 'plaster');
    F.rod(-0.08, 0.34, 0, 0.24, 0.34, 0, 0.034, F.col('terracottaBuff'), 'terracotta');
    for (const sz of [-0.17, 0.17]) {
      F.pillow(0.38, 0.36, sz, 0.36, 0.18, 0.24, 0, F.col('goatskin'), 'hide', { puff: 0.45 });
      F.rod(0.28, 0.46, sz, 0.56, 0.88, sz, 0.018, F.col('juniperDark'), 'wood');
    }
    F.box(-0.24, 0, 0.38, 0.34, 0.10, 0.16, 0, F.col('schistGrey'), 'stone');
    F.box(-0.24, 0.102, 0.38, 0.20, 0.015, 0.06, 0, F.col('bronzeBright'), 'bronze');
  }
});

/* 21. coyote_work_lichen_saffron_dye_vat */
FURN({
  key: 'coyote_work_lichen_saffron_dye_vat', name: 'Heated bronze dye-cauldron with saffron and orchil wool hanks',
  culture: 'coyote', tier: 'common', type: 'workstation', role: 'vat', setting: 'both', job: 'dyeing',
  rooms: ['workshop', 'yard', 'kitchen'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['plaster', 'stone', 'bronze', 'emissive', 'timber', 'cloth'], w: 1.28, d: 0.88, h: 1.12, variants: 2,
  build: function (F) {
    F.lathe(0, 0, 0, [[0.42, 0], [0.44, 0.22], [0.40, 0.42]], 0, F.col('bancoWarm'), 'plaster', { nu: 16 });
    F.ell(0, 0.14, 0.38, 0.12, 0.10, 0.08, 0, F.col('emberGlow'), 'glow');
    F.lathe(0, 0.36, 0, [[0.28, 0], [0.41, 0.14], [0.43, 0.28], [0.45, 0.32]], 0, F.col('bronzeCast'), 'bronze', { nu: 18 });
    F.cyl(0, 0.64, 0, 0.39, 0.03, 0, F.col(F.variant ? 'lichenPurple' : 'saffron'), 'cloth');
    for (const sx of [-0.54, 0.54]) {
      F.box(sx, 0, 0, 0.12, 0.08, 0.46, 0, F.col('schistGrey'), 'stone');
      F.cyl(sx, 0.08, 0, 0.032, 1.00, 0, F.col('pinePeeled'), 'wood');
    }
    F.rod(-0.60, 1.04, 0, 0.60, 1.04, 0, 0.026, F.col('pinePeeled'), 'wood');
    for (let h = 0; h < 3; h++) {
      const hx = -0.24 + h * 0.24;
      F.tube([[hx - 0.04, 1.04, 0], [hx - 0.05, 0.78, 0.02], [hx + 0.04, 0.78, -0.02], [hx + 0.04, 1.04, 0]],
        0.034, F.col(h === 1 ? 'lichenPurple' : 'saffron'), 'cloth', { seg: 8 });
    }
  }
});

/* 22. coyote_court_turquoise_inlay_coffer */
FURN({
  key: 'coyote_court_turquoise_inlay_coffer', name: 'Juniper court coffer with turquoise-and-emerald inlay and paw feet',
  culture: 'coyote', tier: 'court', type: 'storage', role: 'coffer', setting: 'indoor',
  rooms: ['bedroom', 'living', 'hall', 'study', 'court', 'treasury', 'antechamber'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['timber', 'bronze', 'jade'], w: 1.18, d: 0.62, h: 0.74, variants: 2,
  build: function (F) {
    for (const sx of [-0.50, 0.50]) for (const sz of [-0.24, 0.24]) {
      F.lathe(sx, 0, sz, [[0.055, 0], [0.042, 0.06], [0.050, 0.12]], 0, F.col('bronzeCast'), 'bronze', { nu: 10 });
      F.ell(sx, 0.025, sz + (sz > 0 ? 0.03 : -0.03), 0.045, 0.025, 0.055, 0, F.col('bronzeBright'), 'bronze');
    }
    F.box(0, 0.11, 0, 1.12, 0.44, 0.56, 0, F.col('juniperDark'), 'wood');
    F.box(0, 0.55, 0, 1.16, 0.07, 0.60, 0, F.col('juniperMid'), 'wood');
    F.hipRoof(0, 0.62, 0, 1.14, 0.11, 0.58, 0, F.col('juniperDark'), 'wood');
    for (const sx of [-0.38, 0, 0.38]) {
      F.box(sx, 0.12, 0, 0.05, 0.50, 0.58, 0, F.col('bronzeCast'), 'bronze');
    }
    const cWood = F.css(F.col('juniperMid')), cBrz = F.css(F.col('bronzeBright')), cTurq = F.css(F.col('turquoise'));
    F.decal(0, 0.18, 0.285, 0.96, 0.30, 0, 'cy_coffer_mosaic', function (g, W, H) {
      cyf_contourPaint(g, W, H, cWood, cBrz, cTurq, 71);
    }, 'wood');
    for (const sx of [-0.22, 0.22]) {
      F.ell(sx, 0.34, 0.292, 0.042, 0.042, 0.016, 0, F.col(sx < 0 ? 'turquoise' : 'emeraldBright'), 'jade');
    }
  }
});

/* 23. coyote_court_bronze_protome_brazier */
FURN({
  key: 'coyote_court_bronze_protome_brazier', name: 'Cast tin-bronze tripod brazier with coyote-head protomes',
  culture: 'coyote', tier: 'court', type: 'brazier', role: 'brazier', setting: 'both',
  rooms: ['hall', 'court', 'living', 'antechamber', 'temple', 'study'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['bronze', 'emissive', 'jade'], w: 0.82, d: 0.82, h: 0.96, variants: 2,
  build: function (F) {
    for (let k = 0; k < 3; k++) {
      const a = k * F.TAU / 3 + 0.52;
      F.tube([
        [Math.cos(a) * 0.34, 0, Math.sin(a) * 0.34],
        [Math.cos(a) * 0.23, 0.32, Math.sin(a) * 0.23],
        [Math.cos(a) * 0.30, 0.62, Math.sin(a) * 0.30]
      ], 0.032, F.col('bronzeDark'), 'bronze', { seg: 9 });
      const rx = Math.cos(a) * 0.34, rz = Math.sin(a) * 0.34;
      F.ell(rx, 0.78, rz, 0.052, 0.052, 0.072, -a + F.TAU / 4, F.col('bronzeBright'), 'bronze');
      F.cone(Math.cos(a) * 0.38, 0.76, Math.sin(a) * 0.38, 0.030, 0.07, 0, F.col('bronzeBright'), 'bronze');
      for (const ear of [-0.14, 0.14]) {
        F.cone(Math.cos(a + ear) * 0.33, 0.83, Math.sin(a + ear) * 0.33, 0.018, 0.09, 0, F.col('bronzeCast'), 'bronze');
      }
      F.ell(Math.cos(a) * 0.36, 0.80, Math.sin(a) * 0.36, 0.014, 0.014, 0.014, 0, F.col('turquoise'), 'jade');
    }
    cyf_ring(F, 0, 0.28, 0, 0.23, 0.018, F.col('bronzeCast'), 'bronze', 16);
    F.lathe(0, 0.56, 0, [[0.14, 0], [0.33, 0.10], [0.36, 0.22], [0.32, 0.22], [0.26, 0.10]],
      0, F.col('bronzeCast'), 'bronze', { nu: 18, lobes: { n: 12, amp: 0.025 } });
    F.ell(0, 0.74, 0, 0.26, 0.06, 0.26, 0, F.col('emberGlow'), 'glow');
    F.cone(0, 0.78, 0, 0.11, 0.16, 0, F.col('flameAmber'), 'glow');
  }
});

/* 24. coyote_court_megaron_round_hearth */
FURN({
  key: 'coyote_court_megaron_round_hearth', name: 'Mycenaean circular painted-curb megaron court hearth',
  culture: 'coyote', tier: 'court', type: 'stove', role: 'hearth', setting: 'indoor',
  rooms: ['hall', 'court', 'inn', 'tavern'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['stone', 'plaster', 'bronze', 'emissive', 'timber'], w: 1.96, d: 1.96, h: 0.62, variants: 1,
  build: function (F) {
    F.lathe(0, 0, 0, [[0.96, 0], [0.96, 0.10], [0.88, 0.12], [0.86, 0.30], [0.68, 0.30], [0.64, 0.15]],
      0, F.col('limeCream'), 'plaster', { nu: 24 });
    cyf_ring(F, 0, 0.05, 0, 0.94, 0.032, F.col('basaltDark'), 'stone', 24);
    cyf_ring(F, 0, 0.305, 0, 0.78, 0.022, F.col('madderRed'), 'plaster', 24);
    cyf_ring(F, 0, 0.310, 0, 0.72, 0.016, F.col('saffron'), 'plaster', 24);
    F.ell(0, 0.20, 0, 0.56, 0.08, 0.56, 0, F.col('emberGlow'), 'glow');
    for (let i = 0; i < 4; i++) {
      const a = i * F.TAU / 4 + 0.4;
      F.rod(Math.cos(a) * 0.34, 0.21, Math.sin(a) * 0.34, 0, 0.36, 0, 0.042, F.col('juniperDark'), 'wood');
      F.lathe(Math.cos(a) * 0.77, 0.30, Math.sin(a) * 0.77, [[0.04, 0], [0.03, 0.20], [0.05, 0.28]], 0, F.col('bronzeCast'), 'bronze', { nu: 12 });
    }
    F.cone(0, 0.28, 0, 0.24, 0.32, 0, F.col('flameAmber'), 'glow');
  }
});

/* 25. coyote_court_runnerbird_throne_bench — Runnerbird motif PERMITTED here; 0 gold feathers! */
FURN({
  key: 'coyote_court_runnerbird_throne_bench', name: 'Peak-lord throne bench with carved Runnerbird wings and turquoise inlay',
  culture: 'coyote', tier: 'court', type: 'seating', role: 'throne', setting: 'indoor',
  rooms: ['court', 'hall', 'antechamber'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['timber', 'bronze', 'jade', 'cloth', 'hide', 'stone'], w: 1.62, d: 0.86, h: 1.56, variants: 1,
  build: function (F) {
    F.box(0, 0, -0.01, 1.60, 0.14, 0.84, 0, F.col('basaltDark'), 'stone');
    F.box(0, 0.14, -0.02, 1.44, 0.30, 0.74, 0, F.col('juniperDark'), 'wood');
    F.pillow(0, 0.48, 0.02, 1.24, 0.11, 0.62, 0, F.col('lichenPurple'), 'cloth', { side: 0.45, puff: 0.35 });
    for (const sx of [-0.66, 0.66]) {
      F.tube([
        [sx, 0.44, -0.30],
        [sx * 1.05, 0.72, -0.02],
        [sx * 0.98, 0.66, 0.30]
      ], 0.046, F.col('juniperMid'), 'wood', { seg: 9 });
      F.ball(sx * 0.98, 0.66, 0.33, 0.042, F.col('bronzeBright'), 'bronze');
      F.cyl(sx * 0.98, 0.44, 0.28, 0.036, 0.22, 0, F.col('bronzeCast'), 'bronze');
    }
    F.box(0, 0.44, -0.34, 1.38, 0.92, 0.10, 0, F.col('juniperDark'), 'wood');
    const cBg = F.css(F.col('juniperMid')), cBird = F.css(F.col('bronzeBright')),
      cTurq = F.css(F.col('turquoise')), cCont = F.css(F.col('saffron'));
    F.decal(0, 0.50, -0.285, 1.18, 0.78, 0, 'cy_throne_runnerbird', function (g, W, H) {
      cyf_runnerbirdRelief(g, W, H, cBg, cBird, cTurq, cCont);
    }, 'wood');
    for (const sx of [-0.36, 0, 0.36]) {
      F.ell(sx, 1.35, -0.29, 0.042, 0.042, 0.020, 0, F.col(sx === 0 ? 'emeraldBright' : 'turquoise'), 'jade');
    }
    for (let p = -2; p <= 2; p++) {
      const a = p * 0.24;
      F.tube([
        [Math.sin(a) * 0.08, 1.36, -0.34],
        [Math.sin(a) * 0.22, 1.53 - Math.abs(p) * 0.02, -0.34]
      ], 0.024, F.col(p % 2 === 0 ? 'plumeWhite' : 'plumeBlack'), 'fur', { seg: 7 });
    }
  }
});

/* 26. coyote_sacred_frieze_wall_hanging */
FURN({
  key: 'coyote_sacred_frieze_wall_hanging', name: 'Woven canyon-contour and coyote-pack wall frieze',
  culture: 'coyote', tier: 'common', type: 'banner', role: 'tapestry', setting: 'indoor',
  rooms: ['hall', 'living', 'bedroom', 'shrine', 'temple', 'study', 'court'], anchor: 'wall', hung: 'top', clearance: {},
  materials: ['cloth', 'timber', 'bronze', 'rope'], w: 1.76, d: 0.14, h: 1.24, variants: 2,
  build: function (F) {
    F.rod(-0.83, 1.18, -0.02, 0.83, 1.18, -0.02, 0.026, F.col('juniperDark'), 'wood');
    for (const sx of [-0.84, 0.84]) {
      F.ball(sx, 1.18, -0.02, 0.034, F.col('bronzeCast'), 'bronze');
      F.box(sx * 0.78, 0.20, -0.05, 0.05, 0.98, 0.035, 0, F.col('juniperDark'), 'wood');
    }
    F.box(0, 0.10, -0.03, 1.56, 1.06, 0.025, 0, F.col('woolIvory'), 'cloth');
    const cBg = F.css(F.col('woolIvory')), cGrv = F.css(F.col('lichenPurple')),
      cSaf = F.css(F.col('saffronDeep')), cCoy = F.css(F.col('woolCharcoal'));
    F.decal(0, 0.13, -0.012, 1.50, 1.00, 0, 'cy_sacred_frieze_' + F.variant, function (g, W, H) {
      cyf_contourPaint(g, W, H, cBg, cGrv, cSaf, 89 + F.variant);
      g.fillStyle = cCoy;
      for (let i = 0; i < 3; i++) {
        const cx = W * (0.22 + i * 0.28), cy = H * 0.52;
        g.beginPath();
        g.ellipse(cx, cy, W * 0.07, H * 0.045, -0.1, 0, Math.PI * 2);
        g.fill();
        g.beginPath();
        g.moveTo(cx + W * 0.05, cy - H * 0.02);
        g.lineTo(cx + W * 0.10, cy - H * 0.09);
        g.lineTo(cx + W * 0.13, cy - H * 0.05);
        g.closePath();
        g.fill();
      }
    }, 'cloth');
    for (let f = 0; f < 11; f++) {
      F.cyl(-0.70 + f * 0.14, 0.01, -0.03, 0.009, 0.09, 0, F.col('saffron'), 'rope');
    }
  }
});

/* 27. coyote_sacred_runner_shrine_altar — Runnerbird motif PERMITTED here; 0 gold feathers! */
FURN({
  key: 'coyote_sacred_runner_shrine_altar', name: 'Stepped limestone shrine altar with Runnerbird stele and bronze censers',
  culture: 'coyote', tier: 'court', type: 'altar', role: 'altar', setting: 'indoor', job: 'worship',
  rooms: ['temple', 'shrine', 'court', 'hall'], anchor: 'wall', clearance: { front: 1.0 },
  materials: ['stone', 'plaster', 'bronze', 'jade', 'terracotta', 'emissive'], w: 1.48, d: 0.74, h: 1.74, variants: 1,
  build: function (F) {
    F.box(0, 0, -0.01, 1.46, 0.16, 0.72, 0, F.col('basaltDark'), 'stone');
    F.box(0, 0.16, -0.02, 1.36, 0.58, 0.66, 0, F.col('limeCream'), 'plaster');
    F.box(0, 0.74, -0.01, 1.44, 0.08, 0.70, 0, F.col('schistPale'), 'stone');
    F.box(0, 0.82, -0.26, 0.92, 0.82, 0.14, 0, F.col('schistGrey'), 'stone');
    F.hipRoof(0, 1.64, -0.26, 0.96, 0.09, 0.16, 0, F.col('schistPale'), 'stone');
    const cBg = F.css(F.col('schistPale')), cBird = F.css(F.col('bancoDeep')),
      cTurq = F.css(F.col('turquoise')), cCont = F.css(F.col('emeraldRaw'));
    F.decal(0, 0.86, -0.185, 0.82, 0.74, 0, 'cy_shrine_runner_stele', function (g, W, H) {
      cyf_runnerbirdRelief(g, W, H, cBg, cBird, cTurq, cCont);
    }, 'stone');
    for (const sx of [-0.54, 0.54]) {
      F.lathe(sx, 0.82, 0.04, [[0.07, 0], [0.04, 0.16], [0.09, 0.24], [0.07, 0.30]], 0, F.col('bronzeBright'), 'bronze', { nu: 12 });
      F.cone(sx, 1.12, 0.04, 0.032, 0.07, 0, F.col('flameAmber'), 'glow');
    }
    F.lathe(0, 0.82, 0.10, [[0.08, 0], [0.14, 0.06], [0.13, 0.11]], 0, F.col('terracottaSlip'), 'terracotta', { nu: 14 });
    F.ell(0, 0.92, 0.10, 0.06, 0.03, 0.06, 0, F.col('emeraldBright'), 'jade');
  }
});

/* 28. coyote_trade_gate_customs_balance */
FURN({
  key: 'coyote_trade_gate_customs_balance', name: 'Gatehouse toll counter with standing bronze balance and tally rods',
  culture: 'coyote', tier: 'common', type: 'counter', role: 'counter', setting: 'both', job: 'customs',
  rooms: ['shop', 'market', 'gatehouse', 'study', 'warehouse', 'hall'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['timber', 'plaster', 'stone', 'bronze', 'rope', 'jade'], w: 1.72, d: 0.82, h: 1.42, variants: 2,
  build: function (F) {
    F.box(0, 0, 0, 1.68, 0.12, 0.78, 0, F.col('basaltDark'), 'stone');
    F.box(0, 0.12, 0, 1.66, 0.66, 0.74, 0, F.col('bancoWarm'), 'plaster');
    F.box(0, 0.78, 0, 1.72, 0.07, 0.82, 0, F.col('juniperDark'), 'wood');
    const cLime = F.css(F.col('limeCream')), cGrv = F.css(F.col('bancoDeep')), cTurq = F.css(F.col('turquoise'));
    F.decal(0, 0.22, 0.375, 1.48, 0.44, 0, 'cy_customs_front', function (g, W, H) {
      cyf_contourPaint(g, W, H, cLime, cGrv, cTurq, 97);
    }, 'plaster');
    F.lathe(-0.28, 0.85, 0, [[0.10, 0], [0.06, 0.08], [0.03, 0.48], [0.05, 0.54]], 0, F.col('bronzeCast'), 'bronze', { nu: 12 });
    F.tube([[-0.56, 1.35, 0], [-0.28, 1.39, 0], [0.00, 1.35, 0]], 0.016, F.col('bronzeBright'), 'bronze', { seg: 8 });
    for (const bx of [-0.55, -0.01]) {
      F.cyl(bx, 1.07, 0, 0.006, 0.28, 0, F.col('rawhide'), 'rope');
      F.lathe(bx, 1.04, 0, [[0.02, 0], [0.095, 0.025], [0.09, 0.04]], 0, F.col('bronzeBright'), 'bronze', { nu: 12 });
    }
    for (let w = 0; w < 4; w++) {
      F.cyl(0.24 + w * 0.09, 0.85, 0.14, 0.036 - w * 0.005, 0.055 - w * 0.008, 0, F.col('basaltDark'), 'stone');
    }
    F.box(0.46, 0.85, -0.14, 0.28, 0.14, 0.20, 0, F.col('juniperMid'), 'wood');
    F.ell(0.46, 0.995, -0.14, 0.035, 0.016, 0.025, 0, F.col('turquoise'), 'jade');
    for (let r = 0; r < 4; r++) {
      F.rod(0.08, 0.87, -0.22 + r * 0.04, 0.30, 0.87, -0.20 + r * 0.04, 0.011, F.col('pinePeeled'), 'wood');
    }
  }
});
