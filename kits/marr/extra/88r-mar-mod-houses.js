/* ================================================================= MARR: modular houses, the drawer & defs (88r)
   [draw]. marmodDraw(H) builds any MARMOD record across all 9 poor/middle/rich frames, cuts clean hollow walls & openings,
   furnishes rooms through KratorInteriors, populates mandatory inhabited courtyards, and applies opt-in H.grafts via
   izGraftDraw(H, ctx). Seeds: 10060-10098 (reserved Marr block 9801-10099). */

function marmodSkeletonRoof(poly, weights, eaveY, pitch, over, col) {
  if (typeof KROOF === 'undefined' || typeof KROOF_DRAW === 'undefined' || !KROOF || !KROOF_DRAW || !KROOF_DRAW.drawKit) return null;
  if (typeof MAT === 'undefined' || !MAT || !MAT.maTile) return null;
  const sol = KROOF.straightSkeleton(poly, weights || null, { eaveY: eaveY, pitch: pitch, overhang: over, fasciaH: 0.15 });
  if (!sol || !sol.faces || !sol.faces.length) return null;
  KROOF_DRAW.drawKit(THREE, sol, {
    roof: MAT.maTile,
    soffit: MAT.wood || MAT.plaster || MAT.maTile,
    ridge: MAT.maTile
  }, {
    tileM: 1.65,
    ridgeR: 0.085,
    roofCol: col.tile,
    soffitCol: col.wood,
    ridgeCol: col.tile
  });
  return sol;
}

