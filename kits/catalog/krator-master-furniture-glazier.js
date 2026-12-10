/* ======================================================================
   Glazier furniture: Laitwal (Lightwall), Opal-Ford and Iridescent — the eastern loj of Opal Valley,
   whom the Xanadui call the Mara (kits/tungang/PLAN.md sections 1.4, 3.4, 4; LORE.md 6.13). Compact
   0.94x nocturnal-eyed delvers, moonglass cutters, molten glassblowers (gaphars) and lens-grinders,
   separated a thousand years from the Rift Line yet still bound by the loj, the elected steward, the
   click-wheel count and the Timetable of the Train That Never Comes, now half-Xanadui in speech and
   craft: Potala-battered whitewashed cholet fronts painted in rose, teal and saffron over salvaged
   precast tunnel rings, Xanadui gilt brass, Order-blue cloisonne enamel Register of the Veins plaques,
   copper-came common-opal moonglass glowing warm with hearth-wax light, crystal-opal dispersion prisms,
   Oidong-backed silvered seeing-mirrors, crackle-glazed celadon tea bowls, dark-adit alecap mushrooms
   and tarn opal water-lotus. Script: archaic Tungang 8-spoke lamp-codes and Xanadui sound-grid
   syllabary (0% everyday English).
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('glazier', { name: 'Glaziers', pack: null,
  influences: 'Orientalized Tungang-Xanadu diaspora of Opal Valley (cholet whitewash, rose, teal & saffron; Xanadui gilt; Oidong celadon & seeing-mirrors; 0.94x ergonomic scale)',
  materials: 'sliced potch-opal moonglass, crystal-opal lenses, copper came, Xanadui gilt brass, Order-blue enamel, cholet lime plaster, precast tunnel concrete, birch, celadon, wax-cloth',
  palette: {
    limeWhite: 0xeae6dc, choletTeal: 0x247c7b, choletRose: 0xb83e58, choletSaffron: 0xdf9b28,
    orderBlue: 0x1f4c86, peacockSilk: 0x185c68, pangdenIndigo: 0x22345e,
    precast: 0x8e8c84, precastDark: 0x5c5e60, sinterStone: 0xd4dedc, slate: 0x484c52,
    birch: 0xb6966c, birchDark: 0x785e3e, wicker: 0xa48654, waxCloth: 0x383a3e,
    brass: 0xc89a44, gilt: 0xe6b842, copperCame: 0xb6623c, silverMirror: 0xe6eef4,
    moonglass: 0xcbe0e4, moonWarm: 0xf4c878, opalFire: 0x7ce2dc, blackOpal: 0x1c4052,
    celadon: 0x90b6a6, teaGreen: 0x98b04c, waxFlame: 0xffaa3c, waxCream: 0xe8dcb2,
    alecap: 0x5c3068, lotusRoot: 0xd69642, blanketGrey: 0x6c6e6a
  } });
/* END PALETTE */

const GLAZIER_FX = {
  /* Archaic Tungang 8-spoke lamp-code wheel drawn in 3D copper/gilt rods on plane z = cz */
  wheel8: function (F, cx, cy, cz, R, r, col, fam) {
    const ring = [];
    for (let i = 0; i <= 16; i++) {
      const a = i * F.TAU / 16;
      ring.push([cx + Math.cos(a) * R, cy + Math.sin(a) * R, cz]);
    }
    F.tube(ring, r, col, fam, { seg: 6 });
    for (let k = 0; k < 4; k++) {
      const a = k * Math.PI / 4;
      F.rod(cx - Math.cos(a) * R, cy - Math.sin(a) * R, cz, cx + Math.cos(a) * R, cy + Math.sin(a) * R, cz, r * 0.75, col, fam);
    }
  },
  /* Canvas 2D 8-spoke lamp-code wheel + Xanadui sound-grid geometric syllabary cells (0% English) */
  paintRegister: function (g, W, H, bgCss, giltCss, opalCss, accentCss, rows, cols) {
    g.fillStyle = bgCss; g.fillRect(0, 0, W, H);
    g.strokeStyle = giltCss; g.lineWidth = Math.max(2, W * 0.028);
    g.strokeRect(W * 0.05, H * 0.05, W * 0.90, H * 0.90);
    const cx = W * 0.50, cy = H * 0.22, rw = Math.min(W, H) * 0.12;
    g.lineWidth = Math.max(2, W * 0.016);
    g.beginPath(); g.arc(cx, cy, rw, 0, Math.PI * 2); g.stroke();
    for (let k = 0; k < 8; k++) {
      const a = k * Math.PI / 4;
      g.beginPath(); g.moveTo(cx, cy); g.lineTo(cx + Math.cos(a) * rw, cy + Math.sin(a) * rw); g.stroke();
    }
    g.fillStyle = opalCss; g.beginPath(); g.arc(cx, cy, rw * 0.28, 0, Math.PI * 2); g.fill();
    const x0 = W * 0.12, y0 = H * 0.38, cw = (W * 0.76) / cols, ch = (H * 0.50) / rows;
    g.lineWidth = 1.5;
    for (let r = 0; r < rows; r++) {
      for (let c = 0; c < cols; c++) {
        const bx = x0 + c * cw, by = y0 + r * ch;
        g.strokeStyle = giltCss; g.strokeRect(bx + 2, by + 2, cw - 4, ch - 4);
        g.fillStyle = ((r + c) % 2 === 0) ? opalCss : accentCss;
        g.beginPath(); g.arc(bx + cw * 0.24, by + ch * 0.50, Math.min(cw, ch) * 0.14, 0, Math.PI * 2); g.fill();
        g.fillStyle = giltCss;
        const bars = ((r * 3 + c) % 3) + 1;
        for (let b = 0; b < bars; b++) {
          g.fillRect(bx + cw * 0.44, by + ch * (0.26 + b * 0.22), cw * 0.42, 2);
        }
      }
    }
  }
};

