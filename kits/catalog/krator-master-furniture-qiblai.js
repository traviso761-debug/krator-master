/* ======================================================================
   Qiblai furniture: the Sacred Temple-City of Qiblai under the Prismarchy
   of the Eight Spoke Monasteries & the Rainbow Temple (kits/qiblai/PLAN.md;
   lore/tongues-of-krator.html "Xanadui"; kits/qiblai/src/89q0x-qb-xanadui.js).
   Strict cultural & script laws:
     - Architecture & craft: Tibetan / Himalayan monastery & town woodwork,
       maroon penjung friezes, lime-washed cedar, gilt copper, yak-butter lamps,
       Order of the White Lily chirurgy & analgesic poppy/lily apothecary,
       sacred Alph ghat ablution urns, and honey-dew / milk-of-Paradise stores.
     - Script: Tocharian-weight Xanadui Sound-Grid Syllabary + 8-spoked wheel
       stop ONLY — zero Latin/English letters anywhere!
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('qiblai', { name: 'Qiblai', pack: 'xanadu', influences: 'Tibetan Lhasa/Gyantse monastic & domestic lacquerwork, gilt-copper kora prayer drums, Tocharian-weight Sound-Grid steles, White Lily monastic hospital wards',
  materials: 'cedar, walnut, maroon & vermilion lacquer, lime-white plaster, gilt copper, brass, black iron, white marble, basalt stele stone, turquoise glaze, silk brocade, yak wool, coiled straw wicker, honey-wax',
  palette: {
    lacquerMaroon: 0x5a1c1c, lacquerCrimson: 0x9c2420, lacquerVermilion: 0xc43c28, lacquerBlack: 0x1e1816,
    limeWhite: 0xf4f0e6, marbleLotus: 0xe8e2d4, steleBasalt: 0x282a2e, stoneGhat: 0x7c766c,
    timberCedar: 0x865c3c, timberWalnut: 0x4e3422,
    gilt: 0xdcb23c, goldDeep: 0xb68a24, copper: 0xc46a34, brass: 0xc29638, ironStrap: 0x2c2826,
    turquoise: 0x2ca298, turquoiseDeep: 0x1e6e6a,
    silkSaffron: 0xe0a228, silkIndigo: 0x284a7c, silkCrimson: 0xa42424, silkIvory: 0xf2ece0,
    woolMaroon: 0x6e2424, woolYak: 0x8a7458, linen: 0xebe5d6,
    wickerStraw: 0xc4a866, ropeYak: 0x6a543c,
    waxHoney: 0xdca030, milkCream: 0xf5f0df, poppyCake: 0x6c4830, poppyPod: 0x9c8860,
    springWater: 0x4694a4, porcelain: 0xf0ece2, flame: 0xffbe4a, whiteHot: 0xfff4d2,
    /* the eight spokes' silks the council chairs need beyond crimson, saffron, gold, turquoise and white (2026-12-07) */
    silkGreen: 0x2e7a3f, silkAzure: 0x2a5cb1, silkViolet: 0x5e3481
  } });
/* END PALETTE */

/* Canonical Qiblai 8-spoked Wheel & Tocharian-weight Xanadui Sound-Grid Syllabary painters
   (pure standard Canvas2D — zero Path2D, zero 0x literals, zero Latin letters) */
function qbf_drawWheel(g, cx, cy, R, rimCol, hubCol, broken) {
  g.strokeStyle = rimCol;
  g.lineCap = 'round';
  g.lineWidth = Math.max(1.8, R * 0.13);
  g.beginPath();
  if (broken) g.arc(cx, cy, R * 0.80, 0.42, Math.PI * 2 - 0.32);
  else g.arc(cx, cy, R * 0.80, 0, Math.PI * 2);
  g.stroke();
  g.lineWidth = Math.max(1.2, R * 0.075);
  for (let i = 0; i < 8; i++) {
    if (broken && i === 0) continue;
    const a = (i / 8) * Math.PI * 2;
    const rEnd = (broken && (i === 1 || i === 7)) ? R * 0.68 : R * 0.94;
    g.beginPath();
    g.moveTo(cx + Math.cos(a) * R * 0.20, cy + Math.sin(a) * R * 0.20);
    g.lineTo(cx + Math.cos(a) * rEnd, cy + Math.sin(a) * rEnd);
    g.stroke();
  }
  g.fillStyle = hubCol;
  g.beginPath(); g.arc(cx, cy, R * 0.21, 0, Math.PI * 2); g.fill();
}

function qbf_drawAksara(g, cx, cy, s, idx, inkCol) {
  /* Tocharian-slanted broad-nib Xanadui Sound-Grid syllable block:
     head-bar (matra) + descending stem + geometric consonant + vowel horn / subjoined hook */
  g.strokeStyle = inkCol;
  g.fillStyle = inkCol;
  g.lineCap = 'square';
  g.lineJoin = 'miter';
  const lw = Math.max(1.3, s * 0.14);
  g.lineWidth = lw;
  const top = cy - s * 0.36, bot = cy + s * 0.38;
  /* Slanted head-bar */
  g.beginPath();
  g.moveTo(cx - s * 0.36, top);
  g.lineTo(cx + s * 0.36, top - s * 0.03);
  g.stroke();
  /* Right or central stem */
  const sx = cx + ((idx % 3 === 0) ? 0.20 : 0.04) * s;
  g.beginPath();
  g.moveTo(sx, top);
  g.lineTo(sx - s * 0.04, bot);
  g.stroke();
  /* Consonant body by Sound-Grid varga (0..6) */
  const k = idx % 7;
  g.beginPath();
  if (k === 0) {
    /* Velar square hook */
    g.moveTo(cx - s * 0.26, top);
    g.lineTo(cx - s * 0.28, cy + s * 0.08);
    g.lineTo(sx, cy + s * 0.08);
  } else if (k === 1) {
    /* Palatal rounded bowl */
    g.arc(cx - s * 0.08, cy + s * 0.02, s * 0.22, Math.PI * 0.65, Math.PI * 1.95);
  } else if (k === 2) {
    /* Retroflex horned double-curve */
    g.moveTo(sx, cy - s * 0.14);
    g.quadraticCurveTo(cx - s * 0.34, cy - s * 0.06, cx - s * 0.22, cy + s * 0.22);
    g.lineTo(cx + s * 0.22, cy + s * 0.20);
  } else if (k === 3) {
    /* Dental triangle loop */
    g.moveTo(sx, cy - s * 0.16);
    g.lineTo(cx - s * 0.30, cy + s * 0.14);
    g.lineTo(sx, cy + s * 0.18);
  } else if (k === 4) {
    /* Labial open U-cup */
    g.moveTo(cx - s * 0.26, top);
    g.quadraticCurveTo(cx - s * 0.28, cy + s * 0.22, sx, cy + s * 0.16);
  } else if (k === 5) {
    /* Semivowel / sibilant crossbar fork */
    g.moveTo(cx - s * 0.30, cy);
    g.lineTo(cx + s * 0.28, cy - s * 0.02);
    g.moveTo(cx - s * 0.18, top);
    g.lineTo(cx - s * 0.22, cy + s * 0.26);
  } else {
    /* Aspirate spiral-tail ligature */
    g.arc(cx - s * 0.10, cy - s * 0.04, s * 0.18, 0, Math.PI * 1.5);
    g.lineTo(cx + s * 0.24, bot);
  }
  g.stroke();
  /* Vowel diacritic horn above head-bar or subjoined curl below */
  if (idx % 2 === 0) {
    g.beginPath();
    g.moveTo(cx - s * 0.06, top);
    g.quadraticCurveTo(cx + s * 0.12, top - s * 0.28, cx + s * 0.28, top - s * 0.18);
    g.stroke();
  }
  if (idx % 4 === 1) {
    g.beginPath(); g.arc(cx, top - s * 0.20, Math.max(1.3, s * 0.07), 0, Math.PI * 2); g.fill();
  }
  if (idx % 3 === 2) {
    g.beginPath();
    g.arc(sx - s * 0.06, bot + s * 0.08, s * 0.12, 0, Math.PI);
    g.stroke();
  }
}

