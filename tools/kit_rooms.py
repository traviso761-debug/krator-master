#!/usr/bin/env python3
"""A kit's rooms for Godot: every item of the named interior sets (kits/interiors/sets/<set>.js) instantiated at the
origin in its building's frame, as the hollow kit packs are built (kits/xanadu/kit_bundle.py hollow=True: 69e's plan drawer
makes the same call, seed 0, prefix 'local.'), and written as plain records:

    python tools/kit_rooms.py xanadu qiblai --out godot/data/xanadu/rooms/xanadu-rooms.json \
        --pack godot/data/erewhon/kits/xanadu.glb --pack godot/data/qiblai/kits/qiblai.glb --xa-mod 24

--mod-record JSON (repeatable) adds any kit's modular seed menu the same way (core/modhouse/PROPOSALS.md P3): the json names the
record's files and global, n, and each def's wealth and seed base (kits/qiblai/mod-record.json is the worked example).

--xa-mod N adds the Xanadu modular houses' seed menu (settlements/xanadu/PLAN-MODULAR-CITIES.md MC9): an item a menu entry,
keyed "xa_mod_<wealth>#<v>" as the pack's prototypes are, which XaRooms.item(key, v) looks up first, and the option entries
kits/xanadu/mod-menu.json lists ("xa_mod_<wealth>~<tag>#<v>", option_n of each).

    {"sets": [...], "packs": [...], "items": {key: {
        "hollow": true when every room is open in the pack that holds the key (--pack: probe_pack below),
        "rooms":  [{id, kind, level, y, h, box: [x0, z0, x1, z1], open, doors: [{id, at: [x, z], w, h, to, n: [nx, nz]}]}],
        "walk":   {"blocks": [[x0, x1, z0, z1, y0, y1]],      the walls, gapped at their doors (merged runs)
                   "floors": [{"pts": [[x, z]], "y": y}],     each storey's floor less its stairwells
                   "strips": [{"a": [x, z, y], "b": [x, z, y], "w": w}]},   stairs and entry flights
        "elevated": [body id]}}}

The walk records are kits/interiors' IX.walk.register (src/49b-walk.js) with the walls' 0.3 m blocks merged into runs. A
skipped item (an open piece, the citadel's) is left out. Node runs the interiors core (engine-neutral: no three.js)."""
import argparse
import json
import os
import re
import subprocess
import sys
import tempfile

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(ROOT, 'kits', 'interiors'))
import kit_bundle  # noqa: E402

# the modular record's files, in load order (88p and 88ob read KRAND and KMODHOUSE as globals)
XA_MOD_FILES = [
    'core/rand/08-core-rand.js',
    'core/modhouse/10-core-modhouse.js',
    'kits/xanadu/extra/88p-xa-mod-record.js',
    'kits/xanadu/extra/88ob-xat-record.js',
]

EXTRA_SET_FILES = [
    'core/rand/08-core-rand.js',
    'kits/xanadu/src/80f-xa-fort-data.js',
    'settlements/thalaba/src/89t2-tb-interiors.js',
]

