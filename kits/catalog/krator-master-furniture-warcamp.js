/* ======================================================================
   krator-master-furniture-warcamp.js — Wave #8 War & War Camps (22 pieces)
   Pan-cultural campaign fortifications, arms storage, field logistics,
   chirurgeon triage, principia command, and siege engines (culture: 'generic').
   HARD RULES:
     - 0 trailing line comments (block comments only).
     - 0 English prose on decals (relief contours, tactical arrows, crossed spears & sunbursts only).
     - All colours resolved from FPAL['generic'] via F.col / F.shade / F.css.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('generic', { palette: Object.assign({
  wcOak: 0x7c5c3e, wcOakDark: 0x4e3824, wcPine: 0xa68458, wcWicker: 0x9c7b48, wcEarth: 0x5c4a36,
  wcIron: 0x36383c, wcSteel: 0x6e7378, wcBronze: 0x9e7838, wcBrass: 0xc49a3e, wcCopper: 0xb46234,
  wcCanvas: 0xcabfa4, wcCrimson: 0x9a2a24, wcOchre: 0xd09b38, wcLeather: 0x5e3e28, wcRope: 0xa89262,
  wcShot: 0x2a2c30, wcBandage: 0xe6e0d2, wcEmber: 0xe86420
}, FPAL['generic'] || {}) });
/* END PALETTE */

/* Pure-iconography sand-relief tactical map painter (0% English). */
function wcFurn_paintTacticalMap(sandCss, earthCss, riverCss, crimsonCss, brassCss, ironCss, variant) {
  return function (ctx, W, H) {
    ctx.fillStyle = sandCss;
    ctx.fillRect(0, 0, W, H);
    const pad = Math.max(4, Math.min(W, H) * 0.06);
    ctx.strokeStyle = earthCss;
    ctx.lineWidth = Math.max(2, Math.min(W, H) * 0.03);
    ctx.strokeRect(pad, pad, W - pad * 2, H - pad * 2);

    /* Topographic elevation contour loops */
    const hills = variant === 0
      ? [[0.28, 0.34, 0.18, 0.13], [0.72, 0.66, 0.20, 0.14]]
      : [[0.32, 0.65, 0.19, 0.13], [0.68, 0.32, 0.17, 0.12]];
    for (let h = 0; h < hills.length; h++) {
      const hx = hills[h][0] * W, hy = hills[h][1] * H, rx = hills[h][2] * W, ry = hills[h][3] * H;
      for (let r = 3; r >= 1; r--) {
        const sc = r / 3;
        ctx.strokeStyle = earthCss;
        ctx.lineWidth = Math.max(1.5, Math.min(W, H) * 0.015);
        ctx.beginPath();
        ctx.ellipse(hx, hy, rx * sc, ry * sc, 0.25 * (h === 0 ? 1 : -1), 0, Math.PI * 2);
        ctx.stroke();
      }
    }

    /* Winding river course and stone bridge ticks */
    ctx.strokeStyle = riverCss;
    ctx.lineWidth = Math.max(4, Math.min(W, H) * 0.045);
    ctx.beginPath();
    ctx.moveTo(pad * 1.2, H * 0.78);
    ctx.bezierCurveTo(W * 0.36, H * 0.62, W * 0.56, H * 0.40, W - pad * 1.2, H * 0.20);
    ctx.stroke();

    /* Ford / bridge chevrons at center */
    ctx.strokeStyle = ironCss;
    ctx.lineWidth = Math.max(2, Math.min(W, H) * 0.022);
    ctx.beginPath();
    ctx.moveTo(W * 0.46, H * 0.44); ctx.lineTo(W * 0.54, H * 0.54);
    ctx.moveTo(W * 0.49, H * 0.41); ctx.lineTo(W * 0.57, H * 0.51);
    ctx.stroke();

    /* Flanking manoeuvre arrows & castra square */
    ctx.strokeStyle = crimsonCss;
    ctx.fillStyle = crimsonCss;
    ctx.lineWidth = Math.max(2.5, Math.min(W, H) * 0.026);
    ctx.strokeRect(W * 0.18, H * 0.58, W * 0.10, H * 0.12);
    ctx.beginPath();
    ctx.moveTo(W * 0.28, H * 0.60);
    ctx.quadraticCurveTo(W * 0.44, H * 0.30, W * 0.62, H * 0.34);
    ctx.stroke();
    ctx.beginPath();
    ctx.moveTo(W * 0.65, H * 0.35);
    ctx.lineTo(W * 0.59, H * 0.30);
    ctx.lineTo(W * 0.60, H * 0.39);
    ctx.closePath();
    ctx.fill();

    /* Brass compass star rose in corner */
    const cx = W * 0.82, cy = H * 0.78, cr = Math.min(W, H) * 0.09;
    ctx.strokeStyle = brassCss;
    ctx.lineWidth = Math.max(1.8, cr * 0.18);
    for (let i = 0; i < 8; i++) {
      const a = (i * Math.PI) / 4;
      const rr = i % 2 === 0 ? cr : cr * 0.58;
      ctx.beginPath();
      ctx.moveTo(cx, cy);
      ctx.lineTo(cx + Math.cos(a) * rr, cy + Math.sin(a) * rr);
      ctx.stroke();
    }
  };
}

/* Pure-iconography cohort vexillum painter: crossed spears, wreath & sunburst (0% English). */
function wcFurn_paintVexillum(fieldCss, goldCss, darkCss, spearCss, variant) {
  return function (ctx, W, H) {
    ctx.fillStyle = fieldCss;
    ctx.fillRect(0, 0, W, H);
    const b = Math.max(4, Math.min(W, H) * 0.065);
    ctx.strokeStyle = goldCss;
    ctx.lineWidth = Math.max(2.5, Math.min(W, H) * 0.038);
    ctx.strokeRect(b, b, W - b * 2, H - b * 2);
    ctx.strokeRect(b * 1.9, b * 1.9, W - b * 3.8, H - b * 3.8);

    const cx = W * 0.5, cy = H * 0.48, R = Math.min(W, H) * 0.27;
    /* Crossed spears behind central sunburst */
    ctx.strokeStyle = spearCss;
    ctx.lineWidth = Math.max(2.5, R * 0.12);
    for (const sg of [-1, 1]) {
      ctx.beginPath();
      ctx.moveTo(cx - sg * R * 1.15, cy + R * 1.18);
      ctx.lineTo(cx + sg * R * 1.15, cy - R * 1.18);
      ctx.stroke();
    }

    /* Laurel /chevron ring + radiant 12-ray cohort sun */
    ctx.strokeStyle = goldCss;
    ctx.lineWidth = Math.max(2.2, R * 0.14);
    ctx.beginPath();
    ctx.arc(cx, cy, R * 0.92, 0, Math.PI * 2);
    ctx.stroke();

    const rays = variant === 0 ? 12 : 8;
    ctx.fillStyle = goldCss;
    for (let i = 0; i < rays; i++) {
      const a = (i * Math.PI * 2) / rays;
      const a1 = a - 0.11, a2 = a + 0.11;
      ctx.beginPath();
      ctx.moveTo(cx + Math.cos(a1) * R * 0.34, cy + Math.sin(a1) * R * 0.34);
      ctx.lineTo(cx + Math.cos(a) * R * 0.78, cy + Math.sin(a) * R * 0.78);
      ctx.lineTo(cx + Math.cos(a2) * R * 0.34, cy + Math.sin(a2) * R * 0.34);
      ctx.closePath();
      ctx.fill();
    }
    ctx.beginPath();
    ctx.arc(cx, cy, R * 0.34, 0, Math.PI * 2);
    ctx.fill();
    ctx.fillStyle = darkCss;
    ctx.beginPath();
    ctx.arc(cx, cy, R * 0.14, 0, Math.PI * 2);
    ctx.fill();
  };
}

/* 1. Sharpened Legionary Vallum Pila-Muralia Palisade Run */
FURN({
  key: 'war_pila_palisade_run', name: 'Legionary Vallum Pila-Muralia Palisade Run',
  culture: 'generic', tier: 'common', type: 'screen',
  setting: 'outdoor', rooms: ['yard'],
  anchor: 'floor', clearance: { front: 0.4, back: 0.4 },
  materials: ['stone', 'timber', 'rope', 'metal'],
  w: 2.60, d: 0.96, h: 1.92, variants: 2, variantNames: ['vallum-berm', 'double-braced'],
  build: function (F) {
    const oak = F.col('wcOak'), oakDk = F.col('wcOakDark'), pine = F.col('wcPine');
    const earth = F.col('wcEarth'), rope = F.col('wcRope'), iron = F.col('wcIron');
    /* Sloped rammed-earth vallum berm with timber revetment toe-board */
    F.frustum(0, 0, 0, 0.46, 0.30, 0.42, 0, earth, 'stone', 4);
    F.box(0, 0, 0, 2.52, 0.36, 0.78, 0, earth, 'stone');
    F.box(0, 0.34, 0, 2.38, 0.12, 0.56, 0, F.shade(earth, 0.08), 'stone');
    F.box(0, 0.02, -0.40, 2.50, 0.26, 0.07, 0, oakDk, 'plank');
    F.box(0, 0.02, 0.40, 2.50, 0.22, 0.07, 0, oakDk, 'plank');

    /* Row of 9 sharpened pila muralia stakes with waisted grip necks & conical points */
    const n = 9;
    for (let i = 0; i < n; i++) {
      const x = -1.08 + i * 0.27;
      const lean = (i % 2 === 0 ? 0.04 : -0.02);
      const topH = 1.54 + (i % 3) * 0.08;
      const wd = i % 2 === 0 ? oak : pine;
      F.lathe(x, 0.28, lean, [
        [0.068, 0], [0.064, 0.52], [0.046, 0.68], [0.064, 0.84], [0.060, topH - 0.26], [0.006, topH]
      ], 0, wd, 'wood', { nu: 8 });
      /* Rope lashing collar at horizontal waling rail */
      F.lathe(x, 1.04, lean, [[0.074, 0], [0.078, 0.045], [0.074, 0.09]], 0, rope, 'rope', { nu: 8 });
    }
    /* Horizontal waling rail & iron spike washers */
    F.box(0, 1.05, -0.08, 2.42, 0.09, 0.07, 0, oakDk, 'plank');
    F.box(0, 0.62, -0.08, 2.40, 0.08, 0.06, 0, oakDk, 'plank');
    for (const sx of [-0.90, 0, 0.90]) {
      F.beam(sx, 1.06, -0.10, sx, 0.16, -0.42, 0.08, 0.08, oakDk, 'wood');
      F.cyl(sx, 1.06, 0.02, 0.024, 0.03, 0, iron, 'metal');
    }
    if (F.variant === 1) {
      /* Forward inclined fraise storm-stakes jutting toward +Z */
      for (const fx of [-0.81, -0.27, 0.27, 0.81]) {
        F.beam(fx, 0.42, 0.06, fx, 0.88, 0.44, 0.065, 0.065, pine, 'wood');
        F.cone(fx, 0.84, 0.43, 0.036, 0.09, 0, iron, 'metal');
      }
    }
  }
});

