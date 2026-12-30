/* What stands in Darling's streets, as records (openworld/kyrene-fall/PLAN-DARLING.md): stalls, goods, carts, lamp posts and their lines, shade sails.
   darling.js calls dress(P, G) on the finished plan and keeps the result in darling.json; kf_darling.gd draws it. Nothing here moves a building.
   A good's record has the bed it lies on and `fill`, the share of what that bed can hold: the drawing asks the item catalogue how many kilograms
   that is (godot/krator/CARGO.md), so no pile can hold more than it shows. Each draw is a hash of the owner's id. */
'use strict';
const GOODS = { shop: ['scrapgoods', 'salvage-alloy', 'glass', 'cookingoil', 'salt', 'grain', 'wool', 'scrap'], 'tube market': ['scrapgoods', 'glass', 'cookingoil', 'salt', 'grain', 'wool', 'salvage-alloy', 'scrap', 'relics'],
  works: ['salvage-alloy', 'scrap'], store: ['salvage-alloy', 'scrap', 'scrapgoods'], tavern: ['cookingoil', 'grain'], waypost: ['relics'], granary: ['grain'], 'caravan hall': ['wool', 'salt', 'grain'],
  breaking: ['salvage-alloy', 'scrap'], sorting: ['scrapgoods', 'salvage-alloy'], home: ['scrap', 'scrapgoods', 'cookingoil', 'grain'], 'ranger post': ['scrap', 'grain'], 'town hall': ['grain'], "breakers' lodge": ['salvage-alloy'] };
const SHARE = { home: 0.42, 'tube market': 0.7, shop: 1 };