function qbf_drawSoundGridPanel(g, x0, y0, pw, ph, cols, rows, inkCol, accentCol, wheelStop) {
  const cw = pw / cols, ch = ph / rows, s = Math.min(cw, ch) * 0.72;
  for (let r = 0; r < rows; r++) {
    for (let c = 0; c < cols; c++) {
      const cx = x0 + (c + 0.5) * cw, cy = y0 + (r + 0.54) * ch;
      if (wheelStop && r === rows - 1 && c === cols - 1) {
        qbf_drawWheel(g, cx, cy - s * 0.04, s * 0.48, accentCol, inkCol, false);
      } else {
        qbf_drawAksara(g, cx, cy, s, r * 7 + c * 3 + 1, (r === 0 && accentCol) ? accentCol : inkCol);
      }
    }
  }
}

/* ================================================================ SACRED & COURT (5) */

/* 1. Court Prismarch Seat */
FURN({
  key: 'qiblai_court_prismarch_seat', name: 'Lotus-carved lacquer & gilt Prismarch spoke-throne', culture: 'qiblai', tier: 'court',
  type: 'seating', role: 'throne', setting: 'indoor',
  rooms: ['hall', 'audience', 'shrine'], anchor: 'floor',
  clearance: { front: 0.95, left: 0.35, right: 0.35, back: 0.15 },
  materials: ['stone', 'lacquer', 'gold', 'cloth', 'jade'], w: 1.28, d: 0.96, h: 1.66, variants: 4,
  build: function (F) {
    const maroon = F.col('lacquerMaroon'), crim = F.col('lacquerCrimson'), gilt = F.col('gilt'), turq = F.col('turquoise');
    const spokeCols = [F.col('silkCrimson'), F.col('silkSaffron'), F.col('silkIndigo'), F.col('silkIvory')];
    const spoke = spokeCols[F.variant % 4];
    /* Stepped white-marble & carved gilt-lotus throne dais */
    F.box(0, 0, 0.01, 1.24, 0.11, 0.92, 0, F.col('marbleLotus'), 'stone');
    F.lathe(0, 0.11, 0, [[0.43, 0], [0.39, 0.05], [0.45, 0.12], [0.41, 0.16]], 0, gilt, 'gold',
      { nu: 24, lobes: { n: 12, amp: 0.04 } });
    F.box(0, 0.27, 0, 1.06, 0.22, 0.78, 0, maroon, 'lacquer');
    /* Spoke-order silk brocade frontal apron with Xanadui Dikri calligraphy */
    F.decal(0, 0.28, 0.393, 0.56, 0.20, 0, 'qb_throne_frontal_' + F.variant, (g, W, H) => {
      g.fillStyle = F.css(spoke); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(gilt); g.lineWidth = 3; g.strokeRect(4, 4, W - 8, H - 8);
      qbf_drawSoundGridPanel(g, W * 0.10, H * 0.16, W * 0.80, H * 0.68, 4, 1, F.css(gilt), F.css(F.col('lacquerBlack')), true);
    }, 'cloth');
    /* Quilted silk seat cushion + brocade bolster + scrolling lacquer cloud-armrests */
    F.pillow(0, 0.54, 0.03, 0.94, 0.11, 0.68, 0, spoke, 'cloth', { side: 0.4, puff: 0.6 });
    F.bolster(0, 0.62, -0.22, 0.82, 0.075, 0, F.col('silkSaffron'), 'cloth');
    for (const sx of [-1, 1]) {
      F.box(sx * 0.48, 0.49, 0.02, 0.08, 0.26, 0.68, 0, crim, 'lacquer');
      const scroll = [[sx * 0.48, 0.75, -0.32], [sx * 0.50, 0.82, 0.18], [sx * 0.52, 0.77, 0.38], [sx * 0.47, 0.71, 0.34]];
      F.tube(scroll, 0.032, gilt, 'gold', { seg: 10 });
    }
    /* Stepped torana temple-backrest + turquoise bosses + top 8-spoked gilt Wheel crest (reaches y = 1.65) */
    F.box(0, 0.49, -0.36, 1.00, 0.84, 0.06, 0, maroon, 'lacquer');
    F.box(0, 1.33, -0.36, 1.14, 0.09, 0.11, 0, crim, 'lacquer');
    F.box(0, 1.42, -0.36, 0.84, 0.06, 0.09, 0, gilt, 'gold');
    F.decal(0, 0.64, -0.328, 0.72, 0.62, 0, 'qb_throne_back_' + F.variant, (g, W, H) => {
      g.fillStyle = F.css(crim); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(gilt); g.lineWidth = 3; g.strokeRect(5, 5, W - 10, H - 10);
      qbf_drawWheel(g, W * 0.5, H * 0.42, W * 0.26, F.css(gilt), F.css(turq), false);
      qbf_drawSoundGridPanel(g, W * 0.12, H * 0.72, W * 0.76, H * 0.22, 5, 1, F.css(F.col('limeWhite')), F.css(gilt), false);
    }, 'lacquer');
    for (const sx of [-0.38, 0.38]) F.ball(sx, 1.375, -0.30, 0.024, turq, 'jade');
    /* Sculpted 3D gilt Dharma/Song wheel finial at crown */
    const crestRing = [];
    for (let i = 0; i <= 20; i++) {
      const a = (i / 20) * F.TAU;
      crestRing.push([Math.cos(a) * 0.085, 1.56 + Math.sin(a) * 0.085, -0.35]);
    }
    F.tube(crestRing, 0.014, gilt, 'gold', { seg: 8 });
    for (let k = 0; k < 4; k++) {
      const a = (k / 4) * Math.PI;
      F.rod(-Math.cos(a) * 0.08, 1.56 - Math.sin(a) * 0.08, -0.35, Math.cos(a) * 0.08, 1.56 + Math.sin(a) * 0.08, -0.35, 0.007, gilt, 'gold');
    }
    F.ball(0, 1.56, -0.35, 0.025, turq, 'jade');
  }
});

/* 2. Court Sound-Grid Syllabary Stele */
FURN({
  key: 'qiblai_court_soundgrid_syllabary_stele', name: 'Engraved basalt Xanadui Sound-Grid syllabary stele', culture: 'qiblai', tier: 'court',
  type: 'board', setting: 'both',
  rooms: ['school', 'library', 'study', 'shrine', 'hall'], anchor: 'wall',
  clearance: { front: 0.75, left: 0.15, right: 0.15, back: 0 },
  materials: ['stone', 'lacquer', 'gold', 'jade'], w: 1.18, d: 0.42, h: 1.84, variants: 1,
  build: function (F) {
    const basalt = F.col('steleBasalt'), maroon = F.col('lacquerMaroon'), gilt = F.col('gilt'), marble = F.col('marbleLotus');
    /* Carved lotus-stone plinth flush at z = -0.21 */
    F.box(0, 0, -0.01, 1.14, 0.16, 0.40, 0, marble, 'stone');
    F.box(0, 0.16, -0.02, 1.02, 0.10, 0.36, 0, gilt, 'gold');
    /* Battered maroon-lacquer monastery pillar frame + basalt syllabary slab */
    for (const sx of [-0.46, 0.46]) {
      F.frustum(sx, 0.26, -0.04, 0.065, 0.050, 1.32, 0, maroon, 'lacquer', 4);
    }
    F.box(0, 0.26, -0.06, 0.84, 1.32, 0.16, 0, basalt, 'stone');
    /* Proud 2 mm engraved 5x7 Sound-Grid Syllabary matrix decal */
    F.decal(0, 0.32, 0.022, 0.76, 1.20, 0, 'qb_soundgrid_stele', (g, W, H) => {
      g.fillStyle = F.css(basalt); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(gilt); g.lineWidth = 2.5; g.strokeRect(6, 6, W - 12, H - 12);
      /* Header wheel & ruled Sound-Grid consonant-vowel varga cells */
      qbf_drawWheel(g, W * 0.5, H * 0.10, W * 0.11, F.css(gilt), F.css(F.col('turquoise')), false);
      g.strokeStyle = F.css(F.col('stoneGhat')); g.lineWidth = 1;
      const gx = W * 0.08, gy = H * 0.20, gw = W * 0.84, gh = H * 0.74;
      for (let r = 0; r <= 7; r++) { g.beginPath(); g.moveTo(gx, gy + gh * r / 7); g.lineTo(gx + gw, gy + gh * r / 7); g.stroke(); }
      for (let c = 0; c <= 5; c++) { g.beginPath(); g.moveTo(gx + gw * c / 5, gy); g.lineTo(gx + gw * c / 5, gy + gh); g.stroke(); }
      qbf_drawSoundGridPanel(g, gx, gy, gw, gh, 5, 7, F.css(F.col('limeWhite')), F.css(gilt), true);
    }, 'stone');
    /* Projecting penjung maroon cornice, gilt beam-ends & turquoise wheel finial (reaches y = 1.83) */
    F.box(0, 1.58, -0.02, 1.16, 0.12, 0.38, 0, maroon, 'lacquer');
    F.box(0, 1.70, -0.01, 1.06, 0.05, 0.34, 0, gilt, 'gold');
    F.lathe(0, 1.75, -0.01, [[0.075, 0], [0.04, 0.05], [0.015, 0.08]], 0, F.col('turquoise'), 'jade', { nu: 14 });
  }
});