/* 2. Timber Castra Clavicula Watch-Lintel & Double Palisade Gate */
FURN({
  key: 'war_castra_clavicula_gate', name: 'Castra Clavicula Timber Watch-Gate',
  culture: 'generic', tier: 'common', type: 'screen',
  setting: 'outdoor', rooms: ['yard'],
  anchor: 'floor', clearance: { front: 0.8, back: 0.8 },
  materials: ['timber', 'stone', 'metal', 'rope'],
  w: 3.10, d: 1.16, h: 3.05, variants: 2, variantNames: ['barred-closed', 'ajar-watch'],
  build: function (F) {
    const oak = F.col('wcOak'), oakDk = F.col('wcOakDark'), pine = F.col('wcPine');
    const iron = F.col('wcIron'), earth = F.col('wcEarth'), rope = F.col('wcRope');
    /* Flanking earth-packed timber gate bastions & main posts */
    for (const sx of [-1, 1]) {
      F.box(sx * 1.18, 0, 0, 0.66, 0.42, 1.06, 0, earth, 'stone');
      F.box(sx * 0.96, 0, 0, 0.24, 2.68, 0.24, 0, oakDk, 'wood');
      F.box(sx * 1.34, 0, 0, 0.20, 2.56, 0.20, 0, oakDk, 'wood');
      /* Braced palisade cheek stakes */
      for (const dz of [-0.34, 0.34]) {
        F.lathe(sx * 1.16, 0.36, dz, [[0.062, 0], [0.058, 1.56], [0.008, 1.84]], 0, oak, 'wood', { nu: 8 });
      }
      F.beam(sx * 0.96, 1.92, 0, sx * 0.62, 2.38, 0, 0.11, 0.11, oakDk, 'wood');
      F.beam(sx * 0.96, 1.20, 0, sx * 0.96, 0.38, -0.50, 0.11, 0.11, oakDk, 'wood');
      F.beam(sx * 0.96, 1.20, 0, sx * 0.96, 0.38, 0.50, 0.11, 0.11, oakDk, 'wood');
      /* Iron hinge pintles */
      for (const hy of [0.46, 1.66]) {
        F.box(sx * 0.88, hy, 0.08, 0.18, 0.07, 0.09, 0, iron, 'metal');
      }
    }

    /* Overhead watch-walk lintel, planked gallery & crenellated breastwork */
    F.box(0, 2.36, 0, 3.04, 0.18, 0.88, 0, oakDk, 'plank');
    F.box(0, 2.54, 0, 2.94, 0.06, 0.82, 0, pine, 'plank');
    for (let k = -3; k <= 3; k++) {
      const mx = k * 0.40;
      const mh = k % 2 === 0 ? 0.44 : 0.24;
      F.box(mx, 2.58, 0.38, 0.32, mh, 0.07, 0, oak, 'plank');
      F.lathe(mx, 2.58 + mh, 0.38, [[0.042, 0], [0.008, 0.06]], 0, pine, 'wood', { nu: 6 });
    }
    F.box(0, 2.58, -0.38, 2.86, 0.32, 0.06, 0, oakDk, 'plank');
    F.lathe(-1.34, 2.56, 0, [[0.06, 0], [0.07, 0.08], [0.02, 0.16]], 0, rope, 'rope', { nu: 8 });
    F.lathe(1.34, 2.56, 0, [[0.06, 0], [0.07, 0.08], [0.02, 0.16]], 0, rope, 'rope', { nu: 8 });

    /* Iron-strapped double timber gate leaves */
    for (const sx of [-1, 1]) {
      const yaw = F.variant === 1 ? sx * 0.34 : 0;
      const gx = sx * 0.43 + (F.variant === 1 ? sx * 0.05 : 0);
      const gz = F.variant === 1 ? -0.14 : 0.02;
      F.box(gx, 0.08, gz, 0.82, 2.08, 0.09, yaw, oak, 'plank');
      for (const sy of [0.46, 1.08, 1.66]) {
        F.box(gx, sy, gz, 0.84, 0.065, 0.115, yaw, iron, 'metal');
      }
      /* Studded iron bosses */
      for (const bx of [-0.24, 0, 0.24]) {
        F.ball(gx + bx * Math.cos(yaw), 1.11, gz + 0.06, 0.022, iron, 'metal');
      }
    }
    if (F.variant === 0) {
      /* Heavy oak draw-bar seated in iron brackets across closed gate */
      F.box(0, 1.04, -0.09, 1.96, 0.11, 0.10, 0, oakDk, 'wood');
    }
  }
});

/* 3. Cylindrical Woven-Wicker Sapper Earth Gabion */
FURN({
  key: 'war_wicker_earth_gabion', name: 'Woven-Wicker Sapper Earth Gabion',
  culture: 'generic', tier: 'common', type: 'storage',
  setting: 'outdoor', rooms: ['yard'],
  anchor: 'floor', clearance: { front: 0.35, back: 0.35 },
  materials: ['wicker', 'timber', 'stone', 'rope'],
  w: 0.98, d: 0.98, h: 1.24, variants: 2, variantNames: ['tall-sapper', 'stout-parapet'],
  build: function (F) {
    const wicker = F.col('wcWicker'), oak = F.col('wcOakDark'), earth = F.col('wcEarth'), rope = F.col('wcRope');
    const R = F.variant === 0 ? 0.42 : 0.46;
    const H = F.variant === 0 ? 1.06 : 0.94;
    /* Woven osier basket cylinder with slight bulge & braided rim */
    F.lathe(0, 0, 0, [
      [R * 0.96, 0], [R * 1.02, H * 0.28], [R * 1.04, H * 0.58], [R * 1.00, H * 0.88], [R * 0.95, H]
    ], 0, wicker, 'wicker', { nu: 18, lobes: { n: 9, amp: 0.025 } });
    /* Three heavy twisted-osier wale hoops */
    for (const yf of [0.06, 0.50, 0.94]) {
      const yr = H * yf;
      F.lathe(0, yr, 0, [[R * 1.03, 0], [R * 1.07, 0.032], [R * 1.03, 0.064]], 0, rope, 'rope', { nu: 18 });
    }
    /* Nine driven vertical sapper stakes projecting above basket lip */
    const stakes = 9;
    for (let i = 0; i < stakes; i++) {
      const a = (i * F.TAU) / stakes;
      const sx = Math.cos(a) * (R * 0.97), sz = Math.sin(a) * (R * 0.97);
      F.lathe(sx, 0, sz, [
        [0.026, 0], [0.024, H + 0.08], [0.005, H + 0.18]
      ], 0, oak, 'wood', { nu: 6 });
    }
    /* Domed rammed-earth & turf fill crowning the gabion */
    F.lathe(0, H - 0.08, 0, [
      [R * 0.92, 0], [R * 0.84, 0.08], [R * 0.54, 0.15], [0, 0.18]
    ], 0, earth, 'stone', { nu: 14 });
  }
});

/* 4. Choked-and-Lashed Sapper Brushwood Ditch Fascine on Trestles */
FURN({
  key: 'war_bound_brush_fascine', name: 'Bound Sapper Brushwood Ditch Fascine',
  culture: 'generic', tier: 'common', type: 'stack',
  setting: 'outdoor', rooms: ['yard'],
  anchor: 'floor', clearance: { front: 0.4, back: 0.4 },
  materials: ['timber', 'bark', 'rope'],
  w: 2.36, d: 0.86, h: 0.92, variants: 2, variantNames: ['trestle-cradle', 'triple-pyramid'],
  build: function (F) {
    const oak = F.col('wcOak'), oakDk = F.col('wcOakDark'), wicker = F.col('wcWicker'), rope = F.col('wcRope');
    function drawBundle(cy, cz, len, rad) {
      /* Dense core + outer ring of cut brushwood poles along X */
      F.bolster(0, cy, cz, len, rad * 0.82, 0, wicker, 'bark', { gather: 0.86 });
      const rods = 10;
      for (let i = 0; i < rods; i++) {
        const a = (i * F.TAU) / rods;
        const dy = Math.sin(a) * rad * 0.78, dz = Math.cos(a) * rad * 0.78;
        const c = i % 2 === 0 ? oak : wicker;
        F.rod(-len * 0.49, cy + dy, cz + dz, len * 0.49, cy + dy * 0.94, cz + dz * 0.94, rad * 0.24, c, 'bark');
      }
      /* Five choked withe/rope gad bindings */
      for (const xf of [-0.38, -0.19, 0, 0.19, 0.38]) {
        const bx = len * xf;
        const ring = [];
        for (let k = 0; k <= 12; k++) {
          const th = (k * F.TAU) / 12;
          ring.push([bx, cy + Math.sin(th) * rad * 0.98, cz + Math.cos(th) * rad * 0.98]);
        }
        F.tube(ring, 0.018, rope, 'rope', { seg: 6 });
      }
    }

    if (F.variant === 0) {
      /* Two crossed sapper X-trestles holding a heavy bound fascine + choking lever */
      for (const tx of [-0.74, 0.74]) {
        F.beam(tx, 0, -0.34, tx, 0.74, 0.28, 0.075, 0.075, oakDk, 'wood');
        F.beam(tx, 0, 0.34, tx, 0.74, -0.28, 0.075, 0.075, oakDk, 'wood');
        F.cyl(tx, 0.36, 0, 0.045, 0.05, 0, rope, 'rope');
      }
      F.rod(-0.82, 0.18, 0, 0.82, 0.18, 0, 0.032, oakDk, 'wood');
      drawBundle(0.58, 0, 2.24, 0.24);
      /* Sapper's choking lever & mallet resting below */
      F.rod(-0.48, 0.04, 0.26, 0.56, 0.04, 0.18, 0.024, oak, 'wood');
    } else {
      /* Ground skids supporting a 3-bundle pyramid of sapper fascines */
      for (const sx of [-0.78, 0.78]) F.box(sx, 0, 0, 0.12, 0.08, 0.78, 0, oakDk, 'wood');
      drawBundle(0.28, -0.20, 2.22, 0.21);
      drawBundle(0.28, 0.20, 2.22, 0.21);
      drawBundle(0.64, 0, 2.18, 0.21);
    }
  }
});

/* 5. Heavy Sloped Oak Wheeled Siege Mantlet w/ Shuttered Firing Slit */
FURN({
  key: 'war_wheeled_plank_mantlet', name: 'Wheeled Oak Plank Siege Mantlet',
  culture: 'generic', tier: 'common', type: 'screen',
  setting: 'both', rooms: ['armoury', 'guard', 'yard'],
  anchor: 'floor', clearance: { front: 0.6, back: 0.7 },
  materials: ['timber', 'metal', 'hide', 'rope'],
  w: 1.92, d: 1.28, h: 1.94, variants: 2, variantNames: ['shutter-raised', 'raw-hide-faced'],
  build: function (F) {
    const oak = F.col('wcOak'), oakDk = F.col('wcOakDark'), pine = F.col('wcPine');
    const iron = F.col('wcIron'), leather = F.col('wcLeather'), rope = F.col('wcRope');
    /* Heavy axle beam & twin iron-tyred solid oak siege wheels */
    const wheelY = 0.28, axleZ = 0.18;
    F.rod(-0.88, wheelY, axleZ, 0.88, wheelY, axleZ, 0.042, oakDk, 'wood');
    for (const sx of [-0.82, 0.82]) {
      const tirePts = [];
      for (let k = 0; k <= 16; k++) {
        const a = (k * F.TAU) / 16;
        tirePts.push([sx, wheelY + Math.sin(a) * 0.25, axleZ + Math.cos(a) * 0.25]);
      }
      F.tube(tirePts, 0.028, iron, 'metal', { seg: 8 });
      F.box(sx, wheelY - 0.22, axleZ - 0.22, 0.07, 0.44, 0.44, 0, oak, 'plank');
      F.rod(sx - 0.06, wheelY, axleZ, sx + 0.06, wheelY, axleZ, 0.068, iron, 'metal');
    }

    /* Rear timber prop-struts & push-bar frame */
    for (const sx of [-0.66, 0.66]) {
      F.beam(sx, 0.28, axleZ, sx, 0.04, -0.56, 0.085, 0.085, oakDk, 'wood');
      F.beam(sx, 1.38, -0.06, sx, 0.06, -0.56, 0.085, 0.085, oakDk, 'wood');
    }
    F.rod(-0.72, 0.92, -0.34, 0.72, 0.92, -0.34, 0.034, pine, 'wood');

    /* Sloped heavy oak plank shield wall (leaning back from +Z base to top) with central embrasure */
    for (let p = 0; p < 7; p++) {
      const t = p / 6;
      const py = 0.20 + p * 0.23;
      const pz = 0.44 - t * 0.46;
      if (p === 4) {
        /* Split plank around central firing slit */
        F.box(-0.56, py, pz, 0.62, 0.23, 0.09, 0, oak, 'plank');
        F.box(0.56, py, pz, 0.62, 0.23, 0.09, 0, oak, 'plank');
      } else {
        F.box(0, py, pz, 1.74, 0.23, 0.09, 0, p % 2 === 0 ? oak : F.shade(oak, -0.08), 'plank');
      }
    }
    /* Iron edge-straps & wet-hide facing on variant 1 */
    for (const sx of [-0.78, 0.78]) {
      F.beam(sx, 0.22, 0.48, sx, 1.84, -0.02, 0.07, 0.04, iron, 'metal');
    }
    if (F.variant === 1) {
      F.beam(0, 0.24, 0.49, 0, 1.06, 0.24, 1.56, 0.03, leather, 'hide');
    }
    /* Hinged iron-bound vision/firing shutter above embrasure */
    const shOut = F.variant === 0 ? 0.16 : 0.04;
    F.beam(0, 1.36, 0.16, 0, 1.14, 0.18 + shOut, 0.52, 0.045, iron, 'metal');
    F.rod(0, 1.16, 0.20 + shOut, 0, 1.34, 0.34, 0.012, rope, 'rope');
  }
});

