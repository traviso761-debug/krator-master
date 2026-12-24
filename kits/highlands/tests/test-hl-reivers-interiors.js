#!/usr/bin/env node
/* kits/highlands/tests/test-hl-reivers-interiors.js: the Red-Chalk Reivers' rooms (kits/highlands/PLAN-REIVERS.md, R4). Every
   RVMOD house's interior (88p interior(): a room per cell storey, the inner faces of the walls 88q draws) over N seeds a
   wealth (default 300, through the stages and roles in turn; the first 100 furnished; a shattered house has none): instantiated by kits/interiors, every door within 0.35 m of its room's outline and leading to a room or
   the street, every room reached from the street, every door the record plans also cut by the planner (88q), and furnished
   through the master catalog (as the page furnishes: IX.catalogAdapter) to the residence rule (a bed, a food container and an
   item container). T.neg: a door moved off its outline, a room cut off, a planned door left uncut. */
'use strict';
const fs = require('fs'), vm = require('vm'), path = require('path'), cp = require('child_process');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..'), N = +process.argv[2] || 300;
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.NBHULK = require(path.join(ROOT, 'kits', 'north-basin', 'src', '40-nb-hulk-record.js'));
const M = global.RVMOD = require(path.join(__dirname, '..', 'extra', '88p-hl-rv-mod-record.js'));
const PL = require(path.join(__dirname, '..', 'extra', '88q-hl-rv-mod-plan.js'));

/* the catalog and the interiors in one context (kits/interiors/tests/test-furnish-floor.js) */
const AT = require(path.join(ROOT, 'core', 'catalog', 'catalog-files.js'));
const ctx2d = new Proxy({}, { get: (t, k) => {
  if (k === 'measureText') return () => ({ width: 10 });
  if (k === 'createLinearGradient' || k === 'createRadialGradient' || k === 'createPattern') return () => ({ addColorStop() {} });
  if (k === 'getImageData') return () => ({ data: new Uint8ClampedArray(4) });
  return typeof k === 'string' ? () => {} : undefined;
}, set: () => true });
const g = { console: { log() {}, warn() {}, error() {} } };
for (const k of Object.getOwnPropertyNames(globalThis)) if (!(k in g)) g[k] = globalThis[k];
g.self = g; g.window = g; g.globalThis = g;
g.document = { createElement: () => ({ width: 0, height: 0, style: {}, getContext: () => ctx2d, addEventListener() {} }) };
vm.createContext(g);
vm.runInContext(fs.readFileSync(path.join(ROOT, 'kits', 'catalog', 'three.min.js'), 'utf8'), g);
const cultures = fs.readdirSync(path.join(ROOT, 'kits', 'catalog')).filter(f => /^krator-master-furniture-.*\.js$/.test(f)).sort();
const files = ['krator-furniture-core.js', 'krator-symbols.js', 'krator-furniture-kit.js', 'krator-master-furniture.js'].concat(cultures, ['krator-furniture-runtime.js']);
vm.runInContext('var scene = { add() {}, remove() {} };\n' + files.map(f => fs.readFileSync(AT(f), 'utf8')).join('\n;\n'), g);
const js = cp.execFileSync('python3', ['-c', 'import sys; sys.path.insert(0, sys.argv[1]); import kit_bundle; sys.stdout.buffer.write(kit_bundle.bundle(None).encode("utf-8"))', path.join(ROOT, 'kits', 'interiors')],
  { encoding: 'utf8', maxBuffer: 256 << 20, stdio: ['ignore', 'pipe', 'inherit'] });
vm.runInContext(js + ';globalThis.KratorInteriors = KratorInteriors;', g);
vm.runInContext(fs.readFileSync(path.join(ROOT, 'kits', 'interiors', 'adapters', 'catalog-adapter.js'), 'utf8'), g);
const IX = g.KratorInteriors, cat = IX.catalogAdapter();

/* ---- the record checks (tests/test-asbuilt-records.js's, on explicit rooms) */
function distOutline(P, x, z) { let m = 1e9; for (let i = 0; i < P.length; i++) { const a = P[i], b = P[(i + 1) % P.length], dx = b[0] - a[0], dz = b[1] - a[1], L = dx * dx + dz * dz;
  const t = L ? Math.max(0, Math.min(1, ((x - a[0]) * dx + (z - a[1]) * dz) / L)) : 0; m = Math.min(m, Math.hypot(x - a[0] - t * dx, z - a[1] - t * dz)); } return m; }