/* 3. Common Kora Wheel Row */
FURN({
  key: 'qiblai_common_kora_wheel_row', name: 'Monastery row of five spun gilt-copper kora prayer drums', culture: 'qiblai', tier: 'common',
  type: 'shrine', setting: 'both',
  rooms: ['shrine', 'antechamber', 'hall', 'living'], anchor: 'wall',
  clearance: { front: 0.65, left: 0.1, right: 0.1, back: 0 },
  materials: ['lacquer', 'timber', 'bronze', 'gold', 'stone'], w: 1.56, d: 0.38, h: 1.28, variants: 1,
  build: function (F) {
    const maroon = F.col('lacquerMaroon'), cedar = F.col('timberCedar'), copper = F.col('copper'), gilt = F.col('gilt'), stone = F.col('stoneGhat');
    /* Stone plinth blocks & flush rear timber framing at z = -0.19 */
    for (const sx of [-0.70, 0, 0.70]) {
      F.box(sx, 0, -0.01, 0.14, 0.22, 0.34, 0, stone, 'stone');
    }
    F.box(0, 0.22, -0.165, 1.50, 0.92, 0.05, 0, cedar, 'wood');
    for (const sx of [-0.72, 0.72]) F.box(sx, 0.22, -0.01, 0.07, 0.92, 0.30, 0, maroon, 'lacquer');
    F.box(0, 0.22, -0.01, 1.52, 0.06, 0.32, 0, maroon, 'lacquer');
    F.box(0, 1.08, -0.01, 1.54, 0.07, 0.34, 0, maroon, 'lacquer');
    F.box(0, 1.15, 0.0, 1.56, 0.10, 0.37, 0, maroon, 'lacquer');
    F.box(0, 1.25, 0.0, 1.48, 0.025, 0.34, 0, gilt, 'gold');
    /* Five vertical bronze spindles carrying embossed gilt-copper kora prayer wheels + centrifugal lead/gold chain weights */
    for (let i = 0; i < 5; i++) {
      const wx = -0.54 + i * 0.27;
      F.rod(wx, 0.28, 0.02, wx, 1.08, 0.02, 0.012, copper, 'bronze');
      F.lathe(wx, 0.42, 0.02, [
        [0.05, 0], [0.105, 0.04], [0.102, 0.22], [0.112, 0.25], [0.102, 0.28], [0.105, 0.46], [0.05, 0.50]
      ], 0, i % 2 ? copper : gilt, i % 2 ? 'bronze' : 'gold', { nu: 20 });
      /* Proud curved-front mantra band decal on each drum */
      F.decal(wx, 0.58, 0.135, 0.13, 0.18, 0, 'qb_kora_drum_' + (i % 2), (g, W, H) => {
        g.fillStyle = F.css(maroon); g.fillRect(0, 0, W, H);
        qbf_drawSoundGridPanel(g, W * 0.08, H * 0.12, W * 0.84, H * 0.76, 2, 2, F.css(gilt), F.css(gilt), false);
      }, 'lacquer');
      /* Spinning governor weight dangling on short side cord */
      const ang = i * 1.1;
      const bx = wx + Math.cos(ang) * 0.115, bz = 0.02 + Math.sin(ang) * 0.115;
      F.rod(wx + Math.cos(ang) * 0.095, 0.56, 0.02 + Math.sin(ang) * 0.095, bx, 0.48, bz, 0.004, copper, 'bronze');
      F.ball(bx, 0.47, bz, 0.016, gilt, 'gold');
    }
  }
});

/* 4. Court Broken Wheel Orrery */
FURN({
  key: 'qiblai_court_broken_wheel_orrery', name: 'Gilt-bronze & turquoise Broken Wheel celestial orrery', culture: 'qiblai', tier: 'court',
  type: 'monument', setting: 'indoor',
  rooms: ['study', 'library', 'shrine', 'hall'], anchor: 'floor',
  clearance: { front: 0.55, left: 0.55, right: 0.55, back: 0.55 },
  materials: ['lacquer', 'bronze', 'gold', 'jade', 'stone'], w: 0.96, d: 0.96, h: 1.46, variants: 1,
  build: function (F) {
    const maroon = F.col('lacquerMaroon'), gilt = F.col('gilt'), brass = F.col('brass'), turq = F.col('turquoise');
    /* Octagonal marble base & maroon-lacquer lotus stand */
    F.frustum(0, 0, 0, 0.44, 0.40, 0.12, 0, F.col('marbleLotus'), 'stone', 8);
    F.frustum(0, 0.12, 0, 0.30, 0.22, 0.48, 0, maroon, 'lacquer', 8);
    F.lathe(0, 0.60, 0, [[0.26, 0], [0.28, 0.06], [0.12, 0.12], [0.06, 0.24], [0.10, 0.28]], 0, brass, 'bronze', { nu: 20 });
    /* Outer meridian horizon cradle */
    const eq = [];
    for (let i = 0; i <= 24; i++) {
      const a = (i / 24) * F.TAU;
      eq.push([Math.cos(a) * 0.42, 1.06, Math.sin(a) * 0.42]);
    }
    F.tube(eq, 0.016, brass, 'bronze', { seg: 8 });
    for (let k = 0; k < 4; k++) {
      const a = k * Math.PI * 0.5;
      F.tube([[Math.cos(a) * 0.10, 0.84, Math.sin(a) * 0.10], [Math.cos(a) * 0.34, 0.90, Math.sin(a) * 0.34], [Math.cos(a) * 0.42, 1.06, Math.sin(a) * 0.42]],
        0.012, brass, 'bronze', { seg: 8 });
    }
    /* Central turquoise-jade world-sphere of Krator */
    F.ball(0, 1.06, 0, 0.135, turq, 'jade');
    /* Tilted gilt-gold BROKEN WHEEL (the shattered Ancient Station in orbit: 300-deg fractured ring + 7 spokes + 1 snapped stub!) */
    const tilt = 0.48, ct = Math.cos(tilt), st = Math.sin(tilt);
    const bRing = [];
    for (let i = 0; i <= 22; i++) {
      const a = 0.48 + (i / 22) * (F.TAU - 0.96);
      const lx = Math.cos(a) * 0.36, lz = Math.sin(a) * 0.36;
      bRing.push([lx, 1.08 + lz * st, lz * ct]);
    }
    F.tube(bRing, 0.022, gilt, 'gold', { seg: 10 });
    for (let s = 0; s < 8; s++) {
      const a = (s / 8) * F.TAU;
      const r1 = (s === 0) ? 0.22 : 0.355;
      const lx0 = Math.cos(a) * 0.145, lz0 = Math.sin(a) * 0.145;
      const lx1 = Math.cos(a) * r1, lz1 = Math.sin(a) * r1;
      F.rod(lx0, 1.08 + lz0 * st, lz0 * ct, lx1, 1.08 + lz1 * st, lz1 * ct, 0.009, gilt, 'gold');
    }
    /* Upper zenith pointer reaching y = 1.45 */
    F.rod(0, 1.20, 0, 0, 1.44, 0, 0.009, gilt, 'gold');
    F.ball(0, 1.44, 0, 0.020, gilt, 'gold');
  }
});

