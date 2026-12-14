#!/usr/bin/env node
/* tools/modhouse/export_drawlists.js: a kit's modular houses as draw-list packs for Godot (core/modhouse/70-modhouse-drawlist.js;
   PROPOSALS.md P7). Writes, for the kit's menu of houses, each house's pack: its primitives, its walls as runs (a kit with a shell
   adapter), its doors, its planned rooms, its bill of goods and every edit the rules allow, so godot/krator/modhouse/kmod_draw.gd
   draws any of them, edited, with no JS. And an expect file: apply()'s output for a few edit lists, which
   godot/tests/kmod_draw_test.gd checks its GDScript twin against.

     node tools/modhouse/export_drawlists.js --kit yuni [--per 8] [--out godot/data/modhouse]
     node tools/modhouse/export_drawlists.js --kit kimr [--per 2]     a captured kit (tools/modhouse/captured.json)
     node tools/modhouse/export_drawlists.js --kit all                every kit: yuni and every captured kit
     --check N   after packing, draw N sampled pairs of edits (not refused as a clash) for real and compare them with apply()
     --budget N  a captured kit: the pairs drawn a house to find the ones that do not compose (default 3000, or captured.json's)

   Two kinds of kit:
     an adapter file, tools/modhouse/adapters/<kit>.js, whose drawer runs on the recording frame (Yuni: the walls as runs, the
       interior planned, every pair of edits composing)
     a captured kit, a row of tools/modhouse/captured.json: its real def run through its sealed bundle (tools/modhouse/
       kit_capture.js), every shape kept as a 'g' primitive on the pack's geometry library (pack.lib). Its walls are shapes, so
       two edits that take away the same shape are refused together (the pack's clash list)

   Committed output: godot/data/modhouse/<kit>.json (a captured kit's <kit>.json.gz) and <kit>.expect.json (deterministic). */
'use strict';
const path = require('path'), fs = require('fs'), zlib = require('zlib');
const ROOT = path.join(__dirname, '..', '..');
const arg = (k, d) => { const i = process.argv.indexOf('--' + k); return i > 0 ? process.argv[i + 1] : d; };
const CAPTURED = JSON.parse(fs.readFileSync(path.join(__dirname, 'captured.json'), 'utf8')).kits;
const kitArg = arg('kit', 'yuni'), outDir = path.resolve(ROOT, arg('out', 'godot/data/modhouse')), check = +arg('check', 0);
const kits = kitArg === 'all' ? ['yuni'].concat(Object.keys(CAPTURED)) : kitArg.split(',');

