// node settlements/battered-port/test-bp-town.js: Bè-tõ-pò's baked town and sim tune (bake_bp.js, bake_bp_sim.js) for Godot.
// Reads godot/data/battered-port/battered-port-laid.json and bp-sim.json, and BP_SITE's closed-form ground (bp-load.js):
//   - both files are what their bakes make now (--check);
//   - every lot's key is a piece of the eternian kit (kits/kits-manifest.json, and eternian.glb.json when the pack is there);
//   - no two lots' footprints overlap (core/space's grid, then an exact box-box test), no way runs through one, and one leads to each;
//   - every rim lot (D1-D5) stands at or above the +85 m tsunami floor;
//   - no lot keeps a mask lintel (the Unpainted Exile dress: every door blanked, a driftwood board or an open-eyed figurehead);
//   - the hoists' bottom and top stations stand on the ground, the bottom on the quay bench, the top on the rim;
//   - the Kettle's berths are afloat inside the Kettle and clear of the dike jaws; the vault's inside the sea-cave;
//   - every role's posts, and every actor's home and work, name places bp-sim.json has; every port place sits on a laid lot;
//   - the trade lines carry only goods both their economies know, and stop at places that exist;
//   - the census: 5,000 people in 1,020 households, each district its own count.
'use strict';
const fs = require('fs'), path = require('path'), cp = require('child_process');
const T = require('../../tools/ktest.js')(__filename);
const L = require('./bp-load.js');
const S = L.BP_SITE;
const GD = path.join(L.ROOT, 'godot', 'data', 'battered-port');
const laid = JSON.parse(fs.readFileSync(path.join(GD, 'battered-port-laid.json'), 'utf8'));
const sim = JSON.parse(fs.readFileSync(path.join(GD, 'bp-sim.json'), 'utf8'));
const clone = o => JSON.parse(JSON.stringify(o));

/* 0. fresh */
for (const b of ['bake_bp.js', 'bake_bp_sim.js']) {
  let fresh = true, out = '';
  try { out = cp.execFileSync(process.execPath, [path.join(__dirname, b), '--check'], {encoding: 'utf8'}); } catch (e) { fresh = false; out = String(e.stdout || e.message); }
  T.ok(b + ' --check: the written file is what the bake makes now', fresh, out.trim());
}

/* 1. kit keys */
const GLB = L.glbKeys();
const known = k => !!L.KITMAN[k] && (!GLB || !!GLB.keys[k]);
const keysOk = lots => lots.every(l => known(l.key));
T.ok('every lot\'s key is an eternian kit piece (' + (GLB ? 'manifest and ' + path.basename(GLB.file) : 'manifest only') + ')', keysOk(laid.lots),
  laid.lots.filter(l => !known(l.key)).map(l => l.id + ' ' + l.key).slice(0, 6).join(', ') || laid.lots.length + ' lots');
T.neg('a lot whose key the kit lacks is caught', keysOk, laid.lots.concat([Object.assign(clone(laid.lots[0]), {id: 'fault', key: 'et_closed_eye_door'})]), laid.lots);

/* 2. overlaps: KSPACE grid of half-diagonals, then separating axes on the two rotated boxes (a touch of 5 cm allowed) */
function corners(l) {
  const c = Math.cos(l.ry), s = Math.sin(l.ry), u = [c, -s], v = [s, c], hw = l.w / 2 - 0.025, hd = l.d / 2 - 0.025;
  return [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([a, b]) => [l.x + u[0] * hw * a + v[0] * hd * b, l.z + u[1] * hw * a + v[1] * hd * b]);
}
function sep(A, B) {
  for (const P of [A, B]) for (let i = 0; i < 4; i++) {
    const p = P[i], q = P[(i + 1) % 4], nx = q[1] - p[1], nz = p[0] - q[0];
    let a0 = 1e9, a1 = -1e9, b0 = 1e9, b1 = -1e9;
    for (const c of A) { const d = c[0] * nx + c[1] * nz; a0 = Math.min(a0, d); a1 = Math.max(a1, d); }
    for (const c of B) { const d = c[0] * nx + c[1] * nz; b0 = Math.min(b0, d); b1 = Math.max(b1, d); }
    if (a1 <= b0 || b1 <= a0) return true;
  }
  return false;
}
function overlaps(lots) {
  const G = L.KSPACE.create({cell: 24}), C = lots.map(corners), out = [];
  lots.forEach((l, i) => {
    const r = Math.hypot(l.w, l.d) / 2;
    for (const j of G.query(l.x, l.z, r)) { const m = lots[j]; if (Math.hypot(m.x - l.x, m.z - l.z) < r + Math.hypot(m.w, m.d) / 2 && !sep(C[i], C[j])) out.push(m.id + ' x ' + l.id); }
    G.insert(i, l.x, l.z, r);
  });
  return out;
}
const ov = overlaps(laid.lots);
T.ok('no two lots overlap (core/space, then box against box)', ov.length === 0, ov.length ? ov.length + ': ' + ov.slice(0, 8).join(', ') : laid.lots.length + ' lots');
T.neg('two lots on one spot are caught', lots => overlaps(lots).length === 0,
  laid.lots.concat([Object.assign(clone(laid.lots[5]), {id: 'fault', x: laid.lots[5].x + 1})]), laid.lots);