/* 5. Common Seven Offering Bowls Altar */
FURN({
  key: 'qiblai_common_seven_offering_bowls', name: 'Carved red-lacquer chosham altar with seven offering bowls', culture: 'qiblai', tier: 'common',
  type: 'altar', setting: 'indoor',
  rooms: ['shrine', 'hall', 'living', 'bedroom', 'cottage'], anchor: 'wall',
  clearance: { front: 0.75, left: 0.15, right: 0.15, back: 0 },
  materials: ['lacquer', 'cloth', 'bronze', 'gold', 'glass', 'food', 'emissive'], w: 1.42, d: 0.54, h: 0.98, variants: 1,
  build: function (F) {
    const maroon = F.col('lacquerMaroon'), crim = F.col('lacquerCrimson'), verm = F.col('lacquerVermilion'), gilt = F.col('gilt'), brass = F.col('brass');
    /* Flush-backed Tibetan chosham stepped lacquer altar cabinet at z = -0.27 */
    F.box(0, 0, -0.01, 1.34, 0.10, 0.50, 0, maroon, 'lacquer');
    F.box(0, 0.10, -0.02, 1.26, 0.58, 0.46, 0, crim, 'lacquer');
    /* Overhanging lotus-cornice altar top */
    F.box(0, 0.68, 0, 1.40, 0.08, 0.53, 0, verm, 'lacquer');
    F.box(0, 0.76, 0, 1.42, 0.025, 0.54, 0, gilt, 'gold');
    /* Carved front lotus-and-syllable panel + saffron silk altar runner */
    F.decal(0, 0.18, 0.213, 1.08, 0.42, 0, 'qb_altar_panel', (g, W, H) => {
      g.fillStyle = F.css(maroon); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(gilt); g.lineWidth = 3; g.strokeRect(5, 5, W - 10, H - 10);
      qbf_drawWheel(g, W * 0.5, H * 0.46, H * 0.28, F.css(gilt), F.css(verm), false);
      qbf_drawSoundGridPanel(g, W * 0.06, H * 0.28, W * 0.28, H * 0.44, 2, 1, F.css(gilt), F.css(gilt), false);
      qbf_drawSoundGridPanel(g, W * 0.66, H * 0.28, W * 0.28, H * 0.44, 2, 1, F.css(gilt), F.css(gilt), false);
    }, 'lacquer');
    F.box(0, 0.785, 0.02, 1.28, 0.018, 0.44, 0, F.col('silkSaffron'), 'cloth');
    F.box(0, 0.54, 0.255, 0.46, 0.25, 0.02, 0, F.col('silkSaffron'), 'cloth');
    /* Exact row of SEVEN turned brass offering bowls (Alph water, milk, honey, barley cakes) */
    for (let i = 0; i < 7; i++) {
      const bx = -0.51 + i * 0.17;
      F.lathe(bx, 0.80, 0.08, [[0.036, 0], [0.064, 0.045], [0.068, 0.065], [0.058, 0.062]], 0, brass, 'bronze', { nu: 16 });
      if (i < 2) F.cyl(bx, 0.84, 0.08, 0.052, 0.02, 0, F.col('springWater'), 'glass');
      else if (i === 4) F.dome(bx, 0.85, 0.08, 0.050, 0.045, 0, F.col('milkCream'), 'food');
      else F.dome(bx, 0.85, 0.08, 0.048, 0.032, 0, F.col('waxHoney'), 'food');
    }
    /* Rear center: stemmed gilt yak-butter chalice lamp (kongbu) with glowing flame reaching y = 0.97 */
    F.lathe(0, 0.80, -0.10, [[0.055, 0], [0.022, 0.06], [0.068, 0.11], [0.062, 0.13]], 0, gilt, 'gold', { nu: 16 });
    F.cone(0, 0.92, -0.10, 0.020, 0.055, 0, F.col('flame'), 'glow');
    F.lamp(0, 0.95, -0.06, 0.8, 6);
  }
});

/* ================================================================ WHITE LILY HOSPITAL & PILGRIMS (3) */

/* 6. Works Poppy Latex Drying Rack */
FURN({
  key: 'qiblai_works_poppy_latex_drying_rack', name: 'White Lily apothecary poppy-latex & herb drying rack', culture: 'qiblai', tier: 'common',
  type: 'rack', job: 'healing', setting: 'indoor',
  rooms: ['workshop', 'store', 'study'], anchor: 'wall',
  clearance: { front: 0.7, left: 0.1, right: 0.1, back: 0 },
  materials: ['timber', 'cloth', 'ceramic', 'bronze', 'food'], w: 1.34, d: 0.50, h: 1.68, variants: 1,
  build: function (F) {
    const cedar = F.col('timberCedar'), walnut = F.col('timberWalnut'), linen = F.col('linen'), porc = F.col('porcelain');
    /* Mortised cedar ladder-frame flush at z = -0.25 */
    for (const sx of [-0.61, 0.61]) {
      F.box(sx, 0, -0.22, 0.055, 1.66, 0.055, 0, walnut, 'wood');
      F.box(sx, 0, 0.19, 0.05, 1.56, 0.05, 0, walnut, 'wood');
    }
    F.box(0, 0.14, -0.225, 1.24, 1.44, 0.03, 0, cedar, 'wood');
    /* Bottom shelf: glazed white-lily porcelain apothecary jars + crescent bronze lancing scrapers */
    F.box(0, 0.20, -0.01, 1.24, 0.035, 0.42, 0, cedar, 'wood');
    for (let j = 0; j < 4; j++) {
      const jx = -0.42 + j * 0.28;
      F.lathe(jx, 0.235, 0.0, [[0.055, 0], [0.075, 0.09], [0.068, 0.19], [0.045, 0.23], [0.052, 0.25]], 0, porc, 'ceramic', { nu: 16 });
      F.decal(jx, 0.30, 0.078, 0.08, 0.09, 0, 'qb_apoth_jar_' + (j % 2), (g, W, H) => {
        g.fillStyle = F.css(porc); g.fillRect(0, 0, W, H);
        qbf_drawAksara(g, W * 0.5, H * 0.52, W * 0.65, j + 2, F.css(F.col('lacquerMaroon')));
      }, 'ceramic');
    }
    F.tube([[0.48, 0.25, 0.12], [0.54, 0.25, 0.16], [0.50, 0.25, 0.20]], 0.010, F.col('brass'), 'bronze', { seg: 6 });
    /* Three breathable taut-linen drying screens bearing scored analgesic latex cakes */
    for (let t = 0; t < 3; t++) {
      const sy = 0.62 + t * 0.34;
      for (const sz of [-0.19, 0.18]) F.box(0, sy, sz, 1.22, 0.032, 0.035, 0, cedar, 'wood');
      F.box(0, sy + 0.01, -0.005, 1.16, 0.018, 0.34, 0, linen, 'cloth');
      for (let c = 0; c < 5; c++) {
        const cx = -0.44 + c * 0.22;
        F.ell(cx, sy + 0.045, -0.06, 0.065, 0.025, 0.055, 0, F.col('poppyCake'), 'food');
        F.ell(cx, sy + 0.045, 0.07, 0.060, 0.024, 0.052, 0.3, t === 2 ? F.col('poppyPod') : F.col('poppyCake'), 'food');
      }
    }
    /* Top rail with inverted drying poppy-and-lily capsule bundles */
    F.rod(-0.62, 1.62, 0.0, 0.62, 1.62, 0.0, 0.020, walnut, 'wood');
    for (let b = -2; b <= 2; b++) {
      const bx = b * 0.22;
      F.rod(bx, 1.46, 0.0, bx, 1.62, 0.0, 0.008, F.col('poppyPod'), 'wood');
      F.lathe(bx, 1.40, 0.0, [[0.015, 0], [0.042, 0.04], [0.035, 0.08]], 0, F.col('poppyPod'), 'food', { nu: 12 });
    }
  }
});

