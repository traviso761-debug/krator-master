/* ======================================================================
   Hookfleet & Port Mira (50-km Truce Zone) Masterwork Catalog Furniture
   (10 bespoke sculpted pieces):
     1. hookfleet_truce_prize_court_bench
     2. hookfleet_salvage_claim_chart_table
     3. hookfleet_ranjrum_tap_rack_bar
     4. hookfleet_salvaged_porthole_bunk
     5. hookfleet_cupronickel_locker_chest
     6. hookfleet_pharos_semaphore_code_desk
     7. hookfleet_brass_binnacle_lamp_pedestal
     8. hookfleet_caulkers_oakum_bench
     9. hookfleet_truce_charter_lectern
    10. hookfleet_gill_safe_navigator_chair
   Influences: Port Mira 50-km Maritime Truce Court, salvaged Ancient
   cupronickel submarine/ship bulkheads, brass Admiralty binnacles &
   Pharos optical semaphores, coopered Ranjrum dockside taverns, and
   gill-safe ergonomic seating shared by Tethyan & human harbour pilots.
   HARD LAWS:
     - Grounded at y = 0, +Z front, Wall pieces flush to z = -d/2.
     - 0% English prose on decals (Port Mira blue-white-brass truce
       pennants, compass-rose rings, semaphore code-bars).
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('hookfleet', { name: 'Hookfleet & Port Mira', pack: null,
  influences: 'Port Mira 50-km Maritime Truce Court, salvaged Ancient cupronickel ship bulkheads, brass binnacles, Pharos optical semaphores, coopered Ranjrum taverns, Tethyan gill-safe pilot joinery',
  materials: 'salvaged Ancient cupronickel, polished harbour brass, oiled teak & ship-oak, coopered Ranjrum staves, truce-blue & signal-white canvas, tarred oakum, thick porthole glass',
  palette: {
    teak: 0x764c2e, teakDark: 0x482c18, teakPale: 0xa2744a, shipOak: 0x5f4228,
    cupronickel: 0xbcc6ca, cuproDark: 0x768288, cuproBright: 0xdce4e8,
    brass: 0xcfa43e, brassBright: 0xe6c25e, brassDark: 0x8a6a22, copper: 0xb8643a,
    truceBlue: 0x1f4e78, truceAzure: 0x3874a6, truceWhite: 0xf0eee6, signalRed: 0xb8382a,
    oakumTar: 0x26221e, ropeHemp: 0xb49662, leather: 0x5c3622,
    portholeGlass: 0x7ac4cc, lampGlow: 0xffc668
  } });
/* END PALETTE */

/* Deterministic Port Mira 50-km Truce Charter & Compass-Circle painter (0 English!). */
function hfFurn_paintTruceCharter(bgCss, blueCss, brassCss, redCss) {
  return function (ctx, W, H) {
    ctx.fillStyle = bgCss;
    ctx.fillRect(0, 0, W, H);
    ctx.strokeStyle = blueCss;
    ctx.lineWidth = Math.max(3, Math.min(W, H) * 0.04);
    ctx.strokeRect(5, 5, W - 10, H - 10);
    /* Concentric 50-km Truce boundary ring & 8-point brass compass star */
    const cx = W * 0.5, cy = H * 0.38, r = Math.min(W, H) * 0.24;
    ctx.strokeStyle = brassCss;
    ctx.lineWidth = Math.max(2, r * 0.14);
    ctx.beginPath(); ctx.arc(cx, cy, r, 0, Math.PI * 2); ctx.stroke();
    ctx.strokeStyle = blueCss;
    ctx.setLineDash([4, 3]);
    ctx.beginPath(); ctx.arc(cx, cy, r * 0.68, 0, Math.PI * 2); ctx.stroke();
    ctx.setLineDash([]);
    ctx.fillStyle = redCss;
    ctx.beginPath(); ctx.arc(cx, cy, r * 0.18, 0, Math.PI * 2); ctx.fill();
    /* Wax-sealed signatory tally bars below */
    for (let row = 0; row < 4; row++) {
      const y = H * 0.68 + row * (H * 0.065);
      ctx.strokeStyle = row === 0 ? brassCss : blueCss;
      ctx.lineWidth = Math.max(2, H * 0.018);
      ctx.beginPath(); ctx.moveTo(W * 0.18, y); ctx.lineTo(W * 0.82, y); ctx.stroke();
    }
  };
}