/* 1. glazier_poor_moonglass_lantern — copper-came potch moonglass wax lantern */
FURN({
  key: 'glazier_poor_moonglass_lantern', name: 'Potch moonglass wax lantern', culture: 'glazier', tier: 'poor',
  type: 'lamp', setting: 'both', rooms: ['living', 'cottage', 'bedroom', 'dormitory', 'hall', 'workshop', 'shrine', 'study'],
  anchor: 'floor', clearance: { front: 0.25 }, materials: ['bronze', 'glass', 'emissive'], w: 0.25, d: 0.25, h: 0.45, variants: 1,
  build: function (F) {
    F.frustum(0, 0, 0, 0.11, 0.10, 0.05, 0, F.col('copperCame'), 'bronze', 8);
    F.cyl(0, 0.05, 0, 0.055, 0.14, 0, F.col('waxCream'), 'stone');
    F.cone(0, 0.19, 0, 0.032, 0.09, 0, F.col('waxFlame'), 'glow');
    F.frustum(0, 0.05, 0, 0.096, 0.104, 0.27, 0, F.col('moonglass'), 'glass', 8);
    for (let k = 0; k < 4; k++) {
      const a = k * F.TAU / 4 + 0.39;
      F.rod(Math.cos(a) * 0.098, 0.05, Math.sin(a) * 0.098, Math.cos(a) * 0.105, 0.32, Math.sin(a) * 0.105, 0.006, F.col('copperCame'), 'bronze');
    }
    F.frustum(0, 0.32, 0, 0.112, 0.035, 0.08, 0, F.col('copperCame'), 'bronze', 8);
    F.ball(0, 0.42, 0, 0.022, F.col('brass'), 'bronze');
  }
});

/* 2. glazier_common_click_wheel — devotional prayer/click wheel hung with opal chips & spicule twigs */
FURN({
  key: 'glazier_common_click_wheel', name: 'Opal & silica-spicule click wheel', culture: 'glazier', tier: 'common',
  type: 'shrine', setting: 'indoor', rooms: ['shrine', 'hall', 'living', 'antechamber', 'court'], anchor: 'floor',
  clearance: { front: 0.8 }, materials: ['plaster', 'timber', 'gold', 'stone', 'glass'], w: 0.80, d: 0.80, h: 1.78, variants: 1,
  build: function (F) {
    F.box(0, 0, 0, 0.78, 0.22, 0.78, 0, F.col('limeWhite'), 'plaster');
    F.box(0, 0.22, 0, 0.68, 0.06, 0.68, 0, F.col('choletTeal'), 'plaster');
    for (const sx of [-0.28, 0.28]) {
      for (const sz of [-0.28, 0.28]) F.box(sx, 0.28, sz, 0.08, 1.24, 0.08, 0, F.col('birchDark'), 'wood');
    }
    F.hipRoof(0, 1.52, 0, 0.80, 0.20, 0.80, 0, F.col('choletRose'), 'plaster');
    F.ball(0, 1.74, 0, 0.04, F.col('gilt'), 'gold');
    F.rod(0, 0.28, 0, 0, 1.52, 0, 0.022, F.col('brass'), 'bronze');
    F.frustum(0, 0.64, 0, 0.22, 0.22, 0.56, 0, F.col('gilt'), 'gold', 8);
    F.cyl(0, 0.84, 0, 0.228, 0.14, 0, F.col('orderBlue'), 'ceramic');
    for (let k = 0; k < 8; k++) {
      const a = k * F.TAU / 8;
      F.ball(Math.cos(a) * 0.23, 0.91, Math.sin(a) * 0.23, 0.022, F.col('opalFire'), 'glass');
      F.rod(Math.cos(a) * 0.20, 0.64, Math.sin(a) * 0.20, Math.cos(a) * 0.21, 0.46, Math.sin(a) * 0.21, 0.008, F.col('sinterStone'), 'stone');
    }
  }
});

