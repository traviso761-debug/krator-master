/* ================================================================= PYLON: modular houses, the drawer & defs (88r)
   [draw]. pylmodDraw(H) builds all 10 Pylon poor/middle/rich frames with locked geometric outline families (tombstone,
   stadium, pointed_hex), industrial conduit/pipe/tank rigging, hollow vnBody interiors furnished via KratorInteriors, and
   opt-in cross-kit detail grafts via izGraftDraw(H, ctx). Seeds: 19001-19048 (zero collisions across Pylon/Iziz/Vernacular). */

function pylmodDraw(H) {
  reseed(19001 + (H.seed % 17));
  const F = H.frame, S = H.style, col = PYLMOD_DRAW.palette(H);
  const prof = S.profile, lit = !!(S.lit && vLit());
  const graftCtx = { door: null, wins: [], roof: null, yard: null };
  const hAll = F.plinth + F.hs.reduce((a, b) => a + b, 0) + 3.4;

  vnReg('Modular Pylon house, ' + H.wealth + ' (' + F.kind + ', ' + prof + ')', F.cx, F.cz,
    Math.max(H.lot.w, H.lot.d) / 2, hAll, { culture: 'pylon', style: H.wealth === 'poor' ? 'salvage' : (F.kind === 'folk_banded_box' ? 'folk' : 'neo'), wealth: H.wealth, lit: !!S.lit });

  /* ---------------------------------------------------------------- 1. CAPSULE TANK POD (poor, salvage) */
  if (F.kind === 'capsule_tank_pod') {
    const R = F.tankR, LEG = F.legH, Hc = F.hs[0], Z = F.cz;
    for (let k = 0; k < 4; k++) {
      const a = Math.PI / 4 + k * Math.PI / 2;
      vPst('vPipe', Math.sin(a) * (R * 0.72), 0, Z + Math.cos(a) * (R * 0.72), 0.13, LEG + 0.06, col.gunmetal);
    }
    kput('pyDiscR', [0, LEG - 0.06, Z], qEuler(Math.PI / 2, 0, 0), [R + 1.05, R + 1.05, 0.12], col.rust);
    const useWhite = S.wallTone === 'white_render';
    if (useWhite) {
      vPst('vTankW', 0, LEG, Z, R, Hc, col.white);
      kput('vDomeP', [0, LEG + Hc, Z], null, [R, R * 0.75, R], col.white);
    } else {
      pynTank(0, LEG, Z, R, Hc, col.rust);
    }
    for (const yy of [LEG + 1.15, LEG + 2.45, LEG + 3.7]) {
      kput('vHoop', [0, yy, Z], qEuler(Math.PI / 2, 0, 0), [R + 0.05, R + 0.05, R + 0.05], col.gunmetal);
    }
    for (let k = 0; k < 10; k++) {
      const a = k * TAU / 10;
      if (Math.abs(Math.sin(a / 2)) < 0.14) continue;
      vPst('vPipe', Math.sin(a) * (R + 0.95), LEG, Z + Math.cos(a) * (R + 0.95), 0.04, 0.98, col.gunmetal);
    }
    kput('vHoop', [0, LEG + 0.98, Z], qEuler(Math.PI / 2, 0, 0), [R + 0.95, R + 0.95, R + 0.95], col.orange);
    /* riveted steel hatch + portholes + access ladder */
    pynPorthole(0, LEG + 1.05, Z + R + 0.03, 0, 0.76, col.gunmetal, 'M', 0);
    for (const a of [-0.72, 0.72]) pynPorthole(Math.sin(a) * (R + 0.03), LEG + 2.95, Z + Math.cos(a) * (R + 0.03), a, 0.38, col.orange, 'G', 2);
    vnLadder(0, 0, Z + R + 1.25, 0, LEG + 0.1, vC(VPAL.woodPoor[0]));
    /* flat-topped corrugated salvage lean-to on -x (zero pitched thatch/tile!) */
    const lx = -(R + 1.45), lz = Z + 0.25;
    vnFrame(lx, 0, lz, 2.3, 2.25, 3.0, 0, col.gunmetal, 0.09);
    vB('vCorr', lx - 1.1, 0, lz, 0.08, 2.25, 3.0, 0, null);
    vB('vCorr', lx, 0, lz - 1.45, 2.3, 2.25, 0.08, 0, null);
    vB('vCorr', lx, 2.25, lz, 2.55, 0.1, 3.25, 0, null);
    vB('vPlaster', lx, 2.35, lz + 1.55, 2.58, 0.1, 0.16, 0, col.orange);
    PYLMOD_DRAW.drawIndustrialRig(H, 0, LEG, LEG + Hc, Z + R, R * 2, R * 2, col);
    graftCtx.yard = { x: R + 1.4, y: 0, z: Z + 1.8, ry: 0 };
  }

  /* ---------------------------------------------------------------- 2. CANTILEVER POD STACK (poor, hollow base + Ancient slab) */
  else if (F.kind === 'cantilever_pod_stack') {
    const bp = F.basePod, ZW = F.slabZ;
    vB('pyConc', 0, -0.1, 0, F.W + 0.4, F.plinth + 0.1, F.D + 0.4, 0, col.ferrocrete);
    /* salvaged white Ancient monolith panel slab at rear */
    vB('vPanelB', 0, F.plinth, ZW, 9.0, 6.5, 0.85, 0, col.white);
    for (const [sx, sw, sh] of [[-3.2, 2.1, 1.35], [-0.8, 1.6, 0.7], [2.6, 3.2, 1.95]]) {
      vB('vPanelB', sx, F.plinth + 6.5, ZW, sw, sh, 0.85, 0, col.white);
    }
    /* hollow enclosed ground salvaged-panel pod */
    vnBody('vPanelB', bp.cx, F.plinth, bp.cz, bp.w, bp.h, bp.d, 0, col.white, { t: 0.22 });
    vB('vPlaster', bp.cx, F.plinth + bp.h, bp.cz, bp.w + 0.24, 0.16, bp.d + 0.24, 0, col.orange);
    const zf = bp.cz + bp.d / 2;
    PYLMOD_DRAW.profDoorway(prof, bp.cx, F.plinth, zf, 0, 1.0, 2.15, col, { metal: true, c: col.orange });
    PYLMOD_DRAW.profWindow(prof, bp.cx + 1.75, F.plinth + 0.85, zf, 0, 1.05, 1.25, false, col);
    PYLMOD_DRAW.profWindow(prof, bp.cx - bp.w / 2, F.plinth + 0.9, bp.cz, -Math.PI / 2, 0.95, 1.15, false, col);

    /* cantilevered upper cube pod + hex pod on gunmetal I-beam struts */
    const ux = 2.1, uy = F.plinth + bp.h + 0.22, uz = -0.7, uw = 3.6, uh = 2.45, ud = 3.6;
    vB('vRustB', ux, uy, uz, uw, uh, ud, 0, col.rust);
    vB('vPanelB', ux, uy + uh, uz, uw + 0.24, 0.14, ud + 0.24, 0, col.white);
    for (const s of [-1, 1]) vBeam([ux + s * 1.25, uy - 1.1, ZW + 0.4], [ux + s * 1.25, uy + 0.02, uz + ud * 0.35], 0.15, col.gunmetal, 'vIron');
    pynPorthole(ux, uy + 1.2, uz + ud / 2, 0, 0.48, col.orange, 'G', 3, col.gunmetal);
    pynHexPod(-2.3, uy + 1.25, uz + 1.2, 0, 1.25, 3.2, 0, col.white, 'G', 'pyHex');
    /* walkable exterior steel stair flight with solid treads, stringers & orange handrail to upper pod deck */
    {
      const rise = bp.h + 0.22, n = Math.max(11, Math.round(rise / 0.22)), run = 2.6, sw = 0.92;
      const sx0 = bp.cx - bp.w / 2 - 0.55, sz0 = zf + 0.45, sz1 = sz0 - run;
      const tread = run / n, rh = rise / n;
      for (let k = 0; k < n; k++) {
        const stY = F.plinth + (k + 1) * rh, stZ = sz0 - (k + 0.5) * tread;
        vB('vIron', sx0, stY - 0.05, stZ, sw, 0.05, tread + 0.04, 0, col.gunmetal);
      }
      for (const sg of [-1, 1]) {
        const ox = sx0 + sg * (sw * 0.5 + 0.04);
        vBeam([ox, F.plinth + 0.10, sz0], [ox, F.plinth + rise - 0.04, sz1], 0.14, col.gunmetal, 'vIron');
        vBeam([ox, F.plinth + 0.95, sz0], [ox, F.plinth + rise + 0.88, sz1], 0.06, col.orange, 'vIron');
        vB('vIron', ox, F.plinth, sz0, 0.07, 0.95, 0.07, 0, col.gunmetal);
        vB('vIron', ox, F.plinth + rise, sz1, 0.07, 0.88, 0.07, 0, col.gunmetal);
      }
      vB('vIron', sx0, F.plinth + rise - 0.06, sz1 - 0.35, sw + 0.12, 0.08, 0.72, 0, col.gunmetal);
    }
    PYLMOD_DRAW.drawIndustrialRig(H, bp.cx, F.plinth, F.plinth + bp.h + 0.16, zf, bp.w, bp.d, col);
    graftCtx.door = { x: bp.cx, y: F.plinth, z: zf, ry: 0, w: 1.0, h: 2.15 };
    graftCtx.wins.push({ x: bp.cx + 1.75, y: F.plinth + 0.85, z: zf, ry: 0, w: 1.05, h: 1.25 });
    graftCtx.yard = { x: 3.2, y: 0, z: 2.1, ry: 0 };
  }

  /* ---------------------------------------------------------------- 3. RING PORTAL HOUSE (poor, salvaged Ancient ring) */
  else if (F.kind === 'ring_portal_house') {
    const Y0 = F.plinth, H1 = F.hs[0], zf = F.cz + F.D / 2;
    vB('vStone', 0, -0.1, F.cz, F.W + 0.4, Y0 + 0.1, F.D + 0.4, 0, col.stone);
    vnBody('vPlaster', 0, Y0, F.cz, F.W, H1, F.D, 0, col.cream, { t: 0.25 });
    vB('vPlaster', 0, Y0 + H1, F.cz, F.W + 0.14, 0.52, F.D + 0.14, 0, col.white);
    vB('vPlaster', 0, Y0 + H1 + 0.52, F.cz, F.W + 0.26, 0.1, F.D + 0.26, 0, col.orange);
    if (H.slots['F.roof'] === 'roofHexLatticeCap') {
      PYLMOD_DRAW.hexLatticeCap(-1.3, Y0 + H1 + 0.52, F.cz - 0.9, 1.15, col, false);
    }
    /* salvaged white Ancient ring segment framing the doorway */
    kput('pyRing', [-0.7, Y0 + 1.15, zf + 0.22], null, [F.ringR, F.ringR, 1.55], col.white);
    PYLMOD_DRAW.profDoorway(prof, -0.7, Y0, zf, 0, 1.15, 2.25, col, { n: 1, rim: 0.14, c: col.orange });
    PYLMOD_DRAW.profWindow(prof, 1.85, Y0 + 0.95, zf, 0, 1.05, 1.35, false, col);
    PYLMOD_DRAW.profWindow(prof, F.W / 2, Y0 + 0.95, F.cz, Math.PI / 2, 1.0, 1.25, false, col);
    PYLMOD_DRAW.drawIndustrialRig(H, 0, Y0, Y0 + H1 + 0.62, zf, F.W, F.D, col);
    graftCtx.door = { x: -0.7, y: Y0, z: zf, ry: 0, w: 1.15, h: 2.25 };
    graftCtx.wins.push({ x: 1.85, y: Y0 + 0.95, z: zf, ry: 0, w: 1.05, h: 1.35 });
    graftCtx.yard = { x: -2.4, y: 0, z: zf + 1.3, ry: 0 };
  }

  /* ---------------------------------------------------------------- 4. HEX HONEYCOMB (poor, stacked hex cells + steel cages) */
  else if (F.kind === 'hex_honeycomb') {
    const R = F.hexR, LEN = F.D, ZF = F.cz + LEN / 2, Y0 = F.plinth, HF = Math.sqrt(3) * R;
    vB('pyConc', 0, -0.1, F.cz, F.W + 0.6, Y0 + 0.1, LEN + 1.4, 0, col.ferrocrete);
    for (let c = 0; c < F.cols; c++) {
      for (let r = 0; r < F.rows; r++) {
        if (r === F.rows - 1 && c % 2 === 1) continue;
        const px = -F.W / 2 + R + c * 1.5 * R;
        const py = Y0 + HF / 2 + r * HF + (c % 2 ? HF / 2 : 0);
        const pick = (c + r) % 3;
        const c0 = pick === 0 ? col.white : pick === 1 ? col.orange : null;
        pynHexPod(px, py, ZF, 0, R, LEN, 0, c0, 'G', c0 ? 'pyHex' : 'pyHexR');
      }
    }
    /* steel access cages, galleries & ladders at rear */
    const ZB = ZF - LEN - 0.68;
    for (const r of [1, 2]) {
      const yy = Y0 + r * HF - 0.05;
      vB('vIron', 0, yy - 0.1, ZB, F.W, 0.1, 1.25, 0, col.gunmetal);
      vB('vIron', 0, yy + 0.95, ZB - 0.58, F.W, 0.05, 0.05, 0, col.orange);
      for (let k = 0; k < 7; k++) vPst('vPipe', -F.W / 2 + k * F.W / 6, yy, ZB - 0.58, 0.035, 0.95, col.gunmetal);
    }
    for (let k = 0; k < 5; k++) vPst('vPipe', -F.W / 2 + k * F.W / 4, 0, ZB - 0.56, 0.08, Y0 + 2 * HF + 0.95, col.gunmetal);
    vnStairs(F.W / 2 + 0.65, 0, ZB + 0.2, -Math.PI / 2, 0.95, Y0 + HF - 0.05, 8, 'vIron', col.gunmetal);
    vnLadder(-F.W / 2 - 0.35, Y0 + HF, ZB, Math.PI / 2, HF, col.gunmetal);
    PYLMOD_DRAW.drawIndustrialRig(H, 0, Y0, Y0 + 2.5 * HF, ZF, F.W, LEN, col);
    graftCtx.yard = { x: 2.5, y: 0, z: ZF + 1.2, ry: 0 };
  }

  /* ---------------------------------------------------------------- 5. FOLK BANDED BOX (middle, orange bands + piers + scallop) */
  else if (F.kind === 'folk_banded_box') {
    const Y0 = F.plinth, H1 = F.hs[0], H2 = F.hs[1], BK = F.setback;
    const zf = F.cz + F.D / 2, zu = zf - BK, Y1 = Y0 + H1 + 0.3, Y2 = Y1 + H2;
    vB('vStone', 0, -0.1, F.cz, F.W + 0.5, Y0 + 0.1, F.D + 0.5, 0, col.stone);
    vnBody('vPlaster', 0, Y0, F.cz, F.W, H1, F.D, 0, col.white, { t: 0.30 });
    pynBand(0, Y0 + H1, F.cz, F.W, F.D, 0.3, 0.25, 0, col.orange,
      [-F.W / 2 + 0.32, F.W / 2 - 0.32, F.cz - F.D / 2 + 0.32, F.cz + F.D / 2 - BK - 0.32]);
    vnBody('vPlaster', 0, Y1, F.cz - BK / 2, F.W, H2, F.D - BK, 0, col.white, { t: 0.30 });
    pynBand(0, Y2, F.cz - BK / 2, F.W, F.D - BK, 0.32, 0.26, 0, col.orange,
      F.storeys === 3 ? [-2.6, 2.6, F.cz - BK / 2 - 3.2, F.cz - BK / 2 + 1.6] : null);
    vB('vPlaster', 0, Y2 + 0.32, F.cz - BK / 2, F.W, 0.78, F.D - BK, 0, col.white);
    vB('vPlaster', 0, Y2 + 1.1, F.cz - BK / 2, F.W + 0.2, 0.1, F.D - BK + 0.2, 0, col.orange);

    /* striped corner piers & folk geometric insets */
    for (const sx of [-1, 1]) {
      pynPier(sx * (F.W / 2 - 0.45), Y2 + 0.32, zu - 0.45, 0, 0.9, 0.9, 1.85, col.white, col.orange);
      pynStripes(sx * (F.W / 2 - 0.42), Y0 + 0.25, zf, 0, 0.75, H1 - 0.45, 7, col.orange);
    }
    pynPanel(0, Y2 + 0.44, zu + 0.02, 0, F.W - 3.0, 0.56, col.orange, 2, 0.09);
    for (const sx of [-1, 1]) pynDiamond(sx * 1.5, Y2 + 0.72, zu + 0.1, 0, 0.3, col.orange);
    pynDisc(0, Y2 + 0.72, zu + 0.1, 0, 0.22, col.orange);

    /* scalloped balcony + flat porch canopy on striped columns (ZERO pitched roof!) */
    pynScallop(0, Y1, zf + 0.04, 0, F.W - 1.2, 1.0, 0.4, 15, col.white, col.orange);
    for (const sx of [-1, 1]) vB('vPlaster', sx * (F.W / 2 - 0.32), Y1, zf - BK / 2, 0.64, 1.05, BK, 0, col.white);
    const pw = 3.2, pz = zf + 0.85;
    for (const sx of [-1, 1]) pynColumn(sx * (pw / 2 - 0.25), Y0, pz + 0.65, H1 - 0.22, 0.16, col.white, col.orange, 5);
    vB('vPlaster', 0, Y0 + H1 - 0.22, pz, pw + 0.3, 0.28, 1.7, 0, col.orange);
    vB('vPlaster', 0, Y0 + H1 + 0.06, pz, pw + 0.1, 0.14, 1.5, 0, col.white);
    vnStairs(0, 0, pz + 1.15, 0, 2.2, Y0, 3, 'vStone', col.stone);

    PYLMOD_DRAW.profDoorway(prof, 0, Y0, zf, 0, 1.2, 2.45, col, { c: col.orange });
    for (const sx of [-1, 1]) {
      const wx = sx * (F.W * 0.31);
      PYLMOD_DRAW.profWindow(prof, wx, Y0 + 0.85, zf, 0, 1.35, 1.55, false, col);
      PYLMOD_DRAW.profWindow(prof, wx, Y1 + 0.75, zu, 0, 1.35, 1.55, false, col);
      PYLMOD_DRAW.profWindow(prof, sx * F.W / 2, Y0 + 0.9, F.cz - 1.2, sx * Math.PI / 2, 1.25, 1.4, false, col);
      graftCtx.wins.push({ x: wx, y: Y0 + 0.85, z: zf, ry: 0, w: 1.35, h: 1.55 });
    }
    vnDoor(-1.1, Y1, zu, 0, 0.95, 2.15, 'vPlaster', col.orange, col.walnut, false);

    if (F.storeys === 3) {
      const Y3 = Y2 + 0.32, H3 = F.hs[2], z3 = F.cz - BK / 2 - 0.8;
      vnBody('vPlaster', 0, Y3, z3, 5.8, H3, 5.4, 0, col.white, { t: 0.25 });
      pynBand(0, Y3 + H3, z3, 5.8, 5.4, 0.28, 0.22, 0, col.orange);
      vnDoor(1.1, Y3, z3 + 2.7, 0, 0.95, 2.05, 'vPlaster', col.orange, col.walnut, false);
      PYLMOD_DRAW.profWindow(prof, -1.1, Y3 + 0.65, z3 + 2.7, 0, 1.25, 1.4, false, col);
    }
    PYLMOD_DRAW.drawIndustrialRig(H, 0, Y0, Y2 + 1.1, zf, F.W, F.D, col);
    graftCtx.door = { x: 0, y: Y0, z: zf, ry: 0, w: 1.2, h: 2.45 };
    graftCtx.yard = { x: -3.2, y: 0, z: zf + 1.1, ry: 0 };
  }

  /* ---------------------------------------------------------------- 6. GRADED VAULTS (middle, stepped barrel-vault wings) */
  else if (F.kind === 'graded_vaults') {
    const Y0 = F.plinth, WALL = F.hs[0];
    vB('vStone', 0, -0.1, F.cz - 0.2, F.W + 0.8, Y0 + 0.1, 10.2, 0, col.stone);
    const m = F.wings[0];
    vnStairs(m.cx, 0, m.cz + m.d / 2 + 1.1, 0, 2.5, Y0, 3, 'vStone', col.stone);

    for (let i = 0; i < F.wings.length; i++) {
      const wg = F.wings[i], wzf = wg.cz + wg.d / 2;
      const wc = i === 0 ? col.white : col.cream;
      const vItem = S.wallTone === 'ferrocrete' && i === 0 ? 'pyHalfC' : 'pyHalf';
      const bItem = S.wallTone === 'ferrocrete' && i === 0 ? 'pyConc' : 'vPlaster';
      const bCol = S.wallTone === 'ferrocrete' && i === 0 ? col.ferrocrete : wc;
      vnBody(bItem, wg.cx, Y0, wg.cz, wg.w, WALL, wg.d, 0, bCol, { t: 0.25 });
      pynVault(wg.cx, Y0 + WALL, wg.cz, wg.w + 0.22, wg.d, wg.rise, 0, vItem, bCol);
      /* orange arch band on front vault face */
      pynVault(wg.cx, Y0 + WALL, wzf - 0.08, wg.w + 0.34, 0.22, wg.rise + 0.12, 0, 'pyHalf', col.orange);
      if (i === 0) {
        PYLMOD_DRAW.profDoorway(prof, wg.cx, Y0, wzf, 0, 1.5, 2.45, col, { n: 2, rim: 0.16, cs: [col.white, col.orange] });
        pynFrame(PYLMOD_DRAW.shapeKey(prof), wg.cx, Y0 + WALL + 0.18, wzf, 0, wg.w * 0.56, wg.rise * 0.68, { n: 1, rim: 0.15, c: col.orange, fill: 'G', out: 0.06 });
      } else {
        PYLMOD_DRAW.profWindow(prof, wg.cx, Y0 + 0.55, wzf, 0, wg.w * 0.54, WALL + wg.rise * 0.38 - 0.6, false, col, { n: 1, rim: 0.16 });
        graftCtx.wins.push({ x: wg.cx, y: Y0 + 0.55, z: wzf, ry: 0, w: wg.w * 0.54, h: 1.8 });
        const sgn = wg.cx < m.cx ? -1 : 1;
        pynPortCluster(wg.cx + sgn * wg.w / 2, Y0 + 0.45, wg.cz, sgn * Math.PI / 2, wg.d * 0.68, WALL - 0.75, 3, 0.44, col.orange, 'G', true);
      }
    }
    /* cut shared link doorways between central wing and side wings */
    const w0 = F.wings[1];
    vnHole(m.cx - m.w / 2, Y0, -1.8, -Math.PI / 2, 0.95, 2.1, true);
    vnHole(w0.cx + w0.w / 2, Y0, -1.8, Math.PI / 2, 0.95, 2.1, true);
    vB('vPlaster', (m.cx - m.w / 2 + w0.cx + w0.w / 2) / 2, Y0 + WALL, -1.5, 0.5, 0.35, 5.2, 0, col.cream);
    if (F.wings[2]) {
      const e0 = F.wings[2];
      vnHole(m.cx + m.w / 2, Y0, -1.8, Math.PI / 2, 0.95, 2.1, true);
      vnHole(e0.cx - e0.w / 2, Y0, -1.8, -Math.PI / 2, 0.95, 2.1, true);
      vB('vPlaster', (m.cx + m.w / 2 + e0.cx - e0.w / 2) / 2, Y0 + WALL, -1.5, 0.5, 0.35, 4.8, 0, col.cream);
    }
    PYLMOD_DRAW.drawIndustrialRig(H, m.cx, Y0, Y0 + WALL + 0.4, m.cz + m.d / 2, F.W, F.D, col);
    graftCtx.door = { x: m.cx, y: Y0, z: m.cz + m.d / 2, ry: 0, w: 1.5, h: 2.45 };
    graftCtx.yard = { x: -3.2, y: 0, z: m.cz + m.d / 2 + 1.0, ry: 0 };
  }

  /* ---------------------------------------------------------------- 7. STEPPED MODERNIST TERRACE (middle, set-back cubes) */
  else if (F.kind === 'stepped_modernist_terrace') {
    const Y0 = F.plinth, sb = F.stepBack;
    vB('vStone', 0, -0.1, F.cz, F.W + 0.5, Y0 + 0.1, F.D + 0.5, 0, col.stone);
    let yy = Y0;
    for (let st = 0; st < F.storeys; st++) {
      const sw = st === 0 ? F.W : st === 1 ? F.W - 1.2 : F.W - 2.6;
      const sd = st === 0 ? F.D : st === 1 ? F.D - sb : F.D - 2 * sb;
      const sx = st === 0 ? F.cx : st === 1 ? -0.3 : -0.6;
      const sz = st === 0 ? F.cz : st === 1 ? F.cz - sb / 2 : F.cz - sb;
      const szf = sz + sd / 2, sh = F.hs[st];
      const useConc = st === 1 || S.wallTone === 'ferrocrete';
      vnBody(useConc ? 'pyConc' : 'vPlaster', sx, yy, sz, sw, sh, sd, 0, useConc ? col.ferrocrete : col.white, { t: 0.30 });

      /* roof slab with stairwell cut when another storey sits above */
      if (st + 1 < F.storeys) {
        const nw = st === 0 ? F.W - 1.2 : F.W - 2.6;
        const nd = st === 0 ? F.D - sb : F.D - 2 * sb;
        const nx = st === 0 ? -0.3 : -0.6;
        const nz = st === 0 ? F.cz - sb / 2 : F.cz - sb;
        pynBand(sx, yy + sh, sz, sw, sd, 0.25, 0.08, 0, col.white,
          [nx - nw / 2 + 0.32, nx + nw / 2 - 0.32, nz - nd / 2 + 0.32, nz + nd / 2 - 0.32]);
        /* terrace parapet & planter along set-back front */
        vB('vPlaster', sx, yy + sh + 0.25, szf - 0.12, sw, 0.78, 0.22, 0, col.white);
        vB('vPlaster', sx, yy + sh + 1.03, szf - 0.12, sw + 0.12, 0.09, 0.3, 0, col.orange);
        vnPlanter(sx - sw / 2 + 1.3, yy + 0.25 + sh, szf - 0.75, 1.5, 0.5, 0, col.white);
      } else {
        vB('vPlaster', sx, yy + sh, sz, sw + 0.16, 0.65, sd + 0.16, 0, col.white);
        vB('vPlaster', sx, yy + sh + 0.65, sz, sw + 0.26, 0.1, sd + 0.26, 0, col.orange);
      }

      const nb = st === 2 ? 2 : 3;
      for (let k = 0; k < nb; k++) {
        const ux = sx + (k - (nb - 1) / 2) * (sw / nb);
        if (st === 0 && k === 1) {
          PYLMOD_DRAW.profDoorway(prof, ux, yy, szf, 0, 1.5, 2.65, col, { c: col.orange });
          graftCtx.door = { x: ux, y: yy, z: szf, ry: 0, w: 1.5, h: 2.65 };
        } else if (st === 1 && k === 2) {
          PYLMOD_DRAW.profDoorway(prof, ux, yy, szf, 0, 1.4, 2.45, col, { c: col.orange });
        } else {
          PYLMOD_DRAW.profWindow(prof, ux, yy + 0.6, szf, 0, 1.75, 2.05, false, col, { grid: true });
          if (st === 0) graftCtx.wins.push({ x: ux, y: yy + 0.6, z: szf, ry: 0, w: 1.75, h: 2.05 });
        }
      }
      yy += sh + (st === 0 ? 0.25 : 0);
    }
    vnStairs(F.W / 2 + 0.65, 0, 1.8, Math.PI, 1.1, Y0 + F.hs[0] + 0.25, 10, 'vPlaster', col.orange);
    PYLMOD_DRAW.drawIndustrialRig(H, 0, Y0, yy + 0.65, F.cz + F.D / 2, F.W, F.D, col);
    graftCtx.yard = { x: -F.W / 2 + 1.2, y: 0, z: F.cz + F.D / 2 + 1.0, ry: 0 };
  }

  /* ---------------------------------------------------------------- 8. CRAWLER WORKSHOP (middle, orange slab canopy & gantry) */
  else if (F.kind === 'crawler_workshop') {
    const Y0 = F.plinth, H1 = F.hs[0], H2 = F.hs[1], zf = F.cz + F.D / 2, dx = F.W / 2 - 1.85;
    vB('pyConc', 0, -0.1, F.cz, F.W + 0.5, Y0 + 0.1, F.D + 2.4, 0, col.ferrocrete);
    vnBody('pyConc', 0, Y0, F.cz, F.W, H1, F.D, 0, col.ferrocrete, { t: 0.30 });
    pynBand(0, Y0 + H1, F.cz, F.W, F.D, 0.26, 0.18, 0, col.orange,
      [-F.W / 2 + 0.34, F.W / 2 - 0.34, F.cz - F.D / 2 + 0.34, F.cz + F.D / 2 - 0.34]);
    vnBody('vPlaster', 0, Y0 + H1, F.cz, F.W, H2, F.D, 0, col.white, { t: 0.30 });
    vB('pyConc', 0, Y0 + H1 + H2, F.cz, F.W + 0.16, 0.72, F.D + 0.16, 0, col.ferrocrete);
    vB('vPlaster', 0, Y0 + H1 + H2 + 0.72, F.cz, F.W + 0.26, 0.1, F.D + 0.26, 0, col.orange);

    /* cantilevered orange slab canopy + projecting gunmetal I-beam hoist gantry */
    PYLMOD_DRAW.steelCanopy(-1.4, Y0 + H1, zf, 0, F.W - 2.6, F.canopyD, col);
    vB('vIron', -1.8, Y0 + H1 - 0.52, zf + 1.15, 0.18, 0.24, 2.7, 0, col.gunmetal);
    vPst('vIron', -1.8, Y0 + H1 - 1.35, zf + 2.3, 0.035, 0.85, col.orange);

    /* high-bay rolling corrugate/steel crawler shutter + personnel doorway */
    const bx = -1.8, bw = 4.2, bh = 3.35;
    vB('vIron', bx, Y0, zf + 0.08, bw + 0.34, bh + 0.2, 0.14, 0, col.gunmetal);
    vB('vCorr', bx, Y0 + 0.04, zf + 0.13, bw, bh, 0.08, 0, null);
    PYLMOD_DRAW.profDoorway(prof, dx, Y0, zf, 0, 1.15, 2.45, col, { metal: true, c: col.orange });

    /* upper living flat windows in locked profile */
    for (const wx of [-3.6, 0, 3.6]) {
      PYLMOD_DRAW.profWindow(prof, wx, Y0 + H1 + 0.65, zf, 0, 1.55, 1.85, false, col, { grid: true });
      graftCtx.wins.push({ x: wx, y: Y0 + H1 + 0.65, z: zf, ry: 0, w: 1.55, h: 1.85 });
    }
    PYLMOD_DRAW.profWindow(prof, -F.W / 2, Y0 + 1.2, F.cz, -Math.PI / 2, 1.4, 1.8, false, col);
    PYLMOD_DRAW.drawIndustrialRig(H, 0, Y0, Y0 + H1 + H2 + 0.82, zf, F.W, F.D, col);
    graftCtx.door = { x: dx, y: Y0, z: zf, ry: 0, w: 1.15, h: 2.45 };
    graftCtx.yard = { x: -F.W / 2 + 1.2, y: 0, z: zf + 1.4, ry: 0 };
  }

  /* ---------------------------------------------------------------- 9. PILL FIN SLAB (rich, ferrocrete + piloti + orange niches) */
  else if (F.kind === 'pill_fin_slab') {
    const GH = F.hs[0], pr = F.pilotiRecess, zf = F.cz + F.D / 2;
    const upperH = F.hs.slice(1).reduce((a, b) => a + b, 0);
    vB('pyConc', 0, -0.12, F.cz, F.W + 0.8, 0.12, F.D + 0.8, 0, col.stone);

    /* recessed ground piloti storey + ferrocrete colonnade + cantilevered orange canopy */
    vnBody('vPlaster', 0, 0, F.cz - pr / 2, F.W - 0.8, GH, F.D - pr, 0, col.orange, { t: 0.30 });
    for (let k = 0; k < 5; k++) {
      const px = -F.W / 2 + 0.55 + k * (F.W - 1.1) / 4;
      vB('pyConc', px, 0, zf - 0.28, 0.48, GH, 0.48, 0, col.ferrocrete);
    }
    pynCanopy(0, GH, zf - pr, 0, F.W + 0.6, pr + 1.0, 0.32, col.orange);
    PYLMOD_DRAW.profDoorway(prof, 0, 0, zf - pr, 0, 1.7, 2.85, col, { n: 2, rim: 0.18, cs: [col.white, col.saffron] });
    for (const sx of [-1, 1]) {
      vnWin(sx * 3.8, 0.45, zf - pr, 0, 2.4, 2.35, lit ? 'lit' : 'glass', 'vIron', col.gunmetal);
      if (lit) vnLamp(sx * 1.45, 2.75, zf - pr + 0.06, 0);
    }

    /* upper 2-3 storeys of board-formed ferrocrete with full-height orange-lined profile niches & brise-soleil fins */
    vnBody('pyConc', 0, GH, F.cz, F.W, upperH, F.D, 0, col.ferrocrete, { t: 0.30 });
    vB('pyConc', 0, GH + upperH, F.cz, F.W + 0.16, 0.75, F.D + 0.16, 0, col.ferrocrete);
    vB('vPlaster', 0, GH + upperH + 0.75, F.cz, F.W + 0.28, 0.12, F.D + 0.28, 0, col.orange);

    for (let b = 0; b < 4; b++) {
      const bx = -F.W / 2 + 1.75 + b * (F.W - 3.5) / 3;
      /* full-height orange niche surround in locked profile + cut multi-storey windows */
      const sh = PYLMOD_DRAW.shapeKey(prof);
      PY_SHAPE[sh](bx, GH + 0.35, zf, 0, 1.65, upperH - 0.7, 0.14, 0.14, 'P', col.orange);
      let wy = GH;
      for (let st = 1; st < F.storeys; st++) {
        PYLMOD_DRAW.profWindow(prof, bx, wy + 0.6, zf, 0, 1.15, F.hs[st] - 1.15, lit, col, { n: 1, rim: 0.1, c: col.white });
        wy += F.hs[st];
      }
      if (b < 3) PYLMOD_DRAW.profFin(prof, bx + (F.W - 3.5) / 6, GH + 0.4, zf, 0, upperH - 0.8, 0.46, col, col.saffron);
    }
    for (const sx of [-1, 1]) PYLMOD_DRAW.profWindow(prof, sx * F.W / 2, GH + 1.0, F.cz, sx * Math.PI / 2, 1.4, 2.0, lit, col);
    PYLMOD_DRAW.drawIndustrialRig(H, 0, 0, GH + upperH + 0.87, zf, F.W, F.D, col);
    graftCtx.door = { x: 0, y: 0, z: zf - pr, ry: 0, w: 1.7, h: 2.85 };
    graftCtx.roof = { x: 0, y: GH + upperH + 0.87, z: F.cz, w: F.W, d: F.D, ry: 0 };
    graftCtx.yard = { x: -F.W / 2 + 1.5, y: 0, z: zf + 0.8, ry: 0 };
  }

  /* ---------------------------------------------------------------- 10. NEO-ANCIENT VILLA (rich, 3-rim portal + fins + pool) */
  else {
    const CW = F.courtW, CD = F.courtD, FZ = CD / 2 - 0.3, WH = 3.1;
    const Y0 = F.plinth, H1 = F.hs[0], H2 = F.hs[1], zf = F.cz + F.D / 2;
    const UW = F.W + 1.6, UD = F.D + 1.0, uz = F.cz + 0.5, uzf = uz + UD / 2;

    /* hex-grilled porthole court wall + nested court gate */
    for (const sx of [-1, 1]) {
      const segW = CW / 2 - 3.0;
      vB('vPlaster', sx * (CW / 4 + 1.5), 0, FZ, segW, WH, 0.52, 0, col.white);
      vB('vPlaster', sx * (CW / 4 + 1.5), WH, FZ, segW + 0.16, 0.14, 0.68, 0, col.orange);
      pynPortCluster(sx * (CW / 4 + 1.5), 0.45, FZ + 0.26, 0, segW - 1.2, WH - 0.8, 4, 0.58, col.orange, 'G', true);
      vB('pyConc', sx * (CW / 2 - 0.22), 0, 0, 0.44, 2.4, CD, 0, col.ferrocrete);
    }
    vB('pyConc', 0, 0, -CD / 2 + 0.22, CW, 2.4, 0.44, 0, col.ferrocrete);
    pynPierBox('vPlaster', 0, 0, FZ - 0.2, 6.0, WH + 1.6, 1.1, 0, col.cream, 2.2, 3.2);
    vB('vPlaster', 0, WH + 1.6, FZ - 0.2, 6.2, 0.16, 1.3, 0, col.orange);
    PYLMOD_DRAW.profDoorway(prof, 0, 0, FZ + 0.35, 0, 2.2, 3.8, col, { n: 3, rim: 0.2, cs: [col.white, col.orange, col.saffron], gate: true });
    if (lit) for (const sx of [-1, 1]) vnLamp(sx * 2.5, 2.9, FZ + 0.38, 0);

    /* hex-tiled forecourt + reflecting pool + electric lamp posts */
    pynHexPave(0, 0.02, 3.4, 13.6, 8.8, 0, col.stone);
    vB('vStone', 0, 0, 3.6, F.poolW + 0.6, 0.16, F.poolD + 0.6, 0, col.stone);
    vB('pyPaneB', 0, 0.15, 3.6, F.poolW, 0.04, F.poolD, 0, null);
    if (lit) for (const sx of [-1, 1]) vnLampPost(sx * (F.poolW / 2 + 1.1), 0, 5.8, 2.75);

    /* main ground storey + nested 3-rim profile portal */
    vB('vStone', 0, -0.1, F.cz, F.W + 0.6, Y0 + 0.1, F.D + 0.6, 0, col.stone);
    vnBody('vPlaster', F.cx, Y0, F.cz, F.W, H1, F.D, 0, col.white, { t: 0.30 });
    pynBand(F.cx, Y0 + H1, F.cz, F.W, F.D, 0.25, 0.12, 0, col.orange,
      [-F.W / 2 + 0.34, F.W / 2 - 0.34, F.cz - F.D / 2 + 0.34, F.cz + F.D / 2 - 0.34]);
    PYLMOD_DRAW.profDoorway(prof, 0, Y0, zf, 0, 2.2, 3.4, col, { n: 3, rim: 0.22, cs: [col.white, col.orange, col.white] });
    for (const sx of [-1, 1]) {
      PYLMOD_DRAW.profWindow(prof, sx * 4.8, Y0 + 0.55, zf, 0, 2.6, 2.35, lit, col, { grid: true });
      if (lit) vnLamp(sx * 2.35, Y0 + 2.95, zf + 0.08, 0);
      graftCtx.wins.push({ x: sx * 4.8, y: Y0 + 0.55, z: zf, ry: 0, w: 2.6, h: 2.35 });
    }

    /* cantilevered ferrocrete upper storey + locked-profile brise-soleil fins + optional geodesic cap */
    vnBody('pyConc', F.cx, Y0 + H1, uz, UW, H2, UD, 0, col.ferrocrete, { t: 0.30 });
    vB('vPlaster', F.cx, Y0 + H1 + H2, uz, UW + 0.18, 0.26, UD + 0.18, 0, col.orange);
    vB('pyConc', F.cx, Y0 + H1 + H2 + 0.26, uz, UW - 0.2, 0.14, UD - 0.2, 0, col.ferrocrete);
    for (let k = 0; k < 9; k++) {
      if (k === 4) continue;
      const fx = -UW / 2 + 1.0 + k * (UW - 2.0) / 8;
      PYLMOD_DRAW.profFin(prof, fx, Y0 + H1 + 0.32, uzf, 0, H2 - 0.64, 0.52, col, col.orange);
    }
    PYLMOD_DRAW.profWindow(prof, 0, Y0 + H1 + 0.55, uzf, 0, 2.4, 2.35, lit, col, { n: 2, rim: 0.15 });
    if (H.slots['F.roof'] === 'roofHexLatticeCap') {
      PYLMOD_DRAW.hexLatticeCap(0, Y0 + H1 + H2 + 0.4, uz, 2.1, col, lit);
    }
    PYLMOD_DRAW.drawIndustrialRig(H, 0, Y0, Y0 + H1 + H2 + 0.4, uzf, UW, UD, col);
    graftCtx.door = { x: 0, y: Y0, z: zf, ry: 0, w: 2.2, h: 3.4 };
    graftCtx.roof = { x: F.cx, y: Y0 + H1 + H2 + 0.4, z: uz, w: UW, d: UD, ry: 0 };
    graftCtx.yard = { x: -5.4, y: 0, z: 3.2, ry: 0 };
  }

  /* Opt-in cross-kit detail grafts (88g) */
  if (typeof izGraftDraw === 'function') izGraftDraw(H, graftCtx);

  /* Flush hollow walls and build interior structure (69e) */
  const C = VERN.cur;
  if (C && C.hollow && C.hollow.length) {
    if (C.bands && typeof vnBandsDraw === 'function') vnBandsDraw(C);
    if (C._stoops && typeof vnStoopsDraw === 'function') vnStoopsDraw(C);
    vnHollowFlush(C);
    if (H.interior && H.interior.bodies && H.interior.bodies.length && typeof KratorInteriors !== 'undefined') {
      vnIxStructure(C, H.interior);
      pylmodDressIxStairs(H, col);
    }
    C.hollow.length = 0;
  }
}