/* 2b. no street, lane or stair runs through a building (the sim's carts and walkers follow the ways) */
function inLot(l, x, z) {
  const c = Math.cos(l.ry), s = Math.sin(l.ry), dx = x - l.x, dz = z - l.z;
  return Math.abs(dx * c - dz * s) < l.w / 2 - 0.5 && Math.abs(dx * s + dz * c) < l.d / 2 - 0.5;
}
function waysThroughLots(ways, lots) {
  const G = L.KSPACE.create({cell: 24}), out = [];
  lots.forEach((l, i) => G.insert(i, l.x, l.z, Math.hypot(l.w, l.d) / 2));
  for (const w of ways) {
    const hit = new Set();
    for (let k = 1; k < w.pts.length; k++) {
      const a = w.pts[k - 1], b = w.pts[k], n = Math.max(1, Math.ceil(Math.hypot(b[0] - a[0], b[1] - a[1])));
      for (let t = 0; t <= n; t++) {
        const x = a[0] + (b[0] - a[0]) * t / n, z = a[1] + (b[1] - a[1]) * t / n;
        for (const j of G.query(x, z, 1)) if (inLot(lots[j], x, z)) hit.add(lots[j].id);
      }
    }
    if (hit.size) out.push(w.id + ' through ' + [...hit].join('+'));
  }
  return out;
}
const wl = waysThroughLots(laid.ways, laid.lots);
T.ok('no street or stair runs through a lot', wl.length === 0, wl.length ? wl.join('; ') : laid.ways.length + ' ways');
T.neg('a lot set across a street is caught', lots => waysThroughLots(laid.ways, lots).length === 0,
  laid.lots.concat([Object.assign(clone(laid.lots[5]), {id: 'fault', x: laid.ways[0].pts[10][0], z: laid.ways[0].pts[10][1]})]), laid.lots);

/* 2c. a way leads to every lot: the two boom towers at the harbour's mouth had none within 430 m, and their people walked over the
   harbour's bed (the furthest now are houses at the back of D4, 81 m over open ground from their lane) */
const NEAR_WAY = 90;
function farLots(ways, lots) {
  return lots.filter(l => !ways.some(w => w.pts.some((b, k) => {
    const a = w.pts[Math.max(0, k - 1)], dx = b[0] - a[0], dz = b[1] - a[1];
    const t = Math.max(0, Math.min(1, ((l.x - a[0]) * dx + (l.z - a[1]) * dz) / (dx * dx + dz * dz || 1)));
    return Math.hypot(a[0] + t * dx - l.x, a[1] + t * dz - l.z) < Math.hypot(l.w, l.d) / 2 + NEAR_WAY;
  }))).map(l => l.id + ' ' + l.key);
}
const fl = farLots(laid.ways, laid.lots);
T.ok('a way comes within ' + NEAR_WAY + ' m of every lot', fl.length === 0, fl.join(', ') || laid.lots.length + ' lots');
T.neg('a tower that no way leads to is caught', ways => farLots(ways, laid.lots).length === 0,
  laid.ways.filter(w => !/^(walk:boom|shore:)/.test(w.id)), laid.ways);

/* 2d. the ways from the streets to the doors and standing places were looked up in this town: after bake_bp.js has changed it,
   godot/tools/bake_battered_port_legs.gd is run again (else Godot's people walk straight to the nearest street) */
const md5 = f => require('crypto').createHash('md5').update(fs.readFileSync(f)).digest('hex');
const legs = JSON.parse(fs.readFileSync(path.join(GD, 'battered-port-legs.json'), 'utf8'));
const mine = h => legs.laid === h;
T.ok('the ways to the doors were looked up in the town as it is laid', mine(md5(path.join(GD, 'battered-port-laid.json'))),
  'else run godot/tools/bake_battered_port_legs.gd: ' + Object.keys(legs.doors).length + ' doors, ' + Object.keys(legs.spots).length + ' places out of doors');
