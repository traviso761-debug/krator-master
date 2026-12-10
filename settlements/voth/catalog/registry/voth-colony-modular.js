/* ======================================================================
   Voth: the Throne colonies' modular houses (voth-colony-modular)
   culture: 'voth'   |   source: 'voth-colony-modular'
   Draws pure [G data] records from VCMOD (mod/voth-colony-mod-record.js; PLAN-COLONY.md):
   a Vothic stone ground storey (basalt, tuff, laterite, coral, or limewashed render) or hardwood posts, an Islander
   timber living storey, a steep saddle roof (palm or grass thatch, tile, copper) whose horns sweep up at the gables and
   end in Vothic diamonds, a veranda or gallery for the roof life a flat roof cannot have in 4 m of rain. Every stair and
   ladder is a walk record (walkRec). The horned saddle is a port of the Islanders kit's form (kits/islanders/src/41-is-roof.js)
   to the catalog engine: the profile, the ridge's sag and the horns' sweep, not its code.
   ====================================================================== */
(function () {
  'use strict';
  if (typeof VCMOD === 'undefined' || typeof ASSET === 'undefined') return;
  const R2 = KMODHOUSE.r2;

  /* ---- the colonies' palette: Voth's ashen family with the Throne's own stone and the Islanders' timber ---- */
  const STONE = {
    basalt: [0x34312d, 0x3b3833, 0x2e2c29],
    tuff: [0xc6b48c, 0xbcaa83, 0xcfbf98],
    laterite: [0x93492c, 0x8a4329, 0x9e5134],
    coral: [0xd6cfbc, 0xcbc4b0, 0xdcd6c6]
  };
  const WASH = { white: 0xe2dbc9, ochre: 0xc59e5a, purple: 0x6b3651 };
  const TRIM = { ochre: 0xb5843a, grey: 0x8a867e, purple: 0x5c1f3c };
  const TIMBER = [0x4a3424, 0x553c29, 0x43301f], TARRED = 0x2b2521, BAMBOO = 0xb49d66, MAT = 0xa38e6a, CARVED = 0x6e3b27;
  const PALM = [0x6a5838, 0x5e4f33, 0x74613e], GRASS = [0x9e8853, 0xa89160, 0x927c49];
  const TILE = [0x9b5236, 0xa45c3d, 0x8f4b31], COPPER = 0x5f8a74, GOLD = 0xd0a53c, CLOTH = 0xcdc0a0;
  const SCREEN = 0x4a3c28, IRON = 0x34322e, RESIN = 0x8a2a1c, JAR = 0x9a6a46, WATER = 0x4a6a6a;

  /* ---- the library's detail families (materials.json -> tex/) ---- */
  const FAM = {
    basalt: 'vcBasalt/stone', tuff: 'vcTuff/stone', laterite: 'vcLaterite/stone', coral: 'vcCoral/stone', render: 'vcRender/stone',
    timber: 'vcTimber/wood', tarred: 'vcTarred/wood', carved: 'vcCarved/wood', bamboo: 'vcBamboo/wood', mat: 'vcMat/cloth',
    palm: 'vcPalm/thatch', grass: 'vcGrass/thatch', tile: 'vcTile/terracotta', copper: 'vcCopper/bronze', cloth: 'vcCloth/cloth'
  };

  function walkRec(F, kind, ax, ay, az, bx, by, bz, w) {
    if (F.walk) { F.walk(kind, ax, ay, az, bx, by, bz, w); return; }
    const W = typeof window !== 'undefined' ? window.KWALK_REC : null;
    if (!W) return;
    const c = Math.cos(F.ry || 0), s = Math.sin(F.ry || 0), y = F.y || 0;
    W.push({ kind: kind, a: [F.x + ax * c + az * s, F.z - ax * s + az * c, y + ay], b: [F.x + bx * c + bz * s, F.z - bx * s + bz * c, y + by], w: w });
  }
  const pick = (arr, seed, tag) => arr[KMODHOUSE.irng(seed, tag, 0, arr.length - 1)];

  function paletteOf(H) {
    const S = H.style, sd = H.seed;
    return {
      stone: pick(STONE[S.ground], sd, 'st'), stoneFam: FAM[S.ground],
      wash: WASH[S.wash], trim: TRIM[S.trim], timber: pick(TIMBER, sd, 'tm'),
      palm: pick(PALM, sd, 'pa'), grass: pick(GRASS, sd, 'gr'), tile: pick(TILE, sd, 'ti')
    };
  }

  /* the free stretches of a cell edge and an opening's place are the record's (VCMOD.freeRuns, VCMOD.openingAt): the interior
     plans its doors from the same measure, so every planned door is a drawn one */
  const freeRuns = (H, c, ed) => VCMOD.freeRuns(H, c, ed);

  function drawColonyHouse(F, H) {
    const P = VCMOD.plan(H), S = H.style, C = paletteOf(H), sd = H.seed;
    /* the asset is centred on everything it draws (P.box), so declared and measured size agree */
    const sx = -(P.box.x0 + P.box.x1) / 2, sz = -(P.box.z0 + P.box.z1) / 2;
    const ox = P.ox + sx, oz = P.oz + sz;
    const cells = H.frame.cells, slot = k => H.slots[k], part = k => VCMOD.PARTS[H.slots[k]];
    const abandoned = S.state === 'abandoned';
    const thatchOf = roof => roof === 'r_grass' ? [C.grass, FAM.grass] : [C.palm, FAM.palm];

    /* -------------------------------------------------- a cell's local frame: u along its ridge, v across */
    function geomOf(c) {
      const X0 = c.x + ox, Z0 = c.z + oz;
      return { X0: X0, Z0: Z0, cx: X0 + c.w / 2, cz: Z0 + c.d / 2, base: c.lower || c.post, top: (c.lower || c.post) + c.h * c.storeys };
    }
    /* a point on an edge: t along the edge from its start, off outward from the wall face */
    function onEdge(c, g, ed, t, off) {
      if (ed === 'S') return [g.X0 + t, g.Z0 + c.d + off];
      if (ed === 'N') return [g.X0 + t, g.Z0 - off];
      if (ed === 'E') return [g.X0 + c.w + off, g.Z0 + t];
      return [g.X0 - off, g.Z0 + t];
    }
    const faceBox = (c, g, ed, t, y, along, h, dep, off, col, fam) => {
      const p = onEdge(c, g, ed, t, off), x = ed === 'S' || ed === 'N';
      F.box(p[0], y, p[1], x ? along : dep, h, x ? dep : along, 0, col, fam);
    };
    /* HOLLOW (globalThis.VC_HOLLOW, the interiors page colony-interiors.html): the walls are the planned interior's
       (kits/interiors IX.view.building, cut at every planned door), so the drawer leaves out its solid wall blocks and
       draws the bands that ran across a cell (plinth, string course, sill, wall plate) as rings outside the wall face */
    const hollow = !!globalThis.VC_HOLLOW;
    /* a ring round a cell `out` m outside its wall face, on the cell's free stretches only (never across a wall two cells
       share), broken at every planned door its height crosses (the plinth and the batter ran across the ground doors) */
    const ring = (c, g, y, h, out, col, fam) => {
      for (const ed of ['S', 'N', 'E', 'W']) {
        const along = ed === 'S' || ed === 'N', L = along ? c.w : c.d, base = along ? c.x : c.z;
        const gaps = Object.keys(H.slots).filter(k => k.indexOf(c.id + '.' + ed + '.') === 0 && VCMOD.PARTS[H.slots[k]] && VCMOD.PARTS[H.slots[k]].slot === 'door')
          .map(k => VCMOD.openingAt(H, k)).filter(q => q && (!(c.lower > 0) || q.ground))
          .filter(q => { const dy = q.ground ? 0 : g.base; return y < dy + 2.1 && y + h > dy + 0.05; })
          .map(q => [q.t - 0.62, q.t + 0.62]).sort((a, b) => a[0] - b[0]);
        for (const r of freeRuns(H, c, ed)) {
          let a = r[0] - base, b = r[1] - base;
          if (a < 1e-6) a -= out;
          if (b > L - 1e-6) b += out;
          const segs = [];
          let u = a;
          for (const gp of gaps) { if (gp[1] <= u || gp[0] >= b) continue; if (gp[0] > u) segs.push([u, gp[0]]); u = Math.max(u, gp[1]); }
          if (u < b) segs.push([u, b]);
          for (const sg of segs) if (sg[1] - sg[0] > 0.02) faceBox(c, g, ed, (sg[0] + sg[1]) / 2, y, sg[1] - sg[0], h, out, out / 2, col, fam);
        }
      }
    };
    const band = (c, g, y, h, out, col, fam) => hollow ? ring(c, g, y, h, out, col, fam) : F.box(g.cx, y, g.cz, c.w + 2 * out, h, c.d + 2 * out, 0, col, fam);
    const diamond = (x, y, z, k, col, alongX, fam) => {
      const L = k * Math.SQRT2;
      if (alongX) F.beam(x - k / 2, y - k / 2, z, x + k / 2, y + k / 2, z, L, 0.06, col, fam || 'gold');
      else F.beam(x, y - k / 2, z - k / 2, x, y + k / 2, z + k / 2, 0.06, L, col, fam || 'gold');
    };

    /* -------------------------------------------------- the horned saddle (and the plain one): strips along the ridge */
    function saddle(c, g, roof) {
      const p = VCMOD.PARTS[roof], alongX = c.dir === 'x';
      const len = alongX ? c.w : c.d, span = alongX ? c.d : c.w, EAVE = VCMOD.EAVE;
      /* an end another cell abuts is a shared end: the roof runs on to meet the neighbour's, no overhang, no gable, no horn
         (a horn there lifted both roofs apart and left a notch; the owner's note on the VC1 shots) */
      const edP = alongX ? 'E' : 'S', edN = alongX ? 'W' : 'N';
      /* shared only with a neighbour whose eaves stand at the same height: a tower's roof over a low range keeps its gable */
      const topOf = o => (o.lower || o.post) + o.h * o.storeys + (o.use === 'tower' ? 2.0 : 0), myTop = topOf(c);
      const freeEnd = ed => {
        const r = VCMOD.freeRuns(H, c, ed);
        if (r.length === 1 && r[0][1] - r[0][0] >= span - 1e-6) return true;
        const k = ed === 'E' ? c.x + c.w : ed === 'W' ? c.x : ed === 'S' ? c.z + c.d : c.z;
        return !H.frame.cells.some(o => o !== c && Math.abs(topOf(o) - myTop) < 0.3 &&
          (ed === 'E' ? Math.abs(o.x - k) < 1e-6 : ed === 'W' ? Math.abs(o.x + o.w - k) < 1e-6 : ed === 'S' ? Math.abs(o.z - k) < 1e-6 : Math.abs(o.z + o.d - k) < 1e-6));
      };
      /* an end butted against a taller neighbour (the chapel's sacristy against the nave's side, a range against its
         tower) is buried: no gable, no horn, no overhang, and the strips run on under the neighbour's roof until its slope
         covers our ridge (the owner's "still roof gap" on the chapel: the sacristy's horned gable stood off the nave) */
      const tanOf = o => Math.tan((o.pitch || 45) * Math.PI / 180), spanOf = o => o.dir === 'x' ? o.d : o.w;
      const ridgeOf = o => topOf(o) + spanOf(o) / 2 * tanOf(o), myRidge = ridgeOf(c);
      const buriedTop = {};
      const buriedBy = ed => {
        const k = ed === 'E' ? c.x + c.w : ed === 'W' ? c.x : ed === 'S' ? c.z + c.d : c.z, ew = ed === 'E' || ed === 'W';
        let best = null;
        for (const o of H.frame.cells) {
          if (o === c || ridgeOf(o) < myRidge + 0.3) continue;
          const face = ed === 'E' ? o.x : ed === 'W' ? o.x + o.w : ed === 'S' ? o.z : o.z + o.d;
          if (Math.abs(face - k) > 1e-6) continue;
          const lap = ew ? Math.min(c.z + c.d, o.z + o.d) - Math.max(c.z, o.z) : Math.min(c.x + c.w, o.x + o.w) - Math.max(c.x, o.x);
          if (lap > 0.3 && (!best || ridgeOf(o) > ridgeOf(best))) best = o;
        }
        if (!best) return 0;
        buriedTop[ed] = topOf(best);
        if (best.dir === c.dir) return 0.15;   /* its gable wall stands across our end: tuck the strips into it */
        return Math.max(0.2, Math.min(spanOf(best) / 2, (myRidge + 0.3 - topOf(best)) / tanOf(best)));
      };
      const bP = buriedBy(edP), bN = buriedBy(edN);
      const openP = !bP && freeEnd(edP), openN = !bN && freeEnd(edN), horn = !!p.horn;
      const endOf = (open, b) => b ? b : open ? (horn ? 1.2 : EAVE) : 0;
      const eP = endOf(openP, bP), eN = endOf(openN, bN), uP = len / 2 + eP, uN = -(len / 2 + eN), along = uP - uN;
      const half = span / 2 + EAVE, tan = Math.tan((c.pitch || 45) * Math.PI / 180), rise = half * tan, y0 = g.top - EAVE * tan;
      const N = horn ? 16 : 4, th = p.thatch ? 0.28 : 0.14;
      const [col, fam] = roof === 'r_tile' || roof === 'r_hornedTile' ? [C.tile, FAM.tile] : roof === 'r_copper' ? [COPPER, FAM.copper] : thatchOf(roof);
      const at = (u, y, v) => alongX ? [g.cx + u, y, g.cz + v] : [g.cx + v, y, g.cz + u];
      /* the ridge's height at u: the sag in the middle, the sweep up towards an open horned end */
      const ridgeY = u => {
        if (!horn) return y0 + rise;
        const sn = u >= 0 ? u / uP : u / uN, s = Math.min(1, Math.abs(sn)), open = u >= 0 ? openP : openN;
        return y0 + rise - 0.4 * (1 - s * s) + (open ? 1.5 * Math.pow(Math.max(0, (s - 0.45) / 0.55), 2) : 0);
      };
      const ridge = [];
      for (let i = 0; i < N; i++) { const um = uN + (i + 0.5) * along / N; ridge.push([um, ridgeY(um)]); }
      for (let i = 0; i < N; i++) {
        const um = ridge[i][0], ry = ridge[i][1];
        /* strips overlap their neighbours by 0.2 m; where the ridge steps (the sweep to a horned end) a web fills the slit
           between two strips at their meeting line (the owner's "still roof gap" on the chapel's nave), lying between the
           two strips' planes, so nothing hangs under the roof into the rooms */
        const wS = along / N + (i === 0 || i === N - 1 ? 0.04 : 0.2);
        /* a strip under a taller neighbour's roof starts at its wall head, not down at our eave (it hung in the
           neighbour's upper rooms) */
        const inN = um > len / 2 + 1e-6 ? buriedTop[edP] : um < -len / 2 - 1e-6 ? buriedTop[edN] : null;
        const f0 = inN != null && inN + 0.05 > y0 ? Math.min(0.95, (inN + 0.05 - y0) / Math.max(0.1, ry - y0)) : 0;
        for (const sg of [1, -1]) {
          const a = at(um, y0 + (ry - y0) * f0, sg * half * (1 - f0)), b = at(um, ry, 0);
          F.beam(a[0], a[1], a[2], b[0], b[1], b[2], alongX ? wS : th, alongX ? th : wS, col, fam);
        }
        if (i + 1 < N) {
          const ry2 = ridge[i + 1][1], step = Math.abs(ry2 - ry), ub = um + along / N / 2;
          if (step > th / 3) {
            const K = 4, lo = Math.min(ry, ry2), hi = Math.max(ry, ry2);
            for (const sg of [1, -1]) for (let j = 0; j < K; j++) {
              const f0 = j / K, f1 = Math.min(1, (j + 1) / K + 0.03), ym = f => y0 + ((lo + hi) / 2 - y0) * f;
              const nT = ub > len / 2 + 1e-6 ? buriedTop[edP] : ub < -len / 2 - 1e-6 ? buriedTop[edN] : null;
              if (nT != null && ym(f0) - (hi - lo) * f1 / 2 - th < nT) continue;   /* under a neighbour's roof, below its wall head */
              const a = at(ub, ym(f0), sg * half * (1 - f0)), b = at(ub, ym(f1), sg * half * (1 - f1)), tS = (hi - lo) * f1 + th;
              F.beam(a[0], a[1], a[2], b[0], b[1], b[2], alongX ? 0.1 : tS, alongX ? tS : 0.1, col, fam);
            }
          }
        }
      }
      /* the ridge roll over the strips' meeting line */
      if (!horn) { const a = at(uN, y0 + rise, 0), b = at(uP, y0 + rise, 0); F.beam(a[0], a[1], a[2], b[0], b[1], b[2], 0.3, 0.3, shade(col, -0.2), fam); }
      else for (let i = 0; i + 1 < N; i++) { const a = at(ridge[i][0], ridge[i][1], 0), b = at(ridge[i + 1][0], ridge[i + 1][1], 0); F.rod(a[0], a[1], a[2], b[0], b[1], b[2], 0.16, shade(col, -0.2), fam); }
      for (const sg of [1, -1]) {
        if (!(sg > 0 ? openP : openN)) continue;
        /* the gable fills up to the roof's own line at the wall plane (the sweep included) */
        const gp = at(sg * len / 2, g.top, 0), gh = ridgeY(sg * len / 2) - g.top + 0.05;
        const carved = slot(c.id + '.upper') === 'uw_carved', wcol = carved ? CARVED : C.trim, wfam = carved ? FAM.carved : FAM.timber;
        if (alongX) F.pyrRoof(gp[0], g.top - 0.05, gp[2], 0.1, gh, span + 0.1, 0, wcol, wfam);
        else F.pyrRoof(gp[0], g.top - 0.05, gp[2], span + 0.1, gh, 0.1, 0, wcol, wfam);
        if (horn) {
          /* the horn carries the ridge on past the last strip, curling up: two rods, the second steeper */
          const last = ridge[sg > 0 ? N - 1 : 0];
          const a = at(last[0], last[1], 0), m = at(sg > 0 ? uP + 0.3 : uN - 0.3, last[1] + 0.45, 0), b = at(sg > 0 ? uP + 0.6 : uN - 0.6, last[1] + 1.15, 0);
          F.rod(a[0], a[1], a[2], m[0], m[1], m[2], 0.16, shade(col, -0.25), fam);
          F.rod(m[0], m[1], m[2], b[0], b[1], b[2], 0.11, shade(col, -0.3), fam);
          if (slot(c.id + '.ridge') === 'rg_hornDiamond') diamond(b[0], b[1] + 0.12, b[2], 0.34, C.trim === TRIM.purple ? GOLD : C.trim, !alongX, C.trim === TRIM.purple ? 'gold' : FAM.timber);
        }
      }
      return { y0: y0, rise: rise, along: along, ridge: ridge, at: at };
    }

    function hipHorned(c, g) {
      const EAVE = VCMOD.EAVE, tan = Math.tan((c.pitch || 45) * Math.PI / 180), alongX = c.dir === 'x';
      const w = c.w + 2 * EAVE, d = c.d + 2 * EAVE, h = (Math.min(c.w, c.d) / 2 + EAVE) * tan;
      /* the solid sits on the wall head (its flat underside lay 0.6 m down inside the upper rooms) */
      F.hipRoof(g.cx, g.top, g.cz, w, h, d, 0, C.tile, FAM.tile);
      /* horned gablets at the hip ends */
      const L = (alongX ? c.w : c.d) / 2 - (Math.min(c.w, c.d) / 2) + 0.3, ytop = g.top + h;
      for (const sg of [1, -1]) {
        const a = alongX ? [g.cx + sg * L, ytop, g.cz] : [g.cx, ytop, g.cz + sg * L];
        const b = alongX ? [g.cx + sg * (L + 1.3), ytop + 0.9, g.cz] : [g.cx, ytop + 0.9, g.cz + sg * (L + 1.3)];
        F.rod(a[0], a[1], a[2], b[0], b[1], b[2], 0.12, shade(C.tile, -0.3), FAM.tile);
        if (slot(c.id + '.ridge') === 'rg_hornDiamond') diamond(b[0], b[1] + 0.12, b[2], 0.36, GOLD, !alongX, 'gold');
      }
      return { y0: g.top, rise: h };
    }

    function shed(c, g) {
      const alongX = c.dir === 'x', EAVE = VCMOD.EAVE, tan = Math.tan((c.pitch || 32) * Math.PI / 180);
      const span = alongX ? c.d : c.w, len = alongX ? c.w : c.d, rise = (span + EAVE) * tan;
      const [col, fam] = thatchOf(slot('c0.roof'));
      const hi = alongX ? [g.cx - len / 2 - EAVE, g.top + rise - EAVE * tan, g.cz - span / 2, g.cx + len / 2 + EAVE, g.cz + span / 2 + EAVE] : null;
      if (alongX) F.beam(g.cx, g.top + rise - EAVE * tan, g.cz - span / 2, g.cx, g.top - EAVE * tan, g.cz + span / 2 + EAVE, len + 2 * EAVE, 0.22, col, fam);
      else F.beam(g.cx - span / 2, g.top + rise - EAVE * tan, g.cz, g.cx + span / 2 + EAVE, g.top - EAVE * tan, g.cz, 0.22, len + 2 * EAVE, col, fam);
      return hi;
    }

    function fallenRoof(c, g) {
      /* the roof's thatch slumped into the room, two rafters still up: core/ruins seats the wreck on its lowest points */
      const [col, fam] = thatchOf(H.style.zone === 'savanna' || H.style.zone === 'cloud' ? 'r_grass' : 'r_palm');
      const alongX = c.dir === 'x', len = alongX ? c.w : c.d, span = alongX ? c.d : c.w;
      F.beam(g.cx - (alongX ? 0 : span * 0.3), g.base + 0.1, g.cz - (alongX ? span * 0.3 : 0), g.cx + (alongX ? 0 : span * 0.25), g.top - 0.4, g.cz + (alongX ? span * 0.25 : 0),
        alongX ? len * 0.9 : 0.25, alongX ? 0.25 : len * 0.9, shade(col, -0.25), fam);
      for (const sg of [1, -1]) {
        const u = sg * len * 0.3;
        const a = alongX ? [g.cx + u, g.top, g.cz - span / 2] : [g.cx - span / 2, g.top, g.cz + u];
        const b = alongX ? [g.cx + u, g.top + span * 0.45, g.cz] : [g.cx, g.top + span * 0.45, g.cz + u];
        F.beam(a[0], a[1], a[2], b[0], b[1], b[2], 0.12, 0.12, C.timber, FAM.timber);
      }
    }

    /* -------------------------------------------------- the cells: ground storey or posts, the living storey, the roof */
    for (const c of cells) {
      const g = geomOf(c), lw = slot(c.id + '.lower'), ps = slot(c.id + '.posts'), up = slot(c.id + '.upper');
      if (lw) {
        const col = lw === 'lw_render' ? C.wash : C.stone, fam = lw === 'lw_render' ? FAM.render : C.stoneFam;
        band(c, g, 0, 0.4, 0.15, shade(C.stone, -0.12), C.stoneFam);   /* the battered plinth */
        if (hollow) ring(c, g, 0, c.lower * 0.5, 0.05, col, fam);   /* the batter's skin over the planned wall */
        else {
          F.box(g.cx, 0, g.cz, c.w + 0.1, c.lower * 0.5, c.d + 0.1, 0, col, fam);
          F.box(g.cx, c.lower * 0.5, g.cz, c.w, c.lower * 0.5, c.d, 0, col, fam);
        }
        band(c, g, c.lower - 0.14, 0.14, 0.08, shade(C.stone, 0.1), C.stoneFam);   /* the string course */
      } else {
        /* posts round the perimeter at most 1.8 m apart, and down the middle on a wide cell */
        const nu = Math.max(1, Math.ceil(c.w / 1.8)), nv = Math.max(1, Math.ceil(c.d / 1.8));
        const pts = [];
        for (let i = 0; i <= nu; i++) for (let j = 0; j <= nv; j++) {
          if (i > 0 && i < nu && j > 0 && j < nv && !(c.post > 1.5 && j === Math.round(nv / 2))) continue;
          pts.push([g.X0 + 0.12 + (c.w - 0.24) * i / nu, g.Z0 + 0.12 + (c.d - 0.24) * j / nv]);
        }
        for (const p of pts) {
          if (ps === 'p_column') F.cyl(p[0], 0, p[1], 0.15, c.post, 0, shade(STONE.basalt[0], 0.1), FAM.basalt);
          else if (ps === 'p_stonePier') { F.box(p[0], 0, p[1], 0.42, 0.55, 0.42, 0, C.stone, C.stoneFam); F.box(p[0], 0.55, p[1], 0.2, c.post - 0.55, 0.2, 0, C.timber, FAM.timber); }
          else F.box(p[0], 0, p[1], 0.2, c.post, 0.2, 0, C.timber, FAM.timber);
        }
      }
      if (ps === 'p_arcade') {
        /* the planter's arcade: piers and pointed arches a metre before the basement's street face */
        /* only along the street face's free stretch: a service wing built against the front takes the rest (the arcade's
           piers stood inside the planter's kitchen) */
        const fr = freeRuns(H, c, 'S')[0], aw = fr ? fr[1] - fr[0] : 0, ax0 = fr ? g.X0 + fr[0] - c.x : 0;
        const n = Math.max(2, Math.round(aw / 2.4)), zf = g.Z0 + c.d + 1.0, step = aw / n;
        if (aw >= 2.4) for (let i = 0; i <= n; i++) F.box(ax0 + i * step, 0, zf, 0.45, c.lower, 0.45, 0, C.wash, FAM.render);
        if (aw >= 2.4) for (let i = 0; i < n; i++) {
          const xa = ax0 + i * step, xb = xa + step, xm = (xa + xb) / 2, yb = c.lower - 0.85;
          F.beam(xa + 0.2, yb, zf, xm, c.lower - 0.12, zf, 0.16, 0.4, C.wash, FAM.render);
          F.beam(xb - 0.2, yb, zf, xm, c.lower - 0.12, zf, 0.16, 0.4, C.wash, FAM.render);
        }
        if (aw >= 2.4) F.box(ax0 + aw / 2, c.lower - 0.12, zf, aw + 0.45, 0.24, 0.5, 0, shade(C.wash, -0.1), FAM.render);
      }
      /* the floor of the living storey */
      if (!lw) F.box(g.cx, g.base - 0.2, g.cz, c.w + 0.12, 0.2, c.d + 0.12, 0, shade(C.timber, -0.1), FAM.timber);
      /* the living storey */
      if (c.use === 'tower') {
        if (!hollow) F.box(g.cx, g.base, g.cz, c.w - 0.1, c.h * c.storeys, c.d - 0.1, 0, C.stone, C.stoneFam);
        /* the timber fighting storey, jettied out over the tower, slits all round */
        const jy = g.top;
        F.box(g.cx, jy, g.cz, c.w + 0.8, 0.22, c.d + 0.8, 0, C.timber, FAM.timber);
        F.box(g.cx, jy + 0.22, g.cz, c.w + 0.8, 1.78, c.d + 0.8, 0, TARRED, FAM.tarred);
        for (const ed of ['S', 'N', 'E', 'W']) for (const t of [0.3, 0.7]) {
          const L = ed === 'S' || ed === 'N' ? c.w : c.d;
          const p = onEdge(c, g, ed, L * t, 0.42);
          F.box(p[0], jy + 0.9, p[1], ed === 'S' || ed === 'N' ? 0.16 : 0.06, 0.6, ed === 'S' || ed === 'N' ? 0.06 : 0.16, 0, SCREEN, FAM.bamboo);
        }
      } else if (c.storeys > 0) {
        const wcol = { uw_tarred: TARRED, uw_batten: C.timber, uw_bamboo: BAMBOO, uw_mat: MAT, uw_carved: CARVED, uw_shutter: C.timber, uw_stone: C.stone }[up];
        const wfam = { uw_tarred: FAM.tarred, uw_batten: FAM.timber, uw_bamboo: FAM.bamboo, uw_mat: FAM.mat, uw_carved: FAM.carved, uw_shutter: FAM.timber, uw_stone: C.stoneFam }[up];
        const H2 = c.h * c.storeys;
        if (!hollow) F.box(g.cx, g.base, g.cz, c.w, H2, c.d, 0, wcol, wfam);
        else ring(c, g, g.top - 0.3, 0.3, 0.03, wcol, wfam);   /* closes the slab's height under the eaves */
        if (up !== 'uw_stone') {
          /* corner posts, the sill and the wall plate in the trim */
          for (const p of [[g.X0, g.Z0], [g.X0 + c.w, g.Z0], [g.X0, g.Z0 + c.d], [g.X0 + c.w, g.Z0 + c.d]]) F.box(p[0], g.base, p[1], 0.18, H2, 0.18, 0, C.timber, FAM.timber);
          band(c, g, g.base, 0.16, 0.04, C.timber, FAM.timber);
          band(c, g, g.top - 0.18, 0.18, 0.05, C.trim, FAM.timber);
          if (up === 'uw_batten') for (const ed of ['S', 'N']) for (let t = 0.6; t < c.w - 0.3; t += 0.6) faceBox(c, g, ed, t, g.base + 0.16, 0.06, H2 - 0.34, 0.05, 0.02, shade(C.timber, -0.15), FAM.timber);
          if (up === 'uw_carved') for (const ed of ['S', 'N']) faceBox(c, g, ed, c.w / 2, g.base + H2 * 0.55, c.w - 0.4, 0.5, 0.06, 0.03, C.trim, FAM.carved);
          if (up === 'uw_shutter') for (let t = 0.5; t < c.w - 0.4; t += 1.0) faceBox(c, g, 'S', t + 0.45, g.base + 0.5, 0.85, H2 - 0.9, 0.05, 0.03, shade(C.trim, -0.05), FAM.timber);
        }
      }
      /* the roof (a tower's sits on its fighting storey, 2 m over the stone) */
      if (c.use === 'tower') g.top += 2.0;
      const roof = slot(c.id + '.roof');
      let R = null;
      if (roof === 'r_fallen') fallenRoof(c, g);
      else if (roof === 'r_hipHorned') R = hipHorned(c, g);
      else if (roof === 'r_shed') shed(c, g);
      else R = saddle(c, g, roof);
      /* finials on the ridge's crown */
      const rg = slot(c.id + '.ridge');
      if (R && R.ridge && (rg === 'rg_diamond' || rg === 'rg_tiered')) {
        const mid = R.ridge[Math.floor(R.ridge.length / 2)], p = R.at(0, mid[1], 0);
        if (rg === 'rg_diamond') { F.rod(p[0], p[1], p[2], p[0], p[1] + 0.45, p[2], 0.04, IRON, 'metal'); diamond(p[0], p[1] + 0.6, p[2], 0.3, C.trim, c.dir !== 'x', FAM.timber); }
        else { F.cyl(p[0], p[1], p[2], 0.22, 0.18, 0, GOLD, 'gold'); F.cone(p[0], p[1] + 0.18, p[2], 0.18, 0.3, 0, GOLD, 'gold'); F.cone(p[0], p[1] + 0.42, p[2], 0.1, 0.25, 0, GOLD, 'gold'); }
      }
    }

    /* -------------------------------------------------- openings */
    for (const k of Object.keys(H.slots).sort()) {
      const m = /^(c\d+)\.([NSEW])\.(g?)(\d+)$/.exec(k);
      if (!m) continue;
      const c = cells.find(x => x.id === m[1]), g = geomOf(c), ed = m[2], ground = m[3] === 'g', n = +m[4];
      const q0 = VCMOD.openingAt(H, k);
      if (!q0) continue;
      const along = ed === 'S' || ed === 'N';
      const p = VCMOD.PARTS[slot(k)], id = slot(k);
      if (id === 'win_blank') continue;
      const isDoor = p.slot === 'door', t = q0.t;
      const y = ground ? 0 : g.base, off = (ed === 'S' || ed === 'N' ? 0 : 0) + 0.03;
      if (isDoor) {
        const dh = 2.0, dw = 0.95;
        /* a planned door (VCMOD.interior: every door of a pile house, the ground doors of a stone one) is cut through the
           planned wall on the hollow page: its frame is jambs and a lintel, its leaf the plan's, swung into the room */
        const planned = hollow && (!(c.lower > 0) || ground);
        const fcol = ground ? shade(C.stone, 0.15) : C.timber, ffam = ground ? C.stoneFam : FAM.timber;
        if (planned) {
          for (const sg of [-1, 1]) faceBox(c, g, ed, t + sg * (dw / 2 + 0.06), y, 0.12, dh + 0.14, 0.12, off, fcol, ffam);
          faceBox(c, g, ed, t, y + dh, dw + 0.24, 0.14, 0.12, off, fcol, ffam);
          if (id === 'd_gone') {
            const h0 = onEdge(c, g, ed, t - dw / 2, off + 0.1), h1 = onEdge(c, g, ed, t - dw / 2 + 0.35, off + 0.75);
            F.beam(h0[0], y + 0.05, h0[1], h1[0], y + dh - 0.15, h1[1], along ? 0.08 : 0.9, along ? 0.9 : 0.08, shade(C.timber, 0.15), FAM.timber);
          }
          continue;
        }
        faceBox(c, g, ed, t, y, dw + 0.24, dh + 0.14, 0.12, off, fcol, ffam);
        if (id === 'd_gone') {
          /* abandoned: the leaf hangs off one hinge, the bamboo screen behind it (no empty void; the owner's rule) */
          faceBox(c, g, ed, t, y, dw, dh, 0.04, off - 0.02, shade(BAMBOO, -0.3), FAM.bamboo);
          const h0 = onEdge(c, g, ed, t - dw / 2, off + 0.1), h1 = onEdge(c, g, ed, t - dw / 2 + 0.35, off + 0.75);
          F.beam(h0[0], y + 0.05, h0[1], h1[0], y + dh - 0.15, h1[1], along ? 0.08 : 0.9, along ? 0.9 : 0.08, shade(C.timber, 0.15), FAM.timber);
          continue;
        }
        const leafC = id === 'd_mat' ? MAT : id === 'd_barred' ? shade(C.timber, -0.25) : C.timber;
        faceBox(c, g, ed, t, y, dw, dh, 0.08, off + 0.06, leafC, id === 'd_mat' ? FAM.mat : FAM.timber);
        if (id === 'd_barred') for (const yy of [0.5, 1.5]) faceBox(c, g, ed, t, y + yy, dw + 0.1, 0.1, 0.1, off + 0.12, IRON, 'metal');
        if (id === 'd_diamond' || id === 'd_arched') {
          const q = onEdge(c, g, ed, t, off + 0.12);
          diamond(q[0], y + 1.3, q[1], 0.42, C.trim === TRIM.purple ? GOLD : C.trim, along, C.trim === TRIM.purple ? 'gold' : FAM.timber);
        }
        if (id === 'd_arched') {
          const a = onEdge(c, g, ed, t - dw / 2 - 0.1, off + 0.08), b = onEdge(c, g, ed, t + dw / 2 + 0.1, off + 0.08), q = onEdge(c, g, ed, t, off + 0.08);
          F.beam(a[0], y + dh, a[1], q[0], y + dh + 0.6, q[1], along ? 0.22 : 0.3, along ? 0.3 : 0.22, shade(C.stone, 0.2), C.stoneFam);
          F.beam(b[0], y + dh, b[1], q[0], y + dh + 0.6, q[1], along ? 0.22 : 0.3, along ? 0.3 : 0.22, shade(C.stone, 0.2), C.stoneFam);
        }
        /* the Sun's niche by the door */
        if (Object.values(H.slots).indexOf('dr_sunNiche') >= 0 && k === Object.keys(H.slots).sort().find(z => /\.S\.g?0$/.test(z) && VCMOD.PARTS[H.slots[z]].slot === 'door')) {
          faceBox(c, g, ed, t + dw / 2 + 0.55, y + 1.2, 0.42, 0.55, 0.1, off, shade(C.stone, -0.2), C.stoneFam);
          const q = onEdge(c, g, ed, t + dw / 2 + 0.55, off + 0.08);
          F.cyl(q[0], y + 1.38, q[1], 0.12, 0.04, 0, GOLD, 'gold');
        }
        continue;
      }
      const sill = p.sill, ww = id === 'win_slit' ? 0.2 : id === 'gw_vent' ? 0.55 : 0.8, wh = id === 'win_slit' ? 0.7 : id === 'gw_vent' ? 0.3 : id === 'win_lancet' ? 1.3 : id === 'gw_lancet' ? 1.9 : 1.0;
      const by = y + sill;
      /* the opening is never an empty void (the owner's rule): a dark inner lattice of split bamboo behind every kind */
      faceBox(c, g, ed, t, by, ww, wh, 0.08, off, SCREEN, FAM.bamboo);
      if (id === 'win_flap' || id === 'gw_vent' || id === 'win_slit') for (let i = 1; i < 4; i++) faceBox(c, g, ed, t, by + wh * i / 4, ww, 0.03, 0.04, off + 0.05, shade(BAMBOO, -0.15), FAM.bamboo);
      faceBox(c, g, ed, t, by - 0.08, ww + 0.2, 0.08, 0.14, off + 0.02, ground ? shade(C.stone, 0.15) : C.trim, ground ? C.stoneFam : FAM.timber);
      if (id === 'win_flap') {
        const a = onEdge(c, g, ed, t, off), b = onEdge(c, g, ed, t, off + 0.55);
        F.beam(a[0], by + wh + 0.05, a[1], b[0], by + wh - 0.25, b[1], along ? ww + 0.1 : 0.05, along ? 0.05 : ww + 0.1, MAT, FAM.mat);
      } else if (id === 'win_slatted') {
        for (const sg of [-1, 1]) faceBox(c, g, ed, t + sg * (ww / 2 + 0.22), by, 0.42, wh, 0.05, off + 0.03, C.trim, FAM.timber);
      } else if (id === 'win_blind') {
        faceBox(c, g, ed, t, by + wh * 0.45, ww + 0.06, wh * 0.55, 0.04, off + 0.06, MAT, FAM.mat);
      } else if (id === 'win_lancet' || id === 'gw_lancet') {
        faceBox(c, g, ed, t, by, ww - 0.12, wh - 0.1, 0.03, off + 0.06, 0x7fa9b8, 'glass');
        const a = onEdge(c, g, ed, t - ww / 2, off + 0.05), b = onEdge(c, g, ed, t + ww / 2, off + 0.05), q = onEdge(c, g, ed, t, off + 0.05);
        F.beam(a[0], by + wh, a[1], q[0], by + wh + 0.4, q[1], along ? 0.12 : 0.14, along ? 0.14 : 0.12, C.trim, FAM.timber);
        F.beam(b[0], by + wh, b[1], q[0], by + wh + 0.4, q[1], along ? 0.12 : 0.14, along ? 0.14 : 0.12, C.trim, FAM.timber);
      } else if (id === 'gw_grille') {
        for (let i = -2; i <= 2; i++) { const q = onEdge(c, g, ed, t + i * 0.15, off + 0.06); F.rod(q[0], by, q[1], q[0], by + wh, q[1], 0.02, IRON, 'metal'); }
      }
    }

    /* -------------------------------------------------- the veranda or gallery: Voth's roof life moved under the eaves */
    const ver = slot('ver.0');
    if (ver) {
      const vp = VCMOD.PARTS[ver], dv = vp.depth;
      const rowCells = cells.filter(c => freeRuns(H, c, 'S')[0] && (freeRuns(H, c, 'S')[0][1] - freeRuns(H, c, 'S')[0][0]) > 1);
      const sides = vp.wrap ? ['S', 'N', 'E', 'W'] : ['S'];
      for (const c of rowCells.length ? rowCells : cells) {
        const g = geomOf(c);
        for (const ed of sides) {
          const run = freeRuns(H, c, ed)[0];
          if (!run || run[1] - run[0] < 1) continue;
          /* a wrap-round veranda turns the corner only where nothing stands there (its posts stood in the next room) */
          const along = ed === 'S' || ed === 'N', base0 = along ? c.x : c.z, Lc = along ? c.w : c.d;
          const out0 = ed === 'S' ? c.z + c.d : ed === 'N' ? c.z - dv : ed === 'E' ? c.x + c.w : c.x - dv;
          /* nothing in the band before the wall (b0..b1 across it) between u0 and u1 along it */
          const clear = (u0, u1, b0, b1) => !cells.some(o => o !== c && (along ?
            o.x < u1 - 1e-6 && o.x + o.w > u0 + 1e-6 && o.z < b1 - 1e-6 && o.z + o.d > b0 + 1e-6 :
            o.z < u1 - 1e-6 && o.z + o.d > u0 + 1e-6 && o.x < b1 - 1e-6 && o.x + o.w > b0 + 1e-6));
          /* the front and back decks run on round the corners (a whole deck's depth) and the side decks stop at them, so
             no two decks lie on one another; only at an outer corner of the house (no cell beyond the end, inside or out) */
          const inner = ed === 'S' ? [c.z + c.d - 0.5, c.z + c.d] : ed === 'N' ? [c.z, c.z + 0.5] : ed === 'E' ? [c.x + c.w - 0.5, c.x + c.w] : [c.x, c.x + 0.5];
          const corner = (u0, u1) => clear(u0, u1, out0, out0 + dv) && clear(u0, u1, inner[0], inner[1]);
          const e0 = vp.wrap && along && run[0] - base0 < 1e-6 && corner(run[0] - dv, run[0]) ? dv : 0;
          const e1 = vp.wrap && along && run[1] - base0 > Lc - 1e-6 && corner(run[1], run[1] + dv) ? dv : 0;
          if (!clear(run[0], run[1], out0, out0 + dv)) continue;
          const L = run[1] - run[0] + e0 + e1, t = (run[0] + run[1]) / 2 - base0 + (e1 - e0) / 2;
          const y = g.base;
          faceBox(c, g, ed, t, y - 0.16, L, 0.16, dv, dv / 2, shade(C.timber, 0.05), FAM.timber);   /* the deck */
          if (Array.isArray(globalThis.VC_DECKS)) {   /* the deck as an outdoor space (colony-interiors.html's records) */
            const p = onEdge(c, g, ed, t, dv / 2), hx = along ? L / 2 : dv / 2, hz = along ? dv / 2 : L / 2;
            globalThis.VC_DECKS.push({ x0: F.x + p[0] - hx, x1: F.x + p[0] + hx, z0: F.z + p[1] - hz, z1: F.z + p[1] + hz, y: y, ed: ed, cell: c.id });
          }
          if (ver !== 'v_gallery' || y < 0.5) {
            /* posts to the ground under a raised deck, and up to a pent roof */
            const n = Math.max(1, Math.round(L / 2.4)), tan = Math.tan(20 * Math.PI / 180);
            /* the posts stop under the pent roof where it crosses them, not at the wall plate (they poked through) */
            const ph = g.top - 0.25 - (dv - 0.1) * tan - 0.1;
            for (let i = 0; i <= n; i++) {
              const tt = t - L / 2 + 0.1 + (L - 0.2) * i / n, q = onEdge(c, g, ed, tt, dv - 0.1);
              F.box(q[0], 0, q[1], 0.18, ph, 0.18, 0, C.timber, FAM.timber);
            }
            const a = onEdge(c, g, ed, t, 0), b = onEdge(c, g, ed, t, dv + 0.3);
            const [col, fam] = thatchOf(slot(c.id + '.roof') === 'r_grass' ? 'r_grass' : 'r_palm');
            const rcol = /Tile|tile|Horned/.test(slot(c.id + '.roof')) && H.wealth === 'rich' ? C.tile : col, rfam = rcol === C.tile ? FAM.tile : fam;
            F.beam(a[0], g.top - 0.25, a[1], b[0], g.top - 0.25 - (dv + 0.3) * tan, b[1], along ? L + 0.2 : 0.12, along ? 0.12 : L + 0.2, rcol, rfam);
          }
          /* the rail, and the roof life: jars, a drying rack, rolled mats, a hammock rope */
          if (y > 0.5) {
            const q = onEdge(c, g, ed, t, dv - 0.08);
            F.box(q[0], y + 0.85, q[1], along ? L : 0.08, 0.08, along ? 0.08 : L, 0, C.trim, FAM.timber);
            F.box(q[0], y, q[1], along ? L : 0.05, 0.85, along ? 0.05 : L, 0, shade(C.timber, -0.05), FAM.bamboo);
          }
          if (ed === 'S' && !abandoned) {
            const j = onEdge(c, g, ed, t - L / 2 + 0.6, dv * 0.5);
            F.cyl(j[0], y, j[1], 0.22, 0.6, 0, JAR, 'terracotta');
            const r = onEdge(c, g, ed, t + L / 2 - 0.9, dv * 0.45);
            F.box(r[0], y, r[1], along ? 1.0 : 0.6, 1.4, along ? 0.6 : 1.0, 0, shade(C.timber, 0.1), FAM.bamboo);
          }
        }
      }
    }

    /* -------------------------------------------------- the way up: ladder or outside stair, both walk records */
    {
      const acc = slot('access.0');
      const raised = cells.find(c => c.post > 0.6 || c.lower > 0);
      if (raised && (acc === 'st_ladder' || acc === 'st_outside')) {
        const c = cells.find(x => freeRuns(H, x, 'S')[0]) || cells[0], g = geomOf(c);
        const run = freeRuns(H, c, 'S')[0], dv = ver ? VCMOD.PARTS[ver].depth : 0;
        const xs = g.X0 + (run[0] - c.x) + 0.6, zf = g.Z0 + c.d + dv, hgt = g.base;
        if (acc === 'st_ladder') {
          const z1 = zf + Math.max(0.5, hgt * 0.35);
          for (const dx of [-0.25, 0.25]) F.beam(xs + dx, 0, z1, xs + dx, hgt + 0.5, zf + 0.05, 0.08, 0.08, C.timber, FAM.timber);
          for (let yy = 0.3; yy < hgt; yy += 0.35) { const zz = z1 - (z1 - zf) * yy / (hgt + 0.5); F.box(xs, yy, zz, 0.55, 0.05, 0.06, 0, C.timber, FAM.timber); }
          walkRec(F, 'ladder', xs, 0, z1, xs, hgt, zf, 0.5);
        } else {
          const n = Math.max(3, Math.ceil(hgt / 0.2)), run2 = n * 0.26, w = 1.0;
          for (let i = 0; i < n; i++) F.box(xs + 0.5, 0, zf + run2 - i * 0.26 - 0.13, w, (i + 1) * hgt / n, 0.26, 0, C.timber, FAM.timber);
          F.box(xs + 1.04, 0, zf + run2 / 2, 0.08, hgt + 0.9, run2, 0, C.trim, FAM.timber);
          walkRec(F, 'stair', xs + 0.5, 0, zf + run2, xs + 0.5, hgt, zf, w);
        }
      }
    }

    /* -------------------------------------------------- annexes */
    for (const a of P.ann) {
      const x = a.x + sx, z = a.z + sz, w = a.w, d = a.d, id = a.part;
      const [tc, tf] = thatchOf(slot('c0.roof') === 'r_grass' ? 'r_grass' : 'r_palm');
      const little = (h, col, fam, pitch) => {   /* a small saddle on a box, its ridge along the longer side */
        /* the eave starts below the wall head by its overhang, so the roof sits on the wall plate, and both gables are
           boarded up to the roof line (the owner's "gable gap" on the bahay's kitchen) */
        const tan = Math.tan((pitch || 45) * Math.PI / 180), ov = 0.3, y0 = h - ov * tan;
        if (d > w + 1e-6) {
          const rise = (w / 2 + ov) * tan;
          for (const sg of [1, -1]) F.beam(x + sg * (w / 2 + ov), y0, z, x, y0 + rise, z, 0.18, d + 0.5, col, fam);
          for (const sg of [1, -1]) F.pyrRoof(x, h - 0.05, z + sg * (d / 2 - 0.04), w, (w / 2) * tan + 0.05, 0.08, 0, C.timber, FAM.timber);
          return;
        }
        const rise = (d / 2 + ov) * tan;
        for (const sg of [1, -1]) F.beam(x, y0, z + sg * (d / 2 + ov), x, y0 + rise, z, w + 0.5, 0.18, col, fam);
        for (const sg of [1, -1]) F.pyrRoof(x + sg * (w / 2 - 0.04), h - 0.05, z, 0.08, (d / 2) * tan + 0.05, d, 0, C.timber, FAM.timber);
      };
      /* a walled annex is a room (VCMOD.ANNEX_ROOM): its door on the face VCMOD.annexDoor names; on the hollow page its
         walls are the plan's, cut at that door */
      const annexDoorway = (hh, col, fam) => {
        const q = VCMOD.annexDoor(H, a), sgz = q.ed === 'S' ? 1 : -1, zf = z + sgz * (d / 2 + 0.03);
        for (const sg of [-1, 1]) F.box(x + sg * 0.54, 0, zf, 0.12, 2.14, 0.1, 0, C.timber, FAM.timber);
        F.box(x, 2.0, zf, 1.2, 0.14, 0.1, 0, C.timber, FAM.timber);
        if (!hollow) F.box(x, 0, zf + sgz * 0.02, 0.95, 2.0, 0.06, 0, shade(C.timber, -0.1), FAM.timber);
      };
      if (id === 'an_kitchen') {
        if (!hollow) F.box(x, 0, z, w, 2.6, d, 0, C.stone, C.stoneFam);
        little(2.6, tc, tf, 40);
        annexDoorway(2.6);
        F.box(x + w * 0.3, 2.6, z, 0.5, 1.8, 0.5, 0, shade(C.stone, -0.1), C.stoneFam);
      } else if (a.lean) {
        /* a lean-to on the gable end: tall posts against the wall, short ones outside, one roof falling away from the house */
        const sg = a.side === 'E' ? 1 : -1, xi = x - sg * w / 2, xo = x + sg * w / 2, lo = Math.max(2.2, a.hi - w * 0.55);
        for (const zz of [z - d / 2 + 0.15, z + d / 2 - 0.15]) {
          F.box(xi + sg * 0.12, 0, zz, 0.18, a.hi, 0.18, 0, C.timber, FAM.timber);
          F.box(xo - sg * 0.12, 0, zz, 0.18, lo, 0.18, 0, C.timber, FAM.timber);
        }
        F.beam(xi - sg * 0.1, a.hi + 0.1, z, xo + sg * 0.35, lo - 0.15, z, 0.16, d + 0.4, tc, tf);
        if (id === 'an_resinShed') for (let i = 0; i < 3; i++) F.box(x, 0.6 + i * 0.55, z, w - 0.6, 0.05, d - 0.8, 0, i === 1 ? RESIN : 0x6a4a30, 'wood');
        if (id === 'an_boatShed') F.ell(x, 0.4, z, 0.45, 0.3, d * 0.42, 0, 0x5a4030, 'wood');
      } else if (id === 'an_resinShed' || id === 'an_dryingFloor' || id === 'an_boilingHouse' || id === 'an_servants' || id === 'an_boatShed') {
        const walled = id === 'an_boilingHouse' || id === 'an_servants';
        const hh = id === 'an_dryingFloor' ? 2.0 : 2.6;
        if (id === 'an_dryingFloor') {
          F.box(x, 0, z, w, 0.3, d, 0, shade(C.stone, 0.2), C.stoneFam);
          for (let i = 0; i < 5; i++) F.box(x - w / 2 + 0.6 + i * (w - 1.2) / 4, 0.3, z, 0.6, 0.06, d - 1.2, 0, 0x5a3a24, 'wood');
          F.box(x + w / 2 - 0.9, 0, z - d / 2 + 0.9, 1.6, 2.0, 1.6, 0, C.timber, FAM.timber);
        } else if (walled) {
          if (!hollow) F.box(x, 0, z, w, hh, d, 0, id === 'an_servants' ? C.timber : C.stone, id === 'an_servants' ? FAM.timber : C.stoneFam);
          little(hh, tc, tf, walled ? 40 : 45);
          if (walled) annexDoorway(hh);
          if (id === 'an_boilingHouse') F.cyl(x + w / 2 + 0.5, 0, z, 0.45, 6.0, 0, shade(C.stone, -0.15), C.stoneFam);
        } else {
          for (const p of [[-1, -1], [1, -1], [-1, 1], [1, 1]]) F.box(x + p[0] * (w / 2 - 0.12), 0, z + p[1] * (d / 2 - 0.12), 0.18, hh, 0.18, 0, C.timber, FAM.timber);
          little(hh, tc, tf, 45);
          if (id === 'an_resinShed') for (let i = 0; i < 3; i++) F.box(x, 0.6 + i * 0.55, z, w - 0.6, 0.05, d - 0.8, 0, i === 1 ? RESIN : 0x6a4a30, 'wood');
          if (id === 'an_boatShed') F.ell(x, 0.4, z, 0.45, 0.3, d * 0.42, 0, 0x5a4030, 'wood');
        }
      } else if (id === 'an_granary') {
        for (const p of [[-1, -1], [1, -1], [-1, 1], [1, 1]]) {
          F.box(x + p[0] * 0.9, 0, z + p[1] * 0.9, 0.16, 1.3, 0.16, 0, C.timber, FAM.timber);
          F.cyl(x + p[0] * 0.9, 1.05, z + p[1] * 0.9, 0.3, 0.06, 0, shade(C.stone, 0.1), C.stoneFam);   /* rat guards */
        }
        F.box(x, 1.3, z, w - 0.2, 1.4, d - 0.2, 0, C.timber, FAM.bamboo);
        little(2.7, tc, tf, 50);
      } else if (id === 'an_cistern') {
        F.cyl(x, 0, z, w / 2 - 0.05, 1.6, 0, C.stone, C.stoneFam);
        F.cyl(x, 1.55, z, w / 2 - 0.25, 0.06, 0, WATER, 'glass');
      } else if (id === 'an_stable') {
        /* the stable range: stone stalls' back wall, posts on the yard side, a long thatch saddle, mangers and a hay rack */
        F.box(x, 0, z - d / 2 + 0.25, w, 2.4, 0.5, 0, C.stone, C.stoneFam);
        for (let i = 0; i <= 4; i++) { const zz = z - d / 2 + 0.6 + (d - 0.9) * i / 4; F.box(x + w / 2 - 0.15, 0, zz, 0.2, 2.4, 0.2, 0, C.timber, FAM.timber); F.box(x - w / 2 + 0.15, 0, zz, 0.2, 2.4, 0.2, 0, C.timber, FAM.timber); }
        for (let i = 1; i < 4; i++) F.box(x, 0, z - d / 2 + d * i / 4, w - 0.4, 1.3, 0.08, 0, shade(C.timber, 0.1), FAM.timber);
        const tan = Math.tan(45 * Math.PI / 180), y0 = 2.4 - 0.4 * tan, rise = (w / 2 + 0.4) * tan;
        for (const sg of [1, -1]) F.beam(x + sg * (w / 2 + 0.4), y0, z, x, y0 + rise, z, 0.18, d + 0.6, tc, tf);
        for (const sg of [1, -1]) F.pyrRoof(x, 2.35, z + sg * (d / 2 - 0.04), w, (w / 2) * tan + 0.05, 0.08, 0, C.timber, FAM.timber);
      } else if (id === 'an_privy') {
        F.box(x, 0, z, w, 2.0, d, 0, BAMBOO, FAM.bamboo);
        F.beam(x, 2.3, z - d / 2 - 0.15, x, 2.0, z + d / 2 + 0.15, w + 0.3, 0.12, tc, tf);
      } else if (id === 'an_watchtower') {
        for (const p of [[-1, -1], [1, -1], [-1, 1], [1, 1]]) F.box(x + p[0] * 1.2, 0, z + p[1] * 1.2, 0.22, 6.6, 0.22, 0, C.timber, FAM.timber);
        F.box(x, 5.0, z, w, 0.18, d, 0, C.timber, FAM.timber);
        F.box(x, 5.18, z, w, 0.9, d, 0, TARRED, FAM.tarred);
        F.pyrRoof(x, 6.6, z, w + 0.6, 1.6, d + 0.6, 0, tc, tf);
        F.rod(x - 1.2, 0, z + 1.4, x - 1.2, 5.0, z + 1.25, 0.05, C.timber, 'wood');
        walkRec(F, 'ladder', x - 1.2, 0, z + 1.4, x - 1.2, 5.0, z + 1.25, 0.5);
      }
    }

    /* -------------------------------------------------- the yard */
    {
      const Y = P.yardBox, x0 = Y.x0 + sx, x1 = Y.x1 + sx, z0 = Y.z0 + sz, z1 = Y.z1 + sz;
      if (Array.isArray(globalThis.VC_DECKS)) {   /* the yard as an outdoor space, less the house and its annexes */
        const hs = [{ x0: P.house.x0 + sx, x1: P.house.x1 + sx, z0: P.house.z0 + sz, z1: P.house.z1 + sz }]
          .concat(P.ann.filter(a => a.part !== 'an_watchtower').map(a => ({ x0: a.x + sx - a.w / 2, x1: a.x + sx + a.w / 2, z0: a.z + sz - a.d / 2, z1: a.z + sz + a.d / 2 })))
          .map(b => ({ x0: F.x + b.x0, x1: F.x + b.x1, z0: F.z + b.z0, z1: F.z + b.z1 }));
        globalThis.VC_DECKS.push({ yard: true, holes: hs, x0: F.x + x0, x1: F.x + x1, z0: F.z + z0, z1: F.z + z1, y: 0, ed: 'yard', cell: 'yard' });
      }
      const line = (side, id, gate) => {
        const along = side === 'S' || side === 'N', zz = side === 'S' ? z1 : z0, xx = side === 'E' ? x1 : x0;
        const a0 = along ? x0 : z0, a1 = along ? x1 : z1, mid = (a0 + a1) / 2, gap = gate ? 1.8 : 0;
        for (const [s0, s1] of gap ? [[a0, mid - gap / 2], [mid + gap / 2, a1]] : [[a0, a1]]) {
          const L = s1 - s0, m = (s0 + s1) / 2;
          const at = (u) => along ? [u, zz] : [xx, u];
          if (id === 'y_stockade') {
            const p = at(m);
            F.box(p[0], 0, p[1], along ? L : 0.26, 2.6, along ? 0.26 : L, 0, shade(C.timber, 0.05), FAM.timber);
            for (let u = s0 + 0.6; u < s1; u += 1.2) { const q = at(u); F.cone(q[0], 2.6, q[1], 0.16, 0.35, 0, shade(C.timber, 0.05), FAM.timber); }
          } else if (id === 'y_laterite' || id === 'y_lahar') {
            const p = at(m), hh = id === 'y_lahar' ? 1.6 : 1.3;
            F.box(p[0], 0, p[1], along ? L : 0.45, hh, along ? 0.45 : L, 0, id === 'y_lahar' ? shade(STONE.basalt[0], 0.15) : STONE.laterite[0], id === 'y_lahar' ? FAM.basalt : FAM.laterite);
          } else {
            const n = Math.max(1, Math.ceil(L / 2.4));
            for (let i = 0; i <= n; i++) { const q = at(s0 + L * i / n); F.box(q[0], 0, q[1], 0.1, 1.2, 0.1, 0, BAMBOO, FAM.bamboo); }
            for (const hh of [0.4, 0.95]) { const p = at(m); F.box(p[0], hh, p[1], along ? L : 0.06, 0.06, along ? 0.06 : L, 0, BAMBOO, FAM.bamboo); }
          }
        }
      };
      const ys = {};
      for (const y of P.yard) ys[y.id] = y.part;
      const gateS = ys['yard.S.1'] === 'y_gate';
      if (ys['yard.S.0']) line('S', ys['yard.S.0'], gateS);
      if (ys['yard.N.0'] === 'y_stockade') { line('N', 'y_stockade', false); line('E', 'y_stockade', false); line('W', 'y_stockade', false); }
      if (ys['yard.N.2'] === 'y_lahar') line('N', 'y_lahar', false);
      if (gateS && ys['yard.S.0']) {
        for (const sg of [-1, 1]) F.box((x0 + x1) / 2 + sg * 1.0, 0, z1, 0.3, 2.9, 0.3, 0, ys['yard.S.0'] === 'y_laterite' ? STONE.laterite[0] : C.timber, FAM.timber);
        F.box((x0 + x1) / 2, 2.7, z1, 2.3, 0.2, 0.3, 0, C.trim, FAM.timber);
      }
    }

    /* -------------------------------------------------- dress */
    {
      const c0 = cells[0], g0 = geomOf(c0);
      /* a piece hung on (or stood before) a wall takes the nearest stretch clear of every opening on that wall: a salvage
         plank was nailed over a door (the as-built pass: a way out running into it) */
      const spans = ed => Object.keys(H.slots).filter(k => k.indexOf(c0.id + '.' + ed + '.') === 0 && VCMOD.PARTS[H.slots[k]] && H.slots[k] !== 'win_blank')
        .map(k => { const q = VCMOD.openingAt(H, k); return q ? [q.t - 0.75, q.t + 0.75] : null; }).filter(Boolean);
      const wallSpot = (ed, t0, w) => {
        const L = ed === 'S' || ed === 'N' ? c0.w : c0.d, sp = spans(ed);
        for (let i = 0; i < 40; i++) {
          const t = t0 + (i % 2 ? 1 : -1) * Math.ceil(i / 2) * 0.2;
          if (t - w / 2 < 0.15 || t + w / 2 > L - 0.15) continue;
          if (sp.every(r => t + w / 2 <= r[0] || t - w / 2 >= r[1])) return t;
        }
        return null;
      };
      const dress = Object.keys(H.slots).filter(k => /^dress\./.test(k)).map(k => H.slots[k]);
      const yard = (P.house.z1 + sz) - 0.5;   /* plan() keeps a metre before the front for this row */
      let dx = P.house.x0 + sx + 0.6;
      for (const id of dress) {
        if (id === 'dr_ancestorPost') { F.cyl(dx, 0, yard, 0.16, 2.2, 0, CARVED, FAM.carved); F.ell(dx, 2.4, yard, 0.22, 0.28, 0.2, 0, CARVED, FAM.carved); dx += 1.0; }
        else if (id === 'dr_resinRack') { F.box(dx + 0.5, 0, yard, 1.2, 1.1, 0.5, 0, C.timber, FAM.bamboo); F.box(dx + 0.5, 1.1, yard, 1.0, 0.08, 0.4, 0, RESIN, 'wood'); dx += 1.6; }
        else if (id === 'dr_jars') { for (let i = 0; i < 3; i++) F.cyl(dx + i * 0.5, 0, yard + 0.2, 0.2, 0.55, 0, JAR, 'terracotta'); dx += 1.7; }
        else if (id === 'dr_diamondMark') { const p = onEdge(c0, g0, 'S', c0.w / 2, 0.05); diamond(p[0], g0.top - 0.6, p[1], 0.4, C.trim, true, FAM.timber); }
        else if (id === 'dr_rainChain') { const p = onEdge(c0, g0, 'S', 0.3, 0.6); F.rod(p[0], 0.5, p[1], p[0], g0.top - 0.1, p[1], 0.03, COPPER, FAM.copper); F.cyl(p[0], 0, p[1], 0.22, 0.5, 0, JAR, 'terracotta'); }
        else if (id === 'dr_patch') { const t = wallSpot('S', c0.w * 0.7, 0.9); if (t == null) continue; const p = onEdge(c0, g0, 'S', t, 0.04); F.box(p[0], g0.base + 0.6, p[1], 0.9, 0.7, 0.04, 0, shade(C.timber, 0.25), FAM.timber); }
        else if (id === 'dr_bellFrame') {
          /* two posts and a beam beside the chapel's front, the bell hung under a little thatch cap */
          for (const sg of [-0.7, 0.7]) F.box(dx + sg, 0, yard, 0.22, 3.4, 0.22, 0, C.timber, FAM.timber);
          F.box(dx, 3.3, yard, 1.8, 0.2, 0.24, 0, C.timber, FAM.timber);
          F.frustum(dx, 2.5, yard, 0.24, 0.12, 0.7, 0, 0x8a6a3a, 'bronze', 12);
          F.pyrRoof(dx, 3.5, yard, 2.0, 0.6, 0.7, 0, C.palm, FAM.palm);
          dx += 2.2;
        }
        else if (id === 'dr_sunDisc') {
          /* the Sun's gilt disc on the front gable, its rays as a ring of short rods */
          const p = onEdge(c0, g0, 'S', c0.w / 2, 0.12), cy = g0.top + (c0.w / 2) * Math.tan((c0.pitch || 45) * Math.PI / 180) * 0.45;
          F.rod(p[0], cy, p[1], p[0], cy, p[1] + 0.08, 0.5, GOLD, 'gold');
          for (let i = 0; i < 12; i++) { const a = i * Math.PI / 6; F.rod(p[0] + Math.cos(a) * 0.55, cy + Math.sin(a) * 0.55, p[1] + 0.05, p[0] + Math.cos(a) * 0.8, cy + Math.sin(a) * 0.8, p[1] + 0.05, 0.03, GOLD, 'gold'); }
        }
        else if (id === 'dr_scales') {
          /* the crown's resin scales: a beam on a post, two pans, weights stacked by it */
          const t = wallSpot('S', c0.w * 0.75, 2.4); if (t == null) continue;
          const p = onEdge(c0, g0, 'S', t, 1.2);
          F.box(p[0], 0, p[1], 0.16, 2.2, 0.16, 0, C.timber, FAM.timber);
          F.box(p[0], 2.1, p[1], 1.6, 0.08, 0.08, 0, IRON, 'metal');
          for (const sg of [-0.75, 0.75]) { F.rod(p[0] + sg, 2.1, p[1], p[0] + sg, 1.2, p[1], 0.01, IRON, 'metal'); F.cyl(p[0] + sg, 1.15, p[1], 0.3, 0.05, 0, 0x8a6a3a, 'bronze'); }
          F.box(p[0] + 1.2, 0, p[1], 0.5, 0.4, 0.4, 0, IRON, 'metal');
        }
        else if (id === 'dr_salvage') { const t = wallSpot('S', c0.w * 0.3, 1.1); if (t == null) continue; const p = onEdge(c0, g0, 'S', t, 0.05); F.box(p[0], g0.base + 0.3, p[1], 1.1, 0.9, 0.06, 0, 0x6a6a60, 'wood'); }
      }
    }
  }

  /* ---------------------------------------------------------------- the catalog's entries */
  function registerColonyEntry(spec) {
    const key = spec.key, base = spec.base, wealths = spec.wealths, opts = spec.opts || [];
    /* a row that shows one frame (the lines, the blockhouse) steps the seed until the record draws it: deterministic, the
       first seed of the sequence that does */
    const memo = {};
    function houseAt(v, extraSeed) {
      const mk = (v | 0) + ':' + (extraSeed | 0);
      if (memo[mk]) return memo[mk];
      const o = Object.assign({}, opts[v | 0] || {}), want = o.frame;
      delete o.frame;
      let H = null;
      for (let k = 0; k < 64; k++) {
        const seed = KMODHOUSE.seedFor(base, v | 0, (extraSeed | 0) + k * 7919);
        H = VCMOD.house(Object.assign({ id: key + '#' + (v | 0), wealth: wealths[v | 0], seed: seed }, o));
        if (!want || H.frame.kind === want) break;
      }
      return (memo[mk] = H);
    }
    const vDims = wealths.map(function (_, v) {
      return { get w() { return houseAt(v, 0).need.w; }, get d() { return houseAt(v, 0).need.d; }, get h() { return houseAt(v, 0).need.h; } };
    });
    function maxDim(axis) { let m = 0; for (let i = 0; i < vDims.length; i++) if (vDims[i][axis] > m) m = vDims[i][axis]; return m; }
    ASSET({
      key: key, name: spec.name, culture: 'voth', family: 'housing', source: 'voth-colony-modular',
      districts: spec.districts, wealth: spec.wealthBand, blurb: spec.blurb,
      w: maxDim('w'), d: maxDim('d'), h: maxDim('h'), variants: wealths.length, variantDims: vDims,
      ruinOf: function (v) { return houseAt(v, 0).style.state === 'abandoned'; },
      houseOf: function (v) { return houseAt(v, 0); },   /* the record a variant draws (colony-interiors.html plans its interior) */
      build: function (F) {
        const v = (F.variant | 0) % wealths.length, defA = 7, defB = 7 + v * 13;
        const extra = (F.seed != null && F.seed !== defA && F.seed !== defB && F.seed !== 1) ? (F.seed | 0) : 0;
        drawColonyHouse(F, houseAt(v, extra));
      }
    });
  }

  registerColonyEntry({
    key: 'voth_colony_clearing', name: 'Throne Colony: Clearing Claims and Stilt Houses', base: 4101,
    wealths: ['poor', 'poor', 'poor', 'poor', 'poor', 'poor'],
    opts: [{ occupant: 'colonist', zone: 'wet' }, { occupant: 'fisher', zone: 'isle' }, { occupant: 'convert', zone: 'wet' },
      { occupant: 'colonist', zone: 'savanna' }, { occupant: 'trader', zone: 'isle' }, { occupant: 'colonist', zone: 'wet', state: 'abandoned' }],
    districts: ['frontier', 'plantation', 'shore'], wealthBand: [0, 0.32],
    blurb: 'The Throne colonies\' first-year claims in the burnt slash and Islander-style pile houses in Vothic dress: bamboo and palm mats on hardwood posts under palm or grass thatch, ladders up, a convert\'s ancestor post beside the Sun\'s niche.'
  });
  registerColonyEntry({
    key: 'voth_colony_bahay', name: 'Throne Colony: Stone-and-Timber Houses', base: 4201,
    wealths: ['middle', 'middle', 'middle', 'middle', 'middle', 'middle'],
    opts: [{ occupant: 'colonist', zone: 'wet', blend: 0.8 }, { occupant: 'trader', zone: 'isle', ground: 'coral' }, { occupant: 'colonist', zone: 'cloud' },
      { occupant: 'colonist', zone: 'savanna', blend: 0.5 }, { occupant: 'fisher', zone: 'isle' }, { occupant: 'colonist', zone: 'wet', state: 'failing' }],
    districts: ['frontier', 'plantation', 'harbour'], wealthBand: [0.3, 0.68],
    blurb: 'The colonist\'s house, the kit\'s signature: a Vothic ground storey of basalt, tuff, laterite or coral under an Islander timber living storey, a steep saddle whose horns sweep up and end in Vothic diamonds, a veranda for the roof life.'
  });
  registerColonyEntry({
    key: 'voth_colony_rich', name: 'Throne Colony: Planters\' Houses', base: 4301,
    wealths: ['rich', 'rich', 'rich', 'rich'],
    opts: [{ occupant: 'planter', zone: 'wet', state: 'working', blend: 0.7 }, { occupant: 'planter', zone: 'wet', state: 'converted', crop: 'coffee' },
      { occupant: 'trader', zone: 'isle' }, { occupant: 'planter', zone: 'cloud', state: 'working' }],
    districts: ['plantation', 'wealthy'], wealthBand: [0.66, 1.0],
    blurb: 'Planters\' and factors\' houses over the groves: an arcaded tuff basement, a wrap-round veranda, horned hips in fired tile or Zey\'danin copper, the crop\'s works, the servants\' range.'
  });
  registerColonyEntry({
    key: 'voth_colony_civic', name: 'Throne Colony: Civic Buildings', base: 4601,
    wealths: ['rich', 'rich', 'rich', 'rich', 'rich'],
    opts: [{ civic: 'chapel', zone: 'wet', blend: 0.8 }, { civic: 'chapel', zone: 'isle', blend: 0.2 }, { civic: 'garrison', zone: 'savanna' },
      { civic: 'resinHouse', zone: 'wet' }, { civic: 'waystation', zone: 'cloud', blend: 0.7 }],
    districts: ['civic', 'frontier'], wealthBand: [0.5, 1.0],
    blurb: 'The colonies\' four civic buildings: the Sun chapel (a tall stone nave under horned tile or Zey\'danin copper, the Sun\'s gilt disc on its gable, a bell frame), the garrison post (a blockhouse and a barracks range in a stockade round a drill yard), the resin house where the crown weighs the Ranj (stone to the eaves, a barred strongroom, the scales), and the waystation on the cart road (a stable range and a cistern).'
  });
  registerColonyEntry({
    key: 'voth_colony_lines', name: 'Throne Colony: Labour Lines', base: 4401,
    wealths: ['poor', 'poor', 'poor', 'poor'],
    opts: [{ occupant: 'labourer', labour: 'slave', zone: 'wet', bays: 8 }, { occupant: 'labourer', labour: 'indentured', zone: 'isle', bays: 5 },
      { occupant: 'labourer', labour: 'hired', zone: 'savanna', bays: 4 }, { occupant: 'labourer', labour: 'slave', zone: 'cloud', bays: 6 }],
    districts: ['plantation'], wealthBand: [0, 0.2],
    blurb: 'The plantations\' labour lines: a row of bays on posts under one long roof, a shared cookhouse; the slave lines (Nazarites, Wingmen, Ring Sea captives) stand in a stockade under a watch tower, the indentured and hired lines open.'
  });
  registerColonyEntry({
    key: 'voth_colony_blockhouse', name: 'Throne Colony: Blockhouses', base: 4501,
    wealths: ['middle', 'middle', 'rich', 'rich'],
    opts: [{ occupant: 'overseer', zone: 'savanna', frame: 'blockhouse' }, { occupant: 'overseer', zone: 'cloud', frame: 'blockhouse' },
      { occupant: 'overseer', zone: 'wet', frame: 'blockhouse' }, { occupant: 'overseer', zone: 'savanna', frame: 'blockhouse', state: 'abandoned' }],
    districts: ['frontier', 'plantation'], wealthBand: [0.35, 0.8],
    blurb: 'The guard posts at the forest edge and in the contested savanna and cloud belt: a two-storey stone tower with a tarred timber fighting storey jettied over it, slits all round, a barred door, a low range beside it.'
  });
})();
