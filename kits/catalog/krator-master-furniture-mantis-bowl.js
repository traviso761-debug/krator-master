/* ======================================================================
   Mantis, Resinmonger Estates & Catch-Bowl Stage B3 masterwork furniture
   (openworld/catch-bowl/PROPS-NEEDED.md #5, #36, #37, #42, #44, #45, #46, #48;
   settlements/mantis/PLAN.md sections 6 & 9).
   Covers:
     - Dasri / desert-nomad water & fuel gear: full and deflated goatskin
       qirba water-skins, dry-stone camp well head with forked windlass and
       delu leather bucket, dung-cake fuel basket & acacia thorn bundle.
     - Resinmongers' Estates & Mantis incense works: 4-grade frankincense
       and myrrh palm sorting mat, tall 3-pole tripod steelyard weigh beam
       with bronze/stone weights, camel-sewn resin sacks & Izani tally board.
     - Mantis strand & walled oasis gardens: 7.2 m plank-built double-ended
       fresh-lake fishing boat with furled lateen & gill-nets, split salted
       fish drying A-frame, sun-drying lake shrimp mat, and date-harvest
       climbing belt (kamand), bunch baskets, pruning sickle & drying spread.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('dasri', {
  palette: {
    resinHojari: 0xf3f5ea,
    resinLemon: 0xeed982,
    resinWarmAmber: 0xd98629,
    resinMyrrh: 0x6f261b,
    qirbaGoat: 0x734527,
    qirbaSeam: 0x3f2414,
    dungCake: 0x67533b,
    dungStraw: 0x9b8355,
    fishFlesh: 0xc96955,
    fishSilver: 0xaab4b9,
    shrimpSun: 0xd77d56,
    shrimpCoral: 0xc56243,
    fruitDateAmber: 0xb96d27,
    fruitDateDark: 0x5d2919,
    dateStalk: 0xc89d3e,
    netTwine: 0x93866b,
    sailFurl: 0xe6decb,
    leadSinker: 0x56595d
  }
});
FURN_CULTURE('iziz', {
  palette: {
    izHojari: 0xf4f6eb,
    izLemonResin: 0xefd883,
    izAmberResin: 0xda872b,
    izMyrrhResin: 0x6d251a,
    izPalmMat: 0xccb37d,
    izWaxSeal: 0x99231f
  }
});
/* END PALETTE */

/* Helper: coiled-palm shallow grading tray with mounded resin heap & glistening tear droplets */
function mbResinGradingTray(F, cx, y0, cz, rTray, tearCol, rimCol, matCol) {
  F.lathe(cx, y0, cz, [
    [0.001, 0.000], [rTray * 0.86, 0.002], [rTray, 0.036],
    [rTray * 1.03, 0.068], [rTray * 0.95, 0.072], [rTray * 0.84, 0.022], [0.001, 0.018]
  ], 0, matCol, 'wicker', { nu: 16 });
  F.lathe(cx, y0 + 0.062, cz, [
    [rTray * 0.94, 0.000], [rTray * 1.04, 0.008], [rTray * 0.96, 0.016]
  ], 0, rimCol, 'reed', { nu: 16 });
  /* central settled heap of resin tears + individual faceted/droplet tears on top */
  const hMound = rTray * 0.44;
  F.lathe(cx, y0 + 0.018, cz, [
    [rTray * 0.80, 0.000], [rTray * 0.66, hMound * 0.48],
    [rTray * 0.36, hMound * 0.86], [0.001, hMound]
  ], 0, F.shade(tearCol, -0.08), 'food', { nu: 14 });
  for (let i = 0; i < 22; i++) {
    const ring = i < 12 ? 0.62 : i < 19 ? 0.34 : 0.10;
    const a = (i * 2.39996) + F.rr(-0.15, 0.15);
    const rr = rTray * ring * F.rr(0.78, 1.06);
    const tx = cx + Math.cos(a) * rr, tz = cz + Math.sin(a) * rr;
    const ty = y0 + 0.024 + hMound * (1 - (rr / (rTray * 0.85)) * (rr / (rTray * 0.85))) * 0.92;
    const tr = 0.014 + (i % 3) * 0.004;
    F.ell(tx, ty, tz, tr * 1.25, tr * 0.95, tr, a, i % 3 === 0 ? F.shade(tearCol, 0.12) : tearCol, 'food');
  }
}

/* Helper: sewn burlap & palm-matting camel resin sack (standing or slightly tilted, base at y0) */
function mbCamelResinSack(F, cx, y0, cz, ry, sackCol, matCol, ropeCol, openCol) {
  F.lathe(cx, y0, cz, [
    [0.001, 0.000], [0.165, 0.004], [0.205, 0.09], [0.215, 0.23],
    [0.185, 0.38], [0.120, 0.48], [0.145, 0.55], [0.115, 0.57], [0.001, 0.54]
  ], ry, sackCol, 'cloth', { nu: 14 });
  /* outer woven palm-matting protective camel belly band */
  F.lathe(cx, y0 + 0.05, cz, [
    [0.198, 0.00], [0.220, 0.10], [0.220, 0.22], [0.194, 0.30]
  ], ry, matCol, 'wicker', { nu: 14 });
  /* heavy stitched side-seam cords & cinched neck rope + carrying ears */
  for (const hBand of [0.12, 0.28, 0.47]) {
    const rb = hBand > 0.4 ? 0.128 : 0.222;
    F.lathe(cx, y0 + hBand, cz, [[rb * 0.96, 0], [rb, 0.010], [rb * 0.96, 0.020]], ry, ropeCol, 'rope', { nu: 14 });
  }
  for (const s of [-1, 1]) {
    const ex = cx + Math.cos(ry) * s * 0.14, ez = cz - Math.sin(ry) * s * 0.14;
    F.ell(ex, y0 + 0.54, ez, 0.036, 0.052, 0.028, ry + s * 0.35, sackCol, 'cloth');
  }
  if (openCol != null) {
    F.dome(cx, y0 + 0.50, cz, 0.105, 0.065, ry, openCol, 'food');
    for (let k = 0; k < 7; k++) {
      const a = k * 0.9;
      F.ball(cx + Math.cos(a) * 0.055, y0 + 0.555 + (k % 2) * 0.012, cz + Math.sin(a) * 0.055, 0.016, F.shade(openCol, 0.10), 'food');
    }
  }
}

/* Helper: single split salted lake fish hung by twine loop over a horizontal rail at (rx, ryRail, rz) */
function mbSplitFish(F, rx, ryRail, rz, scaleLen, fleshCol, skinCol, boneCol, ropeCol) {
  const L = scaleLen || 0.34;
  /* twine hang-loop over the rail */
  F.tube([
    [rx - 0.016, ryRail + 0.022, rz],
    [rx, ryRail + 0.028, rz + 0.018],
    [rx + 0.016, ryRail + 0.022, rz],
    [rx, ryRail - 0.055, rz]
  ], 0.0045, ropeCol, 'rope', { nu: 5 });
  /* butterflied split crimson-pink salted flesh lobes (splayed left & right) */
  const yTop = ryRail - 0.045;
  for (const s of [-1, 1]) {
    F.ell(rx + s * 0.028, yTop - L * 0.44, rz + 0.004, 0.036, L * 0.42, 0.011, s * 0.12, fleshCol, 'food');
    F.ell(rx + s * 0.027, yTop - L * 0.44, rz - 0.005, 0.035, L * 0.41, 0.008, s * 0.12, skinCol, 'food');
  }
  /* pale salted central spine & forked V-tail at top/bottom */
  F.rod(rx, yTop - L * 0.08, rz + 0.012, rx, yTop - L * 0.82, rz + 0.008, 0.005, boneCol, 'bone');
  for (const s of [-1, 1]) {
    F.beam(rx, yTop - 0.02, rz, rx + s * 0.032, yTop + 0.032, rz, 0.018, 0.006, skinCol, 'food');
  }
}