function exportKit(kit) {
  const t0 = Date.now();
  const file = path.join(__dirname, 'adapters', kit + '.js');
  let A;
  if (fs.existsSync(file)) A = require(file);
  else if (CAPTURED[kit]) A = require('./kit_capture.js').adapter(Object.assign({ kit }, CAPTURED[kit]));
  else throw new Error('no adapter for ' + kit + ' (tools/modhouse/adapters/' + kit + '.js or a row of captured.json)');
  if (A.useInteriors) A.useInteriors();
  const DL = A.DL, E = A.E, KMH = globalThis.KMODHOUSE;
  const per = +arg('per', A.captured ? (CAPTURED[kit].per || 1) : A.per || 8);
  const BASE = A.seedBase || { poor: 590101, middle: 590201, rich: 590301 };
  const menu = A.menu ? A.menu(per) : [].concat(...A.wealths.map(wealth => Array.from({ length: per }, (_, v) => ({ wealth, v, id: (A.defPrefix || 'yu_mod_') + wealth + '#' + v }))));
  const houses = [], expect = [], checks = { pairs: 0, same: 0, off: [] };
  for (const m of menu) {
    const v = m.v, H = A.house ? A.house(m) : E.house({ wealth: m.wealth, seed: KMH.seedFor(BASE[m.wealth], v, 0), id: m.id }), id = H._menu || H.id, P = DL.pack(E, H, A);
    P.id = id;
    if (Object.keys(P.unsupported).length) throw new Error(id + ': the drawer used shapes the frame cannot keep: ' + JSON.stringify(P.unsupported));
    if (m.def) P.def = m.def;
    /* a captured kit's walls are shapes and its drawer may read two slots at once: every pair apply() would accept is drawn for
       real (up to --budget a house, else an even sample), and a pair that does not compose becomes a clash */
    if (!A.shell) P.pairs = exactPairs(A, E, DL, H, P, +arg('budget', (CAPTURED[kit] || {}).budget || A.budget || (A.captured ? 3000 : 400)));
    houses.push(P);
    if (v < 2) {   /* the GDScript twin's fixtures: one edit, two edits, a group and a style, and a refused one */
      const ids = Object.keys(P.alts), one = id => P.groups[id] ? { group: id, part: Object.keys(P.alts[id])[0] } : { slot: id, part: Object.keys(P.alts[id])[0] };
      const lists = [];
      if (ids.length) lists.push([one(ids[0])]);
      if (ids.length > 2) lists.push([one(ids[1]), one(ids[ids.length - 1])]);
      const ax = Object.keys(P.styleAlts).find(k => Object.values(P.styleAlts[k]).some(x => !x.whole));
      if (ax && ids.length) lists.push([one(ids[ids.length > 3 ? 3 : 0]), { style: ax, value: Object.keys(P.styleAlts[ax]).find(x => !P.styleAlts[ax][x].whole) }]);
      lists.push([{ slot: 'F.roof', part: 'no-such-part' }]);
      for (const edits of lists) { const G = DL.apply(P, edits);
        /* a captured kit's fixtures keep the count and the two ends of the primitive list (the whole list is megabytes) */
        const pr = A.captured ? { n: G.prims.length, head: G.prims.slice(0, 12), tail: G.prims.slice(-12) } : G.prims;
        expect.push({ house: id, edits, stale: G.stale.length, prims: pr, runs: G.runs, rooms: G.ix ? G.ix.rooms.length : 0, slots: G.slots }); }
    }
    if (check) checkPairs(A, E, DL, H, P, check, checks);
  }
  const pack = { kit, version: DL.version, frame: 'the lot centre on the ground, +z the front, metres', count: houses.length,
    note: 'made by tools/modhouse/export_drawlists.js from core/modhouse/70-modhouse-drawlist.js and ' + (A.captured ? 'tools/modhouse/kit_capture.js (captured.json: ' + kit + ')' : 'tools/modhouse/adapters/' + kit + '.js') + '; do not edit',
    houses };
  if (A.captured) { const used = new Set(); for (const P of houses) { const walk = L => { for (const p of L || []) if (p.g) used.add(p.g); };
      walk(P.prims); for (const s in P.alts) for (const q in P.alts[s]) walk(P.alts[s][q].add); for (const s in P.styleAlts) for (const q in P.styleAlts[s]) walk(P.styleAlts[s][q].add); }
    pack.lib = {}; for (const g of [...used].sort()) pack.lib[g] = A.lib[g]; }
  fs.mkdirSync(outDir, { recursive: true });
  const w = (f, o) => { const t = JSON.stringify(o); fs.writeFileSync(path.join(outDir, f), t + '\n', { encoding: 'utf8' }); return t.length; };
  /* a captured kit's pack is gzipped (Godot: PackedByteArray.decompress_dynamic, GZIP); node's gzip header carries no time */
  const wz = (f, o) => { const b = zlib.gzipSync(Buffer.from(JSON.stringify(o) + '\n', 'utf8'), { level: 9 }); fs.writeFileSync(path.join(outDir, f), b); return b.length; };
  const n1 = A.captured ? wz(kit + '.json.gz', pack) : w(kit + '.json', pack), n2 = w(kit + '.expect.json', { kit, cases: expect });
  const alts = houses.reduce((s, P) => s + Object.values(P.alts).reduce((q, a) => q + Object.keys(a).length, 0), 0);
  console.log(kit + ': ' + houses.length + ' houses, ' + alts + ' edits, ' + Math.round(n1 / 1024) + ' KB' + (A.captured ? ' gz' : '') + (pack.lib ? ' (' + Object.keys(pack.lib).length + ' shapes)' : '') +
    '; ' + expect.length + ' fixtures, ' + Math.round(n2 / 1024) + ' KB; ' + Math.round((Date.now() - t0) / 1000) + ' s' +
    (check ? '; pairs drawn ' + checks.pairs + ', exact ' + checks.same : ''));
  if (checks.off.length) { console.log('  NOT EXACT: ' + checks.off.slice(0, 6).join('; ')); process.exitCode = 1; }
}

