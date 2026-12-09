/* node settlements/theodiga/world/bake_arc.js <program.js> <out.json>   (run by bake_arc.py, which writes .cache/bundle.js)
   [G data] Theodiga's inhabited levels at the world's scale, as records for Godot (godot/xanadu/xa_theodiga.gd):
     the storeys TH_ARC plans from the program on kits/ancients-interiors' plates (rooms with their polygons and doors,
     partitions with their door gaps; the Dome's pavilions), the shell TH_ARC_SHELL draws round them (wall boxes, roof
     slabs), the floors (each storey's outline, a 0.3 m slab under it) and the furniture AI.furnishPlan lays in them
     (culture xanadu, the page's DRESS: src/8zz1-th-arc-host.js), every record in the dam group's frame (x east, z
     downstream, y up from the dam's foot) at the program's scale (TH_ARC_FRAME). The sealed levels are not in it: only
     the clergy's (the crest, the gallery, the fin heads, the Dome's deck). Deterministic: the plates are hashed. */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = process.cwd(), HERE = __dirname;
const [prog, out] = process.argv.slice(2);
global.window = global;
global.THREE = require(path.join(ROOT, 'kits', 'catalog', 'three.min.js'));
global.document = {createElement: () => ({getContext: () => new Proxy({}, {get: () => () => ({addColorStop() {}})}), width: 0, height: 0})};
global.qEuler = (x, y, z) => ({x, y, z});
const run = (text, f) => vm.runInThisContext(text, {filename: f});
run(fs.readFileSync(path.join(HERE, '.cache', 'bundle.js'), 'utf8'), 'bundle.js');
for (const f of [prog, 'settlements/theodiga/src/43-th-arc.js', 'settlements/theodiga/src/8zz0-th-arc-shell.js'])
  run(fs.readFileSync(path.join(ROOT, f), 'utf8'), f);
const AI = global.KratorAncientsInteriors, IX = global.KratorInteriors, KF = global.KratorFurniture;
AI.install(IX);
AI.KIT.dam = TH_ARC.entry(AI);
if (AI.DRESS && !AI.DRESS.xanadu) AI.DRESS.xanadu = Object.assign({}, AI.DRESS.ancient, TH_ARC.DRESS);
const t0 = Date.now();
/* the page's host (8zz1): the dam's plan whole (decay 5), intact and furnished */
const plan = AI.kitPlan('dam', 5, {place: 'world'});
plan.furnish = true; plan.state = 'intact';
const cat = IX.runtimeAdapter(KF, KF.batch());
const F = AI.furnishPlan(plan, cat, {seed: 1});
const r3 = v => Math.round(v * 1000) / 1000, P = q => q.map(p => [r3(p[0]), r3(p[1])]);
const buildings = plan.buildings.map(b => ({
  id: b.id, name: b.name, area: b.area, kind: b.kind,
  storeys: b.storeys.map(st => ({
    id: st.id, y: r3(st.y), h: r3(st.h), outline: P(st.outline),
    rooms: st.rooms.filter(R => R.poly).map(R => ({id: R.id, kind: R.kind, poly: P(R.poly), furnish: !!R.furnish, recipe: R.recipe || null,
      doors: (R.doors || []).filter(D => D.at).map(D => ({at: [r3(D.at[0]), r3(D.at[1])], w: r3(D.w == null ? 1 : D.w), to: D.to || null}))})),
    walls: st.walls.map(W => ({id: W.id == null ? null : String(W.id), pts: P(W.pts), y: r3(W.y == null ? st.y : W.y), pavilion: !!W.pavilion,
      door: W.door && W.door.at ? {at: [r3(W.door.at[0]), r3(W.door.at[1])], w: r3(W.door.w)} : null}))}))}));
/* THE STAIRS (the plates keep none: kits/ancients-interiors KNOWN_ISSUES, "The plates keep no stairs"; a walkable port needs
   them). Every core (the bar's and the hall's end room, its door mid-way along its long side) takes a SCISSOR STAIR up to the
   storey above: one straight flight along the core's long side on one of two strips at its back, the strips alternating storey
   by storey (so a flight has the whole storey over it, and the flight above starts where the floor is whole), a landing strip
   along the door's side, a turning margin at each end. The floor of the storey above is opened over the flight alone. Every
   storey's floor is its outline less its cores, and each core's floor in cells (the landing strip, the two strips, each in
   three runs: before the flight, along it, after it) less the opening. Records: buildings[].stairs, storeys[].floors. */