/* 3. glazier_common_tea_board — 0.94x low cholet & birch tea board with crackle-celadon bowls */
FURN({
  key: 'glazier_common_tea_board', name: 'Low cholet tea board with celadon', culture: 'glazier', tier: 'common',
  type: 'table', role: 'low_table', setting: 'indoor', rooms: ['living', 'cottage', 'hall', 'tavern', 'study'], anchor: 'floor',
  clearance: { front: 0.65, back: 0.65 }, materials: ['timber', 'plaster', 'gold', 'ceramic', 'food'], w: 1.16, d: 0.58, h: 0.35, variants: 1,
  build: function (F) {
    for (const sx of [-0.48, 0.48]) {
      for (const sz of [-0.21, 0.21]) {
        F.lathe(sx, 0, sz, [[0.045, 0], [0.032, 0.12], [0.052, 0.22], [0.042, 0.26]], 0, F.col('birchDark'), 'wood', { nu: 10 });
      }
      F.box(sx, 0.18, 0, 0.05, 0.06, 0.44, 0, F.col('choletTeal'), 'plaster');
    }
    F.box(0, 0.26, 0, 1.16, 0.05, 0.58, 0, F.col('birch'), 'wood');
    F.box(0, 0.275, 0, 1.18, 0.02, 0.60, 0, F.col('gilt'), 'gold');
    /* Gilt tray, 3 crackle-celadon bowls & roasted opal-lotus dish */
    F.cyl(-0.18, 0.31, 0, 0.17, 0.015, 0, F.col('brass'), 'bronze');
    for (const [cx, cz] of [[-0.26, -0.06], [-0.10, 0.07], [0.28, -0.08]]) {
      F.lathe(cx, 0.32, cz, [[0.025, 0], [0.048, 0.035], [0.052, 0.05]], 0, F.col('celadon'), 'ceramic', { nu: 14 });
      F.cyl(cx, 0.36, cz, 0.044, 0.008, 0, F.col('teaGreen'), 'food');
    }
    F.cyl(0.24, 0.31, 0.10, 0.09, 0.016, 0, F.col('celadon'), 'ceramic');
    F.blob(0.24, 0.34, 0.10, 0.055, 0.035, 0, F.col('lotusRoot'), 'food');
  }
});

/* 4. glazier_common_mask_rack — wax-cloth silica-dust masks, adit lamps & potch knives */
FURN({
  key: 'glazier_common_mask_rack', name: 'Silica-dust mask & adit-lamp rack', culture: 'glazier', tier: 'common',
  type: 'rack', setting: 'indoor', rooms: ['antechamber', 'workshop', 'living', 'cottage', 'dormitory', 'barracks', 'store'],
  anchor: 'wall', hung: false, clearance: { front: 0.5 }, materials: ['timber', 'cloth', 'bronze', 'glass', 'emissive'],
  w: 1.16, d: 0.38, h: 1.72, variants: 1,
  build: function (F) {
    for (const sx of [-0.52, 0.52]) {
      F.box(sx, 0, -0.10, 0.08, 1.70, 0.10, 0, F.col('birchDark'), 'wood');
      F.box(sx, 0, 0, 0.08, 0.06, 0.34, 0, F.col('birchDark'), 'wood');
    }
    F.box(0, 1.56, -0.12, 1.14, 0.12, 0.04, 0, F.col('choletTeal'), 'wood');
    F.box(0, 1.06, -0.12, 1.10, 0.09, 0.04, 0, F.col('birch'), 'wood');
    F.box(0, 0.38, -0.02, 1.06, 0.05, 0.30, 0, F.col('birch'), 'wood');
    /* Three charcoal wax-cloth wet-filter silica respirators on upper pegs; moonglass lamps & potch knives below */
    for (const x of [-0.34, 0, 0.34]) {
      F.rod(x, 1.58, -0.10, x, 1.60, 0.06, 0.012, F.col('brass'), 'bronze');
      F.dome(x, 1.44, 0.03, 0.085, 0.09, 0, F.col('waxCloth'), 'cloth');
      F.cyl(x, 1.42, 0.10, 0.032, 0.035, 0, F.col('brass'), 'bronze');
      F.rod(x, 1.08, -0.10, x, 1.10, 0.07, 0.012, F.col('brass'), 'bronze');
      F.frustum(x, 0.88, 0.05, 0.048, 0.052, 0.14, 0, F.col('moonglass'), 'glass', 8);
      F.cone(x, 0.91, 0.05, 0.022, 0.06, 0, F.col('waxFlame'), 'glow');
      F.box(x, 0.43, 0.02, 0.04, 0.03, 0.22, 0.15, F.col('birchDark'), 'wood');
    }
  }
});

/* 5. glazier_common_timetable — The Timetable of the Train That Never Comes, gilded (0% readable English) */
FURN({
  key: 'glazier_common_timetable', name: 'Gilded Timetable of the Train That Never Comes', culture: 'glazier', tier: 'common',
  type: 'art', setting: 'indoor', rooms: ['hall', 'shrine', 'court', 'study', 'living'], anchor: 'wall',
  clearance: { front: 0.35 }, materials: ['gold', 'ceramic', 'plaster', 'glass'], w: 1.54, d: 0.10, h: 1.14, variants: 1,
  build: function (F) {
    F.box(0, 0.02, -0.02, 1.52, 1.10, 0.05, 0, F.col('choletRose'), 'plaster');
    F.box(0, 0.06, 0.005, 1.42, 1.02, 0.03, 0, F.col('gilt'), 'gold');
    const cBlue = F.css(F.col('orderBlue')), cGilt = F.css(F.col('gilt')), cOpal = F.css(F.col('opalFire')), cRose = F.css(F.col('choletSaffron'));
    F.decal(0, 0.10, 0.023, 1.32, 0.94, 0, 'glazier-timetable-sacred', function (g, W, H) {
      GLAZIER_FX.paintRegister(g, W, H, cBlue, cGilt, cOpal, cRose, 6, 6);
    }, 'ceramic');
    for (const sx of [-0.66, 0.66]) F.ball(sx, 1.04, 0.03, 0.035, F.col('opalFire'), 'glass');
  }
});

