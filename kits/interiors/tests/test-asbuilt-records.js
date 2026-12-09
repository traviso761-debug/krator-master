/* kits/interiors/tests/test-asbuilt-records.js: K2 of tools/asbuilt/FIX-PLANS.md (plan 3): the as-built tool's record checks,
   run on the records alone (no page, no browser) over every interior set's every item, instantiated as a page would:
   1. DOORS ON OUTLINES: every door of a room stands on its room's outline (within DOOR_TOL), and leads to a room of the same
      building or out (a way out: OUT_TO); a door to a name no room carries is a fault;
   2. REACH: every room is reached from a way out, through the doors between rooms (both ways) and the planner's stairs
      (each joins the rooms it names): the tool's R on records;
   3. FLOOR AGAINST ROOMS: a planned building's floors (the core/walk floor IX.walk.register lays under its planned rooms)
      against the rooms on them: floor that no room of that storey claims, in parts of UNCLAIMED_MIN m2 or more, is a
      fault (the Dome's rooms as the largest rectangle inside an L-shaped hall, 2026-12-07), and a room that stands past
      its floor (more than ROOM_OFF of it over no floor) is one;
   4. NEGATIVES: a door moved 1 m off its outline, a door cut away (its room then unreached), a room shrunk to leave floor
      unclaimed: each is caught.
   The faults found when the test was written are listed in EXPECTED (per item: a count that may only fall); anything new
   fails. The core and the sets are kits/interiors/kit_bundle.py's bundle (read from src/ and sets/: no build needed).
     node kits/interiors/tests/test-asbuilt-records.js [--list]       (--list prints every finding) */