/* 6. Hexagonal-Axle Iron-Shod Spiked Chevaux-de-Frise */
FURN({
  key: 'war_spiked_chevaux_de_frise', name: 'Spiked Anti-Cavalry Chevaux-de-Frise',
  culture: 'generic', tier: 'common', type: 'screen',
  setting: 'outdoor', rooms: ['yard'],
  anchor: 'floor', clearance: { front: 0.45, back: 0.45 },
  materials: ['timber', 'metal', 'rope'],
  w: 2.38, d: 1.24, h: 1.18, variants: 2, variantNames: ['iron-shod-oak', 'chained-heavy'],
  build: function (F) {
    const oak = F.col('wcOakDark'), pine = F.col('wcPine'), iron = F.col('wcIron'), steel = F.col('wcSteel'), rope = F.col('wcRope');
    const beamY = 0.58;
    /* Heavy central timber axle with iron end-hoops & tow rings */
    F.rod(-1.08, beamY, 0, 1.08, beamY, 0, 0.11, oak, 'wood');
    for (const sx of [-1.04, 0, 1.04]) {
      F.rod(sx - 0.03, beamY, 0, sx + 0.03, beamY, 0, 0.122, iron, 'metal');
    }
    for (const sx of [-1.12, 1.12]) {
      const ring = [];
      for (let k = 0; k <= 10; k++) {
        const a = (k * F.TAU) / 10;
        ring.push([sx, beamY + Math.sin(a) * 0.06, Math.cos(a) * 0.06]);
      }
      F.tube(ring, 0.015, iron, 'metal', { seg: 6 });
    }

    /* Alternating crossed anti-cavalry ash spears piercing the axle at ±45 deg */
    const pairs = F.variant === 0 ? 6 : 7;
    const span = 1.84;
    for (let i = 0; i < pairs; i++) {
      const x = -span * 0.5 + (span * i) / (pairs - 1);
      for (const dir of [-1, 1]) {
        const dy = 0.54, dz = dir * 0.56;
        /* Wooden shaft piercing from ground-foot (-dy, -dz) to upper point (+dy, +dz) */
        F.rod(x, beamY - dy, -dz, x, beamY + dy * 0.86, dz * 0.86, 0.028, pine, 'wood');
        /* Forged steel leaf-spearhead at upper end & iron shoe at foot */
        F.rod(x, beamY + dy * 0.82, dz * 0.82, x, beamY + dy * 0.98, dz * 0.98, 0.016, steel, 'metal');
        F.rod(x, beamY - dy * 0.98, -dz * 0.98, x, beamY - dy * 0.84, -dz * 0.84, 0.032, iron, 'metal');
      }
      F.rod(x - 0.02, beamY, 0, x + 0.02, beamY, 0, 0.118, rope, 'rope');
    }
  }
});

/* 7. Sapper Caltrop Crate Spilling Forged 4-Point Iron Caltrops */
FURN({
  key: 'war_iron_caltrop_scatter', name: 'Sapper Crate and Spilled Iron Caltrops',
  culture: 'generic', tier: 'common', type: 'supply',
  setting: 'both', rooms: ['armoury', 'magazine', 'yard'],
  anchor: 'floor', clearance: { front: 0.35 },
  materials: ['timber', 'metal', 'rope', 'cloth'],
  w: 1.18, d: 1.22, h: 0.52, variants: 2, variantNames: ['spilled-crate', 'canvas-sack-spill'],
  build: function (F) {
    const oak = F.col('wcOak'), pine = F.col('wcPine'), iron = F.col('wcIron');
    const steel = F.col('wcSteel'), rope = F.col('wcRope'), canvas = F.col('wcCanvas');

    /* Helper: true tetrahedral 4-spike forged caltrop resting on 3 legs with 1 spike straight up */
    function caltrop(cx, cz, sc, yaw) {
      const centerH = 0.055 * sc;
      F.ball(cx, centerH, cz, 0.024 * sc, iron, 'metal');
      F.cone(cx, centerH, cz, 0.018 * sc, 0.095 * sc, 0, steel, 'metal');
      for (let k = 0; k < 3; k++) {
        const a = yaw + (k * F.TAU) / 3;
        F.rod(cx, centerH, cz, cx + Math.cos(a) * 0.075 * sc, 0.008, cz + Math.sin(a) * 0.075 * sc, 0.011 * sc, iron, 'metal');
      }
    }

    if (F.variant === 0) {
      /* Tilted iron-bound sapper chest at rear (-X, -Z) with open lid */
      F.box(-0.22, 0, -0.14, 0.58, 0.34, 0.44, -0.18, oak, 'plank');
      F.box(-0.22, 0.32, -0.34, 0.58, 0.05, 0.42, -0.18, pine, 'plank');
      for (const dx of [-0.24, 0.24]) {
        F.box(-0.22 + dx, 0, -0.14, 0.05, 0.35, 0.46, -0.18, iron, 'metal');
      }
      F.rod(-0.48, 0.20, -0.14, -0.54, 0.16, -0.14, 0.014, rope, 'rope');
      /* Mound inside crate */
      F.pillow(-0.22, 0.22, -0.14, 0.46, 0.14, 0.34, -0.18, canvas, 'cloth', { puff: 0.5 });
    } else {
      /* Heavy corded canvas sapper sack slumped open */
      F.pillow(-0.24, 0.18, -0.14, 0.54, 0.32, 0.44, 0.22, canvas, 'cloth', { puff: 0.75 });
      F.lathe(-0.24, 0.30, -0.14, [[0.14, 0], [0.09, 0.05], [0.13, 0.11]], 0, rope, 'rope', { nu: 12 });
    }

    /* Deterministic scatter of 9 heavy anti-mount/anti-walker caltrops across front fan */
    const pts = [
      [0.14, -0.06, 1.15, 0.2], [0.34, 0.08, 1.25, 1.1], [0.02, 0.18, 1.10, 2.0],
      [0.24, 0.28, 1.20, 0.7], [-0.18, 0.26, 1.05, 1.6], [0.42, -0.18, 1.12, 2.5],
      [-0.38, 0.22, 1.08, 0.4], [0.12, 0.36, 1.18, 1.9], [0.44, 0.24, 1.06, 2.9]
    ];
    for (let i = 0; i < pts.length; i++) {
      caltrop(pts[i][0], pts[i][1], pts[i][2], pts[i][3]);
    }
  }
});

/* 8. Heavy A-Frame Camp Arms Rack Holding 6 Pikes & 4 Brass-Banded Muskets */
FURN({
  key: 'war_pike_and_musket_rack', name: 'Campaign Pike and Musket A-Frame Rack',
  culture: 'generic', tier: 'common', type: 'weapon', role: 'weapon_rack',
  setting: 'both', rooms: ['barracks', 'armoury', 'guard', 'hall'],
  anchor: 'floor', clearance: { front: 0.55, back: 0.45 },
  materials: ['timber', 'metal', 'bronze', 'hide'],
  w: 1.88, d: 0.78, h: 2.26, variants: 2, variantNames: ['pike-and-musket', 'full-pike-stand'],
  build: function (F) {
    const oak = F.col('wcOak'), oakDk = F.col('wcOakDark'), pine = F.col('wcPine');
    const iron = F.col('wcIron'), steel = F.col('wcSteel'), brass = F.col('wcBrass'), leather = F.col('wcLeather');
    /* Heavy campaign A-frame trestle cheeks & butt-trough */
    for (const sx of [-0.82, 0.82]) {
      F.box(sx, 0, 0, 0.10, 0.08, 0.72, 0, oakDk, 'wood');
      F.beam(sx, 0.06, -0.30, sx, 1.52, -0.04, 0.08, 0.08, oakDk, 'wood');
      F.beam(sx, 0.06, 0.30, sx, 1.52, 0.04, 0.08, 0.08, oakDk, 'wood');
    }
    F.box(0, 0.06, 0, 1.72, 0.09, 0.48, 0, oak, 'plank');
    F.box(0, 0.14, 0.21, 1.70, 0.08, 0.05, 0, oakDk, 'plank');
    F.box(0, 0.14, -0.21, 1.70, 0.08, 0.05, 0, oakDk, 'plank');
    /* Notched upper rest bars with leather barrel-pads */
    F.box(0, 1.28, 0.08, 1.74, 0.08, 0.07, 0, oak, 'plank');
    F.box(0, 1.44, -0.06, 1.74, 0.08, 0.07, 0, oak, 'plank');
    F.box(0, 1.35, 0.08, 1.56, 0.025, 0.075, 0, leather, 'hide');

    /* 6 steel-tipped ash pikes along rear rail (-Z side) */
    for (let i = 0; i < 6; i++) {
      const px = -0.65 + i * 0.26;
      F.rod(px, 0.10, -0.14, px, 2.02, -0.05, 0.018, pine, 'wood');
      F.lathe(px, 1.98, -0.05, [
        [0.022, 0], [0.016, 0.06], [0.028, 0.12], [0.014, 0.20], [0.003, 0.26]
      ], 0, steel, 'metal', { nu: 8 });
      F.cyl(px, 0.10, -0.14, 0.021, 0.07, 0, iron, 'metal');
    }

    /* 4 brass-banded flintlock/matchlock muskets leaning on front rail (+Z side) */
    for (let j = 0; j < 4; j++) {
      const mx = -0.54 + j * 0.36;
      if (F.variant === 0) {
        /* Carved walnut buttstock, steel barrel & 3 brass barrel bands */
        F.beam(mx, 0.11, 0.17, mx, 0.56, 0.13, 0.055, 0.11, oakDk, 'wood');
        F.rod(mx, 0.44, 0.13, mx, 1.58, 0.06, 0.017, iron, 'metal');
        F.box(mx + 0.025, 0.54, 0.13, 0.02, 0.09, 0.05, 0, brass, 'bronze');
        for (const by of [0.76, 1.06, 1.38]) {
          const bz = 0.13 - ((by - 0.44) / 1.14) * 0.07;
          F.cyl(mx, by, bz, 0.021, 0.028, 0, brass, 'bronze');
        }
      } else {
        /* Shorter halberd / partisan rank on front side for variant 1 */
        F.rod(mx, 0.10, 0.15, mx, 1.88, 0.06, 0.019, oak, 'wood');
        F.box(mx, 1.72, 0.06, 0.14, 0.16, 0.02, 0, steel, 'metal');
        F.cone(mx, 1.88, 0.06, 0.024, 0.18, 0, steel, 'metal');
      }
    }
  }
});

