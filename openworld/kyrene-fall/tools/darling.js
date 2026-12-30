#!/usr/bin/env node
/* Darling's plan as records (openworld/kyrene-fall/PLAN-DARLING.md): writes godot/kyrene_fall/darling.json, which kf_darling.gd draws and
   adds nothing to. Plain data and plain functions; no three.js, no DOM.
     node openworld/kyrene-fall/tools/darling.js            write the plan, print the census and the checks
   THE SHAPE. Two wrecks lie at an odd angle: the sun tube (the west wall, its break the gate) and the end cap (the terraces, east). The town is
   the wedge between them, and it has TWO GRIDS: rows by the tube run with the tube, rows by the terrace run with the terrace, and where they
   collide is the main street, crooked from the north gate to the breakers' yard.
   Coordinates: s metres along Kyrene's slide, c across it. A piece is {id, key, v, s, c, fs, fc, w, d, use, live}: (fs, fc) is the way its
   front (+z) looks. Each draw is a hash of the piece's own street and place (core/rand), never of what came before it. */
'use strict';
const fs = require('fs'), path = require('path');
const ROOT = path.join(__dirname, '..', '..', '..');
const load = p => { const g = {}; new Function('globalThis', 'window', 'self', 'module', 'exports', fs.readFileSync(path.join(ROOT, p), 'utf8') + '\n;')
  .call(g, g, g, g, undefined, undefined); return g; };
const KRAND = load('core/rand/08-core-rand.js').KRAND, KSPACE = load('core/space/20-core-space.js').KSPACE;
const KIT = JSON.parse(fs.readFileSync(path.join(ROOT, 'kits/kits-manifest.json'), 'utf8')).kits['abyss-salvage'].pieces;
const OUT = path.join(ROOT, 'godot/kyrene_fall/darling.json'), STEPS = path.join(ROOT, 'godot/kyrene_fall/darling-steps.json');
const SEED = 5190, TARGET = 2000, rad = Math.PI / 180;

/* the two wrecks, the one place their seats are written (kf_sites.gd reads them from the plan) */
const TUBE = { s: -430, c: 0, ang: 8, r: 34, from: -430, to: 670, gate: 24 };
const CAP = { s: -92, c: -10, ang: 25, arc: 1300, half: 330 };
const PEOPLE = { ysc_egg_hut: 4, ysc_egg_cluster: 8, ysc_plate_house: 7, ysc_drum_house: 10, swamp_pod_hut: 4, swamp_shack_a: 5, swamp_shack_b: 6,
  swamp_vault_pod: 5, swamp_patchwork_outpost: 8, ysc_arcade_shop: 5, swamp_workshop: 3, swamp_tavern_dome: 6, ysc_barracks: 24, ysc_rangers_hall: 12, ysc_waypost: 6 };

const tD = [Math.sin(TUBE.ang * rad), Math.cos(TUBE.ang * rad)], tN = [tD[1], -tD[0]];                       /* along the tube, and toward the town */
const cD = [-Math.sin(CAP.ang * rad), Math.cos(CAP.ang * rad)], cN = [cD[1], -cD[0]];                       /* along the steps, and up them */
const sm = (a, b, x) => { const t = Math.min(1, Math.max(0, (x - a) / (b - a))); return t * t * (3 - 2 * t); };
const kink = u => 9 * sm(-20, 20, u) - 40 * sm(340, 400, u);                                                  /* kf_sites.gd tube_kink */
const tubeAt = (u, off) => { const n = off + kink(u); return [TUBE.s + u * tD[0] + n * tN[0], TUBE.c + u * tD[1] + n * tN[1]]; };
const tubeOf = (s, c) => { const x = s - TUBE.s, y = c - TUBE.c, u = x * tD[0] + y * tD[1]; return [u, x * tN[0] + y * tN[1] - kink(u)]; };   /* [along, off the axis] */
const capAt = (q, up) => { const a = q / CAP.arc, r = CAP.arc + up, m = r * Math.cos(a) - CAP.arc, n = r * Math.sin(a);
  return [CAP.s + m * cN[0] + n * cD[0], CAP.c + m * cN[1] + n * cD[1]]; };                                   /* q metres along the first step, `up` metres behind its lip */
const capOf = (s, c) => { const x = s - CAP.s, y = c - CAP.c, m = x * cN[0] + y * cN[1] + CAP.arc, n = x * cD[0] + y * cD[1]; return [CAP.arc * Math.atan2(n, m), Math.hypot(m, n) - CAP.arc]; };
const U = (...k) => KRAND.unit(KRAND.hash(SEED, ...k));

