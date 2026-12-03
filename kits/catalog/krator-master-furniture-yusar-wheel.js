/* ======================================================================
   Yusar / Carcosa & The Wheel Masterwork Catalog Furniture (14 pieces):
     - Culture: 'yusar' (Carcosa jungle enclave & the Wheel rim-spoke-hub
       arcology — cyber-modified Yusar speakers, Faraday-caged Listeners,
       alkali-cell salvagers, cryo-suspension vaults, Si-ho sealed Veil
       containment, and the 4-armed Cyberlich of the Hub).
     - Epigraphic Law: Yusar avoidance-speech swapped-compound forbidden
       Latin warnings ('ISNESLAY STILSTA', 'CROOKSAY LONGLIVE', 'SPEK STAK',
       'SI-HO') rendered via deterministic pure-canvas geometric block
       letterforms & hazard/Faraday emblems (0 Path2D / font dependency).
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('yusar', { name: 'Yusar (Carcosa & Wheel)', pack: null,
  influences: 'Ruined Wheel arcology bulkheads, porcelain-polymer cybernetics, copper Faraday cages, Soviet/industrial cryo-telemetry & Si-ho Veil containment',
  materials: 'brushed arcology titanium, dark bulkhead steel, white porcelain-polymer chassis, woven copper Faraday mesh, brass busbars, matte lead, alkali-green & cyan biogel glass',
  palette: {
    arcTitanium: 0xb6bec4, arcDarkSteel: 0x32383e, arcBulkhead: 0x545c62,
    porcelainChassis: 0xeeece6, porcelainWarm: 0xd8d2c6,
    copperMesh: 0xb86e3c, brassBusbar: 0xc89c42, leadGrey: 0x484a50,
    alkaliGreen: 0x58e88c, biogelCyan: 0x5cf0ff, biogelAmber: 0xffb648,
    hazardYellow: 0xe2b42e, hazardRed: 0xb83228, veilViolet: 0x9c62e8,
    rubberBlack: 0x1c1e22, cryoFrost: 0xd4eef6, surgicalCloth: 0x446872
  } });
/* END PALETTE */

function ywFurn_drawBlockGlyph(ctx, ch, x, y, w, h) {
  ctx.beginPath();
  if (ch === 'S') {
    ctx.moveTo(x + w, y); ctx.lineTo(x, y); ctx.lineTo(x, y + h * 0.5); ctx.lineTo(x + w, y + h * 0.5); ctx.lineTo(x + w, y + h); ctx.lineTo(x, y + h);
  } else if (ch === 'I') {
    ctx.moveTo(x + w * 0.5, y); ctx.lineTo(x + w * 0.5, y + h); ctx.moveTo(x, y); ctx.lineTo(x + w, y); ctx.moveTo(x, y + h); ctx.lineTo(x + w, y + h);
  } else if (ch === 'H') {
    ctx.moveTo(x, y); ctx.lineTo(x, y + h); ctx.moveTo(x + w, y); ctx.lineTo(x + w, y + h); ctx.moveTo(x, y + h * 0.5); ctx.lineTo(x + w, y + h * 0.5);
  } else if (ch === 'O') {
    ctx.rect(x, y, w, h);
  } else if (ch === 'P') {
    ctx.moveTo(x, y + h); ctx.lineTo(x, y); ctx.lineTo(x + w, y); ctx.lineTo(x + w, y + h * 0.5); ctx.lineTo(x, y + h * 0.5);
  } else if (ch === 'E') {
    ctx.moveTo(x + w, y); ctx.lineTo(x, y); ctx.lineTo(x, y + h); ctx.lineTo(x + w, y + h); ctx.moveTo(x, y + h * 0.5); ctx.lineTo(x + w * 0.75, y + h * 0.5);
  } else if (ch === 'K') {
    ctx.moveTo(x, y); ctx.lineTo(x, y + h); ctx.moveTo(x + w, y); ctx.lineTo(x, y + h * 0.5); ctx.lineTo(x + w, y + h);
  } else if (ch === 'T') {
    ctx.moveTo(x, y); ctx.lineTo(x + w, y); ctx.moveTo(x + w * 0.5, y); ctx.lineTo(x + w * 0.5, y + h);
  } else if (ch === 'A') {
    ctx.moveTo(x, y + h); ctx.lineTo(x + w * 0.5, y); ctx.lineTo(x + w, y + h); ctx.moveTo(x + w * 0.2, y + h * 0.62); ctx.lineTo(x + w * 0.8, y + h * 0.62);
  } else if (ch === 'L') {
    ctx.moveTo(x, y); ctx.lineTo(x, y + h); ctx.lineTo(x + w, y + h);
  } else if (ch === 'N') {
    ctx.moveTo(x, y + h); ctx.lineTo(x, y); ctx.lineTo(x + w, y + h); ctx.lineTo(x + w, y);
  } else if (ch === 'C') {
    ctx.moveTo(x + w, y); ctx.lineTo(x, y); ctx.lineTo(x, y + h); ctx.lineTo(x + w, y + h);
  } else if (ch === 'R') {
    ctx.moveTo(x, y + h); ctx.lineTo(x, y); ctx.lineTo(x + w, y); ctx.lineTo(x + w, y + h * 0.48); ctx.lineTo(x, y + h * 0.48); ctx.moveTo(x + w * 0.4, y + h * 0.48); ctx.lineTo(x + w, y + h);
  } else if (ch === 'V') {
    ctx.moveTo(x, y); ctx.lineTo(x + w * 0.5, y + h); ctx.lineTo(x + w, y);
  } else {
    ctx.moveTo(x, y + h * 0.5); ctx.lineTo(x + w, y + h * 0.5);
  }
  ctx.stroke();
}

