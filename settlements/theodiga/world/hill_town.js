/* [G data] THEODIGA ON THE SHELF AND ITS SLOPE (settlements/theodiga/PLAN-PROVINCE.md 2c, 2d and 9a: the owner, 2026-12-14,
   option (b) "shrink the shelf": the rim strip at +28 over the crest, the town terraced up the natural slope east of it in
   Atitlan-style undercrofts, the 0.8 cap a backstop). lay_town.js calls it with the page's town (src/40-th-town.js, laid as
   before on the old bench: its quarters, its census and its buildings are the programme) and the ground; it re-sites every
   building but the farms one for one (the same id, quarter, class and people), so the census is the page's:
     - the strip (lf_theodiga_shelf): Bazaar Street along it, Gate Square at its south end by the dam's east abutment, the
       civic buildings of the square, the bazaar and the gate on the street's uphill side;
     - the terraces: contour streets every ROW_DY of height up the slope, each row's houses on its downhill side, their fronts
       and street doors on the street, their backs stepping down the slope in undercrofts (XSMOD's slope forms, 88s DROPS;
       a tenth Atitlan stone houses, XATMOD's, front downhill, by the owner's 70/20/10 mix); stairs up the fall line between
       the rows;
     - the fixed buildings (civic, the Qiblai rows and shops, the bazaar's sheds) where their podium is lowest, on the strip or
       a row, a podium at most PODIUM (the strip) or PODIUM_ROW (a row) of their own drop (Qiblai's battered bases; the scrap houses take no tall plinth);
     - the farms and their fields stay on the old bench above, as the plan's fields.
   Every placement is order-free given the programme (the rows and slots are walked in a fixed order, no draws). Records in the
   world dam frame (x east across the span, z downstream, y over the dam's foot), as lay_town writes. */
'use strict';
const SIN = Math.sin, COS = Math.cos;
const ROW_DY = 20;            /* the height between contour streets (m): 25.6 m apart on the 0.78 slope, 19 m clear between them */
const BASE_MAX = 2.4;         /* the terrace-stone base a house may stand on below its deepest undercroft (m) */
const BASE_RICH = 5.0;        /* a rich house's (13.9 to 14.4 m deep, too deep for its undercrofts on the 0.78 slope): a villa on its terrace */
const baseMax = wealth => wealth === 'rich' ? BASE_RICH : BASE_MAX;
const ROW_W = 4.4;            /* a contour street's width */
const STAIR_W = 2.6;          /* a stair lane up the fall line */
const STAIR_EVERY = 70;       /* metres of contour between stair lanes */
const AVE_W = 9;              /* Bazaar Street */
const GAP = 0.4;              /* street edge to a building's front */
/* the terrace streets' benches (PLAN-PROVINCE.md 2c: "a battered retaining wall a row"): a contour street is cut level into the
   slope at its downhill edge's ground, a battered stone wall up its uphill cut. WALL_T the wall's top, WALL_BATTER its batter (run
   per rise); BENCH_KEEP what a building keeps clear of the street's uphill edge (the wall's foot and its cut) */
const WALL_T = 0.6, WALL_BATTER = 1 / 8, BENCH_KEEP = 1.6;
const PODIUM = {civic: 9.5, fixed: 7.0};
/* the town laid compactly (the owner, 2026-12-17: rows 7-17 had been cut and walled but stood empty, the civic and work buildings
   and the rich houses on the shoulder 200 m above the houses, the only ground gentle enough for their podia). The slope under the
   rows is 0.78 from the strip to +550, so on a terrace row a fixed building stands on a battered podium up to PODIUM_ROW (a guild
   hall 21 m deep drops 16 m), the bands between the streets are deep enough for it (ROW_DY), and ROW_PREF, the score a row's
   height costs, puts each on the lowest row that takes it */
const PODIUM_ROW = {civic: 17.0, fixed: 13.0}, ROW_PREF = 6;
const DWELLING = /^xa_scrap_(house|row|tank_house|shacks|glint|hull|court)$/;
const STRIP_QUARTERS = {square: 1, bazaar: 1, gate: 1};
const QUARTER_ROWS = {square: 0, gate: 0, bazaar: 1, salvage: 2, farmers: 4, poor: 6};   /* the row a quarter's houses start on */
const r3 = v => Math.round(v * 1000) / 1000;