/* 7. Court Hospital Chirurgy Bed */
FURN({
  key: 'qiblai_court_hospital_chirurgy_bed', name: 'Order of the White Lily chirurgy & infusion ward bed', culture: 'qiblai', tier: 'court',
  type: 'bed', job: 'healing', setting: 'indoor',
  rooms: ['dormitory', 'bedroom', 'workshop'], anchor: 'floor',
  clearance: { front: 0.75, left: 0.45, right: 0.45, back: 0.2 },
  materials: ['timber', 'lacquer', 'cloth', 'bronze', 'ceramic', 'glass'], w: 2.02, d: 0.96, h: 1.38, variants: 1,
  build: function (F) {
    const white = F.col('limeWhite'), maroon = F.col('lacquerMaroon'), cedar = F.col('timberCedar'), brass = F.col('brass');
    /* Hygienic lime-lacquered hardwood hospital bedstead */
    for (const sx of [-0.94, 0.94]) for (const sz of [-0.42, 0.42]) {
      F.lathe(sx, 0, sz, [[0.036, 0], [0.032, 0.52], [0.040, 0.56]], 0, cedar, 'wood', { nu: 12 });
    }
    F.box(0, 0.44, 0, 1.92, 0.09, 0.88, 0, white, 'lacquer');
    /* Headboard (-x) with White Lily & Xanadui medical ward emblem + low footboard (+x) */
    F.box(-0.94, 0.44, 0, 0.05, 0.56, 0.88, 0, maroon, 'lacquer');
    F.box(0.94, 0.44, 0, 0.05, 0.30, 0.88, 0, maroon, 'lacquer');
    F.decal(-0.912, 0.56, 0, 0.62, 0.36, Math.PI * 0.5, 'qb_chirurgy_lily', (g, W, H) => {
      g.fillStyle = F.css(maroon); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(F.col('gilt')); g.lineWidth = 2.5; g.strokeRect(4, 4, W - 8, H - 8);
      if (typeof SYMBOLS !== 'undefined' && SYMBOLS.lotus) SYMBOLS.lotus(g, W * 0.5, H * 0.56, H * 0.34, F.css(white), F.css(F.col('gilt')));
      else qbf_drawWheel(g, W * 0.5, H * 0.5, H * 0.32, F.css(white), F.css(F.col('gilt')), false);
    }, 'lacquer');
    /* Bleached linen mattress, crisp folded sheet, saffron healing blanket & elevated head bolster */
    F.pillow(0, 0.56, 0, 1.82, 0.14, 0.82, 0, white, 'cloth', { side: 0.45, puff: 0.45 });
    F.pillow(0.24, 0.63, 0, 1.28, 0.06, 0.84, 0, F.col('silkSaffron'), 'cloth', { side: 0.3, puff: 0.4 });
    F.pillow(-0.66, 0.68, 0, 0.42, 0.12, 0.72, Math.PI * 0.5, F.col('linen'), 'cloth', { rx: 0.35, puff: 0.7 });
    F.bolster(-0.46, 0.65, 0, 0.74, 0.075, Math.PI * 0.5, white, 'cloth');
    /* Swing-out brass chirurgy instrument tray + porcelain antiseptic bowl */
    F.rod(-0.18, 0.48, 0.44, -0.18, 0.78, 0.44, 0.014, brass, 'bronze');
    F.box(-0.04, 0.77, 0.34, 0.36, 0.025, 0.24, 0, brass, 'bronze');
    F.lathe(-0.08, 0.795, 0.34, [[0.04, 0], [0.065, 0.045], [0.06, 0.05]], 0, F.col('porcelain'), 'ceramic', { nu: 14 });
    /* Tall bronze herbal-tisane infusion pole at head corner (reaches y = 1.37) + blown-glass drip flask */
    F.rod(-0.92, 0.56, -0.40, -0.92, 1.36, -0.40, 0.014, brass, 'bronze');
    F.tube([[-0.92, 1.34, -0.40], [-0.84, 1.37, -0.32], [-0.78, 1.31, -0.28]], 0.009, brass, 'bronze', { seg: 6 });
    F.lathe(-0.78, 1.12, -0.28, [[0.02, 0], [0.058, 0.07], [0.055, 0.16], [0.025, 0.19]], 0, F.col('springWater'), 'glass', { nu: 14 });
  }
});

/* 8. Common Pilgrim Bunk Tier */
FURN({
  key: 'qiblai_common_pilgrim_bunk_tier', name: 'Two-tier mortised cedar pilgrim hostel bunk', culture: 'qiblai', tier: 'common',
  type: 'bed', role: 'bunk', setting: 'indoor',
  rooms: ['dormitory', 'barracks', 'bedroom', 'cottage'], anchor: 'wall',
  clearance: { front: 0.75, left: 0.25, right: 0.25, back: 0 },
  materials: ['timber', 'lacquer', 'cloth', 'rope'], w: 1.98, d: 0.94, h: 1.76, variants: 2,
  build: function (F) {
    const cedar = F.col('timberCedar'), walnut = F.col('timberWalnut'), maroon = F.col('lacquerMaroon');
    const quilt = F.variant ? F.col('silkIndigo') : F.col('woolMaroon');
    /* Four heavy cedar posts (rear posts flush at z = -0.47) with maroon-lacquer lotus caps */
    for (const sx of [-0.93, 0.93]) for (const sz of [-0.435, 0.42]) {
      F.box(sx, 0, sz, 0.07, 1.68, 0.07, 0, walnut, 'wood');
      F.frustum(sx, 1.68, sz, 0.048, 0.032, 0.07, 0, maroon, 'lacquer', 4);
    }
    /* Rear wall brace boards at both tiers so back band is solid */
    for (const by of [0.30, 1.14]) {
      F.box(0, by, -0.445, 1.88, 0.28, 0.04, 0, cedar, 'wood');
      /* Berth rails, yak-rope slats, yak-wool mattress, blanket & bolster */
      for (const sz of [-0.42, 0.41]) F.box(0, by, sz, 1.88, 0.08, 0.045, 0, cedar, 'wood');
      for (const sx of [-0.93, 0.93]) F.box(sx, by, 0, 0.045, 0.08, 0.86, 0, cedar, 'wood');
      for (let r = -3; r <= 3; r++) F.rod(r * 0.24, by + 0.04, -0.41, r * 0.24, by + 0.04, 0.40, 0.009, F.col('ropeYak'), 'rope');
      F.pillow(0, by + 0.11, 0, 1.78, 0.12, 0.78, 0, F.col('woolYak'), 'cloth', { side: 0.45, puff: 0.4 });
      F.pillow(0.20, by + 0.17, 0, 1.32, 0.06, 0.78, 0, quilt, 'cloth', { side: 0.3, puff: 0.45 });
      F.bolster(-0.68, by + 0.20, 0, 0.70, 0.08, Math.PI * 0.5, F.col('linen'), 'cloth');
    }
    /* Upper safety guard-rail + pegged front climbing ladder on right end */
    F.rod(-0.92, 1.42, 0.42, 0.38, 1.42, 0.42, 0.020, maroon, 'lacquer');
    for (const lx of [0.46, 0.82]) F.box(lx, 0, 0.445, 0.045, 1.48, 0.04, 0, walnut, 'wood');
    for (let s = 0; s < 4; s++) F.rod(0.46, 0.28 + s * 0.30, 0.445, 0.82, 0.28 + s * 0.30, 0.445, 0.016, cedar, 'wood');
  }
});

/* ================================================================ DOMESTIC, MONASTIC & ESTATE CRAFT (6) */