RUNNER = r'''
const fs = require('fs'), vm = require('vm');
const ctx = { console, Math, JSON, Object, Array, Number, String, Map, Set };
ctx.window = ctx; ctx.globalThis = ctx;
vm.createContext(ctx);
vm.runInContext(fs.readFileSync(process.argv[2], 'utf8') + '\n;this.KratorInteriors=KratorInteriors;', ctx);
const IX = ctx.KratorInteriors, sets = JSON.parse(process.argv[3]);
const r3 = (v) => Math.round(v * 1000) / 1000;
const segD = (p, a, b) => {
  const dx = b[0] - a[0], dz = b[1] - a[1], L2 = dx * dx + dz * dz;
  const t = L2 ? Math.max(0, Math.min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / L2)) : 0;
  return Math.hypot(p[0] - a[0] - dx * t, p[1] - a[1] - dz * t);
};
// carve an exterior exit doorway [at[0], at[1]], width w, floor ey..ey+eh out of merged wall blocks
function carveDoorGap(blocks, at, w, ey, eh) {
  const out = [], hw = w * 0.5 + 0.04, pad = 0.48;
  for (const b of blocks) {
    const [x0, x1, z0, z1, y0, y1] = b;
    if (y1 <= ey + 0.02 || y0 >= ey + eh - 0.02) { out.push(b); continue; }
    const alongX = (x1 - x0) >= (z1 - z0);
    if (alongX) {
      if (at[1] < z0 - pad || at[1] > z1 + pad || at[0] + hw <= x0 + 0.02 || at[0] - hw >= x1 - 0.02) { out.push(b); continue; }
      if (at[0] - hw > x0 + 0.03) out.push([x0, r3(at[0] - hw), z0, z1, y0, y1]);
      if (x1 > at[0] + hw + 0.03) out.push([r3(at[0] + hw), x1, z0, z1, y0, y1]);
      if (y1 > ey + eh + 0.03) out.push([r3(Math.max(x0, at[0] - hw)), r3(Math.min(x1, at[0] + hw)), z0, z1, r3(ey + eh), y1]);
    } else {
      if (at[0] < x0 - pad || at[0] > x1 + pad || at[1] + hw <= z0 + 0.02 || at[1] - hw >= z1 - 0.02) { out.push(b); continue; }
      if (at[1] - hw > z0 + 0.03) out.push([x0, x1, z0, r3(at[1] - hw), y0, y1]);
      if (z1 > at[1] + hw + 0.03) out.push([x0, x1, r3(at[1] + hw), z1, y0, y1]);
      if (y1 > ey + eh + 0.03) out.push([x0, x1, r3(Math.max(z0, at[1] - hw)), r3(Math.min(z1, at[1] + hw)), r3(ey + eh), y1]);
    }
  }
  return out;
}
function rectPts(x0, x1, z0, z1) {
  return [[r3(x0), r3(z0)], [r3(x1), r3(z0)], [r3(x1), r3(z1)], [r3(x0), r3(z1)]];
}
function atlExtraWalk(H) {
  const F = H.frame, S = ctx.XATMOD.STAIR, g = -F.drop, cx = F.cx, cz = F.cz, W = F.W, zb = cz - F.D / 2, xW = cx - W / 2, xE = cx + W / 2;
  const ST = []; let y = g + F.plinth;
  for (let i = 0; i < F.storeys; i++) {
    const sb = (F.kind === 'step' && i === F.storeys - 1) ? F.setback : 0;
    ST.push({ y, h: F.hs[i], cx, cz: cz - sb / 2, w: W, d: F.D - sb });
    y += F.hs[i];
  }
  const T = ST[ST.length - 1], rf = H.slots['F.roof'], Dy = T.y + T.h + ((rf === 'terrace' || rf === 'half') ? 0.23 : 0.20);
  const floors = [], strips = [], blocks = [], exits = [];
  // front door threshold / +cellar stone stoop
  const db = H.style.doorBay, bw = W / F.bays, dx = cx - W / 2 + bw * (db + 0.5);
  if (F.cellar) {
    const st1 = ST[1], fz = st1.cz + st1.d / 2, rise = st1.y - g, ld = 0.84, lw = Math.min(1.7, bw - 0.1);
    const dir = dx > cx ? -1 : 1, maxRun = Math.max(1.1, (cx + dir * W / 2 - (dx + dir * lw / 2)) * dir - 0.06);
    const ns = Math.max(5, Math.ceil(rise / 0.185)), tr = Math.min(0.25, maxRun / ns);
    floors.push({ pts: rectPts(dx - lw / 2, dx + lw / 2, fz - 0.2, fz + ld), y: r3(st1.y) });
    strips.push({ a: [r3(dx + dir * (lw / 2 + ns * tr)), r3(fz + ld * 0.5), r3(g)], b: [r3(dx + dir * lw / 2), r3(fz + ld * 0.5), r3(st1.y)], w: r3(ld) });
  } else if (F.plinth >= 0.12) {
    const st0 = ST[0], fz = st0.cz + st0.d / 2;
    strips.push({ a: [r3(dx), r3(fz + F.steps * 0.3 + 0.1), r3(g)], b: [r3(dx), r3(fz - 0.15), r3(st0.y)], w: 1.5 });
  }
  // stepped house front terrace deck
  if (F.kind === 'step' && ST.length >= 2) {
    const sPrev = ST[ST.length - 2], ty = sPrev.y + sPrev.h;
    floors.push({ pts: rectPts(cx - W / 2 + 0.15, cx + W / 2 - 0.15, T.cz + T.d / 2 - 0.15, sPrev.cz + sPrev.d / 2), y: r3(ty) });
  }
  // front upper balconies & balcony doors
  for (const s of (H.style.balStoreys || [])) {
    const st = ST[s]; if (!st) continue;
    const over = (ctx.XATMOD.PARTS[H.slots['F.bal.' + s]] || {}).over || 0.9, fz = st.cz + st.d / 2;
    floors.push({ pts: rectPts(cx - W / 2 + 0.15, cx + W / 2 - 0.15, fz - 0.2, fz + over), y: r3(st.y) });
    for (let b = 0; b < F.bays; b++) {
      if (H.slots['F.' + s + '.' + b] === 'bdoor') exits.push({ at: [r3(cx - W / 2 + bw * (b + 0.5)), r3(fz)], w: 0.9, y: r3(st.y), h: 2.15 });
    }
  }
  // timber back porch, switchback roof stair & walked roof terrace
  if (F.stair) {
    const t = S.tread, n = ctx.XATMOD.stairN(H).n, xs = Math.max(xW + S.landing, xE - S.landing - n * t), xe = xs + n * t;
    const zA = zb - 0.05 - S.lane / 2, zW = zb - 0.1 - S.lane, zB = zb - 0.15 - S.lane * 1.5, zO = zb - 0.15 - 2 * S.lane;
    const y0 = ST[F.nd].y, gb = F.nd ? y0 : g, nf = Math.max(0, Math.ceil((y0 - gb) / S.riser - 1e-9)), xp = (xW + xs) / 2;
    if (!nf) {
      floors.push({ pts: rectPts(xW, xs, zO, zb + 0.2), y: r3(y0) });
    } else {
      const zStepEnd = Math.min(zb - 0.25, zO + nf * t);
      strips.push({ a: [r3(xp), r3(zO), r3(gb)], b: [r3(xp), r3(zStepEnd), r3(y0)], w: r3(Math.max(0.8, xs - xW)) });
      floors.push({ pts: rectPts(xW, xs, zStepEnd - 0.05, zb + 0.2), y: r3(y0) });
    }
    for (let s = F.nd; s < F.storeys; s++) {
      const ya = ST[s].y, yb = s < F.storeys - 1 ? ST[s + 1].y : Dy, ym = ya + (yb - ya) / 2;
      strips.push({ a: [r3(xs), r3(zA), r3(ya)], b: [r3(xe), r3(zA), r3(ym)], w: r3(S.lane) });
      floors.push({ pts: rectPts(xe - 0.06, xE, zO, zb + 0.05), y: r3(ym) });
      strips.push({ a: [r3(xe), r3(zB), r3(ym)], b: [r3(xs), r3(zB), r3(yb)], w: r3(S.lane) });
      floors.push({ pts: rectPts(xW, xs + 0.06, zO, zb + 0.25), y: r3(yb) });
      // outer porch guardrail colliders so walkers cannot slip off elevated landings
      blocks.push([r3(xe), r3(xE), r3(zO - 0.04), r3(zO + 0.06), r3(ym), r3(ym + 1.0)]);
      blocks.push([r3(xE - 0.06), r3(xE + 0.04), r3(zO), r3(zb), r3(ym), r3(ym + 1.0)]);
      blocks.push([r3(xW), r3(xs), r3(zO - 0.04), r3(zO + 0.06), r3(yb), r3(yb + 1.0)]);
      blocks.push([r3(xW - 0.04), r3(xW + 0.06), r3(zO), r3(zb), r3(yb), r3(yb + 1.0)]);
      if (s === F.storeys - 1) blocks.push([r3(xs - 0.06), r3(xs + 0.04), r3(zW), r3(zb), r3(yb), r3(yb + 1.0)]);
    }
    // walked roof deck + roof parapet colliders (with 1.0 m entry gap at west back corner [xW, xW + 1.0])
    const rx0 = T.cx - T.w / 2, rx1 = T.cx + T.w / 2, rz0 = T.cz - T.d / 2, rz1 = T.cz + T.d / 2;
    floors.push({ pts: rectPts(rx0, rx1, rz0 - 0.1, rz1), y: r3(Dy) });
    blocks.push([r3(rx0), r3(rx1), r3(rz1 - 0.16), r3(rz1), r3(Dy), r3(Dy + 0.95)]);
    if (rx1 > rx0 + 1.05) blocks.push([r3(rx0 + 1.05), r3(rx1), r3(rz0), r3(rz0 + 0.16), r3(Dy), r3(Dy + 0.95)]);
    blocks.push([r3(rx0), r3(rx0 + 0.16), r3(rz0), r3(rz1), r3(Dy), r3(Dy + 0.95)]);
    blocks.push([r3(rx1 - 0.16), r3(rx1), r3(rz0), r3(rz1), r3(Dy), r3(Dy + 0.95)]);
  }
  return { floors, strips, blocks, exits };
}
// the walls' small blocks merged into runs: same height band and the same cross-section, touching along the run
function merge(B) {
  const pass = (list, a0, a1, b0, b1) => {
    const g = new Map();
    for (const b of list) { const k = [b[a0], b[a1], b[4], b[5]].map(r3).join(','); (g.get(k) || g.set(k, []).get(k)).push(b.slice()); }
    const out = [];
    for (const L of g.values()) {
      L.sort((p, q) => p[b0] - q[b0]);
      let cur = L[0];
      for (let i = 1; i < L.length; i++) { const n = L[i]; if (n[b0] <= cur[b1] + 0.02) cur[b1] = Math.max(cur[b1], n[b1]); else { out.push(cur); cur = n; } }
      out.push(cur);
    }
    return out;
  };
  return pass(pass(B, 0, 1, 2, 3), 2, 3, 0, 1).map((b) => b.map(r3));
}
const out = { sets, items: {} };
const mod = JSON.parse(process.argv[4] || 'null'), todo = [];
// Synthesize xanadu-fort interior items from XFORT.plan (matching 80g-xa-fort.js xfIxItem) when XFORT is loaded
function registerFortSet() {
  if (!ctx.XFORT || IX.sets.byName['xanadu-fort']) return;
  const loc2 = (x, z, u, v, ry) => { const c = Math.cos(ry || 0), s = Math.sin(ry || 0); return [x + u * c + v * s, z - u * s + v * c]; };
  const batK = (w, h, d) => { const want = 1 - 2 * h * 0.088 / Math.min(w, d); return want > 0.94 ? 0.96 : want > 0.89 ? 0.92 : want > 0.83 ? 0.86 : 0.8; };
  const inset = (P, id, o) => {
    const w = r3(P[1] - P[0]), d = r3(P[3] - P[2]), cx = r3((P[0] + P[1]) / 2), cz = r3((P[2] + P[3]) / 2);
    const doors = (o.doors || []).map((D) => {
      const x = D.at[0], z = D.at[1], ex = Math.min(Math.abs(x - P[0]), Math.abs(x - P[1])), ez = Math.min(Math.abs(z - P[2]), Math.abs(z - P[3]));
      const outX = x < P[0] || x > P[1], outZ = z < P[2] || z > P[3], onX = outX && !outZ ? true : outZ && !outX ? false : ex < ez;
      const at = onX ? [x < cx ? P[0] : P[1], Math.max(P[2] + 0.6, Math.min(P[3] - 0.6, z))] : [Math.max(P[0] + 0.6, Math.min(P[1] - 0.6, x)), z < cz ? P[2] : P[3]];
      return Object.assign({}, D, { at: [r3(at[0]), r3(at[1])] });
    });
    return Object.assign({ id, poly: [[cx - w / 2, cz - d / 2], [cx + w / 2, cz - d / 2], [cx + w / 2, cz + d / 2], [cx - w / 2, cz + d / 2]].map((p) => [r3(p[0]), r3(p[1])]),
      y: o.y == null ? 0 : o.y, levels: o.hs.map((h) => ({ h })), wall: 0.45, roof: 'flat', doors, program: o.program, inset: true }, o.windows === false ? { windows: false } : {});
  };
  const stack = (cx, cz, w, d, hs, o) => { let ww = w, dd = d; hs.forEach((h) => { const k = batK(ww, h, dd); ww *= k; dd *= k; }); return inset([cx - ww / 2, cx + ww / 2, cz - dd / 2, cz + dd / 2], o.id, Object.assign({}, o, { hs })); };
  const RANGE = {
    barracks: (n) => n > 3 ? [['barracks', 'hall', 'kitchen', 'barracks'], ['barracks', 'barracks', 'store', 'barracks']] : [['barracks', 'hall', 'kitchen'], ['barracks', 'barracks', 'store']],
    'married-quarters': (n) => n > 3 ? [['living', 'kitchen', 'living', 'kitchen'], ['bedroom', 'bedroom', 'bedroom', 'bedroom']] : [['living', 'kitchen', 'living'], ['bedroom', 'bedroom', 'bedroom']],
    'merchant-house': () => [['shop', 'store', 'kitchen'], ['living', 'bedroom', 'study']],
    'ore-store': () => [['store', 'store'], ['store', 'study']],
    range: (n) => n > 3 ? [['barracks', 'hall', 'kitchen', 'barracks'], ['barracks', 'barracks', 'store', 'barracks']] : [['barracks', 'hall', 'kitchen'], ['barracks', 'barracks', 'store']],
    'stable-range': (n) => n > 3 ? [['stable', 'stable', 'store', 'stable'], ['barracks', 'barracks', 'barracks', 'barracks']] : [['stable', 'stable', 'store'], ['barracks', 'barracks', 'barracks']]
  };
  const SMALL = { 'assay-furnace': 'assay_furnace_hall', 'assay-weigh': 'assay_weighing_hall', smithy: 'smithy', 'wheel-house': 'shrine' };
  const mkItem = (P, key, name, skipKeep) => {
    const B = [];
    for (const b of P.buildings) {
      if (skipKeep && b.kind === 'keep') continue;
      const x = b.at[0], z = b.at[1], w = b.w, d = b.d, h = b.h, front = z > 0 ? -1 : 1, Y = ctx.XFORT.recY(P, b);
      if (Y) continue;
      if (b.kind === 'keep' && b.passage) continue;
      if (b.kind === 'keep') {
        const n = h >= 25 ? 5 : 3, hs = []; for (let i = 0; i < n; i++) hs.push(i ? 4.3 : 4.8);
        B.push(stack(x, z, w, d, hs, { id: b.id, y: 1.2, doors: [{ at: [x, z + d / 2], w: 1.8 }],
          program: n === 5 ? [['hall', 'guard', 'store'], ['war_room', 'armoury', 'study'], ['audience', 'study'], ['living', 'bedroom', 'kitchen'], ['signals', 'store']]
            : [['hall', 'guard', 'store'], ['war_room', 'armoury'], ['living', 'bedroom', 'kitchen']] }));
      } else if (RANGE[b.kind]) {
        const alongZ = d > w, L = alongZ ? d : w, D = alongZ ? w : d, ry = alongZ ? Math.PI / 2 : 0, face = alongZ ? (x > 0 ? -1 : 1) : (z > 0 ? -1 : 1), nd = Math.max(1, Math.round(L / 9)), doors = [];
        for (let i = 0; i < nd; i++) { const q = loc2(x, z, -L / 2 + L * (i + 0.5) / nd, face * (D / 2), ry); doors.push({ at: [r3(q[0]), r3(q[1])], w: 1.2 }); }
        B.push(stack(x, z, w, d, [3.3, 3.1], { id: b.id, y: 0.6, doors, program: RANGE[b.kind](Math.round(L / 8.5)) }));
      } else if (b.kind === 'strongroom') {
        B.push(stack(x, z, w * 0.96, d * 0.96, [h - 0.8], { id: b.id, y: 0.8, doors: [{ at: [x, z + front * d * 0.48], w: 1.2 }], program: ['strongroom'], windows: false }));
      } else if (b.kind === 'magazine') {
        B.push(stack(x, z, w, d, [h], { id: b.id, y: 0, doors: [{ at: [x, z + front * d / 2], w: 1.1 }], program: ['magazine'], windows: false }));
      } else if (SMALL[b.kind]) {
        B.push(stack(x, z, w, d, [h], { id: b.id, y: 0, doors: [{ at: [x, z + front * d / 2], w: 1.8 }], program: [SMALL[b.kind]] }));
      }
    }
    return B.length ? { key, name, culture: 'xanadu', wealth: 0.65, types: ['military', 'civic'], lot: [P.w + 12, P.d + 12], bodies: B } : { key, name, types: ['military'], skip: 'no hollow stacks' };
  };
  const Pw = ctx.XFORT.plan({ size: 'watch' }), Pm = ctx.XFORT.plan({ size: 'march' });
  IX.sets.add({ set: 'xanadu-fort', title: 'Xanadu: the forts (F4)', culture: 'xanadu', items: [
    mkItem(Pw, 'xa_fort_watch', 'Watch fort'),
    mkItem(Pw, 'xa_fort_beacon', 'Beacon fort', true),
    mkItem(Pm, 'xa_fort_march', 'Strongwall march fort')
  ] });
}
registerFortSet();
for (const sn of sets) {
  const S = IX.sets.byName[sn];
  if (!S) throw new Error('no interior set ' + sn);
  for (const it of S.items) todo.push([it.key, it, null]);
}
if (mod && mod.n > 0) {
  for (const f of mod.files) vm.runInContext(fs.readFileSync(f, 'utf8'), ctx, { filename: f });
  vm.runInContext('this.XMOD = XMOD; this.XATMOD = XATMOD; this.KMODHOUSE = KMODHOUSE;', ctx);
  const W = ['poor', 'middle', 'rich'];
  const runs = W.map((w) => ({ key: 'xa_mod_' + w, base: 'xa_mod_' + w, opts: {}, n: mod.n }))
    .concat(W.map((w) => ({ key: 'xa_atl_' + w, base: 'xa_atl_' + w, opts: {}, n: mod.n })))
    .concat(mod.options || []);
  for (const r of runs) {
    if (r.base.startsWith('xa_atl_')) {
      const w = r.base.slice(7);
      for (let v = 0; v < r.n; v++) {
        const H = ctx.XATMOD.forDef(w, v, r.opts);
        if (!H.interior) continue;
        const it = JSON.parse(JSON.stringify(H.interior));
        for (const B of it.bodies) B.y = r3(B.y - H.frame.drop);
        todo.push([r.key + '#' + v, it, H]);
      }
    } else if (r.base.startsWith('xa_mod_')) {
      const w = r.base.slice(7), wi = W.indexOf(w);
      for (let v = 0; v < r.n; v++) {
        const H = ctx.XMOD.house(Object.assign({}, r.opts, { wealth: w, seed: ctx.KMODHOUSE.seedFor(35201, wi, v), id: r.base + '#' + v }));
        if (!H.interior) throw new Error(r.key + '#' + v + ': no interior');
        todo.push([r.key + '#' + v, H.interior, null]);
      }
    }
  }
}
// any kit's modular record (--mod-record, core/modhouse/PROPOSALS.md P3): a def's menu entries <key>#v, the record's house for
// seed KMODHOUSE.seedFor(base, a, v), as the kit's drawer seeds them and KMODHOUSE.lotPick names them
// (KMODHOUSE.menuEntry, core/modhouse/30-modhouse-lot.js: a def's seed [base, a, b] with 'v', cycle, at and opts). A file two
// records share runs once; rec.fit: the drawer sets the record's fit hook to the planner, so the rooms are planned as it does
const ranFiles = new Set();
for (const R of (mod && mod.records) || []) {
  for (const f of R.files) { if (ranFiles.has(f)) continue; ranFiles.add(f); vm.runInContext(fs.readFileSync(f, 'utf8'), ctx, { filename: f }); }
  vm.runInContext('this.KMODHOUSE = KMODHOUSE; this.' + R.global + ' = ' + R.global + ';', ctx);
  const E = ctx[R.global];
  // fit: the drawer's fit hook (true: no warning or unreached room; 'dropped': no dropped room either); a plan that throws does not fit
  if (R.fit) E.setFit((it) => { try { return IX.sets.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' })
    .buildings.every((B) => { const Q = B.report || {}; return !(Q.warnings || []).length && !(Q.unreached || []).length && !(R.fit === 'dropped' && (Q.dropped || []).length); }); } catch (e) { return false; } });
  for (const key of Object.keys(R.defs).sort()) {
    const d = R.defs[key];
    for (let v = 0; v < (d.n || R.n); v++) {
      const H = E.house(ctx.KMODHOUSE.menuEntry(R, key, v));
      if (!H.interior) { if (R.rooms === false) continue; throw new Error(key + '#' + v + ': no interior'); }   // rooms: false, a kit whose houses have none
      todo.push([key + '#' + v, H.interior, null]);
    }
  }
}
// decompose a non-rectangular polygon into disjoint axis-aligned inscribed rectangles [[x0, z0, x1, z1], ...]
function polyIn(pt, poly) {
  let c = false;
  for (let i = 0, j = poly.length - 1; i < poly.length; j = i++) {
    const xi = poly[i][0], zi = poly[i][1], xj = poly[j][0], zj = poly[j][1];
    if (((zi > pt[1]) !== (zj > pt[1])) && (pt[0] < (xj - xi) * (pt[1] - zi) / (zj - zi) + xi)) c = !c;
  }
  return c;
}
function polyArea(poly) {
  let a = 0;
  for (let i = 0, j = poly.length - 1; i < poly.length; j = i++) a += (poly[j][0] + poly[i][0]) * (poly[j][1] - poly[i][1]);
  return Math.abs(a) * 0.5;
}
function polyRects(poly) {
  const xs = poly.map((p) => p[0]), zs = poly.map((p) => p[1]);
  const bx0 = Math.min(...xs), bx1 = Math.max(...xs), bz0 = Math.min(...zs), bz1 = Math.max(...zs);
  const bArea = Math.max(1e-6, (bx1 - bx0) * (bz1 - bz0));
  if (poly.length === 4 && polyArea(poly) >= 0.97 * bArea) return null;
  const uz = [...new Set(zs.map(r3))].sort((a, b) => a - b);
  const slices = [];
  for (let iz = 0; iz < uz.length - 1; iz++) {
    const z0 = uz[iz], z1 = uz[iz + 1];
    if (z1 - z0 < 0.25) continue;
    // conservative interior x-intervals across both z0+eps and z1-eps so sloped edges stay strictly inside poly
    const cutsAt = (zm) => {
      const xc = [];
      for (let i = 0, j = poly.length - 1; i < poly.length; j = i++) {
        const x1 = poly[j][0], y1 = poly[j][1], x2 = poly[i][0], y2 = poly[i][1];
        if ((y1 <= zm && y2 > zm) || (y2 <= zm && y1 > zm)) xc.push(x1 + (zm - y1) * (x2 - x1) / (y2 - y1));
      }
      xc.sort((a, b) => a - b);
      const iv = [];
      for (let k = 0; k + 1 < xc.length; k += 2) iv.push([xc[k], xc[k + 1]]);
      return iv;
    };
    const eps = Math.min(0.05, (z1 - z0) * 0.15);
    const ivA = cutsAt(z0 + eps), ivB = cutsAt(z1 - eps);
    for (const a of ivA) {
      for (const b of ivB) {
        const x0 = r3(Math.max(a[0], b[0])), x1 = r3(Math.min(a[1], b[1]));
        if (x1 - x0 >= 0.8 && polyIn([(x0 + x1) * 0.5, (z0 + z1) * 0.5], poly)) slices.push([x0, z0, x1, z1]);
      }
    }
  }
  slices.sort((p, q) => (p[0] - q[0]) || (p[2] - q[2]) || (p[1] - q[1]));
  const merged = [];
  for (const s of slices) {
    const prev = merged.length ? merged[merged.length - 1] : null;
    if (prev && Math.abs(prev[0] - s[0]) < 0.02 && Math.abs(prev[2] - s[2]) < 0.02 && Math.abs(prev[3] - s[1]) < 0.02) prev[3] = s[3];
    else merged.push(s);
  }
  return merged.length ? merged : null;
}
// Pleasure Dome (78-xa-palace.js + 78d-xa-dome-in.js): XPDOME.OZ = 1.35 shifts the GLB +1.35 on Z; adds stairs, piers, garden court & outer walls
function domeExtraWalk(dz) {
  const Y0 = 0.3, Y1 = 8.3, Y2 = 14.8, rise = Y1 - Y0, GW = 105, GD = 110, GS = 52.5, TAU = Math.PI * 2;
  const Z = (z) => r3(z + dz);
  const floors = [], strips = [], blocks = [];
  // Chahar Bagh garden paving & outer garden wall (gapped at 4.4 m south gate and north range)
  floors.push({ pts: rectPts(-20, 20, Z(0), Z(GS)), y: 0 });
  floors.push({ pts: rectPts(-GW / 2, GW / 2, Z(50), Z(GS)), y: 0 });
  for (const s of [-1, 1]) {
    const wx = s * (GW / 2 - 0.3);
    blocks.push([r3(wx - 0.3), r3(wx + 0.3), Z(-GD / 2), Z(GS), 0, 2.6]);
  }
  blocks.push([r3(-GW / 2), -2.2, Z(GS - 0.6), Z(GS), 0, 2.6]);
  blocks.push([2.2, r3(GW / 2), Z(GS - 0.6), Z(GS), 0, 2.6]);
  blocks.push([r3(-GW / 2), -20.3, Z(-GD / 2), Z(-GD / 2 + 0.6), 0, 2.6]);
  blocks.push([7.3, r3(GW / 2), Z(-GD / 2), Z(-GD / 2 + 0.6), 0, 2.6]);
  // threshold steps from ground (y=0) up to palace floor (y=0.3) at garden & North Door portals
  strips.push({ a: [0, Z(1.2), 0], b: [0, Z(-0.4), Y0], w: 4.2 });
  strips.push({ a: [0, Z(-58.0), 0], b: [0, Z(-56.5), Y0], w: 3.2 });
  strips.push({ a: [-18.8, Z(10), 0], b: [-20.4, Z(10), Y0], w: 1.6 });
  strips.push({ a: [-18.8, Z(41), 0], b: [-20.4, Z(41), Y0], w: 1.6 });
  strips.push({ a: [18.8, Z(9), 0], b: [20.4, Z(9), Y0], w: 2.4 });
  strips.push({ a: [18.8, Z(40), 0], b: [20.4, Z(40), Y0], w: 1.6 });
  // Hall of Feasts 1.6 m striped arcade piers & 4 corner planters
  const doneP = new Set();
  for (let i = 0; i <= 5; i++) {
    const t = -14 + i * 5.6;
    for (const [px, pz] of [[t, -34], [t, -6], [-14, -20 + t], [14, -20 + t]]) {
      const pk = px.toFixed(1) + ',' + pz.toFixed(1);
      if (doneP.has(pk)) continue;
      doneP.add(pk);
      blocks.push([r3(px - 0.8), r3(px + 0.8), Z(pz - 0.8), Z(pz + 0.8), Y0, 14.5]);
    }
  }
  for (const sx of [-1, 1]) for (const sz of [-1, 1]) {
    const px = sx * 10.6, pz = -20 + sz * 10.6;
    blocks.push([r3(px - 1.1), r3(px + 1.1), Z(pz - 1.1), Z(pz + 1.1), Y0, Y0 + 2.0]);
  }
  // gallery balustrade blocks around the Hall of Feasts void (west, east, south faces)
  blocks.push([-14.1, -13.9, Z(-34), Z(-6), Y1, Y1 + 1.0]);
  blocks.push([13.9, 14.1, Z(-34), Z(-6), Y1, Y1 + 1.0]);
  blocks.push([-14, 14, Z(-6.1), Z(-5.9), Y1, Y1 + 1.0]);
  // 1) Grand spiral stair in rotunda (-44, 25)
  {
    const cx = -44, cz = 25, r0 = 3.5, r1 = 6.5, rm = 5.0, a0 = Math.PI / 2 + 0.35, a1 = Math.PI * 2, NS = 16;
    for (let k = 0; k < NS; k++) {
      const t0 = k / NS, t1 = (k + 1) / NS, a = a0 + (a1 - a0) * t0, b = a0 + (a1 - a0) * t1;
      strips.push({ a: [r3(cx + Math.cos(a) * rm), Z(cz + Math.sin(a) * rm), r3(Y0 + rise * t0)],
        b: [r3(cx + Math.cos(b) * rm), Z(cz + Math.sin(b) * rm), r3(Y0 + rise * t1)], w: r3(r1 - r0 - 0.2) });
    }
    floors.push({ pts: rectPts(cx + 3.5, cx + 7.2, Z(cz - 0.2), Z(cz + 1.7)), y: Y1 });
  }
  // 2) West & East 4-flight gallery stairs around central 2.9 m striped pier
  for (const S of [{ q: [-20, -14, -46, -40], sx: 1 }, { q: [14, 20, -46, -40], sx: -1 }]) {
    const q = S.q, lw = 1.5, cx = (q[0] + q[1]) / 2, cz = (q[2] + q[3]) / 2;
    const xa = S.sx > 0 ? q[1] - lw / 2 : q[0] + lw / 2, xb = S.sx > 0 ? q[0] + lw / 2 : q[1] - lw / 2;
    const zs = q[3] - lw / 2, zn = q[2] + lw / 2, CN = [[xa, zs], [xa, zn], [xb, zn], [xb, zs], [xa, zs]];
    blocks.push([r3(cx - 1.45), r3(cx + 1.45), Z(cz - 1.45), Z(cz + 1.45), Y0, Y2]);
    for (let f = 0; f < 4; f++) {
      const a = CN[f], b = CN[f + 1], ya = r3(Y0 + rise * f / 4), yb = r3(Y0 + rise * (f + 1) / 4);
      const dx = Math.sign(b[0] - a[0]), dzz = Math.sign(b[1] - a[1]);
      floors.push({ pts: rectPts(b[0] - lw / 2, b[0] + lw / 2, Z(b[1] - lw / 2), Z(b[1] + lw / 2)), y: yb });
      strips.push({ a: [r3(a[0] + dx * lw / 2), Z(a[1] + dzz * lw / 2), ya],
        b: [r3(b[0] - dx * lw / 2), Z(b[1] - dzz * lw / 2), yb], w: r3(lw - 0.1) });
    }
  }
  // 3) Sweeping stair in stairE (x=30..45, z=9) + upper landing
  strips.push({ a: [30, Z(9), Y0], b: [45, Z(9), Y1], w: 3.1 });
  floors.push({ pts: rectPts(45, 49.68, Z(3.32), Z(14.68)), y: Y1 });
  // Great bath pool curb
  blocks.push([26, 44, Z(34.7), Z(45.3), Y0, r3(Y0 + 0.6)]);
  return { floors, strips, blocks };
}
// Pleasure Dome of the Bay (87c + 78d xbayBuild): hollow rotunda round a central pool, podium steps and south dock door
function bayDomeItem() {
  const R = 22, DR = R * 0.62, DH = 8, y0 = 2.0, N = 24, TAU = Math.PI * 2;
  const ringPts = (rad, n) => {
    const pts = [];
    for (let k = 0; k < n; k++) { const a = k / n * TAU; pts.push([r3(Math.cos(a) * rad), r3(Math.sin(a) * rad)]); }
    return pts;
  };
  const blocks = [], floors = [], strips = [], colsFx = [[0, 0, 3.8, 3.8]];
  const pw = TAU * (DR - 0.25) / N + 0.06;
  for (let k = 0; k < N; k++) {
    if (k === 6) continue; // south dock doorway at (0, +DR)
    const th = k / N * TAU, cx = Math.cos(th) * DR, cz = Math.sin(th) * DR, h = pw * 0.36;
    blocks.push([r3(cx - h), r3(cx + h), r3(cz - h), r3(cz + h), y0, r3(y0 + DH)]);
  }
  blocks.push([-3.6, 3.6, -3.6, 3.6, y0, r3(y0 + 0.9)]); // central pool
  for (let k = 0; k < 8; k++) {
    const a = (k + 0.5) / 8 * TAU, x = Math.cos(a) * 8.4, z = Math.sin(a) * 8.4;
    blocks.push([r3(x - 0.36), r3(x + 0.36), r3(z - 0.36), r3(z + 0.36), y0, r3(y0 + DH)]);
    colsFx.push([r3(x), r3(z), 0.55, 0.55]);
  }
  for (let k = 0; k < 4; k++) {
    const a = k / 4 * TAU + Math.PI / 4, x = Math.cos(a) * 11, z = Math.sin(a) * 11;
    blocks.push([r3(x - 0.8), r3(x + 0.8), r3(z - 0.8), r3(z + 0.8), y0, r3(y0 + 2.0)]);
    colsFx.push([r3(x), r3(z), 0.95, 0.95]);
  }
  floors.push({ pts: ringPts(R + 1, 20), y: r3(y0 - 0.1) });
  floors.push({ pts: ringPts(DR - 0.5, 20), y: y0 });
  strips.push({ a: [0, r3(R + 8.2), 0], b: [0, r3(R - 0.6), r3(y0 - 0.1)], w: 7.0 });
  strips.push({ a: [0, r3(DR + 1.2), r3(y0 - 0.1)], b: [0, r3(DR - 0.8), y0], w: r3(pw * 0.8) });
  const rooms = [
    { id: 'xa_pleasure_dome_bay.north', kind: 'xc_harem', level: 0, y: y0, h: DH, box: [-7.5, -11.2, 7.5, -4.2], open: true,
      doors: [], fixtures: colsFx },
    { id: 'xa_pleasure_dome_bay.west', kind: 'xc_dome_pool', level: 0, y: y0, h: DH, box: [-11.2, -7.2, -4.2, 7.2], open: true,
      doors: [], fixtures: colsFx },
    { id: 'xa_pleasure_dome_bay.east', kind: 'xc_dome_pool', level: 0, y: y0, h: DH, box: [4.2, -7.2, 11.2, 7.2], open: true,
      doors: [], fixtures: colsFx },
    { id: 'xa_pleasure_dome_bay.south', kind: 'xc_dome_pool', level: 0, y: y0, h: DH, box: [-7.5, 4.2, 7.5, 11.2], open: true,
      doors: [{ id: 'xa_pleasure_dome_bay.door', at: [0, r3(DR - 0.5)], w: r3(pw * 0.82), h: 4.2, to: 'street', n: [0, 1] }], fixtures: colsFx },
  ];
  return { hollow: true, rooms, walk: { blocks, floors, strips }, elevated: [] };
}
{
  for (const [key, it, atlH] of todo) {
    if (it.skip || out.items[key]) continue;
    const dz = key === 'xa_pleasure_dome' ? 1.35 : 0;
    const inst = IX.sets.instantiate(it, 0, dz, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' });
    const extraExits = [];
    for (const b of (it.bodies || [])) {
      for (const e of (b.exits || [])) {
        let best = null, bd = 1e9;
        for (const R of inst.rooms) {
          if (R.setBody !== b.id || (R.level | 0) !== e.level) continue;
          for (let k = 0; k < R.poly.length; k++) {
            const d = segD(e.at, R.poly[k], R.poly[(k + 1) % R.poly.length]);
            if (d < bd) { bd = d; best = R; }
          }
        }
        if (best && bd <= 0.65) {
          best.doors.push({ id: e.id, at: e.at, w: e.w, h: 2.15, to: 'street', n: [0, -1] });
          extraExits.push({ at: e.at, w: e.w, y: best.y, h: 2.15 });
        }
      }
    }
    const blocks = [], floors = [], strips = [];
    const W = { floor: (o) => floors.push(o), poly: (o) => floors.push(o), strip: (o) => strips.push(o),
      block: (b) => { blocks.push(b); return b; }, blocked: () => false };
    const res = IX.walk.register(inst, W, {});
    let mergedBlocks = merge(blocks);
    let extraFloors = [], extraStrips = [];
    if (atlH) {
      const xw = atlExtraWalk(atlH);
      for (const ex of extraExits.concat(xw.exits)) mergedBlocks = carveDoorGap(mergedBlocks, ex.at, ex.w, ex.y, ex.h);
      mergedBlocks = mergedBlocks.concat(xw.blocks);
      extraFloors = xw.floors;
      extraStrips = xw.strips;
    }
    if (key === 'xa_pleasure_dome') {
      const dw = domeExtraWalk(dz);
      mergedBlocks = mergedBlocks.concat(dw.blocks);
      extraFloors = extraFloors.concat(dw.floors);
      extraStrips = extraStrips.concat(dw.strips);
    }
    if (Array.isArray(it.stairs)) {
      for (const s of it.stairs) {
        extraStrips.push({ a: [r3(s.a[0]), r3(s.a[1] + dz), r3(s.a[2])], b: [r3(s.b[0]), r3(s.b[1] + dz), r3(s.b[2])], w: r3(s.w || 1.2) });
      }
      if (key === 'xa_cit_palace') {
        mergedBlocks.push([-26, -20, -33, -27, 0.45, 14.0]); // Ramp of the Sultan central masonry core
        extraStrips.push({ a: [0, 45.4, 0], b: [0, 43.8, 0.45], w: 4.4 }); // Gate iwan threshold step
      }
    }
    const isAlwaysHollowMod = key.startsWith('xa_mod_');
    const rooms = inst.rooms.map((R) => {
      const xs = R.poly.map((p) => p[0]), zs = R.poly.map((p) => p[1]);
      const rec = { id: R.id.replace(/^local\./, ''), kind: R.kind, level: R.level | 0, y: r3(R.y), h: r3(R.h),
        box: [r3(Math.min(...xs)), r3(Math.min(...zs)), r3(Math.max(...xs)), r3(Math.max(...zs))],
        doors: (R.doors || []).map((D) => ({ id: String(D.id).replace(/^local\./, ''), at: D.at.map(r3), w: r3(D.w), h: r3(D.h || 2.1),
          to: String(D.to || '').replace(/^local\./, ''), n: (D.n || [0, 0]).map(r3) })) };
      if (isAlwaysHollowMod) rec.open = true;
      const rects = polyRects(R.poly);
      if (rects) rec.rects = rects;
      if (R.fixtures && R.fixtures.length) {
        rec.fixtures = R.fixtures.map((f) => [r3(f.x), r3(f.z), r3((f.w || 1) * 0.5), r3((f.d || 1) * 0.5)]);
      }
      return rec;
    });
    out.items[key] = Object.assign(isAlwaysHollowMod ? { hollow: true } : {}, { rooms, walk: { blocks: mergedBlocks,
      floors: floors.filter((f) => f.pts && f.pts.length >= 3).map((f) => ({ pts: f.pts.map((p) => [r3(p[0]), r3(p[1])]), y: r3(f.pts[0][2]) })).concat(extraFloors),
      strips: strips.map((s) => ({ a: s.a.map(r3), b: s.b.map(r3), w: r3(s.w) })).concat(extraStrips) }, elevated: res.elevated || [] });
  }
  if (sets.includes('xanadu') && !out.items['xa_pleasure_dome_bay']) {
    out.items['xa_pleasure_dome_bay'] = bayDomeItem();
  }
  if (sets.includes('xanadu-orders') && !out.items['qb_ad_dream_hall']) {
    const P = 1.2, HX = 16.2, HZ = 29.0, T = 1.2, H1 = 7.0, gy = P + 4.0;
    const blocks = [
      // South foot wall gapped at central 2.8 m door [-1.4..1.4]
      [-HX, -1.4, HZ - T, HZ, P, P + H1],
      [1.4, HX, HZ - T, HZ, P, P + H1],
      // North head wall
      [-HX, HX, -HZ, -HZ + T, P, P + H1],
      // East wall
      [HX - T, HX, -HZ + T, HZ - T, P, P + H1],
      // West wall gapped at Waking Door [25.1..26.9]
      [-HX, -HX + T, -HZ + T, 25.1, P, P + H1],
      [-HX, -HX + T, 26.9, HZ - T, P, P + H1],
      // Foot Gallery front railing
      [-15.0, 15.0, 23.98, 24.12, gy, gy + 0.9]
    ];
    const floors = [
      { pts: rectPts(-20.6, 20.6, -32.6, 32.6), y: P },
      { pts: rectPts(-15.0, 9.6, 24.05, 28.35), y: gy },
      { pts: rectPts(9.6, 15.0, 24.05, 26.45), y: gy }
    ];
    const strips = [
      { a: [0, 35.1, 0], b: [0, 29.0, P], w: 6.0 },
      { a: [6.6, 27.0, P], b: [13.8, 27.0, gy], w: 1.2 }
    ];
    const rooms = [
      { id: 'qb_ad_dream_hall.sanctuary_w', kind: 'xa_dream_nave', level: 0, y: P, h: H1 - 0.4,
        box: [-14.6, -27.5, -3.5, -24.7], open: true, doors: [], fixtures: [] },
      { id: 'qb_ad_dream_hall.sanctuary_e', kind: 'shrine', level: 0, y: P, h: H1 - 0.4,
        box: [3.5, -27.5, 14.6, -24.7], open: true, doors: [], fixtures: [] },
      { id: 'qb_ad_dream_hall.foot_gallery', kind: 'xa_waking', level: 1, y: gy, h: 2.8,
        box: [-14.4, 24.3, 5.8, 27.6], open: true, doors: [], fixtures: [] }
    ];
    out.items['qb_ad_dream_hall'] = { hollow: true, rooms, walk: { blocks, floors, strips }, elevated: ['qb_ad_dream_hall.foot_gallery'] };
  }
}
process.stdout.write(JSON.stringify(out));
'''