const STAIR = {w: 1.1, gap: 0.1, riser: 0.19, tread: 0.26, margin: 1.0, landing: 0.9};
const sub = (a, b) => [a[0] - b[0], a[1] - b[1]], add = (a, b) => [a[0] + b[0], a[1] + b[1]], mul = (a, k) => [a[0] * k, a[1] * k];
const len = a => Math.hypot(a[0], a[1]);
/* a core's frame: o its door edge's start, u along that edge (L long), v inward (D deep); null when it is not a quad */
function coreFrame(R) {
  const P = R.poly; if (P.length !== 4 || !(R.doors && R.doors.length)) return null;
  const at = R.doors[0].at; let best = 1e9, e = 0;
  for (let i = 0; i < 4; i++) { const a = P[i], b = P[(i + 1) % 4], d = sub(b, a), L2 = d[0] * d[0] + d[1] * d[1] || 1,
    t = Math.max(0, Math.min(1, ((at[0] - a[0]) * d[0] + (at[1] - a[1]) * d[1]) / L2)), q = add(a, mul(d, t)), dd = len(sub(q, at));
    if (dd < best) { best = dd; e = i; } }
  const a = P[e], b = P[(e + 1) % 4], L = len(sub(b, a)), u = mul(sub(b, a), 1 / L);
  let v = [-u[1], u[0]]; const c = mul(P.reduce((s, p) => add(s, p), [0, 0]), 0.25); if ((c[0] - a[0]) * v[0] + (c[1] - a[1]) * v[1] < 0) v = mul(v, -1);
  const D = Math.max(...P.map(p => (p[0] - a[0]) * v[0] + (p[1] - a[1]) * v[1]));
  return {o: a, u, v, L, D};
}
const inPoly = (p, Q) => { let c = false; for (let i = 0, j = Q.length - 1; i < Q.length; j = i++) { const a = Q[i], b = Q[j];
  if ((a[1] > p[1]) !== (b[1] > p[1]) && p[0] < (b[0] - a[0]) * (p[1] - a[1]) / (b[1] - a[1]) + a[0]) c = !c; } return c; };
const at = (F, s, t) => add(F.o, add(mul(F.u, s), mul(F.v, t)));
const rect = (F, s0, s1, t0, t1) => [at(F, s0, t0), at(F, s1, t0), at(F, s1, t1), at(F, s0, t1)];
function strips(F, inset) {   /* the landing (door side), the middle strip, the back strip: v ranges; inset off the core's back */
  const k = inset == null ? 0.05 : inset, back = [F.D - STAIR.w - k, F.D - k], mid = [back[0] - STAIR.gap - STAIR.w, back[0] - STAIR.gap];
  return {landing: [0, mid[0]], strip: [back, mid], ok: mid[0] >= STAIR.landing};
}
const stairsOut = [], stairSkips = [];
for (const b of plan.buildings) {
  const S = b.storeys, flights = [];
  for (let i = 0; i < S.length; i++) {
    const cores = S[i].rooms.filter(R => R.kind === 'core' && R.poly);
    flights[i] = [];
    if (i === S.length - 1) continue;
    const rise = r3(S[i + 1].y - S[i].y);
    for (const R of cores) {
      const F = coreFrame(R); if (!F) { stairSkips.push(R.id + ': not a quad with a door'); continue; }
      const n = Math.ceil(rise / STAIR.riser - 1e-9), run = r3(n * STAIR.tread), s0 = (F.L - run) / 2;
      /* a core on a curved band (the gallery's ends) has its back on a chord the outline bows inside of: inset the strips until
         both flights' rectangles lie inside the outline of this storey and the one above (corners and mid-points) */
      const inside = (tv, O) => [s0, s0 + run / 2, s0 + run].every(su => [tv[0], tv[1]].every(tt => inPoly(at(F, su, tt), O)));
      let inset = 0.05, st = strips(F, inset);
      while (inset < 0.6 && !st.strip.every(tv => inside(tv, S[i].outline) && inside(tv, S[i + 1].outline))) { inset += 0.05; st = strips(F, inset); }
      if (!st.ok || s0 < STAIR.margin) { stairSkips.push(R.id + ': core ' + F.L.toFixed(2) + ' x ' + F.D.toFixed(2) + ' for a ' + run + ' m flight'); continue; }
      const k = i % 2, tv = st.strip[k], tm = (tv[0] + tv[1]) / 2;
      const rec = {id: R.id + '.stair', building: b.id, storey: S[i].id, to: S[i + 1].id, core: R.id, strip: k,
        from: at(F, s0, tm).map(r3), top: at(F, s0 + run, tm).map(r3), y0: r3(S[i].y), y1: r3(S[i + 1].y), w: STAIR.w, steps: n, rise: r3(rise / n), tread: STAIR.tread,
        frame: {o: F.o.map(r3), u: F.u.map(r3), v: F.v.map(r3), L: r3(F.L), D: r3(F.D), s0: r3(s0), run, tv: tv.map(r3), inset: r3(inset)}};
      flights[i].push(rec); stairsOut.push(rec);
    }
  }
}
/* the floors: each storey's outline, cut round the openings over the flights from the storey below: a piece that meets an
   opening is split by the opening's four lines (Sutherland-Hodgman on each half-plane) and the part inside dropped */
