/* [G data] THEODIGA'S LEAT (settlements/theodiga/PLAN-PROVINCE.md 2b): the town's gravity water, taken off the Āis Drāi above the
   crest's height where the river leaves the bake's grid (its north edge, z -1000) and run along the contour of the hillside over
   the lake to the shelf's north end, where it fills the head cistern. Plain records in the world dam frame (x east from the axis,
   z downstream, y up from the dam's foot), drawn by Guari's stone canal and basin (godot/guari/gu_arch.gd canal, basin) from
   godot/xanadu/xa_theodiga_town.gd build_water.

   The line: at every 4 m of z the first ground west to east that stands over the water by the channel's half-width at the
   hillside's slope (so the channel's uphill coping is clear of the ground and its water shows), smoothed, then cut into
   segments of about SEG m, each with its water level on a steady fall from LEVEL0 to LEVEL1. The fall is the length's: about
   0.4%, a leat's. Nothing here reads a canvas or draws a random number: the line is the ground's.

   leat({H, lots, ways}) -> {leat: [{kind:'canal', id, x, z, yaw, len, w, level}], works: [{kind:'basin', id, x, z, yaw, hx, hz,
   level, role}], report} */
'use strict';
const LEVEL0 = 316.0;   /* the water at the take-off, m over the dam's foot (the river's bed there is about +322) */
const LEVEL1 = 311.5;   /* the water at the head cistern: over the shelf (+308) by enough to feed its fountains by gravity */
const CW = 1.1;         /* the channel's width (Guari's canal: its lining 0.6 m each side) */
const EDGE = CW / 2 + 0.6;
const SEG = 10;
const Z0 = -996, X_MIN = 240, X_MAX = 900;
const r3 = v => Math.round(v * 1000) / 1000;