/* Helper: canonical geometric Izani tally strokes & Resinmonger censer seal (ZERO English text) */
function mbPaintIzaniTally(g, W, H, bgCol, ruleCol, inkCol, accentCol, waxCol) {
  g.fillStyle = bgCol;
  g.fillRect(0, 0, W, H);
  g.strokeStyle = ruleCol;
  g.lineWidth = Math.max(2, W * 0.018);
  g.strokeRect(W * 0.05, H * 0.04, W * 0.90, H * 0.92);
  /* header sun-censer emblem & stepped Izani chevron bar */
  const cx = W * 0.5, cy = H * 0.16, r = Math.min(W, H) * 0.085;
  g.fillStyle = accentCol;
  g.beginPath(); g.arc(cx, cy, r, 0, Math.PI * 2); g.fill();
  g.strokeStyle = inkCol; g.lineWidth = Math.max(1.5, W * 0.012);
  for (let k = 0; k < 8; k++) {
    const a = k * Math.PI / 4;
    g.beginPath();
    g.moveTo(cx + Math.cos(a) * r * 1.15, cy + Math.sin(a) * r * 1.15);
    g.lineTo(cx + Math.cos(a) * r * 1.55, cy + Math.sin(a) * r * 1.55);
    g.stroke();
  }
  /* 5 ruled ledger rows of geometric Izani weight-glyphs & five-bar tally strokes */
  for (let row = 0; row < 5; row++) {
    const ry = H * (0.31 + row * 0.12);
    g.strokeStyle = ruleCol; g.lineWidth = Math.max(1, H * 0.006);
    g.beginPath(); g.moveTo(W * 0.10, ry + H * 0.08); g.lineTo(W * 0.90, ry + H * 0.08); g.stroke();
    /* left column: geometric grade diamond / crescent / triangle glyph */
    g.strokeStyle = accentCol; g.lineWidth = Math.max(2, W * 0.014);
    const gx = W * 0.18, gy = ry + H * 0.035, gs = H * 0.028;
    g.beginPath();
    g.moveTo(gx, gy - gs); g.lineTo(gx + gs, gy); g.lineTo(gx, gy + gs); g.lineTo(gx - gs, gy); g.closePath();
    g.stroke();
    /* right columns: canonical tally stroke groups */
    g.strokeStyle = inkCol; g.lineWidth = Math.max(1.8, W * 0.011);
    const groups = 2 + ((row * 2 + 1) % 3);
    for (let gr = 0; gr < groups; gr++) {
      const bx = W * (0.32 + gr * 0.19);
      for (let st = 0; st < 4; st++) {
        g.beginPath();
        g.moveTo(bx + st * W * 0.028, ry + H * 0.005);
        g.lineTo(bx + st * W * 0.028, ry + H * 0.065);
        g.stroke();
      }
      if ((row + gr) % 2 === 0) {
        g.beginPath();
        g.moveTo(bx - W * 0.01, ry + H * 0.058);
        g.lineTo(bx + W * 0.095, ry + H * 0.012);
        g.stroke();
      }
    }
  }
  /* crimson Resinmonger wax stamp in lower corner */
  g.fillStyle = waxCol;
  g.beginPath(); g.arc(W * 0.78, H * 0.88, Math.min(W, H) * 0.055, 0, Math.PI * 2); g.fill();
}

/* ======================================================================
   #5a: Full distended goatskin qirba water-skin with wooden spigot & sling
   ====================================================================== */
FURN({
  key: 'dasri_common_qirba_full', name: 'Full goatskin qirba water-skin', culture: 'dasri', tier: 'common',
  type: 'vessel', role: 'store', setting: 'both',
  rooms: ['kitchen', 'store', 'yard', 'hall'], anchor: 'surface', clearance: { front: 0.25 },
  materials: ['hide', 'timber', 'rope'], w: 0.64, d: 0.42, h: 0.32, variants: 2,
  build: function (F) {
    const skin = F.v === 1 ? F.col('leatherTan') : F.col('qirbaGoat');
    const seam = F.col('qirbaSeam'), wood = F.col('acaciaHard'), woodLt = F.col('acaciaPale'), rope = F.col('ropeHemp');
    /* plump distended water-filled goatskin belly resting flat on y = 0 */
    F.pillow(0.01, 0.135, 0, 0.46, 0.26, 0.30, 0, skin, 'leather', { side: 0.78, puff: 0.62 });
    F.ell(-0.04, 0.145, 0, 0.22, 0.135, 0.145, 0.05, F.shade(skin, 0.05), 'leather');
    /* longitudinal stitched belly seam ridge */
    F.tube([[-0.20, 0.262, 0], [-0.04, 0.285, 0.01], [0.14, 0.268, 0]], 0.008, seam, 'leather', { nu: 7 });
    /* four tied-off leg stubs cinched tightly with hemp cord */
    const legs = [
      [-0.19, 0.08, -0.12, -0.27, 0.055, -0.17],
      [-0.19, 0.08,  0.12, -0.27, 0.055,  0.17],
      [ 0.15, 0.09, -0.11,  0.23, 0.065, -0.16],
      [ 0.15, 0.09,  0.11,  0.23, 0.065,  0.16]
    ];
    for (const L of legs) {
      F.tube([[L[0], L[1], L[2]], [(L[0] + L[3]) * 0.5, (L[1] + L[4]) * 0.5, (L[2] + L[5]) * 0.5], [L[3], L[4], L[5]]], 0.028, skin, 'leather', { nu: 8 });
      F.rod(L[3] * 0.88 + L[0] * 0.12, L[4], L[5] * 0.88 + L[2] * 0.12, L[3] * 1.04, L[4] - 0.005, L[5] * 1.04, 0.016, seam, 'leather');
      F.ball(L[3] * 0.90 + L[0] * 0.10, L[4], L[5] * 0.90 + L[2] * 0.10, 0.022, rope, 'rope');
    }
    /* corded neck spout & turned acacia wood stopper spigot at +x */
    F.tube([[0.18, 0.17, 0], [0.25, 0.215, 0], [0.285, 0.245, 0]], 0.036, seam, 'leather', { nu: 10 });
    F.tube([[0.235, 0.205, -0.038], [0.255, 0.248, 0], [0.235, 0.205, 0.038]], 0.010, rope, 'rope', { nu: 7 });
    F.rod(0.268, 0.232, 0, 0.312, 0.282, 0, 0.022, wood, 'wood');
    F.ball(0.312, 0.285, 0, 0.026, woodLt, 'wood');
    /* braided carrying cord sling looped from rear tail tie to neck & draped onto y = 0.012 */
    F.tube([
      [-0.25, 0.09, 0], [-0.28, 0.04, 0.08], [-0.14, 0.014, 0.185],
      [0.06, 0.014, 0.190], [0.22, 0.08, 0.11], [0.25, 0.21, 0.03]
    ], 0.011, rope, 'rope', { nu: 8 });
    /* tied tail tuft at -x */
    F.rod(-0.22, 0.13, 0, -0.295, 0.12, 0, 0.022, seam, 'leather');
    F.ball(-0.26, 0.125, 0, 0.024, rope, 'rope');
  }
});

/* ======================================================================
   #5b: Empty deflated & folded goatskin qirba water-skin
   ====================================================================== */