/* Deterministic Pharos optical semaphore code-matrix painter (0 English!). */
function hfFurn_paintSemaphoreCode(bgCss, blueCss, whiteCss, brassCss, redCss) {
  return function (ctx, W, H) {
    ctx.fillStyle = bgCss;
    ctx.fillRect(0, 0, W, H);
    const cols = 4, rows = 3, cw = W / cols, ch = H / rows;
    const angles = [[-0.7, 0.7], [-1.2, 0.0], [0.0, 1.2], [-0.8, -0.2], [0.5, -0.9], [-1.4, 1.4]];
    for (let r = 0; r < rows; r++) {
      for (let c = 0; c < cols; c++) {
        const x = (c + 0.5) * cw, y = (r + 0.58) * ch, L = Math.min(cw, ch) * 0.32;
        const [a0, a1] = angles[(r * cols + c) % angles.length];
        ctx.strokeStyle = whiteCss;
        ctx.lineWidth = Math.max(1.8, L * 0.14);
        ctx.beginPath(); ctx.moveTo(x, y + L * 0.6); ctx.lineTo(x, y - L * 0.4); ctx.stroke();
        ctx.strokeStyle = (r + c) % 2 === 0 ? brassCss : redCss;
        ctx.beginPath();
        ctx.moveTo(x, y - L * 0.25); ctx.lineTo(x + Math.cos(a0) * L, y - L * 0.25 + Math.sin(a0) * L);
        ctx.moveTo(x, y - L * 0.25); ctx.lineTo(x + Math.cos(a1) * L, y - L * 0.25 + Math.sin(a1) * L);
        ctx.stroke();
      }
    }
    ctx.strokeStyle = blueCss;
    ctx.lineWidth = 3;
    ctx.strokeRect(3, 3, W - 6, H - 6);
  };
}