/* 9. Common Butter-Milk Churn */
FURN({
  key: 'qiblai_common_butter_milk_churn', name: 'Brass-hooped cedar dongmo butter & milk-of-Paradise churn', culture: 'qiblai', tier: 'common',
  type: 'vessel', role: 'store', job: 'dairy', setting: 'indoor',
  rooms: ['kitchen', 'store', 'cottage', 'living', 'workshop'], anchor: 'floor',
  clearance: { front: 0.55, left: 0.25, right: 0.25, back: 0.25 },
  materials: ['timber', 'bronze', 'lacquer', 'ceramic'], w: 0.54, d: 0.48, h: 1.16, variants: 1,
  build: function (F) {
    const cedar = F.col('timberCedar'), maroon = F.col('lacquerMaroon'), brass = F.col('brass'), porc = F.col('porcelain');
    /* Low cedar drip-plinth holding tall dongmo churn + side butter-tea bowl & crock */
    F.box(0, 0, 0, 0.50, 0.05, 0.42, 0, F.col('timberWalnut'), 'wood');
    /* Tall coopered cedar & maroon-lacquer churn cylinder (-0.08, 0) */
    F.lathe(-0.07, 0.05, 0, [[0.145, 0], [0.142, 0.36], [0.132, 0.74], [0.145, 0.78], [0.04, 0.80]], 0, cedar, 'wood', { nu: 20 });
    /* Four chased brass lotus bands (via F.tube hoops) + maroon crown collar */
    for (const hy of [0.12, 0.34, 0.56, 0.77]) {
      const hoop = [];
      const r = 0.148 - (hy - 0.12) * 0.014;
      for (let i = 0; i <= 18; i++) {
        const a = (i / 18) * F.TAU;
        hoop.push([-0.07 + Math.cos(a) * r, hy, Math.sin(a) * r]);
      }
      F.tube(hoop, 0.012, brass, 'bronze', { seg: 8 });
    }
    F.cyl(-0.07, 0.80, 0, 0.12, 0.04, 0, maroon, 'lacquer');
    /* Turned hardwood plunger rod & T-handle reaching y = 1.15 */
    F.rod(-0.07, 0.84, 0, -0.07, 1.13, 0, 0.016, F.col('timberWalnut'), 'wood');
    F.rod(-0.18, 1.13, 0, 0.04, 1.13, 0, 0.018, maroon, 'lacquer');
    /* Side porcelain butter-crock & brass-rimmed wooden tea bowl */
    F.lathe(0.15, 0.05, -0.04, [[0.065, 0], [0.085, 0.10], [0.068, 0.20], [0.072, 0.23]], 0, porc, 'ceramic', { nu: 14 });
    F.lathe(0.15, 0.05, 0.12, [[0.035, 0], [0.062, 0.05], [0.065, 0.06]], 0, maroon, 'lacquer', { nu: 14 });
  }
});

/* 10. Common Apiary Skep Bench */
FURN({
  key: 'qiblai_common_apiary_skep_bench', name: 'Coiled straw honey-dew skep bench & glazed honey jars', culture: 'qiblai', tier: 'common',
  type: 'workstation', job: 'farming', setting: 'both',
  rooms: ['store', 'workshop', 'kitchen'], anchor: 'floor',
  clearance: { front: 0.75, left: 0.25, right: 0.25, back: 0.25 },
  materials: ['timber', 'wicker', 'ceramic', 'food', 'cloth'], w: 1.54, d: 0.64, h: 1.06, variants: 1,
  build: function (F) {
    const cedar = F.col('timberCedar'), walnut = F.col('timberWalnut'), straw = F.col('wickerStraw'), turq = F.col('turquoise'), honey = F.col('waxHoney');
    /* Heavy splayed trestle bench + lower honey-jar shelf */
    for (const sx of [-0.66, 0.66]) {
      F.beam(sx, 0, -0.26, sx, 0.48, -0.18, 0.06, 0.06, walnut, 'wood');
      F.beam(sx, 0, 0.26, sx, 0.48, 0.18, 0.06, 0.06, walnut, 'wood');
      F.box(sx, 0.18, 0, 0.05, 0.04, 0.46, 0, cedar, 'wood');
    }
    F.box(0, 0.18, 0, 1.34, 0.035, 0.38, 0, cedar, 'wood');
    F.box(0, 0.48, 0, 1.50, 0.06, 0.58, 0, cedar, 'wood');
    /* Two coiled straw honey-dew bee skeps (single sculpted F.lathe domes reaching y = 1.05) + flight-hole lips */
    for (const hx of [-0.44, 0.06]) {
      F.lathe(hx, 0.54, -0.02, [
        [0.24, 0], [0.25, 0.12], [0.23, 0.26], [0.18, 0.38], [0.10, 0.46], [0.035, 0.51]
      ], 0, straw, 'wicker', { nu: 22 });
      F.box(hx, 0.54, 0.23, 0.12, 0.025, 0.08, 0, walnut, 'wood');
      F.box(hx, 0.565, 0.21, 0.07, 0.035, 0.03, 0, F.col('lacquerBlack'), 'wood');
    }
    /* Right end of bench & lower shelf: golden honeycomb frame + turquoise-glazed Honey-of-Paradise jars */
    F.box(0.52, 0.54, 0.0, 0.30, 0.22, 0.05, 0.15, cedar, 'wood');
    F.box(0.52, 0.56, 0.0, 0.24, 0.17, 0.06, 0.15, honey, 'food');
    for (let j = 0; j < 3; j++) {
      const jx = -0.36 + j * 0.36;
      F.lathe(jx, 0.215, 0, [[0.06, 0], [0.09, 0.09], [0.075, 0.18], [0.055, 0.21]], 0, turq, 'ceramic', { nu: 14 });
      F.dome(jx, 0.42, 0, 0.062, 0.035, 0, F.col('linen'), 'cloth');
    }
  }
});

/* 11. Common Ghat Ablution Urna */
FURN({
  key: 'qiblai_common_ghat_ablution_urna', name: 'Gadrooned copper & lotus-stone Alph ghat ablution urn', culture: 'qiblai', tier: 'common',
  type: 'vessel', role: 'washbasin', setting: 'both',
  rooms: ['bath', 'shrine', 'antechamber', 'kitchen', 'hall'], anchor: 'floor',
  clearance: { front: 0.65, left: 0.35, right: 0.35, back: 0.35 },
  materials: ['stone', 'bronze', 'gold', 'glass'], w: 0.78, d: 0.78, h: 1.14, variants: 1,
  build: function (F) {
    const stone = F.col('stoneGhat'), marble = F.col('marbleLotus'), copper = F.col('copper'), gilt = F.col('gilt');
    /* Stepped octagonal ghat stone base & carved lotus catch-basin */
    F.frustum(0, 0, 0, 0.38, 0.34, 0.14, 0, stone, 'stone', 8);
    F.lathe(0, 0.14, 0, [[0.24, 0], [0.18, 0.16], [0.34, 0.28], [0.36, 0.36], [0.31, 0.36]], 0, marble, 'stone',
      { nu: 24, lobes: { n: 12, amp: 0.04 } });
    /* Gadrooned copper-and-gilt Alph-water urn rising from center of basin (y = 0.46..1.08) */
    F.lathe(0, 0.46, 0, [
      [0.14, 0], [0.27, 0.16], [0.29, 0.34], [0.21, 0.48], [0.25, 0.56], [0.22, 0.58]
    ], 0, copper, 'bronze', { nu: 28, flute: { n: 16, amp: 0.045, sharp: 2 } });
    /* Gilt shoulder collar, shimmering sacred river water & curved dragon-spout */
    const collar = [];
    for (let i = 0; i <= 20; i++) {
      const a = (i / 20) * F.TAU;
      collar.push([Math.cos(a) * 0.23, 0.96, Math.sin(a) * 0.23]);
    }
    F.tube(collar, 0.015, gilt, 'gold', { seg: 8 });
    F.cyl(0, 1.01, 0, 0.20, 0.025, 0, F.col('springWater'), 'glass');
    F.tube([[0, 0.78, 0.27], [0, 0.82, 0.35], [0, 0.74, 0.37]], 0.020, gilt, 'gold', { seg: 8 });
    /* Long-handled gilt ablution dipper resting across urn rim (reaches y = 1.13) */
    F.rod(-0.22, 1.05, -0.08, 0.24, 1.13, 0.10, 0.010, gilt, 'gold');
    F.lathe(-0.18, 1.01, -0.06, [[0.03, 0], [0.048, 0.045]], 0, gilt, 'gold', { nu: 12 });
  }
});

