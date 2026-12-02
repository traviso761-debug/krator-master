// node settlements/tiguantin-viejo/test-tv-town.js: Tiguantin Viejo V2 layout & country invariants (each check paired with a negative).
'use strict';
const T = require('../../tools/ktest.js')(__filename);
const L = require('./tv-load.js');
const X = L.make();
const C = L.country(X);
const hyp = Math.hypot;

const corners = r => {
  const ry = r.ry == null ? r.yaw : r.ry, w = r.w == null ? 2 * r.hx : r.w, d = r.d == null ? 2 * r.hz : r.d;
  const c = Math.cos(ry), s = Math.sin(ry), hw = w / 2, hd = d / 2;
  return [[-hw, -hd], [hw, -hd], [hw, hd], [-hw, hd]].map(([u, v]) => [r.x + u * c + v * s, r.z - u * s + v * c]);
};
const axes = P => [0, 1].map(i => { const a = P[i], b = P[i + 1], dx = b[0] - a[0], dz = b[1] - a[1], l = hyp(dx, dz) || 1; return [-dz / l, dx / l]; });
const sat = (A, B, slack) => {
  for (const ax of axes(A).concat(axes(B))) {
    const pa = A.map(p => p[0] * ax[0] + p[1] * ax[1]), pb = B.map(p => p[0] * ax[0] + p[1] * ax[1]);
    if (Math.max(...pa) < Math.min(...pb) + slack || Math.max(...pb) < Math.min(...pa) + slack) return false;
  }
  return true;
};
const crossings = rs => {
  const out = [], CS = rs.map(corners);
  for (let i = 0; i < rs.length; i++) for (let j = i + 1; j < rs.length; j++) {
    if (hyp(rs[i].x - rs[j].x, rs[i].z - rs[j].z) < 90 && sat(CS[i], CS[j], 0.25)) out.push([rs[i].id, rs[j].id]);
  }
  return out;
};
const inPoly = (p, P) => {
  let c = false;
  for (let i = 0, j = P.length - 1; i < P.length; j = i++) {
    const a = P[i], b = P[j];
    if ((a[1] > p[1]) !== (b[1] > p[1]) && p[0] < (b[0] - a[0]) * (p[1] - a[1]) / ((b[1] - a[1]) || 1e-9) + a[0]) c = !c;
  }
  return c;
};
const segD = (p, a, b) => {
  const dx = b[0] - a[0], dz = b[1] - a[1], l2 = dx * dx + dz * dz || 1e-9;
  const t = Math.max(0, Math.min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / l2));
  return hyp(p[0] - a[0] - t * dx, p[1] - a[1] - t * dz);
};
const pieces = X.lots.concat(X.fixed, X.extras);
const hypot2 = (p, q) => q ? hyp(p[0] - q.x, p[1] - q.z) : 1e9;

// 1. No two pieces cross
{
  const cr = crossings(pieces);
  T.ok('no two of Viejo\'s ' + pieces.length + ' pieces cross (' + X.dropped.length + ' dropped)', cr.length === 0, cr.slice(0, 4).map(p => p.join(' x ')).join(', '));
  const a = X.lots[0], dup = Object.assign({}, a, { id: a.id + '.dup', x: a.x + 1.5 });
  T.neg('a compound laid 1.5 m off another is caught', rs => crossings(rs).length === 0, pieces.concat([dup]), pieces);
}

// 2. Every compound inside zone and off ways
{
  const off = rs => rs.filter(r => !corners(r).every(p => inPoly(p, X.zone)) || X.ways.some(w => {
    for (let i = 1; i < w.pts.length; i++) if (segD([r.x, r.z], w.pts[i - 1], w.pts[i]) < w.w / 2 + Math.min(r.w, r.d) / 2 - 1.0) return true;
    return false;
  }));
  const bad = off(X.lots);
  T.ok('every compound inside the town zone and off the ways', bad.length === 0, bad.slice(0, 6).map(r => r.id).join(', '));
  const w = X.ways[0], p = w.pts[1];
  T.neg('a compound placed on an avenue is caught', rs => off(rs).length === 0, X.lots.concat([Object.assign({}, X.lots[0], { id: 'tv.bad', x: p[0], z: p[1] })]), X.lots);
}