/* 1. Port Mira 50-km Truce Prize-Court Bench */
FURN({
  key: 'hookfleet_truce_prize_court_bench', name: 'Port Mira 50-km Truce Prize-Court Bench',
  culture: 'hookfleet', tier: 'common', type: 'bench',
  setting: 'both', rooms: ['hall', 'committee', 'gallery', 'lobby', 'tavern', 'hf_prize_court', 'hf_truce_hall'],
  anchor: 'floor', clearance: { front: 0.55, back: 0.2 },
  materials: ['timber', 'metal', 'bronze', 'cloth'],
  w: 1.84, d: 0.62, h: 0.94, variants: 2, variantNames: ['truce-blue-cushion', 'bare-admiralty-teak'],
  build: function (F) {
    /* Three cast cupronickel ship-frame stanchion legs + brass stretcher rod */
    for (const sx of [-0.76, 0, 0.76]) {
      F.box(sx, 0, 0, 0.09, 0.05, 0.54, 0, F.col('cuproDark'), 'metal');
      F.tube([[sx, 0.05, -0.20], [sx, 0.24, -0.14], [sx, 0.44, -0.18]], 0.030, F.col('cupronickel'), 'metal', { seg: 8 });
      F.tube([[sx, 0.05, 0.20], [sx, 0.24, 0.14], [sx, 0.44, 0.18]], 0.030, F.col('cupronickel'), 'metal', { seg: 8 });
    }
    F.rod(-0.80, 0.18, 0, 0.80, 0.18, 0, 0.018, F.col('brass'), 'bronze');
    F.box(0, 0.43, 0.02, 1.80, 0.05, 0.50, 0, F.col('teak'), 'wood');
    if (F.variant === 0) {
      F.pillow(0, 0.49, 0.03, 1.70, 0.05, 0.42, 0, F.col('truceBlue'), 'cloth', { side: 0.5, puff: 0.25 });
    }
    /* High gallery rail back w/ brass truce-ring medallion */
    for (const sx of [-0.76, 0, 0.76]) {
      F.beam(sx, 0.46, -0.21, sx, 0.90, -0.26, 0.06, 0.05, F.col('teakDark'), 'wood');
    }
    F.box(0, 0.86, -0.26, 1.82, 0.07, 0.055, 0, F.col('teak'), 'wood');
    F.box(0, 0.66, -0.24, 1.74, 0.12, 0.03, 0, F.col('teakPale'), 'wood');
    F.lathe(0, 0.72, -0.218, [[0.055, 0], [0.060, 0.016], [0.035, 0.020]], Math.PI / 2, F.col('brassBright'), 'bronze', { nu: 12 });
    /* Note: mkLathe revolves around vertical Y; replace vertical crest with crisp brass ring boss on +Z face of rail! */
  }
});
FURN_BY_KEY['hookfleet_truce_prize_court_bench'].build = function (F) {
  for (const sx of [-0.76, 0, 0.76]) {
    F.box(sx, 0, 0, 0.09, 0.05, 0.54, 0, F.col('cuproDark'), 'metal');
    F.tube([[sx, 0.05, -0.20], [sx, 0.24, -0.14], [sx, 0.44, -0.18]], 0.030, F.col('cupronickel'), 'metal', { seg: 8 });
    F.tube([[sx, 0.05, 0.20], [sx, 0.24, 0.14], [sx, 0.44, 0.18]], 0.030, F.col('cupronickel'), 'metal', { seg: 8 });
  }
  F.rod(-0.80, 0.18, 0, 0.80, 0.18, 0, 0.018, F.col('brass'), 'bronze');
  F.box(0, 0.43, 0.02, 1.80, 0.05, 0.50, 0, F.col('teak'), 'wood');
  if (F.variant === 0) {
    F.pillow(0, 0.49, 0.03, 1.70, 0.05, 0.42, 0, F.col('truceBlue'), 'cloth', { side: 0.5, puff: 0.25 });
  }
  for (const sx of [-0.76, 0, 0.76]) {
    F.beam(sx, 0.46, -0.21, sx, 0.90, -0.26, 0.06, 0.05, F.col('teakDark'), 'wood');
  }
  F.box(0, 0.86, -0.26, 1.82, 0.07, 0.055, 0, F.col('teak'), 'wood');
  F.box(0, 0.66, -0.24, 1.74, 0.12, 0.03, 0, F.col('teakPale'), 'wood');
  F.box(0, 0.68, -0.22, 0.11, 0.11, 0.022, Math.PI / 4, F.col('brassBright'), 'bronze');
  for (const sx of [-0.84, 0.84]) {
    F.box(sx, 0.48, 0.02, 0.06, 0.16, 0.46, 0, F.col('teakDark'), 'wood');
  }
};

/* 2. Brass-Bound Chart & Salvage-Claim Table */
FURN({
  key: 'hookfleet_salvage_claim_chart_table', name: 'Brass-Bound Chart and Salvage-Claim Table',
  culture: 'hookfleet', tier: 'court', type: 'table', job: 'customs',
  setting: 'indoor', rooms: ['war_room', 'study', 'hall', 'committee', 'signals', 'hf_prize_court', 'hf_chart_house'],
  anchor: 'floor', clearance: { front: 0.65, back: 0.65, left: 0.5, right: 0.5 },
  materials: ['timber', 'bronze', 'metal', 'cloth'],
  w: 1.88, d: 1.08, h: 0.84, variants: 2, variantNames: ['truce-radius-map', 'wreck-salvage-grid'],
  build: function (F) {
    for (const sx of [-0.78, 0.78]) {
      for (const sz of [-0.40, 0.40]) {
        F.lathe(sx, 0, sz, [[0.055, 0], [0.044, 0.24], [0.062, 0.42], [0.046, 0.68], [0.056, 0.74]], 0, F.col('teakDark'), 'wood', { nu: 12 });
      }
      F.box(sx, 0.20, 0, 0.06, 0.06, 0.78, 0, F.col('teak'), 'wood');
    }
    F.rod(-0.78, 0.23, 0, 0.78, 0.23, 0, 0.022, F.col('brass'), 'bronze');
    /* Heavy teak chart chest-apron w/ brass-corner brackets & raised storm-fiddle rim */
    F.box(0, 0.66, 0, 1.82, 0.12, 1.02, 0, F.col('teak'), 'wood');
    for (const sx of [-0.88, 0.88]) {
      for (const sz of [-0.48, 0.48]) {
        F.box(sx, 0.72, sz, 0.09, 0.09, 0.09, 0, F.col('brassBright'), 'bronze');
      }
    }
    F.box(0, 0.78, 0, 1.68, 0.018, 0.88, 0, F.variant === 0 ? F.col('truceWhite') : F.col('truceBlue'), 'cloth');
    /* 3D brass 50-km Truce divider-ring, parallel rulers & salvage claim lead-weights */
    F.tube([
      [-0.26, 0.805, 0], [0, 0.805, -0.26], [0.26, 0.805, 0], [0, 0.805, 0.26], [-0.26, 0.805, 0]
    ], 0.010, F.col('brassBright'), 'bronze', { seg: 8 });
    F.rod(0.32, 0.805, -0.24, 0.62, 0.805, 0.18, 0.012, F.col('brass'), 'bronze');
    F.lathe(-0.56, 0.80, -0.22, [[0.038, 0], [0.034, 0.035], [0.018, 0.055]], 0, F.col('cupronickel'), 'metal', { nu: 10 });
    F.lathe(-0.48, 0.80, 0.24, [[0.038, 0], [0.034, 0.035], [0.018, 0.055]], 0, F.col('brass'), 'bronze', { nu: 10 });
  }
});