/* ---- footprints ---- */
const corners = (p, g) => { const w = p.w / 2 + g, d = p.d / 2 + g, x = [p.fc, -p.fs]; return [[-w, -d], [w, -d], [w, d], [-w, d]].map(q => [p.s + x[0] * q[0] + p.fs * q[1], p.c + x[1] * q[0] + p.fc * q[1]]); };
function apart(A, B) { for (const P of [A, B]) for (let i = 0; i < 2; i++) { const e = [P[i + 1][0] - P[i][0], P[i + 1][1] - P[i][1]], n = [-e[1], e[0]];
  let a0 = Infinity, a1 = -Infinity, b0 = Infinity, b1 = -Infinity; for (const q of A) { const t = q[0] * n[0] + q[1] * n[1]; a0 = Math.min(a0, t); a1 = Math.max(a1, t); }
  for (const q of B) { const t = q[0] * n[0] + q[1] * n[1]; b0 = Math.min(b0, t); b1 = Math.max(b1, t); } if (a1 <= b0 || b1 <= a0) return true; } return false; }
const overlap = (a, b, g) => !apart(corners(a, g), corners(b, 0));
const segD = (p, a, b) => { const x = b[0] - a[0], y = b[1] - a[1], t = Math.min(1, Math.max(0, ((p[0] - a[0]) * x + (p[1] - a[1]) * y) / (x * x + y * y || 1))); return Math.hypot(p[0] - a[0] - t * x, p[1] - a[1] - t * y); };
const lineD = (p, L) => { let m = Infinity; for (let i = 0; i + 1 < L.length; i++) m = Math.min(m, segD(p, L[i], L[i + 1])); return m; };
const rim = p => { const C = corners(p, 0), out = [[p.s, p.c]]; for (let i = 0; i < 4; i++) for (let k = 0; k < 4; k++) { const a = C[i], b = C[(i + 1) % 4]; out.push([a[0] + (b[0] - a[0]) * k / 4, a[1] + (b[1] - a[1]) * k / 4]); } return out; };
const door = p => [p.s + p.fs * (p.d / 2 + 1.2), p.c + p.fc * (p.d / 2 + 1.2)];

const offCap = (q, m) => { const e = capOf(q[0], q[1]); return Math.abs(e[0]) > 375 || e[1] < -m; };            /* clear of the end cap by m metres */