/* 6. glazier_court_register_plaque — Order-blue cloisonne enamel Register of the Veins plaque */
FURN({
  key: 'glazier_court_register_plaque', name: 'Order-blue enamel Register of the Veins plaque', culture: 'glazier', tier: 'court',
  type: 'art', setting: 'indoor', rooms: ['hall', 'study', 'court', 'shrine', 'shop'], anchor: 'wall',
  clearance: { front: 0.3 }, materials: ['gold', 'ceramic', 'glass'], w: 0.60, d: 0.10, h: 0.88, variants: 1,
  build: function (F) {
    F.box(0, 0.02, -0.02, 0.58, 0.84, 0.04, 0, F.col('gilt'), 'gold');
    const cBlue = F.css(F.col('orderBlue')), cGilt = F.css(F.col('gilt')), cOpal = F.css(F.col('opalFire')), cTeal = F.css(F.col('choletTeal'));
    F.decal(0, 0.06, 0.003, 0.50, 0.76, 0, 'glazier-vein-register', function (g, W, H) {
      GLAZIER_FX.paintRegister(g, W, H, cBlue, cGilt, cOpal, cTeal, 5, 3);
    }, 'ceramic');
    GLAZIER_FX.wheel8(F, 0, 0.70, 0.012, 0.085, 0.007, F.col('gilt'), 'gold');
  }
});

/* 7. glazier_court_steward_seat — carved whitewashed & gilt steward's stone seat w/ black-opal boss */
FURN({
  key: 'glazier_court_steward_seat', name: 'Whitewashed & gilt loj steward seat', culture: 'glazier', tier: 'court',
  type: 'chair', setting: 'indoor', rooms: ['hall', 'court', 'audience', 'study'], anchor: 'floor',
  clearance: { front: 1.0 }, materials: ['plaster', 'stone', 'gold', 'cloth', 'glass'], w: 0.96, d: 0.78, h: 1.54, variants: 1,
  build: function (F) {
    F.box(0, 0, 0, 0.96, 0.12, 0.78, 0, F.col('sinterStone'), 'stone');
    F.box(0, 0.12, -0.02, 0.84, 0.32, 0.68, 0, F.col('limeWhite'), 'plaster');
    F.pillow(0, 0.48, 0, 0.74, 0.08, 0.60, 0, F.col('peacockSilk'), 'cloth');
    for (const sx of [-0.40, 0.40]) {
      F.box(sx, 0.44, 0, 0.10, 0.24, 0.64, 0, F.col('choletTeal'), 'plaster');
      F.box(sx, 0.68, 0.02, 0.12, 0.04, 0.68, 0, F.col('gilt'), 'gold');
    }
    /* Tiered Potala-battered back crowned with gilded 8-spoke wheel & flashing black-opal boss */
    F.box(0, 0.44, -0.32, 0.82, 0.92, 0.10, 0, F.col('limeWhite'), 'plaster');
    F.box(0, 1.36, -0.32, 0.88, 0.10, 0.14, 0, F.col('choletRose'), 'plaster');
    F.box(0, 1.46, -0.32, 0.92, 0.06, 0.16, 0, F.col('gilt'), 'gold');
    GLAZIER_FX.wheel8(F, 0, 1.04, -0.26, 0.20, 0.010, F.col('gilt'), 'gold');
    F.ell(0, 1.04, -0.25, 0.075, 0.075, 0.035, 0, F.col('blackOpal'), 'glass');
  }
});

/* 8. glazier_common_glass_bench — wet-slicing potch & crystal-opal lens-grinding bench */
FURN({
  key: 'glazier_common_glass_bench', name: 'Wet-wire potch & lens-grinding bench', culture: 'glazier', tier: 'common',
  type: 'workstation', job: 'lampmaking', setting: 'indoor', rooms: ['workshop', 'study', 'shop'], anchor: 'floor',
  clearance: { front: 0.85 }, materials: ['timber', 'bronze', 'ceramic', 'glass', 'stone'], w: 1.72, d: 0.76, h: 1.18, variants: 1,
  build: function (F) {
    for (const sx of [-0.74, 0.74]) {
      for (const sz of [-0.30, 0.30]) F.box(sx, 0, sz, 0.10, 0.76, 0.10, 0, F.col('birchDark'), 'wood');
      F.box(sx, 0.22, 0, 0.08, 0.06, 0.62, 0, F.col('birch'), 'wood');
    }
    F.box(0, 0.76, 0, 1.72, 0.07, 0.76, 0, F.col('birch'), 'wood');
    /* Left wet-lapidary splash pan & brass polishing wheel; right celadon drip-jar & potch-opal slabs */
    F.cyl(-0.42, 0.83, 0.02, 0.24, 0.06, 0, F.col('copperCame'), 'bronze');
    F.cyl(-0.42, 0.89, 0.02, 0.18, 0.025, 0, F.col('brass'), 'bronze');
    F.rod(0.12, 0.83, -0.26, 0.12, 1.14, -0.26, 0.02, F.col('brass'), 'bronze');
    F.lathe(0.12, 0.96, -0.14, [[0.08, 0], [0.11, 0.10], [0.07, 0.20]], 0, F.col('celadon'), 'ceramic', { nu: 14 });
    for (let i = 0; i < 3; i++) {
      F.box(0.48 + i * 0.07, 0.83, 0.04, 0.03, 0.20, 0.26, 0.12, F.col(i % 2 ? 'opalFire' : 'moonglass'), 'glass');
    }
  }
});

