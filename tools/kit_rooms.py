#!/usr/bin/env python3
"""A kit's rooms for Godot: every item of the named interior sets (kits/interiors/sets/<set>.js) instantiated at the
origin in its building's frame, as the hollow kit packs are built (kits/xanadu/kit_bundle.py hollow=True: 69e's plan drawer
makes the same call, seed 0, prefix 'local.'), and written as plain records:

    python tools/kit_rooms.py xanadu qiblai --out godot/data/xanadu/rooms/xanadu-rooms.json \
        --pack godot/data/erewhon/kits/xanadu.glb --pack godot/data/qiblai/kits/qiblai.glb --xa-mod 24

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

# the modular record's files, in load order (88p reads KRAND and KMODHOUSE as globals)
XA_MOD_FILES = ['core/rand/08-core-rand.js', 'core/modhouse/10-core-modhouse.js', 'kits/xanadu/extra/88p-xa-mod-record.js']

RUNNER = r'''
const fs = require('fs'), vm = require('vm');
const ctx = { console, Math, JSON, Object, Array, Number, String, Map, Set };
ctx.window = ctx; ctx.globalThis = ctx;
vm.createContext(ctx);
vm.runInContext(fs.readFileSync(process.argv[2], 'utf8') + '\n;this.KratorInteriors=KratorInteriors;', ctx);
const IX = ctx.KratorInteriors, sets = JSON.parse(process.argv[3]);
const r3 = (v) => Math.round(v * 1000) / 1000;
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
// --xa-mod N: the modular houses' seed menu, xa_mod_<wealth>#v for v < N, each the record 88r's xmodBuild draws for (key, v):
// its seed KMODHOUSE.seedFor(35201, wealth index, v) and its id 'xa_mod_<wealth>#<v>', with no fit hook (as the pack's bundle)
const mod = JSON.parse(process.argv[4] || 'null'), todo = [];
for (const sn of sets) {
  const S = IX.sets.byName[sn];
  if (!S) throw new Error('no interior set ' + sn);
  for (const it of S.items) todo.push([it.key, it]);
}
if (mod && mod.n > 0) {
  for (const f of mod.files) vm.runInContext(fs.readFileSync(f, 'utf8'), ctx, { filename: f });
  vm.runInContext('this.XMOD = XMOD; this.KMODHOUSE = KMODHOUSE;', ctx);
  const W = ['poor', 'middle', 'rich'];
  // the plain entries, then each option entry of kits/xanadu/mod-menu.json (<key>~<tag>#v), as 88r's xmodBuild(key, v, opts) builds them
  const runs = W.map((w) => ({ key: 'xa_mod_' + w, base: 'xa_mod_' + w, opts: {}, n: mod.n })).concat(mod.options || []);
  for (const r of runs) {
    const w = r.base.slice(7), wi = W.indexOf(w);
    for (let v = 0; v < r.n; v++) {
      const H = ctx.XMOD.house(Object.assign({}, r.opts, { wealth: w, seed: ctx.KMODHOUSE.seedFor(35201, wi, v), id: r.base + '#' + v }));
      if (!H.interior) throw new Error(r.key + '#' + v + ': no interior');
      todo.push([r.key + '#' + v, H.interior]);
    }
  }
}
{
  for (const [key, it] of todo) {
    if (it.skip || out.items[key]) continue;
    const inst = IX.sets.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' });
    const blocks = [], floors = [], strips = [];
    const W = { floor: (o) => floors.push(o), poly: (o) => floors.push(o), strip: (o) => strips.push(o),
      block: (b) => { blocks.push(b); return b; }, blocked: () => false };
    const res = IX.walk.register(inst, W, {});
    const rooms = inst.rooms.map((R) => {
      const xs = R.poly.map((p) => p[0]), zs = R.poly.map((p) => p[1]);
      return { id: R.id.replace(/^local\./, ''), kind: R.kind, level: R.level | 0, y: r3(R.y), h: r3(R.h),
        box: [r3(Math.min(...xs)), r3(Math.min(...zs)), r3(Math.max(...xs)), r3(Math.max(...zs))],
        doors: (R.doors || []).map((D) => ({ id: String(D.id).replace(/^local\./, ''), at: D.at.map(r3), w: r3(D.w), h: r3(D.h || 2.1),
          to: String(D.to || '').replace(/^local\./, ''), n: (D.n || [0, 0]).map(r3) })) };
    });
    out.items[key] = { rooms, walk: { blocks: merge(blocks),
      floors: floors.filter((f) => f.pts && f.pts.length >= 3).map((f) => ({ pts: f.pts.map((p) => [r3(p[0]), r3(p[1])]), y: r3(f.pts[0][2]) })),
      strips: strips.map((s) => ({ a: s.a.map(r3), b: s.b.map(r3), w: r3(s.w) })) }, elevated: res.elevated || [] };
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
            x0, z0, x1, z1 = R['box']
            o = (m0 @ np.array([(x0 + x1) / 2, R['y'] + 1.2, (z0 + z1) / 2, 1.0]))[:3]
            rays = [odd(T, o, d) for d in dirs]
            R['open'] = sum(r[0] for r in rays) <= 1 or sum(r[1] for r in rays) <= 1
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
    a = ap.parse_args()
    mod = None
    if a.xa_mod > 0:
        with open(os.path.join(ROOT, 'kits', 'xanadu', 'mod-menu.json'), encoding='utf-8') as fh:
            menu = json.load(fh)
        opts = []
        for base, L in (menu.get('options') or {}).items():
            if not base.startswith('xa_mod_'):   # the menu also lists the Atitlan block houses (xa_atl_*: no rooms yet, ATITLAN.md)
                continue
            for o in L:
                tag = '+'.join(str(x) for x in (o.get('frame'), o.get('trade'), 'small' if o.get('small') else None) if x)
                opts.append({'key': base + '~' + tag, 'base': base, 'opts': o, 'n': int(menu.get('option_n') or a.xa_mod)})
        mod = {'n': a.xa_mod, 'options': opts, 'files': [os.path.join(ROOT, *f.split('/')) for f in XA_MOD_FILES]}
    with tempfile.TemporaryDirectory() as td:
        bp, rp = os.path.join(td, 'ix.js'), os.path.join(td, 'run.js')
        with open(bp, 'w', encoding='utf-8', newline='\n') as f:
            f.write(kit_bundle.bundle(a.sets))
        with open(rp, 'w', encoding='utf-8', newline='\n') as f:
            f.write(RUNNER)
        txt = subprocess.run(['node', rp, bp, json.dumps(a.sets), json.dumps(mod)], check=True, capture_output=True, text=True, encoding='utf-8').stdout
    data = json.loads(txt)
    data['packs'] = []
    for pk in a.pack:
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