function plan() {
  let index = KSPACE.create({ cell: 24 });
  const pieces = [], streets = [], heaps = [];
  const add = p => { pieces.push(p); index.insert(p, p.s, p.c, Math.hypot(p.w, p.d) / 2); return p; };
  const mk = (id, key, v, at, f, use, live) => { const K = KIT[key], m = Math.hypot(f[0], f[1]); if (!K) throw new Error('no piece ' + key);
    return { id: 'dl-' + id, key, v: v % (K.variants || 1), s: at[0], c: at[1], fs: f[0] / m, fc: f[1] / m, w: K.w, d: K.d, use, live: live == null ? PEOPLE[key] || 0 : live }; };
  const free = (p, g) => !index.some(p.s, p.c, Math.hypot(p.w, p.d) / 2 + g + 1, q => overlap(p, q, g));
  const turn = (f, a) => [f[0] * Math.cos(a) - f[1] * Math.sin(a), f[0] * Math.sin(a) + f[1] * Math.cos(a)];

  /* the main street: halfway between the two wrecks, and never straight */
  const seam = []; for (let q = -242; q <= 322; q += 40) { const e = capAt(q * 0.97, 0), u = tubeOf(e[0], e[1])[0], t = tubeAt(u, TUBE.r), k = 0.5 + 0.16 * Math.sin(q / 71 + 0.7) * (1 - Math.abs(q) / 400);
    seam.push([t[0] + (e[0] - t[0]) * k, t[1] + (e[1] - t[1]) * k]); }
  streets.push({ id: 'dl-main', w: 9, line: seam });
  const gate = tubeAt(0, 0), stair = capAt(0, -4), mid = seam[6];
  streets.push({ id: 'dl-gate', w: 11, line: [tubeAt(0, -60), gate, tubeAt(4, 50), mid, stair] });
  const market = { s: mid[0], c: mid[1], r: 33 };
  let N, Sw; const within = (pt, w) => (pt[0] - w.a[0]) * w.out[0] + (pt[1] - w.a[1]) * w.out[1] < -4;
  const inTown = pt => { const t = tubeOf(pt[0], pt[1]), e = capOf(pt[0], pt[1]); return t[1] > TUBE.r + 1.5 && e[1] < -1.5 && Math.abs(e[0]) < 322 && within(pt, N) && within(pt, Sw); };
  const side = pt => { let best = Infinity, sg = 1; for (let i = 0; i + 1 < seam.length; i++) { const a = seam[i], b = seam[i + 1], d = segD(pt, a, b); if (d < best) { best = d; sg = (b[0] - a[0]) * (pt[1] - a[1]) - (b[1] - a[1]) * (pt[0] - a[0]); } } return sg > 0 ? 'T' : 'C'; };

  /* walls: plate from the tube to the first step, north and south, a gate in each */
  const wall = (name, a, b, key) => { const L = Math.hypot(b[0] - a[0], b[1] - a[1]), x = [(b[0] - a[0]) / L, (b[1] - a[1]) / L], out = name === 'n' ? [x[1], -x[0]] : [-x[1], x[0]];
    const near = !key ? a : name === 'g' ? tubeAt(0, -31) : seam[name === 'n' ? 0 : seam.length - 1], g = key ? Math.min(L - 14, Math.max(14, (near[0] - a[0]) * x[0] + (near[1] - a[1]) * x[1])) : 0, G = key ? KIT[key].w / 2 : 0;
    if (key) add(mk('gate-' + name, key, 0, [a[0] + x[0] * g, a[1] + x[1] * g], out, 'gate'));
    (key ? [[0, g - G], [g + G, L]] : [[0, L]]).forEach((r, h) => { const n = Math.max(1, Math.ceil((r[1] - r[0]) / 12)); for (let i = 0; i < n; i++) { const t = r[0] + (r[1] - r[0]) * (i + 0.5) / n, o = i % 2 * 0.3;   /* panels lap, one behind the next */
      const p = mk('wall-' + name + h + '-' + i, 'ysc_wall', i, [a[0] + x[0] * t + out[0] * o, a[1] + x[1] * t + out[1] * o], out, 'wall'); p.w = (r[1] - r[0]) / n; add(p); } });
    return { a, b, x, out, g, L }; };
  N = wall('n', tubeAt(-268, TUBE.r - 3), capAt(-252, 3), 'ysc_gate'); Sw = wall('s', tubeAt(322, TUBE.r - 3), capAt(326, 3), 'swamp_gatehouse');
  wall('g', tubeAt(-32, -31), tubeAt(32, -31), 'ysc_gate');                                             /* and the great gate, across the tube's break */
  wall('hn', tubeAt(-262, -29), tubeAt(-262, 29)); wall('hs', tubeAt(321, 29), tubeAt(321, -29));                /* the market hall's two ends, plated shut: the tube is no back door */

  /* the ranger post: a yard of its own inside the north gate, on the terrace side */
  const inn = [-N.out[0], -N.out[1]], P = (x, z) => [N.a[0] + N.x[0] * (N.g + x) + inn[0] * z, N.a[1] + N.x[1] * (N.g + x) + inn[1] * z], back = [-N.x[0], -N.x[1]];
  const post = { s: P(63, 43)[0], c: P(63, 43)[1], w: 88, d: 74, fs: N.out[0], fc: N.out[1] };
  add(mk('post-hall', 'ysc_rangers_hall', 0, P(62, 63), N.out, 'ranger post')); add(mk('post-barracks-1', 'ysc_barracks', 0, P(94, 40), N.out, 'ranger post')); add(mk('post-barracks-2', 'ysc_barracks', 0, P(80, 40), N.out, 'ranger post'));
  add(mk('post-tower-1', 'ysc_watch_tower', 0, P(26, 14), back, 'ranger post')); add(mk('post-tower-2', 'ysc_watch_tower', 0, P(98, 70), inn, 'ranger post'));
  add(mk('post-smithy', 'swamp_workshop', 0, P(33, 62), N.x, 'ranger post')); add(mk('post-store', 'swamp_storehouse', 0, P(52, 17), inn, 'ranger post')); add(mk('post-board', 'ysc_bounty_board', 0, P(22.5, 30), back, 'ranger post'));
  for (let i = 0; i < 5; i++) if (i !== 2) add(mk('post-wall-w' + i, 'ysc_wall', i, P(18.5, 13 + i * 12), back, 'wall'));
  for (let i = 0; i < 7; i++) add(mk('post-wall-s' + i, 'ysc_wall', i + 1, P(26 + i * 12, 79.5), inn, 'wall'));

  /* cisterns along the foot of the steps, where the plate sheds its rain; then the town's own buildings, each at the nearest clear ground */
  [-222, -150, -88, -38, 42, 110, 185].forEach((q, i) => add(mk('cistern-' + i, 'ysc_cistern', 0, capAt(q, -8.5), [-cN[0], -cN[1]], 'cistern')));
  const clearOf = (p, o) => { const R = rim(p); return R.every(q => inTown(q) && streets.every(L => lineD(q, L.line) > L.w / 2 + 0.4) && (o || Math.hypot(q[0] - market.s, q[1] - market.c) > market.r))
    && !overlap(p, post, 1); };
  function near(id, key, at, use, v) { for (let r = 0; r < 160; r += 3) { const n = Math.max(1, Math.round(r * 0.9)), a0 = U(KRAND.child(1, id)) * 6.283; for (let i = 0; i < n; i++) { const a = a0 + 6.283 * i / n, q = [at[0] + r * Math.cos(a), at[1] + r * Math.sin(a)];
      const p = mk(id, key, v || 0, q, [at[0] - q[0] || 1, at[1] - q[1]], use); if (clearOf(p) && free(p, 2.4)) return add(p); } } throw new Error('no room for ' + id); }
  const M = [market.s, market.c];
  near('waypost', 'ysc_waypost', M, 'waypost'); near('hall', 'swamp_dome_hall', M, 'town hall'); near('vault-1', 'ysc_vault_hall', M, 'caravan hall'); near('granary-1', 'ysc_granary', M, 'granary'); near('vault-2', 'ysc_vault_hall', tubeAt(20, 60), 'caravan hall', 1);
  near('tavern-1', 'swamp_tavern_dome', M, 'tavern'); near('granary-2', 'ysc_granary', seam[3], 'granary'); near('tavern-2', 'swamp_tavern_dome', seam[2], 'tavern', 1); near('rotunda', 'swamp_ribbed_rotunda', seam[11], 'breakers\' lodge'); near('tavern-3', 'swamp_tavern_dome', seam[12], 'tavern');
  [1, 4, 7, 9, 11, 13].forEach((k, i) => near('works-' + i, 'swamp_workshop', seam[k], 'works', i)); [6, 10, 13].forEach((k, i) => near('store-' + i, 'swamp_storehouse', seam[k], 'store', i));

  /* the rows: lanes 26 m apart off each wreck, homes both sides, alleys through */
  const lanes = [], wob = (u, i, z) => 3.6 * Math.sin(u / 36 + i * 2.1 + (z === 'T' ? 0 : 1.3));                 /* nobody laid them out with a string */
   for (let i = 0; i < 11; i++) { lanes.push({ z: 'T', i, off: 16 + 26 * i, at: (u, o) => tubeAt(u, TUBE.r + o + wob(u, i, 'T')), n: tN, d: tD, of: q => { const t = tubeOf(q[0], q[1]); return [t[0], t[1] - TUBE.r]; } });
    lanes.push({ z: 'C', i, off: 32 + 26 * i, at: (u, o) => capAt(u, -o - wob(u, i, 'C')), n: [-cN[0], -cN[1]], d: cD, of: q => { const t = capOf(q[0], q[1]); return [t[0], -t[1]]; } }); }
  const alley = (z, u) => { const k = Math.round(u / 64); for (let j = k - 1; j <= k + 1; j++) if (Math.abs(u - (j * 64 + 30 * (U(z === 'T' ? 7 : 8, j) - 0.5))) < 2.2) return true; return false; };
  const laneClear = (p, z) => rim(p).every(q => { if (side(q) !== z) return false; const L = lanes.find(l => l.z === z), t = L.of(q); if (alley(z, t[0])) return false; return !(z === 'C' && t[1] < 17) && lanes.every(l => l.z !== z || Math.abs(t[1] - l.off - wob(t[0], l.i, z)) > 2.2); });
  const kind = (z, i, h, k, at) => { const m = Math.hypot(at[0] - M[0], at[1] - M[1]), r = U(z.charCodeAt(0), i, h, k, 1), t = U(z.charCodeAt(0), i, h, k, 2), onMain = lineD(at, seam) < 19;
    if ((onMain && r < 0.34) || (m < 95 && r < 0.26)) return 'ysc_arcade_shop'; if (m < 150 && r > 0.93) return 'ysc_drum_house';
    if (t < 0.36) return ['swamp_pod_hut', 'swamp_shack_a', 'swamp_shack_b', 'swamp_vault_pod', 'swamp_shack_a', 'swamp_patchwork_outpost'][Math.floor(r * 6)];
    return r < (m < 170 ? 0.5 : 0.28) ? 'ysc_plate_house' : r < 0.68 ? 'ysc_egg_cluster' : 'ysc_egg_hut'; };
  for (const L of lanes) for (const h of [-1, 1]) { let k = 0; for (let u = -300; u < 335;) { k++; const at0 = L.at(u, L.off + h * 8), key = kind(L.z, L.i, h, k, at0), K = KIT[key], a = (U(L.z.charCodeAt(0), L.i, h, k, 3) - 0.5) * 0.36, set = U(L.z.charCodeAt(0), L.i, h, k, 4) * 0.9;
      const at = L.at(u + K.w / 2, L.off + h * (2.6 + K.d / 2 + set)); if (!inTown(at) || side(at) !== L.z) { u += 3; continue; }
      let e = L.at(u + K.w / 2 + 1, L.off), b = L.at(u + K.w / 2 - 1, L.off); const x = [e[0] - b[0], e[1] - b[1]]; let f = [x[1], -x[0]]; if (f[0] * L.n[0] + f[1] * L.n[1] > 0 === h > 0) f = [-f[0], -f[1]];
      const p = mk([L.z, L.i, h > 0 ? 'b' : 'a', k].join('-').toLowerCase(), key, Math.floor(U(L.z.charCodeAt(0), L.i, h, k, 5) * 3), at, turn(f, a), key === 'ysc_arcade_shop' ? 'shop' : 'home');
      if (clearOf(p) && laneClear(p, L.z) && free(p, 0.7)) { add(p); u += K.w + 0.8 + 1.6 * U(L.z.charCodeAt(0), L.i, h, k, 6); } else u += 2.5; } }
  /* the ground left over where the grids collide: small eggs, facing the nearest street */
  for (let i = 0; i < 2600; i++) { const q = [-470 + 480 * U(31, i, 0), -345 + 690 * U(31, i, 1)]; if (!inTown(q)) continue; const z = side(q); let best = null, bd = Infinity; for (const L of streets) for (let j = 0; j + 1 < L.line.length; j++) for (let t = 0; t <= 1; t += 0.25) { const o = [L.line[j][0] + (L.line[j + 1][0] - L.line[j][0]) * t, L.line[j][1] + (L.line[j + 1][1] - L.line[j][1]) * t], d = Math.hypot(o[0] - q[0], o[1] - q[1]); if (d < bd) { bd = d; best = o; } }
    const p = mk('in-' + i, U(31, i, 2) < 0.6 ? 'ysc_egg_hut' : 'swamp_pod_hut', i, q, [best[0] - q[0], best[1] - q[1]], 'home'); if (clearOf(p) && laneClear(p, z) && free(p, 1.6)) add(p); }

  /* the market hall inside the tube: shops either side of a 13 m way */
  for (const h of [-1, 1]) for (let i = 0; i < 20; i++) for (const e of [-1, 1]) { const u = e * (40 + 15.2 * i); if (u < -250 || u > 310 || U(41, i, h, e) < 0.2) continue; const at = tubeAt(u, h * 18 - 2), f = [-h * tN[0], -h * tN[1]];
      add(mk('hall-' + (h > 0 ? 'e' : 'w') + (e > 0 ? 's' : 'n') + i, i % 6 === 4 ? 'swamp_storehouse' : 'ysc_arcade_shop', i, at, f, 'tube market', 3)); }
  /* the breakers' yard, outside the south wall under the tube's far length */
  const Y = tubeAt(440, 92), yardOk = p => rim(p).every(q => tubeOf(q[0], q[1])[1] > 62 && tubeOf(q[0], q[1])[0] > 340 && offCap(q, 6) && lineD(q, [seam[seam.length - 1], Y, tubeAt(620, 92)]) > 6);
  streets.push({ id: 'dl-yard', w: 11, line: [seam[seam.length - 1], Y, tubeAt(620, 92)] });
  const yard = (id, key, use, k) => { for (let i = 0; i < 900; i++) { const q = tubeAt(345 + 290 * U(51, k, i, 0), 64 + 120 * U(51, k, i, 1)), t = tubeOf(q[0], q[1])[1] > 92 ? -1 : 1; const p = mk(id, key, k, q, [t * tN[0], t * tN[1]], use, 0); if (yardOk(p) && free(p, 3)) return add(p); } throw new Error('no room for ' + id); };
  for (let k = 0; k < 4; k++) yard('yard-shed-' + k, 'ysc_breakers_shed', 'breaking', k); for (let k = 0; k < 6; k++) yard('yard-sort-' + k, 'ysc_sorting_yard', 'sorting', 10 + k); yard('yard-store', 'swamp_storehouse', 'store', 20);
  for (let i = 0; i < 400 && heaps.length < 26; i++) { const q = tubeAt(345 + 300 * U(61, i, 0), 60 + 130 * U(61, i, 1)), r = 4 + 6 * U(61, i, 2), p = { s: q[0], c: q[1], w: 2 * r, d: 2 * r, fs: 1, fc: 0 };
    if (tubeOf(q[0], q[1])[1] > 58 && offCap(q, r) && lineD(q, streets[streets.length - 1].line) > r + 6 && free(p, 2) && heaps.every(o => Math.hypot(o.s - q[0], o.c - q[1]) > o.r + r + 1)) heaps.push({ id: 'dl-heap-' + i, s: q[0], c: q[1], r }); }

  /* the steps: homes on the lowest three (only where the plate is whole: darling-steps.json, dumped by the scene), fields above */
  const whole = fs.existsSync(STEPS) ? JSON.parse(fs.readFileSync(STEPS, 'utf8')).cells : [], steps = [], W = new Set(whole.map(q => q.join()));
  for (const [k, j] of whole) { if (k < 1 || k > 3 || (j - 5) % 2 || Math.abs(j - 35) < 3 || !W.has([k, j - 1].join()) || !W.has([k, j + 1].join()) || U(71, k, j) > 0.62) continue;
    const at = capAt((j - 35) * 10, k * 27 + 13), key = U(72, k, j) < 0.3 ? 'ysc_plate_house' : U(72, k, j) < 0.55 ? 'ysc_egg_cluster' : 'ysc_egg_hut', p = mk('step-' + k + '-' + j, key, j, at, [-cN[0], -cN[1]], 'home'); p.step = k; if (free(p, 0.6)) { add(p); steps.push(p); } }
  /* two thousand people: the homes furthest from a street, by a loaded draw, were never built, so the edges run to yards and pens */
  const score = p => Math.min(...streets.slice(0, 2).map(L => lineD([p.s, p.c], L.line))) / 150 + 0.32 * KRAND.unit(KRAND.child(SEED, p.id));
  let left = pieces.reduce((a, p) => a + p.live, 0); const gone = new Set();
  for (const p of pieces.filter(p => p.use === 'home' && p.step == null).sort((a, b) => score(b) - score(a) || (a.id < b.id ? -1 : 1))) { if (left <= TARGET) break; gone.add(p); left -= p.live; }
  for (let i = pieces.length - 1; i >= 0; i--) if (gone.has(pieces[i])) pieces.splice(i, 1);
  index = KSPACE.create({ cell: 24 }); pieces.forEach(p => index.insert(p, p.s, p.c, Math.hypot(p.w, p.d) / 2));
  /* yard fences: neighbours in a row close the gap between them with plate, set back from the fronts; never across an alley */
  const fences = [], sheds = [], row = p => p.id.replace(/-\d+$/, ''), cor = (p, sx, back) => { const x = [p.fc, -p.fs]; return [p.s + x[0] * sx * p.w / 2 - p.fs * back, p.c + x[1] * sx * p.w / 2 - p.fc * back]; };
  const homes = pieces.filter(p => /^dl-[tc]-\d+-[ab]-\d+$/.test(p.id));
  for (let i = 0; i + 1 < homes.length; i++) { const a = homes[i], b = homes[i + 1]; if (row(a) !== row(b)) continue; let best = null, bd = 9;
    for (const x of [-1, 1]) for (const y of [-1, 1]) { const m = cor(a, x, 0), n = cor(b, y, 0), d = Math.hypot(m[0] - n[0], m[1] - n[1]); if (d < bd) { bd = d; best = [m, n]; } }
    const z = a.id[3] === 't' ? 'T' : 'C', L = lanes.find(l => l.z === z); if (best && bd > 0.3 && bd < 8 && !alley(z, L.of([(best[0][0] + best[1][0]) / 2, (best[0][1] + best[1][1]) / 2])[0])) fences.push({ id: a.id + '-f', a: best[0], b: best[1], h: 1.7 + 0.9 * KRAND.unit(KRAND.child(SEED, a.id + 'h')) }); }
  /* lean-tos: a store or a goat pen against the back or side of a home, wherever there is ground for one */
  for (const p of homes.concat(steps)) for (let k = 0; k < 3; k++) { const u = n => KRAND.unit(KRAND.child(SEED, p.id + k + n)), x = [p.fc, -p.fs], sx = k === 0 ? 0 : k === 1 ? 1 : -1, w = 3 + 2.5 * u('w'), d = 2.4 + 1.4 * u('d');
    const off = sx ? [x[0] * sx * (p.w / 2 + d / 2 + 0.2), x[1] * sx * (p.w / 2 + d / 2 + 0.2)] : [-p.fs * (p.d / 2 + d / 2 + 0.2), -p.fc * (p.d / 2 + d / 2 + 0.2)], f = sx ? [x[0] * sx, x[1] * sx] : [-p.fs, -p.fc];
    const q = { id: p.id + '-s' + k, s: p.s + off[0], c: p.c + off[1], fs: f[0], fc: f[1], w, d, use: 'shed' }; if (p.step) q.step = p.step;
    if (u('y') < 0.75 && (p.step ? free(q, 0.1) : clearOf(q) && laneClear(q, p.id[3] === 't' ? 'T' : 'C') && free(q, 0.1))) { sheds.push(q); index.insert(q, q.s, q.c, Math.hypot(q.w, q.d) / 2); } }
  /* points of both frames, for the Godot test: kf_darling.gd has its own copy of tubeAt and capAt */
  const probes = { tube: [[-400, 0], [-10, 20], [10, -5], [370, 60], [600, 0]].map(q => [...q, ...tubeAt(...q)]), cap: [[-300, 0], [0, -8], [150, 40], [320, 200]].map(q => [...q, ...capAt(...q)]) };
  /* the lanes between the rows, as they are walked: a line for each run that has homes on it */
  const ways = []; for (const L of lanes) { let run = []; const end = () => { if (run.length > 3) ways.push(run); run = []; };
    for (let u = -336; u <= 336; u += 8) { const q = L.at(u, L.off); if (inTown(q) && side(q) === L.z && homes.some(p => Math.hypot(p.s - q[0], p.c - q[1]) < 17) && !overlap({ s: q[0], c: q[1], w: 3, d: 3, fs: 1, fc: 0 }, post, 1)) run.push(q); else end(); } end(); }
  return { probes, lanes: ways, fences, sheds, note: 'openworld/kyrene-fall/tools/darling.js; drawn by kf_darling.gd', tube: TUBE, cap: CAP, market, post, streets, pieces, heaps };
}