/* 9. glazier_common_carpet — Xanadui medallion tea-hall carpet with cholet floor bolsters */
FURN({
  key: 'glazier_common_carpet', name: 'Xanadui tea-hall carpet with bolsters', culture: 'glazier', tier: 'common',
  type: 'rug', setting: 'indoor', rooms: ['hall', 'living', 'cottage', 'bedroom', 'court', 'tavern', 'study'], anchor: 'floor',
  clearance: {}, materials: ['cloth'], w: 2.86, d: 1.92, h: 0.20, variants: 1,
  build: function (F) {
    F.box(0, 0, 0, 2.86, 0.018, 1.92, 0, F.col('choletRose'), 'cloth');
    const cRose = F.css(F.col('choletRose')), cTeal = F.css(F.col('choletTeal')), cSaff = F.css(F.col('choletSaffron')), cInd = F.css(F.col('pangdenIndigo'));
    F.decal(0, 0.020, 0, 2.76, 1.82, -Math.PI / 2, 'glazier-xanadu-carpet', function (g, W, H) {
      /* note: F.decal is vertical plane; for floor rug we keep rich woven border bands via 3D cloth inlays below */
      g.fillStyle = cRose; g.fillRect(0, 0, W, H);
      g.strokeStyle = cSaff; g.strokeRect(12, 12, W - 24, H - 24);
      g.fillStyle = cTeal; g.fillRect(W * 0.2, H * 0.2, W * 0.6, H * 0.6);
      g.fillStyle = cInd; g.beginPath(); g.arc(W * 0.5, H * 0.5, W * 0.16, 0, Math.PI * 2); g.fill();
    }, 'cloth');
    /* True 3D stepped geometric kilim border & 8-lobed medallion on y = 0.018..0.026 + twin bolsters */
    F.box(0, 0.018, 0, 2.52, 0.006, 1.62, 0, F.col('choletSaffron'), 'cloth');
    F.box(0, 0.022, 0, 2.34, 0.006, 1.44, 0, F.col('pangdenIndigo'), 'cloth');
    F.frustum(0, 0.026, 0, 0.52, 0.50, 0.006, 0, F.col('choletTeal'), 'cloth', 8);
    F.bolster(-1.12, 0.11, 0, 1.16, 0.09, Math.PI / 2, F.col('peacockSilk'), 'cloth');
    F.bolster(1.12, 0.11, 0, 1.16, 0.09, Math.PI / 2, F.col('choletSaffron'), 'cloth');
  }
});

/* 10. glazier_common_brass_lantern — pierced Xanadui-brass & moonglass ceiling lantern */
FURN({
  key: 'glazier_common_brass_lantern', name: 'Pierced brass & moonglass hanging lantern', culture: 'glazier', tier: 'common',
  type: 'lamp', setting: 'indoor', rooms: ['hall', 'living', 'shrine', 'tavern', 'study', 'court', 'bedroom'], anchor: 'ceiling',
  clearance: {}, materials: ['bronze', 'gold', 'glass', 'emissive'], w: 0.30, d: 0.30, h: 0.60, variants: 1,
  build: function (F) {
    F.cyl(0, 0.56, 0, 0.06, 0.04, 0, F.col('brass'), 'bronze');
    F.rod(0, 0.40, 0, 0, 0.56, 0, 0.009, F.col('brass'), 'bronze');
    F.dome(0, 0.34, 0, 0.14, 0.07, 0, F.col('gilt'), 'gold');
    F.frustum(0, 0.12, 0, 0.11, 0.13, 0.22, 0, F.col('moonglass'), 'glass', 8);
    F.cyl(0, 0.16, 0, 0.055, 0.12, 0, F.col('moonWarm'), 'glow');
    F.frustum(0, 0.04, 0, 0.03, 0.115, 0.08, 0, F.col('brass'), 'bronze', 8);
    F.ball(0, 0.02, 0, 0.02, F.col('gilt'), 'gold');
  }
});