function ywFurn_paintYusarSign(wordTop, wordBot, bgCss, stripeCss, inkCss, emblemKind) {
  return function (ctx, W, H) {
    ctx.fillStyle = bgCss;
    ctx.fillRect(0, 0, W, H);
    /* Hazard diagonal border bands top & bottom */
    const bandH = Math.max(4, H * 0.11);
    ctx.fillStyle = stripeCss;
    for (let x = -H; x < W + H; x += bandH * 2.2) {
      ctx.beginPath();
      ctx.moveTo(x, 0); ctx.lineTo(x + bandH, 0); ctx.lineTo(x + bandH * 0.4, bandH); ctx.lineTo(x - bandH * 0.6, bandH);
      ctx.closePath(); ctx.fill();
      ctx.beginPath();
      ctx.moveTo(x, H - bandH); ctx.lineTo(x + bandH, H - bandH); ctx.lineTo(x + bandH * 0.4, H); ctx.lineTo(x - bandH * 0.6, H);
      ctx.closePath(); ctx.fill();
    }
    ctx.strokeStyle = inkCss;
    const drawWord = (str, y0, chH) => {
      const n = str.length, padX = W * 0.08, slot = (W - padX * 2) / Math.max(1, n);
      ctx.lineWidth = Math.max(1.8, chH * 0.16);
      for (let i = 0; i < n; i++) {
        if (str[i] === ' ') continue;
        ywFurn_drawBlockGlyph(ctx, str[i], padX + i * slot + slot * 0.12, y0, slot * 0.72, chH);
      }
    };
    drawWord(wordTop, H * 0.18, H * 0.19);
    if (wordBot) drawWord(wordBot, H * 0.63, H * 0.18);
    /* Central Wheel / Radiation / Faraday emblem */
    const cx = W * 0.5, cy = wordBot ? H * 0.50 : H * 0.64, R = Math.min(W, H) * (wordBot ? 0.11 : 0.18);
    ctx.strokeStyle = stripeCss;
    ctx.lineWidth = Math.max(1.6, R * 0.18);
    ctx.beginPath(); ctx.arc(cx, cy, R, 0, Math.PI * 2); ctx.stroke();
    if (emblemKind === 'wheel') {
      for (let k = 0; k < 6; k++) {
        const a = k * Math.PI / 3;
        ctx.beginPath(); ctx.moveTo(cx, cy); ctx.lineTo(cx + Math.cos(a) * R, cy + Math.sin(a) * R); ctx.stroke();
      }
    } else {
      ctx.fillStyle = stripeCss;
      for (let k = 0; k < 3; k++) {
        const a = k * Math.PI * 2 / 3 - Math.PI / 2;
        ctx.beginPath(); ctx.moveTo(cx, cy); ctx.arc(cx, cy, R * 0.85, a - 0.42, a + 0.42); ctx.closePath(); ctx.fill();
      }
    }
  };
}

/* ================================================================ YUSAR / WHEEL CATALOG PIECES (14) */