T.neg('ways looked up in another town are caught', mine, md5(path.join(GD, 'bp-sim.json')), md5(path.join(GD, 'battered-port-laid.json')));

/* 2b. the cove's quay buildings stand on their rock-cut yards (BP_SITE.YARDS): the ground under each footprint is within
   0.3 m of its floor, and each yard is its building's spot, turn, footprint and floor */
function yardFaults(lots, yards) {
  const out = [];
  for (const l of lots) {
    if (l.tier !== 'cove' || l.vault || l.cls !== 'landmark' || l.key === 'et_wall_tower') continue;
    const Y = yards.find(Y => Math.hypot(Y[0] - l.x, Y[1] - l.z) < 0.05);
    if (!Y) { out.push(l.id + ' has no yard'); continue; }
    if (Math.abs(Y[2] - l.ry) > 1e-3 || Math.abs(Y[3] - l.w / 2) > 0.01 || Math.abs(Y[4] - l.d / 2) > 0.01 || Math.abs(Y[5] - l.y) > 0.01) out.push(l.id + ' differs from its yard');
    const c = Math.cos(l.ry), s = Math.sin(l.ry);
    let hi = -1e9;
    for (let a = -1; a <= 1.001; a += 0.25) for (let b = -1; b <= 1.001; b += 0.25) {
      const u = a * l.w / 2, v = b * l.d / 2;
      hi = Math.max(hi, S.ground.h(l.x + u * c + v * s, l.z - u * s + v * c));
    }
    if (hi > l.y + 0.3) out.push(l.id + ' ground ' + hi.toFixed(1) + ' m over its floor ' + l.y);
  }
  return out;
}
const yf = yardFaults(laid.lots, S.YARDS);
T.ok('the cove quay buildings stand on their rock-cut yards, none buried in the crater wall', yf.length === 0, yf.join('; ') || S.YARDS.length + ' yards');
T.neg('a quay building off its yard is caught', lots => yardFaults(lots, S.YARDS).length === 0,
  laid.lots.map(l => l.id === 'cove:3' ? Object.assign(clone(l), {x: l.x - 30}) : l), laid.lots);

/* 3. tsunami floor */
const rimOk = lots => lots.every(l => !/^D[1-5]$/.test(l.district) || l.y >= S.TSUNAMI_FLOOR_M);
T.ok('every rim lot (D1-D5) stands at or above the +' + S.TSUNAMI_FLOOR_M + ' m tsunami floor', rimOk(laid.lots),
  'lowest rim lot ' + Math.min(...laid.lots.filter(l => l.tier === 'rim').map(l => l.y)) + ' m');
T.neg('a rim house under the tsunami floor is caught', rimOk, laid.lots.concat([{id: 'fault', district: 'D4', y: 61}]), laid.lots);

/* 4. the exile dress: no mask lintel */
const LINTEL = ['chiselled_blank', 'driftwood_board', 'open_eyed_figurehead'];
const unmasked = lots => lots.every(l => l.dress && l.dress.mask === 'blanked' && LINTEL.includes(l.dress.lintel) && l.dress.eyes !== 'closed' && l.dress.noGold);
T.ok('no lot keeps a mask lintel (every door blanked, a driftwood board or an open-eyed figurehead)', unmasked(laid.lots), JSON.stringify(laid.census.dress));
T.neg('a closed-eyed ancestor mask over a door is caught', unmasked,
  laid.lots.concat([Object.assign(clone(laid.lots[9]), {id: 'fault', dress: Object.assign(clone(laid.lots[9].dress), {lintel: 'ancestor_mask', eyes: 'closed'})})]), laid.lots);

/* 5. hoists on the ground */
const H = laid.extras.hoists;
const hoistOk = hs => hs.length === 4 && hs.every(h => Math.abs(h.bottom.y - S.bareGround(h.bottom.x, h.bottom.z)) < 0.05 &&
  Math.abs(h.top.y - S.bareGround(h.top.x, h.top.z)) < 0.05 && h.bottom.y >= 2 && h.bottom.y <= 32 && h.top.y >= S.TSUNAMI_FLOOR_M &&
  Math.abs(h.top.y - h.top.winchY) <= 10 && h.bottom.y >= h.bottom.cradleY && h.travel > 80);
T.ok('the four hoists: bottom stations on the quay bench, top stations on the rim, both on the ground',
  hoistOk(H), H.map(h => h.id + ' ' + h.bottom.y + '/' + h.top.y).join(', '));
T.neg('a hoist head floating off the rim is caught', hoistOk, H.map((h, i) => i ? h : Object.assign(clone(h), {top: Object.assign(clone(h.top), {y: h.top.y + 30})})), H);