/* ---- the checks: plain functions on the records ---- */
const HOME = p => p.use === 'home' || p.use === 'shop';
function clashes(P) { const out = [], ix = KSPACE.create({ cell: 24 }); for (const p of P.pieces) { ix.some(p.s, p.c, Math.hypot(p.w, p.d) / 2, q => { if (p.use !== 'wall' || q.use !== 'wall') { if (!(['wall', 'gate'].includes(p.use) && ['wall', 'gate'].includes(q.use)) && overlap(p, q, 0)) out.push([p.id, q.id]); } return false; }); ix.insert(p, p.s, p.c, Math.hypot(p.w, p.d) / 2); } return out; }
function inWreck(P) { return P.pieces.filter(p => !['wall', 'gate'].includes(p.use) && p.step == null && rim(p).some(q => { const t = tubeOf(q[0], q[1]), e = capOf(q[0], q[1]); const sh = Math.abs(t[1]); return (t[0] > TUBE.from && t[0] < TUBE.to && Math.abs(t[0]) > TUBE.gate && sh > 28.5 && sh < TUBE.r + 1) || (e[1] > -0.5 && Math.abs(e[0]) < 350); })).map(p => p.id); }
/* the town's ground a metre at a time: B is 1 where something stands within `m` metres */
function grid(P, m0) { const x0 = -640, z0 = -460, nx = 760, nz = 1160, B = new Uint8Array(nx * nz);
  for (let i = 0; i < nx; i++) for (let j = 0; j < nz; j++) { const q = [x0 + i, z0 + j], t = tubeOf(q[0], q[1]), e = capOf(q[0], q[1]), sh = Math.abs(t[1]);
    if ((t[0] > TUBE.from && t[0] < TUBE.to && Math.abs(t[0]) > TUBE.gate - 4 && sh > 27.5 && sh < 34.5) || (e[1] > 0 && Math.abs(e[0]) < 360)) B[i * nz + j] = 1; }
  const box = (p, m) => { const C = corners(p, m), a = C.map(q => q[0]), b = C.map(q => q[1]); for (let i = Math.max(0, Math.floor(Math.min(...a) - x0)); i <= Math.min(nx - 1, Math.max(...a) - x0); i++) for (let j = Math.max(0, Math.floor(Math.min(...b) - z0)); j <= Math.min(nz - 1, Math.max(...b) - z0); j++) {
    const s = x0 + i - p.s, c = z0 + j - p.c; if (Math.abs(s * p.fc - c * p.fs) <= p.w / 2 + m && Math.abs(s * p.fs + c * p.fc) <= p.d / 2 + m && !(p.use === 'gate' && Math.abs(s * p.fc - c * p.fs) < 2)) B[i * nz + j] = 1; } };
  P.pieces.concat(P.sheds).forEach(p => { if (p.step == null) box(p, m0); });
  for (const k of ['stalls', 'goods', 'carts', 'posts']) (P[k] || []).forEach(p => { if (p.step == null) box(p, m0); });
  P.fences.forEach(e => { const l = Math.hypot(e.b[0] - e.a[0], e.b[1] - e.a[1]); box({ s: (e.a[0] + e.b[0]) / 2, c: (e.a[1] + e.b[1]) / 2, w: l, d: 0.4, fc: (e.b[0] - e.a[0]) / l, fs: -(e.b[1] - e.a[1]) / l }, 0.3); }); P.heaps.forEach(p => box({ s: p.s, c: p.c, w: 2 * p.r, d: 2 * p.r, fs: 1, fc: 0 }, 0));
  return { x0, z0, nx, nz, B }; }