function dress(P, G) {
  const { KRAND, KSPACE, SEED, overlap, lineD, rim, door, tubeAt, tubeOf, capOf } = G, U = (id, n) => KRAND.unit(KRAND.child(SEED + 1, id + '/' + n));
  const ix = KSPACE.create({ cell: 24 }), rad = p => Math.hypot(p.w, p.d) / 2, put = p => ix.insert(p, p.s, p.c, rad(p));
  P.pieces.concat(P.sheds).forEach(put); P.heaps.forEach(h => put({ s: h.s, c: h.c, w: 2 * h.r, d: 2 * h.r, fs: 1, fc: 0, id: h.id }));
  P.fences.forEach(e => { const l = Math.hypot(e.b[0] - e.a[0], e.b[1] - e.a[1]); put({ id: e.id, s: (e.a[0] + e.b[0]) / 2, c: (e.a[1] + e.b[1]) / 2, w: l, d: 0.3, fc: (e.b[0] - e.a[0]) / l, fs: -(e.b[1] - e.a[1]) / l }); });
  const doors = P.pieces.filter(p => !['wall', 'gate'].includes(p.use)).map(p => ({ own: p.id, q: door(p) })), dix = KSPACE.create({ cell: 24 }); doors.forEach(d => dix.insert(d, d.q[0], d.q[1], 0.5));
  const free = (p, g, own) => !ix.some(p.s, p.c, rad(p) + g + 1, q => q.id !== own && overlap(p, q, g)) && !dix.some(p.s, p.c, rad(p) + 2, d => overlap({ s: d.q[0], c: d.q[1], w: 1.9, d: 1.9, fs: 1, fc: 0 }, p, 0));
  const offWays = (p, main, lane) => rim(p).every(q => P.streets.every(L => lineD(q, L.line) > L.w / 2 - main) && P.lanes.every(L => lineD(q, L) > lane));
  const stalls = [], goods = [], carts = [], posts = [], lines = [], sails = [];

  /* the market: stalls in rings round the open middle, the backs outward; and a double row down the market hall */
  const M = P.market, stall = (id, at, f, pool) => { const m = Math.hypot(f[0], f[1]), p = { id, s: at[0], c: at[1], fs: f[0] / m, fc: f[1] / m, w: 3.4 + 1.2 * U(id, 'w'), d: 3.0, cloth: Math.floor(6 * U(id, 'k')), good: pool[Math.floor(pool.length * U(id, 'g'))], fill: 0.35 + 0.6 * U(id, 'f') };
    if (free(p, 0.5)) { put(p); stalls.push(p); return true; } return false; };
  const RINGS = [[11.5, 11], [17.5, 17], [23.5, 23], [29.5, 28]]; let i = -1; for (const [r, n] of RINGS) for (let j = 0; j < n; j++) { i++; const a = Math.PI * 2 * (j + 0.35 * U('mk' + i, 'a')) / n + r, at = [M.s + r * Math.cos(a), M.c + r * Math.sin(a)];
    const p = { s: at[0], c: at[1], w: 4.6, d: 3, fs: -Math.cos(a), fc: -Math.sin(a) }; if (U('mk' + i, 'gone') > 0.12 && offWays(p, 0, 0)) stall('dl-stall-' + i, at, [p.fs, p.fc], r > 28 ? ['relics', 'scrapgoods', 'glass'] : ['scrapgoods', 'salvage-alloy', 'scrap', 'glass', 'scrapgoods', 'grain', 'cookingoil', 'salt']); }
  for (let i = 0; i < 46; i++) for (const h of [-1, 1]) { const u = (i < 21 ? -250 : 34 - 21 * 11) + i * 11, id = 'dl-hstall-' + i + (h > 0 ? 'e' : 'w'); if ((u > -34 && u < 34) || u > 308 || U(id, 'gone') < 0.3) continue;
    const f0 = tubeAt(u, 0), f1 = tubeAt(u, 1); stall(id, tubeAt(u, -2 + h * 2.1), [h * (f1[0] - f0[0]), h * (f1[1] - f0[1])], GOODS['tube market']); }

  /* goods by the doors: either side of the front, never before the door and never far into the way */
  for (const p of P.pieces) { const pool = GOODS[p.use]; if (!pool) continue; const x = [p.fc, -p.fs];
    for (const h of [-1, 1]) { const id = p.id + (h > 0 ? '-g1' : '-g0'); if (U(id, 'y') > (SHARE[p.use] == null ? 0.9 : SHARE[p.use])) continue;
      const big = !['home', 'shop', 'tube market'].includes(p.use), w = big ? 1.9 : 1.15, d = big ? 1.5 : 0.8, lat = h * Math.max(1.35 + w / 2, p.w / 2 - w / 2 - 0.5), out = p.d / 2 + d / 2 + 0.05;
      const g = { id, s: p.s + x[0] * lat + p.fs * out, c: p.c + x[1] * lat + p.fc * out, fs: p.fs, fc: p.fc, w, d, h: big ? 1.0 : 0.62, good: pool[Math.floor(pool.length * U(id, 'g'))], fill: 0.3 + 0.7 * U(id, 'f') }; if (p.step != null) g.step = p.step;
      if (free(g, 0.05, p.id) && (p.step != null || offWays(g, 0.8, 1.35))) { put(g); goods.push(g); } } }

  /* carts: the caravans' on the open ground inside the north wall, scrappers' handcarts by the works and in the yard */
  const CAR = [['nomad_camel_cart', 0, 2.5, 7.6], ['scyvoi_cart_supply', 0, 2.8, 5.2], ['fellgang_vardo_wagon', 0, 2.7, 6.0], ['nomad_camel_cart', 1, 2.5, 7.6], ['scyvoi_cart_supply', 1, 2.8, 5.2]], N = P.pieces.find(p => p.id === 'dl-gate-n');
  const cart = (id, k, at, a) => { const p = { id, key: k[0], v: k[1], s: at[0], c: at[1], fs: Math.cos(a), fc: Math.sin(a), w: k[2], d: k[3] }; if (!offWays(p, -0.5, 2.6) || !free(p, 0.8)) return false; put(p); carts.push(p); return true; };
  for (let i = 0, n = 0; i < 900 && n < 14; i++) { const id = 'dl-cart-' + i, at = [N.s - 190 + 380 * U(id, 's'), N.c + 8 + 62 * U(id, 'c')], t = tubeOf(at[0], at[1]), e = capOf(at[0], at[1]); if (t[1] < 42 || e[1] > -20) continue;
    if ((at[0] - N.s) * N.fs + (at[1] - N.c) * N.fc > -9 || overlap({ s: at[0], c: at[1], w: 9, d: 9, fs: 1, fc: 0 }, P.post, 1)) continue; if (cart(id, CAR[Math.floor(5 * U(id, 'k'))], at, U(id, 'a') * 0.7 + (U(id, 'b') < 0.5 ? 1.2 : 4.3))) n++; }
  for (const p of P.pieces.filter(p => ['works', 'store', 'breaking', 'sorting', 'caravan hall'].includes(p.use))) for (let i = 0; i < 12; i++) { const id = p.id + '-hc' + i, a = 6.283 * U(id, 'a'), r = rad(p) + 1.2 + 3 * U(id, 'r');
    if (cart(id, ['pa_hand_cart', i % 2, i % 2 ? 1.5 : 2.95, i % 2 ? 1.25 : 1.5], [p.s + r * Math.cos(a), p.c + r * Math.sin(a)], 6.283 * U(id, 'b'))) break; }

  /* lamp posts down the streets, side about, a line from each to the next with pennants on it; sails over Gate Street */
  const along = (L, t) => { for (let i = 0; i + 1 < L.length; i++) { const l = Math.hypot(L[i + 1][0] - L[i][0], L[i + 1][1] - L[i][1]); if (t <= l) return { q: [L[i][0] + (L[i + 1][0] - L[i][0]) * t / l, L[i][1] + (L[i + 1][1] - L[i][1]) * t / l], n: [-(L[i + 1][1] - L[i][1]) / l, (L[i + 1][0] - L[i][0]) / l] }; t -= l; } return null; };
  const pole = (id, q, h) => { const p = { id, s: q[0], c: q[1], w: 0.4, d: 0.4, fs: 1, fc: 0, h }; if (!free(p, 0.25)) return null; put(p); return p; };
  for (const L of P.streets) { const ins = q => tubeOf(q[0], q[1])[1] > 40 || L.id === 'dl-yard'; let last = null, k = 0; for (let t = 12; ; t += 21) { const o = along(L.line, t); if (!o) break; if (!ins(o.q)) continue; k++; const h = k % 2 ? 1 : -1; let p = null;
      for (const j of [0, 2.5, -2.5, 5, -5]) { const o2 = along(L.line, Math.max(0, t + j)); if (o2 && Math.hypot(o2.q[0] - M.s, o2.q[1] - M.c) > M.r - 4 && (p = pole(L.id + '-lamp-' + k, [o2.q[0] + o2.n[0] * h * (L.w / 2 + 0.55), o2.q[1] + o2.n[1] * h * (L.w / 2 + 0.55)], 5.6))) break; }
      if (p) { posts.push(p); if (last && Math.hypot(p.s - last.s, p.c - last.c) < 34) lines.push({ id: p.id + '-line', a: [last.s, last.c], b: [p.s, p.c], y: 5.3, flags: L.id === 'dl-yard' ? 0 : 7 }); } last = p; } }
  const gateSt = P.streets.find(L => L.id === 'dl-gate').line; for (let i = 0, t = 118; i < 14; i++, t += 9.5) { const a = along(gateSt, t), b = along(gateSt, t + 6.5); if (!a || !b || Math.hypot(b.q[0] - M.s, b.q[1] - M.c) < M.r - 2 || U('sail' + i, 'y') < 0.25) continue;
    const id = 'dl-sail-' + i, o = 6.1, C = [[a, -1], [a, 1], [b, 1], [b, -1]].map(([z, h], j) => pole(id + '-' + j, [z.q[0] + z.n[0] * h * o, z.q[1] + z.n[1] * h * o], j < 2 ? 5.4 : 4.6)); if (C.every(Boolean)) sails.push({ id, cloth: Math.floor(6 * U(id, 'k')), at: C.map(p => [p.s, p.c, p.h]) }); }
  return { stalls, goods, carts, posts, lines, sails };
}
module.exports = { dress };
