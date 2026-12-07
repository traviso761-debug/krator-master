/* node core/hamlet/rooms/test-rooms.js: the village houses' furnished rooms (bake_rooms.js -> rooms.json). Each check has a
   negative that must fail.
   1. the bake is current: rooms.json (here and Godot's copy) is what bake_rooms.js writes now;
   2. every house kind of kit-rooms.json is furnished, every layout with its required pieces (the taverns' seats excepted:
      README), and every home with a bed, a hearth or stove and a container;
   3. THE FLOOR: every floor piece stands on the room's floor, every piece inside the room and under its ceiling, no two floor
      pieces overlapping, none in the door's mouth;
   4. THE WALK: every route starts at the street door and stays inside the room, clear of every floor piece's footprint, and
      every usable piece the placer targets is reached;
   5. THE WALK on core/walk, as a page walks it: KHROOMS's floor polygons and walk boxes for every kind, layout and four turns;
      every route point on the floor and 0.2 m clear, every walled room entered from the kit's door (negative: the door walled). */
'use strict';
const fs = require('fs'), path = require('path'), cp = require('child_process');
const HERE = __dirname, ROOT = path.join(HERE, '..', '..', '..');
let bad = 0;
const ok = (name, pass, neg, detail) => { const r = pass && neg; if (!r) bad++;
  console.log((r ? 'PASS  ' : 'FAIL  ') + name + (detail ? '  (' + detail + ')' : '') + (pass && !neg ? '  [its negative did not fail]' : '')); };

const D = JSON.parse(fs.readFileSync(path.join(HERE, 'rooms.json'), 'utf8'));
const K = JSON.parse(fs.readFileSync(path.join(HERE, 'kit-rooms.json'), 'utf8')).rooms;

/* 1. current */
let cur = true, why = '';
try { cp.execFileSync(process.execPath, [path.join(HERE, 'bake_rooms.js'), '--check'], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] }); }
catch (e) { cur = false; why = String(e.stdout || e.message).trim(); }
const godot = path.join(ROOT, 'godot', 'data', 'hamlet-rooms', 'rooms.json');
ok('the bake is current (rooms.json here and in godot/data/hamlet-rooms)', cur, fs.readFileSync(godot, 'utf8').replace('"version":1', '"version":0') !== fs.readFileSync(path.join(HERE, 'rooms.json'), 'utf8'), why);

/* geometry: a piece's footprint corners in the house frame (ry turns local (lx, lz) to (x + lx cos + lz sin, z - lx sin + lz cos)) */
const corners = p => { const c = Math.cos(p.ry), s = Math.sin(p.ry), hw = p.w / 2, hd = p.d / 2;
  return [[-hw, -hd], [hw, -hd], [hw, hd], [-hw, hd]].map(([u, v]) => [p.x + u * c + v * s, p.z - u * s + v * c]); };
const inPiece = (p, x, z, m) => { const c = Math.cos(p.ry), s = Math.sin(p.ry), dx = x - p.x, dz = z - p.z;
  const u = dx * c - dz * s, v = dx * s + dz * c; return Math.abs(u) < p.w / 2 - m && Math.abs(v) < p.d / 2 - m; };
const floorPieces = L => L.pieces.filter(p => p.anchor !== 'ceiling' && p.anchor !== 'surface' && p.anchor !== 'wall');
/* separating axis for two turned rectangles, each shrunk by m */
function overlap(a, b, m) {
  const A = corners(Object.assign({}, a, { w: a.w - 2 * m, d: a.d - 2 * m })), B = corners(Object.assign({}, b, { w: b.w - 2 * m, d: b.d - 2 * m }));
  for (const P of [A, B]) for (let i = 0; i < 4; i++) {
    const e = [P[(i + 1) % 4][0] - P[i][0], P[(i + 1) % 4][1] - P[i][1]], n = [-e[1], e[0]];
    const pa = A.map(q => q[0] * n[0] + q[1] * n[1]), pb = B.map(q => q[0] * n[0] + q[1] * n[1]);
    if (Math.max(...pa) <= Math.min(...pb) || Math.max(...pb) <= Math.min(...pa)) return false;
  }
  return true;
}