function edPairs(P) {
  const ed = [];
  for (const id of Object.keys(P.alts).sort()) for (const part of Object.keys(P.alts[id])) ed.push({ id, e: P.groups[id] ? { group: id, part } : { slot: id, part }, key: id + '=' + part, slots: P.groups[id] || [id] });
  for (const ax of Object.keys(P.styleAlts).sort()) for (const v of Object.keys(P.styleAlts[ax])) if (!P.styleAlts[ax][v].whole) ed.push({ id: 'style:' + ax, e: { style: ax, value: v }, key: 'style:' + ax + '=' + v, slots: [] });
  const out = [];
  for (let i = 0; i < ed.length; i++) for (let j = i + 1; j < ed.length; j++) { const a = ed[i], b = ed[j];
    if (a.id === b.id || a.slots.some(x => b.slots.indexOf(x) >= 0)) continue; out.push([a, b]); }
  return out;
}
function editRec(E, H, x) { if (x.e.style != null) return E.edit(H, { style: x.e.style, value: x.e.value }); let N = H; for (const sl of x.slots) N = E.edit(N, { slot: sl, part: x.e.part }); return N; }
/* where an edit acts: the box round the shapes it takes away and the shapes it adds (a style acts everywhere) */
function primBox(p) {
  if (p.M) { const M = p.M, h = [0, 1, 2].map(r => (Math.abs(M[r * 4]) + Math.abs(M[r * 4 + 1]) + Math.abs(M[r * 4 + 2])) / 2), o = [M[3], M[7], M[11]];
    return [o[0] - h[0], o[1] - h[1], o[2] - h[2], o[0] + h[0], o[1] + h[1], o[2] + h[2]]; }
  const q = p.p || p.a || (p.v && p.v[0]) || [0, 0, 0], s = p.s || [1, 1, 1], r = Math.max(s[0], s[2], p.w || 0, p.r || 0) / 2 + .5;
  const b = p.b || q; return [Math.min(q[0], b[0]) - r, Math.min(q[1], b[1]), Math.min(q[2], b[2]) - r, Math.max(q[0], b[0]) + r, Math.max(q[1], b[1]) + (s[1] || 1), Math.max(q[2], b[2]) + r];
}
function altBoxes(P, x) {
  if (x.id.startsWith('style:')) return null;
  const A = P.alts[x.id][x.e.part];
  return A.del.map(i => primBox(P.prims[i])).concat(A.add.map(primBox));
}
/* two edits touch when a shape of one comes within m of a shape of the other (a style touches everything) */
function touch(a, b, m) {
  if (!a || !b) return true;
  for (const p of a) for (const q of b) if (p[0] - m <= q[3] && q[0] - m <= p[3] && p[1] - m <= q[4] && q[1] - m <= p[4] && p[2] - m <= q[5] && q[2] - m <= p[5]) return true;
  return false;
}
/* the pairs apply() accepts, drawn for real; a pair whose drawing differs from apply() becomes a clash. A drawer that reads two
   slots at once does so for the slots, whatever their parts, so: (1) every pair of TARGETS (two slots, a slot and a style) is
   drawn once, with the parts that change the most; (2) every pair of parts of a target pair found not to compose, every pair giving two slots the same part, then of
   every small target pair (at most 30 pairs of parts), smallest first; (3) what the
   budget leaves, the other pairs whose edits' shapes touch (within 0.5 m) first, then an even sample of the rest */