FURN({
  key: 'yw_cyber_surgical_chair', name: 'Carcosa Articulated Cyber-Surgical Chair', culture: 'yusar', tier: 'court', type: 'workstation', job: 'healing',
  setting: 'indoor', rooms: ['clinic', 'workshop', 'lab', 'sanctuary'], anchor: 'floor', clearance: { front: 0.9, left: 0.5, right: 0.5 },
  materials: ['metal', 'ceramic', 'cloth', 'bronze', 'emissive'],
  w: 1.18, d: 1.56, h: 1.62, variants: 1,
  build: function (F) {
    const ti = F.col('arcTitanium'), dk = F.col('arcDarkSteel'), sc = F.col('surgicalCloth'), cy = F.col('biogelCyan');
    F.box(0, 0, 0, 0.78, 0.10, 1.06, 0, dk, 'metal');
    F.lathe(0, 0.10, -0.06, [[0.22, 0], [0.16, 0.22], [0.18, 0.44]], 0, ti, 'metal', { nu: 14 });
    /* Reclining segmented surgical couch + leg rest + backrest */
    F.pillow(0, 0.58, 0.12, 0.64, 0.11, 0.72, 0, sc, 'cloth', { side: 0.45, puff: 0.3 });
    F.pillow(0, 0.42, 0.58, 0.58, 0.09, 0.36, 0, sc, 'cloth', { rx: 0.45, side: 0.4, puff: 0.28 });
    F.pillow(0, 0.88, -0.36, 0.60, 0.10, 0.58, 0, sc, 'cloth', { rx: -0.95, side: 0.4, puff: 0.3 });
    for (const sx of [-0.38, 0.38]) F.box(sx, 0.62, 0.06, 0.09, 0.06, 0.56, 0, F.col('porcelainChassis'), 'ceramic');
    /* Rear servo gantry + twin articulated cyber-manipulator arms + ring surgical lamp */
    F.box(0, 0.10, -0.58, 0.22, 1.38, 0.14, 0, dk, 'metal');
    for (const sx of [-1, 1]) {
      F.tube([[sx * 0.08, 1.28, -0.54], [sx * 0.48, 1.44, -0.22], [sx * 0.36, 1.18, 0.16]], 0.026, ti, 'metal', { seg: 10 });
      F.cyl(sx * 0.36, 1.12, 0.16, 0.042, 0.08, 0, F.col('brassBusbar'), 'bronze', 10);
    }
    F.tube([[0, 1.46, -0.54], [0, 1.58, -0.14], [0, 1.52, 0.18]], 0.024, ti, 'metal', { seg: 10 });
    F.cyl(0, 1.48, 0.18, 0.18, 0.04, 0, ti, 'metal', 18);
    F.cyl(0, 1.46, 0.18, 0.14, 0.025, 0, cy, 'glow', 16);
    F.lamp(0, 1.42, 0.18, 0.9, 6);
  }
});