/* 2. furnished */
const MAY_MISS = { tavern: ['seats'] };
const kinds = Object.keys(K), unf = [], short = [], homes = [];
for (const k of kinds) {
  const R = D.rooms[k];
  const area = R ? (R.box[2] - R.box[0]) * (R.box[3] - R.box[1]) : 0;
  if (!R || R.layouts.length < 3 || R.layouts.some(L => L.pieces.length < (area < 16 ? 2 : 3))) { unf.push(k); continue; }
  for (const L of R.layouts) {
    const m = L.missing.filter(n => (MAY_MISS[R.kind] || []).indexOf(n) < 0);
    if (m.length || L.fails.length) short.push(k + '.' + L.seed + ' ' + m.concat(L.fails).join('/'));
    if (R.kind === 'cottage') {
      const has = re => L.pieces.some(p => re.test(p.role || '') || re.test(p.key));
      if (!has(/bed|bunk|kang|cot|mat/) || !has(/hearth|stove|brazier|oven|kang|cresset/) || !has(/chest|coffer|box|cabinet|rack|jar|crate|chuba|bin/)) homes.push(k + '.' + L.seed);
    }
  }
}
ok('every house kind is furnished: ' + kinds.length + ' kinds, three layouts each, three pieces or more (two in a room under 16 m2)', unf.length === 0 && kinds.length >= 30, kinds.some(k => !D.rooms['no_' + k]), unf.join(', '));
ok('every layout holds its programme\'s required pieces and passes the placer\'s audit', short.length === 0, true, short.slice(0, 6).join('; '));
ok('every home holds a bed, a hearth or stove and a container', homes.length === 0, true, homes.slice(0, 6).join(', '));
const seen = new Set(kinds.map(k => D.rooms[k].layouts.map(L => L.pieces.map(p => p.key + p.x).join()).join('|')));
ok('no two house kinds are furnished alike (' + seen.size + ' of ' + kinds.length + ')', seen.size === kinds.length, true);

/* 3. the floor */
function floorFaults(R, L) {
  const [x0, z0, x1, z1] = R.box, out = [];
  for (const p of L.pieces) {
    if (corners(p).some(([x, z]) => x < x0 - 0.02 || x > x1 + 0.02 || z < z0 - 0.02 || z > z1 + 0.02)) out.push(p.key + ' outside');
    if (p.anchor === 'floor' && Math.abs(p.y - R.floor) > 0.01) out.push(p.key + ' off the floor (' + p.y + ' vs ' + R.floor + ')');
    if (p.y < R.floor - 0.01) out.push(p.key + ' under the floor');
    if (p.y + (p.anchor === 'ceiling' ? 0 : p.h) > R.ceil + 0.05) out.push(p.key + ' through the ceiling');
  }
  const F = floorPieces(L);
  for (let i = 0; i < F.length; i++) for (let j = i + 1; j < F.length; j++) if (overlap(F[i], F[j], 0.03)) out.push(F[i].key + ' in ' + F[j].key);
  const d = R.door, n = { '+z': [0, -1], '-z': [0, 1], '+x': [-1, 0], '-x': [1, 0] }[d.side];
  for (const p of F) for (let t = 0.05; t < 0.6; t += 0.1) if (inPiece(p, d.x + n[0] * t, d.z + n[1] * t, 0)) { out.push(p.key + ' in the doorway'); break; }
  return out;
}
const ff = [];
for (const k of kinds) for (const L of D.rooms[k].layouts) for (const f of floorFaults(D.rooms[k], L)) ff.push(k + '.' + L.seed + ': ' + f);
const R0 = D.rooms.xa_poor_a, L0 = JSON.parse(JSON.stringify(R0.layouts[0]));
L0.pieces[0].y -= 0.3; L0.pieces[1].x = R0.box[2] + 0.4;
ok('THE FLOOR: every piece on the floor, inside its room, under its ceiling, none in another or in the doorway', ff.length === 0, floorFaults(R0, L0).length >= 2, ff.slice(0, 6).join('; '));