/* 3. Coopered Ranjrum Tap-Rack Tavern Bar */
FURN({
  key: 'hookfleet_ranjrum_tap_rack_bar', name: 'Coopered Ranjrum Tap-Rack Bar',
  culture: 'hookfleet', tier: 'common', type: 'counter', job: 'brewing',
  setting: 'indoor', rooms: ['tavern', 'shop', 'kitchen', 'hf_ranjrum_taproom'],
  anchor: 'floor', clearance: { front: 0.65, back: 0.55 },
  materials: ['timber', 'bronze', 'metal', 'rope'],
  w: 2.06, d: 0.76, h: 1.24, variants: 2, variantNames: ['twin-puncheon', 'brass-rail-bar'],
  build: function (F) {
    /* Ship-oak bar counter w/ brass foot-rail & copper drip-tray */
    F.box(0, 0.04, 0, 1.96, 0.88, 0.58, 0, F.col('shipOak'), 'wood');
    F.box(0, 0, 0, 2.00, 0.06, 0.62, 0, F.col('teakDark'), 'wood');
    F.box(0, 0.92, 0.02, 2.06, 0.06, 0.72, 0, F.col('teak'), 'wood');
    F.rod(-0.96, 0.16, 0.36, 0.96, 0.16, 0.36, 0.020, F.col('brassBright'), 'bronze');
    for (const sx of [-0.82, 0, 0.82]) {
      F.rod(sx, 0.16, 0.28, sx, 0.16, 0.36, 0.016, F.col('brass'), 'bronze');
      F.box(sx, 0.10, 0.30, 0.05, 0.78, 0.03, 0, F.col('teakDark'), 'wood');
    }
    F.box(-0.42, 0.98, 0.08, 0.56, 0.018, 0.28, 0, F.col('copper'), 'bronze');
    /* Two horizontal coopered Ranjrum tap-casks on chocks atop the back of the bar */
    for (const cx of [0.22, 0.68]) {
      F.box(cx, 0.98, -0.08, 0.34, 0.07, 0.32, 0, F.col('teakDark'), 'wood');
      F.bolster(cx, 1.11, -0.08, 0.42, 0.13, Math.PI / 2, F.col('teakPale'), 'wood', { gather: 0.82 });
      F.rod(cx, 1.07, 0.12, cx, 1.07, 0.20, 0.014, F.col('brassBright'), 'bronze');
      F.rod(cx, 1.03, 0.19, cx, 1.09, 0.19, 0.010, F.col('brassBright'), 'bronze');
    }
  }
});