// 3. Footprint ground relief <= 4.2 m
{
  const relief = r => {
    let lo = 1e9, hi = -1e9;
    const c = Math.cos(r.ry), s = Math.sin(r.ry);
    for (let i = -2; i <= 2; i++) for (let j = -2; j <= 2; j++) {
      const u = (r.w / 4) * i, v = (r.d / 4) * j, h = L.ground(r.x + u * c + v * s, r.z - u * s + v * c);
      lo = Math.min(lo, h); hi = Math.max(hi, h);
    }
    return hi - lo;
  };
  const steep = rs => rs.filter(r => relief(r) > 4.2);
  const worst = X.lots.reduce((m, r) => Math.max(m, relief(r)), 0);
  T.ok('every compound stands on terraced ground under 4.2 m relief (worst ' + worst.toFixed(2) + ' m)', steep(X.lots).length === 0);
  T.neg('a compound on the gully cliff is caught', rs => steep(rs).length === 0, X.lots.concat([Object.assign({}, X.lots[0], { id: 'tv.cliff', x: 0, z: -60 })]), X.lots);
}

// 4. Plaza open & skylight keep-clear open
{
  const P = X.plaza;
  const inPlaza = rs => rs.filter(r => corners(r).some(q => Math.abs(q[0] - X.centre[0]) < P.hx && Math.abs(q[1] - X.centre[1]) < P.hz));
  T.ok('the plaza (' + (2 * P.hx) + ' x ' + (2 * P.hz) + ' m) is open', inPlaza(X.lots).length === 0);
  T.neg('a compound in the plaza is caught', rs => inPlaza(rs).length === 0, X.lots.concat([Object.assign({}, X.lots[0], { id: 'tv.inplaza', x: X.centre[0], z: X.centre[1] })]), X.lots);

  const sky = (L.META.tiguantin && L.META.tiguantin.skylight) || { x: 140, z: -152, r: 8 };
  const nearSky = rs => rs.filter(r => hyp(r.x - sky.x, r.z - sky.z) < (sky.r || 8) + 34);
  T.ok('the skylight and winch camp keep-clear is open', nearSky(X.lots).length === 0);
  T.neg('a compound on the skylight lip is caught', rs => nearSky(rs).length === 0, X.lots.concat([Object.assign({}, X.lots[0], { id: 'tv.insky', x: sky.x + 12, z: sky.z })]), X.lots);
}

// 5. All 3 roads connect from the plaza to the town edge
{
  const avs = X.ways.filter(w => w.cls === 'avenue');
  const reach = ws => X.roads.every(r => ws.some(w => {
    const a = w.pts[0], b = w.pts[w.pts.length - 1];
    const onPlaza = Math.abs(a[0] - X.centre[0]) <= X.plaza.hx + 2 && Math.abs(a[1] - X.centre[1]) <= X.plaza.hz + 2;
    return onPlaza && hyp(b[0] - r.x, b[1] - r.z) < 40;
  }));
  T.ok('all ' + X.roads.length + ' roads run from the plaza to the town edge', X.roads.length === 3 && reach(avs));
  T.neg('a road that stops short is caught', reach, avs.map((w, i) => i === 0 ? Object.assign({}, w, { pts: w.pts.slice(0, 2) }) : w), avs);
}

// 6. Census ~1,200 (1,000..1,400)
{
  const band = c => c.people >= 1000 && c.people <= 1400;
  T.ok('the census: ' + X.census.people + ' people in ' + X.census.buildings + ' compounds (1,000-1,400)', band(X.census), JSON.stringify(X.census.byKey));
  T.neg('a census of 400 is caught', band, { people: 400 }, X.census);
}