function pylmodDressIxStairs(H, col) {
  if (!H.interior || typeof VHOLLOW === 'undefined' || !VHOLLOW.plans) return;
  const inst = VHOLLOW.plans[H.interior.key];
  if (!inst || !inst.buildings) return;
  const stC = col.gunmetal, rlC = col.orange;
  for (const Bd of inst.buildings) {
    for (const S of Bd.stairs || []) {
      if (!S.foot || !S.top || !S.dir) continue;
      const d = S.dir, side = [-d[1], d[0]], hw = S.w * 0.5 + 0.04;
      for (const sg of [-1, 1]) {
        const ox = side[0] * sg * hw, oz = side[1] * sg * hw;
        vBeam([S.foot[0] + ox, S.y0 + 0.12, S.foot[1] + oz], [S.top[0] + ox, S.y1 - 0.06, S.top[1] + oz], 0.14, stC, 'vIron');
        vBeam([S.foot[0] + ox, S.y0 + 0.96, S.foot[1] + oz], [S.top[0] + ox, S.y1 + 0.88, S.top[1] + oz], 0.06, rlC, 'vIron');
        vB('vIron', S.foot[0] + ox, S.y0, S.foot[1] + oz, 0.07, 0.96, 0.07, 0, stC);
        vB('vIron', S.top[0] + ox, S.y1, S.top[1] + oz, 0.07, 0.88, 0.07, 0, stC);
      }
      if (S.kind !== 'stair') {
        const rise = S.y1 - S.y0, n = Math.max(10, Math.round(rise / 0.22));
        for (let i = 1; i < n; i++) {
          const f = i / n;
          vB('vIron', S.foot[0] + (S.top[0] - S.foot[0]) * f, S.y0 + rise * f - 0.04, S.foot[1] + (S.top[1] - S.foot[1]) * f, S.w, 0.05, 0.18, S.ry, stC);
        }
      }
    }
  }
}