/* 12. Court Spoke Banner */
FURN({
  key: 'qiblai_court_spoke_banner', name: 'Prismarchy silk spoke-monastery thangka banner', culture: 'qiblai', tier: 'court',
  type: 'banner', role: 'banner', setting: 'indoor',
  rooms: ['hall', 'shrine', 'audience', 'antechamber', 'bedroom'], anchor: 'wall', hung: 'top',
  clearance: { front: 0, left: 0, right: 0, back: 0 },
  materials: ['lacquer', 'gold', 'cloth', 'rope'], w: 0.98, d: 0.08, h: 1.34, variants: 4,
  build: function (F) {
    const maroon = F.col('lacquerMaroon'), gilt = F.col('gilt');
    const spokeCols = [F.col('silkCrimson'), F.col('silkSaffron'), F.col('silkIndigo'), F.col('silkIvory')];
    const spoke = spokeCols[F.variant % 4];
    /* Maroon-lacquer wall cleats flush at z = -0.04 + gilt lotus-bud crossbar (h = 1.34 -> hem >= 1.11 m) */
    for (const sx of [-0.36, 0.36]) F.box(sx, 1.25, -0.015, 0.05, 0.06, 0.05, 0, maroon, 'lacquer');
    F.rod(-0.46, 1.28, -0.005, 0.46, 1.28, -0.005, 0.020, maroon, 'lacquer');
    for (const sx of [-0.47, 0.47]) F.ball(sx, 1.28, -0.005, 0.028, gilt, 'gold');
    /* Brocade silk banner panel + proud 8-spoked Wheel & Xanadui Dikri calligraphy decal */
    F.box(0, 0.20, -0.015, 0.80, 1.06, 0.022, 0, maroon, 'cloth');
    F.decal(0, 0.24, -0.002, 0.72, 0.98, 0, 'qb_spoke_banner_' + F.variant, (g, W, H) => {
      g.fillStyle = F.css(maroon); g.fillRect(0, 0, W, H);
      g.fillStyle = F.css(spoke); g.fillRect(W * 0.09, H * 0.07, W * 0.82, H * 0.86);
      g.strokeStyle = F.css(gilt); g.lineWidth = 3; g.strokeRect(W * 0.09, H * 0.07, W * 0.82, H * 0.86);
      const ink = (F.variant % 4 === 3) ? F.css(maroon) : F.css(F.col('limeWhite'));
      qbf_drawWheel(g, W * 0.5, H * 0.34, W * 0.26, F.css(gilt), ink, false);
      qbf_drawSoundGridPanel(g, W * 0.16, H * 0.58, W * 0.68, H * 0.30, 4, 3, ink, F.css(gilt), true);
    }, 'cloth');
    /* Three silk valance tails & gilt bell-tassels along y = 0..0.20 */
    for (const tx of [-0.24, 0, 0.24]) {
      F.box(tx, 0.05, -0.014, 0.16, 0.16, 0.02, 0, tx === 0 ? F.col('silkSaffron') : spoke, 'cloth');
      F.rod(tx, 0.01, -0.012, tx, 0.06, -0.012, 0.007, F.col('ropeYak'), 'rope');
      F.ball(tx, 0.02, -0.012, 0.015, gilt, 'gold');
    }
  }
});

/* 13. Common Monastic Low Desk */
FURN({
  key: 'qiblai_common_monastic_low_desk', name: 'Carved red-and-gilt choktse monastic pecha desk', culture: 'qiblai', tier: 'common',
  type: 'desk', job: 'scribing', setting: 'indoor',
  rooms: ['study', 'school', 'library', 'shrine', 'hall'], anchor: 'floor',
  clearance: { front: 0.7, left: 0.2, right: 0.2, back: 0.2 },
  materials: ['lacquer', 'timber', 'gold', 'cloth', 'bronze'], w: 0.96, d: 0.52, h: 0.48, variants: 2,
  build: function (F) {
    const crim = F.variant ? F.col('lacquerMaroon') : F.col('lacquerCrimson');
    const verm = F.col('lacquerVermilion'), walnut = F.col('timberWalnut'), gilt = F.col('gilt');
    /* Choktse cabriole-bracket legs, perimeter base stretcher & pierced gilt-lotus front apron */
    for (const sx of [-0.43, 0.43]) for (const sz of [-0.21, 0.21]) {
      F.box(sx, 0, sz, 0.055, 0.39, 0.055, 0, crim, 'lacquer');
    }
    for (const sx of [-0.43, 0.43]) F.box(sx, 0.04, 0, 0.04, 0.035, 0.44, 0, verm, 'lacquer');
    F.box(0, 0.04, -0.21, 0.88, 0.035, 0.04, 0, verm, 'lacquer');
    F.box(0, 0.22, 0.20, 0.84, 0.16, 0.03, 0, crim, 'lacquer');
    F.decal(0, 0.23, 0.218, 0.76, 0.14, 0, 'qb_choktse_apron_' + F.variant, (g, W, H) => {
      g.fillStyle = F.css(crim); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(gilt); g.lineWidth = 2; g.strokeRect(3, 3, W - 6, H - 6);
      qbf_drawWheel(g, W * 0.5, H * 0.5, H * 0.36, F.css(gilt), F.css(F.col('silkSaffron')), false);
      qbf_drawSoundGridPanel(g, W * 0.06, H * 0.18, W * 0.30, H * 0.64, 3, 1, F.css(gilt), F.css(gilt), false);
      qbf_drawSoundGridPanel(g, W * 0.64, H * 0.18, W * 0.30, H * 0.64, 3, 1, F.css(gilt), F.css(gilt), false);
    }, 'lacquer');
    /* Overhanging walnut-and-gilt desk top + elongated pecha Song folio & brass inkpot (reaches y = 0.475) */
    F.box(0, 0.39, 0, 0.94, 0.04, 0.50, 0, walnut, 'wood');
    F.box(0, 0.425, 0, 0.96, 0.015, 0.52, 0, gilt, 'gold');
    /* Pecha long loose-leaf scripture stack wrapped in saffron silk + brass inkpot */
    F.box(-0.08, 0.44, 0.01, 0.58, 0.035, 0.16, 0.03, F.col('linen'), 'cloth');
    F.box(-0.08, 0.442, 0.01, 0.14, 0.038, 0.17, 0.03, F.col('silkSaffron'), 'cloth');
    F.lathe(0.33, 0.44, -0.06, [[0.032, 0], [0.038, 0.025], [0.022, 0.04]], 0, F.col('brass'), 'bronze', { nu: 12 });
  }
});