/* 4. Salvaged Ancient Porthole Bunk-Frame */
FURN({
  key: 'hookfleet_salvaged_porthole_bunk', name: 'Salvaged Porthole Bunk-Frame',
  culture: 'hookfleet', tier: 'common', type: 'bed', role: 'bunk',
  setting: 'indoor', rooms: ['bedroom', 'dormitory', 'barracks', 'cottage', 'hf_salvage_barracks', 'hf_factor_home'],
  anchor: 'wall', clearance: { front: 0.6 },
  materials: ['metal', 'timber', 'bronze', 'glass', 'cloth'],
  w: 2.04, d: 0.98, h: 1.78, variants: 2, variantNames: ['truce-blue-berth', 'white-officer-berth'],
  build: function (F) {
    const blanket = F.variant === 0 ? F.col('truceBlue') : F.col('truceWhite');
    /* Salvaged cupronickel submarine bulkhead end-plates w/ brass-ringed portholes */
    for (const sx of [-0.96, 0.96]) {
      F.box(sx, 0, 0, 0.08, 1.74, 0.94, 0, F.col('cupronickel'), 'metal');
      F.box(sx, 0, 0, 0.12, 0.06, 0.98, 0, F.col('cuproDark'), 'metal');
      for (const py of [0.68, 1.38]) {
        F.box(sx + (sx < 0 ? -0.045 : 0.045), py - 0.12, 0, 0.02, 0.24, 0.24, 0, F.col('brass'), 'bronze');
        F.box(sx + (sx < 0 ? -0.052 : 0.052), py - 0.08, 0, 0.015, 0.16, 0.16, 0, F.col('portholeGlass'), 'glass');
      }
    }
    /* Lower & upper teak lee-board bunk trays + mattresses + ladder */
    for (const by of [0.34, 1.08]) {
      F.box(0, by, 0, 1.88, 0.08, 0.90, 0, F.col('teak'), 'wood');
      F.box(0, by + 0.08, 0.43, 1.24, 0.10, 0.035, 0, F.col('teakDark'), 'wood');
      F.pillow(0, by + 0.11, 0, 1.82, 0.09, 0.82, 0, blanket, 'cloth', { side: 0.6, puff: 0.25 });
      F.bolster(-0.68, by + 0.18, 0, 0.72, 0.08, Math.PI / 2, F.col('truceWhite'), 'cloth');
    }
    for (const lx of [0.52, 0.82]) {
      F.rod(lx, 0.04, 0.47, lx, 1.48, 0.47, 0.016, F.col('brass'), 'bronze');
    }
    for (const ry of [0.32, 0.62, 0.92, 1.22]) {
      F.rod(0.52, ry, 0.47, 0.82, ry, 0.47, 0.013, F.col('brassBright'), 'bronze');
    }
  }
});

/* 5. Ancient Cupronickel Sea-Locker Chest */
FURN({
  key: 'hookfleet_cupronickel_locker_chest', name: 'Ancient Cupronickel Locker Chest',
  culture: 'hookfleet', tier: 'common', type: 'storage', role: 'chest',
  setting: 'both', rooms: ['bedroom', 'store', 'barracks', 'cottage', 'workshop', 'hf_salvage_barracks', 'hf_factor_home'],
  anchor: 'wall', clearance: { front: 0.55 },
  materials: ['metal', 'bronze', 'timber'],
  w: 1.14, d: 0.58, h: 0.68, variants: 2, variantNames: ['wheel-dogged', 'truce-striped'],
  build: function (F) {
    for (const sx of [-0.46, 0.46]) {
      F.box(sx, 0, 0, 0.12, 0.07, 0.54, 0, F.col('teakDark'), 'wood');
    }
    F.box(0, 0.07, 0, 1.08, 0.48, 0.52, 0, F.col('cupronickel'), 'metal');
    /* Ribbed pressure-lid & dogged brass hatch wheel on front clasp */
    F.box(0, 0.55, 0, 1.12, 0.09, 0.56, 0, F.col('cuproBright'), 'metal');
    for (const rx of [-0.36, 0, 0.36]) {
      F.box(rx, 0.64, 0, 0.06, 0.03, 0.52, 0, F.col('cuproDark'), 'metal');
    }
    if (F.variant === 1) {
      F.box(0, 0.28, 0.264, 1.04, 0.08, 0.015, 0, F.col('truceBlue'), 'metal');
    }
    /* Watertight dogging handwheel on +Z front face */
    F.rod(0, 0.34, 0.26, 0, 0.34, 0.30, 0.022, F.col('brass'), 'bronze');
    F.tube([
      [-0.09, 0.34, 0.30], [0, 0.43, 0.30], [0.09, 0.34, 0.30], [0, 0.25, 0.30], [-0.09, 0.34, 0.30]
    ], 0.014, F.col('brassBright'), 'bronze', { seg: 8 });
    F.rod(-0.08, 0.34, 0.30, 0.08, 0.34, 0.30, 0.010, F.col('brass'), 'bronze');
    F.rod(0, 0.26, 0.30, 0, 0.42, 0.30, 0.010, F.col('brass'), 'bronze');
  }
});