FURN({
  key: 'dasri_common_qirba_empty', name: 'Empty folded goatskin qirba water-skin', culture: 'dasri', tier: 'common',
  type: 'vessel', setting: 'both',
  rooms: ['kitchen', 'store', 'yard', 'hall'], anchor: 'surface', clearance: { front: 0.25 },
  materials: ['hide', 'timber', 'rope'], w: 0.66, d: 0.46, h: 0.16, variants: 2,
  build: function (F) {
    const skin = F.col('leatherSlack'), dark = F.col('qirbaSeam'), wood = F.col('acaciaHard'), rope = F.col('ropeCoir');
    /* flat slack lower goatskin hide resting on y = 0.000 */
    F.pillow(-0.02, 0.026, 0, 0.54, 0.052, 0.36, 0.04, skin, 'leather', { side: 0.55, puff: 0.20 });
    /* overlapping upper folded slack flap creased across the middle */
    F.pillow(-0.05, 0.068, -0.02, 0.42, 0.046, 0.28, -0.08, F.shade(skin, 0.06), 'leather', { side: 0.50, puff: 0.22 });
    F.pillow(-0.12, 0.104, 0.01, 0.26, 0.038, 0.22, 0.12, F.shade(skin, -0.06), 'leather', { side: 0.48, puff: 0.18 });
    /* slack flattened leg ties splaying low */
    for (const s of [-1, 1]) {
      F.tube([[-0.22, 0.024, s * 0.12], [-0.30, 0.018, s * 0.17]], 0.018, dark, 'leather', { nu: 7 });
      F.tube([[0.18, 0.024, s * 0.11], [0.27, 0.018, s * 0.15]], 0.018, dark, 'leather', { nu: 7 });
    }
    /* uncorked leather neck collar + tethered wooden spigot plug resting beside it */
    F.tube([[0.18, 0.042, 0.01], [0.265, 0.052, 0.02]], 0.030, dark, 'leather', { nu: 8 });
    F.rod(0.275, 0.022, 0.085, 0.315, 0.032, 0.115, 0.018, wood, 'wood');
    F.tube([[0.255, 0.052, 0.03], [0.275, 0.026, 0.085]], 0.006, rope, 'rope', { nu: 6 });
    /* coiled carrying sling resting atop the folded hide (reaches y ~ 0.148 m) */
    for (let c = 0; c < 3; c++) {
      const rC = 0.095 - c * 0.016, yC = 0.118 + c * 0.011;
      const pts = [];
      for (let k = 0; k <= 12; k++) {
        const a = (k / 12) * F.TAU;
        pts.push([-0.08 + Math.cos(a) * rC, yC, Math.sin(a) * rC * 0.82]);
      }
      F.tube(pts, 0.009, rope, 'rope', { nu: 6 });
    }
  }
});

/* ======================================================================
   #36: Dry-stone camp well head with forked posts, windlass, delu & trough
   ====================================================================== */
FURN({
  key: 'dasri_work_camp_well_head', name: 'Camp dry-stone well head and watering trough', culture: 'dasri', tier: 'common',
  type: 'well', job: 'herding', task: ['feeding'], setting: 'outdoor',
  rooms: ['yard', 'courtyard', 'street'], anchor: 'floor', clearance: { front: 0.9, right: 0.6 },
  materials: ['stone', 'timber', 'hide', 'rope', 'metal', 'glass'], w: 2.80, d: 2.48, h: 2.24, variants: 1,
  build: function (F) {
    const st = F.col('ashlarBuff'), stD = F.col('basaltDark'), mud = F.col('bancoMud');
    const wd = F.col('acaciaHard'), wdL = F.col('acaciaPale'), hd = F.col('leatherDark'), hdL = F.col('leatherTan');
    const rp = F.col('ropeCoir'), ir = F.col('ironDark'), wat = F.col('springWater');
    const wx = -0.40, wz = 0.04, rIn = 0.46, rOut = 0.76;
    /* packed damp earth plinth around well & trough (y = 0..0.03) */
    F.frustum(-0.02, 0, 0.02, 1.16, 1.04, 0.03, 0, mud, 'stone', 12);
    /* dark stone shaft liner & deep water disc */
    F.cyl(wx, 0.02, wz, rIn + 0.02, 0.56, 0, stD, 'stone');
    F.cyl(wx, 0.03, wz, rIn - 0.01, 0.05, 0, wat, 'glass');
    /* three staggered courses of dry-stone blocks + overhanging worn coping slabs */
    for (let c = 0; c < 3; c++) {
      const nB = 12, yB = c * 0.19, rM = (rIn + rOut) * 0.5;
      for (let i = 0; i < nB; i++) {
        const a = ((i + (c % 2) * 0.5) / nB) * F.TAU;
        const bx = wx + Math.cos(a) * rM, bz = wz + Math.sin(a) * rM;
        F.box(bx, yB, bz, rOut - rIn, 0.195, (F.TAU * rM / nB) * 1.06, -a, (i + c) % 3 === 0 ? stD : st, 'stone');
      }
    }
    for (let i = 0; i < 12; i++) {
      const a = ((i + 0.25) / 12) * F.TAU, rM = (rIn + rOut) * 0.5 + 0.01;
      F.box(wx + Math.cos(a) * rM, 0.57, wz + Math.sin(a) * rM, 0.35, 0.085, (F.TAU * rM / 12) * 1.08, -a, st, 'stone');
    }
    /* removable stitched-hide & acacia-slat cover propped half-drawn behind the curb (-z) */
    for (let s = -2; s <= 2; s++) {
      const sx = wx + s * 0.17;
      F.beam(sx, 0.02, wz - 0.96, sx, 0.88, wz - 0.54, 0.09, 0.03, wdL, 'wood');
    }
    F.beam(wx - 0.38, 0.28, wz - 0.85, wx + 0.38, 0.28, wz - 0.85, 0.04, 0.04, wd, 'wood');
    F.beam(wx - 0.38, 0.68, wz - 0.65, wx + 0.38, 0.68, wz - 0.65, 0.04, 0.04, wd, 'wood');
    F.pillow(wx, 0.46, wz - 0.73, 0.76, 0.78, 0.05, 0, hdL, 'hide', { rx: 0.45, side: 0.4, puff: 0.15 });
    /* twin forked acacia hardwood posts wedged in stone blocks at x = wx ± 0.82 */
    for (const s of [-1, 1]) {
      const px = wx + s * 0.82;
      F.box(px + s * 0.06, 0, wz, 0.26, 0.18, 0.28, 0.15 * s, stD, 'stone');
      F.tube([[px, 0, wz], [px + s * 0.02, 0.95, wz + 0.01], [px, 1.80, wz]], 0.058, wd, 'wood', { nu: 8 });
      /* rawhide shrink-collar below fork crotch + fore/aft Y-tines */
      F.lathe(px, 1.72, wz, [[0.064, 0], [0.066, 0.04], [0.064, 0.08]], 0, hd, 'leather', { nu: 10 });
      F.rod(px, 1.78, wz, px + s * 0.01, 2.16, wz - 0.15, 0.040, wdL, 'wood');
      F.rod(px, 1.78, wz, px + s * 0.01, 2.16, wz + 0.15, 0.040, wdL, 'wood');
    }
    /* cross-pole windlass at y = 1.98 m + crank handle + multi-turn wound draw-rope */
    const py = 1.98;
    F.rod(wx - 0.98, py, wz, wx + 1.00, py, wz, 0.045, wdL, 'wood');
    F.rod(wx + 0.96, py, wz, wx + 0.96, py - 0.24, wz + 0.09, 0.022, wd, 'wood');
    F.rod(wx + 0.96, py - 0.24, wz + 0.09, wx + 1.10, py - 0.24, wz + 0.09, 0.020, wdL, 'wood');
    const windPts = [];
    for (let k = 0; k <= 28; k++) {
      const a = (k / 4) * F.TAU;
      windPts.push([wx - 0.10 + k * 0.007, py + Math.cos(a) * 0.055, wz + Math.sin(a) * 0.055]);
    }
    F.tube(windPts, 0.012, rp, 'rope', { nu: 6 });
    /* vertical draw-rope + iron swivel + 3 bridle cords + stitched-leather delu bucket */
    F.rod(wx, py - 0.05, wz, wx, 1.15, wz + 0.02, 0.012, rp, 'rope');
    F.lathe(wx, 1.12, wz + 0.02, [[0.026, 0], [0.030, 0.02], [0.026, 0.04]], 0, ir, 'metal', { nu: 8 });
    const by = 0.74, br = 0.155, bz = wz + 0.02;
    for (let k = 0; k < 3; k++) {
      const a = (k / 3) * F.TAU + 0.3;
      F.rod(wx, 1.13, bz, wx + Math.cos(a) * br, by + 0.25, bz + Math.sin(a) * br, 0.008, rp, 'rope');
    }
    F.rod(wx - br, by + 0.245, bz, wx + br, by + 0.245, bz, 0.013, wdL, 'wood');
    F.rod(wx, by + 0.245, bz - br, wx, by + 0.245, bz + br, 0.013, wdL, 'wood');
    F.lathe(wx, by, bz, [
      [0.018, 0.00], [0.085, 0.05], [0.165, 0.15], [br, 0.245],
      [br * 1.06, 0.26], [br * 0.90, 0.25], [0.135, 0.14], [0.02, 0.03]
    ], 0, hd, 'leather', { nu: 14 });
    /* stone pouring chute + carved limestone & hide-lined watering trough on +x */
    F.beam(wx + 0.72, 0.60, wz + 0.06, 0.52, 0.42, 0.06, 0.16, 0.10, st, 'stone');
    const tx = 0.84, tz = 0.08, tw = 0.60, td = 1.38, th = 0.40, wall = 0.085;
    F.box(tx, 0, tz, tw, 0.09, td, 0, stD, 'stone');
    F.box(tx - tw / 2 + wall / 2, 0.08, tz, wall, th - 0.08, td, 0, st, 'stone');
    F.box(tx + tw / 2 - wall / 2, 0.08, tz, wall, th - 0.08, td, 0, st, 'stone');
    F.box(tx, 0.08, tz - td / 2 + wall / 2, tw - wall * 1.6, th - 0.08, wall, 0, stD, 'stone');
    F.box(tx, 0.08, tz + td / 2 - wall / 2, tw - wall * 1.6, th - 0.08, wall, 0, stD, 'stone');
    F.box(tx, 0.26, tz, tw - wall * 2.05, 0.06, td - wall * 2.05, 0, wat, 'glass');
  }
});