/* 9. Cruciform Campaign Armour Stand Bearing Cuirass, Tassets, Crested Helm & Shield */
FURN({
  key: 'war_camp_armour_stand', name: 'Campaign Cuirass, Crested Helm and Shield Stand',
  culture: 'generic', tier: 'common', type: 'weapon', role: 'armour_stand',
  setting: 'both', rooms: ['barracks', 'armoury', 'guard', 'bedroom'],
  anchor: 'floor', clearance: { front: 0.55 },
  materials: ['timber', 'metal', 'bronze', 'cloth', 'hide'],
  w: 0.92, d: 0.96, h: 1.84, variants: 2, variantNames: ['crimson-crest', 'ochre-crest'],
  build: function (F) {
    const oakDk = F.col('wcOakDark'), oak = F.col('wcOak'), steel = F.col('wcSteel');
    const iron = F.col('wcIron'), brass = F.col('wcBrass'), leather = F.col('wcLeather');
    const crest = F.variant === 0 ? F.col('wcCrimson') : F.col('wcOchre');

    /* Cross-footed campaign timber base, mortised braces & upright post */
    F.box(0, 0, 0, 0.72, 0.08, 0.14, 0, oakDk, 'wood');
    F.box(0, 0, 0, 0.14, 0.08, 0.68, 0, oakDk, 'wood');
    F.lathe(0, 0.08, 0, [[0.09, 0], [0.055, 0.12], [0.046, 1.48], [0.06, 1.54]], 0, oak, 'wood', { nu: 10 });
    F.box(0, 1.26, 0, 0.64, 0.08, 0.09, 0, oakDk, 'wood');

    /* Leather pteruges / arming doublet skirt + hinged steel tassets */
    F.lathe(0, 0.76, 0, [[0.20, 0], [0.18, 0.18], [0.15, 0.24]], 0, leather, 'hide', { nu: 12 });
    for (const sx of [-0.12, 0.12]) {
      F.beam(sx, 0.98, 0.14, sx * 1.15, 0.78, 0.17, 0.16, 0.03, steel, 'metal');
    }

    /* Sculpted steel breast-and-back cuirass with peascod breast ridge & pauldrons */
    F.lathe(0, 0.96, 0, [
      [0.15, 0], [0.19, 0.10], [0.22, 0.26], [0.18, 0.40], [0.11, 0.45]
    ], 0, steel, 'metal', { nu: 14 });
    F.lathe(0, 0.95, 0, [[0.165, 0], [0.175, 0.035], [0.16, 0.06]], 0, brass, 'bronze', { nu: 14 });
    for (const sx of [-0.26, 0.26]) {
      F.dome(sx, 1.24, 0, 0.12, 0.14, 0, steel, 'metal');
      F.cyl(sx, 1.22, 0, 0.124, 0.028, 0, brass, 'bronze');
    }

    /* Crested campaign galea / burgonet helm on top post */
    F.lathe(0, 1.48, 0, [
      [0.125, 0], [0.132, 0.08], [0.118, 0.18], [0.065, 0.24], [0, 0.26]
    ], 0, steel, 'metal', { nu: 14 });
    F.box(0, 1.50, 0.12, 0.18, 0.03, 0.08, 0, brass, 'bronze');
    /* Transverse/fore-and-aft horsehair crest */
    F.tube([
      [0, 1.66, -0.14], [0, 1.81, -0.04], [0, 1.83, 0.06], [0, 1.72, 0.14]
    ], 0.045, crest, 'cloth', { seg: 8 });

    /* Bossed round shield slung at the front foot of the post */
    F.beam(0.12, 0.06, 0.28, 0.08, 0.68, 0.16, 0.54, 0.04, oak, 'plank');
    F.ball(0.10, 0.37, 0.25, 0.085, brass, 'bronze');
    F.ball(0.10, 0.37, 0.23, 0.25, crest, 'cloth');
  }
});

/* 10. Non-Sparking Copper-Hooped Gunpowder Kegs on Pegged Oak Skids Under Oiled Canvas */
FURN({
  key: 'war_powder_keg_magazine_tent_rack', name: 'Copper-Hooped Magazine Powder Keg Rack',
  culture: 'generic', tier: 'common', type: 'storage', role: 'barrel',
  setting: 'both', rooms: ['magazine', 'armoury', 'store'],
  anchor: 'floor', clearance: { front: 0.55 },
  materials: ['timber', 'bronze', 'cloth', 'rope'],
  w: 1.76, d: 0.94, h: 1.22, variants: 2, variantNames: ['canvas-draped', 'open-double-tier'],
  build: function (F) {
    const oak = F.col('wcOak'), oakDk = F.col('wcOakDark'), copper = F.col('wcCopper');
    const canvas = F.col('wcCanvas'), crimson = F.col('wcCrimson'), rope = F.col('wcRope');

    /* Pegged oak magazine skid-rack (zero iron nails — wooden treenails & copper hoops only) */
    for (const sz of [-0.28, 0.28]) {
      F.box(0, 0, sz, 1.66, 0.12, 0.11, 0, oakDk, 'wood');
    }
    for (const sx of [-0.74, 0, 0.74]) {
      F.box(sx, 0, 0, 0.12, 0.22, 0.78, 0, oakDk, 'wood');
    }

    function powderKeg(cx, cy, rMid, len) {
      /* Horizontal coopered oak keg along Z with non-sparking copper hoops */
      const pts = [];
      const steps = 6;
      for (let i = 0; i <= steps; i++) {
        const z = -len * 0.5 + (len * i) / steps;
        pts.push([cx, cy, z]);
      }
      F.tube(pts, (t) => rMid * (0.84 + 0.16 * Math.sin(t * Math.PI)), oak, 'wood', { seg: 14 });
      F.cyl(cx, cy - rMid * 0.76, -len * 0.48, 0.02, 0.02, 0, oakDk, 'wood');
      /* End heads & four non-sparking copper hoops */
      for (const sz of [-0.47, 0.47]) {
        F.box(cx, cy - rMid * 0.58, len * sz, rMid * 1.16, rMid * 1.16, 0.04, 0, oakDk, 'plank');
      }
      for (const hz of [-0.36, -0.14, 0.14, 0.36]) {
        const ring = [];
        const hr = rMid * (0.86 + 0.15 * Math.cos((hz / 0.5) * 1.3));
        for (let k = 0; k <= 14; k++) {
          const a = (k * F.TAU) / 14;
          ring.push([cx + Math.cos(a) * hr, cy + Math.sin(a) * hr, len * hz]);
        }
        F.tube(ring, 0.014, copper, 'bronze', { seg: 6 });
      }
      /* Red hazard cloth bung-patch on top */
      F.cyl(cx, cy + rMid - 0.01, 0, 0.042, 0.03, 0, crimson, 'cloth');
    }

    /* Bottom row of 3 powder kegs + upper row of 2 kegs */
    for (const kx of [-0.52, 0, 0.52]) powderKeg(kx, 0.42, 0.23, 0.68);
    for (const kx of [-0.26, 0.26]) powderKeg(kx, 0.82, 0.22, 0.66);

    if (F.variant === 0) {
      /* Damp-proof oiled-canvas tarpaulin draped across upper kegs & tied down with hemp cord */
      F.pillow(0, 1.02, -0.04, 1.34, 0.26, 0.78, 0, canvas, 'cloth', { puff: 0.45, side: 0.35 });
      for (const tx of [-0.62, 0.62]) {
        F.rod(tx, 0.96, 0.34, tx * 1.12, 0.14, 0.36, 0.012, rope, 'rope');
        F.rod(tx, 0.96, -0.36, tx * 1.12, 0.14, -0.36, 0.012, rope, 'rope');
      }
    } else {
      /* Copper powder-measure funnel & wooden mallet resting on front skid */
      F.lathe(0.66, 0.22, 0.24, [[0.018, 0], [0.065, 0.11], [0.070, 0.14]], 0, copper, 'bronze', { nu: 12 });
    }
  }
});

/* 11. Brass-Garlanded 14-Ball Cast-Iron Shot Pyramid & Bound Wadding Tub */
FURN({
  key: 'war_cast_shot_pyramid', name: 'Brass-Garlanded Cannonball Pyramid and Wadding Tub',
  culture: 'generic', tier: 'common', type: 'stack', role: 'crates',
  setting: 'both', rooms: ['magazine', 'armoury', 'yard'],
  anchor: 'floor', clearance: { front: 0.4 },
  materials: ['metal', 'bronze', 'timber', 'rope', 'cloth'],
  w: 1.36, d: 0.88, h: 0.68, variants: 2, variantNames: ['brass-monkey-garland', 'heavy-siege-calibre'],
  build: function (F) {
    const shot = F.col('wcShot'), brass = F.col('wcBrass'), oak = F.col('wcOak');
    const oakDk = F.col('wcOakDark'), rope = F.col('wcRope'), tow = F.col('wcCanvas');

    /* Brass "monkey" garland base frame on left (-0.24, 0) holding 9+4+1 = 14 iron roundshot */
    const cx = -0.24, cz = 0, R = F.variant === 0 ? 0.105 : 0.112;
    const pitch = R * 2.02;
    F.box(cx, 0, cz, pitch * 3.15, 0.06, pitch * 3.15, 0, oakDk, 'wood');
    F.box(cx, 0.055, cz, pitch * 2.95, 0.045, pitch * 2.95, 0, brass, 'bronze');

    /* Tier 1: 3x3 = 9 balls */
    const y1 = 0.06 + R;
    for (let ix = -1; ix <= 1; ix++) {
      for (let iz = -1; iz <= 1; iz++) {
        F.ball(cx + ix * pitch, y1, cz + iz * pitch, R, shot, 'metal');
      }
    }
    /* Tier 2: 2x2 = 4 balls */
    const y2 = y1 + R * Math.SQRT2;
    for (const sx of [-0.5, 0.5]) {
      for (const sz of [-0.5, 0.5]) {
        F.ball(cx + sx * pitch, y2, cz + sz * pitch, R, shot, 'metal');
      }
    }
    /* Tier 3: 1 apex ball */
    const y3 = y2 + R * Math.SQRT2;
    F.ball(cx, y3, cz, R, shot, 'metal');

    /* Coopered oak rope-wad & tow tub on right (+0.38, 0) */
    const tx = 0.38;
    F.lathe(tx, 0, 0, [
      [0.21, 0], [0.24, 0.18], [0.25, 0.38], [0.23, 0.42]
    ], 0, oak, 'wood', { nu: 14 });
    for (const hy of [0.08, 0.31]) {
      F.lathe(tx, hy, 0, [[0.248, 0], [0.256, 0.024], [0.248, 0.048]], 0, rope, 'rope', { nu: 14 });
    }
    /* Coiled hemp cannon-wadding & tow rings heaped in tub */
    F.pillow(tx, 0.42, 0, 0.36, 0.14, 0.36, 0, tow, 'cloth', { puff: 0.7 });
    F.lathe(tx, 0.46, 0, [[0.14, 0], [0.16, 0.05], [0.09, 0.09]], 0, rope, 'rope', { nu: 12 });
  }
});

/* 12. Tripod Wicker-and-Leather Campaign Quiver Barrel Bristling w/ Fletched War-Arrows */
FURN({
  key: 'war_fletched_arrow_sheaf_stand', name: 'Campaign Tripod Arrow and Bolt Sheaf Stand',
  culture: 'generic', tier: 'common', type: 'weapon',
  setting: 'both', rooms: ['armoury', 'guard', 'barracks'],
  anchor: 'floor', clearance: { front: 0.4 },
  materials: ['wicker', 'hide', 'timber', 'metal', 'cloth', 'rope'],
  w: 1.00, d: 0.96, h: 1.34, variants: 2, variantNames: ['crimson-fletched', 'ochre-quarrels'],
  build: function (F) {
    const wicker = F.col('wcWicker'), leather = F.col('wcLeather'), oakDk = F.col('wcOakDark');
    const pine = F.col('wcPine'), steel = F.col('wcSteel'), rope = F.col('wcRope');
    const fletch = F.variant === 0 ? F.col('wcCrimson') : F.col('wcOchre');

    /* Splayed 3-legged ash campaign tripod & rope lashing ring */
    for (let i = 0; i < 3; i++) {
      const a = (i * F.TAU) / 3 + 0.3;
      F.beam(Math.cos(a) * 0.36, 0, Math.sin(a) * 0.36, Math.cos(a) * 0.15, 0.78, Math.sin(a) * 0.15, 0.055, 0.055, oakDk, 'wood');
    }
    F.lathe(0, 0.48, 0, [[0.23, 0], [0.25, 0.04], [0.23, 0.08]], 0, rope, 'rope', { nu: 14 });

    /* Woven wicker & cuir-bouilli leather sheaf drum suspended in tripod */
    F.lathe(0, 0.24, 0, [
      [0.16, 0], [0.19, 0.18], [0.21, 0.54], [0.22, 0.68]
    ], 0, wicker, 'wicker', { nu: 14 });
    F.lathe(0, 0.22, 0, [[0.165, 0], [0.185, 0.12]], 0, leather, 'hide', { nu: 14 });
    F.lathe(0, 0.84, 0, [[0.215, 0], [0.232, 0.05], [0.218, 0.09]], 0, leather, 'hide', { nu: 14 });

    /* 15 bristling war-arrows (fletching up at y=1.18..1.30, steel bodkins in barrel + spare bundle beside) */
    for (let i = 0; i < 13; i++) {
      const r = i === 0 ? 0 : (i < 6 ? 0.075 : 0.145);
      const a = i * 1.15;
      const bx = Math.cos(a) * r, bz = Math.sin(a) * r;
      const tx = bx * 1.45, tz = bz * 1.45;
      const topY = 1.18 + (i % 3) * 0.045;
      F.rod(bx, 0.38, bz, tx, topY, tz, 0.008, pine, 'wood');
      /* Three-vane goose/dyed fletching near nock */
      F.box(tx, topY - 0.13, tz, 0.032, 0.10, 0.008, a, fletch, 'cloth');
      F.box(tx, topY - 0.13, tz, 0.008, 0.10, 0.032, a, F.col('wcBandage'), 'cloth');
    }
    /* Bound spare sheaf resting against tripod leg with visible steel broadheads */
    F.bolster(0.24, 0.14, 0.18, 0.54, 0.065, 0.45, rope, 'rope');
    for (const dx of [-0.03, 0, 0.03]) {
      F.cone(0.46, 0.12, 0.08 + dx, 0.018, 0.07, 0, steel, 'metal');
    }
  }
});