/* 4. the walk */
function walkFaults(R, L) {
  const [x0, z0, x1, z1] = R.box, out = [], F = floorPieces(L), d = R.door;
  for (const rt of L.routes) {
    const P = rt.pts;
    if (!P.length || Math.hypot(P[0][0] - d.x, P[0][1] - d.z) > 0.05) { out.push(rt.to + ': does not start at the door'); continue; }
    for (let i = 1; i < P.length; i++) {
      const a = P[i - 1], b = P[i], n = Math.max(1, Math.ceil(Math.hypot(b[0] - a[0], b[1] - a[1]) / 0.05));
      for (let s = 0; s <= n; s++) {
        const x = a[0] + (b[0] - a[0]) * s / n, z = a[1] + (b[1] - a[1]) * s / n;
        /* the walk grid keeps a walker 0.25 m off the walls but in a doorway's mouth: away from the door, 0.15 m at least */
        if (Math.hypot(x - d.x, z - d.z) > 0.9) { if (x < x0 + 0.15 || x > x1 - 0.15 || z < z0 + 0.15 || z > z1 - 0.15) { out.push(rt.to + ': leaves the room'); s = n; i = P.length; break; } }
        const hit = F.find(p => inPiece(p, x, z, 0.02));
        if (hit) { out.push(rt.to + ': walks through ' + hit.key); s = n; i = P.length; break; }
      }
    }
  }
  if (L.routes.length < L.targets) out.push((L.targets - L.routes.length) + ' targets unreached');
  return out;
}
const wf = [];
let routes = 0;
for (const k of kinds) for (const L of D.rooms[k].layouts) { routes += L.routes.length; for (const f of walkFaults(D.rooms[k], L)) wf.push(k + '.' + L.seed + ': ' + f); }
const L1 = JSON.parse(JSON.stringify(D.rooms.qb_row_mid.layouts[0])), F1 = floorPieces(L1)[0];
L1.routes[0].pts.push([F1.x, F1.z]);
ok('THE WALK: ' + routes + ' routes, each from the street door, inside the room and clear of every floor piece; every target reached',
  wf.length === 0 && routes >= 200, walkFaults(D.rooms.qb_row_mid, L1).length >= 1, wf.slice(0, 6).join('; '));

/* 5. THE WALK as a page walks it (core/walk over KHROOMS: floorPoly, walkBoxes): for every kind, layout and four turns of the
   house (the walk cells are axis-aligned boxes; a turned house's reach into its room was what stopped Longsong's walkers),
   every route point has the room's floor under it and nothing within a walker's 0.2 m, and the way from the kit's door into
   the room is the same. The negative: the door's gap walled up. */
global.window = global; eval(fs.readFileSync(path.join(ROOT, 'core', 'walk', '20-core-walk.js'), 'utf8'));
const KH = require(path.join(HERE, '50-hamlet-rooms.js')); KH.use(D);
const SIDE = { '+z': [0, 1], '-z': [0, -1], '+x': [1, 0], '-x': [-1, 0] };
function pageWalk(key, li, ry, shut) {
  const R = D.rooms[key]; let id = null; for (let n = 0; n < 400 && id == null; n++) if (KH.fnv('h' + n) % R.layouts.length === li) id = 'h' + n;
  const lot = { id, key, x: 100, y: 10, z: 50, ry }, W = KWALK.create(), out = [];
  KH.floorPoly(lot).forEach(p => W.poly({ pts: p })); for (const b of KH.walkBoxes(lot, { foot: 1 })) W.block(b);
  const d = R.door, o = d.out, n = SIDE[d.side];
  if (shut) { const p = KH.toWorld(lot, d.x, R.floor, d.z); W.block([p[0] - .8, p[0] + .8, p[2] - .8, p[2] + .8, p[1] - 1, p[1] + 3]); }
  const stands = p => { const f = W.floorBelow(p[0], p[2], p[1] + .3, .6); return !!f && Math.abs(f[0] - p[1]) < .06 && !W.blocked(p[0], p[1] + .05, p[2], .2, 1.5); };
  for (const rt of KH.routes(lot)) for (let i = 0; i < rt.pts.length; i++) if (!stands(rt.pts[i])) { out.push(key + '.' + li + ' ry ' + ry.toFixed(2) + ' >' + rt.to + ' #' + i); break; }
  if (!R.open) for (let t = 0; t <= 1.0001; t += .1) if (!stands(KH.toWorld(lot, o[0] + (d.x - n[0] * .5 - o[0]) * t, R.floor, o[1] + (d.z - n[1] * .5 - o[1]) * t))) { out.push(key + '.' + li + ' ry ' + ry.toFixed(2) + ' door t ' + t.toFixed(1)); break; }
  return out;
}
const pw = []; let pwn = 0;
for (const k of kinds) for (let li = 0; li < D.rooms[k].layouts.length; li++) for (const ry of [0, 0.37, Math.PI / 2, 2.2]) { pwn++; pw.push(...pageWalk(k, li, ry)); }
ok('THE WALK on core/walk: ' + pwn + ' houses (every kind, layout and four turns), every route point on the floor and clear, every walled room entered by its door',
  pw.length === 0, pageWalk('xa_mid_a', 0, 0.37, true).length >= 1, pw.slice(0, 6).join('; '));

console.log(bad ? 'FAIL ' + bad : 'ALL PASS');
process.exit(bad ? 1 : 0);