/* ======================================================================
   #37: Woven palm-rib dung basket, lashed thorn bundle & hearth fuel heap
   ====================================================================== */
FURN({
  key: 'dasri_work_dung_fuel_heap', name: 'Palm-rib dung basket, thorn brush bundle and fuel heap', culture: 'dasri', tier: 'poor',
  type: 'supply', role: 'store', job: 'herding', setting: 'both',
  rooms: ['yard', 'kitchen', 'store'], anchor: 'floor', clearance: { front: 0.45 },
  materials: ['wicker', 'reed', 'timber', 'bark', 'rope', 'thatch'], w: 1.56, d: 1.16, h: 0.76, variants: 2,
  build: function (F) {
    const wicker = F.col('reed'), wickerD = F.col('reedDark'), rope = F.col('ropeCoir');
    const dung = F.col('dungCake'), straw = F.col('dungStraw'), bark = F.col('tamariskBark'), scrub = F.col('scrubDry');
    /* 1. Flared woven palm-rib carrying basket at (-0.42, 0, -0.14), brimming with dried dung cakes */
    const bx = -0.42, bz = -0.14;
    F.lathe(bx, 0, bz, [
      [0.001, 0.000], [0.16, 0.004], [0.22, 0.16], [0.28, 0.38],
      [0.305, 0.48], [0.285, 0.50], [0.255, 0.36], [0.15, 0.04], [0.001, 0.03]
    ], 0, wicker, 'wicker', { nu: 14 });
    for (let r = 0; r < 10; r++) {
      const a = (r / 10) * F.TAU;
      F.rod(bx + Math.cos(a) * 0.155, 0.01, bz + Math.sin(a) * 0.155,
            bx + Math.cos(a) * 0.295, 0.49, bz + Math.sin(a) * 0.295, 0.010, wickerD, 'reed');
    }
    /* braided head/shoulder carrying strap looped from basket rim */
    F.tube([
      [bx - 0.28, 0.47, bz], [bx - 0.32, 0.68, bz - 0.04],
      [bx, 0.73, bz - 0.08], [bx + 0.30, 0.66, bz - 0.03], [bx + 0.28, 0.47, bz]
    ], 0.013, rope, 'rope', { nu: 7 });
    /* heaped hand-patted discoid dung cakes crowning the basket */
    for (let i = 0; i < 14; i++) {
      const a = i * 2.2, rr = (i < 8 ? 0.16 : 0.07) * F.rr(0.7, 1.1);
      const cy = 0.44 + (i >= 8 ? 0.09 : 0.03) + (i % 3) * 0.018;
      F.ell(bx + Math.cos(a) * rr, cy, bz + Math.sin(a) * rr, 0.085, 0.028, 0.075, a, i % 2 ? dung : straw, 'thatch');
    }
    /* 2. Rope-lashed desert acacia thorn/brushwood bundle across front (+z: z = 0.28) */
    const tz = 0.28, ty = 0.16;
    for (let i = 0; i < 12; i++) {
      const a = (i / 12) * F.TAU;
      const mz = tz + Math.sin(a) * 0.095, my = Math.max(0.025, ty + Math.cos(a) * 0.085);
      const ez = tz + Math.sin(a + 0.25) * 0.15, ey = Math.max(0.025, ty + Math.cos(a + 0.25) * 0.13);
      F.tube([
        [-0.62 + (i % 3) * 0.04, Math.max(0.02, ey * 0.85), ez],
        [-0.12, my, mz],
        [0.24, my + ((i % 2) - 0.5) * 0.02, mz],
        [0.64 - (i % 4) * 0.04, ey, ez]
      ], 0.015, i % 2 ? bark : scrub, 'bark', { nu: 6 });
    }
    for (const rx of [-0.20, 0.18]) {
      const rPts = [];
      for (let k = 0; k <= 12; k++) {
        const a = (k / 12) * F.TAU;
        rPts.push([rx, Math.max(0.020, ty + Math.cos(a) * 0.11), tz + Math.sin(a) * 0.115]);
      }
      F.tube(rPts, 0.012, rope, 'rope', { nu: 6 });
    }
    /* 3. Neat beehive hearthside stack of dried dung-fuel cakes & split tamarisk sticks at (+0.40, 0, -0.18) */
    const hx = 0.40, hz = -0.18;
    for (let tier = 0; tier < 5; tier++) {
      const nC = Math.max(1, 7 - tier), rT = 0.21 - tier * 0.036, yT = 0.036 + tier * 0.068;
      for (let k = 0; k < nC; k++) {
        const a = (k / nC) * F.TAU + tier * 0.45;
        const rad = nC === 1 ? 0 : rT;
        F.ell(hx + Math.cos(a) * rad, yT, hz + Math.sin(a) * rad, 0.095, 0.034, 0.085, a, (tier + k) % 2 ? dung : straw, 'thatch');
      }
    }
  }
});

/* ======================================================================
   #42: Woven palm resin-sorting mat with 4 colour-graded frankincense &
        myrrh tear heaps + camel-sewn resin sacks
   ====================================================================== */