'use strict';
const path = require('path'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const HERE = path.join(__dirname, '..'), LIST = process.argv.includes('--list');

let js = null;
for (const py of ['python3', 'python']) {
  try {
    js = cp.execFileSync(py, ['-c', 'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(None).encode("utf-8"))', HERE],
      { encoding: 'utf8', maxBuffer: 256 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
    break;
  } catch (e) { /* the next name */ }
}
if (!js) { console.log('FAIL no python to seal the interiors bundle (kits/interiors/kit_bundle.py)'); process.exit(1); }
(0, eval)(js + ';global.KratorInteriors=KratorInteriors;');
const IX = global.KratorInteriors;

const DOOR_TOL = 0.35;                 /* m: a door's point off its room's outline (the planner puts it on the wall's line, the room inset half a wall) */
const OUT_TO = /^(street|outside|out|terrace|open|court|yard|garden|roof|deck)$/;
const UNCLAIMED_MIN = 4;               /* m2: a part of a storey's floor no room claims (the probe's U threshold) */
const ROOM_OFF = 0.1;                  /* the share of a room's samples over no floor of its building */
const STEP = 0.5;                      /* m: the sample grid */

/* ---------------------------------------------------------------- geometry on [[x, z], ...] outlines */
function inPoly(P, x, z) { let c = false; for (let i = 0, j = P.length - 1; i < P.length; j = i++) { const a = P[i], b = P[j];
  if ((a[1] > z) !== (b[1] > z) && x < (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1]) + a[0]) c = !c; } return c; }
function distOutline(P, x, z) { let best = 1e9; for (let i = 0; i < P.length; i++) { const a = P[i], b = P[(i + 1) % P.length], ex = b[0] - a[0], ez = b[1] - a[1], L = ex * ex + ez * ez || 1;
  const s = Math.max(0, Math.min(1, ((x - a[0]) * ex + (z - a[1]) * ez) / L)); best = Math.min(best, Math.hypot(a[0] + ex * s - x, a[1] + ez * s - z)); } return best; }
function bbox(P) { let x0 = 1e9, x1 = -1e9, z0 = 1e9, z1 = -1e9; for (const [x, z] of P) { x0 = Math.min(x0, x); x1 = Math.max(x1, x); z0 = Math.min(z0, z); z1 = Math.max(z1, z); } return [x0, x1, z0, z1]; }
function samples(P, step) { const [x0, x1, z0, z1] = bbox(P), o = []; for (let x = x0 + step / 2; x < x1; x += step) for (let z = z0 + step / 2; z < z1; z += step) if (inPoly(P, x, z)) o.push([x, z]); return o; }

/* ---------------------------------------------------------------- the checks on one instantiated item -> [{kind, text}] */
function check(inst) {
  const F = [], rooms = inst.rooms, byId = new Map(rooms.map(R => [R.id, R]));
  const resolve = to => to == null ? null : byId.get(to) || rooms.find(R => R.id.endsWith('.' + to)) || null;
  /* 1. doors on outlines, leading somewhere */
  const adj = new Map(rooms.map(R => [R.id, new Set()])), starts = new Set();
  for (const R of rooms) for (const d of R.doors || []) {
    if (!d.at) { F.push({ kind: 'door', text: R.id + ': a door with no point' }); continue; }
    const off = distOutline(R.poly, d.at[0], d.at[1]);
    if (off > DOOR_TOL) F.push({ kind: 'door', text: R.id + ': door ' + (d.id || d.to) + ' stands ' + off.toFixed(2) + ' m off its room\'s outline' });
    const t = resolve(d.to);
    if (t) { adj.get(R.id).add(t.id); adj.get(t.id).add(R.id); }
    else if (OUT_TO.test(String(d.to))) starts.add(R.id);
    else F.push({ kind: 'door', text: R.id + ': door ' + (d.id || '') + ' leads to "' + d.to + '", which no room of the building is' });
  }
  /* 2. reach: from the ways out, through doors and stairs */
  for (const B of inst.buildings || []) for (const S of B.stairs || []) {
    const rs = (S.rooms || []).map(resolve).filter(Boolean);
    for (let i = 1; i < rs.length; i++) { adj.get(rs[0].id).add(rs[i].id); adj.get(rs[i].id).add(rs[0].id); }
  }
  /* an explicit item's carved passages (item.voids, zeijani's and the beast riders' rock): a stair void joining one room is
     its way in from the face, one joining several links them */
  for (const V of (inst.item && inst.item.voids) || []) {
    if (V.kind !== 'stair' || !V.joins || !V.joins.length) continue;
    const rs = V.joins.map(resolve).filter(Boolean);
    if (rs.length === 1) starts.add(rs[0].id);
    for (let i = 1; i < rs.length; i++) { adj.get(rs[0].id).add(rs[i].id); adj.get(rs[i].id).add(rs[0].id); }
  }
  /* an explicit item's stacked stairs: a stair (or stairwell) fixture in one room and one in the room a storey up or down,
     within 1 m of each other in plan, join the two (the tower houses' spiral) */
  const stairsOf = R => (R.fixtures || []).filter(f => /stair|ladder/.test(f.kind || '') && f.x != null);
  for (const A of rooms) for (const B of rooms) {
    if (A === B || B.y <= A.y || B.y - A.y > A.h + 1.5) continue;
    if (stairsOf(A).some(f => stairsOf(B).some(g => Math.hypot(f.x - g.x, f.z - g.z) < 1 + Math.max(f.d || 0, g.d || 0) / 2))) { adj.get(A.id).add(B.id); adj.get(B.id).add(A.id); }
  }
  if (rooms.length && !starts.size) F.push({ kind: 'reach', text: 'no room has a way out (no door to the street)' });
  const seen = new Set(starts), q = [...starts];
  while (q.length) { const k = q.pop(); for (const m of adj.get(k) || []) if (!seen.has(m)) { seen.add(m); q.push(m); } }
  if (starts.size) for (const R of rooms) if (!seen.has(R.id) && !/stair|ladder|shaft|void/.test(R.kind || '')) F.push({ kind: 'reach', text: R.id + ' (' + R.kind + ') is reached from no way out' });
  /* 3. a planned building's floors against its rooms (the walk floor IX.walk.register lays for them) */
  for (const B of inst.buildings || []) {
    const mine = rooms.filter(R => R.setBody != null && B.rooms && B.rooms.some(r => r.id === R.id));
    for (const Fl of B.floors || []) {
      const on = mine.filter(R => Math.abs(R.y - Fl.y) < 0.35), holes = Fl.holes || [];
      const S = samples(Fl.poly, STEP).filter(([x, z]) => !holes.some(H => inPoly(H, x, z)) && !on.some(R => inPoly(R.poly, x, z) || distOutline(R.poly, x, z) < 0.3));
      /* the unclaimed samples in 4-connected parts */
      const key = (x, z) => Math.round(x / STEP) + ',' + Math.round(z / STEP), left = new Map(S.map(p => [key(p[0], p[1]), p]));
      for (const [k0, p0] of left) { if (!left.has(k0)) continue; const part = [p0], st = [p0]; left.delete(k0);
        while (st.length) { const [x, z] = st.pop(); for (const [a, b] of [[STEP, 0], [-STEP, 0], [0, STEP], [0, -STEP]]) { const k = key(x + a, z + b), p = left.get(k); if (p) { left.delete(k); part.push(p); st.push(p); } } }
        const area = part.length * STEP * STEP;
        if (area >= UNCLAIMED_MIN) { const [x0, x1, z0, z1] = bbox(part); F.push({ kind: 'floor', text: B.id + ' storey ' + Fl.level + ': ' + area.toFixed(1) + ' m2 of floor no room claims (x ' + x0.toFixed(1) + '..' + x1.toFixed(1) + ', z ' + z0.toFixed(1) + '..' + z1.toFixed(1) + ')' }); }
      }
    }
    for (const R of mine) {
      const fl = (B.floors || []).filter(Fl => Math.abs(R.y - Fl.y) < 0.35); if (!fl.length) { F.push({ kind: 'floor', text: R.id + ': no floor of its building at its height (' + R.y + ')' }); continue; }
      const S = samples(R.poly, STEP); if (!S.length) continue;
      const off = S.filter(([x, z]) => !fl.some(Fl => inPoly(Fl.poly, x, z) || distOutline(Fl.poly, x, z) < 0.3)).length;
      if (off / S.length > ROOM_OFF) F.push({ kind: 'floor', text: R.id + ': ' + Math.round(100 * off / S.length) + '% of the room stands over no floor of its building' });
    }
  }
  return F;
}

/* ---------------------------------------------------------------- the faults found when the test was written (2026-12-07):
   per item (set/key), how many findings it may have; a count may only fall: lower it when a fix lands, and drop the entry
   at 0. Anything not listed, or over its count, fails */
const EXPECTED = require('./asbuilt-records-expected.json').items;

let items = 0, nRooms = 0, nDoors = 0, total = 0;
const byKind = {}, over = [], under = [], seenKeys = new Set();
for (const S of IX.sets.list) for (const it of S.items) {
  if (it.skip) continue;
  const key = S.set + '/' + it.key; seenKeys.add(key); items++;
  let inst; try { inst = IX.sets.instantiate(it, 12, -7, 0.7, { baseY: 0, register: false }); } catch (e) { over.push(key + ': instantiate threw ' + e.message); continue; }
  nRooms += inst.rooms.length; inst.rooms.forEach(R => { nDoors += (R.doors || []).length; });
  const F = check(inst); total += F.length; F.forEach(f => { byKind[f.kind] = (byKind[f.kind] || 0) + 1; });
  if (LIST) F.forEach(f => console.log('  ' + key + ' [' + f.kind + '] ' + f.text));
  const lim = EXPECTED[key] || 0;
  if (F.length > lim) over.push(key + ': ' + F.length + ' finding(s), ' + lim + ' expected; first: ' + F.slice(0, 2).map(f => '[' + f.kind + '] ' + f.text).join(' | '));
  else if (F.length < lim) under.push(key + ': ' + F.length + ' (expected ' + lim + ')');
}
T.ok('the records: every set\'s items instantiated', items > 1000, items + ' items, ' + nRooms + ' rooms, ' + nDoors + ' doors');
T.ok('no item has a door off its outline, a door to nowhere, an unreached room or unclaimed floor beyond its expected count',
  !over.length, over.length ? over.length + ' over: ' + over.slice(0, 6).join(' || ') : total + ' known findings (' + JSON.stringify(byKind) + '), none new');
if (under.length) console.log('note: ' + under.length + ' item(s) under their expected count (lower it in asbuilt-records-expected.json): ' + under.slice(0, 6).join('; '));
const stale = Object.keys(EXPECTED).filter(k => !seenKeys.has(k));
T.ok('every expected entry names an item that exists', !stale.length, stale.join(', '));

/* ---------------------------------------------------------------- negatives: each fault, made on a clean item, is caught */
const clean = (() => { for (const S of IX.sets.list) for (const it of S.items) { if (it.skip || EXPECTED[S.set + '/' + it.key]) continue;
  const inst = IX.sets.instantiate(it, 0, 0, 0, { register: false });
  if (inst.buildings && inst.buildings.length && inst.rooms.length >= 3 && inst.rooms.some(R => (R.doors || []).some(d => resolve0(inst, d.to)))) return inst; } return null; })();
function resolve0(inst, to) { return inst.rooms.find(R => R.id === to || R.id.endsWith('.' + to)); }
const clone = o => JSON.parse(JSON.stringify(o));
const none = kind => inst => !check(inst).some(f => f.kind === kind);
T.ok('a clean planned item to fault', !!clean && !check(clean).length, clean ? clean.id : 'none found');
/* a door moved 1 m into its room */
const offDoor = (() => { if (!clean) return null; const I = clone(clean), R = I.rooms.find(R => (R.doors || []).length), d = R.doors[0], [x0, x1, z0, z1] = bbox(R.poly),
  cx = (x0 + x1) / 2, cz = (z0 + z1) / 2, l = Math.hypot(cx - d.at[0], cz - d.at[1]) || 1; d.at = [d.at[0] + (cx - d.at[0]) / l, d.at[1] + (cz - d.at[1]) / l]; return I; })();
T.neg('a door moved 1 m into its room is off its outline', none('door'), offDoor, clean);
/* a room with no door out, its doors and stairs taken away */
const cutOff = (() => { if (!clean) return null; const I = clone(clean), R = I.rooms.find(R => !(R.doors || []).some(d => OUT_TO.test(String(d.to))) && (R.doors || []).length); if (!R) return null;
  I.rooms.forEach(Q => { if (Q !== R) Q.doors = (Q.doors || []).filter(d => { const t = resolve0(I, d.to); return !(t && t.id === R.id); }); }); R.doors = [];
  I.buildings.forEach(B => { B.stairs = (B.stairs || []).filter(S => !(S.rooms || []).includes(R.id)); }); return I; })();
T.neg('a room whose doors are taken away is unreached', none('reach'), cutOff, clean);
/* a ground-storey room shrunk to 30% of its depth */
const shrunk = (() => { if (!clean) return null; const I = clone(clean), B = I.buildings[0], R = I.rooms.find(R => B.rooms.some(r => r.id === R.id) && Math.abs(R.y - B.floors[0].y) < 0.35); if (!R) return null;
  const [x0, x1, z0, z1] = bbox(R.poly), w = x1 - x0, d = z1 - z0;
  R.poly = w >= d ? [[x0, z0], [x0 + w * 0.3, z0], [x0 + w * 0.3, z1], [x0, z1]] : [[x0, z0], [x1, z0], [x1, z0 + d * 0.3], [x0, z0 + d * 0.3]]; return I; })();
T.neg('a room shrunk to 30% leaves floor no room claims', none('floor'), shrunk, clean);
T.done();