/* 14. Common Tithe Tally Coffer */
FURN({
  key: 'qiblai_common_tithe_tally_coffer', name: 'Iron-and-gilt strapped maroon lacquer tithe tally coffer', culture: 'qiblai', tier: 'common',
  type: 'storage', role: 'coffer', job: 'customs', setting: 'indoor',
  rooms: ['bedroom', 'store', 'study', 'cottage', 'shop'], anchor: 'wall',
  clearance: { front: 0.75, left: 0.1, right: 0.1, back: 0 },
  materials: ['lacquer', 'metal', 'gold', 'jade', 'timber'], w: 1.24, d: 0.56, h: 0.78, variants: 2,
  build: function (F) {
    const maroon = F.col('lacquerMaroon'), crim = F.col('lacquerCrimson'), iron = F.col('ironStrap'), gilt = F.col('gilt'), turq = F.col('turquoise');
    /* Carved cedar bracket feet + battered maroon-lacquer coffer body flush at z = -0.28 */
    for (const sx of [-0.54, 0.54]) for (const sz of [-0.21, 0.21]) {
      F.box(sx, 0, sz, 0.10, 0.10, 0.10, 0, F.col('timberWalnut'), 'wood');
    }
    F.box(0, 0.10, -0.01, 1.18, 0.54, 0.52, 0, maroon, 'lacquer');
    F.box(0, 0.64, -0.005, 1.22, 0.12, 0.55, 0, crim, 'lacquer');
    /* Black-iron vertical straps + circular gilt cloud lock-escutcheon + turquoise cabochons */
    for (const sx of [-0.56, -0.22, 0.22, 0.56]) {
      F.box(sx, 0.10, 0.245, 0.035, 0.66, 0.03, 0, iron, 'metal');
    }
    F.ell(0, 0.57, 0.255, 0.085, 0.085, 0.018, 0, gilt, 'gold');
    F.box(0, 0.50, 0.26, 0.11, 0.14, 0.02, 0, gilt, 'gold');
    for (const sx of [-0.39, 0.39]) F.ball(sx, 0.69, 0.27, 0.022, turq, 'jade');
    /* Twin crimson cartouches painted with Xanadui Sound-Grid tithe tallies */
    for (const cx of [-0.39, 0.39]) {
      F.decal(cx, 0.19, 0.253, 0.28, 0.36, 0, 'qb_coffer_tally_' + F.variant, (g, W, H) => {
        g.fillStyle = F.css(crim); g.fillRect(0, 0, W, H);
        g.strokeStyle = F.css(gilt); g.lineWidth = 2.5; g.strokeRect(4, 4, W - 8, H - 8);
        qbf_drawSoundGridPanel(g, W * 0.10, H * 0.10, W * 0.80, H * 0.80, 3, 4, F.css(gilt), F.css(F.col('limeWhite')), true);
      }, 'lacquer');
    }
    /* Side iron carrying rings */
    for (const sx of [-0.60, 0.60]) {
      F.tube([[sx, 0.44, -0.05], [sx + (sx < 0 ? -0.02 : 0.02), 0.38, 0], [sx, 0.44, 0.05]], 0.011, iron, 'metal', { seg: 6 });
    }
  }
});

/* ================================================================ THE COUNCIL OF THE SPOKES (GUILDS-FITS-PROPS-SCOPE.md 8.1, 2026-12-07) */

/* The eight councillors' chairs, one per Order, set round the council table: the backrest a colour panel on its spoke */
FURN({
  key: 'qiblai_court_council_spoke_chair', name: 'Prismarchy council chair, its back the Order\'s spoke of the wheel', culture: 'qiblai', tier: 'court',
  type: 'chair', role: 'chair', setting: 'indoor',
  rooms: ['committee', 'hall', 'audience', 'qb_dukhang'], anchor: 'floor', clearance: { front: 0.6, back: 0.2 },
  materials: ['lacquer', 'gold', 'cloth'], w: 0.72, d: 0.7, h: 1.42, variants: 8,
  variantNames: ['crimson', 'saffron', 'gold', 'green', 'turquoise', 'blue', 'violet', 'white'],
  build: function (F) {
    /* a square Tibetan council chair in maroon lacquer: turned front legs, back posts rising into a crimson crest rail with gilt
       finials and a small gilt wheel; a seat box with its carved apron, a silk cushion of the Order's colour, scrolled arms
       capped in gilt; the backrest a panel of the Order's colour carrying its spoke of the wheel in gilt and its name in the
       Sound-Grid syllabary */
    const maroon = F.col('lacquerMaroon'), crim = F.col('lacquerCrimson'), gilt = F.col('gilt');
    const keys = ['silkCrimson', 'silkSaffron', 'gilt', 'silkGreen', 'turquoise', 'silkAzure', 'silkViolet', 'silkIvory'];
    const v = F.variant % 8, spoke = F.col(keys[v]);
    for (const sx of [-0.3, 0.3]) {
      F.lathe(sx, 0, 0.28, [[0.035, 0], [0.028, 0.05], [0.024, 0.2], [0.033, 0.28], [0.024, 0.36], [0.028, 0.42], [0.034, 0.44]], 0, maroon, 'lacquer', { nu: 10 });
      F.box(sx, 0, -0.29, 0.05, 1.25, 0.05, 0, maroon, 'lacquer');
      F.lathe(sx, 1.25, -0.29, [[0.03, 0], [0.036, 0.02], [0.012, 0.09], [0.0, 0.12]], 0, gilt, 'gold', { nu: 10 });
      F.box(sx, 0.1, 0, 0.04, 0.04, 0.54, 0, maroon, 'lacquer');
    }
    F.box(0, 0.1, 0.28, 0.56, 0.04, 0.04, 0, maroon, 'lacquer');
    F.box(0, 0.38, 0, 0.64, 0.08, 0.62, 0, maroon, 'lacquer');
    F.decal(0, 0.385, 0.313, 0.5, 0.07, 0, 'qb_council_chair_apron', (g, W, H) => {
      g.fillStyle = F.css(maroon); g.fillRect(0, 0, W, H);
      qbf_drawSoundGridPanel(g, W * 0.05, 0, W * 0.9, H, 7, 1, F.css(gilt), F.css(gilt), false);
    }, 'lacquer');
    F.pillow(0, 0.5, 0.02, 0.6, 0.08, 0.56, 0, spoke, 'cloth', { side: 0.4, puff: 0.6 });
    /* the back panel and its spoke */
    F.box(0, 0.5, -0.29, 0.56, 0.72, 0.03, 0, crim, 'lacquer');
    F.decal(0, 0.53, -0.272, 0.5, 0.66, 0, 'qb_council_spoke_back_' + v, (g, W, H) => {
      g.fillStyle = F.css(spoke); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(gilt); g.lineWidth = 3; g.strokeRect(4, 4, W - 8, H - 8);
      /* the Order's eighth of the wheel: a wedge from the hub, the rim's arc across its top */
      const cx = W * 0.5, cy = H * 0.62, R = W * 0.42;
      g.fillStyle = F.css(gilt); g.beginPath(); g.moveTo(cx, cy);
      g.arc(cx, cy, R, -Math.PI / 2 - Math.PI / 8, -Math.PI / 2 + Math.PI / 8); g.closePath(); g.fill();
      g.fillStyle = F.css(spoke); g.beginPath(); g.moveTo(cx, cy - R * 0.2);
      g.arc(cx, cy, R * 0.82, -Math.PI / 2 - Math.PI / 12, -Math.PI / 2 + Math.PI / 12); g.closePath(); g.fill();
      g.fillStyle = F.css(gilt); g.beginPath(); g.arc(cx, cy, W * 0.07, 0, Math.PI * 2); g.fill();
      qbf_drawSoundGridPanel(g, W * 0.12, H * 0.74, W * 0.76, H * 0.2, 3, 1, F.css(v === 7 || v === 1 || v === 2 ? F.col('lacquerMaroon') : F.col('silkIvory')), null, false);
    }, 'cloth');
    F.box(0, 1.22, -0.29, 0.7, 0.07, 0.07, 0, crim, 'lacquer');
    qbf_ringXY(F, 0, 1.345, -0.29, 0.055, 0.009, gilt);
    for (let k = 0; k < 4; k++) {
      const a = k * Math.PI / 4;
      F.rod(-Math.cos(a) * 0.052, 1.345 - Math.sin(a) * 0.052, -0.29, Math.cos(a) * 0.052, 1.345 + Math.sin(a) * 0.052, -0.29, 0.005, gilt, 'gold');
    }
    /* the scrolled arms */
    for (const sx of [-0.3, 0.3]) {
      F.tube([[sx, 0.76, -0.27], [sx * 1.03, 0.78, 0.0], [sx * 1.06, 0.74, 0.22], [sx, 0.62, 0.3], [sx, 0.47, 0.28]], 0.022, maroon, 'lacquer', { seg: 8 });
      F.ball(sx * 1.06, 0.76, 0.23, 0.026, gilt, 'gold');
    }
  }
});
/* a ring in the chair's back plane (XY), gilt */
function qbf_ringXY(F, cx, cy, cz, R, r, col) {
  const pts = [];
  for (let i = 0; i <= 20; i++) { const a = (i / 20) * F.TAU; pts.push([cx + Math.cos(a) * R, cy + Math.sin(a) * R, cz]); }
  F.tube(pts, r, col, 'gold', { seg: 6 });
}
