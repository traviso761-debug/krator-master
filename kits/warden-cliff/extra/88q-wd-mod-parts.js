/* ================================================================= WARDEN CLIFF: modular parts & hollow cliff builder (88q, PLAN-MODULAR-HOUSES.md)
   [draw]: hollow Mesa Verde sandstone & ochre-plaster cliff cells, 2.1 m T-doors, bamboo lattice windows, open-hatch slabs
   with Hall kmRails ladders, cantilevered cedar stilt galleries, Hall-lineage sandstone/ochre kivas, rock-cut chaitya
   horseshoe shrine portals & blind gavaksas, and cantilevered 8-sided ochre-roofed platform overlooks. */
const WDMOD_DRAW = (function () {
  'use strict';
  const WALL_T = 0.42, SLAB_T = 0.16;

  function noCut(fn) {
    if (typeof CUTC === 'undefined' || !CUTC) { fn(); return; }
    const prev = CUTC; CUTC = [prev[0], prev[1], prev[2], 0];
    try { fn(); } finally { CUTC = prev; }
  }

  function cutAt(lx, ly, lz, fn) {
    if (typeof CUTC === 'undefined' || !CUTC || typeof THREE === 'undefined' || typeof CM === 'undefined') { fn(); return; }
    const prev = CUTC;
    if (!prev[3]) { fn(); return; }
    const w = new THREE.Vector3(lx, ly, lz).applyMatrix4(CM);
    CUTC = [w.x, w.z, w.y, 1];
    try { fn(); } finally { CUTC = prev; }
  }

  function insetEdges(pts, t) {
    const n = pts.length, c = KPUEBLO.centroid(pts), L = [];
    for (let i = 0; i < n; i++) {
      const a = pts[i], b = pts[(i + 1) % n], m = KPUEBLO.outN(a, b, c);
      L.push([[a[0] - m[0] * t, a[1] - m[1] * t], [b[0] - m[0] * t, b[1] - m[1] * t]]);
    }
    const out = [];
    for (let i = 0; i < n; i++) {
      const A = L[(i + n - 1) % n], B = L[i];
      const d1 = [A[1][0] - A[0][0], A[1][1] - A[0][1]], d2 = [B[1][0] - B[0][0], B[1][1] - B[0][1]];
      const den = d1[0] * d2[1] - d1[1] * d2[0];
      if (Math.abs(den) < 1e-9) { out.push(B[0]); continue; }
      const s = ((B[0][0] - A[0][0]) * d2[1] - (B[0][1] - A[0][1]) * d2[0]) / den;
      out.push([A[0][0] + d1[0] * s, A[0][1] + d1[1] * s]);
    }
    return out;
  }

  function rectCCW(x0, z0, x1, z1) { return wdCCW([[x0, z0], [x1, z0], [x1, z1], [x0, z1]]); }

  function wallRun(mk, a, b, n, L, s0, s1, t, y0, y1, gaps, col, skinMk, skinCol) {
    const ex = (b[0] - a[0]) / L, ez = (b[1] - a[1]) / L;
    const P2 = (s, o) => [a[0] + ex * s - n[0] * o, a[1] + ez * s - n[1] * o];
    const seg = (sa, sb, ya, yb) => {
      if (sb - sa < 0.02 || yb - ya < 0.02) return;
      prism(mk, wdCCW([P2(sa, 0), P2(sb, 0), P2(sb, t), P2(sa, t)]), ya, yb, col);
      if (skinMk && skinCol) prism(skinMk, wdCCW([P2(sa, t), P2(sb, t), P2(sb, t + 0.02), P2(sa, t + 0.02)]), ya, yb, skinCol);
    };
    let s = s0;
    const sorted = gaps.slice().sort((p, q) => p[0] - q[0]);
    for (const g of sorted) {
      const g0 = Math.max(s0, g[0]), g1 = Math.min(s1, g[1]);
      if (g1 <= g0) continue;
      seg(s, g0, y0, y1);
      seg(g0, g1, y0, y0 + g[2]);
      seg(g0, g1, y0 + g[3], y1);
      s = g1;
    }
    seg(s, s1, y0, y1);
  }

  function slabWithHatch(mk, pts, y0, y1, col, H) {
    if (!H) { prism(mk, wdCCW(pts), y0, y1, col); return; }
    let x0 = 1e9, x1 = -1e9, z0 = 1e9, z1 = -1e9;
    for (const p of pts) {
      if (p[0] < x0) x0 = p[0]; if (p[0] > x1) x1 = p[0];
      if (p[1] < z0) z0 = p[1]; if (p[1] > z1) z1 = p[1];
    }
    const r = 0.42, hx0 = Math.max(x0 + 0.10, H.x - r), hx1 = Math.min(x1 - 0.10, H.x + r);
    const hz0 = Math.max(z0 + 0.10, H.z - r), hz1 = Math.min(z1 - 0.10, H.z + r);
    if (hx0 > x0 + 0.02) prism(mk, rectCCW(x0, z0, hx0, z1), y0, y1, col);
    if (x1 > hx1 + 0.02) prism(mk, rectCCW(hx1, z0, x1, z1), y0, y1, col);
    if (hz0 > z0 + 0.02) prism(mk, rectCCW(hx0, z0, hx1, hz0), y0, y1, col);
    if (z1 > hz1 + 0.02) prism(mk, rectCCW(hx0, hz1, hx1, z1), y0, y1, col);
  }

  function drawRoom(Hrec, P, c, r, S) {
    const t = WALL_T, h = P.storey, y0 = r.storey * h, y1 = y0 + h;
    const p = c.pts, ce = [c.cx, c.cz];
    const wallSlot = Hrec.slots['W.body'];
    const isOchre = (wallSlot === 'wallOchreTop' || wallSlot === 'wallCarved') && (c.hero || r.storey >= c.storeys - 1);
    const bodyMk = isOchre ? 'plaster' : 'sand';
    const bodyCol = wdPal(isOchre ? 'plaster' : 'sand');

    if (r.storey === 0) {
      noCut(() => { prism('floor', wdCCW(insetEdges(p, t * 0.55)), 0, 0.07, wdPal('floor')); });
    }

    for (const E0 of KPUEBLO.EDGES) {
      const side = E0[0], a = p[E0[1]], b = p[E0[2]], n = KPUEBLO.outN(a, b, ce);
      const L = Math.hypot(b[0] - a[0], b[1] - a[1]) || 1;
      const s0 = side === 'right' || side === 'left' ? t : 0;
      const s1 = side === 'right' || side === 'left' ? L - t : L;
      if (side === 'front' && r.face === 'door') {
        /* Warden 2.1 m T-door cutout */
        const m = L / 2 + (r.u == null ? 0 : r.u);
        wallRun(bodyMk, a, b, n, L, s0, s1, t, y0, y1, [[m - 0.52, m + 0.52, 0, 2.08]], bodyCol, null, null);
        wallRun(bodyMk, a, b, n, L, m - 0.52, m - 0.32, t, y0, y0 + 1.28, [], bodyCol, null, null);
        wallRun(bodyMk, a, b, n, L, m + 0.32, m + 0.52, t, y0, y0 + 1.28, [], bodyCol, null, null);
      } else if (side === 'front' && r.face === 'window') {
        const m = L / 2 + (r.u == null ? 0 : r.u);
        wallRun(bodyMk, a, b, n, L, s0, s1, t, y0, y1, [[m - 0.25, m + 0.25, 1.05, 1.56]], bodyCol, null, null);
      } else {
        wallRun(bodyMk, a, b, n, L, s0, s1, t, y0, y1, [], bodyCol, side === 'back' ? 'plaster' : null, side === 'back' ? wdPal('plaster') : null);
      }
    }

    const H = P.hatchByCell && P.hatchByCell[c.id];
    slabWithHatch('plaster', insetEdges(p, t), y1 - SLAB_T, y1, wdPal('plaster'), H);
    if (H && r.hatchUp) {
      const ry = Math.atan2(c.n[0], c.n[1]);
      W(H.x, y0, H.z, ry, () => { kmRails(0.05, h + 0.42, 0.14, -0.10, 0.24); });
    }
    S.rooms++;
  }

  function drawCell(Hrec, P, c, cellRooms, S) {
    const h = P.storey, top = c.storeys * h, pts = wdCCW(c.pts);
    for (const r of cellRooms) drawRoom(Hrec, P, c, r, S);
    const H = P.hatchByCell && P.hatchByCell[c.id];
    slabWithHatch('plaster', pts, top, top + 0.11, wdPal('plaster'), H);
    S.cells++;

    const vigaSlot = Hrec.slots['W.viga'], paraSlot = Hrec.slots['R.parapet'], eaveSlot = Hrec.slots['R.eave'];
    const vMk = vigaSlot === 'vigaLacq' ? 'lacq' : 'pole';
    const E = WDMOD.edgeOf(c, 'front');
    for (let k = 0; k < 3; k++) {
      const s = (k + 0.5) / 3 - 0.5, p = [E.m[0] + E.t[0] * s * E.L * 0.8, E.m[1] + E.t[1] * s * E.L * 0.8];
      beam(vMk, [p[0] - E.n[0] * 0.2, top - 0.22, p[1] - E.n[1] * 0.2], [p[0] + E.n[0] * 0.44, top - 0.25, p[1] + E.n[1] * 0.44], 0.09, wdPal(vMk), true, 6);
      S.vigas++;
    }

    for (const E0 of KPUEBLO.EDGES) {
      const side = E0[0], o2 = c.nb[side] && P.byId[c.nb[side]], nt = o2 ? o2.storeys * h : 0;
      if (nt >= top - 0.01) continue;
      const Ef = WDMOD.edgeOf(c, side);
      W(Ef.m[0], 0, Ef.m[1], Ef.ry, () => {
        if (paraSlot === 'paraBalus') {
          box('sand', 0, top + 0.10, -0.15, Ef.L, 0.42, 0.26, wdPal('balus'));
          for (const sx of [-Ef.L * 0.42, Ef.L * 0.42]) cyl('verd', sx, top + 0.52, -0.15, 0.09, 0.14, wdPal('verd'), 8);
        } else if (paraSlot === 'paraBamboo' && side === 'front') {
          wdRail([-Ef.L * 0.46, -0.12], [Ef.L * 0.46, -0.12], top + 0.10, { key: 'pole', h: 0.92, step: 0.55, post: 2, ends: true });
        } else {
          box('sand', 0, top + 0.10, -0.15, Ef.L, 0.36, 0.28, wdPal('sand'));
        }
      });
    }

    /* Optional shingle or glazed-tile shade eave over top hero/front terrace */
    if (eaveSlot !== 'eaveNone' && c.row === 0 && !c.nb.front) {
      const rm = eaveSlot === 'eaveTileG' ? 'tileG' : 'shingle';
      W(E.m[0], top + 0.12, E.m[1], E.ry, () => {
        for (const sx of [-E.L * 0.42, E.L * 0.42]) pole(vMk, [sx, 0, -0.2], [sx, 2.05, -0.2], 0.075, wdPal(vMk), 6);
        box(rm, 0, 2.08, -0.55, E.L + 0.25, 0.12, 1.45, wdPal(rm), 0, 0.16, 0);
        if (rm === 'tileG') box('verd', 0, 2.20, -1.22, E.L + 0.28, 0.07, 0.12, wdPal('verd'));
      });
    }
  }

  function drawOpening(Hrec, P, r, S) {
    const c = P.byId[r.cell], E = WDMOD.edgeOf(c, 'front');
    const x = E.m[0] + E.t[0] * (r.u == null ? 0 : r.u) + E.n[0] * 0.03;
    const z = E.m[1] + E.t[1] * (r.u == null ? 0 : r.u) + E.n[1] * 0.03;
    const tdSlot = Hrec.slots['O.tdoor'], lMk = tdSlot === 'tdoorCedar' ? 'pole' : 'lacq';
    W(x, r.y0, z, E.ry, () => {
      if (r.face === 'door') {
        beam(lMk, [-0.68, 2.14, 0.03], [0.68, 2.14, 0.03], 0.11, wdPal(lMk), true, 6);
        if (tdSlot !== 'tdoorCedar') {
          for (const sx of [-0.55, 0.55]) box('lacq', sx, 1.28, 0.03, 0.09, 0.86, 0.09, wdPal('lacq'));
        }
        if (tdSlot === 'tdoorShoe') wdGav(0, 2.22, 0.02, 0.36);
        S.doors++;
      } else {
        beam(lMk, [-0.32, 1.58, 0.03], [0.32, 1.58, 0.03], 0.075, wdPal(lMk), true, 5);
        for (const bx of [-0.10, 0.10]) pole('pole', [bx, 1.05, 0.02], [bx, 1.55, 0.02], 0.022, wdPal('wicker'), 5);
        S.windows++;
      }
    });
  }

  function drawHatch(P, H, S) {
    const c = P.byId[H.cell], ry = Math.atan2(c.n[0], c.n[1]);
    W(H.x, H.y + 0.11, H.z, ry, () => {
      for (const s of [-1, 1]) {
        box('pole', s * 0.48, 0, 0, 0.11, 0.11, 1.05, wdPal('pole'));
        box('pole', 0, 0, s * 0.48, 1.05, 0.11, 0.11, wdPal('pole'));
      }
      if (H.ladder) kmRails(-1.0, 1.85, -0.12, -0.30, 0.25);
    });
    S.hatches++;
  }

  /* Compact 8-sided ochre-roofed platform on civic forecourt overlook */
  function drawMiniOctagon(O, S) {
    if (!O) return;
    const R = O.R, rm = O.roof, yB = O.plinth + O.colH;
    W(O.x, 0, O.z, 0, () => {
      noCut(() => { cyl('sand', 0, 0, 0, R + 0.55, O.plinth, wdPal('sand'), 8); });
      cyl('floor', 0, O.plinth, 0, R + 0.35, 0.06, wdPal('floor'), 8);
      for (let i = 0; i < 8; i++) {
        const a = Math.PI / 8 + i * Math.PI / 4, cx = Math.cos(a) * R, cz = Math.sin(a) * R;
        const b = Math.PI / 8 + ((i + 1) % 8) * Math.PI / 4, bx = Math.cos(b) * R, bz = Math.sin(b) * R;
        cyl('sand', cx, O.plinth + 0.04, cz, 0.22, 0.18, wdPal('balus'), 8);
        cyl('lacq', cx, O.plinth + 0.22, cz, 0.14, O.colH - 0.18, wdPal('lacq'), 8);
        beam('lacq', [cx, yB + 0.06, cz], [bx, yB + 0.06, bz], 0.20, wdPal('lacq'), false);
        if (i !== 1) {
          const dx = bx - cx, dz = bz - cz, L = Math.hypot(dx, dz) || 1, pad = 0.22 / L;
          wdRail([cx + dx * pad, cz + dz * pad], [bx - dx * pad, bz - dz * pad], O.plinth + 0.04,
            { key: 'sand', col: 'balus', h: 0.82, step: 0.32, top: 0.12, r: 0.045 });
        }
      }
      cone(rm, 0, yB + 0.15, 0, R + 0.95, 1.45, wdPal(rm), 8);
      cyl('verd', 0, yB + 1.58, 0, 0.22, 0.38, wdPal('verd'), 8);
      cone('verd', 0, yB + 1.96, 0, 0.16, 0.42, wdPal('verd'), 8);
      S.octagons = (S.octagons || 0) + 1;
    });
  }

  function drawForeGallery(G, S) {
    if (!G) return;
    const xm = (G.x0 + G.x1) / 2, L = G.x1 - G.x0, dw = G.dw;
    noCut(() => {
      box('plank', xm, -0.08, G.z0 + dw / 2, L, 0.10, dw, wdPal('plank'));
      const nb = Math.max(2, Math.round(L / 2.8));
      for (let k = 0; k <= nb; k++) {
        const x = G.x0 + k * L / nb;
        pole('pole', [x, -G.stiltsH, G.z0 + dw - 0.18], [x, -0.08, G.z0 + dw - 0.18], 0.10, wdPal('pole'), 7);
        beam('pole', [x, -1.9, G.z0], [x, -0.10, G.z0 + dw - 0.24], 0.14, wdPal('pole'), false);
        S.stilts = (S.stilts || 0) + 1;
      }
      wdRail([G.x0 + 0.1, G.z0 + dw - 0.08], [xm - 0.7, G.z0 + dw - 0.08], 0, { key: 'pole', h: 1.0, step: 0.55, post: 2, ends: true });
      wdRail([xm + 0.7, G.z0 + dw - 0.08], [G.x1 - 0.1, G.z0 + dw - 0.08], 0, { key: 'pole', h: 1.0, step: 0.55, post: 2, ends: true });
    });
  }

  function drawSideChaitya(Ch, S) {
    if (!Ch) return;
    W(Ch.x, 0, Ch.z, 0, () => {
      /* True 3D recessed rock-cut chaitya shrine alcove (zero dark void sticker) */
      for (const sx of [-1.45, 1.45]) box('sand', sx, 0, 0, 1.70, 5.8, 1.35, wdPal('sand'));
      box('sand', 0, 2.25, 0, 1.25, 3.55, 1.35, wdPal('sand'));
      box('plaster', 0, 0, -0.58, 1.35, 2.30, 0.22, wdPal('plaster'));
      for (const sx of [-0.62, 0.62]) box('plaster', sx, 0, -0.05, 0.08, 2.25, 1.10, wdPal('plaster'));
      box('floor', 0, 0, -0.02, 1.28, 0.12, 1.18, wdPal('floor'));
      beam('lacq', [-0.72, 2.22, 0.66], [0.72, 2.22, 0.66], 0.12, wdPal('lacq'), true, 6);
      /* Carved sandstone reliquary stupa + verdigris finial inside the alcove */
      cyl('sand', 0, 0.12, -0.18, 0.34, 0.42, wdPal('balus'), 10);
      cyl('sand', 0, 0.54, -0.18, 0.28, 0.52, wdPal('sand'), 10);
      cone('verd', 0, 1.06, -0.18, 0.14, 0.36, wdPal('verd'), 8);
      const pts = wdShoePts(0, Ch.yc, 0.70, Ch.r, 0.38, 12);
      for (let i = 0; i < pts.length - 1; i++) beam('sand', pts[i], pts[i + 1], 0.18, wdPal('balus'), false);
      for (const sx of [-1.45, 1.45]) wdGav(sx, 3.8, 0.68, 0.38);
      S.chaitya = 1;
    });
  }

  return {
    noCut, cutAt, drawCell, drawOpening, drawHatch, drawMiniOctagon, drawForeGallery, drawSideChaitya
  };
})();