function marmodDraw(H) {
  reseed(10060 + (H.seed % 10));
  const F = H.frame, S = H.style, col = MARMOD_DRAW.palette(H);
  const C = VERN.cur;
  const snap = (C && C.hollow && typeof KIT !== 'undefined')
    ? KIT.order.filter(n => KIT.defs[n].geo === VBOX || n === 'maDrum' || n === 'maDrumC').map(n => [n, KIT.items[n].length])
    : null;
  if (C && C.hollow && H.interior) C.ixItem = H.interior;

  const HT = F.hs.reduce((a, b) => a + b, 0);
  const Y0 = F.plinth, lit = !!(S.lit && vLit());
  const fanWin = H.slots['F.0.0'] === 'winFanArch' || H.slots['F.1.0'] === 'winFanArch';
  const qw = H.slots.quoins === 'quoinRustic' ? 0.52 : 0.44;
  const graftCtx = { door: null, wins: [], roof: null, yard: null };

  vnReg('Modular Marr house, ' + H.wealth + ' (' + F.kind + ', ' + F.storeys + ' st)', 0, 0, Math.max(H.lot.w, H.lot.d) / 2, Y0 + HT + 3.8,
    { type: ['residence'], wealth: H.wealth, lit: !!S.lit });

  const body = (x, y, z, w, h, d, c, wt) => vnBody('vPlaster', x, y, z, w, h, d, 0, c, { t: wt || 0.28 });
  const stringCourses = (x, z, w, d) => {
    let yy = Y0;
    for (let i = 0; i < F.storeys - 1; i++) {
      yy += F.hs[i];
      maBand(x, yy, z, w, d, 0, i === 0 ? col.cantera : col.orange, 0.14, 0.2, i === 0 ? 'maCantera' : 'vPlaster');
    }
    if (F.storeys === 1 && F.hasStringCourse) {
      maBand(x, Y0 + F.hs[0] - 0.2, z, w, d, 0, col.orange, 0.1, 0.18);
    }
  };

  /* ---------------------------------------------------------------- 1. CREOLE COTTAGE (poor) */
  if (F.kind === 'creole_cottage') {
    const zf = F.cz + F.D / 2, dx = F.cx - F.W * 0.18;
    MARMOD_DRAW.creolePierBase(F.cx, F.cz, F.W, F.D, Y0, col);
    body(F.cx, Y0, F.cz, F.W, HT, F.D, col.wash, 0.25);
    if (H.slots.zocalo === 'zocaloOxblood') MARMOD_DRAW.zocaloBand(F.cx, Y0, F.cz, F.W, F.D, 0.72, col, [[dx, 1.15], [-dx, 1.15]]);
    /* stoop porch & eave brackets */
    const pd = 1.55;
    vB('vWood', F.cx, Y0 - 0.14, zf + pd / 2, F.W - 0.4, 0.14, pd, 0, col.wood);
    for (let k = 0; k < 5; k++) {
      const px = F.cx - (F.W - 1.0) / 2 + k * (F.W - 1.0) / 4;
      vB('vClayB', px, -0.1, zf + pd - 0.2, 0.38, Y0, 0.38, 0, col.brick);
      vPst('vPost', px, Y0, zf + pd - 0.2, 0.08, HT - 0.08, col.wood);
    }
    vnStairs(dx, 0, zf + pd + 0.55, 0, 1.45, Y0, 4, 'vClayB', col.brick);
    MARMOD_DRAW.eaveBrackets(F.cx, Y0 + HT, zf, F.W, pd, col);
    vnGableRoof(F.cx, Y0 + HT, F.cz + pd / 2, F.D + pd, F.W, 2.15, Math.PI / 2, 'maGableTile', col.tile, 0.35, 'vGablePl', col.wash, 0.18);
    vnDoor(dx, Y0, zf, 0, 1.1, 2.3, 'vWood', col.orange, col.wood, false);
    maShutterWin(-dx, Y0 + 0.78, zf, 0, 1.05, 1.45, false, col.cantera, col.shutter, null);
    for (const sx of [-1, 1]) {
      const wx = F.cx + sx * (F.W * 0.36);
      maShutterWin(wx, Y0 + 0.78, zf, 0, 1.0, 1.45, false, col.cantera, col.shutter, null);
      graftCtx.wins.push({ x: wx, y: Y0 + 0.78, z: zf, ry: 0, w: 1.0, h: 1.45 });
    }
    graftCtx.door = { x: dx, y: Y0, z: zf, ry: 0, w: 1.1, h: 2.3 };
    graftCtx.yard = { x: F.cx + F.W * 0.32, y: 0, z: zf + pd + 0.5, ry: 0 };
  }

  /* ---------------------------------------------------------------- 2. SHOTGUN DOUBLE (poor) */
  else if (F.kind === 'shotgun_double') {
    const zf = F.cz + F.D / 2, dOff = F.W * 0.22, hw = F.W / 2;
    MARMOD_DRAW.creolePierBase(F.cx, F.cz, F.W, F.D, Y0, col);
    body(F.cx, Y0, F.cz, F.W, HT, F.D, col.wash, 0.25);
    /* twin front-facing gables + stoop porch with brackets */
    const pd = 1.6;
    vB('vWood', F.cx, Y0 - 0.14, zf + pd / 2, F.W - 0.2, 0.14, pd, 0, col.wood);
    for (let k = 0; k < 4; k++) {
      const px = F.cx - (F.W - 0.8) / 2 + k * (F.W - 0.8) / 3;
      vB('vClayB', px, -0.1, zf + pd - 0.18, 0.38, Y0, 0.38, 0, col.brick);
      vPst('vIron', px, Y0, zf + pd - 0.18, 0.055, HT - 0.06, col.iron);
    }
    MARMOD_DRAW.eaveBrackets(F.cx, Y0 + HT, zf, F.W, pd, col);
    for (const sx of [-1, 1]) {
      vnGableRoof(F.cx + sx * hw / 2, Y0 + HT, F.cz + pd / 2, hw, F.D + pd, 1.55, 0, 'maGableTile', col.tile, 0.28, 'vGablePl', col.wash, 0.16);
      vnStairs(F.cx + sx * dOff, 0, zf + pd + 0.52, 0, 1.35, Y0, 3, 'vClayB', col.brick);
      vnDoor(F.cx + sx * dOff, Y0, zf, 0, 1.05, 2.25, 'vWood', col.orange, col.wood, false);
      const wx = F.cx + sx * (F.W * 0.39);
      maShutterWin(wx, Y0 + 0.75, zf, 0, 0.95, 1.45, false, col.cantera, col.shutter, null);
      graftCtx.wins.push({ x: wx, y: Y0 + 0.75, z: zf, ry: 0, w: 0.95, h: 1.45 });
    }
    vnChimney(F.cx, Y0 + HT + 1.2, F.cz - 1.4, 1.6, 0.2, true);
    graftCtx.door = { x: F.cx - dOff, y: Y0, z: zf, ry: 0, w: 1.05, h: 2.25 };
  }

  /* ---------------------------------------------------------------- 3. ROOKERY TENEMENT (poor, U-plan working yard) */
  else if (F.kind === 'rookery_tenement') {
    vB('maCantera', 0, -0.1, F.cz, F.W + 0.4, Y0 + 0.1, F.D + 0.4, 0, col.canteraDark);
    const rw = F.wings[0], ww = F.wings[1], ew = F.wings[2];
    body(rw.cx, Y0, rw.cz, rw.w, HT, rw.d, col.wash, 0.25);
    stringCourses(rw.cx, rw.cz, rw.w, rw.d);
    vnDoor(0, Y0, rw.cz + rw.d / 2, 0, 1.15, 2.2, 'maCantera', col.canteraDark, col.wood, false);

    for (const wg of [ww, ew]) {
      const wzf = wg.cz + wg.d / 2;
      body(wg.cx, Y0, wg.cz, wg.w, HT, wg.d, col.wash2, 0.25);
      stringCourses(wg.cx, wg.cz, wg.w, wg.d);
      vnDoor(wg.cx, Y0, wzf, 0, 1.1, 2.2, 'maCantera', col.canteraDark, col.wood);
      let yy = Y0 + F.hs[0];
      for (let st = 1; st < F.storeys; st++) {
        maBalcony(wg.cx, yy + 0.08, wzf, 0, 2.2, 0.72, col.canteraDark, col.iron);
        maShutterWin(wg.cx, yy + 0.55, wzf, 0, 1.15, 1.55, false, col.canteraDark, col.shutter, null);
        yy += F.hs[st];
      }
    }
    const zBackR = rw.cz - rw.d * 0.5, zInR = rw.cz + rw.d * 0.5, zFrontR = ww.cz + ww.d * 0.5, hxR = F.W * 0.5;
    const uPolyR = [
      [-hxR, zBackR], [hxR, zBackR], [hxR, zFrontR], [hxR - ew.w, zFrontR],
      [hxR - ew.w, zInR], [-hxR + ww.w, zInR], [-hxR + ww.w, zFrontR], [-hxR, zFrontR]
    ];
    if (!marmodSkeletonRoof(uPolyR, null, Y0 + HT, 0.62, 0.30, col)) {
      vnHipRoof('maHipTile', rw.cx, Y0 + HT, rw.cz, rw.w, rw.d, 1.75, 0, col.tile, 0.3);
      for (const wg of [ww, ew]) vnHipRoof('maHipTile', wg.cx, Y0 + HT, wg.cz, wg.w, wg.d, 1.5, 0, col.tile, 0.28);
    }
    /* courtyard timber galleries along rear block */
    let gy = Y0 + F.hs[0];
    for (let st = 1; st < F.storeys; st++) {
      const gz = rw.cz + rw.d / 2 + 0.55;
      vB('vWood', 0, gy, gz, F.courtyard.w, 0.14, 1.1, 0, col.wood);
      vB('vIron', 0, gy + 0.85, gz + 0.5, F.courtyard.w, 0.04, 0.04, 0, col.iron);
      for (const x of [-2.6, 0, 2.6]) {
        if (st === 1) vPst('vPost', x, Y0, gz + 0.48, 0.09, HT, col.wood);
        maShutterWin(x, gy + 0.5, rw.cz + rw.d / 2, 0, 1.0, 1.4, false, col.orange, col.shutter, null);
      }
      gy += F.hs[st];
    }
    /* street screen wall with arched carriage entry + mandatory working yard */
    const screenW = F.W - 2 * ww.w;
    vB('vPlaster', 0, Y0, F.frontZ - 0.18, screenW, 3.05, 0.34, 0, col.wash);
    vBq('maTileB', 0, Y0 + 3.16, F.frontZ - 0.18, screenW + 0.2, 0.14, 0.6, vQ(0.15, 0, 0), col.tile);
    maArch(0, Y0, F.frontZ - 0.18, 0, 3.0, 2.55, { fill: 'O', band: col.canteraDark, bw: 0.15 });
    MARMOD_DRAW.drawCourtyard(H.slots.patio, F.courtyard.cx, Y0, F.courtyard.cz, F.courtyard.w, F.courtyard.d, false);
    graftCtx.door = { x: ww.cx, y: Y0, z: ww.cz + ww.d / 2, ry: 0, w: 1.1, h: 2.2 };
  }

  /* ---------------------------------------------------------------- 4. ARCADED ROW (middle, street-wall flush) */
  else if (F.kind === 'arcaded_row') {
    const zf = F.frontZ;
    vB('maCantera', F.cx, -0.1, F.cz, F.W + 0.4, Y0 + 0.1, F.D + 2.1, 0, col.cantera);
    body(F.cx, Y0, F.cz, F.W, HT, F.D, col.wash, 0.28);
    MARMOD_DRAW.zocaloBand(F.cx, Y0, F.cz, F.W, F.D, F.zocaloH, col, [[0, 2.3]]);
    maQuoins(F.cx, Y0, F.cz, F.W, HT, F.D, 0, col.cantera, qw);
    stringCourses(F.cx, F.cz, F.W, F.D);
    const rTop = MARMOD_DRAW.drawRoof(H, F.cx, Y0 + HT, F.cz, F.W, F.D, col);

    /* ground maCantera shopfront arcade: central shop portal + flanked arched shop windows above zocalo */
    for (let k = 0; k <= 3; k++) {
      const px = F.cx - F.W / 2 + 0.35 + k * (F.W - 0.7) / 3;
      vB('maCantera', px, Y0, zf + 0.1, 0.56, F.hs[0], 0.28, 0, col.cantera);
    }
    maArch(0, Y0, zf, 0, 2.1, 3.05, { fill: 'DOOR', band: col.cantera, key: col.orange, leafC: col.wood, bw: 0.16, front: true });
    const wy0 = Y0 + F.zocaloH + 0.12, wh0 = Math.max(1.45, 3.05 - F.zocaloH - 0.12);
    for (const sx of [-1, 1]) {
      const wx = sx * (F.W * 0.31);
      maArch(wx, wy0, zf, 0, 2.05, wh0, { fill: 'G', band: col.orange, key: col.cantera, bw: 0.15 });
      graftCtx.wins.push({ x: wx, y: wy0, z: zf, ry: 0, w: 2.05, h: wh0 });
    }
    /* upper storeys: NOLA single iron gallery or corbelled stone balconies */
    if (H.slots.gallery === 'galIron1') {
      MARMOD_DRAW.nolaGallery(F.cx, Y0, zf, 0, F.W - 0.3, 1.7, F.hs, col);
    }
    let yy = Y0 + F.hs[0];
    for (let st = 1; st < F.storeys; st++) {
      for (const bx of [-F.W * 0.31, 0, F.W * 0.31]) {
        if (H.slots.gallery === 'galBalconies') maBalcony(bx, yy + 0.1, zf, 0, 2.35, 0.78, col.cantera, col.iron);
        maArch(bx, yy + 0.2, zf, 0, 1.35, 2.3, { fill: 'G', band: col.cantera, shutters: col.shutter, bw: 0.12 });
      }
      yy += F.hs[st];
    }
    graftCtx.door = { x: 0, y: Y0, z: zf, ry: 0, w: 2.1, h: 3.05 };
    graftCtx.roof = { x: F.cx, y: rTop, z: F.cz, w: F.W, d: F.D, ry: 0 };
  }

  /* ---------------------------------------------------------------- 5. ZAGUAN PATIO HOUSE (middle, street-wall flush + L/U patio) */
  else if (F.kind === 'zaguan_patio') {
    vB('maCantera', 0, -0.1, F.cz, F.W + 0.4, Y0 + 0.1, F.D + 0.5, 0, col.cantera);
    const fw = F.wings[0], zf = F.frontZ;
    body(fw.cx, Y0, fw.cz, fw.w, HT, fw.d, col.wash, 0.28);
    MARMOD_DRAW.zocaloBand(fw.cx, Y0, fw.cz, fw.w, fw.d, F.zocaloH, col, [[0, 2.5]]);
    maQuoins(fw.cx, Y0, fw.cz, fw.w, HT, fw.d, 0, col.cantera, qw);
    stringCourses(fw.cx, fw.cz, fw.w, fw.d);

    /* non-hollow framing wings (solid patio wings with room-backed courtyard windows) + rear boundary wall */
    for (let wi = 1; wi < F.wings.length; wi++) {
      const wg = F.wings[wi];
      vB('vPlaster', wg.cx, Y0, wg.cz, wg.w, HT, wg.d, 0, col.wash);
      maBand(wg.cx, Y0 + F.hs[0], wg.cz, wg.w, wg.d, 0, col.orange, 0.1, 0.18);
    }
    const rfZ = H.slots['F.roof'];
    const hasParZ = rfZ === 'roofParapetTile' || rfZ === 'roofEspadana';
    const insZ = hasParZ ? 0.28 : 0.0;
    const zFrontZ = fw.cz + fw.d * 0.5 - insZ, zInZ = fw.cz - fw.d * 0.5 + insZ;
    const zRearZ = F.wings[1].cz - F.wings[1].d * 0.5 + insZ, hxZ = F.W * 0.5 - insZ;
    const swZ = F.wings[1].w - 2 * insZ;
    let zPoly;
    if (F.wings.length === 3) {
      zPoly = [
        [-hxZ, zRearZ], [-hxZ + swZ, zRearZ], [-hxZ + swZ, zInZ], [hxZ - swZ, zInZ],
        [hxZ - swZ, zRearZ], [hxZ, zRearZ], [hxZ, zFrontZ], [-hxZ, zFrontZ]
      ];
    } else if (F.wings[1].cx < 0) {
      zPoly = [
        [-hxZ, zRearZ], [-hxZ + swZ, zRearZ], [-hxZ + swZ, zInZ],
        [hxZ, zInZ], [hxZ, zFrontZ], [-hxZ, zFrontZ]
      ];
    } else {
      zPoly = [
        [hxZ - swZ, zRearZ], [hxZ, zRearZ], [hxZ, zFrontZ],
        [-hxZ, zFrontZ], [-hxZ, zInZ], [hxZ - swZ, zInZ]
      ];
    }
    let rTop = Y0 + HT + (hasParZ ? 0.90 : 1.85);
    if (hasParZ) {
      maParapet(fw.cx, Y0 + HT, fw.cz, fw.w, fw.d, 0, col.wash, col.cantera, 0.80, rfZ === 'roofEspadana');
      for (let wi = 1; wi < F.wings.length; wi++) {
        const wg = F.wings[wi];
        maParapet(wg.cx, Y0 + HT, wg.cz, wg.w, wg.d, 0, col.wash, col.cantera, 0.78, false);
      }
      if (rfZ === 'roofEspadana') {
        maEspadana(fw.cx, Y0 + HT + 0.82, zf - 0.24, 0, Math.min(5.8, fw.w * 0.44), 3.1, col.wash, col.cantera, 2);
      }
    }
    if (!marmodSkeletonRoof(zPoly, null, Y0 + HT + (hasParZ ? 0.16 : 0.0), 0.58, hasParZ ? 0.08 : 0.30, col)) {
      rTop = MARMOD_DRAW.drawRoof(H, fw.cx, Y0 + HT, fw.cz, fw.w, fw.d, col);
      for (let wi = 1; wi < F.wings.length; wi++) {
        const wg = F.wings[wi];
        vnHipRoof('maHipTile', wg.cx, Y0 + HT, wg.cz, wg.w, wg.d, 1.5, 0, col.tile, 0.28);
      }
    }

    const backZ = F.cz - F.D / 2 + 0.18;
    vB('vPlaster', F.courtyard.cx, Y0, backZ, F.courtyard.w + 0.8, 2.75, 0.34, 0, col.wash);
    vBq('maTileB', F.courtyard.cx, Y0 + 2.86, backZ, F.courtyard.w + 1.0, 0.14, 0.58, vQ(-0.15, 0, 0), col.tile);
    if (F.wings.length === 2) {
      /* close open flank of L-patio with tapia garden wall */
      const openSign = F.wings[1].cx < 0 ? 1 : -1;
      vB('vPlaster', openSign * (F.W / 2 - 0.18), Y0, F.courtyard.cz, 0.34, 2.75, F.courtyard.d + 0.8, 0, col.wash);
    }
    MARMOD_DRAW.drawCourtyard(H.slots.patio, F.courtyard.cx, Y0, F.courtyard.cz, F.courtyard.w, F.courtyard.d, false);

    /* street facade: studded zaguan carriage portal + reja windows above zocalo + upper balconies */
    maCanteraPortal(0, Y0, zf, 0, 2.2, 3.05, col.cantera, col.orange, col.wood, { pediment: false, front: true, lamps: false });
    const wy0 = Y0 + F.zocaloH + 0.12;
    for (const bx of [-5.2, -2.7, 2.7, 5.2]) {
      MARMOD_DRAW.maRejaWin(bx, wy0, zf, 0, 1.2, 1.5, false, col, fanWin);
      graftCtx.wins.push({ x: bx, y: wy0, z: zf, ry: 0, w: 1.2, h: 1.5 });
    }
    for (const bx of [-5.0, 0, 5.0]) {
      maBalcony(bx, Y0 + F.hs[0] + 0.1, zf, 0, 2.6, 0.78, col.cantera, col.iron);
      maArch(bx, Y0 + F.hs[0] + 0.2, zf, 0, 1.4, 2.35, { fill: 'G', band: col.cantera, shutters: col.shutter, bw: 0.13 });
    }
    graftCtx.door = { x: 0, y: Y0, z: zf, ry: 0, w: 2.2, h: 3.05 };
    graftCtx.roof = { x: fw.cx, y: rTop, z: fw.cz, w: fw.w, d: fw.d, ry: 0 };
  }

  /* ---------------------------------------------------------------- 6. XAMFRA CORNER (middle, 45-degree chamfer + maMirador) */
  else if (F.kind === 'xamfra_corner') {
    const zf = F.frontZ, xf = F.cx + F.W / 2, dx = F.cx - F.W * 0.2;
    vB('maCantera', F.cx + 0.3, -0.1, F.cz, F.W + 1.2, Y0 + 0.1, F.D + 1.2, 0, col.cantera);
    body(F.cx, Y0, F.cz, F.W, HT + 0.2, F.D, col.wash, 0.28);
    MARMOD_DRAW.zocaloBand(F.cx, Y0, F.cz, F.W, F.D, F.zocaloH, col, [[dx, 2.4]]);
    maQuoins(F.cx, Y0, F.cz, F.W, HT + 0.2, F.D, 0, col.cantera, qw);
    stringCourses(F.cx, F.cz, F.W, F.D);
    const rTop = MARMOD_DRAW.drawRoof(H, F.cx, Y0 + HT + 0.2, F.cz, F.W, F.D, col, { roofId: 'roofParapetTile' });

    /* 45-degree Barcelona chamfered corner pier + glazed maMirador oriel bay facing +x,+z cleanly outside wall slabs */
    const cxC = xf - 0.12, czC = zf - 0.12;
    vB('maCantera', cxC + 0.22, Y0, czC + 0.22, 2.35, F.hs[0], 0.95, Math.PI / 4, col.cantera);
    maMirador(cxC + 0.26, Y0 + F.hs[0] + 0.28, czC + 0.26, Math.PI / 4, 2.55, F.hs[1] - 0.28, 1.05, col.wood, col.cantera, col.tile, false);
    if (F.storeys >= 3) {
      maBalcony(cxC + 0.26, Y0 + F.hs[0] + F.hs[1] + 0.18, czC + 0.26, Math.PI / 4, 2.5, 0.82, col.cantera, col.iron);
    }

    /* street facade (+z) & cross-street flank (+x): flush maMirador + portal + rejas */
    maCanteraPortal(dx, Y0, zf, 0, 2.1, 3.05, col.cantera, col.orange, col.wood, { pediment: false, front: true, lamps: false });
    const wy0 = Y0 + F.zocaloH + 0.12;
    MARMOD_DRAW.maRejaWin(F.cx + 1.5, wy0, zf, 0, 1.3, 1.55, false, col, fanWin);
    MARMOD_DRAW.maRejaWin(xf, wy0, F.cz - 2.0, Math.PI / 2, 1.3, 1.55, false, col, fanWin);
    maMirador(dx, Y0 + F.hs[0] + 0.25, zf, 0, 3.1, F.hs[1] - 0.25, 0.9, col.wood, col.cantera, col.tile, false);
    maBalcony(F.cx + 1.5, Y0 + F.hs[0] + 0.14, zf, 0, 2.3, 0.76, col.cantera, col.iron);
    maArch(F.cx + 1.5, Y0 + F.hs[0] + 0.22, zf, 0, 1.3, 2.25, { fill: 'G', band: col.cantera, shutters: col.shutter, bw: 0.12 });
    if (F.storeys >= 3) {
      const y2 = Y0 + F.hs[0] + F.hs[1];
      for (const bx of [dx, F.cx + 1.5]) {
        maBalcony(bx, y2 + 0.12, zf, 0, 2.4, 0.75, col.cantera, col.iron);
        maArch(bx, y2 + 0.2, zf, 0, 1.3, 2.15, { fill: 'G', band: col.cantera, shutters: col.shutter, bw: 0.12 });
      }
    }
    graftCtx.door = { x: dx, y: Y0, z: zf, ry: 0, w: 2.1, h: 3.05 };
    graftCtx.wins.push({ x: F.cx + 1.5, y: wy0, z: zf, ry: 0, w: 1.3, h: 1.55 });
    graftCtx.roof = { x: F.cx, y: rTop, z: F.cz, w: F.W, d: F.D, ry: 0 };
  }

  /* ---------------------------------------------------------------- 7. BRUGES CANAL HOUSE (middle, stepped gable + water-gate) */
  else if (F.kind === 'bruges_canal_house') {
    const zf = F.frontZ, zb = F.cz - F.D / 2;
    vB('maCantera', F.cx, -0.25, F.cz, F.W + 0.45, Y0 + 0.25, F.D + 0.5, 0, col.canteraDark);
    if (F.wings && F.wings.length === 2) {
      for (let wi = 0; wi < 2; wi++) {
        const wg = F.wings[wi], wc = wi === 0 ? col.wash : col.wash2;
        body(wg.cx, Y0, wg.cz, wg.w, HT, wg.d, wc, 0.28);
        MARMOD_DRAW.zocaloBand(wg.cx, Y0, wg.cz, wg.w, wg.d, F.zocaloH, col, [[wg.cx, 2.1]]);
        maQuoins(wg.cx, Y0, wg.cz, wg.w, HT, wg.d, 0, col.cantera, 0.42);
        stringCourses(wg.cx, wg.cz, wg.w, wg.d);
        MARMOD_DRAW.drawRoof(H, wg.cx, Y0 + HT, wg.cz, wg.w, wg.d, col, { roofId: 'roofSteppedGable', wash: wc });
        if (wi === 0) {
          maCanteraPortal(wg.cx, Y0, zf, 0, 1.85, 2.9, col.cantera, col.orange, col.wood, { pediment: false, front: true, lamps: false });
          maMirador(wg.cx, Y0 + F.hs[0] + 0.22, zf, 0, 2.9, F.hs[1] - 0.3, 0.88, col.wood, col.cantera, col.tile, false);
        } else {
          maArch(wg.cx, Y0, zf, 0, 1.85, 2.85, { fill: 'DOOR', band: col.cantera, leafC: col.wood, bw: 0.15 });
          maBalcony(wg.cx, Y0 + F.hs[0] + 0.1, zf, 0, 3.6, 0.76, col.cantera, col.iron);
          for (const ox of [-1.05, 1.05]) maArch(wg.cx + ox, Y0 + F.hs[0] + 0.18, zf, 0, 1.15, 2.2, { fill: 'G', band: col.cantera, shutters: col.shutter, bw: 0.11 });
        }
      }
      /* barred canal water-gate on rear canal quay face (-z) */
      maArch(F.wings[1].cx, Y0, zb, Math.PI, 2.3, 2.25, { fill: 'O', band: col.cantera, reja: col.iron, bw: 0.16 });
      graftCtx.door = { x: F.wings[0].cx, y: Y0, z: zf, ry: 0, w: 1.85, h: 2.9 };
    } else {
      const dx = F.cx - 1.2;
      body(F.cx, Y0, F.cz, F.W, HT, F.D, col.wash, 0.28);
      MARMOD_DRAW.zocaloBand(F.cx, Y0, F.cz, F.W, F.D, F.zocaloH, col, [[dx, 2.25]]);
      maQuoins(F.cx, Y0, F.cz, F.W, HT, F.D, 0, col.cantera, qw);
      stringCourses(F.cx, F.cz, F.W, F.D);
      MARMOD_DRAW.drawRoof(H, F.cx, Y0 + HT, F.cz, F.W, F.D, col, { roofId: 'roofSteppedGable' });
      maCanteraPortal(dx, Y0, zf, 0, 1.95, 2.95, col.cantera, col.orange, col.wood, { pediment: false, front: true, lamps: false });
      const wy0 = Y0 + F.zocaloH + 0.12;
      MARMOD_DRAW.maRejaWin(F.cx + 2.2, wy0, zf, 0, 1.25, 1.5, false, col, fanWin);
      maBalcony(F.cx, Y0 + F.hs[0] + 0.1, zf, 0, 4.8, 0.8, col.cantera, col.iron);
      for (const ox of [-1.5, 1.5]) maArch(F.cx + ox, Y0 + F.hs[0] + 0.18, zf, 0, 1.3, 2.25, { fill: 'G', band: col.cantera, shutters: col.shutter, bw: 0.12 });
      /* barred canal water-gate on rear canal quay face (-z) */
      maArch(F.cx + 1.4, Y0, zb, Math.PI, 2.4, 2.25, { fill: 'O', band: col.cantera, reja: col.iron, bw: 0.16 });
      graftCtx.door = { x: dx, y: Y0, z: zf, ry: 0, w: 1.95, h: 2.95 };
      graftCtx.wins.push({ x: F.cx + 2.2, y: wy0, z: zf, ry: 0, w: 1.25, h: 1.5 });
    }
    vnStairs(graftCtx.door.x, 0, zf + 0.8, 0, 2.6, Y0, 3, 'maCantera', col.cantera);
  }

  /* ---------------------------------------------------------------- 8. NOLA GALLERY MANSION (rich, 2-3 tier iron lacework) */
  else if (F.kind === 'nola_gallery_mansion') {
    const zf = F.frontZ;
    vB('maCantera', 0, -0.1, 0, F.W + 0.6, Y0 + 0.1, H.lot.d - 0.8, 0, col.cantera);
    body(F.cx, Y0, F.cz, F.W, HT, F.D, col.wash, 0.30);
    MARMOD_DRAW.zocaloBand(F.cx, Y0, F.cz, F.W, F.D, F.zocaloH, col, [[0, 2.8]]);
    maQuoins(F.cx, Y0, F.cz, F.W, HT, F.D, 0, col.cantera, qw);
    stringCourses(F.cx, F.cz, F.W, F.D);
    const rTop = MARMOD_DRAW.drawRoof(H, F.cx, Y0 + HT, F.cz, F.W, F.D, col, { frontEspadana: H.slots['F.roof'] === 'roofEspadana' });

    /* 2- or 3-tier NOLA cast-iron lacework gallery in charcoal / carriage-green with hanging ferns */
    MARMOD_DRAW.nolaGallery(F.cx, Y0, zf, 0, F.W - 0.35, 1.95, F.hs, col);
    maCanteraPortal(0, Y0, zf, 0, 2.3, 3.35, col.cantera, col.orange, col.wood, { pediment: true, front: true, lit: lit });
    vnStairs(0, 0, zf + 0.95, 0, 3.6, Y0, 3, 'maCantera', col.cantera);

    const wy0 = Y0 + F.zocaloH + 0.1;
    for (const bx of [-6.0, -3.1, 3.1, 6.0]) {
      MARMOD_DRAW.maRejaWin(bx, wy0, zf, 0, 1.3, 1.7, lit, col, true);
      graftCtx.wins.push({ x: bx, y: wy0, z: zf, ry: 0, w: 1.3, h: 1.7 });
      let yy = Y0 + F.hs[0];
      for (let st = 1; st < F.storeys; st++) {
        maArch(bx, yy + 0.15, zf, 0, 1.4, 2.55, { fill: lit ? 'L' : 'G', band: col.cantera, shutters: col.shutter, bw: 0.13 });
        yy += F.hs[st];
      }
    }
    /* enclosed rear walled pleasure garden (Korta de Plejar) */
    const gc = F.courtyard, backZ = gc.cz - gc.d / 2 - 0.2;
    vB('vPlaster', 0, Y0, backZ, F.W, 2.6, 0.36, 0, col.wash);
    vBq('maTileB', 0, Y0 + 2.72, backZ, F.W + 0.2, 0.14, 0.58, vQ(-0.15, 0, 0), col.tile);
    for (const sx of [-1, 1]) vB('vPlaster', sx * (F.W / 2 - 0.18), Y0, gc.cz, 0.36, 2.6, gc.d + 0.5, 0, col.wash);
    MARMOD_DRAW.drawCourtyard('patioPleasure', gc.cx, Y0, gc.cz, gc.w, gc.d, lit);
    graftCtx.door = { x: 0, y: Y0, z: zf, ry: 0, w: 2.3, h: 3.35 };
    graftCtx.roof = { x: F.cx, y: rTop, z: F.cz, w: F.W, d: F.D, ry: 0 };
  }

  /* ---------------------------------------------------------------- 9. BAROQUE PALACIO (rich, 4-wing O-cloister + espadana) */
  else {
    const zf = F.frontZ, fw = F.wings[0], bw = F.wings[1], ww = F.wings[2], ew = F.wings[3];
    vB('maCantera', 0, -0.1, F.cz, F.W + 0.6, Y0 + 0.1, F.D + 0.6, 0, col.cantera);
    for (const wg of [fw, bw]) {
      body(wg.cx, Y0, wg.cz, wg.w, HT, wg.d, col.wash, 0.30);
      MARMOD_DRAW.zocaloBand(wg.cx, Y0, wg.cz, wg.w, wg.d, F.zocaloH, col, wg === fw ? [[0, 3.2]] : [[0, 2.4]]);
      stringCourses(wg.cx, wg.cz, wg.w, wg.d);
      maParapet(wg.cx, Y0 + HT, wg.cz, wg.w, wg.d, 0, col.wash, col.cantera, 0.82, true);
    }
    for (const wg of [ww, ew]) {
      vB('vPlaster', wg.cx, Y0, wg.cz, wg.w, HT, wg.d, 0, col.wash);
      maBand(wg.cx, Y0 + F.hs[0], wg.cz, wg.w, wg.d, 0, col.cantera, 0.14, 0.22, 'maCantera');
      maParapet(wg.cx, Y0 + HT, wg.cz, wg.w, wg.d, 0, col.wash, col.cantera, 0.8, false);
    }
    if (H.slots['F.roof'] === 'roofEspadana') {
      maEspadana(fw.cx, Y0 + HT + 0.82, zf - 0.24, 0, Math.min(5.8, fw.w * 0.44), 3.1, col.wash, col.cantera, 2);
    }
    /* Unified 4-corner O-cloister Straight-Skeleton valley roof (two symmetric U-halves flush-mitered at z = ww.cz) */
    const insP = 0.28, hxP = F.W * 0.5 - insP, cwP = ww.w - 2 * insP;
    const zFrontP = fw.cz + fw.d * 0.5 - insP, zFrontInP = fw.cz - fw.d * 0.5 + insP;
    const zBackP = bw.cz - bw.d * 0.5 + insP, zBackInP = bw.cz + bw.d * 0.5 - insP, zMidP = ww.cz;
    const frontUPoly = [
      [-hxP, zMidP], [-hxP + cwP, zMidP], [-hxP + cwP, zFrontInP], [hxP - cwP, zFrontInP],
      [hxP - cwP, zMidP], [hxP, zMidP], [hxP, zFrontP], [-hxP, zFrontP]
    ];
    const backUPoly = [
      [-hxP, zBackP], [hxP, zBackP], [hxP, zMidP], [hxP - cwP, zMidP],
      [hxP - cwP, zBackInP], [-hxP + cwP, zBackInP], [-hxP + cwP, zMidP], [-hxP, zMidP]
    ];
    const wFrontU = (typeof KROOF !== 'undefined' && KROOF) ? KROOF.gableWeights(8, [0, 4]) : null;
    const wBackU = (typeof KROOF !== 'undefined' && KROOF) ? KROOF.gableWeights(8, [2, 6]) : null;
    const okF = marmodSkeletonRoof(frontUPoly, wFrontU, Y0 + HT + 0.16, 0.56, 0.08, col);
    const okB = okF ? marmodSkeletonRoof(backUPoly, wBackU, Y0 + HT + 0.16, 0.56, 0.08, col) : null;
    if (!okF || !okB) {
      for (const wg of [fw, bw]) vnHipRoof('maHipTile', wg.cx, Y0 + HT + 0.16, wg.cz, wg.w - 0.6, wg.d - 0.6, 1.75, 0, col.tile, 0.1);
      for (const wg of [ww, ew]) vnHipRoof('maHipTile', wg.cx, Y0 + HT + 0.15, wg.cz, wg.w - 0.5, wg.d - 0.5, 1.55, 0, col.tile, 0.1);
    }
    maQuoins(0, Y0, F.cz, F.W, HT, F.D, 0, col.cantera, 0.54);

    /* Mixtilinear carved maCantera Baroque portal + flanking ashlar ground loggia arches */
    maCanteraPortal(0, Y0, zf, 0, 2.6, 3.65, col.cantera, col.orange, col.wood, { pediment: true, front: true, lit: lit });
    /* Mixtilinear stepped shoulder bosses flanking the Baroque arch head */
    for (const sx of [-1, 1]) {
      vB('maCantera', sx * 1.95, Y0 + 3.45, zf + 0.18, 0.55, 0.42, 0.32, 0, col.orange);
      kput('maUrnAz', [sx * 2.25, Y0 + 4.55, zf + 0.2], null, [0.26, 0.46, 0.26], col.azulejo);
    }
    vnStairs(0, 0, zf + 0.95, 0, 4.4, Y0, 3, 'maCantera', col.cantera);

    const wy0 = Y0 + F.zocaloH + 0.12, logH = Math.max(1.65, 3.35 - F.zocaloH);
    for (const sx of [-1, 1]) {
      for (const ox of [4.4, 8.0]) {
        const bx = sx * ox;
        maArch(bx, wy0, zf, 0, 2.0, logH, { fill: lit ? 'L' : 'G', band: col.cantera, key: col.orange, reja: col.iron, bw: 0.16 });
        graftCtx.wins.push({ x: bx, y: wy0, z: zf, ry: 0, w: 2.0, h: logH });
        maBalcony(bx, Y0 + F.hs[0] + 0.14, zf, 0, 2.55, 0.82, col.cantera, col.iron);
        maArch(bx, Y0 + F.hs[0] + 0.24, zf, 0, 1.45, 2.65, { fill: lit ? 'L' : 'G', band: col.cantera, shutters: col.shutter, bw: 0.14 });
      }
    }
    /* inner pleasure courtyard (Korta de Plejar) + cloister arcade + rear wing doorway */
    MARMOD_DRAW.drawCourtyard('patioPleasure', F.courtyard.cx, Y0, F.courtyard.cz, F.courtyard.w, F.courtyard.d, lit);
    maArcade(0, Y0, fw.cz - fw.d / 2, Math.PI, 3, 2.3, 3.15, 0.52, col.cantera, col.orange, { col: true, fill: lit ? 'L' : 'G' });
    maArch(0, Y0, bw.cz + bw.d / 2, 0, 2.1, 3.05, { fill: 'DOOR', band: col.cantera, leafC: col.wood, bw: 0.16, lit: lit });
    for (const sx of [-1, 1]) maArch(sx * 4.2, Y0 + 0.4, bw.cz + bw.d / 2, 0, 1.8, 2.4, { fill: lit ? 'L' : 'G', band: col.orange, bw: 0.14 });

    graftCtx.door = { x: 0, y: Y0, z: zf, ry: 0, w: 2.6, h: 3.65 };
    graftCtx.roof = { x: fw.cx, y: Y0 + HT + 0.92, z: fw.cz, w: fw.w, d: fw.d, ry: 0 };
  }

  /* Opt-in cross-kit detail grafts (88g) */
  if (typeof izGraftDraw === 'function') izGraftDraw(H, graftCtx);

  /* Flush hollow walls, auto-add rear/side colonial windows via maHollowTidy, and build interior floors/partitions/stairs */
  if (C && C.hollow && C.hollow.length) {
    if (typeof maHollowTidy === 'function') maHollowTidy(C, snap);
    if (C.bands && typeof vnBandsDraw === 'function') vnBandsDraw(C);
    if (C._stoops && typeof vnStoopsDraw === 'function') vnStoopsDraw(C);
    vnHollowFlush(C);
    if (H.interior && H.interior.bodies && H.interior.bodies.length && typeof KratorInteriors !== 'undefined') {
      vnIxStructure(C, H.interior);
    }
    C.hollow.length = 0;
  }
}