/* 13. Revered Hammered-Copper Regimental Kazan Soup Cauldron on Iron Tripod Over Embers */
FURN({
  key: 'war_janissary_kazan_cauldron', name: 'Regimental Copper Kazan Tripod Cauldron',
  culture: 'generic', tier: 'common', type: 'stove', role: 'hearth',
  setting: 'both', rooms: ['kitchen', 'hall', 'barracks', 'yard'],
  anchor: 'floor', clearance: { front: 0.65, back: 0.65 },
  materials: ['stone', 'timber', 'metal', 'bronze', 'emissive', 'food'],
  w: 1.48, d: 1.48, h: 1.78, variants: 2, variantNames: ['simmering-stew', 'march-slung-poles'],
  build: function (F) {
    const stone = F.col('wcEarth'), oakDk = F.col('wcOakDark'), iron = F.col('wcIron');
    const copper = F.col('wcCopper'), brass = F.col('wcBrass'), ember = F.col('wcEmber');

    /* Field-stone kerb ring, charred split billets & glowing coal bed + live PointLight */
    const stones = 10;
    for (let i = 0; i < stones; i++) {
      const a = (i * F.TAU) / stones;
      F.blob(Math.cos(a) * 0.44, 0.08, Math.sin(a) * 0.44, 0.13, 0.14, a, stone, 'stone');
    }
    F.lathe(0, 0, 0, [[0.38, 0], [0.34, 0.08], [0, 0.12]], 0, F.shade(oakDk, -0.3), 'stone', { nu: 12 });
    for (let b = 0; b < 4; b++) {
      const a = (b * Math.PI) / 4 + 0.2;
      F.rod(Math.cos(a) * -0.28, 0.07, Math.sin(a) * -0.28, Math.cos(a) * 0.28, 0.14, Math.sin(a) * 0.28, 0.036, oakDk, 'wood');
    }
    F.dome(0, 0.08, 0, 0.24, 0.11, 0, ember, 'glow');
    F.lamp(0, 0.26, 0, 0.85, 6);

    /* Tall forged-iron 3-leg campaign tripod & S-hook suspension chain */
    for (let i = 0; i < 3; i++) {
      const a = (i * F.TAU) / 3 + 0.52;
      F.rod(Math.cos(a) * 0.64, 0, Math.sin(a) * 0.64, 0, 1.68, 0, 0.026, iron, 'metal');
    }
    F.lathe(0, 1.62, 0, [[0, 0], [0.065, 0], [0.075, 0.05], [0.04, 0.12], [0, 0.13]], 0, brass, 'bronze', { nu: 10 });
    F.rod(0, 0.96, 0, 0, 1.64, 0, 0.016, iron, 'metal');

    /* Revered hammered-copper regimental kazan cauldron with flared rim & twin drop-ring handles */
    F.lathe(0, 0.36, 0, [
      [0, 0], [0.12, 0], [0.34, 0.08], [0.42, 0.26], [0.39, 0.48], [0.45, 0.56], [0.42, 0.58], [0.38, 0.55], [0.36, 0.46], [0, 0.46]
    ], 0, copper, 'bronze', { nu: 18, flute: { n: 12, amp: 0.018, sharp: 2 } });
    /* Simmering golden mutton-and-barley pottage surface + long brass ladle */
    F.cyl(0, 0.84, 0, 0.37, 0.04, 0, F.col('wcOchre'), 'food');
    F.rod(0.08, 0.86, 0.04, 0.36, 1.18, 0.22, 0.014, brass, 'bronze');
    for (const sx of [-0.44, 0.44]) {
      const ring = [];
      for (let k = 0; k <= 12; k++) {
        const a = (k * F.TAU) / 12;
        ring.push([sx, 0.78 + Math.sin(a) * 0.075, Math.cos(a) * 0.075]);
      }
      F.tube(ring, 0.014, brass, 'bronze', { seg: 6 });
    }
    if (F.variant === 1) {
      /* Twin ash carrying-poles resting beside tripod for march honors */
      F.rod(-0.68, 0.06, -0.52, 0.68, 0.06, -0.52, 0.030, F.col('wcPine'), 'wood');
    }
  }
});

/* 14. Ration Hardtack Biscuit Crates, Salt-Pork Barrel & Corded Grain Sacks */
FURN({
  key: 'war_ration_hardtack_crate_stack', name: 'Campaign Hardtack Crates, Salt-Pork Cask and Grain Sacks',
  culture: 'generic', tier: 'common', type: 'storage', role: 'larder',
  setting: 'both', rooms: ['kitchen', 'store', 'barracks', 'magazine'],
  anchor: 'floor', clearance: { front: 0.45 },
  materials: ['timber', 'cloth', 'rope', 'metal', 'food'],
  w: 1.64, d: 1.04, h: 1.14, variants: 2, variantNames: ['open-biscuit-issue', 'corded-convoy-stack'],
  build: function (F) {
    const oak = F.col('wcOak'), oakDk = F.col('wcOakDark'), pine = F.col('wcPine');
    const canvas = F.col('wcCanvas'), rope = F.col('wcRope'), iron = F.col('wcIron'), ochre = F.col('wcOchre');

    /* Low slatted oak dunnage pallet keeping stores dry off camp mud */
    F.box(0, 0, 0, 1.54, 0.07, 0.94, 0, oakDk, 'plank');

    /* Left: stacked stenciled-icon pine biscuit crates (lower closed + upper open showing scored bucellatum) */
    F.box(-0.42, 0.07, -0.06, 0.62, 0.42, 0.52, 0.05, pine, 'plank');
    for (const dx of [-0.28, 0.28]) F.box(-0.42 + dx, 0.07, -0.06, 0.05, 0.43, 0.54, 0.05, oakDk, 'wood');
    /* Pure icon ration emblem (wheat-sheaf / crossed loaves bars, 0 English) */
    F.decal(-0.42, 0.16, 0.215, 0.34, 0.24, 0.05, 'warcamp_ration_icon_v' + F.variant, function (ctx, W, H) {
      ctx.fillStyle = F.css(pine);
      ctx.fillRect(0, 0, W, H);
      ctx.strokeStyle = F.css(oakDk);
      ctx.lineWidth = Math.max(2, W * 0.05);
      ctx.strokeRect(4, 4, W - 8, H - 8);
      ctx.fillStyle = F.css(F.col('wcCrimson'));
      for (let k = -1; k <= 1; k++) {
        ctx.beginPath();
        ctx.ellipse(W * 0.5 + k * W * 0.18, H * 0.5, W * 0.08, H * 0.28, k * 0.28, 0, Math.PI * 2);
        ctx.fill();
      }
    }, 'wood');

    if (F.variant === 0) {
      /* Open upper hardtack box filled with golden twice-baked ration biscuits */
      F.box(-0.40, 0.49, -0.08, 0.56, 0.28, 0.46, -0.06, pine, 'plank');
      for (let r = -1; r <= 1; r++) {
        for (let c = -1; c <= 1; c++) {
          F.cyl(-0.40 + c * 0.14, 0.74, -0.08 + r * 0.12, 0.058, 0.04, 0, ochre, 'food');
        }
      }
    } else {
      F.box(-0.40, 0.49, -0.08, 0.56, 0.38, 0.46, -0.08, pine, 'plank');
      F.rod(-0.69, 0.68, -0.08, -0.11, 0.68, -0.08, 0.016, rope, 'rope');
    }

    /* Right rear: coopered salt-pork / vinegar-posca barrel with iron hoops */
    F.lathe(0.38, 0.07, -0.14, [
      [0.22, 0], [0.27, 0.26], [0.28, 0.54], [0.23, 0.82], [0.24, 0.86]
    ], 0, oak, 'wood', { nu: 16 });
    for (const hy of [0.16, 0.44, 0.76]) {
      F.lathe(0.38, hy, -0.14, [[0.275, 0], [0.282, 0.026], [0.275, 0.05]], 0, iron, 'metal', { nu: 16 });
    }
    F.cyl(0.38, 0.91, -0.14, 0.22, 0.03, 0, pine, 'plank');

    /* Right front: two plump corded grain & pulse sacks */
    F.pillow(0.28, 0.24, 0.24, 0.52, 0.30, 0.38, 0.18, canvas, 'cloth', { puff: 0.72 });
    F.pillow(0.30, 0.48, 0.22, 0.48, 0.26, 0.34, -0.14, F.shade(canvas, -0.06), 'cloth', { puff: 0.72 });
    F.lathe(0.30, 0.58, 0.22, [[0.09, 0], [0.06, 0.04], [0.10, 0.10]], 0, rope, 'rope', { nu: 10 });
  }
});