FURN({
  key: 'mantis_work_resin_sorting_mat', name: 'Resin-sorting palm mat with four graded tear heaps and camel sacks', culture: 'dasri', tier: 'common',
  type: 'workstation', job: 'trading', setting: 'both',
  rooms: ['workshop', 'store', 'courtyard', 'yard', 'market'], anchor: 'floor',
  clearance: { front: 0.75, left: 0.4, right: 0.4 },
  materials: ['wicker', 'reed', 'cloth', 'rope', 'food', 'bronze', 'timber'], w: 2.35, d: 1.85, h: 0.64, variants: 2,
  build: function (F) {
    const mat = F.col('reedPale'), matD = F.col('reed'), rim = F.col('reedDark');
    const sack = F.col('sackBurlap'), sackP = F.col('sackPale'), rope = F.col('ropeHemp');
    const brass = F.col('brassHammered'), wood = F.col('acaciaHard');
    const cHojari = F.col('resinHojari'), cLemon = F.col('resinLemon'), cAmber = F.col('resinWarmAmber'), cMyrrh = F.col('resinMyrrh');
    /* woven palm-leaf sorting mat flat on y = 0.000 with corded reed selvedge border */
    const mw = 2.22, md = 1.72;
    F.box(0, 0, 0, mw, 0.022, md, 0, mat, 'wicker');
    for (const sz of [-1, 1]) F.rod(-mw * 0.5, 0.014, sz * md * 0.5, mw * 0.5, 0.014, sz * md * 0.5, 0.016, rim, 'reed');
    for (const sx of [-1, 1]) F.rod(sx * mw * 0.5, 0.014, -md * 0.5, sx * mw * 0.5, 0.014, md * 0.5, 0.016, rim, 'reed');
    /* four shallow coiled-palm grading trays holding the 4 canonical Catch-Bowl grades */
    const trays = [
      [-0.64,  0.26, 0.30, cHojari],   /* Grade 1: translucent silver-white hojari */
      [-0.04,  0.30, 0.30, cLemon],    /* Grade 2: pale lemon-gold frankincense */
      [ 0.56,  0.26, 0.30, cAmber],    /* Grade 3: warm amber frankincense */
      [ 0.18, -0.30, 0.29, cMyrrh]     /* Grade 4: dark reddish-brown Commiphora myrrh */
    ];
    for (const T of trays) mbResinGradingTray(F, T[0], 0.020, T[1], T[2], T[3], rim, matD);
    /* ungraded raw-tear winnowing pile & woven winnowing fan at (-0.48, -0.28) */
    F.lathe(-0.48, 0.020, -0.28, [
      [0.26, 0.00], [0.20, 0.055], [0.09, 0.095], [0.001, 0.105]
    ], 0, cAmber, 'food', { nu: 12 });
    for (let i = 0; i < 16; i++) {
      const a = i * 2.1, r = 0.05 + (i % 4) * 0.045;
      const gc = i % 4 === 0 ? cHojari : i % 4 === 1 ? cLemon : i % 4 === 2 ? cAmber : cMyrrh;
      F.ell(-0.48 + Math.cos(a) * r, 0.055 + (4 - (i % 4)) * 0.014, -0.28 + Math.sin(a) * r, 0.016, 0.012, 0.014, a, gc, 'food');
    }
    /* brass sorting scoop & wooden bark-chaff scraper resting near front edge (+z) */
    F.lathe(-0.34, 0.022, 0.66, [[0.045, 0], [0.068, 0.028], [0.058, 0.032], [0.02, 0.006]], 0.4, brass, 'bronze', { nu: 10 });
    F.rod(-0.38, 0.036, 0.69, -0.47, 0.045, 0.75, 0.011, wood, 'wood');
    /* two camel-sewn burlap & palm-matting resin sacks at rear corners (-z) */
    mbCamelResinSack(F, -0.84, 0.020, -0.52, 0.25, sack, matD, rope, cHojari);
    mbCamelResinSack(F,  0.80, 0.020, -0.48, -0.30, sackP, matD, rope, F.v === 1 ? cMyrrh : cAmber);
  }
});

/* ======================================================================
   #48: Lashed 3-pole tripod steelyard weigh beam with pans, stone &
        bronze weights, camel-sewn resin sacks & Izani factor's tally board
   ====================================================================== */
FURN({
  key: 'mantis_work_steelyard_weigh_beam', name: 'Tripod steelyard weigh beam with weights, resin sacks and tally board', culture: 'iziz', tier: 'common',
  type: 'workstation', job: 'customs', setting: 'both',
  rooms: ['yard', 'courtyard', 'warehouse', 'store', 'market'], anchor: 'floor',
  clearance: { front: 0.9, back: 0.6, left: 0.5, right: 0.5 },
  materials: ['timber', 'hyperMahogany', 'bronze', 'metal', 'stone', 'plaster', 'cloth', 'wicker', 'reed', 'rope', 'food'],
  w: 2.80, d: 2.50, h: 3.06, variants: 1,
  build: function (F) {
    const pole = F.col('timberSawn'), poleD = F.col('timberSawnDark'), mah = F.col('mahoganyRed'), mahD = F.col('mahoganyDark');
    const br = F.col('bronze'), brL = F.col('bronzeLight'), ir = F.col('ironSoot'), st = F.col('stoneGranite');
    const rp = F.col('ropeFlax'), sack = F.col('sackingTan'), sackP = F.col('sackingPale'), pMat = F.col('izPalmMat');
    const cream = F.col('ceramicCream'), orn = F.col('clothOrange'), wax = F.col('izWaxSeal');
    const cHoj = F.col('izHojari'), cAmb = F.col('izAmberResin'), cMyr = F.col('izMyrrhResin');
    /* 1. Tall 3-pole hardwood tripod (feet on iron shoes within 2.80 x 2.50 m, apex at y = 2.96 m) */
    const apexY = 2.86;
    const feet = [[-1.12, 0.88], [1.12, 0.88], [0.0, -1.04]];
    for (let k = 0; k < 3; k++) {
      const fx = feet[k][0], fz = feet[k][1];
      F.cyl(fx, 0, fz, 0.075, 0.05, 0, ir, 'metal');
      F.rod(fx, 0.03, fz, fx * 0.04, apexY + 0.14, fz * 0.04, 0.052, k === 2 ? poleD : pole, 'wood');
    }
    /* heavy rope & bronze collar head-lashing + forged iron suspension shears */
    for (let w = 0; w < 5; w++) {
      F.lathe(0, apexY - 0.10 + w * 0.026, 0, [[0.095, 0], [0.105, 0.013], [0.095, 0.026]], 0, rp, 'rope', { nu: 12 });
    }
    F.cyl(0, apexY - 0.42, 0, 0.018, 0.34, 0, ir, 'metal');
    /* iron balance shears & vertical pointer tongue */
    const beamY = 2.32;
    F.box(0, beamY - 0.05, 0, 0.08, 0.24, 0.10, 0, ir, 'metal');
    F.cone(0, beamY + 0.04, 0, 0.020, 0.16, 0, brL, 'bronze');
    /* 2. Graduated bronze-bound hyper-mahogany steelyard weigh beam (span 2.34 m along X) */
    F.rod(-1.17, beamY, 0, 1.17, beamY, 0, 0.036, mah, 'mahogany');
    for (const sx of [-1.15, -0.55, 0.55, 1.15]) {
      F.lathe(sx, beamY - 0.042, 0, [[0.042, 0], [0.042, 0.084]], 0, br, 'bronze', { nu: 10 });
    }
    /* sliding bronze poise weight suspended on notched right arm */
    F.rod(0.42, beamY - 0.22, 0, 0.42, beamY + 0.04, 0, 0.010, ir, 'metal');
    F.lathe(0.42, beamY - 0.36, 0, [[0.02, 0], [0.068, 0.05], [0.068, 0.11], [0.025, 0.15]], 0, br, 'bronze', { nu: 10 });
    /* 3. Left cargo pan (-x = -1.08, panY = 1.02) loaded with two sewn camel resin sacks */
    const lx = -1.06, panY = 1.02;
    for (const cx of [-0.30, 0.30]) for (const cz of [-0.28, 0.28]) {
      F.rod(lx, beamY - 0.02, 0, lx + cx, panY + 0.04, cz, 0.009, rp, 'rope');
    }
    F.box(lx, panY, 0, 0.68, 0.045, 0.64, 0, poleD, 'wood');
    F.box(lx, panY + 0.035, 0, 0.70, 0.03, 0.66, 0, br, 'bronze');
    F.pillow(lx - 0.11, panY + 0.16, 0, 0.28, 0.22, 0.46, 0.08, sack, 'cloth', { side: 0.65, puff: 0.45 });
    F.pillow(lx + 0.13, panY + 0.16, 0.02, 0.26, 0.22, 0.44, -0.08, sackP, 'cloth', { side: 0.65, puff: 0.45 });
    /* 4. Right bronze counterweight pan (+x = +1.06, panY = 1.08) carrying calibrated stone & bronze weights */
    const rx = 1.06, rPanY = 1.08;
    for (const a of [0, 1, 2, 3]) {
      const ang = (a / 4) * F.TAU + 0.4;
      F.rod(rx, beamY - 0.02, 0, rx + Math.cos(ang) * 0.28, rPanY + 0.04, Math.sin(ang) * 0.28, 0.008, rp, 'rope');
    }
    F.lathe(rx, rPanY, 0, [
      [0.001, 0.00], [0.26, 0.005], [0.30, 0.055], [0.28, 0.06], [0.24, 0.018], [0.001, 0.015]
    ], 0, brL, 'bronze', { nu: 16 });
    F.frustum(rx - 0.07, rPanY + 0.018, -0.03, 0.085, 0.072, 0.14, 0.2, st, 'stone', 8);
    F.frustum(rx + 0.08, rPanY + 0.018, 0.04, 0.062, 0.052, 0.11, 0, br, 'bronze', 8);
    /* 5. Ground set: calibrated weight-block rack, camel resin sacks, grading tray & Izani factor's tally board */
    F.box(0.68, 0, -0.58, 0.72, 0.12, 0.28, -0.18, mahD, 'mahogany');
    const wts = [[-0.22, 0.075, 0.15, st, 'stone'], [-0.04, 0.062, 0.12, st, 'stone'], [0.11, 0.048, 0.095, br, 'bronze'], [0.23, 0.036, 0.075, brL, 'bronze']];
    for (const W of wts) {
      const wx2 = 0.68 + W[0] * Math.cos(-0.18), wz2 = -0.58 - W[0] * Math.sin(-0.18);
      F.frustum(wx2, 0.12, wz2, W[1], W[1] * 0.84, W[2], 0, W[3], W[4], 8);
      F.lathe(wx2, 0.12 + W[2], wz2, [[W[1] * 0.35, 0], [W[1] * 0.42, 0.022], [W[1] * 0.20, 0.036]], 0, ir, 'metal', { nu: 8 });
    }
    mbCamelResinSack(F, -0.56, 0, -0.62, 0.22, sack, pMat, rp, cHoj);
    mbCamelResinSack(F, -0.14, 0, -0.68, -0.15, sackP, pMat, rp, cAmb);
    mbResinGradingTray(F, 0.06, 0, 0.56, 0.28, cMyr, pMat, pMat);
    /* propped mahogany-framed Izani factor's tally board at (+0.62, 0, 0.52) with ZERO English text */
    const tx = 0.62, tz = 0.52;
    F.rod(tx - 0.16, 0.016, tz - 0.18, tx, 0.64, tz + 0.02, 0.018, mahD, 'mahogany');
    F.box(tx, 0, tz + 0.04, 0.44, 0.68, 0.04, -0.24, mah, 'mahogany');
    const cBg = F.css(cream), cRule = F.css(mahD), cInk = F.css(ir), cAcc = F.css(orn), cWax = F.css(wax);
    const dx = tx + Math.sin(-0.24) * 0.024, dz = tz + 0.04 + Math.cos(-0.24) * 0.024;
    F.decal(dx, 0.05, dz, 0.36, 0.58, -0.24, 'mantis-izani-resin-tally', function (g, W, H) {
      mbPaintIzaniTally(g, W, H, cBg, cRule, cInk, cAcc, cWax);
    }, 'plaster');
  }
});