/* 6. Pharos Semaphore Code-Desk */
FURN({
  key: 'hookfleet_pharos_semaphore_code_desk', name: 'Pharos Semaphore Code-Desk',
  culture: 'hookfleet', tier: 'common', type: 'desk', role: 'desk', job: 'scribing',
  setting: 'indoor', rooms: ['signals', 'study', 'hall', 'hf_chart_house', 'hf_prize_court'],
  anchor: 'wall', clearance: { front: 0.65 },
  materials: ['timber', 'bronze', 'metal', 'cloth'],
  w: 1.36, d: 0.72, h: 1.56, variants: 2, variantNames: ['pharos-watch', 'harbour-dispatch'],
  build: function (F) {
    for (const sx of [-0.58, 0.58]) {
      for (const sz of [-0.28, 0.28]) {
        F.lathe(sx, 0, sz, [[0.044, 0], [0.036, 0.32], [0.046, 0.72]], 0, F.col('teakDark'), 'wood', { nu: 10 });
      }
      F.box(sx, 0.18, 0, 0.05, 0.05, 0.54, 0, F.col('teak'), 'wood');
    }
    F.box(0, 0.72, 0.02, 1.34, 0.06, 0.68, 0, F.col('teak'), 'wood');
    /* Pigeonhole signal-flag cubbies + Pharos semaphore code-board on back hutch */
    F.box(0, 0.78, -0.20, 1.30, 0.34, 0.28, 0, F.col('teakDark'), 'wood');
    for (let i = -2; i <= 2; i++) {
      const fx = i * 0.22;
      F.box(fx, 0.82, -0.18, 0.025, 0.26, 0.24, 0, F.col('teak'), 'wood');
      if (i < 2) {
        F.bolster(fx + 0.11, 0.88, -0.12, 0.18, 0.035, 0, i % 2 === 0 ? F.col('truceBlue') : F.col('signalRed'), 'cloth');
      }
    }
    F.box(0, 1.12, -0.30, 1.18, 0.42, 0.05, 0, F.col('teakDark'), 'wood');
    F.decal(0, 1.15, -0.273, 1.08, 0.36, 0, 'hf_semaphore_code_v' + F.variant,
      hfFurn_paintSemaphoreCode(F.css(F.col('truceBlue')), F.css(F.col('brass')), F.css(F.col('truceWhite')), F.css(F.col('brassBright')), F.css(F.col('signalRed'))), 'wood');
    /* Desktop brass repeater-telegraph lever */
    F.lathe(0.44, 0.78, 0.12, [[0.06, 0], [0.05, 0.05], [0.03, 0.08]], 0, F.col('brass'), 'bronze', { nu: 12 });
    F.rod(0.44, 0.84, 0.12, 0.50, 0.96, 0.18, 0.010, F.col('brassBright'), 'bronze');
  }
});

/* 7. Brass Binnacle Lamp-Pedestal */
FURN({
  key: 'hookfleet_brass_binnacle_lamp_pedestal', name: 'Brass Binnacle Lamp-Pedestal',
  culture: 'hookfleet', tier: 'court', type: 'lamp', role: 'lamp',
  setting: 'both', rooms: ['hall', 'signals', 'study', 'war_room', 'hf_chart_house', 'hf_prize_court'],
  anchor: 'floor', clearance: { front: 0.35, back: 0.35, left: 0.35, right: 0.35 },
  materials: ['timber', 'bronze', 'metal', 'glass', 'emissive'],
  w: 0.58, d: 0.58, h: 1.44, variants: 2, variantNames: ['quadrantal-spheres', 'harbour-beacon'],
  build: function (F) {
    /* Octagonal teak deck-plinth + fluted pedestal + brass binnacle hood */
    F.frustum(0, 0, 0, 0.24, 0.21, 0.12, 0, F.col('teakDark'), 'wood', 8);
    F.lathe(0, 0.12, 0, [
      [0.17, 0], [0.13, 0.18], [0.12, 0.72], [0.16, 0.86], [0.15, 0.96]
    ], 0, F.col('teak'), 'wood', { nu: 16, flute: { n: 12, amp: 0.05 } });
    /* Port & starboard soft-iron / cupronickel quadrantal corrector spheres on brass arms */
    for (const sx of [-1, 1]) {
      F.rod(0, 0.98, 0, sx * 0.22, 1.02, 0, 0.016, F.col('brass'), 'bronze');
      F.ball(sx * 0.23, 1.05, 0, 0.055, sx < 0 ? F.col('signalRed') : F.col('truceBlue'), 'metal');
    }
    /* Domed brass binnacle helmet w/ glazed viewing port & warm compass lamp */
    F.lathe(0, 0.96, 0, [[0.15, 0], [0.16, 0.20], [0.13, 0.32], [0.05, 0.40], [0.0, 0.42]], 0, F.col('brassBright'), 'bronze', { nu: 18 });
    F.box(0, 1.04, 0.152, 0.14, 0.14, 0.025, 0, F.col('portholeGlass'), 'glass');
    F.ball(0, 1.10, 0.12, 0.04, F.col('lampGlow'), 'glow');
    F.lamp(0, 1.16, 0.16, 1.0, 4.5);
  }
});