// 7. Canals fall by gravity & terraces stand below their water, all outside town zone
{
  const badCanals = cs => {
    const out = [];
    for (let i = 1; i < cs.length; i++) if (cs[i].level > cs[i - 1].level + 1e-6) out.push(cs[i].id + ' rises');
    for (const c of cs) {
      const clr = c.level - L.ground(c.x, c.z);
      if (clr < 0.25 || clr > 1.55) out.push(c.id + ' clr ' + clr.toFixed(2));
    }
    return out;
  };
  T.ok('the canal (' + X.canals.length + ' segments) falls by gravity within 0.25-1.55 m over ground', X.canals.length >= 6 && badCanals(X.canals).length === 0, badCanals(X.canals).join(', '));
  T.neg('a canal segment climbing uphill is caught', cs => badCanals(cs).length === 0, X.canals.map((c, i) => i === 3 ? Object.assign({}, c, { level: c.level + 4 }) : c), X.canals);

  const under = ts => ts.filter(t => {
    let best = null, bd = 1e9;
    for (const c of X.canals) { const d = hyp(c.x - t.x, c.z - t.z); if (d < bd) { bd = d; best = c; } }
    const n = [Math.sin(t.yaw), Math.cos(t.yaw)], top = [t.x - n[0] * t.steps * t.tread, t.z - n[1] * t.steps * t.tread];
    return !best || L.ground(top[0], top[1]) > best.level;
  });
  T.ok('the ' + X.terraces.length + ' terrace flights stand below the canal water', X.terraces.length >= 6 && under(X.terraces).length === 0);
  T.neg('a terrace flight placed high on the upper ridge is caught', ts => under(ts).length === 0, X.terraces.map((t, i) => i === 0 ? Object.assign({}, t, { x: 100, z: -320 }) : t), X.terraces);

  const outs = X.stores.concat(X.terraces, X.canals);
  const inTown = rs => rs.filter(r => inPoly([r.x, r.z], X.zone));
  T.ok('the ' + X.stores.length + ' storehouses, terraces and canals stand outside the town zone', X.stores.length >= 10 && inTown(outs).length === 0, inTown(outs).map(r => r.id).join(', '));
  T.neg('a storehouse inside the town zone is caught', rs => inTown(rs).length === 0, outs.concat([Object.assign({}, X.stores[0], { id: 'tv.in', x: X.centre[0], z: X.centre[1] })]), outs);
}

// 8. Country: 3 roads out <= 14% grade, >= 2 hamlets >= 1,500 m apart
{
  const badR = rs => rs.filter(r => r.error || !r.pts || r.pts.length < 10 || r.maxGrade > 0.141 || hypot2(r.pts[0], X.roads.find(q => q.id === r.from)) > 2);
  T.ok('the ' + C.roads.length + ' roads out route at <= 14% grade (' + C.roads.map(r => r.to + ' ' + ((r.length_m || 0) / 1000).toFixed(1) + ' km').join(', ') + ')',
    C.roads.length === 3 && badR(C.roads).length === 0, badR(C.roads).map(r => r.id + ' ' + (r.error || r.maxGrade)).join(', '));
  T.neg('a truncated road is caught', rs => badR(rs).length === 0, C.roads.map((r, i) => i === 0 ? Object.assign({}, r, { pts: r.pts.slice(0, 2) }) : r), C.roads);

  const goodH = C.hamlets.filter(h => !h.error);
  const okH = hs => hs.filter(h => !h.error).length >= 2 && hs.every(h => h.error || hs.every(g => g === h || g.error || hyp(g.site.x - h.site.x, g.site.z - h.site.z) >= 1500));
  const recs = hs => [].concat(...hs.filter(h => !h.error).map(h => h.records));
  const cr = crossings(recs(C.hamlets));
  const onRoad = rs => rs.filter(r => C.roads.some(R => R.pts && R.pts.some((p, i) => i > 0 && segD([r.x, r.z], R.pts[i - 1], p) < Math.min(r.w, r.d) / 2 + 3)));
  T.ok(goodH.length + ' hamlets (' + goodH.map(h => h.focus + ' ' + h.people).join(', ') + '; ' + C.census.people + ' people), >= 1.5 km apart, no crossings',
    okH(C.hamlets) && cr.length === 0 && onRoad(recs(C.hamlets)).length === 0);
  T.neg('two hamlets on one site are caught', okH, C.hamlets.map((h, i) => i === 1 && !h.error ? Object.assign({}, h, { site: Object.assign({}, goodH[0].site) }) : h), C.hamlets);
}

// 9. Determinism
{
  const Y = L.make(), key = t => JSON.stringify(t.lots.map(r => [r.id, r.key, Math.round(r.x * 100), Math.round(r.z * 100)]));
  T.ok('the same seed lays the same town', key(X) === key(Y));
  T.neg('another seed is told apart', a => key(a) === key(X), L.make({ seed: 7 }), Y);
}

T.done();