function clipHalf(Q, o, n, c) {   /* keep the points with (p - o) . n >= c */
  const out = [], f = p => (p[0] - o[0]) * n[0] + (p[1] - o[1]) * n[1] - c;
  for (let i = 0; i < Q.length; i++) { const a = Q[i], b = Q[(i + 1) % Q.length], fa = f(a), fb = f(b);
    if (fa >= 0) out.push(a);
    if ((fa >= 0) !== (fb >= 0)) { const t = fa / (fa - fb); out.push([a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t]); } }
  return out;
}
const areaOf = Q => Math.abs(Q.reduce((s, p, i) => { const q = Q[(i + 1) % Q.length]; return s + p[0] * q[1] - q[0] * p[1]; }, 0)) / 2;
function cutOpening(pieces, f) {
  const F = f.frame, s0 = F.s0, s1 = F.s0 + F.run, t0 = F.tv[0], t1 = F.tv[1], u = F.u, v = F.v, o = F.o, out = [];
  for (const Q of pieces) {
    const parts = [clipHalf(Q, o, mul(u, -1), -s0),                                  /* s <= s0 */
      clipHalf(Q, o, u, s1),                                                           /* s >= s1 */
      clipHalf(clipHalf(clipHalf(Q, o, u, s0), o, mul(u, -1), -s1), o, mul(v, -1), -t0), /* s0..s1, t <= t0 */
      clipHalf(clipHalf(clipHalf(Q, o, u, s0), o, mul(u, -1), -s1), o, v, t1)];         /* s0..s1, t >= t1 */
    for (const R of parts) if (R.length >= 3 && areaOf(R) > 1e-4) out.push(R);
  }
  return out;
}
const floorsOf = new Map();
let floorArea = 0, outlineArea = 0, openings = 0;
for (const b of plan.buildings) for (const st of b.storeys) {
  let pieces = [st.outline.map(p => [p[0], p[1]])];
  outlineArea += areaOf(pieces[0]);
  for (const f of stairsOut) if (f.to === st.id) { pieces = cutOpening(pieces, f); openings++; }
  floorsOf.set(st.id, pieces.map(P));
  floorArea += pieces.reduce((s, Q) => s + areaOf(Q), 0);
}
for (const b of buildings) {
  b.stairs = stairsOut.filter(f => f.building === b.id);
  for (const st of b.storeys) st.floors = floorsOf.get(st.id);
}
const shell = {walls: [], roofs: []};
const stat = TH_ARC_SHELL.draw({kput: (n, p, q, s) => shell.walls.push({p: p.map(r3), ry: r3(q.y), s: s.map(r3)}), wall: 'shell',
  slab: (poly, y, t) => ({poly: P(poly), y: r3(y), t}), mesh: g => { for (const s of g) shell.roofs.push(s); }});
const furniture = [];
for (const r of F.rooms) for (const p of r.placements)
  furniture.push({key: p.key, v: p.variant | 0, x: r3(p.x), y: r3(p.y), z: r3(p.z), ry: r3(p.ry), room: r.R.id, b: r.R.building});
const keys = {}; for (const f of furniture) keys[f.key] = (keys[f.key] || 0) + 1;
const doc = {format: 'krator-theodiga-arc', version: 1, from: 'settlements/theodiga/world/bake_arc.js', program: prog,
  frame: TH_ARC_FRAME, slab: 0.3, stair: STAIR, stair_skips: stairSkips, part: {thick: 0.12, door_h: 2.15}, shell_t: 0.3, door_h: 2.4,
  note: 'the dam group\'s frame (x east, z downstream, y up from the foot) at the frame\'s scale; storeys full size (the owner, 2026-12-08)',
  levels: TH_ARC.levels(), buildings, shell, furniture, keys,
  counts: {units: buildings.length, storeys: buildings.reduce((n, b) => n + b.storeys.length, 0),
    rooms: buildings.reduce((n, b) => n + b.storeys.reduce((k, st) => k + st.rooms.length, 0), 0), furnished_rooms: F.rooms.length,
    pieces: furniture.length, kinds: Object.keys(keys).length, shell_walls: shell.walls.length, roofs: shell.roofs.length,
    stairs: stairsOut.length, stair_skips: stairSkips.length, openings, floor_open_m2: r3(outlineArea - floorArea)}};
fs.writeFileSync(out, JSON.stringify(doc));
console.log('wrote ' + path.relative(ROOT, out).split(path.sep).join('/') + ': ' + JSON.stringify(doc.counts) + ' (' + (Date.now() - t0) + ' ms)');