# ---------------------------------------------------------------------------------------------- the open-room probe
# --pack <glb>: each room of an item the pack holds (its key#0 prototype) is probed from its middle, 1.2 m over its floor:
# four horizontal rays (+x, -x, +z, -z) count the prototype's triangles they cross. Inside a hollow building a ray leaves
# through a wall's two faces (an even count); inside a solid mass it crosses one face (odd). A room is "open" when no more
# than one ray is odd (a stray roof edge or an awning), or when no more than one ray's FIRST crossing is a back face (the ray
# leaving a mass it started inside; a ray that meets a front face first starts in the open): a single plane inside a wall's
# thickness (a blind window's plaster back between the wall's two faces) makes the count odd though the room is open
# (xa_rich_c's and xa_house_turk_a's upper rooms, 2026-12-07). Over the Xanadu and Qiblai packs the facing test agreed with
# every room the count called open. An item is "hollow" in that pack when every room is open: a Godot
# town gives such a lot its walls, floors and stairs as colliders and furnishes its rooms; any other keeps its solid box.
SCREEN = re.compile(r'jali|glass|glaze', re.I)


def _glb(path):
    import struct
    with open(path, 'rb') as f:
        data = f.read()
    jl = struct.unpack_from('<I', data, 12)[0]
    return json.loads(data[20:20 + jl]), data[20 + jl + 8:]