/* 11. glazier_common_tea_urn — brass charcoal-hearth samovar tea urn (stove/hearth role for Glazier residences!) */
FURN({
  key: 'glazier_common_tea_urn', name: 'Brass charcoal-brazier samovar tea urn', culture: 'glazier', tier: 'common',
  type: 'stove', role: 'hearth', setting: 'indoor', rooms: ['kitchen', 'living', 'cottage', 'tavern', 'hall'], anchor: 'floor',
  clearance: { front: 0.65, left: 0.5, right: 0.5 }, materials: ['stone', 'bronze', 'gold', 'ceramic', 'emissive'],
  w: 0.56, d: 0.56, h: 0.84, variants: 1,
  build: function (F) {
    F.frustum(0, 0, 0, 0.27, 0.25, 0.14, 0, F.col('sinterStone'), 'stone', 8);
    F.cyl(0, 0.14, 0, 0.15, 0.12, 0, F.col('copperCame'), 'bronze');
    F.cyl(0, 0.17, 0, 0.154, 0.05, 0, F.col('waxFlame'), 'glow');
    F.lathe(0, 0.26, 0, [[0.11, 0], [0.21, 0.14], [0.19, 0.34], [0.12, 0.42], [0.15, 0.46]], 0, F.col('brass'), 'bronze', { nu: 20 });
    for (const sx of [-1, 1]) {
      F.tube([[sx * 0.19, 0.46, 0], [sx * 0.25, 0.52, 0], [sx * 0.20, 0.58, 0]], 0.012, F.col('gilt'), 'gold', { seg: 8 });
    }
    F.rod(0, 0.38, 0.18, 0, 0.36, 0.25, 0.016, F.col('gilt'), 'gold');
    F.lathe(0, 0.72, 0, [[0.06, 0], [0.09, 0.05], [0.05, 0.10]], 0, F.col('celadon'), 'ceramic', { nu: 14 });
  }
});

/* 12. glazier_common_cholet_cushion_divan — 0.94x ergonomic cholet-painted box-divan bed */
FURN({
  key: 'glazier_common_cholet_cushion_divan', name: 'Cholet-painted lotus cushion divan bed', culture: 'glazier', tier: 'common',
  type: 'bed', setting: 'indoor', rooms: ['bedroom', 'living', 'cottage'], anchor: 'wall',
  clearance: { front: 0.8 }, materials: ['plaster', 'timber', 'gold', 'cloth'], w: 1.88, d: 0.92, h: 0.82, variants: 1,
  build: function (F) {
    F.box(0, 0, 0, 1.86, 0.34, 0.88, 0, F.col('limeWhite'), 'plaster');
    F.box(0, 0.10, 0.435, 1.72, 0.16, 0.02, 0, F.col('choletTeal'), 'plaster');
    F.box(0, 0, -0.43, 1.88, 0.78, 0.06, 0, F.col('choletRose'), 'plaster');
    F.box(0, 0.76, -0.43, 1.90, 0.05, 0.08, 0, F.col('gilt'), 'gold');
    GLAZIER_FX.wheel8(F, 0, 0.58, -0.39, 0.13, 0.008, F.col('gilt'), 'gold');
    F.box(0, 0.34, 0.02, 1.78, 0.12, 0.82, 0, F.col('pangdenIndigo'), 'cloth');
    for (let i = 0; i < 6; i++) F.box(-0.65 + i * 0.26, 0.462, 0.02, 0.08, 0.008, 0.82, 0, F.col(i % 2 ? 'choletSaffron' : 'choletRose'), 'cloth');
    F.bolster(-0.68, 0.54, 0.02, 0.72, 0.10, Math.PI / 2, F.col('peacockSilk'), 'cloth');
    F.pillow(0.62, 0.52, -0.18, 0.44, 0.09, 0.34, -0.15, F.col('choletSaffron'), 'cloth');
  }
});

/* 13. glazier_common_leaded_moonglass_screen — 3-leaf copper-came leaded potch moonglass folding screen */
FURN({
  key: 'glazier_common_leaded_moonglass_screen', name: 'Three-leaf leaded moonglass folding screen', culture: 'glazier', tier: 'common',
  type: 'screen', setting: 'indoor', rooms: ['living', 'bedroom', 'hall', 'study', 'court', 'shrine'], anchor: 'floor',
  clearance: { front: 0.25, back: 0.25 }, materials: ['timber', 'bronze', 'glass'], w: 1.68, d: 0.22, h: 1.66, variants: 1,
  build: function (F) {
    for (const [lx, lz, ry] of [[-0.54, 0.04, 0.18], [0, -0.04, -0.10], [0.54, 0.04, 0.18]]) {
      F.box(lx, 0, lz, 0.54, 0.36, 0.04, ry, F.col('birchDark'), 'wood');
      F.box(lx, 0.36, lz, 0.50, 1.24, 0.022, ry, F.col('moonglass'), 'glass');
      F.box(lx, 1.60, lz, 0.56, 0.06, 0.05, ry, F.col('copperCame'), 'bronze');
      F.box(lx, 0.98, lz, 0.52, 0.025, 0.035, ry, F.col('copperCame'), 'bronze');
    }
  }
});