/* 8. Caulker's Oakum & Pitch Bench */
FURN({
  key: 'hookfleet_caulkers_oakum_bench', name: 'Caulker\'s Oakum Bench',
  culture: 'hookfleet', tier: 'common', type: 'workstation', role: 'workbench', job: 'shipwrighting',
  setting: 'both', rooms: ['workshop', 'store', 'yard', 'hf_caulker_loft'],
  anchor: 'floor', clearance: { front: 0.65, back: 0.4 },
  materials: ['timber', 'rope', 'metal', 'bronze'],
  w: 1.64, d: 0.66, h: 0.82, variants: 1,
  build: function (F) {
    /* Heavy splayed ship-oak bench legs & lower tool shelf */
    for (const sx of [-0.66, 0.66]) {
      F.beam(sx, 0, -0.26, sx * 0.94, 0.72, -0.20, 0.08, 0.08, F.col('shipOak'), 'wood');
      F.beam(sx, 0, 0.26, sx * 0.94, 0.72, 0.20, 0.08, 0.08, F.col('shipOak'), 'wood');
      F.box(sx * 0.96, 0.22, 0, 0.06, 0.05, 0.46, 0, F.col('teakDark'), 'wood');
    }
    F.box(0, 0.22, 0, 1.28, 0.035, 0.40, 0, F.col('shipOak'), 'wood');
    F.box(0, 0.72, 0, 1.60, 0.08, 0.58, 0, F.col('teak'), 'wood');
    /* Pitch-pot kettle on lower shelf, spun hemp oakum hanks & long-headed caulking mallet on top */
    F.lathe(-0.34, 0.26, 0, [[0.10, 0], [0.13, 0.12], [0.11, 0.22]], 0, F.col('oakumTar'), 'metal', { nu: 12 });
    F.tube([
      [-0.48, 0.82, -0.06], [-0.30, 0.83, 0.08], [-0.12, 0.82, -0.04], [0.02, 0.82, 0.06]
    ], 0.032, F.col('ropeHemp'), 'rope', { seg: 7 });
    /* Long brass-ferruled shipwright caulking mallet + flared caulking iron */
    F.rod(0.36, 0.83, -0.14, 0.36, 0.83, 0.16, 0.032, F.col('teakDark'), 'wood');
    F.rod(0.20, 0.83, 0.02, 0.52, 0.83, 0.02, 0.015, F.col('teakPale'), 'wood');
    F.box(0.56, 0.81, -0.04, 0.06, 0.02, 0.18, 0.25, F.col('cupronickel'), 'metal');
  }
});