/* 15. Contubernium Twin Campaign Folding Rope-Cots w/ Rolled Blankets & Kit-Packs */
FURN({
  key: 'war_contubernium_bedroll_row', name: 'Contubernium Twin Campaign Rope-Cots and Kit-Packs',
  culture: 'generic', tier: 'common', type: 'bed', role: 'bunk',
  setting: 'indoor', rooms: ['barracks', 'dormitory', 'bedroom'],
  anchor: 'floor', clearance: { front: 0.5, left: 0.35, right: 0.35 },
  materials: ['timber', 'cloth', 'rope', 'hide', 'bronze', 'emissive'],
  w: 1.96, d: 1.88, h: 0.68, variants: 2, variantNames: ['legion-crimson-wool', 'campaign-ochre-drab'],
  build: function (F) {
    const oak = F.col('wcOak'), oakDk = F.col('wcOakDark'), canvas = F.col('wcCanvas');
    const rope = F.col('wcRope'), leather = F.col('wcLeather'), brass = F.col('wcBrass');
    const wool = F.variant === 0 ? F.col('wcCrimson') : F.col('wcOchre');

    /* Two side-by-side contubernium folding X-legged rope-and-canvas cots along Z */
    for (const cx of [-0.54, 0.54]) {
      /* Three pairs of crossed ash scissor legs along the cot length */
      for (const lz of [-0.72, 0, 0.72]) {
        F.beam(cx - 0.34, 0, lz, cx + 0.34, 0.42, lz, 0.048, 0.048, oakDk, 'wood');
        F.beam(cx + 0.34, 0, lz, cx - 0.34, 0.42, lz, 0.048, 0.048, oakDk, 'wood');
        F.cyl(cx, 0.20, lz, 0.022, 0.06, 0, brass, 'bronze');
      }
      /* Side and end spreader poles framing the rope-laced canvas deck */
      for (const sx of [-0.35, 0.35]) {
        F.rod(cx + sx, 0.42, -0.88, cx + sx, 0.42, 0.88, 0.028, oak, 'wood');
      }
      for (const ez of [-0.82, 0.82]) {
        F.rod(cx - 0.35, 0.41, ez, cx + 0.35, 0.41, ez, 0.024, oakDk, 'wood');
      }
      /* Stretched canvas deck w/ visible side rope-lacing loops */
      F.pillow(cx, 0.43, 0, 0.64, 0.055, 1.62, 0, canvas, 'cloth', { puff: 0.25, side: 0.4 });
      for (const rz of [-0.56, -0.28, 0, 0.28, 0.56]) {
        for (const sx of [-0.335, 0.335]) {
          F.cyl(cx + sx, 0.425, rz, 0.016, 0.032, 0, rope, 'rope');
        }
      }
      /* Folded campaign wool blanket w/ woven border bands + linen head bolster */
      F.pillow(cx, 0.475, 0.16, 0.62, 0.075, 1.08, 0, wool, 'cloth', { puff: 0.36, side: 0.4 });
      const stripeCol = F.variant === 0 ? F.col('wcOchre') : F.col('wcCrimson');
      for (const sz of [-0.22, 0.50]) {
        F.box(cx, 0.508, sz, 0.58, 0.012, 0.065, 0, stripeCol, 'cloth');
        F.box(cx, 0.510, sz, 0.58, 0.012, 0.022, 0, F.col('wcBandage'), 'cloth');
      }
      F.bolster(cx, 0.53, -0.64, 0.56, 0.095, 0, F.col('wcBandage'), 'cloth');
      /* Rolled spare cloak strapped at foot of cot (+Z) */
      F.bolster(cx, 0.52, 0.72, 0.54, 0.085, 0, F.shade(wool, -0.18), 'cloth');
      for (const bx of [-0.16, 0.16]) {
        F.cyl(cx + bx, 0.51, 0.72, 0.092, 0.025, 0, leather, 'hide');
      }
    }
    /* Between cots: soldier's leather sarcina pack, brass mess-tin, & low oak camp table w/ brass tent lantern */
    F.pillow(0, 0.16, 0.58, 0.28, 0.28, 0.34, 0.08, leather, 'hide', { puff: 0.45, side: 0.6 });
    F.cyl(0, 0.02, 0.22, 0.085, 0.12, 0, brass, 'bronze');
    F.box(0, 0.26, -0.52, 0.28, 0.032, 0.32, 0, oak, 'wood');
    for (const lx of [-0.10, 0.10]) {
      for (const lz of [-0.64, -0.40]) {
        F.rod(lx, 0, lz, lx, 0.26, lz, 0.018, oakDk, 'wood');
      }
    }
    F.cyl(0, 0.276, -0.52, 0.065, 0.03, 0, brass, 'bronze');
    F.cyl(0, 0.306, -0.52, 0.048, 0.11, 0, F.col('wcEmber'), 'glow');
    F.cone(0, 0.416, -0.52, 0.075, 0.045, 0, brass, 'bronze');
  }
});

/* 16. Chirurgeon Triage Pole-Stretcher on Trestles w/ Clean Linen Bolster & Brass Basin Stand */
FURN({
  key: 'war_chirurgeon_cot_and_stretcher', name: 'Chirurgeon Triage Stretcher Cot and Brass Basin Stand',
  culture: 'generic', tier: 'common', type: 'bed',
  setting: 'both', rooms: ['clinic', 'barracks', 'dormitory'],
  anchor: 'floor', clearance: { front: 0.6, right: 0.5 },
  materials: ['timber', 'cloth', 'bronze', 'ceramic', 'hide'],
  w: 1.44, d: 2.12, h: 0.94, variants: 2, variantNames: ['dressed-triage-cot', 'folded-field-litter'],
  build: function (F) {
    const oak = F.col('wcOak'), oakDk = F.col('wcOakDark'), linen = F.col('wcBandage');
    const canvas = F.col('wcCanvas'), brass = F.col('wcBrass'), crimson = F.col('wcCrimson'), leather = F.col('wcLeather');

    /* Left (-0.20): removable ash pole-stretcher resting on two campaign saw-horse trestles */
    const sx = -0.20;
    for (const tz of [-0.66, 0.66]) {
      F.box(sx, 0.50, tz, 0.74, 0.07, 0.09, 0, oakDk, 'wood');
      for (const lx of [-0.30, 0.30]) {
        F.beam(sx + lx, 0.52, tz, sx + lx * 1.12, 0, tz - 0.18, 0.055, 0.055, oakDk, 'wood');
        F.beam(sx + lx, 0.52, tz, sx + lx * 1.12, 0, tz + 0.18, 0.055, 0.055, oakDk, 'wood');
      }
    }
    /* Long ash litter carry-poles with turned grip handles extending fore & aft */
    for (const px of [-0.34, 0.34]) {
      F.rod(sx + px, 0.59, -1.02, sx + px, 0.59, 1.02, 0.026, oak, 'wood');
      for (const pz of [-0.98, 0.98]) {
        F.cyl(sx + px, 0.565, pz, 0.032, 0.05, 0, leather, 'hide');
      }
    }
    /* Bleached linen triage sheet, head bolster & folded bandage rolls */
    F.pillow(sx, 0.61, 0, 0.66, 0.07, 1.72, 0, canvas, 'cloth', { puff: 0.3 });
    F.pillow(sx, 0.66, 0.04, 0.62, 0.06, 1.48, 0, linen, 'cloth', { puff: 0.35 });
    F.bolster(sx, 0.73, -0.68, 0.54, 0.10, 0, linen, 'cloth');
    if (F.variant === 0) {
      F.box(sx, 0.695, 0.24, 0.58, 0.022, 0.18, 0, crimson, 'cloth');
    }

    /* Right (+0.44, -0.28): wrought tripod surgical stand holding hammered-brass washbasin, salve jar & linen rolls */
    const bx = 0.44, bz = -0.28;
    for (let i = 0; i < 3; i++) {
      const a = (i * F.TAU) / 3 + 0.2;
      F.beam(bx + Math.cos(a) * 0.22, 0, bz + Math.sin(a) * 0.22, bx + Math.cos(a) * 0.16, 0.76, bz + Math.sin(a) * 0.16, 0.032, 0.032, oakDk, 'wood');
    }
    /* Lower shelf with ceramic salve pot & coiled clean linen bandages */
    F.cyl(bx, 0.34, bz, 0.17, 0.03, 0, oak, 'plank');
    F.lathe(bx - 0.05, 0.37, bz, [[0.045, 0], [0.058, 0.07], [0.038, 0.13], [0.044, 0.15]], 0, linen, 'ceramic', { nu: 12 });
    F.cyl(bx + 0.06, 0.37, bz + 0.03, 0.042, 0.08, 0, linen, 'cloth');
    /* Upper hammered-brass chirurgeon's ablution & instrument basin */
    F.lathe(bx, 0.74, bz, [
      [0.08, 0], [0.19, 0.05], [0.22, 0.13], [0.24, 0.15], [0.20, 0.15], [0.14, 0.06]
    ], 0, brass, 'bronze', { nu: 16, double: true });
  }
});

/* 17. Principia Campaign Trestle Table w/ Sand-Relief Tactical Map, Chart Board & Faction Blocks */
FURN({
  key: 'war_principia_command_map_table', name: 'Principia Tactical Sand-Relief Command Map Table',
  culture: 'generic', tier: 'court', type: 'table',
  setting: 'indoor', rooms: ['war_room', 'hall', 'study', 'audience'],
  anchor: 'floor', clearance: { front: 0.7, left: 0.5, right: 0.5 },
  materials: ['timber', 'stone', 'bronze', 'metal', 'cloth'],
  w: 2.08, d: 1.18, h: 1.32, variants: 2, variantNames: ['river-ford-theater', 'mountain-pass-siege'],
  build: function (F) {
    const oak = F.col('wcOak'), oakDk = F.col('wcOakDark'), pine = F.col('wcPine');
    const sand = F.col('wcCanvas'), earth = F.col('wcEarth'), brass = F.col('wcBrass');
    const crimson = F.col('wcCrimson'), ochre = F.col('wcOchre'), iron = F.col('wcIron');

    /* Heavy mortised campaign trestle legs & pegged stretcher beam */
    for (const sx of [-0.78, 0.78]) {
      F.box(sx, 0, 0, 0.14, 0.08, 0.94, 0, oakDk, 'wood');
      F.beam(sx, 0.06, -0.36, sx, 0.74, -0.10, 0.095, 0.095, oakDk, 'wood');
      F.beam(sx, 0.06, 0.36, sx, 0.74, 0.10, 0.095, 0.095, oakDk, 'wood');
    }
    F.box(0, 0.28, 0, 1.72, 0.08, 0.10, 0, oakDk, 'wood');

    /* Coffered oak sand-table tray & brass corner brackets */
    F.box(0, 0.74, 0.04, 1.98, 0.08, 1.02, 0, oak, 'plank');
    for (const sz of [-0.44, 0.52]) F.box(0, 0.82, sz, 1.98, 0.06, 0.06, 0, oakDk, 'wood');
    for (const sx of [-0.96, 0.96]) F.box(sx, 0.82, 0.04, 0.06, 0.06, 0.92, 0, oakDk, 'wood');
    for (const sx of [-0.96, 0.96]) {
      for (const sz of [-0.44, 0.52]) {
        F.box(sx, 0.75, sz, 0.09, 0.13, 0.09, 0, brass, 'bronze');
      }
    }

    /* Sculpted 3D sand-table terrain bed, contoured hills, fort miniature & unit blocks */
    F.box(0, 0.82, 0.04, 1.84, 0.03, 0.88, 0, sand, 'stone');
    const h1x = F.variant === 0 ? -0.46 : -0.38, h2x = F.variant === 0 ? 0.44 : 0.36;
    F.lathe(h1x, 0.85, -0.08, [[0.26, 0], [0.19, 0.04], [0.10, 0.08], [0, 0.10]], 0, earth, 'stone', { nu: 12 });
    F.lathe(h2x, 0.85, 0.18, [[0.24, 0], [0.16, 0.04], [0.08, 0.07], [0, 0.09]], 0, earth, 'stone', { nu: 12 });
    /* Miniature walled citadel & flanking cohort blocks */
    F.box(h2x, 0.91, 0.18, 0.14, 0.05, 0.14, 0.3, sand, 'stone');
    const units = [
      [-0.22, 0.18, 0.25, crimson], [-0.08, 0.22, 0.18, crimson], [0.08, 0.16, 0.10, crimson],
      [0.24, -0.06, -0.35, ochre], [0.36, -0.14, -0.28, ochre], [-0.58, 0.28, 0.05, iron]
    ];
    for (let i = 0; i < units.length; i++) {
      const u = units[i];
      F.box(u[0], 0.85, u[1], 0.085, 0.032, 0.045, u[2], u[3], 'wood');
    }
    /* Brass dividers caliper & rolled dispatch scroll on table corner */
    F.rod(-0.74, 0.855, 0.34, -0.62, 0.94, 0.26, 0.008, brass, 'bronze');
    F.rod(-0.52, 0.855, 0.34, -0.62, 0.94, 0.26, 0.008, brass, 'bronze');
    F.bolster(0.74, 0.875, 0.32, 0.26, 0.028, 0.4, sand, 'cloth');

    /* Rear upright campaign theater-chart frame with pure-iconography tactical decal */
    for (const sx of [-0.62, 0.62]) {
      F.box(sx, 0.82, -0.45, 0.06, 0.48, 0.06, 0, oakDk, 'wood');
    }
    F.box(0, 0.86, -0.45, 1.22, 0.42, 0.04, 0, pine, 'plank');
    F.decal(0, 0.89, -0.427, 1.12, 0.36, 0, 'warcamp_tactical_map_v' + F.variant,
      wcFurn_paintTacticalMap(
        F.css(sand), F.css(earth), F.css(iron),
        F.css(crimson), F.css(brass), F.css(oakDk), F.variant
      ), 'cloth');
  }
});