module.exports = function hillTown(P) {
  const {H, G, LF, prog, farmWays, XSMOD, XATMOD, QMOD, KMH} = P;
  const crest = G.crest - G.foot, lake = G.lake;
  const shelf = LF.landforms.find(l => l.id === 'lf_theodiga_shelf'), terr = LF.landforms.find(l => l.id === 'lf_theodiga_terraces');
  const stripY = u => crest + shelf.level_m + shelf.fall * (u - shelf.u0);
  const rep = {rows: 0, unplaced: [], forms: {}, kits: {}, podium_max: 0};
  /* ---------------------------------------------------------------- geometry */
  const rot = (ry, lx, lz) => [lx * COS(ry) + lz * SIN(ry), -lx * SIN(ry) + lz * COS(ry)];
  const obb = b => ({c: [b.x, b.z], u: [COS(b.ry), -SIN(b.ry)], v: [SIN(b.ry), COS(b.ry)], hw: b.w / 2, hd: b.d / 2});
  const pen = (A, B) => { let m = 1e9; for (const ax of [A.u, A.v, B.u, B.v]) { const pr = F => Math.abs(F.u[0] * ax[0] + F.u[1] * ax[1]) * F.hw + Math.abs(F.v[0] * ax[0] + F.v[1] * ax[1]) * F.hd;
    const d = Math.abs((A.c[0] - B.c[0]) * ax[0] + (A.c[1] - B.c[1]) * ax[1]); m = Math.min(m, pr(A) + pr(B) - d); } return m; };
  const corners = o => [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([a, b]) => [o.c[0] + a * o.hw * o.u[0] + b * o.hd * o.v[0], o.c[1] + a * o.hw * o.u[1] + b * o.hd * o.v[1]]);
  const segD = (p, a, b) => { const dx = b[0] - a[0], dz = b[1] - a[1], l = dx * dx + dz * dz || 1, t = Math.max(0, Math.min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / l)); return Math.hypot(p[0] - a[0] - t * dx, p[1] - a[1] - t * dz); };
  const inPoly = (p, Q) => { let c = false; for (let i = 0, j = Q.length - 1; i < Q.length; j = i++) { const a = Q[i], b = Q[j]; if ((a[1] > p[1]) !== (b[1] > p[1]) && p[0] < (b[0] - a[0]) * (p[1] - a[1]) / (b[1] - a[1]) + a[0]) c = !c; } return c; };
  /* the ground under an oriented box: lo, hi, and its edges' means (front +v, back -v) */
  function under(b) { const o = obb(b); let lo = 1e9, hi = -1e9, bad = false;
    for (let i = 0; i <= 4; i++) for (let j = 0; j <= 4; j++) { const a = -1 + i / 2, c = -1 + j / 2, x = o.c[0] + a * o.hw * o.u[0] + c * o.hd * o.v[0], z = o.c[1] + a * o.hw * o.u[1] + c * o.hd * o.v[1], h = H(x, z);
      if (!isFinite(h) || h < lake + 3) bad = true; else { lo = Math.min(lo, h); hi = Math.max(hi, h); } }
    const edge = s => { let t = 0, n = 0; for (let i = 0; i <= 4; i++) { const a = -1 + i / 2, h = H(o.c[0] + a * o.hw * o.u[0] + s * o.hd * o.v[0], o.c[1] + a * o.hw * o.u[1] + s * o.hd * o.v[1]); if (isFinite(h)) { t += h; n++; } } return n ? t / n : NaN; };
    const emin = s => { let m = 1e9; for (let i = 0; i <= 4; i++) { const a = -1 + i / 2, h = H(o.c[0] + a * o.hw * o.u[0] + s * o.hd * o.v[0], o.c[1] + a * o.hw * o.u[1] + s * o.hd * o.v[1]); if (isFinite(h)) m = Math.min(m, h); } return m; };
    return {bad, lo, hi, front: edge(1), back: edge(-1), backMin: emin(-1), frontMax: (() => { let m = -1e9; for (let i = 0; i <= 4; i++) { const a = -1 + i / 2; m = Math.max(m, H(o.c[0] + a * o.hw * o.u[0] + o.hd * o.v[0], o.c[1] + a * o.hw * o.u[1] + o.hd * o.v[1])); } return m; })()}; }
  /* ---------------------------------------------------------------- occupancy: the boxes placed and the ways, on a 32 m hash */
  const CELL = 32, grid = new Map(), ways = [];
  const cellsOf = (x, z, r) => { const out = []; for (let i = Math.floor((x - r) / CELL); i <= Math.floor((x + r) / CELL); i++) for (let j = Math.floor((z - r) / CELL); j <= Math.floor((z + r) / CELL); j++) out.push(i + ',' + j); return out; };
  const put = (o, kind, ref) => { const r = Math.hypot(o.hw, o.hd); for (const k of cellsOf(o.c[0], o.c[1], r)) { if (!grid.has(k)) grid.set(k, []); grid.get(k).push({kind, o, ref}); } };
  const addWay = w => { ways.push(w); for (let i = 1; i < w.pts.length; i++) { const a = [w.pts[i - 1][0], w.pts[i - 1][2]], b = [w.pts[i][0], w.pts[i][2]], m = [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2], L = Math.hypot(b[0] - a[0], b[1] - a[1]);
    const seg = {a, b, hw: w.w / 2};
    /* a terrace street's uphill side is its bench's wall: a building keeps BENCH_KEEP past its edge there (its downhill side, the
       doors' side, as any way) */
    if (w.row) { const L2 = L || 1, n = [(b[1] - a[1]) / L2, -(b[0] - a[0]) / L2], s = H(m[0] + n[0] * 4, m[1] + n[1] * 4) > H(m[0] - n[0] * 4, m[1] - n[1] * 4) ? -1 : 1; seg.down = [n[0] * s, n[1] * s]; }
    for (const k of cellsOf(m[0], m[1], L / 2 + w.w)) { if (!grid.has(k)) grid.set(k, []); grid.get(k).push({kind: 'way', seg}); } } };
  /* a box is clear when it overlaps no building by more than 0.3 m and no way's half width (less 0.6 m, as the test reads) */
  function clear(o, slack) { const Q = corners(o), r = Math.hypot(o.hw, o.hd), seen = new Set(); let O = null;   /* O: its outline every metre */
    for (const k of cellsOf(o.c[0], o.c[1], r)) for (const e of grid.get(k) || []) { if (seen.has(e)) continue; seen.add(e);
      if (e.kind === 'way') { const s = e.seg; if (Math.min(...Q.map(p => segD(p, s.a, s.b))) < s.hw - .6 + (slack || 0) || inPoly(s.a, Q) || inPoly(s.b, Q)) return false;
        if (s.down) { if (!O) { O = []; for (let e = 0; e < 4; e++) { const p = Q[e], r = Q[(e + 1) % 4], m = Math.ceil(Math.hypot(r[0] - p[0], r[1] - p[1])); for (let t = 0; t < m; t++) O.push([p[0] + (r[0] - p[0]) * t / m, p[1] + (r[1] - p[1]) * t / m]); } }
          if (O.some(p => (p[0] - s.a[0]) * s.down[0] + (p[1] - s.a[1]) * s.down[1] < 0 && segD(p, s.a, s.b) < s.hw + BENCH_KEEP)) return false; }
        /* a way's middle crossing the box: its segment against the box's edges */
        const mid = [(s.a[0] + s.b[0]) / 2, (s.a[1] + s.b[1]) / 2]; if (inPoly(mid, Q)) return false; }
      else if (pen(o, e.o) > .3 - (slack || 0)) return false; }
    return true; }
  /* ---------------------------------------------------------------- the strip: Bazaar Street and Gate Square */
  const SO = shelf.outline_uw, half = SO.length / 2, west = SO.slice(0, half), east = SO.slice(half).reverse();
  const edgeAt = (L, w) => { for (let i = 1; i < L.length; i++) { const a = L[i - 1], b = L[i]; if ((a[1] - w) * (b[1] - w) <= 0 && a[1] !== b[1]) return a[0] + (b[0] - a[0]) * (w - a[1]) / (b[1] - a[1]); } return NaN; };
  const ave = [];
  for (let w = 44; w <= 476; w += 8) { const u0 = edgeAt(west, w), u1 = edgeAt(east, w); if (!isFinite(u0) || !isFinite(u1)) continue; const u = u0 + Math.min(AVE_W / 2 + 2, (u1 - u0) / 2); ave.push([r3(u), r3(H(u, w)), w]); }
  addWay({cls: 'avenue', w: AVE_W, name: 'Bazaar Street', pts: ave, quarter: 'bazaar'});
  /* Gate Square: the strip at w 56..128 (the crest's head, by the dam's east abutment), a paved square, no building on it */
  const sqW = [56, 128], sqU = w => [edgeAt(west, w), edgeAt(east, w) + 8];
  const square = {id: 'th.town.square', name: 'Gate Square', corners: [[sqU(sqW[0])[0], sqW[0]], [sqU(sqW[0])[1], sqW[0]], [sqU(sqW[1])[1], sqW[1]], [sqU(sqW[1])[0], sqW[1]]].map(p => p.map(r3)), y: r3(stripY(300)), ry: 0};
  { const c = square.corners, cx = c.reduce((s, p) => s + p[0], 0) / 4, cz = c.reduce((s, p) => s + p[1], 0) / 4;
    put({c: [cx, cz], u: [1, 0], v: [0, 1], hw: Math.max(...c.map(p => Math.abs(p[0] - cx))), hd: (sqW[1] - sqW[0]) / 2}, 'square'); }
  /* ---------------------------------------------------------------- the contour streets */
  /* the u where the ground first reaches y walking east from u0 along w (NaN if it never does by u 1100) */
  const climb = (w, y, u0) => { let pu = u0, ph = H(u0, w); for (let u = u0 + 1; u <= 1100; u += 1) { const h = H(u, w); if (!isFinite(h)) return NaN; if (h >= y && ph < y) return pu + (y - ph) / (h - ph); pu = u; ph = h; } return NaN; };
  const slope = (x, z) => Math.hypot(H(x + 3, z) - H(x - 3, z), H(x, z + 3) - H(x, z - 3)) / 6;
  const rows = [];
  const W0 = Math.min(...terr.outline_uw.map(p => p[1])) + 6, W1 = Math.max(...terr.outline_uw.map(p => p[1])) - 6;
  const yTop = Math.max(...prog.filter(L => L.quarter === 'farms').map(L => L.y), crest + 300) - 12;
  for (let k = 1; ; k++) {
    const y = stripY(400) + 4 + k * ROW_DY; if (y > yTop) break;
    let seg = [], segs = [];
    for (let w = W0; w <= W1; w += 4) {
      const u = climb(w, y, 262), s = isFinite(u) ? slope(u, w) : NaN;
      if (!isFinite(u) || s > 1.25 || s < .08 || (seg.length && Math.abs(u - seg[seg.length - 1][0]) > 14)) { if (seg.length > 8) segs.push(seg); seg = []; if (!isFinite(u) || s > 1.25 || s < .08) continue; }
      seg.push([u, w]); }
    if (seg.length > 8) segs.push(seg);
    for (const S of segs) { for (let p = 0; p < 3; p++) for (let i = 1; i < S.length - 1; i++) S[i][0] = (S[i - 1][0] + S[i][0] * 2 + S[i + 1][0]) / 4;
      const pts = S.map(([u, w]) => [r3(u), r3(H(u, w)), r3(w)]);
      const R = {k, y, pts, id: 't' + k + '_' + rows.filter(r => r.k === k).length}; rows.push(R);
      addWay({cls: 'side', w: ROW_W, name: 'terrace street ' + R.id, pts, row: R.id}); }
  }
  rep.rows = rows.length;
  /* the stair lanes up the fall line: from Bazaar Street (or a row) to the row above, every STAIR_EVERY m along w */
  for (let w = W0 + 30; w <= W1 - 20; w += STAIR_EVERY) {
    const pts = []; let u = edgeAt(east, w); if (!isFinite(u)) u = 300;
    for (let k = 0; k < 2000 && pts.length < 400; k++) { const h = H(u, w); if (!isFinite(h) || h > yTop + ROW_DY) break; pts.push([r3(u), r3(h), w]); u += 2; }
    if (pts.length > 10) addWay({cls: 'stair', w: STAIR_W, name: 'the stair at w ' + w, pts}); }
  /* a polyline's point, tangent and downhill normal at arc length s */
  function along(pts, s) { let acc = 0; for (let i = 1; i < pts.length; i++) { const a = [pts[i - 1][0], pts[i - 1][2]], b = [pts[i][0], pts[i][2]], L = Math.hypot(b[0] - a[0], b[1] - a[1]);
      if (acc + L >= s || i === pts.length - 1) { const t = Math.max(0, Math.min(1, (s - acc) / (L || 1))), p = [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t], tg = [(b[0] - a[0]) / (L || 1), (b[1] - a[1]) / (L || 1)];
        let n = [tg[1], -tg[0]]; if (H(p[0] + n[0] * 4, p[1] + n[1] * 4) > H(p[0] - n[0] * 4, p[1] - n[1] * 4)) n = [-n[0], -n[1]]; return {p, tg, n}; } acc += L; } return null; }
  const lenOf = pts => { let L = 0; for (let i = 1; i < pts.length; i++) L += Math.hypot(pts[i][0] - pts[i - 1][0], pts[i][2] - pts[i - 1][2]); return L; };
  /* ---------------------------------------------------------------- the houses' records */
  const WI = ['poor', 'middle', 'rich'], wealthOf = L => WI.indexOf(L.cls) >= 0 ? L.cls : L.people > 9 ? 'rich' : L.people > 5 ? 'middle' : 'poor';
  /* an XSMOD house (option entry <key>~<tag>#v: seed seedFor(33221, wealth index, v), as the pack draws it) */
  const xsHouse = (wealth, frame, drop, v) => XSMOD.house({wealth, seed: KMH.seedFor(33221, WI.indexOf(wealth), v), frame, drop});
  /* its footprint about its origin (the lot's centre; front +z): the main box, a stoop's 1.2 m in front */
  const xsFoot = Hh => { const B = Hh.frame.boxes, x0 = Math.min(...B.map(b => b.cx - b.W / 2)), x1 = Math.max(...B.map(b => b.cx + b.W / 2)), z0 = Math.min(...B.map(b => b.cz - b.D / 2)), z1 = Math.max(...B.map(b => b.cz + b.D / 2)) + 1.2;
    const T = Hh.frame.tanks || []; return {x0: Math.min(x0, ...T.map(t => t.cx - (t.r || 2))), x1: Math.max(x1, ...T.map(t => t.cx + (t.r || 2))), z0: Math.min(z0, ...T.map(t => t.cz - (t.r || 2))), z1: Math.max(z1, ...T.map(t => t.cz + (t.r || 2)))}; };
  const XS_FORMS = ['flat', 'cellar', 'one', 'one-tall', 'two', 'two-tall'];
  /* the deepest form whose undercroft fits the drop; what it leaves (at most BASE_MAX) is the terrace-stone base under it, the
     plinth skirt the drawer builds from the house's base down to the ground (xs_lake_plinths, as Atitlan's houses stand) */
  const xsPick = (wealth, drop) => { const T = XSMOD.takes(wealth); let f = null; for (const k of XS_FORMS) if (drop >= T[k].drop - .05 && drop < T[k].take[1] + baseMax(wealth)) f = k; return f; };
  /* an Atitlan stone house (XATMOD, the classic Xanadu kit's, ATITLAN.md): free-standing, front downhill, its street floor the
     uphill street behind it; the pack's option entries xa_atl_<w>~free+<drop>#v (v < 2) */
  const ATL_FORMS = ['cellar', 'one', 'one-tall', 'two', 'two-tall'];
  const atHouse = (wealth, drop, v) => XATMOD.forDef(wealth, v, {frame: 'free', drop: drop === 'flat' ? undefined : drop});
  const atPick = (wealth, drop) => { const T = XATMOD.takes(wealth); let f = null; for (const k of ['flat'].concat(ATL_FORMS)) { const t = T[k]; if (t && drop >= t.drop - .05 && drop < t.take[1] + baseMax(wealth)) f = k; } return f; };
  /* a Qiblai row house (QMOD, kits/qiblai 89q6a: the owner's fifth of Qiblai, by lot count): a Tibetan cube on its street like the
     scrap houses, front to the street, its back stepping down in QMOD's undercrofts; the pack's option entries qb_mod_<w>~<drop>#v
     (v < 4), a flat house qb_mod_<w>#v (v < 24) */
  const QB_FORMS = ['flat', 'cellar', 'one', 'one-tall', 'two', 'two-tall'];
  const qbHouse = (wealth, drop, v) => QMOD.house({wealth, seed: KMH.seedFor(33201, WI.indexOf(wealth), v), drop: drop === 'flat' ? undefined : drop});
  const qbFoot = Hh => { const F = Hh.frame; return {x0: -Hh.lot.w / 2, x1: Hh.lot.w / 2, z0: F.cz - F.D / 2 - (F.nd > 0 ? QMOD.UNDER_BACK : 0), z1: F.cz + F.D / 2 + Math.max(.45, Hh.need.front)}; };
  const qbPick = (wealth, drop) => { const T = QMOD.takes(wealth); let f = null; for (const k of QB_FORMS) if (drop >= T[k].drop - .05 && drop < T[k].take[1] + baseMax(wealth)) f = k; return f; };
  /* the programme's buildings to re-site: the farms stay */
  const placed = [], fixed = [], dwell = [];
  for (const L of prog) { if (L.quarter === 'farms') continue; if (!L.civic && DWELLING.test(L.key)) dwell.push(L); else fixed.push(L); }
  /* ---------------------------------------------------------------- a slot: a building's box set down on a street's side */
  /* side +1: the downhill side, the building's front (+z) facing the street (uphill); fwd: how far the front stands from the origin */
  function slotAt(pts, s, wAlong, fwd, depthBack, streetW, up) {
    const A = along(pts, s); if (!A) return null; const n = up ? [-A.n[0], -A.n[1]] : A.n, p = A.p;
    const o = [p[0] + n[0] * (streetW / 2 + GAP + fwd), p[1] + n[1] * (streetW / 2 + GAP + fwd)];
    const ry = Math.atan2(-n[0], -n[1]);   /* local +z to -n: the front to the street */
    return {x: o[0], z: o[1], ry, n};
  }
  const CUT = 1.6;   /* on the strip a building stands on the street's uphill side: its back cut at most this into the slope */
  const boxOf = (sl, f) => { const cx = (f.x0 + f.x1) / 2, cz = (f.z0 + f.z1) / 2, d = rot(sl.ry, cx, cz); return {x: sl.x + d[0], z: sl.z + d[1], w: f.x1 - f.x0, d: f.z1 - f.z0, ry: sl.ry}; };
  function commit(L, rec, b) { const o = obb(b); put(o, 'lot', rec); rec.box = {x: r3(b.x), z: r3(b.z), w: r3(b.w), d: r3(b.d), ry: r3(b.ry)}; placed.push(rec); }
  /* ---------------------------------------------------------------- 1. the fixed buildings: the lowest podium on the strip or a row */
  const streets = [{pts: ave, w: AVE_W, strip: true, k: 0}].concat(rows.map(R => ({pts: R.pts, w: ROW_W, k: R.k, id: R.id})));
  fixed.sort((a, b) => (b.w * b.d) - (a.w * a.d) || (a.id < b.id ? -1 : 1));
  for (const L of fixed) {
    const lim = L.civic ? PODIUM.civic : PODIUM.fixed, pref = STRIP_QUARTERS[L.quarter] ? 0 : (QUARTER_ROWS[L.quarter] || 2) + 1;
    let best = null;
    for (const S of streets) { const len = lenOf(S.pts);
      for (const turn of [0, 1]) { const w = turn ? L.d : L.w, d = turn ? L.w : L.d, f = {x0: -w / 2, x1: w / 2, z0: -d / 2, z1: d / 2};
        const lm = S.strip ? lim : L.civic ? PODIUM_ROW.civic : PODIUM_ROW.fixed;
        for (let s = w / 2 + 2; s < len - w / 2 - 2; s += 3) {
          const sl = slotAt(S.pts, s, w, d / 2, d / 2, S.w, S.strip); if (!sl) continue; const b = boxOf(sl, f), g = under(b);
          if (g.bad) continue; const y = S.strip ? Math.max(g.front, g.hi - CUT) : Math.max(g.frontMax, g.hi - .3), pod = y - g.lo; if (pod > lm || (S.strip && pod > 2.5)) continue;
          const score = pod + ROW_PREF * S.k + Math.abs(S.k - pref) + (S.strip && STRIP_QUARTERS[L.quarter] ? -6 : 0) + s * 1e-4;
          if (best && score >= best.score) continue; if (!clear(obb(b))) continue;
          best = {score, b, y, pod, turn, S}; } } }
    if (!best) { rep.unplaced.push(L.id + ' ' + L.key); continue; }
    const rec = Object.assign({}, L, {x: r3(best.b.x), z: r3(best.b.z), y: r3(best.y), ry: r3(best.b.ry + (best.turn ? Math.PI / 2 : 0)), w: L.w, d: L.d,
      kind: L.civic ? 'civic' : 'work', row: best.S.id || 'strip', podium: r3(best.pod)});
    if (best.turn) { rec.box = null; }
    commit(L, rec, best.b); rec.box.ry = r3(best.b.ry);
    rep.podium_max = Math.max(rep.podium_max, best.pod); rep.kits[L.key.startsWith('qb_') ? 'qiblai' : 'xanadu-scrap'] = (rep.kits[L.key.startsWith('qb_') ? 'qiblai' : 'xanadu-scrap'] || 0) + 1;
  }
  /* ---------------------------------------------------------------- 2. the houses, row by row from the quarter's first row */
  const order = ['square', 'gate', 'bazaar', 'salvage', 'farmers', 'poor'];
  dwell.sort((a, b) => order.indexOf(a.quarter) - order.indexOf(b.quarter) || (a.id < b.id ? -1 : a.id > b.id ? 1 : 0));
  /* the owner's mix by lot count within each quarter's wealth: of every ten houses the fifth an Atitlan stone house (classic Xanadu),
     the second and seventh Qiblai row houses, the rest the scrap modular house */
  const nthOf = {}; for (const L of dwell) { const k = L.quarter + '|' + wealthOf(L); nthOf[L.id] = nthOf[k] = (nthOf[k] || 0) + 1; }
  const queue = dwell.slice();
  const rowsByK = rows.slice().sort((a, b) => a.k - b.k || (a.id < b.id ? -1 : 1));
  const tryHouse = (L, S, s) => {
    const wealth = wealthOf(L), v = (parseInt(L.id.split('.').pop(), 10) || 0);
    const atl = nthOf[L.id] % 10 === 5, qb = nthOf[L.id] % 10 === 2 || nthOf[L.id] % 10 === 7;
    if (atl) {
      const H0 = atHouse(wealth, 'one', v % 2), lot = H0.lot, f = {x0: -lot.w / 2, x1: lot.w / 2, z0: -lot.d / 2, z1: lot.d / 2};
      /* front downhill: the street behind its back (-z) */
      const A = along(S.pts, s); if (!A) return null; const {p, n} = A, o = [p[0] + n[0] * (S.w / 2 + GAP + lot.d / 2), p[1] + n[1] * (S.w / 2 + GAP + lot.d / 2)], ry = Math.atan2(n[0], n[1]);
      const b = boxOf({x: o[0], z: o[1], ry}, f), g = under(b); if (g.bad) return null;
      const yS = under({x: b.x, z: b.z, w: b.w, d: b.d, ry}).back, drop = yS - g.front, form = atPick(wealth, drop); if (!form) return null;
      const Hf = atHouse(wealth, form, v % 2);
      const key = 'xa_atl_' + wealth + '~free' + (form === 'flat' ? '' : '+' + form);
      return {b, w: lot.w, rec: Object.assign({}, L, {key, v: v % 2, kit: 'xanadu-atitlan', x: r3(o[0]), z: r3(o[1]), y: r3(yS), ry: r3(ry), w: lot.w, d: lot.d, h: 14, form, base: r3(yS - Hf.frame.drop), kind: 'house'})};
    }
    if (qb) {
      const H0 = qbHouse(wealth, 'one', v % 4), f0 = qbFoot(H0);
      const sl = slotAt(S.pts, s + (f0.x1 - f0.x0) / 2, 0, f0.z1, 0, S.w); if (!sl) return null;
      const b0 = boxOf(sl, f0), g0 = under(b0); if (g0.bad) return null;
      const form = qbPick(wealth, g0.frontMax - g0.backMin); if (!form) return null;
      const Hf = qbHouse(wealth, form, v % 4), f = qbFoot(Hf), sl2 = slotAt(S.pts, s + (f.x1 - f.x0) / 2, 0, f.z1, 0, S.w), b = boxOf(sl2, f);
      const g = under(b); if (g.bad) return null; const y2 = g.frontMax, form2 = qbPick(wealth, y2 - g.backMin); if (form2 !== form && !(form === 'flat' && form2 === 'cellar')) return null;
      const key = 'qb_mod_' + wealth + (form === 'flat' ? '' : '~' + form);
      return {b, w: f.x1 - f.x0, rec: Object.assign({}, L, {key, v: form === 'flat' ? v % 24 : v % 4, kit: 'qiblai', x: r3(sl2.x), z: r3(sl2.z), y: r3(y2), ry: r3(sl2.ry),
        w: r3(f.x1 - f.x0), d: r3(f.z1 - f.z0), h: 14, form, base: r3(y2 + Hf.frame.yU), kind: 'house', terrace: S.id, _s: s})};
    }
    const row = wealth !== 'rich', frame = row ? 'row' : undefined, vv = v % 4;
    const H0 = xsHouse(wealth, frame, 'one', vv), f0 = xsFoot(H0);
    const sl = slotAt(S.pts, s + (f0.x1 - f0.x0) / 2, 0, f0.z1, 0, S.w); if (!sl) return null;
    const b0 = boxOf(sl, f0), g0 = under(b0); if (g0.bad) { why.bad = (why.bad || 0) + 1; return null; }
    const y = g0.frontMax, drop = y - g0.backMin, form = xsPick(wealth, drop); if (!form) { why[drop < 0 ? 'uphill' : 'steep'] = (why[drop < 0 ? 'uphill' : 'steep'] || 0) + 1;
      const hb = why.drops || (why.drops = {}), bk = drop < 0 ? '<0' : String(2 * Math.floor(Math.min(drop, 30) / 2)); hb[bk] = (hb[bk] || 0) + 1; return null; }
    const Hf = xsHouse(wealth, frame, form, vv), f = xsFoot(Hf), sl2 = slotAt(S.pts, s + (f.x1 - f.x0) / 2, 0, f.z1, 0, S.w), b = boxOf(sl2, f);
    const g = under(b); if (g.bad) return null; const y2 = g.frontMax, form2 = xsPick(wealth, y2 - g.backMin); if (form2 !== form && !(form === 'flat' && form2 === 'cellar')) return null;
    const key = 'xa_scrap_mod_' + wealth + (frame || form !== 'flat' ? '~' + [frame, form === 'flat' ? null : form].filter(Boolean).join('+') : '');
    return {b, w: f.x1 - f.x0, rec: Object.assign({}, L, {key, v: frame || form !== 'flat' ? vv : (v % 24), kit: 'xanadu-scrap', x: r3(sl2.x), z: r3(sl2.z), y: r3(y2), ry: r3(sl2.ry),
      w: r3(f.x1 - f.x0), d: r3(f.z1 - f.z0), h: 12, form, base: r3(y2 + Hf.frame.yU), kind: 'house', terrace: S.id, _s: s})};
  };
  const why = {}; rep.why = why;
  /* the rows are filled in order, each slot taking the first of the next LOOK queued houses that fits there (a deep house, too
     deep for the steep band, waits for a gentler row instead of holding up the queue), none below its quarter's first row;
     a second pass sets what is left into the gaps */
  const LOOK = 40;   /* wide enough that the houses no slot on the steep band can take (the rich, a deep Qiblai house) do not hide the
                       quarter's rows behind them (at 12 they did, and the salvage and farmers' quarters climbed 250 m) */
  let left = queue.slice();
  for (let pass = 0; pass < 2 && left.length; pass++) {
    for (const S of rowsByK.map(R => ({pts: R.pts, w: ROW_W, id: R.id, k: R.k}))) {
      if (!left.length) break;
      const len = lenOf(S.pts); let s = 3;
      while (s < len - 6 && left.length) {
        let hit = null, hj = -1;
        for (let j = 0, seen = 0; j < left.length && seen < LOOK; j++) { const L = left[j];
          if (S.k < QUARTER_ROWS[L.quarter]) continue; seen++;
          const T = tryHouse(L, S, s); if (!T) continue;
          if (clear(obb(T.b))) { hit = T; hj = j; break; } why.clash = (why.clash || 0) + 1; }
        if (!hit) { s += 2; continue; }
        const L = left.splice(hj, 1)[0]; hit.rec.tord = 0; commit(L, hit.rec, hit.b);
        rep.forms[hit.rec.form] = (rep.forms[hit.rec.form] || 0) + 1; rep.kits[hit.rec.kit] = (rep.kits[hit.rec.kit] || 0) + 1;
        /* a scrap row house wall to wall; a Qiblai house beside its neighbour (its own 0.36 m end pads keep the gap); the rest 1.6 m apart */
        s += hit.w + (hit.rec.key.includes('~row') || hit.rec.kit === 'qiblai' ? .05 : 1.6);
      }
    }
  }
  rep.pass2_left = left.length;
  /* each terrace's houses renumbered by where they stand along the street, a run split where a gap opens (the plinths join a
     terrace's consecutive tord into one run) */
  { const byT = {}; for (const r of placed) if (r._s != null) (byT[r.terrace] = byT[r.terrace] || []).push(r);
    for (const id in byT) { const A = byT[id].sort((a, b) => a._s - b._s); let run = 0, t = 0;
      for (let i = 0; i < A.length; i++) { const r = A[i];
        if (i && r._s - (A[i - 1]._s + A[i - 1].w) > 1.0) { run++; t = 0; }
        r.terrace = run ? id + '.' + run : id; r.tord = t++; delete r._s; } } }
  for (const L of left) rep.unplaced.push(L.id + ' ' + L.key);
  /* no terrace street is cut above the town's highest built row: past it the slope stays as it is (the stair lanes go on up it) */
  { const used = new Set(placed.map(r => r.terrace ? r.terrace.split('.')[0] : r.row)), topK = Math.max(0, ...rows.filter(R => used.has(R.id)).map(R => R.k));
    const gone = new Set(rows.filter(R => R.k > topK).map(R => R.id));
    for (let i = ways.length - 1; i >= 0; i--) if (gone.has(ways[i].row)) ways.splice(i, 1);
    for (let i = rows.length - 1; i >= 0; i--) if (gone.has(rows[i].id)) rows.splice(i, 1);
    rep.rows = rows.length; rep.top_row = topK; }
  /* the farms and their tracks stay as laid on the bench */
  for (const L of prog) if (L.quarter === 'farms') { placed.push(L); put(obb(L), 'lot', L); }
  for (const w of farmWays) ways.push(w);
  /* landmarks: Gate Square; the Warden's House is the square's east side (its civic tower, the strip's first lot) */
  const landmarks = [square];
  /* ---------------------------------------------------------------- the benches: each terrace street level at its downhill edge's
     ground (smoothed along it), its uphill wall's top the raw ground past the wall; [x, z, deck y, downhill normal x, z, wall top] */
  const benches = [];
  for (const R of rows) {
    const P = R.pts, B = [];
    for (let i = 0; i < P.length; i++) { const a = P[Math.max(0, i - 1)], b = P[Math.min(P.length - 1, i + 1)], L = Math.hypot(b[0] - a[0], b[2] - a[2]) || 1;
      let n = [(b[2] - a[2]) / L, -(b[0] - a[0]) / L]; const x = P[i][0], z = P[i][2];
      if (H(x + n[0] * 4, z + n[1] * 4) > H(x - n[0] * 4, z - n[1] * 4)) n = [-n[0], -n[1]];
      const hw = ROW_W / 2; B.push([x, z, H(x + n[0] * hw, z + n[1] * hw), n[0], n[1], 0]); }
    for (let p = 0; p < 4; p++) { const y = B.map(q => q[2]); for (let i = 1; i < B.length - 1; i++) B[i][2] = (y[i - 1] + 2 * y[i] + y[i + 1]) / 4; }
    for (const q of B) { const off = ROW_W / 2 + WALL_T; let top = -1e9; for (let t = -1; t <= 1; t += .5) top = Math.max(top, H(q[0] - q[3] * off - q[4] * t, q[1] - q[4] * off + q[3] * t));
      /* the deck no higher than the ground at its downhill edge (a bench is cut, never built up) */
      const dn = H(q[0] + q[3] * ROW_W / 2, q[1] + q[4] * ROW_W / 2); q[2] = Math.min(q[2], dn); q[5] = top + .2; }
    benches.push({row: R.id, w: ROW_W, wall_t: WALL_T, batter: WALL_BATTER, pts: B.map(q => q.map(r3))});
  }
  rep.benches = benches.length; rep.wall_max = r3(Math.max(...benches.flatMap(b => b.pts.map(q => q[5] - q[2]))));
  return {lots: placed, ways, landmarks, benches, report: rep};
};
module.exports.BASE_MAX = BASE_MAX; module.exports.baseMax = baseMax; module.exports.PODIUM_ROW = PODIUM_ROW; module.exports.BENCH_KEEP = BENCH_KEEP; module.exports.ROW_W = ROW_W;