module.exports = function leat({H, lots, ways}) {
  const rep = {};
  /* where the shelf's lots begin: the cistern stands north of the first */
  const zLots = Math.min(...lots.filter(L => L.x < 900).map(L => L.z - Math.max(L.w, L.d) / 2));
  const zEnd = zLots - 14;
  /* the raw line: the first x (west to east) where the ground's uphill edge reaches the water */
  const raw = [];
  for (let z = Z0; z <= zEnd; z += 4) {
    const t = (z - Z0) / (zEnd - Z0), lv = LEVEL0 + (LEVEL1 - LEVEL0) * t;
    let hit = null;
    for (let x = X_MIN; x < X_MAX; x += 0.5) { const h = H(x + EDGE, z); if (h === h && h >= lv - 0.15) { hit = x; break; } }
    if (hit != null) raw.push([hit, z, lv]);
  }
  /* smoothed (a running mean over 9 points), then moved west where the smoothing put the uphill edge into the ground */
  const sm = raw.map((p, i) => { let s = 0, n = 0; for (let k = -4; k <= 4; k++) { const q = raw[i + k]; if (q) { s += q[0]; n++; } } return [s / n, p[1], p[2]]; });
  /* the ground round a point out to the channel's edge, every way (the line runs every way across the slope) */
  const ring = (x, z, r) => { let m = H(x, z); for (let k = 0; k < 12; k++) { const a = k * Math.PI / 6; m = Math.max(m, H(x + r * Math.cos(a), z + r * Math.sin(a))); } return m; };
  for (const p of sm) { let g = 0; while (g++ < 120 && ring(p[0], p[1], EDGE + 0.6) > p[2] - 0.15) p[0] -= 0.5; }
  /* resampled by arc length into segments */
  const pts = sm.map(p => [p[0], p[1]]), cum = [0];
  for (let i = 1; i < pts.length; i++) cum.push(cum[i - 1] + Math.hypot(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1]));
  const total = cum[cum.length - 1], n = Math.max(1, Math.round(total / SEG)), step = total / n;
  const at = s => { let i = 1; while (i < cum.length - 1 && cum[i] < s) i++; const t = (s - cum[i - 1]) / ((cum[i] - cum[i - 1]) || 1);
    return [pts[i - 1][0] + (pts[i][0] - pts[i - 1][0]) * t, pts[i - 1][1] + (pts[i][1] - pts[i - 1][1]) * t]; };
  /* the knots, then every segment the ground still rises into (a chord across a bend) moved west at both its knots until clear */
  const K = []; for (let k = 0; k <= n; k++) K.push(at(k * step));
  const lvAt = k => LEVEL0 + (LEVEL1 - LEVEL0) * ((k + 0.5) * step) / total;
  const pokes = k => { const a = K[k], b = K[k + 1], dx = b[0] - a[0], dz = b[1] - a[1], l = Math.hypot(dx, dz) || 1, ux = dx / l, uz = dz / l;
    let m = -1e9; for (let t = 0; t <= l; t += 1) for (let q = -EDGE; q <= EDGE + 1e-6; q += EDGE / 2) m = Math.max(m, H(a[0] + ux * t - uz * q, a[1] + uz * t + ux * q));
    return m > lvAt(k) - 0.15; };
  for (let it = 0, moved = true; moved && it < 80; it++) { moved = false;
    for (let k = 0; k < n; k++) if (pokes(k)) { K[k][0] -= 0.5; K[k + 1][0] -= 0.5; moved = true; } }
  rep.poked = K.slice(0, n).filter((_, k) => pokes(k)).length;
  const out = [];
  for (let k = 0; k < n; k++) {
    const a = K[k], b = K[k + 1], dx = b[0] - a[0], dz = b[1] - a[1], len = Math.hypot(dx, dz);
    const lv = lvAt(k);
    /* local x along the channel: Godot's Basis(UP, yaw) takes x to (cos yaw, -sin yaw) */
    out.push({kind: 'canal', id: 'th.leat.' + k, x: r3((a[0] + b[0]) / 2), z: r3((a[1] + b[1]) / 2), yaw: r3(Math.atan2(-dz, dx)),
      len: r3(len + 0.6), w: CW, level: r3(lv)});
  }
  /* the head cistern at the line's end, on the shelf: its long side along the line */
  const e = K[n], e0 = K[n - 1], yaw = Math.atan2(-(e[1] - e0[1]), e[0] - e0[0]);
  const fwd = [Math.cos(yaw), -Math.sin(yaw)];
  /* where its ground lies flattest under its water, on the shelf west of the line's end or along it (none of it over the water) */
  const HX = 6, HZ = 4, lvC = LEVEL1 - 0.05, c = Math.cos(yaw), sn = Math.sin(yaw);
  const spread = (x, z) => { let lo = 1e9, hi = -1e9; for (let a = -HX; a <= HX; a += 1) for (let b = -HZ; b <= HZ; b += 1) { const h = H(x + a * c + b * sn, z - a * sn + b * c); lo = Math.min(lo, h); hi = Math.max(hi, h); } return [lo, hi]; };
  let best = null;
  for (let f = HX + 1; f <= HX + 13; f += 1) for (let side = 0; side <= 30; side += 1) {
    const x = e[0] + fwd[0] * f - side, z = e[1] + fwd[1] * f, [lo, hi] = spread(x, z);
    if (!(hi < lvC - 0.3)) continue; const sc = (hi - lo) + side * 0.02;
    if (!best || sc < best.sc) best = {sc, x, z, lo, hi}; }
  if (!best) throw new Error('leat: no ground for the head cistern');
  const works = [{kind: 'basin', id: 'th.cistern.head', role: 'head cistern', x: r3(best.x), z: r3(best.z), yaw: r3(yaw), hx: HX, hz: HZ, level: lvC}];
  rep.cistern_ground = [r3(best.lo), r3(best.hi)];
  rep.length = Math.round(total); rep.segments = out.length; rep.fall = r3(LEVEL0 - LEVEL1); rep.grade = r3((LEVEL0 - LEVEL1) / total * 100) + '%';
  rep.span = {from: out[0] && [out[0].x, out[0].z], to: [works[0].x, works[0].z]};
  return {leat: out, works, report: rep};
};
module.exports.LEVEL0 = LEVEL0; module.exports.LEVEL1 = LEVEL1; module.exports.CW = CW;