/* 18. Weighted Stone-and-Bronze Socket Holding Crimson-and-Gold Cohort Vexillum */
FURN({
  key: 'war_cohort_vexillum_stand', name: 'Cohort Vexillum Standard and Bronze Socket Stand',
  culture: 'generic', tier: 'court', type: 'banner',
  setting: 'both', rooms: ['war_room', 'hall', 'guard', 'audience', 'barracks'],
  anchor: 'floor', clearance: { front: 0.45 },
  materials: ['stone', 'bronze', 'gold', 'timber', 'cloth'],
  w: 0.84, d: 0.64, h: 2.52, variants: 2, variantNames: ['crimson-legion-sun', 'ochre-cohort-spears'],
  build: function (F) {
    const stone = F.col('wcEarth'), bronze = F.col('wcBronze'), brass = F.col('wcBrass');
    const oakDk = F.col('wcOakDark');
    const field = F.variant === 0 ? F.col('wcCrimson') : F.col('wcOchre');
    const trim = F.variant === 0 ? brass : F.col('wcCrimson');

    /* Weighted stepped stone plinth & cast-bronze socket collar */
    F.frustum(0, 0, 0, 0.28, 0.23, 0.16, 0, stone, 'stone', 8);
    F.lathe(0, 0.16, 0, [
      [0.18, 0], [0.14, 0.06], [0.09, 0.16], [0.055, 0.24]
    ], 0, bronze, 'bronze', { nu: 14 });

    /* Brass-shod standard pole & 3 Honour phalerae medallions along upper shaft */
    F.rod(0, 0.22, 0, 0, 2.30, 0, 0.022, oakDk, 'wood');
    for (const py of [0.82, 1.04, 1.26]) {
      F.cyl(0, py, 0, 0.030, 0.035, 0, bronze, 'bronze');
      F.ball(0, py + 0.018, 0.032, 0.042, brass, 'gold');
    }

    /* Transverse crossbar at y = 2.16 m with bronze acorn terminals & suspension cords */
    F.rod(-0.38, 2.16, 0, 0.38, 2.16, 0, 0.016, bronze, 'bronze');
    for (const sx of [-0.39, 0.39]) {
      F.ball(sx, 2.16, 0, 0.028, brass, 'gold');
      F.rod(sx * 0.82, 2.16, 0, 0, 2.28, 0, 0.008, brass, 'gold');
    }

    /* Hanging crimson/ochre cohort vexillum cloth (hem y = 1.44 m >= 1.1 m!) + double-sided emblem decal */
    F.box(0, 1.44, 0, 0.64, 0.70, 0.022, 0, field, 'cloth');
    const painter = wcFurn_paintVexillum(F.css(field), F.css(brass), F.css(oakDk), F.css(F.col('wcBandage')), F.variant);
    F.decal(0, 1.46, 0.014, 0.60, 0.66, 0, 'warcamp_vexillum_front_v' + F.variant, painter, 'cloth');
    F.decal(0, 1.46, -0.014, 0.60, 0.66, Math.PI, 'warcamp_vexillum_back_v' + F.variant, painter, 'cloth');

    /* Gold bullion lower fringe tassels along hem (y = 1.36..1.44 m) */
    for (let k = -4; k <= 4; k++) {
      F.cyl(k * 0.068, 1.36, 0, 0.014, 0.08, 0, trim, 'gold');
    }

    /* Cast-bronze spread-winged aquila / radiant sun finial at apex (y = 2.28..2.50 m) */
    F.lathe(0, 2.28, 0, [[0.038, 0], [0.024, 0.05], [0.048, 0.10], [0.018, 0.18]], 0, brass, 'gold', { nu: 12 });
    for (const sx of [-1, 1]) {
      F.tube([
        [0, 2.36, 0], [sx * 0.09, 2.42, 0], [sx * 0.17, 2.49, 0]
      ], (t) => 0.024 - 0.010 * t, brass, 'gold', { seg: 6 });
    }
  }
});

/* 19. Lathe-Turned Cast-Bronze Field Culverin on Spoked Oak Gun-Carriage */
FURN({
  key: 'war_bronze_field_culverin', name: 'Cast-Bronze Field Culverin on Spoked Gun-Carriage',
  culture: 'generic', tier: 'court', type: 'weapon',
  setting: 'outdoor', rooms: ['yard'],
  anchor: 'floor', clearance: { front: 0.9, back: 0.8 },
  materials: ['bronze', 'timber', 'metal', 'cloth'],
  w: 1.54, d: 2.64, h: 1.18, variants: 2, variantNames: ['bright-bronze-barrel', 'patinated-campaign-gun'],
  build: function (F) {
    const oak = F.col('wcOak'), oakDk = F.col('wcOakDark'), iron = F.col('wcIron');
    const bronze = F.variant === 0 ? F.col('wcBrass') : F.col('wcBronze');
    const fleece = F.col('wcBandage');

    /* Spoked oak artillery wheels (radius 0.50 m, centered at y = 0.50, z = 0.24) */
    const wy = 0.50, wz = 0.24, wr = 0.48;
    F.rod(-0.72, wy, wz, 0.72, wy, wz, 0.048, oakDk, 'wood');
    for (const sx of [-0.64, 0.64]) {
      const rim = [], tire = [];
      for (let k = 0; k <= 20; k++) {
        const a = (k * F.TAU) / 20;
        rim.push([sx, wy + Math.sin(a) * (wr - 0.045), wz + Math.cos(a) * (wr - 0.045)]);
        tire.push([sx, wy + Math.sin(a) * wr, wz + Math.cos(a) * wr]);
      }
      F.tube(rim, 0.038, oak, 'wood', { seg: 8 });
      F.tube(tire, 0.020, iron, 'metal', { seg: 8 });
      F.rod(sx - 0.08, wy, wz, sx + 0.08, wy, wz, 0.085, oakDk, 'wood');
      F.rod(sx - 0.09, wy, wz, sx + 0.09, wy, wz, 0.055, iron, 'metal');
      for (let s = 0; s < 10; s++) {
        const sa = (s * F.TAU) / 10;
        F.rod(sx, wy, wz, sx, wy + Math.sin(sa) * (wr - 0.05), wz + Math.cos(sa) * (wr - 0.05), 0.020, oak, 'wood');
      }
    }

    /* Stepped twin oak trail-cheeks sloping from front axle (+0.42) down to ground lunette (-1.18) */
    for (const cx of [-0.22, 0.22]) {
      F.beam(cx, 0.74, 0.44, cx, 0.12, -1.16, 0.10, 0.24, oak, 'plank');
      F.beam(cx, 0.78, 0.44, cx, 0.46, -0.34, 0.11, 0.16, oakDk, 'wood');
      /* Iron trunnion capsquare straps */
      F.box(cx, 0.84, 0.24, 0.12, 0.08, 0.22, 0, iron, 'metal');
    }
    for (const tz of [0.34, -0.28, -0.92]) {
      const ty = 0.64 - ((0.34 - tz) / 1.50) * 0.50;
      F.box(0, ty, tz, 0.48, 0.10, 0.12, 0, oakDk, 'wood');
    }
    /* Trail lunette tow-ring at rear (-1.22) & wooden elevation quoin wedge under breech */
    F.cyl(0, 0.06, -1.20, 0.075, 0.04, 0, iron, 'metal');
    F.box(0, 0.62, -0.24, 0.18, 0.12, 0.26, 0, oakDk, 'wood');

    /* Cast-bronze culverin barrel along Z (cascabel at z=-0.52, reinforce rings, muzzle tulip at z=+1.26) */
    const bPts = [
      [0, 0.76, -0.56], [0, 0.77, -0.46], [0, 0.78, -0.36],
      [0, 0.82, 0.16], [0, 0.85, 0.68], [0, 0.88, 1.14], [0, 0.89, 1.26]
    ];
    const bRad = [0.055, 0.038, 0.145, 0.132, 0.108, 0.092, 0.122];
    F.tube(bPts, (t, i) => bRad[Math.min(bRad.length - 1, i)], bronze, 'bronze', { seg: 16 });
    /* Trunnions & dolphin lifting handles + dark muzzle bore */
    F.rod(-0.30, 0.82, 0.22, 0.30, 0.82, 0.22, 0.048, bronze, 'bronze');
    for (const dx of [-0.05, 0.05]) {
      F.tube([[dx, 0.94, 0.08], [dx, 1.01, 0.18], [dx, 0.95, 0.28]], 0.016, bronze, 'bronze', { seg: 6 });
    }
    F.rod(0, 0.888, 1.23, 0, 0.892, 1.27, 0.068, iron, 'metal');

    /* Artillery sponge-and-rammer staff slung along right cheek */
    F.rod(0.34, 0.32, -0.88, 0.34, 0.68, 0.92, 0.018, oakDk, 'wood');
    F.rod(0.34, 0.65, 0.78, 0.34, 0.70, 1.02, 0.052, fleece, 'cloth');
  }
});

/* 20. Bronze-Plated Torsion-Skein Wheeled Field Scorpio Bolt-Thrower */
FURN({
  key: 'war_wheeled_torsion_scorpio', name: 'Bronze-Plated Torsion-Skein Field Scorpio',
  culture: 'generic', tier: 'court', type: 'weapon',
  setting: 'outdoor', rooms: ['yard'],
  anchor: 'floor', clearance: { front: 0.7, back: 0.8 },
  materials: ['timber', 'bronze', 'metal', 'rope'],
  w: 1.62, d: 2.18, h: 1.38, variants: 2, variantNames: ['field-carriage', 'tripod-emplaced'],
  build: function (F) {
    const oak = F.col('wcOak'), oakDk = F.col('wcOakDark'), pine = F.col('wcPine');
    const bronze = F.col('wcBronze'), brass = F.col('wcBrass'), iron = F.col('wcIron'), rope = F.col('wcRope');

    if (F.variant === 0) {
      /* Compact wheeled field-carriage frame with iron-tyred wheels & rear trail */
      const wy = 0.32, wz = 0.26;
      F.rod(-0.68, wy, wz, 0.68, wy, wz, 0.036, oakDk, 'wood');
      for (const sx of [-0.62, 0.62]) {
        const rim = [];
        for (let k = 0; k <= 16; k++) {
          const a = (k * F.TAU) / 16;
          rim.push([sx, wy + Math.sin(a) * 0.29, wz + Math.cos(a) * 0.29]);
        }
        F.tube(rim, 0.030, oak, 'wood', { seg: 8 });
        F.rod(sx - 0.05, wy, wz, sx + 0.05, wy, wz, 0.06, iron, 'metal');
        for (let s = 0; s < 6; s++) {
          const sa = (s * F.TAU) / 6;
          F.rod(sx, wy, wz, sx, wy + Math.sin(sa) * 0.27, wz + Math.cos(sa) * 0.27, 0.016, oak, 'wood');
        }
      }
      F.beam(0, 0.42, 0.28, 0, 0.06, -0.92, 0.16, 0.14, oakDk, 'wood');
      F.lathe(0, 0.34, 0.22, [[0.14, 0], [0.11, 0.56], [0.15, 0.62]], 0, oakDk, 'wood', { nu: 10 });
    } else {
      /* Heavy clawed iron-shod 3-leg fortress tripod pedestal */
      for (let i = 0; i < 3; i++) {
        const a = (i * F.TAU) / 3 + Math.PI / 2;
        F.beam(Math.cos(a) * 0.62, 0, Math.sin(a) * 0.62, 0, 0.72, 0.16, 0.09, 0.09, oakDk, 'wood');
      }
      F.lathe(0, 0.56, 0.16, [[0.14, 0], [0.11, 0.36], [0.15, 0.42]], 0, bronze, 'bronze', { nu: 10 });
    }

    /* Bronze-plated capitulum torsion-frame box at front (+0.48) housing twin vertical sinew skeins */
    const capY = 0.96, capZ = 0.48;
    F.box(0, capY - 0.06, capZ, 0.92, 0.08, 0.28, 0, oakDk, 'wood');
    F.box(0, capY + 0.30, capZ, 0.92, 0.08, 0.28, 0, oakDk, 'wood');
    F.box(0, capY, capZ + 0.13, 0.94, 0.32, 0.03, 0, bronze, 'bronze');
    /* Left & right sinew torsion skeins, bronze washer drums & swept throwing arms */
    for (const sx of [-1, 1]) {
      const kx = sx * 0.30;
      F.cyl(kx, capY, capZ, 0.085, 0.32, 0, rope, 'rope');
      F.cyl(kx, capY + 0.36, capZ, 0.10, 0.04, 0, brass, 'bronze');
      F.cyl(kx, capY - 0.09, capZ, 0.10, 0.04, 0, brass, 'bronze');
      /* Outward-swept ash throwing arm + taut bowstring drawn back to slider trigger */
      F.beam(kx, capY + 0.16, capZ, sx * 0.76, capY + 0.16, capZ - 0.46, 0.05, 0.06, oak, 'wood');
      F.rod(sx * 0.74, capY + 0.16, capZ - 0.45, 0, capY + 0.19, -0.58, 0.011, rope, 'rope');
    }

    /* Slotted stock beam (syrinx), dovetail slider, rear ratchet windlass & heavy iron-headed bolt */
    F.beam(0, capY + 0.04, 0.86, 0, capY - 0.08, -0.96, 0.14, 0.12, oak, 'wood');
    F.rod(-0.26, capY - 0.06, -0.88, 0.26, capY - 0.06, -0.88, 0.036, iron, 'metal');
    for (const sx of [-0.26, 0.26]) {
      F.rod(sx, capY - 0.24, -0.88, sx, capY + 0.12, -0.88, 0.016, iron, 'metal');
    }
    /* Loaded heavy armour-piercing iron-tipped quarrel in trough */
    F.rod(0, capY + 0.18, -0.52, 0, capY + 0.24, 0.96, 0.016, pine, 'wood');
    F.rod(0, capY + 0.235, 0.88, 0, capY + 0.25, 1.05, 0.024, iron, 'metal');
  }
});