/* on foot from the road outside the gate: the doors nobody can reach */
function unreached(P, start) { const { x0, z0, nx, nz, B } = grid(P, 0.2); start = start || tubeAt(0, -90);
  const S = new Uint8Array(nx * nz), Q = [Math.round(start[0] - x0) * nz + Math.round(start[1] - z0)]; S[Q[0]] = 1; for (let n = 0; n < Q.length; n++) { const a = Q[n], i = Math.floor(a / nz), j = a % nz; for (const [x, y] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { const m = i + x, k = j + y; if (m < 0 || k < 0 || m >= nx || k >= nz) continue; const b = m * nz + k; if (!S[b] && !B[b]) { S[b] = 1; Q.push(b); } } }
  return P.pieces.filter(p => !['wall', 'gate'].includes(p.use) && p.step == null).filter(p => { const d = door(p), i = Math.round(d[0] - x0), j = Math.round(d[1] - z0); for (let a = -1; a <= 1; a++) for (let b = -1; b <= 1; b++) if (S[(i + a) * nz + j + b]) return false; return true; }).map(p => p.id); }
const offPlate = (P, cells) => { const W = new Set(cells.map(q => q.join())); return P.pieces.filter(p => p.step != null).filter(p => { const m = p.id.match(/step-(\d+)-(\d+)/); return ![-1, 0, 1].every(d => W.has([+m[1], +m[2] + d].join())); }).map(p => p.id); };
const people = P => P.pieces.reduce((a, p) => a + p.live, 0);

function build() {
  const P = plan(), dead = new Set(unreached(P));
  P.pieces = P.pieces.filter(p => !(dead.has(p.id) && HOME(p)));                                             /* a home nobody could walk to was never built */
  Object.assign(P, require('./darling-dress.js').dress(P, { KRAND, KSPACE, SEED, overlap, lineD, rim, door, tubeAt, tubeOf, capOf }));
  const r = x => Math.round(x * 1000) / 1000, all = (L, ks) => L.forEach(p => { for (const k of ks) p[k] = r(p[k]); });
  all(P.pieces, ['s', 'c', 'fs', 'fc', 'w']); all(P.heaps, ['s', 'c', 'r']); all(P.sheds, ['s', 'c', 'fs', 'fc', 'w', 'd']);
  P.fences.forEach(p => { p.a = p.a.map(r); p.b = p.b.map(r); p.h = r(p.h); }); P.streets.forEach(L => { L.line = L.line.map(q => q.map(r)); });
  P.lanes = P.lanes.map(L => L.map(q => q.map(r))); all(P.stalls, ['s', 'c', 'fs', 'fc', 'w', 'fill']); all(P.goods, ['s', 'c', 'fs', 'fc', 'fill']); all(P.carts, ['s', 'c', 'fs', 'fc']); all(P.posts, ['s', 'c']);
  P.lines.forEach(p => { p.a = p.a.map(r); p.b = p.b.map(r); }); P.sails.forEach(p => { p.at = p.at.map(q => q.map(r)); });
  return { P, dropped: dead.size };
}

module.exports = { build, offPlate, STEPS, plan, clashes, inWreck, unreached, grid, door, people, HOME, tubeAt, capAt, OUT, load, SEED };
if (require.main === module) {
  const { P, dropped } = build(), by = {}; P.pieces.forEach(p => { by[p.use] = (by[p.use] || 0) + 1; });
  fs.writeFileSync(OUT, JSON.stringify(P) + '\n');
  console.log(P.fences.length + ' fences, ' + P.sheds.length + ' lean-tos, ' + P.stalls.length + ' stalls, ' + P.goods.length + ' piles of goods, ' + P.carts.length + ' carts, ' + P.posts.length + ' lamps, ' + P.sails.length + ' sails, ' + P.lanes.length + ' lanes, ' + P.pieces.length + ' pieces, ' + people(P) + ' people;', JSON.stringify(by));
  console.log('dropped as out of reach:', dropped, '; clashes', clashes(P).length, clashes(P).slice(0, 4), '; in a wreck', inWreck(P).slice(0, 5), '; unreached now', unreached(P).slice(0, 6));
}