function problems(item) {
  const F = [], rooms = item.rooms, byId = {}, adj = {}, starts = [];
  for (const R of rooms) { byId[R.id] = R; adj[R.id] = new Set(); }
  for (const R of rooms) for (const d of R.doors) {
    const off = distOutline(R.poly, d.at[0], d.at[1]); if (off > 0.35) F.push(R.id + ': door ' + d.id + ' ' + off.toFixed(2) + ' m off its outline');
    if (d.to === 'street') starts.push(R.id); else { const o = byId[String(d.to).slice(1)]; if (!o) F.push(R.id + ': door to nowhere'); else { adj[R.id].add(o.id); adj[o.id].add(R.id); } }
  }
  const lad = R => R.fixtures.filter(f => f.kind === 'ladder');
  for (const A of rooms) for (const B of rooms) if (A !== B && lad(A).length && lad(B).length && Math.hypot(lad(A)[0].x - lad(B)[0].x, lad(A)[0].z - lad(B)[0].z) < 1 && Math.abs(A.y - B.y) < A.h + 1.5) adj[A.id].add(B.id);
  if (!starts.length) F.push('no way out');
  const seen = new Set(starts), q = [...starts];
  while (q.length) for (const m of adj[q.pop()]) if (!seen.has(m)) { seen.add(m); q.push(m); }
  for (const R of rooms) if (!seen.has(R.id)) F.push(R.id + ' (' + R.kind + ') unreached');
  for (const R of rooms) { const xs = R.poly.map(p => p[0]), zs = R.poly.map(p => p[1]); const w = Math.max(...xs) - Math.min(...xs), d = Math.max(...zs) - Math.min(...zs);
    if (w < 1.6 || d < 1.6) F.push(R.id + ' only ' + w.toFixed(2) + ' x ' + d.toFixed(2) + ' m'); }
  return F;
}
/* every planned door is cut by the planner (88q reports its cuts) */
const uncut = (item, plan) => { const ids = new Set(plan.cuts); const out = []; for (const R of item.rooms) for (const d of R.doors) if (!ids.has(d.id)) out.push(R.id + ':' + d.id); return out; };

const fails = [], furnFails = [], uncutL = [], kinds = {};
let houses = 0, rooms = 0, pieces = 0;
for (const wealth of ['poor', 'middle', 'rich']) for (let i = 0; i < N; i++) {
  const stage = M.STAGES[i % 4], role = M.ROLES[(i >> 2) % 3];   /* the four stages with rooms; the shattered have none */
  const H = M.house({ wealth, stage, role, seed: KMODHOUSE.seedFor(51201, ['poor', 'middle', 'rich'].indexOf(wealth), i) }), it = H.interior;
  if (!it) { fails.push(H.wealth + '#' + i + ' ' + stage + ': no interior'); continue; }
  houses++; rooms += it.rooms.length;
  const P = problems(it); if (P.length && fails.length < 12) fails.push(H.wealth + '#' + i + ' ' + H.frame.kind + ': ' + P.slice(0, 3).join('; '));
  const U = uncut(it, PL.plan(H)); if (U.length && uncutL.length < 12) uncutL.push(H.wealth + '#' + i + ': ' + U.join(', '));
  if (i >= 100) continue;   /* furnishing is slow: the first 100 a wealth */
  const inst = IX.sets.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0 });
  let plans = {}, res = { fails: [] }, seed = 0;
  for (let att = 0; att < 3; att++) { plans = {}; inst.rooms.forEach(R => { plans[R.id] = IX.furnishRoom(R, cat, { seed }); }); res = IX.sets.auditResidence(inst, plans); if (!res.fails.length) break; seed += 101; }
  for (const R of inst.rooms) { const n = plans[R.id].placements.length; pieces += n; kinds[R.kind] = (kinds[R.kind] || 0) + n; }
  if (it.residence !== false && res.fails.length && furnFails.length < 12) furnFails.push(H.wealth + '#' + i + ' ' + H.frame.kind + ': ' + res.fails.join('; '));
}
console.log('  ' + houses + ' houses, ' + rooms + ' rooms; furnished ' + pieces + ' pieces ' + JSON.stringify(kinds));
T.ok('every door on its room\'s outline, every room reached from the street and big enough to furnish', fails.length === 0, fails.join('\n'));
T.ok('every door the record plans is cut by the planner', uncutL.length === 0, uncutL.join('\n'));
T.ok('every house lived in furnished to the residence rule (a bed, food and item containers; the ransom bastle holds captives, not a household)', furnFails.length === 0, furnFails.join('\n'));
T.ok('a shattered house has no rooms to furnish', M.house({ wealth: 'middle', stage: 'shattered', seed: 11 }).interior === null);
const H0 = M.house({ wealth: 'middle', stage: 'established', role: 'officer', seed: 11 }), clean = H0.interior;
const off = JSON.parse(JSON.stringify(clean)); off.rooms[0].doors[0].at[1] -= 1;
T.neg('a door moved 1 m off its outline is caught', it => problems(it).length === 0, off, clean);
const cutOff = JSON.parse(JSON.stringify(clean)); cutOff.rooms[1].doors = []; cutOff.rooms.forEach(R => { R.doors = R.doors.filter(d => d.to !== '.' + cutOff.rooms[1].id); });
T.neg('a room cut off from the street is caught', it => problems(it).length === 0, cutOff, clean);
const P0 = PL.plan(H0), door0 = clean.rooms[0].doors[0].id, lessCut = Object.assign({}, P0, { cuts: P0.cuts.filter(c => c !== door0) });
T.neg('a planned door left uncut is caught', p => uncut(clean, p).length === 0, lessCut, P0);
T.done();