def probe_pack(items, glb_path):
    import numpy as np
    G, BIN = _glb(glb_path)
    meta = json.load(open(glb_path + '.json', encoding='utf-8'))
    CT = {5126: ('<f4', 4), 5125: ('<u4', 4), 5123: ('<u2', 2), 5121: ('u1', 1)}
    NC = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}

    def acc(i):
        a = G['accessors'][i]
        bv = G['bufferViews'][a['bufferView']]
        t, sz = CT[a['componentType']]
        n = NC[a['type']]
        off = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
        stride = bv.get('byteStride', 0) or sz * n
        raw = BIN[off: off + stride * (a['count'] - 1) + sz * n]
        return np.stack([np.ndarray((a['count'],), dtype=np.dtype(t), buffer=raw, offset=c * sz, strides=(stride,)) for c in range(n)], 1).astype(np.float64)

    def mat(node):
        if 'matrix' in node:
            return np.array(node['matrix']).reshape(4, 4).T
        m = np.eye(4)
        x, y, z, w = node.get('rotation', [0, 0, 0, 1])
        R = np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                      [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                      [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])
        m[:3, :3] = R * np.array(node.get('scale', [1, 1, 1]))
        m[:3, 3] = node.get('translation', [0, 0, 0])
        return m

    def tris(ni, parent):
        node = G['nodes'][ni]
        m = parent @ mat(node)
        out = []
        for p in (G['meshes'][node['mesh']]['primitives'] if 'mesh' in node else []):
            # a pierced screen or a pane is one plane, not a wall's two faces: a ray through a window that crosses it
            # once would read as a solid mass (the modular houses' jali windows, 2026-12-07)
            if SCREEN.search(G['materials'][p['material']].get('name', '') if 'material' in p else ''):
                continue
            V = acc(p['attributes']['POSITION'])
            V = (np.c_[V, np.ones(len(V))] @ m.T)[:, :3]
            I = acc(p['indices'])[:, 0].astype(np.int64) if 'indices' in p else np.arange(len(V))
            out.append(V[I].reshape(-1, 3, 3))
        for c in node.get('children', []):
            out += tris(c, m)
        return out

    def odd(T, o, d):
        e1 = T[:, 1] - T[:, 0]
        e2 = T[:, 2] - T[:, 0]
        p = np.cross(d, e2)
        det = np.einsum('ij,ij->i', e1, p)
        ok = np.abs(det) > 1e-9
        inv = np.where(ok, 1.0 / np.where(ok, det, 1), 0)
        s = o - T[:, 0]
        u = np.einsum('ij,ij->i', s, p) * inv
        q = np.cross(s, e1)
        v = np.einsum('j,ij->i', d, q) * inv
        t = np.einsum('ij,ij->i', e2, q) * inv
        h = ok & (u >= 0) & (v >= 0) & (u + v <= 1) & (t > 1e-6)
        if not h.any():
            return 0, False
        i = np.nonzero(h)[0][np.argmin(t[h])]
        return int(h.sum()) % 2, float(np.dot(np.cross(e1[i], e2[i]), d)) > 0

    names = {n.get('name', ''): i for i, n in enumerate(G['nodes'])}
    dirs = [np.array(d, float) for d in ((1, 0, 0), (-1, 0, 0), (0, 0, 1), (0, 0, -1))]
    probed = {}
    for key, it in items.items():
        P = meta['prototypes'].get(key if '#' in key else key + '#0')   # a menu item (xa_mod_<w>#v) is its own prototype
        if not P or P.get('node') not in names:
            continue
        ni = names[P['node']]
        m0 = mat(G['nodes'][ni])
        T = np.concatenate(tris(ni, np.eye(4)) or [np.zeros((0, 3, 3))])
        n_open = 0
        for R in it['rooms']:
            bx = R['rects'][0] if R.get('rects') else R['box']
            x0, z0, x1, z1 = bx
            samples = [((x0 + x1) * 0.5, (z0 + z1) * 0.5)]
            rid = R.get('id', '').lower()
            if R.get('fixtures') or 'stair' in rid or 'ramp' in rid:
                for tx in (0.18, 0.82):
                    for tz in (0.18, 0.82):
                        samples.append((x0 + (x1 - x0) * tx, z0 + (z1 - z0) * tz))
            is_open = False
            for sx, sz in samples:
                o = (m0 @ np.array([sx, R['y'] + 1.2, sz, 1.0]))[:3]
                rays = [odd(T, o, d) for d in dirs]
                if sum(r[0] for r in rays) <= 1 or sum(r[1] for r in rays) <= 1:
                    is_open = True
                    break
            R['open'] = is_open
            n_open += R['open']
        it['hollow'] = n_open == len(it['rooms'])
        probed[key] = (n_open, len(it['rooms']))
    return probed


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('sets', nargs='+')
    ap.add_argument('--out', required=True)
    ap.add_argument('--pack', action='append', default=[], help='a hollow kit pack (.glb, its .glb.json beside it) to probe the rooms in')
    ap.add_argument('--xa-mod', type=int, default=0, metavar='N',
                    help="the Xanadu modular houses' seed menu: items xa_mod_<wealth>#v for v < N (the pack's menu, tools/kit_pack.py mod_variants)")
    ap.add_argument('--mod-record', action='append', default=[], metavar='JSON',
                    help="any kit's modular seed menu (core/modhouse/PROPOSALS.md P3): {global, files, n, fit? (true, or 'dropped': a dropped room does not fit either), rooms? (false: no interior, none written), defs: {key: {wealth, base, a, n?, opts?, seed?, cycle?, at?}}} (KMODHOUSE.menuEntry)")
    a = ap.parse_args()
    mod = None
    if a.xa_mod > 0:
        with open(os.path.join(ROOT, 'kits', 'xanadu', 'mod-menu.json'), encoding='utf-8') as fh:
            menu = json.load(fh)
        opts = []
        for base, L in (menu.get('options') or {}).items():
            if not (base.startswith('xa_mod_') or base in ('xa_atl_poor', 'xa_atl_middle', 'xa_atl_rich')):
                continue
            for o in L:
                tag = '+'.join(str(x) for x in (o.get('frame'), o.get('drop'), o.get('trade'), 'small' if o.get('small') else None) if x)
                clean_o = {k: v for k, v in o.items() if k != 'n'}
                opts.append({'key': base + '~' + tag, 'base': base, 'opts': clean_o, 'n': int(o.get('n') or menu.get('option_n') or a.xa_mod)})
        mod = {'n': a.xa_mod, 'options': opts, 'files': [os.path.join(ROOT, *f.split('/')) for f in XA_MOD_FILES]}
    if a.mod_record:
        mod = mod or {'n': 0, 'options': [], 'files': []}
        mod['records'] = []
        for rp_ in a.mod_record:
            with open(rp_, encoding='utf-8') as fh:
                R = json.load(fh)
            # the menu's entries are KMODHOUSE.menuEntry's (core/modhouse/30-modhouse-lot.js), after core/modhouse
            if 'core/modhouse/30-modhouse-lot.js' not in R['files']:
                i = R['files'].index('core/modhouse/10-core-modhouse.js') + 1 if 'core/modhouse/10-core-modhouse.js' in R['files'] else 0
                R['files'] = R['files'][:i] + ['core/modhouse/30-modhouse-lot.js'] + R['files'][i:]
            R['files'] = [os.path.join(ROOT, *f.split('/')) for f in R['files']]
            mod['records'].append(R)
    with tempfile.TemporaryDirectory() as td:
        bp, rp = os.path.join(td, 'ix.js'), os.path.join(td, 'run.js')
        real_sets = [s for s in a.sets if s not in ('thalaba', 'xanadu-fort')]
        extra_js = '\n'.join(open(os.path.join(ROOT, *f.split('/')), encoding='utf-8').read() for f in EXTRA_SET_FILES)
        with open(bp, 'w', encoding='utf-8', newline='\n') as f:
            f.write(kit_bundle.bundle(real_sets) + '\n;this.KratorInteriors=KratorInteriors;\n' + extra_js + '\n;if(typeof XFORT!=="undefined")this.XFORT=XFORT;\n')
        with open(rp, 'w', encoding='utf-8', newline='\n') as f:
            f.write(RUNNER)
        txt = subprocess.run(['node', rp, bp, json.dumps(a.sets), json.dumps(mod)], check=True, capture_output=True, text=True, encoding='utf-8').stdout
    data = json.loads(txt)
    data['packs'] = []
    for pk in a.pack:
        if not os.path.isfile(pk) or os.path.getsize(pk) < 512:
            print('skipping LFS pointer / missing pack: %s' % pk)
            continue
        probed = probe_pack(data['items'], pk)
        data['packs'].append(os.path.relpath(pk, ROOT).replace(os.sep, '/'))
        shut = {k: '%d/%d' % v for k, v in sorted(probed.items()) if v[0] < v[1]}
        print('%s: %d items probed, %d hollow; rooms still in a solid mass: %s' % (
            os.path.basename(pk), len(probed), len(probed) - len(shut), json.dumps(shut)))
    os.makedirs(os.path.dirname(os.path.abspath(a.out)), exist_ok=True)
    with open(a.out, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(data, f, separators=(',', ':'), sort_keys=True)
        f.write('\n')
    n_rooms = sum(len(v['rooms']) for v in data['items'].values())
    n_blocks = sum(len(v['walk']['blocks']) for v in data['items'].values())
    print('wrote %s: %d items, %d rooms, %d wall runs' % (os.path.relpath(a.out, ROOT).replace(os.sep, '/'), len(data['items']), n_rooms, n_blocks))


if __name__ == '__main__':
    main()