FURN({
  key: 'yw_alkali_cell_rebuilder', name: 'Salvaged Arcology Alkali-Cell Rebuilder Bench', culture: 'yusar', tier: 'common', type: 'workstation', job: 'alchemy',
  setting: 'indoor', rooms: ['workshop', 'lab', 'storage'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['metal', 'glass', 'bronze', 'emissive', 'cloth'],
  w: 1.52, d: 0.78, h: 1.58, variants: 1,
  build: function (F) {
    const dk = F.col('arcDarkSteel'), bh = F.col('arcBulkhead'), cu = F.col('copperMesh'), ak = F.col('alkaliGreen');
    for (const sx of [-0.68, 0.68]) for (const sz of [-0.32, 0.32]) {
      F.box(sx, 0, sz, 0.08, 0.78, 0.08, 0, dk, 'metal');
    }
    F.box(0, 0.20, 0, 1.42, 0.05, 0.66, 0, bh, 'metal');
    F.box(0, 0.78, 0, 1.50, 0.07, 0.76, 0, bh, 'metal');
    F.box(0, 0.85, -0.30, 1.48, 0.72, 0.14, 0, dk, 'metal');
    /* 6 cylindrical wet alkali accumulator cells + heavy copper busbars */
    for (let i = 0; i < 6; i++) {
      const x = -0.55 + i * 0.22;
      F.lathe(x, 0.85, 0.08, [[0.072, 0], [0.076, 0.26], [0.062, 0.32]], 0, ak, 'glass', { nu: 14 });
      F.cyl(x, 0.90, 0.08, 0.048, 0.18, 0, ak, 'glow', 10);
      F.cyl(x, 1.17, 0.08, 0.025, 0.05, 0, F.col('brassBusbar'), 'bronze', 10);
    }
    F.tube([[-0.56, 1.22, 0.08], [0, 1.25, 0.06], [0.56, 1.22, 0.08]], 0.016, cu, 'bronze', { seg: 8 });
    for (const sx of [-0.42, 0, 0.42]) F.cyl(sx, 1.34, -0.22, 0.075, 0.03, Math.PI / 2, F.col('porcelainChassis'), 'glass', 14);
    F.decal(0, 0.96, -0.222, 0.64, 0.22, 0, 'yw_alkali_spek_stak',
      ywFurn_paintYusarSign('SPEK STAK', 'ALKALI', F.css(F.col('hazardYellow')), F.css(F.col('rubberBlack')), F.css(F.col('rubberBlack')), 'rad'), 'cloth');
  }
});

FURN({
  key: 'yw_faraday_shrine_rack', name: 'Listener Copper-Mesh Faraday Shrine Rack', culture: 'yusar', tier: 'court', type: 'shrine', job: 'worship',
  setting: 'indoor', rooms: ['shrine', 'sanctuary', 'hall', 'office'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['metal', 'bronze', 'ceramic', 'emissive', 'cloth'],
  w: 1.34, d: 0.56, h: 2.04, variants: 1,
  build: function (F) {
    const dk = F.col('arcDarkSteel'), cu = F.col('copperMesh'), br = F.col('brassBusbar'), cy = F.col('biogelCyan');
    F.box(0, 0, 0, 1.32, 0.16, 0.54, 0, dk, 'metal');
    F.box(0, 0.16, -0.22, 1.28, 1.76, 0.08, 0, dk, 'metal');
    /* Grounded copper-mesh Faraday cage pillars & cross-ribs */
    for (const sx of [-0.61, 0.61]) for (const sz of [-0.21, 0.21]) {
      F.box(sx, 0.16, sz, 0.055, 1.76, 0.055, 0, cu, 'bronze');
    }
    for (let r = 0; r < 5; r++) F.box(0, 0.48 + r * 0.34, 0.22, 1.26, 0.025, 0.025, 0, cu, 'bronze');
    for (let c = -2; c <= 2; c++) F.rod(c * 0.24, 0.48, 0.22, c * 0.24, 1.84, 0.22, 0.008, cu, 'bronze');
    F.box(0, 1.92, 0, 1.34, 0.10, 0.56, 0, br, 'bronze');
    /* Ancient carrier-wave receiver & oscilloscope eye inside */
    F.box(0, 0.50, -0.02, 0.96, 0.44, 0.36, 0, F.col('arcBulkhead'), 'metal');
    F.cyl(0, 1.22, 0.02, 0.18, 0.28, Math.PI / 2, F.col('porcelainChassis'), 'ceramic', 16);
    F.cyl(0, 1.22, 0.17, 0.13, 0.02, Math.PI / 2, cy, 'glow', 16);
    F.decal(0, 0.18, 0.275, 0.86, 0.26, 0, 'yw_faraday_crooksay',
      ywFurn_paintYusarSign('CROOKSAY', 'LONGLIVE', F.css(dk), F.css(br), F.css(F.col('porcelainChassis')), 'wheel'), 'cloth');
    F.lamp(0, 1.22, 0.22, 0.85, 6);
  }
});

FURN({
  key: 'yw_spek_stak_warning_board', name: 'Yusar Avoidance-Speech Spek-Stak Warning Board', culture: 'yusar', tier: 'common', type: 'board',
  setting: 'both', rooms: ['hall', 'guardroom', 'office', 'yard', 'workshop'], anchor: 'floor', clearance: { front: 0.7 },
  materials: ['metal', 'emissive', 'cloth'],
  w: 1.28, d: 0.54, h: 1.76, variants: 1,
  build: function (F) {
    const dk = F.col('arcDarkSteel'), ti = F.col('arcTitanium');
    for (const sx of [-0.52, 0.52]) {
      F.box(sx, 0, 0, 0.18, 0.10, 0.52, 0, dk, 'metal');
      F.box(sx, 0.10, 0, 0.08, 1.54, 0.08, 0, ti, 'metal');
    }
    F.box(0, 0.62, 0, 1.14, 0.92, 0.06, 0, dk, 'metal');
    F.decal(0, 0.66, 0.036, 1.06, 0.84, 0, 'yw_isneslay_board_f',
      ywFurn_paintYusarSign('ISNESLAY', 'STILSTA', F.css(F.col('hazardYellow')), F.css(F.col('hazardRed')), F.css(F.col('rubberBlack')), 'rad'), 'cloth');
    F.decal(0, 0.66, -0.036, 1.06, 0.84, Math.PI, 'yw_isneslay_board_b',
      ywFurn_paintYusarSign('SPEK STAK', 'SI-HO', F.css(F.col('hazardYellow')), F.css(F.col('hazardRed')), F.css(F.col('rubberBlack')), 'rad'), 'cloth');
    F.cyl(0, 1.56, 0, 0.09, 0.06, 0, dk, 'metal', 12);
    F.cyl(0, 1.62, 0, 0.068, 0.14, 0, F.col('biogelAmber'), 'glow', 12);
    F.lamp(0, 1.68, 0, 0.8, 6);
  }
});

FURN({
  key: 'yw_decon_shower_stall', name: 'Wheel Rim-Spoke Decontamination Shower Stall', culture: 'yusar', tier: 'common', type: 'workstation', job: 'healing',
  setting: 'both', rooms: ['bath', 'clinic', 'guardroom', 'antechamber'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['metal', 'glass', 'bronze', 'ceramic'],
  w: 1.16, d: 1.14, h: 2.18, variants: 1,
  build: function (F) {
    const ti = F.col('arcTitanium'), bh = F.col('arcBulkhead'), yl = F.col('hazardYellow');
    F.box(0, 0, 0, 1.14, 0.14, 1.12, 0, F.col('arcDarkSteel'), 'metal');
    for (let g = -3; g <= 3; g++) F.box(g * 0.13, 0.14, 0, 0.06, 0.025, 0.96, 0, ti, 'metal');
    F.box(0, 0.14, -0.52, 1.12, 1.94, 0.06, 0, bh, 'metal');
    for (const sx of [-0.53, 0.53]) {
      F.box(sx, 0.14, -0.04, 0.05, 1.94, 0.94, 0, F.col('cryoFrost'), 'glass');
      F.box(sx, 2.08, -0.04, 0.07, 0.08, 0.98, 0, ti, 'metal');
    }
    /* Overhead ring spray manifold + emergency pull-rod + reagent drum */
    F.tube([[0, 0.24, -0.44], [0, 2.12, -0.44], [0, 2.14, 0]], 0.028, yl, 'metal', { seg: 10 });
    F.cyl(0, 2.04, 0, 0.24, 0.05, 0, F.col('brassBusbar'), 'bronze', 18);
    F.rod(0.36, 1.24, 0.34, 0.36, 2.08, 0.34, 0.012, yl, 'metal');
    F.lathe(-0.34, 0.165, -0.32, [[0.11, 0], [0.12, 0.36], [0.09, 0.42]], 0, F.col('porcelainChassis'), 'ceramic', { nu: 14 });
  }
});

FURN({
  key: 'yw_carcosa_drone_cradle', name: 'Carcosa Survey-Drone Maintenance Cradle', culture: 'yusar', tier: 'common', type: 'workstation', job: 'smithing',
  setting: 'both', rooms: ['workshop', 'lab', 'storage', 'yard'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['metal', 'ceramic', 'bronze', 'emissive'],
  w: 1.36, d: 0.96, h: 1.24, variants: 1,
  build: function (F) {
    const dk = F.col('arcDarkSteel'), ti = F.col('arcTitanium'), pc = F.col('porcelainChassis'), cu = F.col('copperMesh');
    F.box(0, 0, 0, 1.32, 0.10, 0.92, 0, dk, 'metal');
    F.box(0, 0.10, -0.10, 0.86, 0.32, 0.56, 0, F.col('hazardRed'), 'metal');
    for (const sx of [-0.58, 0.58]) {
      F.beam(sx, 0.10, -0.38, sx, 1.08, 0, 0.06, 0.06, ti, 'metal');
      F.beam(sx, 0.10, 0.38, sx, 1.08, 0, 0.06, 0.06, ti, 'metal');
    }
    F.rod(-0.62, 1.08, 0, 0.62, 1.08, 0, 0.025, ti, 'metal');
    /* Suspended porcelain-shell tri-rotor survey drone + cyan optic eye */
    F.ell(0, 0.80, 0, 0.24, 0.18, 0.24, 0, pc, 'ceramic');
    F.cyl(0, 0.78, 0.23, 0.065, 0.04, Math.PI / 2, F.col('biogelCyan'), 'glow', 14);
    for (let i = 0; i < 3; i++) {
      const a = i * F.TAU / 3 + Math.PI / 6;
      const rx = Math.cos(a) * 0.42, rz = Math.sin(a) * 0.34;
      F.rod(0, 0.82, 0, rx, 0.88, rz, 0.020, ti, 'metal');
      F.cyl(rx, 0.88, rz, 0.14, 0.03, 0, cu, 'bronze', 16);
    }
    F.tube([[0.18, 0.68, -0.06], [0.34, 0.48, -0.12], [0.26, 0.42, -0.10]], 0.018, cu, 'bronze', { seg: 8 });
  }
});

FURN({
  key: 'yw_wheel_cryo_sarcophagus', name: 'Wheel Spoke-Vault Cryo-Suspension Sarcophagus', culture: 'yusar', tier: 'court', type: 'bed',
  setting: 'indoor', rooms: ['bedroom', 'clinic', 'sanctuary', 'vault'], anchor: 'floor', clearance: { front: 0.7, left: 0.5, right: 0.5 },
  materials: ['metal', 'glass', 'ceramic', 'bronze', 'emissive'],
  w: 1.14, d: 2.18, h: 1.08, variants: 1,
  build: function (F) {
    const dk = F.col('arcDarkSteel'), ti = F.col('arcTitanium'), fr = F.col('cryoFrost'), cy = F.col('biogelCyan');
    F.box(0, 0, 0, 1.08, 0.18, 2.12, 0, dk, 'metal');
    F.box(0, 0.18, 0.06, 0.96, 0.42, 1.88, 0, ti, 'metal');
    /* Frosted stasis canopy + porcelain cranial cradle + head telemetry hood */
    F.box(0, 0.60, 0.10, 0.82, 0.24, 1.56, 0, fr, 'glass');
    F.box(0, 0.52, 0.10, 0.64, 0.10, 1.38, 0, cy, 'glow');
    F.box(0, 0.18, -0.92, 1.02, 0.88, 0.24, 0, F.col('porcelainChassis'), 'ceramic');
    F.box(0, 0.74, -0.79, 0.54, 0.20, 0.03, 0, cy, 'glow');
    for (const sx of [-0.48, 0.48]) {
      F.tube([[sx, 0.36, -0.82], [sx * 1.08, 0.42, -0.30], [sx, 0.34, 0.42]], 0.028, F.col('copperMesh'), 'bronze', { seg: 10 });
    }
    F.lamp(0, 0.72, 0.06, 0.85, 6);
  }
});

FURN({
  key: 'yw_porcelain_chassis_rack', name: 'Porcelain Cyber-Limb and Chassis Armature Rack', culture: 'yusar', tier: 'court', type: 'rack',
  setting: 'indoor', rooms: ['clinic', 'workshop', 'storage', 'sanctuary'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['metal', 'ceramic', 'bronze'],
  w: 1.48, d: 0.54, h: 1.98, variants: 1,
  build: function (F) {
    const dk = F.col('arcDarkSteel'), ti = F.col('arcTitanium'), pc = F.col('porcelainChassis'), br = F.col('brassBusbar');
    F.box(0, 0, 0, 1.46, 0.36, 0.52, 0, dk, 'metal');
    for (const sx of [-0.68, 0.68]) F.box(sx, 0.36, -0.16, 0.07, 1.58, 0.12, 0, ti, 'metal');
    F.box(0, 1.86, -0.04, 1.46, 0.10, 0.36, 0, ti, 'metal');
    /* Two suspended white porcelain-polymer prosthetic torso & 4-arm / twin-arm chassis shells */
    for (const sx of [-0.36, 0.36]) {
      F.rod(sx, 1.56, 0.02, sx, 1.86, 0.02, 0.018, br, 'bronze');
      F.lathe(sx, 1.02, 0.02, [[0.10, 0], [0.15, 0.24], [0.17, 0.42], [0.08, 0.54]], 0, pc, 'ceramic', { nu: 14 });
      for (const ax of [-0.21, 0.21]) {
        F.cyl(sx + ax, 1.38, 0.02, 0.042, 0.05, Math.PI / 2, br, 'bronze', 10);
        F.rod(sx + ax, 1.38, 0.02, sx + ax * 1.15, 0.84, 0.06, 0.032, pc, 'ceramic');
      }
    }
  }
});

FURN({
  key: 'yw_neural_busbar_console', name: 'Wheel Hub Neural-Busbar Communion Console', culture: 'yusar', tier: 'court', type: 'desk',
  setting: 'indoor', rooms: ['office', 'sanctuary', 'lab', 'hall'], anchor: 'floor', clearance: { front: 0.9 },
  materials: ['metal', 'bronze', 'ceramic', 'emissive', 'cloth'],
  w: 1.62, d: 0.92, h: 1.44, variants: 1,
  build: function (F) {
    const dk = F.col('arcDarkSteel'), ti = F.col('arcTitanium'), br = F.col('brassBusbar'), cy = F.col('biogelCyan');
    F.box(0, 0, 0, 1.56, 0.76, 0.84, 0, dk, 'metal');
    F.box(0, 0.76, 0.04, 1.62, 0.08, 0.90, 0, ti, 'metal');
    F.box(0, 0.84, -0.20, 1.38, 0.42, 0.36, 0, F.col('porcelainChassis'), 'ceramic');
    for (const sx of [-0.38, 0, 0.38]) F.box(sx, 0.94, -0.01, 0.32, 0.22, 0.025, 0, cy, 'glow');
    /* 4 heavy laminated copper-brass neural busbar arches rising from the console crown */
    for (let b = 0; b < 4; b++) {
      const x = -0.48 + b * 0.32;
      F.tube([[x, 1.26, -0.18], [x, 1.42, -0.26], [x, 1.36, -0.40]], 0.024, br, 'bronze', { seg: 8 });
    }
    F.decal(0, 0.24, 0.425, 0.74, 0.34, 0, 'yw_busbar_longlive',
      ywFurn_paintYusarSign('LONGLIVE', 'WHEEL', F.css(dk), F.css(br), F.css(F.col('porcelainChassis')), 'wheel'), 'cloth');
    F.lamp(0, 1.06, 0.14, 0.8, 5);
  }
});

FURN({
  key: 'yw_phylactery_plinth', name: 'Cyberlich Core-Memory Phylactery Plinth', culture: 'yusar', tier: 'court', type: 'altar', job: 'worship',
  setting: 'indoor', rooms: ['sanctuary', 'shrine', 'hall', 'vault'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['metal', 'glass', 'bronze', 'gold', 'emissive'],
  w: 0.96, d: 0.96, h: 1.84, variants: 1,
  build: function (F) {
    const ld = F.col('leadGrey'), ti = F.col('arcTitanium'), br = F.col('brassBusbar'), cy = F.col('biogelCyan');
    F.frustum(0, 0, 0, 0.46, 0.38, 0.28, 0, ld, 'metal', 8);
    F.frustum(0, 0.28, 0, 0.32, 0.28, 0.68, 0, ti, 'metal', 8);
    F.cyl(0, 0.96, 0, 0.34, 0.08, 0, br, 'bronze', 16);
    /* Pressurized armored glass bell-jar + glowing cyan/gold ferrite memory-core phylactery + 4 heat-pipes */
    F.lathe(0, 1.04, 0, [[0.24, 0], [0.24, 0.56], [0.16, 0.70], [0.04, 0.74]], 0, F.col('cryoFrost'), 'glass', { nu: 18 });
    F.cyl(0, 1.24, 0, 0.11, 0.32, 0, cy, 'glow', 12);
    for (const sy of [1.28, 1.46]) F.cyl(0, sy, 0, 0.135, 0.03, 0, F.col('hazardYellow'), 'gold', 14);
    for (let i = 0; i < 4; i++) {
      const a = i * F.TAU / 4 + Math.PI / 4;
      F.tube([
        [Math.cos(a) * 0.28, 1.04, Math.sin(a) * 0.28],
        [Math.cos(a) * 0.34, 1.42, Math.sin(a) * 0.34],
        [Math.cos(a) * 0.18, 1.76, Math.sin(a) * 0.18]
      ], 0.020, F.col('copperMesh'), 'bronze', { seg: 8 });
    }
    F.cyl(0, 1.76, 0, 0.19, 0.08, 0, br, 'bronze', 14);
    F.lamp(0, 1.40, 0, 1.0, 8);
  }
});

FURN({
  key: 'yw_siho_sealed_veil_cage', name: 'Si-ho Sealed Veil-Taint Containment Cage', culture: 'yusar', tier: 'common', type: 'storage',
  setting: 'both', rooms: ['storage', 'vault', 'lab', 'guardroom', 'yard'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['metal', 'bronze', 'emissive', 'cloth'],
  w: 1.24, d: 1.16, h: 1.68, variants: 1,
  build: function (F) {
    const ld = F.col('leadGrey'), dk = F.col('arcDarkSteel'), cu = F.col('copperMesh'), vv = F.col('veilViolet');
    F.box(0, 0, 0, 1.22, 0.18, 1.14, 0, ld, 'metal');
    F.box(0, 1.54, 0, 1.22, 0.14, 1.14, 0, ld, 'metal');
    for (const sx of [-0.55, 0.55]) for (const sz of [-0.51, 0.51]) {
      F.box(sx, 0.18, sz, 0.08, 1.36, 0.08, 0, dk, 'metal');
    }
    for (let b = -2; b <= 2; b++) {
      F.rod(b * 0.21, 0.18, 0.51, b * 0.21, 1.54, 0.51, 0.015, dk, 'metal');
      F.rod(b * 0.21, 0.18, -0.51, b * 0.21, 1.54, -0.51, 0.015, dk, 'metal');
    }
    F.box(0, 0.84, 0, 1.24, 0.06, 1.16, 0, cu, 'bronze');
    /* Sealed Veil-taint canister inside */
    F.lathe(0, 0.18, 0, [[0.20, 0], [0.22, 0.68], [0.14, 0.84]], 0, ld, 'metal', { nu: 14 });
    F.cyl(0, 0.56, 0, 0.23, 0.12, 0, vv, 'glow', 14);
    F.decal(0, 0.88, 0.585, 0.54, 0.34, 0, 'yw_siho_seal_plaque',
      ywFurn_paintYusarSign('SI-HO', 'ISNESLAY', F.css(F.col('hazardRed')), F.css(F.col('hazardYellow')), F.css(F.col('porcelainChassis')), 'rad'), 'cloth');
  }
});

FURN({
  key: 'yw_radiation_lead_baffle', name: 'Mobile Lead-Brick and Bismuth Glass Radiation Baffle', culture: 'yusar', tier: 'common', type: 'screen',
  setting: 'both', rooms: ['clinic', 'lab', 'workshop', 'guardroom'], anchor: 'floor', clearance: { front: 0.6, back: 0.6 },
  materials: ['metal', 'glass', 'cloth'],
  w: 1.54, d: 0.52, h: 1.82, variants: 1,
  build: function (F) {
    const ld = F.col('leadGrey'), dk = F.col('arcDarkSteel'), am = F.col('biogelAmber');
    for (const sx of [-0.66, 0.66]) {
      F.box(sx, 0.06, 0, 0.12, 0.08, 0.50, 0, dk, 'metal');
      for (const sz of [-0.20, 0.20]) F.cyl(sx, 0, sz, 0.05, 0.05, Math.PI / 2, dk, 'metal', 10);
      F.box(sx, 0.14, 0, 0.08, 1.66, 0.09, 0, dk, 'metal');
    }
    /* Interlocking matte lead shielding courses + thick amber bismuth-lead glass window */
    for (let r = 0; r < 5; r++) {
      F.box(0, 0.16 + r * 0.22, 0, 1.24, 0.20, 0.14, 0, F.shade(ld, r % 2 ? -0.05 : 0.04), 'metal');
    }
    F.box(0, 1.26, 0, 1.24, 0.44, 0.12, 0, dk, 'metal');
    F.box(0, 1.32, 0, 0.88, 0.30, 0.14, 0, am, 'glass');
    F.box(0, 1.70, 0, 1.50, 0.10, 0.14, 0, dk, 'metal');
    F.decal(0, 0.92, 0.076, 0.92, 0.24, 0, 'yw_lead_baffle_warn',
      ywFurn_paintYusarSign('STILSTA', null, F.css(F.col('hazardYellow')), F.css(dk), F.css(dk), 'rad'), 'cloth');
  }
});

FURN({
  key: 'yw_dosimeter_tally_stand', name: 'Rim-Gate Film-Badge Dosimeter and Exposure Tally Stand', culture: 'yusar', tier: 'common', type: 'rack', job: 'customs',
  setting: 'both', rooms: ['guardroom', 'antechamber', 'office', 'clinic', 'yard'], anchor: 'wall', clearance: { front: 0.7 },
  materials: ['metal', 'ceramic', 'bronze', 'cloth'],
  w: 1.12, d: 0.44, h: 1.72, variants: 1,
  build: function (F) {
    const bh = F.col('arcBulkhead'), dk = F.col('arcDarkSteel'), pc = F.col('porcelainChassis');
    for (const sx of [-0.50, 0.50]) F.box(sx, 0, -0.04, 0.07, 1.70, 0.34, 0, dk, 'metal');
    F.box(0, 0.68, 0, 1.10, 0.06, 0.42, 0, bh, 'metal');
    F.box(0, 0.74, -0.18, 1.08, 0.96, 0.06, 0, bh, 'metal');
    /* 20 numbered quartz-fiber & film-badge dosimeters + Geiger counter box with coiled probe */
    for (let r = 0; r < 4; r++) for (let c = 0; c < 5; c++) {
      F.box(-0.36 + c * 0.18, 0.84 + r * 0.16, -0.13, 0.08, 0.11, 0.03, 0, (r + c) % 3 === 0 ? F.col('hazardYellow') : pc, 'ceramic');
    }
    F.box(-0.22, 0.74, 0.04, 0.34, 0.18, 0.22, 0, F.col('hazardYellow'), 'metal');
    F.tube([[-0.04, 0.84, 0.08], [0.18, 0.88, 0.14], [0.32, 0.78, 0.06]], 0.016, F.col('copperMesh'), 'bronze', { seg: 8 });
    F.decal(0, 1.48, -0.142, 0.78, 0.20, 0, 'yw_dosimeter_hdr',
      ywFurn_paintYusarSign('SPEK STAK', null, F.css(dk), F.css(F.col('hazardYellow')), F.css(pc), 'wheel'), 'cloth');
  }
});

FURN({
  key: 'yw_biogel_mutagen_vat', name: 'Pressurized Biogel Tissue-Regeneration Vat', culture: 'yusar', tier: 'court', type: 'workstation', job: 'alchemy',
  setting: 'indoor', rooms: ['clinic', 'lab', 'workshop', 'sanctuary'], anchor: 'floor', clearance: { front: 0.8 },
  materials: ['metal', 'glass', 'bronze', 'emissive'],
  w: 1.18, d: 1.18, h: 1.96, variants: 1,
  build: function (F) {
    const dk = F.col('arcDarkSteel'), ti = F.col('arcTitanium'), cy = F.col('biogelCyan'), cu = F.col('copperMesh');
    F.cyl(0, 0, 0, 0.54, 0.22, 0, dk, 'metal', 18);
    F.cyl(0, 0.22, 0, 0.46, 0.12, 0, ti, 'metal', 18);
    /* Cylindrical biogel tank + glowing nutrient core + 3 vertical stay-ribs + pressure dome */
    F.lathe(0, 0.34, 0, [[0.40, 0], [0.41, 1.16], [0.38, 1.24]], 0, F.col('cryoFrost'), 'glass', { nu: 20 });
    F.cyl(0, 0.40, 0, 0.30, 1.06, 0, cy, 'glow', 16);
    for (let i = 0; i < 3; i++) {
      const a = i * F.TAU / 3;
      F.rod(Math.cos(a) * 0.45, 0.30, Math.sin(a) * 0.45, Math.cos(a) * 0.45, 1.62, Math.sin(a) * 0.45, 0.026, ti, 'metal');
    }
    F.lathe(0, 1.58, 0, [[0.45, 0], [0.38, 0.16], [0.18, 0.28], [0.05, 0.32]], 0, ti, 'metal', { nu: 18 });
    F.cyl(0, 1.90, 0, 0.13, 0.04, 0, F.col('hazardRed'), 'metal', 12);
    F.tube([[0.42, 0.26, 0.22], [0.54, 0.78, 0.22], [0.42, 1.48, 0.22]], 0.028, cu, 'bronze', { seg: 10 });
    F.lamp(0, 0.96, 0, 1.0, 8);
  }
});