/* 9. Truce-Charter Display Lectern */
FURN({
  key: 'hookfleet_truce_charter_lectern', name: 'Truce-Charter Display Lectern',
  culture: 'hookfleet', tier: 'court', type: 'shrine', role: 'altar', job: 'customs',
  setting: 'indoor', rooms: ['hall', 'shrine', 'committee', 'lobby', 'hf_prize_court', 'hf_truce_hall'],
  anchor: 'floor', clearance: { front: 0.65, back: 0.35, left: 0.35, right: 0.35 },
  materials: ['timber', 'bronze', 'metal', 'cloth'],
  w: 0.86, d: 0.68, h: 1.38, variants: 2, variantNames: ['port-mira-seal', 'admiralty-covenant'],
  build: function (F) {
    /* Stepped cupronickel & teak plinth + turned brass-collared column */
    F.box(0, 0, 0, 0.68, 0.08, 0.56, 0, F.col('cuproDark'), 'metal');
    F.box(0, 0.08, 0, 0.52, 0.07, 0.44, 0, F.col('teakDark'), 'wood');
    F.lathe(0, 0.15, 0, [
      [0.14, 0], [0.09, 0.18], [0.11, 0.48], [0.08, 0.78], [0.14, 0.90]
    ], 0, F.col('teak'), 'wood', { nu: 14 });
    /* Draped truce-blue front antependium cloth + angled charter reading desk + upright charter plaque */
    F.box(0, 0.56, 0.16, 0.46, 0.46, 0.025, 0, F.col('truceBlue'), 'cloth');
    F.beam(0, 1.02, 0.22, 0, 1.18, -0.18, 0.78, 0.05, F.col('teakDark'), 'wood');
    F.box(0, 1.16, -0.20, 0.76, 0.22, 0.04, 0, F.col('brass'), 'bronze');
    F.decal(0, 0.60, 0.175, 0.38, 0.38, 0, 'hf_truce_charter_v' + F.variant,
      hfFurn_paintTruceCharter(F.css(F.col('truceWhite')), F.css(F.col('truceBlue')), F.css(F.col('brass')), F.css(F.col('signalRed'))), 'cloth');
  }
});

/* 10. Gill-Safe Curved Ergonomic Navigator Chair */
FURN({
  key: 'hookfleet_gill_safe_navigator_chair', name: 'Gill-Safe Curved Ergonomic Navigator Chair',
  culture: 'hookfleet', tier: 'common', type: 'chair',
  setting: 'indoor', rooms: ['signals', 'study', 'war_room', 'hall', 'committee', 'hf_chart_house', 'hf_prize_court'],
  anchor: 'floor', clearance: { front: 0.55, back: 0.25, left: 0.25, right: 0.25 },
  materials: ['timber', 'metal', 'bronze', 'cloth', 'hide'],
  w: 0.68, d: 0.66, h: 0.98, variants: 2, variantNames: ['cupronickel-swivel', 'teak-captain'],
  build: function (F) {
    /* Four-legged deck-bolted cupronickel spider base + brass swivel column */
    for (let i = 0; i < 4; i++) {
      const a = i * F.TAU / 4 + Math.PI / 4;
      F.tube([[0, 0.18, 0], [Math.cos(a) * 0.20, 0.08, Math.sin(a) * 0.20], [Math.cos(a) * 0.26, 0.02, Math.sin(a) * 0.26]], 0.024, F.col('cupronickel'), 'metal', { seg: 7 });
    }
    F.lathe(0, 0.14, 0, [[0.055, 0], [0.042, 0.18], [0.065, 0.30]], 0, F.col('brass'), 'bronze', { nu: 12 });
    /* Contoured leather/cloth seat + SPLIT dual-pad gill-safe dorsal backrest (leaving rib/neck gill-slits unobstructed!) */
    F.pillow(0, 0.46, 0.02, 0.54, 0.07, 0.50, 0, F.col('leather'), 'hide', { side: 0.55, puff: 0.3 });
    for (const sx of [-1, 1]) {
      /* Curved lumbar-to-scapula side wing leaving central + flank gill-vent channels open */
      F.tube([[sx * 0.16, 0.46, -0.20], [sx * 0.20, 0.70, -0.23], [sx * 0.17, 0.92, -0.20]], 0.022, F.col('brass'), 'bronze', { seg: 7 });
      F.box(sx * 0.17, 0.58, -0.21, 0.14, 0.34, 0.045, sx * 0.12, F.variant === 0 ? F.col('truceBlue') : F.col('leather'), F.variant === 0 ? 'cloth' : 'hide');
      /* Curved teak armrest */
      F.tube([[sx * 0.26, 0.46, -0.14], [sx * 0.29, 0.64, 0.02], [sx * 0.26, 0.62, 0.18]], 0.022, F.col('teak'), 'wood', { seg: 7 });
    }
  }
});