let PYLMOD_FIT_SET = false;
function pylmodBuild(wealth, G, o) {
  o = o || {};
  const wi = ['poor', 'middle', 'rich'].indexOf(wealth), v = o.v | 0;
  if (!PYLMOD_FIT_SET && typeof KratorInteriors !== 'undefined' && KratorInteriors.sets && VERN.interiors) {
    PYLMOD_FIT_SET = true;
    PYLMOD.setFit(it => !it.bodies || !it.bodies.length ||
      KratorInteriors.sets.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' })
        .buildings.every(B => { const R = B.report || {}; return !(R.warnings || []).length && !(R.unreached || []).length && !(R.dropped || []).length; }));
  }
  const baseSeed = wealth === 'poor' ? 19021 : wealth === 'middle' ? 19031 : 19041;
  const seed = o.seed != null ? o.seed : KMODHOUSE.seedFor(baseSeed, wi, v);
  const H = o.house || PYLMOD.house({
    wealth: wealth, seed: seed, id: o.id != null ? o.id : 'pyl_mod_' + wealth + '#' + v,
    world: o.world, kind: o.kind, detailMix: o.detailMix
  });
  G.userData.xmod = H;
  pylmodDraw(H);
}

function buildPylModPoor(G, o) { reseed(19021 + (o.v | 0)); pylmodBuild('poor', G, o); }
function buildPylModMiddle(G, o) { reseed(19031 + (o.v | 0)); pylmodBuild('middle', G, o); }
function buildPylModRich(G, o) { reseed(19041 + (o.v | 0)); pylmodBuild('rich', G, o); }

VERN.def({ key: 'pyl_mod_poor', name: 'Modular house — Pylon (poor)', family: 'dwelling',
  tags: { culture: 'pylon', style: 'salvage', type: ['single-family dwelling'], wealth: 'poor', lit: false }, w: 16, d: 11, h: 11, nv: 8, build: buildPylModPoor });
VERN.def({ key: 'pyl_mod_middle', name: 'Modular house — Pylon (middle)', family: 'dwelling',
  tags: { culture: 'pylon', style: 'neo', type: ['single-family dwelling'], wealth: 'middle', lit: false }, w: 16, d: 15, h: 13, nv: 8, build: buildPylModMiddle });
VERN.def({ key: 'pyl_mod_rich', name: 'Modular house — Pylon (rich)', family: 'dwelling',
  tags: { culture: 'pylon', style: 'neo', type: ['single-family dwelling'], wealth: 'rich', lit: true }, w: 26, d: 24, h: 15, nv: 8, build: buildPylModRich });
