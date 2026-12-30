/* [G data] THEODIGA ON THE SHELF AND ITS SLOPE (settlements/theodiga/PLAN-PROVINCE.md 2c, 2d and 9a: the owner, 2026-12-14,
   option (b) "shrink the shelf": the rim strip at +28 over the crest, the town terraced up the natural slope east of it in
   Atitlan-style undercrofts, the 0.8 cap a backstop). lay_town.js calls it with the page's town (src/40-th-town.js, laid as
   before on the old bench: its quarters, its census and its buildings are the programme) and the ground; it re-sites every
   building but the farms one for one (the same id, quarter, class and people), so the census is the page's:
     - the strip (lf_theodiga_shelf): Bazaar Street along it, Gate Square at its south end by the dam's east abutment, the
       civic buildings of the square, the bazaar and the gate on the street's uphill side;
     - the terraces: contour streets every ROW_DY of height up the slope, each row's houses on its uphill side on a level
       terrace cut back into the slope with the street, their fronts and street doors on the street and so out over the valley
       (the owner, 2026-12-19: "re-arrange the streets so the facades point outward rather than toward the hills"; they had
       stood on the downhill side, fronts to the hill, their undercrofts' plain backs all the town showed from below), the
       bench's retaining wall behind them; the owner's 70/20/10 mix of scrap, Qiblai and Atitlan houses; stairs up the fall
       line between the rows;
     - the fixed buildings (civic, the Qiblai rows and shops, the bazaar's sheds) where their podium is lowest, on the strip or
       a row, a podium at most PODIUM (the strip) or PODIUM_ROW (a row) of their own drop (Qiblai's battered bases; the scrap houses take no tall plinth);
     - the farms and their fields stay on the old bench above, as the plan's fields.
   Every placement is order-free given the programme (the rows and slots are walked in a fixed order, no draws). Records in the
   world dam frame (x east across the span, z downstream, y over the dam's foot), as lay_town writes. */
'use strict';
const SIN = Math.sin, COS = Math.cos;
const ROW_DY = 24;           /* the height between contour streets (m): 30.8 m apart on the 0.78 slope; the street, its 5 m verge (APRON) and its wall leave 19 m clear */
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
/* APRON: a level verge cut between a terrace street's uphill edge and its wall's foot (the owner, 2026-12-17: the terrace streets
   read as grass). The open world's ground is drawn on 4 m cells: a 4.4 m deck under a 4.5 m wall was spanned by one rising cell
   from the street's downhill edge to the wall's top, which buried the street's uphill half. With the apron the rising cell falls on
   the verge and the street lies on level ground the region draws */
const APRON = 5.0;
/* the houses' terrace (the owner, 2026-12-19, fronts outward): a row's buildings stand on its uphill side on the bench, level with
   the street, the wall behind them. The bench's verge is then set per point (bench pts [6]) to what stands there: APRON where
   nothing does, else the building's back past the street's edge and BACK_GAP to the wall's foot. A building whose wall would
   stand over WALL_MAX, or that comes within ROW_CLEAR of another row's street, is not set there; ROW_DEEP the deepest fixed
   building a row takes (deeper ones go on the strip or turn); a fixed building (a hall, a store 16 to 18 m deep) may stand
   before a wall up to WALL_MAX_FIXED */
/* the walls stepped (the owner, 2026-12-20, "break up the walls": 14 to 19 m faces read as bare grey bands from below): a wall
   that would rise over STEP_MIN is two courses, the lower to the ledge's level, a LEDGE-wide level ledge behind its coping (wide
   enough that the region's 4 m cells lie on it: the open world draws it as ground, grassed) and the upper course from the ledge to
   the ground (a narrower LEDGE_MIN where that does not fit, and where even that does not, a SETBACK: a 1.5 m planter shelf in the
   wall itself); the upper course's back keeps STEP_CLEAR from another row's street
   (it may stand under the next street's downhill edge, as a wall under a road), else the point keeps one course */