/* 21. Framed Timber Counterweight Siege Trebuchet w/ Hinged Ballast Box & Rope Sling */
FURN({
  key: 'war_counterweight_onager_trebuchet', name: 'Framed Timber Counterweight Siege Trebuchet',
  culture: 'generic', tier: 'court', type: 'weapon',
  setting: 'outdoor', rooms: ['yard'],
  anchor: 'floor', clearance: { front: 1.0, back: 1.0 },
  materials: ['timber', 'metal', 'stone', 'rope', 'hide'],
  w: 2.28, d: 3.48, h: 3.42, variants: 2, variantNames: ['cocked-ready', 'elevated-battery'],
  build: function (F) {
    const oak = F.col('wcOak'), oakDk = F.col('wcOakDark'), pine = F.col('wcPine');
    const iron = F.col('wcIron'), stone = F.col('wcEarth'), rope = F.col('wcRope'), leather = F.col('wcLeather');

    /* Heavy pegged sole-frame skids, cross-sills & twin tall A-frame siege trestles */
    for (const sx of [-0.88, 0.88]) {
      F.box(sx, 0, 0, 0.18, 0.18, 3.32, 0, oakDk, 'wood');
      /* Main vertical king-post & fore/aft raking struts rising to axle bearing at y = 2.28 m */
      F.box(sx, 0.18, 0.22, 0.16, 2.18, 0.18, 0, oakDk, 'wood');
      F.beam(sx, 0.18, -1.42, sx, 2.24, 0.18, 0.14, 0.14, oak, 'wood');
      F.beam(sx, 0.18, 1.48, sx, 2.24, 0.26, 0.14, 0.14, oak, 'wood');
      /* Side outrigger raker brace */
      F.beam(sx * 1.18, 0.06, 0.22, sx, 1.56, 0.22, 0.11, 0.11, oakDk, 'wood');
      F.box(sx, 2.26, 0.22, 0.20, 0.12, 0.26, 0, iron, 'metal');
    }
    for (const sz of [-1.46, -0.36, 0.22, 1.46]) {
      F.box(0, 0.02, sz, 1.96, 0.14, 0.16, 0, oakDk, 'wood');
    }
    /* Central wooden projectile slide-trough & rear windlass drum */
    F.box(0, 0.14, -0.20, 0.44, 0.06, 2.36, 0, pine, 'plank');
    F.rod(-0.86, 0.56, -1.32, 0.86, 0.56, -1.32, 0.095, oak, 'wood');
    for (const sx of [-0.66, 0.66]) {
      F.rod(sx, 0.28, -1.32, sx, 0.84, -1.32, 0.022, pine, 'wood');
    }

    /* Main iron-bandedaxle at (0, 2.28, +0.22) & tapered long throwing arm */
    F.rod(-1.02, 2.28, 0.22, 1.02, 2.28, 0.22, 0.068, iron, 'metal');
    const tipY = F.variant === 0 ? 0.96 : 1.32;
    const cwY = F.variant === 0 ? 2.86 : 2.72;
    F.beam(0, cwY, 0.96, 0, tipY, -1.56, 0.16, 0.18, oak, 'wood');
    for (const f of [0.2, 0.5, 0.8]) {
      const bz = 0.96 + (-1.56 - 0.96) * f;
      const by = cwY + (tipY - cwY) * f;
      F.box(0, by - 0.08, bz, 0.18, 0.18, 0.06, 0, iron, 'metal');
    }

    /* Hinged pentagonal timber-and-iron ballast counterweight caisson filled with rubble */
    for (const sx of [-0.32, 0.32]) {
      F.beam(sx, cwY, 0.94, sx, cwY - 0.68, 0.94, 0.08, 0.10, iron, 'metal');
    }
    F.frustum(0, cwY - 1.38, 0.94, 0.34, 0.48, 0.72, 0, oak, 'plank', 4);
    for (const hy of [cwY - 1.34, cwY - 0.74]) {
      F.box(0, hy, 0.94, 0.98, 0.06, 0.98, 0, iron, 'metal');
    }
    F.dome(0, cwY - 0.68, 0.94, 0.40, 0.16, 0, stone, 'stone');

    /* Winch haul-down ropes, leather stone-pouch sling & dressed limestone siege-ball in trough */
    F.rod(0, tipY, -1.54, 0, 0.56, -1.32, 0.018, rope, 'rope');
    F.rod(0, tipY, -1.54, 0, 0.22, -0.36, 0.016, rope, 'rope');
    F.pillow(0, 0.21, -0.28, 0.34, 0.08, 0.42, 0, leather, 'hide', { puff: 0.35 });
    F.ball(0, 0.34, -0.28, 0.16, stone, 'stone');
    /* Spare dressed round siege-stones beside skid */
    F.ball(-0.56, 0.16, -0.88, 0.15, stone, 'stone');
    F.ball(-0.56, 0.16, -0.54, 0.15, stone, 'stone');
  }
});

/* 22. Wheeled Wet-Hide-Clad Siege Penthouse Tortoise Suspending Bronze-Headed Battering Ram */
FURN({
  key: 'war_roofed_battering_ram', name: 'Roofed Wet-Hide Siege Tortoise and Bronze Battering Ram',
  culture: 'generic', tier: 'court', type: 'weapon',
  setting: 'outdoor', rooms: ['yard'],
  anchor: 'floor', clearance: { front: 1.1, back: 0.9 },
  materials: ['timber', 'hide', 'bronze', 'metal', 'rope'],
  w: 2.34, d: 3.64, h: 2.58, variants: 2, variantNames: ['horned-bronze-ram', 'iron-beaked-breaker'],
  build: function (F) {
    const oak = F.col('wcOak'), oakDk = F.col('wcOakDark'), pine = F.col('wcPine');
    const leather = F.col('wcLeather'), bronze = F.col('wcBronze'), brass = F.col('wcBrass');
    const iron = F.col('wcIron'), rope = F.col('wcRope');

    /* Four heavy iron-shod solid-oak siege wheels under twin longitudinal sill-beams */
    const wy = 0.34;
    for (const wz of [-1.14, 1.14]) {
      F.rod(-1.08, wy, wz, 1.08, wy, wz, 0.048, oakDk, 'wood');
      for (const sx of [-0.98, 0.98]) {
        const tire = [];
        for (let k = 0; k <= 16; k++) {
          const a = (k * F.TAU) / 16;
          tire.push([sx, wy + Math.sin(a) * 0.30, wz + Math.cos(a) * 0.30]);
        }
        F.tube(tire, 0.032, iron, 'metal', { seg: 8 });
        F.box(sx, wy - 0.24, wz - 0.24, 0.09, 0.48, 0.48, 0, oak, 'plank');
        F.rod(sx - 0.07, wy, wz, sx + 0.07, wy, wz, 0.075, iron, 'metal');
      }
    }

    /* Timber penthouse chassis, 3 portal bents & fire-retardant stitched wet ox-hide roof */
    for (const sx of [-0.84, 0.84]) {
      F.box(sx, 0.34, 0, 0.16, 0.16, 3.16, 0, oakDk, 'wood');
      F.box(sx, 1.48, 0, 0.14, 0.14, 3.12, 0, oakDk, 'wood');
    }
    for (const bz of [-1.36, 0, 1.36]) {
      for (const sx of [-0.84, 0.84]) {
        F.box(sx, 0.50, bz, 0.14, 1.00, 0.14, 0, oakDk, 'wood');
        /* Steeply pitched rafter arms shedding stones & boiling pitch */
        F.beam(sx, 1.56, bz, 0, 2.44, bz, 0.13, 0.13, oak, 'wood');
      }
      F.box(0, 0.36, bz, 1.82, 0.12, 0.14, 0, oakDk, 'wood');
    }
    /* Ridge beam + sloped plank & overlapped wet-hide armour carapace */
    F.box(0, 2.38, 0, 0.16, 0.16, 3.24, 0, oakDk, 'wood');
    for (const sx of [-1, 1]) {
      F.beam(sx * 0.94, 1.44, 0, sx * 0.06, 2.44, 0, 0.08, 3.16, pine, 'plank');
      for (const hz of [-0.96, 0, 0.96]) {
        F.beam(sx * 0.97, 1.47, hz, sx * 0.10, 2.46, hz, 0.05, 0.98, leather, 'hide');
      }
      /* Iron bossed side-mantlet skirts protecting crew legs */
      F.box(sx * 0.92, 0.62, 0, 0.06, 0.82, 2.86, 0, oak, 'plank');
      for (const sz of [-1.0, 0, 1.0]) F.ball(sx * 0.96, 1.04, sz, 0.032, iron, 'metal');
    }

    /* Massive iron-hooped tree-trunk battering beam suspended on 4 forged chains along Z */
    const ramY = 1.02;
    F.rod(0, ramY, -1.58, 0, ramY, 1.48, 0.17, oak, 'wood');
    for (const rz of [-1.32, -0.62, 0.18, 0.96]) {
      const ring = [];
      for (let k = 0; k <= 14; k++) {
        const a = (k * F.TAU) / 14;
        ring.push([Math.cos(a) * 0.178, ramY + Math.sin(a) * 0.178, rz]);
      }
      F.tube(ring, 0.018, iron, 'metal', { seg: 6 });
    }
    /* Four suspension chains from ridge beam + rope crew-haul loops */
    for (const cz of [-0.92, 0.68]) {
      for (const sx of [-0.14, 0.14]) {
        F.rod(sx * 0.4, 2.36, cz, sx, ramY + 0.16, cz, 0.020, iron, 'metal');
      }
      for (const sx of [-0.26, 0.26]) {
        F.rod(sx * 0.7, ramY, cz - 0.18, sx, ramY - 0.22, cz - 0.18, 0.015, rope, 'rope');
      }
    }

    /* Cast-bronze horned aries ram-head (v0) or faceted iron gate-breaker beak (v1) at +Z front */
    if (F.variant === 0) {
      F.tube([[0, ramY, 1.42], [0, ramY + 0.03, 1.64], [0, ramY - 0.02, 1.77]], (t) => 0.21 - 0.05 * t, bronze, 'bronze', { seg: 12 });
      for (const sx of [-1, 1]) {
        /* Spiral curled bronze ram's horns */
        F.tube([
          [sx * 0.14, ramY + 0.10, 1.56],
          [sx * 0.28, ramY + 0.16, 1.48],
          [sx * 0.30, ramY - 0.04, 1.42],
          [sx * 0.20, ramY - 0.12, 1.54]
        ], (t) => 0.052 - 0.024 * t, brass, 'bronze', { seg: 8 });
      }
    } else {
      F.tube([[0, ramY, 1.42], [0, ramY, 1.66], [0, ramY, 1.79]], (t) => 0.20 * (1 - 0.68 * t), iron, 'metal', { seg: 6 });
    }
  }
});