/* 14. glazier_court_seeing_mirror_stand — scholar's desk w/ Oidong-backed silvered crystal-opal seeing-mirror */
FURN({
  key: 'glazier_court_seeing_mirror_stand', name: 'Oidong-backed silvered seeing-mirror desk', culture: 'glazier', tier: 'court',
  type: 'desk', setting: 'indoor', rooms: ['study', 'hall', 'court', 'bedroom', 'signals'], anchor: 'wall',
  clearance: { front: 0.85 }, materials: ['timber', 'plaster', 'gold', 'metal', 'ceramic', 'glass'], w: 1.14, d: 0.64, h: 1.38, variants: 1,
  build: function (F) {
    for (const sx of [-0.48, 0.48]) {
      for (const sz of [-0.24, 0.24]) F.box(sx, 0, sz, 0.09, 0.70, 0.09, 0, F.col('birchDark'), 'wood');
    }
    F.box(0, 0.56, 0, 1.06, 0.14, 0.56, 0, F.col('choletTeal'), 'plaster');
    F.box(0, 0.70, 0, 1.14, 0.05, 0.64, 0, F.col('birch'), 'wood');
    /* Tilting silvered seeing-mirror in gilt lotus trunnion stand + Order-blue tablet & moonglass lamp */
    for (const sx of [-0.20, 0.20]) F.rod(sx, 0.75, -0.12, sx, 1.12, -0.12, 0.016, F.col('gilt'), 'gold');
    F.cyl(0, 0.96, -0.12, 0.19, 0.026, 0, F.col('gilt'), 'gold');
    F.ell(0, 1.12, -0.11, 0.18, 0.18, 0.02, 0, F.col('silverMirror'), 'metal');
    F.ell(0, 1.12, -0.13, 0.185, 0.185, 0.015, 0, F.col('orderBlue'), 'ceramic');
    F.box(0.36, 0.75, 0.06, 0.22, 0.02, 0.28, -0.15, F.col('orderBlue'), 'ceramic');
    F.frustum(-0.38, 0.75, 0.08, 0.05, 0.055, 0.16, 0, F.col('moonglass'), 'glass', 8);
  }
});

/* 15. glazier_common_cullet_annealing_chest — ITEM role ('chest') insulated Line-plate & gilt household coffer */
FURN({
  key: 'glazier_common_cullet_annealing_chest', name: 'Lime-insulated Line-plate & gilt coffer', culture: 'glazier', tier: 'common',
  type: 'storage', role: 'chest', setting: 'indoor', rooms: ['bedroom', 'living', 'cottage', 'dormitory', 'store', 'workshop'],
  anchor: 'wall', clearance: { front: 0.75 }, materials: ['plaster', 'metal', 'gold', 'timber'], w: 1.24, d: 0.62, h: 0.72, variants: 1,
  build: function (F) {
    for (const sx of [-0.52, 0.52]) F.box(sx, 0, 0, 0.12, 0.08, 0.58, 0, F.col('birchDark'), 'wood');
    F.box(0, 0.08, 0, 1.18, 0.52, 0.58, 0, F.col('limeWhite'), 'plaster');
    F.box(0, 0.60, 0, 1.24, 0.10, 0.62, 0, F.col('choletTeal'), 'plaster');
    for (const sx of [-0.57, 0.57]) F.box(sx, 0.08, 0.285, 0.05, 0.62, 0.02, 0, F.col('precastDark'), 'metal');
    F.box(0, 0.44, 0.295, 0.16, 0.18, 0.02, 0, F.col('gilt'), 'gold');
    GLAZIER_FX.wheel8(F, 0, 0.36, 0.308, 0.09, 0.007, F.col('gilt'), 'gold');
  }
});

/* 16. glazier_common_opal_pigment_quern — FOOD role ('larder') floor-standing quern & celadon lotus-root larder */
FURN({
  key: 'glazier_common_opal_pigment_quern', name: 'Opaline wet-quern & celadon lotus-root larder', culture: 'glazier', tier: 'common',
  type: 'storage', role: 'larder', setting: 'indoor', rooms: ['kitchen', 'living', 'cottage', 'store', 'workshop', 'tavern'],
  anchor: 'wall', hung: false, clearance: { front: 0.7 }, materials: ['timber', 'stone', 'ceramic', 'wicker', 'food'],
  w: 1.28, d: 0.56, h: 1.54, variants: 1,
  build: function (F) {
    F.box(-0.34, 0, 0, 0.56, 0.42, 0.52, 0, F.col('birchDark'), 'wood');
    F.cyl(-0.34, 0.42, 0, 0.22, 0.10, 0, F.col('sinterStone'), 'stone');
    F.cyl(-0.34, 0.52, 0, 0.21, 0.09, 0, F.col('slate'), 'stone');
    F.rod(-0.20, 0.60, 0, -0.20, 0.82, 0, 0.02, F.col('birch'), 'wood');
    /* Right 3-tier larder rack of celadon pickled lotus-root jars, alecap mushroom baskets & hearth-wax cakes */
    for (const sx of [0.02, 0.58]) {
      for (const sz of [-0.20, 0.20]) F.box(sx, 0, sz, 0.08, 1.52, 0.08, 0, F.col('birchDark'), 'wood');
    }
    for (const y of [0.14, 0.68, 1.18]) F.box(0.30, y, 0, 0.64, 0.04, 0.48, 0, F.col('birch'), 'wood');
    for (const x of [0.16, 0.44]) {
      F.lathe(x, 0.18, 0, [[0.09, 0], [0.12, 0.16], [0.09, 0.30], [0.10, 0.34]], 0, F.col('celadon'), 'ceramic', { nu: 14 });
      F.frustum(x, 0.72, 0, 0.10, 0.13, 0.18, 0, F.col('wicker'), 'wicker', 10);
      F.dome(x, 0.90, 0, 0.10, 0.06, 0, F.col('alecap'), 'food');
      F.cyl(x, 1.22, 0, 0.10, 0.14, 0, F.col('waxCream'), 'food');
    }
  }
});