/* ======================================================================
   #44: 7.2 m plank-built double-ended Mantis fresh-lake fishing boat
        with stepped mast, furled lateen yard, cordage & gill-nets
   ====================================================================== */
FURN({
  key: 'mantis_trade_lake_boat', name: 'Mantis plank-built lake fishing boat with furled lateen and gill-nets', culture: 'dasri', tier: 'common',
  type: 'vessel', job: 'fishing', setting: 'outdoor',
  rooms: ['beach', 'boathouse', 'quay', 'yard'], anchor: 'floor', clearance: { front: 0.8, back: 0.8 },
  materials: ['timber', 'cloth', 'rope', 'wicker', 'metal', 'bronze'], w: 7.20, d: 2.04, h: 3.32, variants: 2,
  build: function (F) {
    const hull = F.col('cedarDark'), strake = F.col('cedarLight'), rib = F.col('acaciaHard'), pale = F.col('acaciaPale');
    const sail = F.col('sailFurl'), penn = F.v === 1 ? F.col('rugTeal') : F.col('rugCrimson');
    const rope = F.col('ropeHemp'), net = F.col('netTwine'), cork = F.col('timberPalm'), lead = F.col('leadSinker'), br = F.col('brassHammered');
    const L = 7.04, halfL = L * 0.5, beamMax = 0.88;
    /* three notched beaching chock timbers on y = 0.000 supporting the keel */
    for (const xc of [-2.05, 0.0, 2.05]) {
      F.box(xc, 0, 0, 0.22, 0.11, 1.24, 0, rib, 'wood');
      for (const sz of [-0.42, 0.42]) F.beam(xc, 0.10, sz * 1.18, xc, 0.24, sz * 0.62, 0.16, 0.14, hull, 'wood');
    }
    /* continuous curved keel + rising double-ended stem (+x) and stern (-x) posts */
    const keelPts = [];
    for (let i = 0; i <= 12; i++) {
      const t = -1 + (i / 6);
      keelPts.push([t * halfL, 0.11 + 0.16 * Math.pow(Math.abs(t), 2.2), 0]);
    }
    F.tube(keelPts, 0.052, hull, 'wood', { nu: 8 });
    F.tube([[halfL - 0.18, 0.25, 0], [halfL + 0.02, 0.68, 0], [halfL + 0.06, 1.12, 0]], 0.046, hull, 'wood', { nu: 8 });
    F.tube([[-halfL + 0.18, 0.25, 0], [-halfL - 0.02, 0.66, 0], [-halfL - 0.05, 1.04, 0]], 0.046, hull, 'wood', { nu: 8 });
    /* 6 pairs of lofted port & starboard clinker strakes + heavy gunwalewale rail */
    for (let s = 0; s < 6; s++) {
      const sf = (s + 1) / 6;
      for (const side of [-1, 1]) {
        const pts = [];
        for (let i = 0; i <= 12; i++) {
          const t = -1 + (i / 6);
          const env = Math.pow(Math.max(0, 1 - t * t), 0.60);
          const z = side * (beamMax * env * (0.28 + 0.72 * Math.pow(sf, 0.78)) + 0.015 * (1 - Math.abs(t)));
          const y = 0.13 + sf * 0.56 + 0.24 * Math.pow(Math.abs(t), 2.0) * (0.4 + 0.6 * sf);
          pts.push([t * halfL, y, z]);
        }
        const col = s === 5 ? hull : s % 2 === 0 ? strake : F.shade(strake, -0.10);
        F.tube(pts, s === 5 ? 0.042 : 0.036, col, s === 5 ? 'wood' : 'plank', { nu: 7 });
      }
    }
    /* 9 steamed U-shaped interior acacia ribs + bottom bilge floorboards + 3 cross-thwarts */
    for (let r = -4; r <= 4; r++) {
      const rx = r * 0.66, t = rx / halfL, env = Math.pow(Math.max(0, 1 - t * t), 0.60);
      const hw = beamMax * env * 0.94, yK = 0.14 + 0.15 * t * t, yG = 0.67 + 0.20 * t * t;
      F.tube([
        [rx, yG, -hw], [rx, yK + 0.14, -hw * 0.72], [rx, yK + 0.03, 0],
        [rx, yK + 0.14, hw * 0.72], [rx, yG, hw]
      ], 0.022, rib, 'wood', { nu: 6 });
    }
    for (const zp of [-0.18, 0, 0.18]) F.box(0, 0.18, zp, 4.10, 0.028, 0.14, 0, pale, 'plank');
    for (const tx of [-1.42, 0.36, 1.56]) {
      const t = tx / halfL, tw = beamMax * Math.pow(1 - t * t, 0.60) * 1.84;
      F.box(tx, 0.58, 0, 0.24, 0.04, tw, 0, pale, 'wood');
    }
    /* stepped mast at x = +0.36 (y = 0.18..3.16) + bronze masthead collar & sadu wind-pennant */
    const mx = 0.36;
    F.rod(mx, 0.18, 0, mx - 0.10, 3.16, 0, 0.048, pale, 'wood');
    F.lathe(mx - 0.10, 3.12, 0, [[0.052, 0], [0.056, 0.05], [0.030, 0.10]], 0, br, 'bronze', { nu: 10 });
    F.beam(mx - 0.12, 3.16, 0, mx - 0.56, 3.06, 0.06, 0.10, 0.02, penn, 'cloth');
    /* port & starboard hemp stays + halyard */
    for (const sz of [-1, 1]) F.rod(mx - 0.09, 3.06, 0, mx - 0.35, 0.68, sz * 0.84, 0.010, rope, 'rope');
    F.rod(mx - 0.09, 3.08, 0, halfL - 0.05, 0.98, 0, 0.010, rope, 'rope');
    /* 4.9 m tapered lateen yard lashed diagonally with furled sail & rope gaskets */
    const y0 = [-2.05, 1.06, 0.08], y1 = [2.42, 3.24, -0.06];
    F.rod(y0[0], y0[1], y0[2], y1[0], y1[1], y1[2], 0.034, rib, 'wood');
    const sailPts = [];
    for (let k = 0; k <= 8; k++) {
      const u = k / 8;
      sailPts.push([
        y0[0] + (y1[0] - y0[0]) * u,
        y0[1] + (y1[1] - y0[1]) * u - 0.055 - Math.sin(u * Math.PI) * 0.03,
        y0[2] + (y1[2] - y0[2]) * u
      ]);
    }
    F.tube(sailPts, 0.062, sail, 'cloth', { nu: 9 });
    for (let g = 1; g <= 6; g++) {
      const u = g / 7;
      const gx = y0[0] + (y1[0] - y0[0]) * u, gy = y0[1] + (y1[1] - y0[1]) * u - 0.03, gz = y0[2] + (y1[2] - y0[2]) * u;
      F.ball(gx, gy, gz, 0.068, rope, 'rope');
    }
    /* pair of long lake sweeps resting along starboard gunwale + coiled cordage + folded gill-nets */
    F.rod(-1.85, 0.66, 0.56, 1.75, 0.72, 0.52, 0.022, pale, 'wood');
    F.box(-2.12, 0.63, 0.56, 0.68, 0.025, 0.13, 0.02, strake, 'wood');
    for (let c = 0; c < 3; c++) {
      F.lathe(1.05, 0.21 + c * 0.024, -0.18, [[0.14 - c * 0.025, 0], [0.16 - c * 0.025, 0.024]], 0, rope, 'rope', { nu: 12 });
    }
    /* folded dyed gill-net heap aft of amidships with cork floats & lead sinkers */
    F.pillow(-0.65, 0.30, -0.06, 0.92, 0.22, 0.68, 0.06, net, 'wicker', { side: 0.55, puff: 0.35 });
    for (let f = 0; f < 6; f++) {
      F.ell(-0.98 + f * 0.13, 0.42, -0.22 + (f % 2) * 0.08, 0.032, 0.022, 0.024, 0.3, cork, 'wood');
      F.ell(-0.94 + f * 0.13, 0.24, 0.22 - (f % 2) * 0.06, 0.022, 0.018, 0.020, 0, lead, 'metal');
    }
  }
});

