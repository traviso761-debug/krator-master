/* ================================================================= KIMR: modular pueblo parts & hollow builder (88q, PLAN-MODULAR-HOUSES.md)
   [draw]: hollow KPUEBLO cells (walls with real T-door & window cutouts, ceiling slabs with real 4-strip hatch openings,
   horn-capped interior & exterior ladders), zero-metal Kimr catalog furnishing, deed-taking crests, stepped cloud-terrace
   parapets, 7-ring square tapu'at labyrinth emblem, and hollow furnished glyptodont-shell Rawnd. */
const KMMOD_DRAW = (function () {
  'use strict';
  const WALL_T = 0.46, SLAB_T = 0.18;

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

  function wallRun(mk, a, b, n, L, s0, s1, t, y0, y1, gaps, col, skinMk, skinCol) {
    const ex = (b[0] - a[0]) / L, ez = (b[1] - a[1]) / L;
    const P2 = (s, o) => [a[0] + ex * s - n[0] * o, a[1] + ez * s - n[1] * o];
    const seg = (sa, sb, ya, yb) => {
      if (sb - sa < 0.02 || yb - ya < 0.02) return;
      prism(mk, kmCCW([P2(sa, 0), P2(sb, 0), P2(sb, t), P2(sa, t)]), ya, yb, col);
      if (skinMk && skinCol) prism(skinMk, kmCCW([P2(sa, t), P2(sb, t), P2(sb, t + 0.02), P2(sa, t + 0.02)]), ya, yb, skinCol);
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

  /* Ceiling/roof slab with a real 4-strip rectangular hatch opening around (hx, hz) when a hatch exists */
  function slabWithHatch(mk, pts, y0, y1, col, H) {
    if (!H) { prism(mk, kmCCW(pts), y0, y1, col); return; }
    let x0 = 1e9, x1 = -1e9, z0 = 1e9, z1 = -1e9;
    for (const p of pts) {
      if (p[0] < x0) x0 = p[0]; if (p[0] > x1) x1 = p[0];
      if (p[1] < z0) z0 = p[1]; if (p[1] > z1) z1 = p[1];
    }
    const r = 0.42, hx0 = Math.max(x0 + 0.12, H.x - r), hx1 = Math.min(x1 - 0.12, H.x + r);
    const hz0 = Math.max(z0 + 0.12, H.z - r), hz1 = Math.min(z1 - 0.12, H.z + r);
    /* For non-axis-aligned cells (e.g. D-arc), draw inner rim strips in the cell's local frame */
    const polyBoxArea = (x1 - x0) * (z1 - z0);
    let polyArea = 0;
    for (let i = 0; i < pts.length; i++) {
      const a = pts[i], b = pts[(i + 1) % pts.length];
      polyArea += a[0] * b[1] - b[0] * a[1];
    }
    polyArea = Math.abs(polyArea) * 0.5;
    if (polyArea < polyBoxArea * 0.86) {
      prism(mk, kmCCW(pts), y0, y1, col);
      return;
    }
    if (hx0 > x0 + 0.02) prism(mk, kmRect(x0, z0, hx0, z1), y0, y1, col);
    if (x1 > hx1 + 0.02) prism(mk, kmRect(hx1, z0, x1, z1), y0, y1, col);
    if (hz0 > z0 + 0.02) prism(mk, kmRect(hx0, z0, hx1, hz0), y0, y1, col);
    if (z1 > hz1 + 0.02) prism(mk, kmRect(hx0, hz1, hx1, z1), y0, y1, col);
  }

  /* Stepped Pueblo cloud-terrace band on a wall face */
  function steppedBand(L, y, colA, colB) {
    const step = 1.05, n = Math.max(2, Math.floor((L - 0.3) / step));
    for (let i = 0; i < n; i++) {
      const cx = -L / 2 + 0.25 + (i + 0.5) * (L - 0.5) / n;
      const c = i % 2 === 0 ? colA : colB;
      box('plain', cx, y, 0.018, 0.72, 0.10, 0.02, c);
      box('plain', cx, y + 0.10, 0.018, 0.48, 0.10, 0.02, c);
      box('plain', cx, y + 0.20, 0.018, 0.24, 0.09, 0.02, c);
    }
  }

  /* Hollow room: four thick walls, real T-door & window cutouts, ceiling slab with hatch opening & interior ladder */
  function drawRoom(Hrec, P, c, r, S) {
    const t = WALL_T, h = P.storey, y0 = r.storey * h, y1 = y0 + h;
    const p = c.pts, ce = [c.cx, c.cz];
    const wallSlot = Hrec.slots['W.body'];
    const isKaolin = wallSlot === 'wallKaolin' && (c.hero || r.use === 'hero' || r.use === 'mask' || r.storey >= c.storeys - 1);
    const bodyMk = isKaolin ? 'kaolin' : 'adobe';
    const bodyCol = isKaolin ? kmPal('kaolin') : wallSlot === 'wallDung' ? kmPal('dungP') : kmPal('adobe');
    const inMk = r.use === 'hero' || r.use === 'mask' ? 'kaolin' : 'adobe';
    const inCol = r.use === 'hero' || r.use === 'mask' ? kmPal('kaolin') : kmPal('dungP');

    /* Ground-storey floor slab (un-cuttable so furniture stands on solid earth/stone in cutaway) */
    if (r.storey === 0) {
      noCut(() => { prism('roofE', kmCCW(insetEdges(p, t * 0.6)), 0, 0.08, kmPal('roofE')); });
    }

    for (const E0 of KPUEBLO.EDGES) {
      const side = E0[0], a = p[E0[1]], b = p[E0[2]], n = KPUEBLO.outN(a, b, ce);
      const L = Math.hypot(b[0] - a[0], b[1] - a[1]) || 1;
      const s0 = side === 'right' || side === 'left' ? t : 0;
      const s1 = side === 'right' || side === 'left' ? L - t : L;
      if (side === 'front' && r.face === 'door') {
        const m = L / 2 + (r.u == null ? 0 : r.u);
        wallRun(bodyMk, a, b, n, L, s0, s1, t, y0, y1, [[m - 0.52, m + 0.52, 0, 1.85]], bodyCol, null, null);
        wallRun(bodyMk, a, b, n, L, m - 0.52, m - 0.31, t, y0, y0 + 1.25, [], bodyCol, null, null);
        wallRun(bodyMk, a, b, n, L, m + 0.31, m + 0.52, t, y0, y0 + 1.25, [], bodyCol, null, null);
      } else if (side === 'front' && r.face === 'window') {
        const m = L / 2 + (r.u == null ? 0 : r.u);
        wallRun(bodyMk, a, b, n, L, s0, s1, t, y0, y1, [[m - 0.22, m + 0.22, 1.20, 1.62]], bodyCol, null, null);
      } else {
        wallRun(bodyMk, a, b, n, L, s0, s1, t, y0, y1, [], bodyCol, side === 'back' ? inMk : null, side === 'back' ? inCol : null);
      }
    }

    const H = P.hatchByCell && P.hatchByCell[c.id];
    const inPts = insetEdges(p, t);
    slabWithHatch('roofE', inPts, y1 - SLAB_T, y1, kmPal('roofE'), H);
    if (H && r.hatchUp) {
      const ry = Math.atan2(c.n[0], c.n[1]);
      W(H.x, y0, H.z, ry, () => { kmRails(0.05, h + 0.42, 0.14, -0.10, 0.24); });
    }
    S.rooms++;
  }

  function drawCell(Hrec, P, c, cellRooms, S) {
    const h = P.storey, top = c.storeys * h, pts = kmCCW(c.pts);
    /* Rough chaos-rock basal course proud of the adobe */
    noCut(() => { prism('stone', kmInset(pts, -0.05), 0, 0.68, kmPal('stone')); });
    for (const r of cellRooms) drawRoom(Hrec, P, c, r, S);
    const H = P.hatchByCell && P.hatchByCell[c.id];
    slabWithHatch('roofE', kmInset(pts, 0.06), top, top + 0.10, kmPal('roofE'), H);
    S.cells++;

    for (const E0 of KPUEBLO.EDGES) {
      const side = E0[0], o2 = c.nb[side] && P.byId[c.nb[side]], nt = o2 ? o2.storeys * h : 0;
      if (nt >= top - 0.01) continue;
      drawCellFace(Hrec, P, c, side, nt, top, S);
    }
  }

  function drawCellFace(Hrec, P, c, side, nt, top, S) {
    const E = KMMOD.edgeOf(c, side), h = P.storey, si = ['front', 'right', 'back', 'left'].indexOf(side);
    const wallSlot = Hrec.slots['W.body'], paraSlot = Hrec.slots['R.parapet'], vigaSlot = Hrec.slots['W.viga'];
    const isKaolin = wallSlot === 'wallKaolin' && c.hero;
    const pCol = isKaolin ? kmPal('kaolin') : wallSlot === 'wallDung' ? kmPal('dungP') : kmPal('adobe');
    const pMk = isKaolin ? 'kaolin' : 'adobe';

    W(E.m[0], 0, E.m[1], E.ry, () => {
      const L = E.L;
      /* Parapet */
      box(pMk, 0, top, -0.16, L + 0.04, 0.46, 0.32, pCol);
      if (paraSlot === 'paraTerrace' && L >= 2.2) {
        const nm = Math.max(2, Math.floor(L / 1.35));
        for (let k = 0; k < nm; k++) {
          const mx = -L / 2 + (k + 0.5) * L / nm;
          box(pMk, mx, top + 0.46, -0.16, 0.68, 0.16, 0.30, pCol);
          box(pMk, mx, top + 0.62, -0.16, 0.38, 0.15, 0.28, pCol);
        }
      }
      /* Ochre or charcoal stepped-terrace frieze on exposed upper faces */
      if ((wallSlot === 'wallOchreBand' || isKaolin) && top - nt >= h * 0.9 && (side === 'front' || side === 'back')) {
        steppedBand(L, top - 0.82, isKaolin ? kmPal('char') : kmPal('ochre'), isKaolin ? kmPal('ochre') : kmPal('ochreY'));
      }
      if (side !== 'front' && side !== 'back') return;
      /* Vigas under each exposed storey ceiling */
      for (let j = Math.max(0, Math.floor(nt / h + 1e-6)); j < c.storeys; j++) {
        const yv = (j + 1) * h - 0.40, nv = Math.max(2, Math.floor(L / 0.90));
        for (let k = 0; k < nv; k++) {
          const x = -L / 2 + (k + 0.5) * L / nv;
          const useBone = vigaSlot === 'vigaBone' || (vigaSlot === 'vigaMixed' && (k + j + si) % 2 === 0);
          if (useBone) beam('bone', [x, yv, -0.05], [x, yv + 0.03, 0.54], 0.105, kmPal('bone'), true, 6, 0.125);
          else box('pole', x, yv - 0.07, 0.22, 0.15, 0.15, 0.48, kmPal('pole'));
          if (k % 2 === 0) box('horn', x, yv - 0.09, 0.47, 0.19, 0.19, 0.12, kmPal('horn'));
          S.vigas++;
        }
      }
    });
  }

  /* T-door frame & window lintel on hollow cutout (never a black dark-void box) */
  function drawOpening(Hrec, P, r, S) {
    const c = P.byId[r.cell], E = KMMOD.edgeOf(c, 'front'), p = c.pts;
    const fx = p[1][0] - p[0][0], fz = p[1][1] - p[0][1];
    const sg = Math.sign(fx * Math.cos(E.ry) - fz * Math.sin(E.ry)) || 1;
    const x = sg * (r.u == null ? 0 : r.u), y0 = r.y0;
    const tdSlot = Hrec.slots['O.tdoor'];

    W(E.m[0], 0, E.m[1], E.ry, () => {
      if (r.face === 'door') {
        if (tdSlot === 'tdoorIvory') {
          for (const sx of [-1, 1]) {
            beam('ivory', [x + sx * 0.34, y0, 0.05], [x + sx * 0.34, y0 + 1.25, 0.05], 0.065, kmPal('ivory'), true, 6, 0.055);
            beam('ivory', [x + sx * 0.55, y0 + 1.25, 0.05], [x + sx * 0.55, y0 + 1.88, 0.05], 0.06, kmPal('ivory'), true, 6, 0.045);
          }
          beam('ivory', [x - 0.72, y0 + 1.92, 0.07], [x + 0.72, y0 + 1.92, 0.07], 0.075, kmPal('ivory'), true, 6, 0.075);
        } else {
          pole('pole', [x - 0.75, y0 + 1.90, 0.07], [x + 0.75, y0 + 1.90, 0.07], 0.07, kmPal('pole'), 6);
        }
        if (tdSlot !== 'tdoorOpen' && kmU(P, c.seg, r.storey, 93) < 0.65) {
          /* Tied-aside painted hide screen on one half of T-door so room interior stays visible */
          box('hide', x + 0.24, y0 + 0.10, 0.04, 0.42, 1.68, 0.025, kmPal('hide'));
          box('plain', x + 0.24, y0 + 1.18, 0.06, 0.28, 0.07, 0.01, kmPal('ochre'));
          ellip('plain', x + 0.24, y0 + 0.94, 0.06, 0.06, 0.06, 0.01, kmPal('char'), 0, 6);
        }
        S.doors++;
        door(E.m[0] + E.n[0] * 0.1, y0, E.m[1] + E.n[1] * 0.1, E.ry, 0.62, 1.85);
      } else {
        pole('pole', [x - 0.30, y0 + 1.17, 0.05], [x + 0.30, y0 + 1.17, 0.05], 0.04, kmPal('pole'), 5);
        pole('pole', [x - 0.32, y0 + 1.64, 0.05], [x + 0.32, y0 + 1.64, 0.05], 0.045, kmPal('pole'), 5);
        S.windows++;
      }
    });
  }

  /* Open pole-framed roof hatch (no solid black fill so vertical sightline looks into room below) */
  function drawHatch(P, H, S) {
    const c = P.byId[H.cell], ry = Math.atan2(c.n[0], c.n[1]);
    W(H.x, H.y + 0.10, H.z, ry, () => {
      for (const s of [-1, 1]) {
        box('pole', s * 0.48, 0, 0, 0.12, 0.12, 1.06, kmPal('pole'));
        box('pole', 0, 0, s * 0.48, 1.06, 0.12, 0.12, kmPal('pole'));
      }
      if (H.ladder) kmRails(-1.0, 1.85, -0.12, -0.30, 0.26);
    });
    S.hatches++;
  }

  /* Deed-taking roof crests (aurochsCrest strictly greidhaws; tuskPair, sabreSkull, antlerCrown, rhinoBrow, hornPoles) */
  function drawCrest(Cr, S) {
    W(Cr.x, Cr.y, Cr.z, Cr.ry, () => {
      if (Cr.kind === 'hornPoles') {
        for (const sx of [-0.42, 0.42]) {
          pole('pole', [sx, -0.2, 0], [sx, Cr.post * 0.92, 0], 0.08, kmPal('pole'), 6);
          cone('horn', sx, Cr.post * 0.92, 0, 0.09, 0.28, kmPal('hornTip'), 7);
          cyl('plain', sx, Cr.post * 0.5, 0, 0.09, 0.10, kmPal('ochre'), 7);
        }
        S.crest++; return;
      }
      pole('pole', [0, -0.2, 0], [0, Cr.post, 0], 0.11, kmPal('pole'), 7);
      for (const y of [0.55, 1.05, 1.55]) cyl('plain', 0, Cr.post * y / 2.2, 0, 0.125, 0.10, kmPal('ochre'), 8);

      if (Cr.kind === 'aurochsCrest') {
        W(0, Cr.post - 0.15, 0.12, 0, () => kmSkull(Cr.span / 1.5));
      } else if (Cr.kind === 'tuskPair') {
        /* Dwsgr: crossed curving mammoth tusks bound with sinew */
        box('sinew', 0, Cr.post - 0.18, 0.06, 0.26, 0.22, 0.22, kmPal('sinew'));
        for (const sx of [-1, 1]) {
          beam('ivory', [-sx * 0.16, Cr.post - 0.15, 0.06], [sx * 0.52, Cr.post + 0.42, 0.14], 0.095, kmPal('ivory'), true, 7, 0.075);
          beam('ivory', [sx * 0.52, Cr.post + 0.42, 0.14], [sx * 0.78, Cr.post + 1.02, 0.04], 0.075, kmPal('ivory'), true, 6, 0.02);
        }
      } else if (Cr.kind === 'sabreSkull') {
        /* Hemr: sabre-tooth cat skull with long curved upper canines */
        ellip('skull', 0, Cr.post + 0.06, 0.08, 0.19, 0.18, 0.24, kmPal('skull'), 0, 7);
        ellip('skull', 0, Cr.post - 0.04, 0.24, 0.13, 0.10, 0.14, kmPal('skull'), 0, 6);
        for (const sx of [-1, 1]) {
          ellip('plain', sx * 0.09, Cr.post + 0.09, 0.22, 0.04, 0.04, 0.02, hc(KM_DARK), 0, 5);
          beam('ivory', [sx * 0.09, Cr.post - 0.06, 0.26], [sx * 0.08, Cr.post - 0.42, 0.22], 0.038, kmPal('ivory'), true, 6, 0.008);
        }
      } else if (Cr.kind === 'antlerCrown') {
        /* Helg: broad elk-antler rack */
        ellip('skull', 0, Cr.post, 0.08, 0.15, 0.15, 0.18, kmPal('skull'), 0, 6);
        for (const sx of [-1, 1]) {
          beam('bone', [sx * 0.10, Cr.post + 0.08, 0.06], [sx * 0.58, Cr.post + 0.44, 0.08], 0.055, kmPal('bone'), true, 6, 0.042);
          beam('bone', [sx * 0.58, Cr.post + 0.44, 0.08], [sx * 0.86, Cr.post + 0.92, 0.02], 0.042, kmPal('hornTip'), true, 5, 0.015);
          beam('bone', [sx * 0.34, Cr.post + 0.26, 0.08], [sx * 0.38, Cr.post + 0.68, 0.18], 0.032, kmPal('hornTip'), true, 5, 0.01);
          beam('bone', [sx * 0.56, Cr.post + 0.44, 0.08], [sx * 0.62, Cr.post + 0.84, 0.16], 0.03, kmPal('hornTip'), true, 5, 0.01);
        }
      } else {
        /* Rainw: woolly-rhino brow & sweeping nasal horn */
        ellip('skull', 0, Cr.post, 0.06, 0.20, 0.17, 0.28, kmPal('skull'), 0, 7);
        beam('horn', [0, Cr.post + 0.05, 0.28], [0, Cr.post + 0.48, 0.62], 0.095, kmPal('horn'), true, 7, 0.055);
        beam('horn', [0, Cr.post + 0.48, 0.62], [0, Cr.post + 0.92, 0.56], 0.055, kmPal('hornTip'), true, 6, 0.012);
        cone('horn', 0, Cr.post + 0.14, 0.08, 0.065, 0.32, kmPal('horn'), 6);
      }
      S.crest++;
    });
  }

  /* Classical 7-ring square Hopi tapu'at labyrinth plaque by Mask chamber hatch (never a spiral) */
  function drawTapuat(Tp, S) {
    W(Tp.x, Tp.y, Tp.z, Tp.ry, () => {
      box('kaolin', 0, 0, -0.78, 0.92, 0.04, 0.92, kmPal('kaolin'));
      for (let ring = 1; ring <= 3; ring++) {
        const hs = ring * 0.125, col = ring % 2 ? kmPal('char') : kmPal('ochre');
        box('plain', 0, 0.042, -0.78 - hs, hs * 2, 0.012, 0.025, col);
        box('plain', -hs, 0.042, -0.78, 0.025, 0.012, hs * 2, col);
        box('plain', hs, 0.042, -0.78, 0.025, 0.012, hs * 2, col);
        box('plain', -hs * 0.52, 0.042, -0.78 + hs, hs * 0.85, 0.012, 0.025, col);
        box('plain', hs * 0.52, 0.042, -0.78 + hs, hs * 0.85, 0.012, 0.025, col);
      }
      box('plain', 0, 0.042, -0.78, 0.028, 0.014, 0.72, kmPal('ochre'));
      S.tapuat = (S.tapuat || 0) + 1;
    });
  }

  function drawCistern(Cs, S) {
    W(Cs.x, Cs.y, Cs.z, 0, () => {
      cyl('stone', 0, -0.04, 0, 0.64, 0.18, kmPal('stone'), 12);
      ellip('shell', 0, 0.34, 0, 0.58, 0.36, 0.52, kmPal('shell'), 0, 10);
      S.cisterns = (S.cisterns || 0) + 1;
    });
  }

  function drawHerdRow(Hr, S) {
    if (!Hr) return;
    W(Hr.x, Hr.y, Hr.z, Hr.ry, () => {
      const n = Math.max(3, Math.floor(Hr.L / 0.75));
      for (let i = 0; i < n; i++) {
        const bx = -Hr.L / 2 + (i + 0.5) * Hr.L / n;
        box('plain', bx, 0, 0.018, 0.34, 0.16, 0.012, kmPal('char'));
        box('plain', bx - 0.12, -0.14, 0.018, 0.04, 0.14, 0.012, kmPal('char'));
        box('plain', bx + 0.12, -0.14, 0.018, 0.04, 0.14, 0.012, kmPal('char'));
        box('plain', bx + 0.18, 0.08, 0.018, 0.10, 0.09, 0.012, kmPal('ochre'));
      }
      S.herdRow = 1;
    });
  }

  /* Hollow sunken Rawnd kiva roofed with a cuttable glyptodont carapace shell + osteoderms + central hearth */
  function drawHollowRound(Rd, furn, S) {
    const r = Rd.r, flY = -Rd.depth;
    W(Rd.x, Rd.y, Rd.z, 0, () => {
      noCut(() => {
        cyl('roofE', 0, flY - 0.04, 0, r - 0.35, 0.06, kmPal('roofE'), 22);
        sector('stone', 0, 0, r - 0.52, r, 0, TAU, flY, Rd.wall, kmPal('stone'), 28);
        sector('adobe', 0, 0, r - 0.92, r - 0.52, 0, TAU, flY, flY + 0.46, kmPal('adobe'), 24);
        /* Hearth collar & embers */
        sector('stone', 0, 0, 0.34, 0.54, 0, TAU, flY, flY + 0.24, kmPal('stone'), 12);
        cone('glow', 0, flY + 0.04, 0, 0.32, 0.16, hc(0xff7a2a), 10);
      });
      cutAt(0, flY - 0.2, 0, () => {
        /* Hollow glyptodont carapace shell dome */
        const sh = [];
        const steps = 6;
        for (let i = 0; i <= steps; i++) {
          const f = i / steps, ang = f * 1.28;
          const ro = (r + 0.18) * Math.cos(ang), yo = Rd.wall - 0.12 + Math.sin(ang) * 1.85;
          sh.push([Math.max(0.46, ro), yo]);
        }
        for (let i = steps; i >= 0; i--) {
          const f = i / steps, ang = f * 1.28;
          const ri = Math.max(0.44, (r - 0.06) * Math.cos(ang)), yi = Rd.wall - 0.18 + Math.sin(ang) * 1.72;
          sh.push([ri, yi]);
        }
        sh.push(sh[0]);
        lathe('shell', 0, 0, sh, 20, kmPal('shell'), { a0: 0, a1: TAU, uv: 'arc' });
        for (let i = 1; i <= 4; i++) {
          const e = i / 5 * 1.25, na = Math.max(5, Math.round(14 * Math.cos(e)));
          for (let a = 0; a < na; a++) {
            const t = (a + (i % 2) * 0.5) / na * TAU;
            ellip('shell', Math.cos(t) * Math.cos(e) * (r + 0.20), Rd.wall - 0.12 + Math.sin(e) * 1.85, Math.sin(t) * Math.cos(e) * (r + 0.20), 0.22, 0.09, 0.22, kmPal('shellB'), t, 6);
            S.osteoderms++;
          }
        }
      });
      /* Hatch frame & horn-capped ladder down to sunken floor */
      W(0.42, Rd.wall + 1.58, 0.22, 0, () => {
        for (const s of [-1, 1]) {
          box('pole', s * 0.44, 0, 0, 0.10, 0.10, 0.96, kmPal('pole'));
          box('pole', 0, 0, s * 0.44, 0.96, 0.10, 0.10, kmPal('pole'));
        }
        kmRails(flY - (Rd.wall + 1.58) + 0.06, 1.65, 0.12, -0.14, 0.24);
      });
    });
    /* Furnish inside Rawnd */
    if (typeof FURNISH === 'function') {
      for (const fp of (furn || [])) {
        if (fp.key === 'kimr_common_mural_panel' && typeof FURNISH_WALL === 'function') {
          FURNISH_WALL(fp.key, fp.x, fp.y, fp.z, fp.ry, Rd.y + Rd.wall, { v: fp.v | 0 });
        } else {
          FURNISH(fp.key, fp.x, fp.y, fp.z, fp.ry, { v: fp.v | 0 });
        }
        S.furnished = (S.furnished || 0) + 1;
      }
    }
    S.round++;
  }

  /* Plaza small kiva (on greidhaws D / court plans) */
  function drawPlazaKiva(kv, S) {
    W(kv.x, 0, kv.z, 0, () => {
      const K = kmKivaRec({ radius: Math.max(3.2, kv.r), wall_h: 2.3 });
      W(0, -kv.depth + 0.2, 0, 0, () => kmKiva(K));
      S.kivas = (S.kivas || 0) + 1;
    });
  }

  return {
    noCut, cutAt, drawCell, drawOpening, drawHatch, drawCrest,
    drawTapuat, drawCistern, drawHerdRow, drawHollowRound, drawPlazaKiva
  };
})();