/* 17. glazier_poor_ring_segment_bunk — 0.94x double-tier bunk framed in a whitewashed precast tunnel ring */
FURN({
  key: 'glazier_poor_ring_segment_bunk', name: 'Precast tunnel-ring gallery bunks', culture: 'glazier', tier: 'poor',
  type: 'bed', role: 'bunk', setting: 'indoor', rooms: ['dormitory', 'barracks', 'bedroom', 'cottage', 'cell'], anchor: 'wall',
  clearance: { front: 0.75 }, materials: ['concrete', 'plaster', 'metal', 'cloth', 'glass'], w: 1.86, d: 0.88, h: 1.66, variants: 1,
  build: function (F) {
    F.box(0, 0, -0.39, 1.84, 1.64, 0.08, 0, F.col('precast'), 'concrete');
    F.box(0, 0.12, -0.345, 1.72, 1.44, 0.02, 0, F.col('limeWhite'), 'plaster');
    for (const sx of [-0.88, 0.88]) {
      for (const sz of [-0.34, 0.38]) F.rod(sx, 0, sz, sx, 1.62, sz, 0.026, F.col('precastDark'), 'metal');
    }
    for (const y of [0.28, 1.04]) {
      F.box(0, y, 0.02, 1.76, 0.05, 0.76, 0, F.col('birchDark'), 'wood');
      F.box(0, y + 0.05, 0.02, 1.70, 0.09, 0.72, 0, F.col('blanketGrey'), 'cloth');
      F.box(0.24, y + 0.14, 0.02, 1.14, 0.03, 0.73, 0, F.col('choletTeal'), 'cloth');
      F.bolster(-0.66, y + 0.18, 0.02, 0.62, 0.08, Math.PI / 2, F.col('choletRose'), 'cloth');
    }
    for (let y = 0.24; y < 1.50; y += 0.28) F.rod(0.62, y, 0.40, 0.86, y, 0.40, 0.014, F.col('brass'), 'bronze');
    F.frustum(-0.88, 1.42, 0.40, 0.04, 0.045, 0.12, 0, F.col('moonglass'), 'glass', 8);
  }
});

/* 18. glazier_court_iridescent_lotus_altar — Potala-battered cholet & gilt shrine altar w/ crystal-opal prism */
FURN({
  key: 'glazier_court_iridescent_lotus_altar', name: 'Iridescent crystal-opal & water-lotus altar', culture: 'glazier', tier: 'court',
  type: 'altar', setting: 'indoor', rooms: ['shrine', 'hall', 'court', 'temple'], anchor: 'wall',
  clearance: { front: 1.0 }, materials: ['plaster', 'gold', 'ceramic', 'glass', 'emissive'], w: 1.38, d: 0.68, h: 1.30, variants: 1,
  build: function (F) {
    F.box(0, 0, 0, 1.36, 0.68, 0.66, 0, F.col('limeWhite'), 'plaster');
    F.box(0, 0.56, 0.325, 1.28, 0.10, 0.02, 0, F.col('choletRose'), 'plaster');
    F.box(0, 0.68, 0, 1.38, 0.06, 0.68, 0, F.col('gilt'), 'gold');
    F.box(0, 0.74, -0.16, 1.12, 0.18, 0.32, 0, F.col('choletTeal'), 'plaster');
    /* Central gilt tuning-fork cradling crystal-opal prism + celadon lotus bowls & wax butter-lamps */
    for (const sx of [-0.08, 0.08]) F.rod(sx, 0.92, -0.16, sx, 1.18, -0.16, 0.014, F.col('gilt'), 'gold');
    F.frustum(0, 1.08, -0.16, 0.09, 0.05, 0.20, 0, F.col('opalFire'), 'glass', 3);
    for (const sx of [-0.42, 0.42]) {
      F.lathe(sx, 0.92, -0.16, [[0.05, 0], [0.09, 0.06], [0.07, 0.10]], 0, F.col('celadon'), 'ceramic', { nu: 14 });
      F.dome(sx, 1.02, -0.16, 0.07, 0.05, 0, F.col('choletRose'), 'cloth');
    }
    for (const x of [-0.34, 0, 0.34]) {
      F.cyl(x, 0.74, 0.16, 0.045, 0.05, 0, F.col('brass'), 'bronze');
      F.cone(x, 0.79, 0.16, 0.022, 0.07, 0, F.col('waxFlame'), 'glow');
    }
  }
});