/* ======================================================================
   #45a: Crossed-pole timber A-frame fish-drying rack with 3 rails of
         split salted lake fish
   ====================================================================== */
FURN({
  key: 'mantis_work_fish_drying_frame', name: 'Crossed-pole fish-drying frame with split salted lake fish', culture: 'dasri', tier: 'poor',
  type: 'rack', job: 'fishing', setting: 'outdoor',
  rooms: ['beach', 'yard', 'quay', 'market'], anchor: 'floor', clearance: { front: 0.7, back: 0.7 },
  materials: ['timber', 'rope', 'wicker', 'food', 'bone', 'stone'], w: 3.60, d: 1.42, h: 2.22, variants: 2,
  build: function (F) {
    const pole = F.col('acaciaHard'), poleL = F.col('acaciaPale'), rope = F.col('ropeCoir');
    const flesh = F.col('fishFlesh'), skin = F.col('fishSilver'), bone = F.col('hornPin');
    const wicker = F.col('reed'), salt = F.col('saltCrystal');
    /* two crossed-pole A-frame trestles at x = ±1.48 m (feet on y = 0, crossed apex at y = 1.92 m) */
    for (const sx of [-1.48, 1.48]) {
      F.rod(sx, 0.016, -0.64, sx, 2.18, 0.14, 0.042, pole, 'wood');
      F.rod(sx, 0.016,  0.64, sx, 2.18, -0.14, 0.042, pole, 'wood');
      F.rod(sx, 0.52, -0.48, sx, 0.52, 0.48, 0.030, poleL, 'wood');
      /* diagonal wind-brace into the top rail + coir X-lashing at crotch */
      F.rod(sx, 0.56, 0, sx - Math.sign(sx) * 0.52, 1.88, 0, 0.028, poleL, 'wood');
      F.ball(sx, 1.90, 0, 0.062, rope, 'rope');
    }
    /* three horizontal drying rails (lower twin side-rails + high ridge rail) */
    const rails = [
      [1.06, -0.28],
      [1.46,  0.22],
      [1.90,  0.00]
    ];
    for (let r = 0; r < rails.length; r++) {
      const ry = rails[r][0], rz = rails[r][1];
      F.rod(-1.74, ry, rz, 1.74, ry, rz, 0.030, poleL, 'wood');
      /* lashings at both A-frames */
      for (const sx of [-1.48, 1.48]) F.ball(sx, ry, rz, 0.044, rope, 'rope');
      /* row of split salted Mantis lake fish hung along each rail */
      const nFish = r === 2 ? 12 : 11;
      for (let i = 0; i < nFish; i++) {
        if (F.v === 1 && (i + r) % 7 === 3) continue;
        const fx = -1.28 + (i / (nFish - 1)) * 2.56;
        const fLen = 0.29 + ((i * 3 + r) % 4) * 0.022;
        mbSplitFish(F, fx, ry, rz, fLen, flesh, skin, bone, rope);
      }
    }
    /* woven palm salt-crust basket on the ground beneath the frame */
    F.lathe(-0.36, 0, 0.08, [
      [0.001, 0.00], [0.18, 0.004], [0.24, 0.22], [0.22, 0.24], [0.16, 0.04]
    ], 0, wicker, 'wicker', { nu: 12 });
    F.dome(-0.36, 0.18, 0.08, 0.20, 0.09, 0, salt, 'stone');
  }
});

/* ======================================================================
   #45b: Woven palm-mat spread with sun-drying lake shrimp, rake & basket
   ====================================================================== */
FURN({
  key: 'mantis_work_shrimp_drying_mat', name: 'Woven palm shrimp-drying mat with turning rake and basket', culture: 'dasri', tier: 'poor',
  type: 'workstation', job: 'fishing', setting: 'outdoor',
  rooms: ['beach', 'yard', 'quay', 'market'], anchor: 'floor', clearance: { front: 0.6 },
  materials: ['wicker', 'reed', 'timber', 'rope', 'food'], w: 2.55, d: 1.85, h: 0.56, variants: 2,
  build: function (F) {
    const mat = F.col('reedPale'), coam = F.col('reed'), rim = F.col('reedDark');
    const shA = F.col('shrimpSun'), shB = F.col('shrimpCoral'), wood = F.col('acaciaPale'), woodD = F.col('acaciaHard'), rope = F.col('ropeCoir');
    const mw = 2.42, md = 1.72;
    /* woven palm-leaf mat flat on y = 0.000 + thick bound-reed wind coaming rolls around perimeter */
    F.box(0, 0, 0, mw, 0.022, md, 0, mat, 'wicker');
    for (const sz of [-1, 1]) F.rod(-mw * 0.49, 0.026, sz * md * 0.48, mw * 0.49, 0.026, sz * md * 0.48, 0.028, coam, 'reed');
    for (const sx of [-1, 1]) F.rod(sx * mw * 0.49, 0.026, -md * 0.48, sx * mw * 0.49, 0.026, md * 0.48, 0.028, coam, 'reed');
    /* 5 raked sun-drying windrows of pink-ochre Mantis lake shrimp + dozens of curved shrimp bodies */
    for (let r = -2; r <= 2; r++) {
      const rz = r * 0.26;
      F.bolster(-0.14, 0.036, rz, 1.72, 0.036, 0, r % 2 === 0 ? shA : shB, 'food', { flat: 0.5 });
      for (let k = 0; k < 14; k++) {
        const sx = -0.92 + k * 0.125 + ((r + k) % 3) * 0.018;
        const sz = rz + (((k * 5 + r) % 5) - 2) * 0.035;
        const ang = (k * 1.7 + r) % F.TAU;
        const col = (k + r) % 2 === 0 ? shA : shB;
        /* curled shrimp silhouette */
        F.tube([
          [sx - Math.cos(ang) * 0.024, 0.052, sz - Math.sin(ang) * 0.024],
          [sx + Math.sin(ang) * 0.014, 0.062, sz - Math.cos(ang) * 0.014],
          [sx + Math.cos(ang) * 0.022, 0.050, sz + Math.sin(ang) * 0.022]
        ], 0.010, col, 'food', { nu: 5 });
      }
    }
    /* brimming palm-weave collecting basket at (+0.84, 0, -0.46) */
    const bx = 0.84, bz = -0.46;
    F.lathe(bx, 0.020, bz, [
      [0.001, 0.00], [0.18, 0.005], [0.25, 0.22], [0.28, 0.36],
      [0.26, 0.38], [0.22, 0.22], [0.001, 0.20]
    ], 0, coam, 'wicker', { nu: 14 });
    F.lathe(bx, 0.37, bz, [[0.25, 0], [0.285, 0.015], [0.26, 0.03]], 0, rim, 'reed', { nu: 14 });
    F.dome(bx, 0.33, bz, 0.24, 0.11, 0, shA, 'food');
    for (const s of [-1, 1]) {
      F.tube([[bx + s * 0.25, 0.38, bz - 0.05], [bx + s * 0.28, 0.45, bz], [bx + s * 0.25, 0.38, bz + 0.05]], 0.010, rope, 'rope', { nu: 6 });
    }
    /* toothless wooden shrimp-turning rake resting diagonally from mat floor over basket rim (top ~0.53 m) */
    F.box(-0.78, 0.022, 0.48, 0.08, 0.075, 0.44, 0.46, woodD, 'wood');
    F.rod(-0.74, 0.065, 0.46, 0.96, 0.52, -0.44, 0.018, wood, 'wood');
  }
});