let MARMOD_FIT_SET = false;
function marmodBuild(wealth, G, o) {
  o = o || {};
  const wi = ['poor', 'middle', 'rich'].indexOf(wealth), v = o.v | 0;
  if (!MARMOD_FIT_SET && typeof KratorInteriors !== 'undefined' && KratorInteriors.sets && VERN.interiors) {
    MARMOD_FIT_SET = true;
    MARMOD.setFit(it => KratorInteriors.sets.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' })
      .buildings.every(B => { const R = B.report || {}; return !(R.warnings || []).length && !(R.unreached || []).length && !(R.dropped || []).length; }));
  }
  const baseSeed = wealth === 'poor' ? 10071 : wealth === 'middle' ? 10081 : 10091;
  const seed = o.seed != null ? o.seed : KMODHOUSE.seedFor(baseSeed, wi, v);
  const H = o.house || MARMOD.house({
    wealth: wealth, seed: seed, id: o.id != null ? o.id : 'mar_mod_' + wealth + '#' + v,
    world: o.world, kind: o.kind, detailMix: o.detailMix
  });
  G.userData.xmod = H;
  marmodDraw(H);
}

function buildMarModPoor(G, o) { reseed(10071 + (o.v | 0)); marmodBuild('poor', G, o); }
function buildMarModMiddle(G, o) { reseed(10081 + (o.v | 0)); marmodBuild('middle', G, o); }
function buildMarModRich(G, o) { reseed(10091 + (o.v | 0)); marmodBuild('rich', G, o); }

VERN.def({ key: 'mar_mod_poor', name: 'Modular house — Porta Marr (poor)', family: 'dwellings',
  tags: { culture: 'marr', type: ['residence'], wealth: 'poor', lit: false }, w: 19, d: 17, h: 12, nv: 8, build: buildMarModPoor });
VERN.def({ key: 'mar_mod_middle', name: 'Modular house — Porta Marr (middle)', family: 'dwellings',
  tags: { culture: 'marr', type: ['residence', 'trade'], wealth: 'middle', lit: false }, w: 19, d: 18, h: 14, nv: 8, build: buildMarModMiddle });
VERN.def({ key: 'mar_mod_rich', name: 'Modular house — Porta Marr (rich)', family: 'dwellings',
  tags: { culture: 'marr', type: ['residence'], wealth: 'rich', lit: true }, w: 25, d: 23, h: 15.5, nv: 8, build: buildMarModRich });