/* 6. berths */
function jawClear(b) {
  return S.DIKES.filter(d => /_jaw$/.test(d.id)).every(D => {
    const dx = D.bx - D.ax, dz = D.bz - D.az, l2 = dx * dx + dz * dz, t = Math.max(0, Math.min(1, ((b.x - D.ax) * dx + (b.z - D.az) * dz) / l2));
    return Math.hypot(D.ax + dx * t - b.x, D.az + dz * t - b.z) > D.hw * 2.6 + b.vessel.L / 2;
  });
}
const berthOk = bs => bs.every(b => b.where === 'kettle' ? Math.hypot(b.x - S.KETTLE.x, b.z - S.KETTLE.z) < S.KETTLE.radiusM && b.z < 395 &&
  S.bareGround(b.x, b.z) < -1 && jawClear(b) : b.where === 'vault' ? !!S.inVaultOrTunnel(b.x, b.z) : H.some(h => h.id === b.hoist && h.x === b.x));
const kb = laid.berths.filter(b => b.where === 'kettle');
T.ok('the berths: ' + kb.length + ' afloat in the Kettle clear of the jaws, the rest in the vault or on a hoist', berthOk(laid.berths) && kb.length >= 3,
  laid.berths.map(b => b.vessel.id + ' ' + b.where + ' bed ' + b.bed).join(', '));
T.neg('a berth on the west jaw is caught', berthOk, laid.berths.concat([Object.assign(clone(kb[0]), {x: -160, z: 320})]), laid.berths);
T.ok('every vessel is a kits/ringsea vessel', laid.berths.every(b => !!b.vessel.rsKey), laid.berths.map(b => b.vessel.rsKey).join(' '));

/* 7. the sim: posts, homes, works name places; port places stand on laid lots */
const PL = new Set(sim.places.map(p => p.id)), LOTS = new Set(laid.lots.map(l => l.id));
const postsOk = s => s.roles.every(r => r.posts.length > 0 && r.posts.every(p => s.places.some(q => q.id === p.place))) &&
  s.actors.every(a => s.places.some(q => q.id === a.home) && s.places.some(q => q.id === a.work));
T.ok('every role\'s posts (and every actor\'s home and work) name places bp-sim.json has', postsOk(sim),
  sim.roles.map(r => r.id + ':' + r.posts.map(p => p.place).join('+')).join(' '));
T.neg('a role posted to a place nobody declared is caught', postsOk,
  Object.assign(clone(sim), {roles: sim.roles.map((r, i) => i ? r : Object.assign(clone(r), {posts: [{place: 'bp.work.nowhere', actors: 1}]}))}), sim);
const onLots = sim.places.filter(p => p.settlement === 'battered_port').every(p => p.on && LOTS.has(p.on.lot) && p.on.d <= 30);
T.ok('every port place stands on a laid lot', onLots, sim.places.filter(p => p.settlement === 'battered_port' && !(p.on && LOTS.has(p.on.lot))).map(p => p.id).join(', ') || PL.size + ' places');

/* 8. trade lines */
const goodsOk = s => s.trades.length === 4 && s.trades.every(t => {
  const E = st => s.economies.find(e => e.settlement === st);
  return t.stops.every(x => s.places.some(p => p.id === x.place) && E(x.settlement)) &&
    Object.entries(t.goods).every(([st, gs]) => gs.every(g => E(st) && E(st).goods[g] && t.stops.every(x => E(x.settlement).goods[g])));
});
T.ok('the four trade lines carry only goods both their economies know, between places that exist', goodsOk(sim),
  sim.trades.map(t => t.id + ' ' + t.minutes + ' min x' + t.carriers).join(', '));
T.neg('a trade line shipping a good no economy knows is caught', goodsOk,
  Object.assign(clone(sim), {trades: sim.trades.map((t, i) => i ? t : Object.assign(clone(t), {goods: Object.assign(clone(t.goods), {battered_port: ['heir_gold']})}))}), sim);

/* 9. census */
const cen = laid.census, byD = S.DISTRICTS.every(d => cen.byDistrict[d.id] && cen.byDistrict[d.id].people === d.pop && cen.byDistrict[d.id].households === d.households);
T.ok('the census: 5,000 people in 1,020 households, each district its own count', cen.people === 5000 && cen.households === 1020 && byD &&
  sim.population.pop === cen.people, JSON.stringify(Object.fromEntries(Object.entries(cen.byDistrict).map(([k, v]) => [k, [v.lots, v.people, v.households]]))));
T.done();