/* ======================================================================
   #46: Date-harvest set — braided trunk-climbing belt (kamand), brimming
        date-bunch baskets, iron pruning sickle & palm drying mat
   ====================================================================== */
FURN({
  key: 'mantis_work_date_harvest_set', name: 'Date-harvest climbing belt, bunch baskets, sickle and drying mat', culture: 'dasri', tier: 'common',
  type: 'supply', role: 'store', job: 'farming', setting: 'both',
  rooms: ['garden', 'yard', 'store', 'courtyard'], anchor: 'floor', clearance: { front: 0.65 },
  materials: ['wicker', 'reed', 'rope', 'hide', 'timber', 'metal', 'food', 'foliage'], w: 2.20, d: 1.70, h: 0.66, variants: 2,
  build: function (F) {
    const mat = F.col('reedPale'), wicker = F.col('reed'), rim = F.col('reedDark');
    const rope = F.col('ropeCoir'), ropeH = F.col('ropeHemp'), hide = F.col('leatherTan');
    const dAmb = F.col('fruitDateAmber'), dDark = F.col('fruitDateDark'), stalk = F.col('dateStalk');
    const wood = F.col('acaciaHard'), ir = F.col('ironDark'), frond = F.col('scrubDry');
    /* 1. Woven palm date-drying mat on y = 0.000 spread with rows of sun-curing amber & dark tamr dates */
    F.box(0.18, 0, 0.14, 1.66, 0.022, 1.28, 0, mat, 'wicker');
    for (let r = -2; r <= 2; r++) {
      const rz = 0.14 + r * 0.20;
      for (let k = 0; k < 11; k++) {
        const dx = -0.44 + k * 0.115 + ((r + k) % 2) * 0.015;
        const col = r < 0 ? dAmb : dDark;
        F.ell(dx, 0.036, rz + ((k * 3) % 3 - 1) * 0.025, 0.026, 0.016, 0.016, k * 0.5, col, 'food');
      }
    }
    /* 2. Two brimming flared palm-weave bunch baskets at (-0.64, 0, -0.34) and (-0.06, 0, -0.44) */
    const baskets = [
      [-0.64, -0.34, 0.30, 0.44, dAmb, 0.2],
      [-0.04, -0.44, 0.27, 0.38, dDark, -0.3]
    ];
    for (const B of baskets) {
      const bx = B[0], bz = B[1], br = B[2], bh = B[3], dCol = B[4], yaw = B[5];
      F.lathe(bx, 0, bz, [
        [0.001, 0.00], [br * 0.64, 0.005], [br * 0.88, bh * 0.55],
        [br, bh], [br * 0.93, bh + 0.02], [br * 0.78, bh * 0.45], [0.001, bh * 0.40]
      ], yaw, wicker, 'wicker', { nu: 14 });
      F.lathe(bx, bh - 0.01, bz, [[br * 0.94, 0], [br * 1.04, 0.016], [br * 0.95, 0.032]], yaw, rim, 'reed', { nu: 14 });
      /* arched golden-orange date-spadix stalks & dense date clusters overflowing to y ~ 0.63 m */
      F.dome(bx, bh - 0.05, bz, br * 0.86, 0.14, 0, dCol, 'food');
      for (let s = 0; s < 4; s++) {
        const a = yaw + (s / 4) * F.TAU + 0.4;
        F.tube([
          [bx, bh + 0.16, bz],
          [bx + Math.cos(a) * br * 0.55, bh + 0.12, bz + Math.sin(a) * br * 0.55],
          [bx + Math.cos(a) * br * 1.05, bh - 0.04, bz + Math.sin(a) * br * 1.05]
        ], 0.012, stalk, 'wood', { nu: 6 });
        for (let d = 0; d < 7; d++) {
          const u = 0.22 + d * 0.11;
          const px = bx + Math.cos(a) * br * u + ((d % 2) - 0.5) * 0.035;
          const pz = bz + Math.sin(a) * br * u + ((d % 3) - 1) * 0.03;
          const py = bh + 0.14 - u * 0.14;
          F.ell(px, py, pz, 0.028, 0.020, 0.020, a + d, d % 2 ? dCol : F.shade(dCol, 0.10), 'food');
        }
      }
    }
    /* cut palm frond laid behind baskets */
    F.box(0.15, 0.012, -0.66, 0.96, 0.028, 0.16, 0.12, frond, 'leafy');
    /* 3. Braided palm-fibre & leather trunk-climbing belt (kamand) coiled at (-0.68, 0, 0.34) */
    const kx = -0.68, kz = 0.34;
    /* wide woven palm-fibre & stitched-leather lumbar back-pad */
    const padPts = [];
    for (let k = 0; k <= 8; k++) {
      const a = -1.15 + (k / 8) * 2.30;
      padPts.push([kx + Math.cos(a) * 0.24, 0.062, kz + Math.sin(a) * 0.22]);
    }
    F.tube(padPts, 0.052, rope, 'rope', { nu: 8 });
    F.tube(padPts.slice(2, 7), 0.055, hide, 'leather', { nu: 8 });
    /* heavy braided trunk-encircling rope loop + acacia toggle eye */
    const loopPts = [];
    for (let k = 0; k <= 12; k++) {
      const a = 1.15 + (k / 12) * (F.TAU - 2.30);
      loopPts.push([kx + Math.cos(a) * 0.26, 0.032 + (k % 2) * 0.008, kz + Math.sin(a) * 0.24]);
    }
    F.tube(loopPts, 0.022, ropeH, 'rope', { nu: 7 });
    F.rod(kx + 0.08, 0.05, kz + 0.22, kx + 0.20, 0.08, kz + 0.26, 0.020, wood, 'wood');
    /* 4. Curved iron date-pruning sickle (minjal) resting on mat edge at (+0.66, 0.024, -0.34) */
    F.rod(0.52, 0.040, -0.38, 0.68, 0.042, -0.30, 0.018, wood, 'wood');
    const bladePts = [];
    for (let k = 0; k <= 7; k++) {
      const a = -0.3 + (k / 7) * 2.05;
      bladePts.push([0.70 + Math.cos(a) * 0.13, 0.036, -0.26 + Math.sin(a) * 0.12]);
    }
    F.tube(bladePts, 0.012, ir, 'metal', { nu: 4 });
  }
});