const FLIGHT_RISE = 0.18, FLIGHT_TREAD = 0.28, FLIGHT_LAND = 1.8, FLIGHT_IN = 0.6;   /* xa_theodiga_town.gd's flights */
const STEP_MIN = 9.0, LEDGE = 4.5, LEDGE_MIN = 3.0, SETBACK = 1.5, STEP_CLEAR = 1.0;
const BACK_GAP = 1.6, WALL_MAX = 16.0, WALL_MAX_FIXED = 19.0, ROW_CLEAR = 4.0, ROW_DEEP = 21.5, GULLY = 0.5;
const FLIGHT_AHEAD = 14.0;   /* the window reaches this far past the flights' run: the top is raised to the window's highest after the run is reckoned, and each course's flight rounds up, so the top landing stood past the window's end where the wall climbs again */
const COURSE_MAX = 12.0;   /* the tallest one course of a bench's wall may stand (the Godot town test's cap) */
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
  const rep = {rows: 0, unplaced: [], forms: {}, kits: {}, podium_max: 0}, why = {}; rep.why = why;
  /* ---------------------------------------------------------------- geometry */
  const rot = (ry, lx, lz) => [lx * COS(ry) + lz * SIN(ry), -lx * SIN(ry) + lz * COS(ry)];
  const obb = b => ({c: [b.x, b.z], u: [COS(b.ry), -SIN(b.ry)], v: [SIN(b.ry), COS(b.ry)], hw: b.w / 2, hd: b.d / 2});
  const pen = (A, B) => { let m = 1e9; for (const ax of [A.u, A.v, B.u, B.v]) { const pr = F => Math.abs(F.u[0] * ax[0] + F.u[1] * ax[1]) * F.hw + Math.abs(F.v[0] * ax[0] + F.v[1] * ax[1]) * F.hd;
    const d = Math.abs((A.c[0] - B.c[0]) * ax[0] + (A.c[1] - B.c[1]) * ax[1]); m = Math.min(m, pr(A) + pr(B) - d); } return m; };
  const corners = o => [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([a, b]) => [o.c[0] + a * o.hw * o.u[0] + b * o.hd * o.v[0], o.c[1] + a * o.hw * o.u[1] + b * o.hd * o.v[1]]);
  const segD = (p, a, b) => { const dx = b[0] - a[0], dz = b[1] - a[1], l = dx * dx + dz * dz || 1, t = Math.max(0, Math.min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / l)); return Math.hypot(p[0] - a[0] - t * dx, p[1] - a[1] - t * dz); };
  /* a segment's distance to a box's outline (0 when it crosses an edge): a street grazing a long front between its corners counts
     (tools/check_streets.py, on-road: a building reaching into a carriageway) */
  const segX = (a, b, c, d) => { const o = (p, q, r) => (q[0] - p[0]) * (r[1] - p[1]) - (q[1] - p[1]) * (r[0] - p[0]); return o(a, b, c) * o(a, b, d) < 0 && o(c, d, a) * o(c, d, b) < 0; };
  const segRectD = (Q, a, b) => { let m = Math.min(...Q.map(p => segD(p, a, b)));
    for (let i = 0; i < 4; i++) { const c = Q[i], d = Q[(i + 1) % 4]; if (segX(a, b, c, d)) return 0; m = Math.min(m, segD(a, c, d), segD(b, c, d)); } return m; };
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
    const seg = {a, b, hw: w.w / 2, row: w.row || null};
    /* a terrace street's uphill side is its bench's wall: a building keeps BENCH_KEEP past its edge there (its downhill side, the
       doors' side, as any way) */
    if (w.row) { const L2 = L || 1, n = [(b[1] - a[1]) / L2, -(b[0] - a[0]) / L2], s = H(m[0] + n[0] * 4, m[1] + n[1] * 4) > H(m[0] - n[0] * 4, m[1] - n[1] * 4) ? -1 : 1; seg.down = [n[0] * s, n[1] * s]; }
    for (const k of cellsOf(m[0], m[1], L / 2 + w.w)) { if (!grid.has(k)) grid.set(k, []); grid.get(k).push({kind: 'way', seg}); } } };
  /* a box is clear when it overlaps no building by more than 0.3 m and no way's half width (less 0.6 m, as the test reads) */
  function clear(o, slack) { const Q = corners(o), r = Math.hypot(o.hw, o.hd), seen = new Set(); let O = null;   /* O: its outline every metre */
    for (const k of cellsOf(o.c[0], o.c[1], r)) for (const e of grid.get(k) || []) { if (seen.has(e)) continue; seen.add(e);
      if (e.kind === 'way') { const s = e.seg; if (segRectD(Q, s.a, s.b) < s.hw - .6 + (slack || 0) || inPoly(s.a, Q) || inPoly(s.b, Q)) return false;
        /* (a terrace street's uphill side is its houses' terrace now: rowFit keeps them clear of the other rows) */
        void O;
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
  /* each row's deck (its bench, before anything stands on it): level across at its downhill edge's ground, smoothed along and
     never above that ground (a bench is cut, never built up); R.B [x, z, deck, downhill normal x, z], R.S the arc length at each */
  for (const R of rows) {
    const P = R.pts, B = [], S = [0];
    for (let i = 0; i < P.length; i++) { const a = P[Math.max(0, i - 1)], b = P[Math.min(P.length - 1, i + 1)], L = Math.hypot(b[0] - a[0], b[2] - a[2]) || 1;
      let n = [(b[2] - a[2]) / L, -(b[0] - a[0]) / L]; const x = P[i][0], z = P[i][2];
      if (H(x + n[0] * 4, z + n[1] * 4) > H(x - n[0] * 4, z - n[1] * 4)) n = [-n[0], -n[1]];
      const hw = ROW_W / 2; B.push([x, z, H(x + n[0] * hw, z + n[1] * hw), n[0], n[1]]);
      if (i) S.push(S[i - 1] + Math.hypot(P[i][0] - P[i - 1][0], P[i][2] - P[i - 1][2])); }
    for (let p = 0; p < 4; p++) { const y = B.map(q => q[2]); for (let i = 1; i < B.length - 1; i++) B[i][2] = (y[i - 1] + 2 * y[i] + y[i + 1]) / 4; }
    for (const q of B) q[2] = Math.min(q[2], H(q[0] + q[3] * ROW_W / 2, q[1] + q[4] * ROW_W / 2));
    R.B = B; R.S = S; }
  /* the lowest deck over a stretch [s0, s1] of a row (a building on its terrace stands at it: Godot seats it on its footprint's
     lowest ground, which the cut makes the deck) */
  const deckSpan = (R, s0, s1) => { let m = 1e9; for (let s = s0; s <= s1 + .01; s += 1) { let i = 1; while (i < R.S.length - 1 && R.S[i] < s) i++;
      const t = Math.max(0, Math.min(1, (s - R.S[i - 1]) / ((R.S[i] - R.S[i - 1]) || 1))); m = Math.min(m, R.B[i - 1][2] + (R.B[i][2] - R.B[i - 1][2]) * t); } return m; };
  /* a building on a row's terrace: its wall behind it no taller than WALL_MAX, and ROW_CLEAR from every other row's street */
  const rowFit = (R, b, y, lim) => { const o = obb(b), Q = corners(o), back = [-o.v[0], -o.v[1]];
    for (const q of Q) {
      const wq = [q[0] + back[0] * (BACK_GAP + WALL_T), q[1] + back[1] * (BACK_GAP + WALL_T)], hq = H(wq[0], wq[1]);
      if (isFinite(hq) && hq - y > (lim || WALL_MAX) - .5) { why.wall = (why.wall || 0) + 1; return false; }
      for (const k of cellsOf(q[0], q[1], ROW_W + ROW_CLEAR + 2)) for (const e of grid.get(k) || []) {
        if (e.kind === 'way' && e.seg.row && e.seg.row !== R.id && segD(q, e.seg.a, e.seg.b) < e.seg.hw + ROW_CLEAR) { why.row = (why.row || 0) + 1; return false; } } }
    return true; };
  /* the stair lanes up the fall line: from Bazaar Street (or a row) to the row above, every STAIR_EVERY m along w */
  for (let w = W0 + 30; w <= W1 - 20; w += STAIR_EVERY) {
    /* its foot on Bazaar Street's middle, so it climbs from the avenue between the bazaar's lots (clear() keeps them off it), not from
       behind them (tools/check_streets.py, dead-end) */
    const pts = []; let u = edgeAt(ave.map(p => [p[0], p[2]]), w); if (!isFinite(u)) u = edgeAt(east, w); if (!isFinite(u)) u = 300;
    for (let k = 0; k < 2000 && pts.length < 400; k++) { const h = H(u, w); if (!isFinite(h) || h > yTop + ROW_DY) break; pts.push([r3(u), r3(h), w]); u += 2; }
    if (pts.length > 10) addWay({cls: 'stair', w: STAIR_W, name: 'the stair at w ' + w, pts}); }
  /* the crest lane: the stairs' heads on the shelf's top joined along it, so no stair ends in the grass (tools/check_streets.py,
     dead-end; the bench village's road comes in at the first stair's head) */
  { const heads = ways.filter(w => w.cls === 'stair').map(w => w.pts[w.pts.length - 1]).sort((a, b) => a[2] - b[2]), cp = [];
    for (let i = 1; i < heads.length; i++) { const a = heads[i - 1], b = heads[i], m = Math.max(1, Math.ceil(Math.hypot(b[0] - a[0], b[2] - a[2]) / 4));
      for (let k = i === 1 ? 0 : 1; k <= m; k++) { const x = a[0] + (b[0] - a[0]) * k / m, z = a[2] + (b[2] - a[2]) * k / m; cp.push([r3(x), r3(H(x, z)), r3(z)]); } }
    if (cp.length > 1) addWay({cls: 'side', w: 3.0, name: 'the crest lane', pts: cp}); }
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
  const streets = [{pts: ave, w: AVE_W, strip: true, k: 0}].concat(rows.map(R => ({pts: R.pts, w: ROW_W, k: R.k, id: R.id, R})));
  fixed.sort((a, b) => (b.w * b.d) - (a.w * a.d) || (a.id < b.id ? -1 : 1));
  for (const L of fixed) {
    const lim = L.civic ? PODIUM.civic : PODIUM.fixed, pref = STRIP_QUARTERS[L.quarter] ? 0 : (QUARTER_ROWS[L.quarter] || 2) + 1;
    let best = null;
    for (const S of streets) { const len = lenOf(S.pts);
      for (const turn of [0, 1]) { const w = turn ? L.d : L.w, d = turn ? L.w : L.d, f = {x0: -w / 2, x1: w / 2, z0: -d / 2, z1: d / 2};
        const lm = S.strip ? lim : L.civic ? PODIUM_ROW.civic : PODIUM_ROW.fixed;
        for (let s = w / 2 + 2; s < len - w / 2 - 2; s += 3) {
          if (!S.strip && d > ROW_DEEP) break;
          const sl = slotAt(S.pts, s, w, d / 2, d / 2, S.w, true); if (!sl) continue; const b = boxOf(sl, f), g = under(b);
          if (g.bad) continue; let y, pod;
          /* on the strip a podium under it; on a row the terrace, level with the street (rowFit: its wall and the rows above) */
          if (S.strip) { y = Math.max(g.front, g.hi - CUT); pod = y - g.lo; if (pod > lm || pod > 2.5) continue; }
          else { y = deckSpan(S.R, s - w / 2, s + w / 2); pod = 0; if (g.lo < y - GULLY) continue; }
          const score = pod + ROW_PREF * S.k + Math.abs(S.k - pref) + (S.strip && STRIP_QUARTERS[L.quarter] ? -6 : 0) + s * 1e-4;
          if (best && score >= best.score) continue; if (!clear(obb(b))) continue; if (!S.strip && !rowFit(S.R, b, y, WALL_MAX_FIXED)) continue;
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
  /* a house on a row's terrace (the owner, 2026-12-19: fronts outward): on the street's uphill side, its front (+z) and street
     door on the street and the valley below it, level with the street (a flat form: the terrace is cut level, no undercroft) */
  const tryHouse = (L, S, s) => {
    const wealth = wealthOf(L), v = (parseInt(L.id.split('.').pop(), 10) || 0);
    const atl = nthOf[L.id] % 10 === 5, qb = nthOf[L.id] % 10 === 2 || nthOf[L.id] % 10 === 7;
    let f, key, vv, kit, h;
    if (atl) { const lot = atHouse(wealth, 'flat', v % 2).lot; f = {x0: -lot.w / 2, x1: lot.w / 2, z0: -lot.d / 2, z1: lot.d / 2};
      key = 'xa_atl_' + wealth + '~free'; vv = v % 2; kit = 'xanadu-atitlan'; h = 14; }
    else if (qb) { vv = v % 24; f = qbFoot(qbHouse(wealth, 'flat', vv)); key = 'qb_mod_' + wealth; kit = 'qiblai'; h = 14; }
    else { const row = wealth !== 'rich', frame = row ? 'row' : undefined; vv = row ? v % 4 : v % 24;
      f = xsFoot(xsHouse(wealth, frame, 'flat', vv)); key = 'xa_scrap_mod_' + wealth + (row ? '~row' : ''); kit = 'xanadu-scrap'; h = 12; }
    const wA = f.x1 - f.x0, sl = slotAt(S.pts, s + wA / 2, 0, f.z1, 0, S.w, true); if (!sl) return null;
    const b = boxOf(sl, f), g = under(b); if (g.bad) { why.bad = (why.bad || 0) + 1; return null; }
    const y = deckSpan(S.R, s, s + wA); if (g.lo < y - GULLY) { why.gully = (why.gully || 0) + 1; return null; }
    if (!rowFit(S.R, b, y)) return null;
    return {b, w: wA, rec: Object.assign({}, L, {key, v: vv, kit, x: r3(sl.x), z: r3(sl.z), y: r3(y), ry: r3(sl.ry),
      w: r3(wA), d: r3(f.z1 - f.z0), h, form: 'flat', base: r3(y), kind: 'house', terrace: S.id, _s: s})};
  };
  /* the rows are filled in order, each slot taking the first of the next LOOK queued houses that fits there (a deep house, too
     deep for the steep band, waits for a gentler row instead of holding up the queue), none below its quarter's first row;
     a second pass sets what is left into the gaps */
  const LOOK = 40;   /* wide enough that the houses no slot on the steep band can take (the rich, a deep Qiblai house) do not hide the
                       quarter's rows behind them (at 12 they did, and the salvage and farmers' quarters climbed 250 m) */
  let left = queue.slice();
  for (let pass = 0; pass < 2 && left.length; pass++) {
    for (const S of rowsByK.map(R => ({pts: R.pts, w: ROW_W, id: R.id, k: R.k, R}))) {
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
  /* no terrace street is cut where nothing stands on it: past the town's highest built row, and a row between built rows left empty
     (the deep halls stand on the gentler shoulder above the houses), the slope stays as it is and the stair lanes go on up it */
  { const used = new Set(placed.map(r => r.terrace ? r.terrace.split('.')[0] : r.row)), topK = Math.max(0, ...rows.filter(R => used.has(R.id)).map(R => R.k));
    const gone = new Set(rows.filter(R => !used.has(R.id)).map(R => R.id));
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
    const B = R.B.map(q => q.slice()), A = B.map(() => APRON), hw = ROW_W / 2;
    /* the verge at each point: past the back of what stands on the terrace there (its outline every metre), BACK_GAP to the wall */
    for (const r of placed) { if (!r.box || (r.terrace ? r.terrace.split('.')[0] : r.row) !== R.id) continue;
      const Q = corners(obb(r.box));
      for (let e = 0; e < 4; e++) { const p = Q[e], c = Q[(e + 1) % 4], m = Math.max(1, Math.ceil(Math.hypot(c[0] - p[0], c[1] - p[1])));
        for (let t = 0; t <= m; t++) { const x = p[0] + (c[0] - p[0]) * t / m, z = p[1] + (c[1] - p[1]) * t / m; let j = 0, dj = 1e9;
          for (let i = 0; i < B.length; i++) { const dd = (B[i][0] - x) ** 2 + (B[i][1] - z) ** 2; if (dd < dj) { dj = dd; j = i; } }
          const need = -((x - B[j][0]) * B[j][3] + (z - B[j][1]) * B[j][4]) - hw + BACK_GAP;
          for (const i of [j - 1, j, j + 1]) if (i >= 0 && i < B.length) A[i] = Math.max(A[i], need); } } }
    const topAt = i => { const q = B[i], off = hw + A[i] + WALL_T; let top = -1e9;
      for (let t = -1; t <= 1; t += .5) top = Math.max(top, H(q[0] - q[3] * off - q[4] * t, q[1] - q[4] * off + q[3] * t)); return top + .2; };
    /* where a stair lane crosses the bench Godot runs its flights along the wall's face (xa_theodiga_town.gd build_walls: the bake's
       `flights`, below). The lower flight's foot is in the lane at the wall's foot (FLIGHT_IN back into
       it) and the flights climb from there in one direction, `dir` (+1 along the bench's points, -1 back, whichever the bench has
       room for), 0.28 m a 0.18 m rise, a FLIGHT_LAND landing at each head (the owner, 2026-12-21: the stairs were unwalkable, their
       foot half a flight away behind a house). Over that run, 2 m past its head and 4.5 m back past its foot (the point before the crossing, whose course
       the window's holds) the verge is held to its deepest, so the wall
       is straight behind the houses there and the flights climb in the BACK_GAP behind them. The run is the wall's whole height
       in one flight and two landings (never less than its courses' runs) */
    const flightWin = [], flights = [];
    /* the crossing is the bench point whose wall foot (hw + its verge out from the street's line) is in the lane, not the point
       nearest the lane on the street's line: a lane running slant to the wall meets its foot metres along from where it crosses the
       street, and the flights' foot there stood behind the houses (2026-12-22). Chosen again once the window's verge is held */
    const footBest = w => { let best = -1, bd = 2.5;
      for (let i = 0; i < B.length; i++) { const f = hw + A[i], x = B[i][0] - B[i][3] * f, z = B[i][1] - B[i][4] * f;
        for (const p of w.pts) { const d = Math.hypot(x - p[0], z - p[2]); if (d < bd) { bd = d; best = i; } } }
      return best; };
    for (const w of ways) { if (w.cls !== 'stair') continue; let best = footBest(w);
      if (best <= 0 || best >= B.length - 1) continue;
      const total = R.S[B.length - 1];
      const held = new Set();   /* every point either pass held the verge of: their courses are the crossing's too */
      for (let pass = 0; pass < 2; pass++) { if (pass) { const b2 = footBest(w); if (b2 > 0 && b2 < B.length - 1) best = b2; }
        const S0 = R.S[best], run = Math.ceil((topAt(best) - B[best][2] + .5) / FLIGHT_RISE) * FLIGHT_TREAD + 2 * FLIGHT_LAND;
        const dir = S0 + run + 3 < total ? 1 : -1, ahead = run + 2 + FLIGHT_AHEAD, lo = Math.min(S0 - (FLIGHT_IN + 4.5) * dir, S0 + ahead * dir), hi = Math.max(S0 - (FLIGHT_IN + 4.5) * dir, S0 + ahead * dir);
        const idx = B.map((q, i) => i).filter(i => R.S[i] >= lo && R.S[i] <= hi), m = Math.max(...idx.map(i => A[i])); for (const i of idx) { A[i] = m; held.add(i); }
        if (pass) { flightWin.push([best, [...held].sort((p, q) => p - q)]); flights.push({i: best, dir, way: w.name}); } } }
    /* the courses: [5] the wall's top (the upper course's, stepped), [7] the ledge's level (the lower course's top; the top where
       there is one course), [8] the upper course's foot from the street's line (0: one course) */
    const groundBack = (q, off) => { let top = -1e9; for (let t = -1; t <= 1; t += .5) top = Math.max(top, H(q[0] - q[3] * off - q[4] * t, q[1] - q[4] * off + q[3] * t)); return top + .2; };
    const clearOf = (q, off) => { const x = q[0] - q[3] * off, z = q[1] - q[4] * off;
      for (const k of cellsOf(x, z, ROW_W + STEP_CLEAR + 2)) for (const e of grid.get(k) || []) if (e.kind === 'way' && e.seg.row && e.seg.row !== R.id && segD([x, z], e.seg.a, e.seg.b) < e.seg.hw + STEP_CLEAR) return false;
      return true; };
    const C = B.map((q, i) => { const deck = q[2], f = hw + A[i], top0 = topAt(i);
      if (top0 - deck <= STEP_MIN) return [top0, top0, 0];
      for (const LW of [LEDGE, LEDGE_MIN, SETBACK]) {
        let h1 = (top0 - deck) / 2, top2 = top0, f2 = 0;
        for (let it = 0; it < 5; it++) { f2 = f + h1 * WALL_BATTER + WALL_T + LW; top2 = groundBack(q, f2 + WALL_T); h1 = (top2 - deck) / 2; }
        const y1 = deck + h1; f2 = f + h1 * WALL_BATTER + WALL_T + LW;
        if (clearOf(q, f2 + (top2 - y1) * WALL_BATTER + WALL_T + .3)) return [top2, y1, f2]; }
      return [top0, top0, 0]; });
    /* over a flight's window the courses are held to the crossing's (the flights climb them in a switchback) */
    for (const [i0, idx] of flightWin) { let j0 = i0;   /* (the crossing's, or the nearest stepped point's in the window) */
      if (!(C[i0][2] > 0)) for (const i of idx.slice().sort((p, q) => Math.abs(p - i0) - Math.abs(q - i0))) if (C[i][2] > 0) { j0 = i; break; }
      /* the top the window's highest: held to the crossing's, the top stood 1-2 m under the raw ground behind the wall at the
         flights' head, metres along the bench, a step past the coping no walker got up (2026-12-22) */
      /* and up to the next terrace's street where it stands just behind the top (2026-12-23): the rows are about 24 m apart and the
         top stood 2-4 m under the next street a metre or three behind the coping, a slope no walker climbed off the top landing; the
         top is raised to that street's deck, as far as COURSE_MAX lets the courses go (the ledge raised to share it) */
      const c0 = C[j0].slice(); let tup = -1e9;
      for (const i of idx) { const q = B[i], off = (C[i][2] > 0 ? C[i][2] : hw + A[i]) + WALL_T + 4; const x = q[0] - q[3] * off, z = q[1] - q[4] * off;
        for (const R2 of rows) { if (R2 === R) continue; for (const q2 of R2.B) if (q2[2] > q[2] + 1 && Math.hypot(q2[0] - x, q2[1] - z) < hw + 6) tup = Math.max(tup, q2[2]); } }
      const deck0 = Math.min(...idx.map(i => B[i][2])), cap = c0[2] > 0 ? deck0 + 2 * (COURSE_MAX - .1) : deck0 + COURSE_MAX - .1;
      const tmax = Math.min(Math.max(tup, ...idx.map(i => C[i][0])), Math.max(cap, ...idx.map(i => C[i][0])));
      const dy = c0[2] > 0 ? Math.max(0, tmax - c0[1] - (COURSE_MAX - .1)) : 0;   /* (the ledge raised so the upper course stays under COURSE_MAX) */
      for (const i of idx) C[i] = [tmax, c0[2] > 0 ? c0[1] + dy : tmax, c0[2] > 0 ? c0[2] + dy * WALL_BATTER + A[i] - A[j0] : 0]; }   /* (the upper foot as far behind the lower's as at j0: the lower set back where the bench curves) */
    /* THE TOPS CARRIED ON BETWEEN THE FLIGHTS (2026-12-23): between the windows the top fell back to the raw hill behind the coping,
       4 to 5 m under the next street, and that drop stood open over the wall as a bank of bare rock. Where the next street runs
       just behind, the wall is carried up to it: one top for the bench's windows where they are within TOP_EVEN of each other,
       and each point between takes its nearest window's, its own ledge kept where the upper course then stands under COURSE_MAX */
    const TOP_EVEN = .6, inWin = new Map(); let carried = 0;
    for (const [i0, idx] of flightWin) for (const i of idx) inWin.set(i, i0);
    const raise = (c, top) => { if (!(c[2] > 0)) return [top, top, 0]; const dy = Math.max(0, top - c[1] - (COURSE_MAX - .03)); return [top, c[1] + dy, c[2] + dy * WALL_BATTER]; };
    const fits = (c, deck) => c[2] > 0 ? c[0] - c[1] <= COURSE_MAX && c[1] - deck <= COURSE_MAX : c[0] - deck <= COURSE_MAX;
    const winPts = [...inWin.keys()].sort((p, q) => C[q][0] - C[p][0]);
    /* (evened to the lowest of a group: a top lowered a few cm keeps under every cap) */
    for (let a = 0; a < winPts.length;) { const T0 = C[winPts[a]][0]; let e = a; while (e < winPts.length && T0 - C[winPts[e]][0] <= TOP_EVEN) e++;
      const T = C[winPts[e - 1]][0]; for (; a < e; a++) { const c = C[winPts[a]]; C[winPts[a]] = c[2] > 0 ? [T, c[1], c[2]] : [T, T, 0]; } }
    for (let i = 0; i < B.length && inWin.size; i++) { if (inWin.has(i)) continue; const q = B[i];
      let jw = -1; for (const j of inWin.keys()) if (jw < 0 || Math.abs(j - i) < Math.abs(jw - i)) jw = j;
      const w = C[jw], top = w[0]; if (top <= C[i][0]) continue;
      const own = raise(C[i], top), like = [top, w[1], w[2] > 0 ? w[2] + A[i] - A[jw] : 0];
      for (const c of [own, like]) { const back = c[2] > 0 ? c[2] + (c[0] - c[1]) * WALL_BATTER + WALL_T : hw + A[i] + (c[0] - q[2]) * WALL_BATTER + WALL_T;
        if (!fits(c, q[2])) continue;
        /* the next street within reach behind the coping (else the wall would stand over open hill) and not in the wall */
        const x = q[0] - q[3] * back, z = q[1] - q[4] * back; let near = 1e9;
        for (const R2 of rows) { if (R2 === R) continue; for (let k = 1; k < R2.B.length; k++) if (Math.abs(R2.B[k][2] - top) < 1.5) near = Math.min(near, segD([x, z], R2.B[k - 1], R2.B[k])); }
        if (near < hw + .3 || near > hw + 8) continue;
        C[i] = c; carried++; break; } }
    rep.carried = (rep.carried || 0) + carried;
    for (let i = 0; i < B.length; i++) B[i].push(C[i][0], A[i], C[i][1], C[i][2]);
    benches.push({row: R.id, w: ROW_W, apron: APRON, wall_t: WALL_T, batter: WALL_BATTER, flights, pts: B.map(q => q.map(r3))});
  }
  rep.benches = benches.length; rep.wall_max = r3(Math.max(...benches.flatMap(b => b.pts.map(q => q[5] - q[2])))); rep.course_max = r3(Math.max(...benches.flatMap(b => b.pts.map(q => Math.max(q[7] - q[2], q[8] ? q[5] - q[7] : 0))))); rep.stepped = benches.reduce((n, b) => n + b.pts.filter(q => q[8] > 0).length, 0) + ' of ' + benches.reduce((n, b) => n + b.pts.length, 0);
  return {lots: placed, ways, landmarks, benches, report: rep};
};
module.exports.BASE_MAX = BASE_MAX; module.exports.baseMax = baseMax; module.exports.PODIUM_ROW = PODIUM_ROW; module.exports.BENCH_KEEP = BENCH_KEEP; module.exports.APRON = APRON; module.exports.BACK_GAP = BACK_GAP; module.exports.WALL_MAX = WALL_MAX; module.exports.WALL_MAX_FIXED = WALL_MAX_FIXED; module.exports.STEP_MIN = STEP_MIN; module.exports.LEDGE = LEDGE; module.exports.ROW_W = ROW_W;