function exactPairs(A, E, DL, H, P, budget) {
  const all = edPairs(P).filter(([a, b]) => !DL.apply(P, [a.e, b.e]).stale.length);
  if (!(budget > 0)) return { total: all.length, drawn: 0, refused: 0 };
  const size = x => { if (x.id.startsWith('style:')) { const S = P.styleAlts[x.id.slice(6)][x.e.value]; return S.del.length + S.add.length + Object.keys(S.map || {}).length; }
    const Q = P.alts[x.id][x.e.part]; return Q.del.length + Q.add.length; };
  const done = new Set(), bad = new Set(); let drawn = 0, off = 0;
  const draw = pr => { const [a, b] = pr, k = a.key + ' ' + b.key; if (done.has(k)) return false; done.add(k);
    const G = DL.apply(P, [a.e, b.e]), D = DL.drawHouse(E, editRec(E, editRec(E, H, a), b), A), off2 = near(D.prims, G.prims); drawn++;
    if (off2) { off++; bad.add(a.id + ' ' + b.id); P.clash.push(a.id.startsWith('style:') ? b.key + ' ' + a.key : a.key + ' ' + b.key); return true; }
    return false; };
  const groups = new Map();
  for (const pr of all) { const g = pr[0].id + ' ' + pr[1].id; (groups.get(g) || groups.set(g, []).get(g)).push(pr); }
  let tp = 0;
  for (const [, L] of groups) { if (drawn >= budget) break; let best = L[0], bs = -1;
    for (const pr of L) { const z = size(pr[0]) + size(pr[1]); if (z > bs) { bs = z; best = pr; } } draw(best); tp++; }
  for (const g of [...bad]) for (const pr of groups.get(g)) { if (drawn >= budget) break; draw(pr); }
  /* the same part in two slots (a balcony on two walls): a drawer's "only one" rule reads it */
  for (const [, L] of groups) for (const pr of L) { if (drawn >= budget) break; if (pr[0].e.part != null && pr[0].e.part === pr[1].e.part) draw(pr); }
  for (const [, L] of [...groups].sort((x, y) => x[1].length - y[1].length)) { if (L.length > 30 || drawn >= budget) break; for (const pr of L) { if (drawn >= budget) break; draw(pr); } }
  const box = new Map(), bx = x => { if (!box.has(x.key)) box.set(x.key, altBoxes(P, x)); return box.get(x.key); };
  const rest = all.filter(([a, b]) => !done.has(a.key + ' ' + b.key)), close = [], far = [];
  if (drawn < budget) for (const pr of rest) (touch(bx(pr[0]), bx(pr[1]), .5) ? close : far).push(pr);
  for (const pr of close) { if (drawn >= budget) break; draw(pr); }
  const left = budget - drawn;
  if (left > 0 && far.length) { const step = far.length > left ? far.length / left : 1; for (let q = 0; q < far.length && drawn < budget; q += step) draw(far[Math.floor(q)]); }
  return { total: all.length, targets: groups.size, targetsDrawn: tp, drawn, refused: off };
}

/* draw n pairs of edits apply() accepts for real, and compare (as a multiset of primitives) */
/* drawn against apply(): a kit that transforms a cached geometry in place drifts in float32 from draw to draw (Fellgangs: a box's
   extent 1.0597 then 1.0598 m after forty draws), so a drawing and apply() are compared at 1 cm and the same look, the shape's
   library id left out */
function near(D, G) { const k = p => { const q = {}; for (const x of Object.keys(p).sort()) if (x !== 'g') q[x] = x === 'M' ? p.M.map(v => Math.round(v * 100)) : p[x]; return JSON.stringify(q); };
  const pool = new Map(); for (const p of D) { const kk = k(p); pool.set(kk, (pool.get(kk) || 0) + 1); }
  let off = 0; for (const p of G) { const kk = k(p), c = pool.get(kk) || 0; if (c) pool.set(kk, c - 1); else off++; }
  for (const c of pool.values()) off += c; return off; }

function checkPairs(A, E, DL, H, P, n, out) {
  const ids = Object.keys(P.alts).sort(), pairs = [];
  for (let i = 0; i < ids.length; i++) for (let j = i + 1; j < ids.length; j++) for (const pa of Object.keys(P.alts[ids[i]])) for (const pb of Object.keys(P.alts[ids[j]])) pairs.push([ids[i], pa, ids[j], pb]);
  const step = Math.max(1, Math.floor(pairs.length / n));
  for (let q = 0; q < pairs.length && out.pairs < 1e9; q += step) {
    const [a, pa, b, pb] = pairs[q], ea = P.groups[a] ? { group: a, part: pa } : { slot: a, part: pa }, eb = P.groups[b] ? { group: b, part: pb } : { slot: b, part: pb };
    const G = DL.apply(P, [ea, eb]); if (G.stale.length) continue;
    let N = H; for (const sl of (P.groups[a] || [a])) N = E.edit(N, { slot: sl, part: pa }); for (const sl of (P.groups[b] || [b])) N = E.edit(N, { slot: sl, part: pb });
    const D = DL.drawHouse(E, N, A), off = near(D.prims, G.prims);
    out.pairs++; if (!off) out.same++; else out.off.push(P.id + ' ' + a + '=' + pa + ' + ' + b + '=' + pb + ' (' + off + ' shapes)');
  }
}

/* the index Godot's tests and builder read: every kit with a pack in the folder */
function writeIndex() {
  const ks = fs.readdirSync(outDir).filter(f => /\.json(\.gz)?$/.test(f) && !/\.expect\.json$|^index\.json$|^builder\.|^furniture\./.test(f))
    .map(f => f.replace(/\.json(\.gz)?$/, '')).sort();
  fs.writeFileSync(path.join(outDir, 'index.json'), JSON.stringify({ note: 'the modular kits drawn natively (tools/modhouse/export_drawlists.js); do not edit', kits: ks }) + '\n', 'utf8');
}
for (const k of kits) exportKit(k);
writeIndex();
