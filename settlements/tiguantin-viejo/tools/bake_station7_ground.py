#!/usr/bin/env python3
"""Sample station 7's land (`biomes/ehighlands/stations/tiguantin/46-host-land.js` +
`biomes/ehighlands/shared/45t-host-tube.js`) into Tiguantin Viejo's Esper ground
(`godot/data/tiguantin-viejo/`) via Node.js (sub-second, exact JS math, no browser needed):
  - Samples `terrainH(x, z)` and station 7's fields (`wet`, `forest`, `mixed`, `taiga`,
    `gully`, `barren`, `terrace`, `cliff`, `sheet`, `spur`, `keep`) on a 601x601 grid
    over [-2400, 2400], upsampled to near.bin (1201x1201, 4 m cell).
  - Applies organic domain warp to break up station 7's ruled-straight gully walls and
    terrace edges while preserving the stepped terraces, burial sheet, megabreccia spur,
    gully, and unwarped skylight/vault coordinates.
  - Shifts vertically so the pin sits at Viejo's edit-43 datum (~2,684 m, above the 2,560 m
    cloud deck) and blends seamlessly into the scale-model near/mid/wide face over r=1550..2350 m.
  - Writes `near_zones.bin` (1 byte/cell: bits 0..2 belt, bits 3..7 flags), wires station 7's
    gully stream (`streams_lines`), spring pool (`lakes`), and skylight (`holes`) into `ground.json`,
    and records `tube_lesser_06`, `cav_monks_archive`, and skylight geometry.

Usage:
    python settlements/tiguantin-viejo/tools/bake_station7_ground.py
"""
import json
import os
import subprocess
import sys
import tempfile
import time
import numpy as np
from scipy import ndimage

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
OUT_DIR = os.path.join(ROOT, 'godot', 'data', 'tiguantin-viejo')

NODE_SCRIPT = r"""
const fs = require('fs');
const vm = require('vm');
const path = require('path');

const ROOT = process.argv[2];
const N = parseInt(process.argv[3], 10);
const HALF = parseFloat(process.argv[4]);
const TMP = process.argv[5];

// Load core/biome/10-core-head.js to get exact BIO.fn (fbm, vnoise, smooth, clamp, mix, ...)
vm.runInThisContext(fs.readFileSync(path.join(ROOT, 'core/biome/10-core-head.js'), 'utf8'), { filename: '10-core-head.js' });
Object.assign(globalThis, BIO.fn);
globalThis.SUNP = [0.65, 0.55, -0.52];
globalThis.camera = { far: 20000, updateProjectionMatrix() {} };

// Load station 7's shared tube and land files
vm.runInThisContext(fs.readFileSync(path.join(ROOT, 'biomes/ehighlands/shared/45t-host-tube.js'), 'utf8'), { filename: '45t-host-tube.js' });
vm.runInThisContext(fs.readFileSync(path.join(ROOT, 'biomes/ehighlands/stations/tiguantin/46-host-land.js'), 'utf8'), { filename: '46-host-land.js' });

const step = (2 * HALF) / (N - 1);
const H = new Float32Array(N * N);
const WET = new Uint8Array(N * N);
const ZN = new Uint8Array(N * N);
const clamp01 = v => v < 0 ? 0 : (v > 1 ? 1 : v);

// Organic domain warp to break up ruled-straight gully cliff & terrace edges; unwarped near skylight
const warpDelta = (x, z) => {
  const wx = 18.0 * Math.sin(z * 0.0053 + 0.7) + 8.0 * Math.sin(z * 0.0131 - 1.2) + 4.0 * Math.cos(x * 0.0097 + z * 0.0113);
  const wz = 14.0 * Math.sin(x * 0.0049 - 0.4) + 6.0 * Math.cos(x * 0.0127 + 0.9) + 3.5 * Math.sin(x * 0.0103 - z * 0.0089);
  const dk = Math.hypot(x - TIG.SKY.x, z - TIG.SKY.z);
  const k = dk < 30 ? 0 : (dk > 90 ? 1 : (dk - 30) / 60);
  return [wx * k, wz * k];
};
const warp = (x, z) => { const d = warpDelta(x, z); return [x + d[0], z + d[1]]; };
const unwarp = (qx, qz) => {
  let x = qx, z = qz;
  for (let it = 0; it < 3; it++) {
    const d = warpDelta(x, z);
    x = qx - d[0];
    z = qz - d[1];
  }
  return [x, z];
};

// Pass 1: heights
for (let j = 0; j < N; j++) {
  const z = -HALF + j * step;
  for (let i = 0; i < N; i++) {
    const x = -HALF + i * step;
    const [qx, qz] = warp(x, z);
    H[j * N + i] = terrainH(qx, qz);
  }
}

// Pass 2: gradients & fields
for (let j = 0; j < N; j++) {
  const z = -HALF + j * step;
  const jm = j > 0 ? j - 1 : 0, jp = j < N - 1 ? j + 1 : N - 1;
  for (let i = 0; i < N; i++) {
    const x = -HALF + i * step;
    const idx = j * N + i;
    const im = i > 0 ? i - 1 : 0, ip = i < N - 1 ? i + 1 : N - 1;
    const [qx, qz] = warp(x, z);
    const h = H[idx];
    const gx = (H[j * N + ip] - H[j * N + im]) / ((ip - im) * step || 1);
    const gz = (H[jp * N + i] - H[jm * N + i]) / ((jp - jm) * step || 1);
    const sl = Math.hypot(gx, gz);
    const F = fieldsAt(qx, qz, h, sl, gx, gz);
    WET[idx] = Math.round(clamp01(F.wet || 0) * 255);

    let belt = 1;
    if ((F.barren || 0) > 0.52) belt = 4;
    else if ((F.gully || 0) > 0.35) belt = 3;
    else if ((F.forest || 0) >= 0.35) belt = 0;
    else if ((F.taiga || 0) >= 0.35) belt = 2;
    else belt = 1;

    let flags = belt & 7;
    if ((F.terrace || 0) > 0.35) flags |= 8;
    if ((F.cliff || 0) > 0.35) flags |= 16;
    if ((F.sheet || 0) > 0.45) flags |= 32;
    if ((F.spur || 0) > 0.35) flags |= 64;
    if ((F.keep || 0) > 0.35) flags |= 128;
    ZN[idx] = flags;
  }
}

const h0 = terrainH(warp(0, 0)[0], warp(0, 0)[1]);
const skyY = terrainH(TIG.SKY.x, TIG.SKY.z);
const streamPts = [];
for (let i = 0; i < STREAM.P.length; i += 2) {
  const p = STREAM.P[i];
  const uw = unwarp(p[0], p[1]);
  if (Math.abs(uw[0]) <= 2380 && Math.abs(uw[1]) <= 2380) {
    streamPts.push([+uw[0].toFixed(1), +uw[1].toFixed(1), +STREAM.level[i].toFixed(2)]);
  }
}
const springUW = unwarp(SPRING.x, SPRING.z);

fs.writeFileSync(path.join(TMP, 'h.bin'), Buffer.from(H.buffer));
fs.writeFileSync(path.join(TMP, 'wet.bin'), Buffer.from(WET.buffer));
fs.writeFileSync(path.join(TMP, 'zn.bin'), Buffer.from(ZN.buffer));
fs.writeFileSync(path.join(TMP, 'meta.json'), JSON.stringify({
  N, half: HALF, h0,
  skylight: {
    id: TIG.SKY.id, name: TIG.SKY.name,
    x: +TIG.SKY.x.toFixed(2), z: +TIG.SKY.z.toFixed(2),
    y: +skyY.toFixed(2), r: +TIG.SKY.r.toFixed(2), rim: +TIG.SKY.rim.toFixed(2),
  },
  vault: {
    id: TIG.VAULT.id, name: TIG.VAULT.name,
    x: +TIG.V.x.toFixed(2), z: +TIG.V.z.toFixed(2),
    floor_y: +TIG.V.floor.toFixed(2),
    rx: +TIG.VAULT.rx.toFixed(2), rz: +TIG.VAULT.rz.toFixed(2), h: +TIG.VAULT.h.toFixed(2),
  },
  tube: {
    id: TIG.TUBE.id, name: TIG.TUBE.name,
    dir: [+TIG.D[0].toFixed(5), +TIG.D[1].toFixed(5)],
    w: +TIG.TUBE.w.toFixed(2), h: +TIG.TUBE.h.toFixed(2),
    from: TIG.TUBE.from, to: TIG.TUBE.to,
  },
  terraces: {
    riser: TIG.riser, nTer: TIG.nTer, bench: TIG.bench,
    gully_half_w: TIG.G, sheet_thick: TIG.sheet, win: TIG.WIN,
  },
  spring: { x: +springUW[0].toFixed(1), z: +springUW[1].toFixed(1), r: +SPRING.r.toFixed(1), level: +SPRING.level.toFixed(2) },
  stream_pts: streamPts,
}));
"""


def smoothstep(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def apply_station7(out_dir, quiet=False):
    gjson_path = os.path.join(out_dir, 'ground.json')
    if not os.path.isfile(gjson_path):
        sys.exit('bake_station7_ground: missing ground.json in %s' % out_dir)

    with open(gjson_path, encoding='utf-8') as f:
        meta = json.load(f)

    n_near = int(meta['near']['n'])
    half_near = float(meta['near']['half'])
    near_path = os.path.join(out_dir, meta['near']['file'])
    near_wet_path = os.path.join(out_dir, meta['near']['wet'])
    mid_path = os.path.join(out_dir, meta['mid']['file'])
    n_mid = int(meta['mid']['n'])
    half_mid = float(meta['mid']['half'])

    base_near = np.fromfile(near_path, dtype='<f4').reshape((n_near, n_near))
    base_wet = np.fromfile(near_wet_path, dtype=np.uint8).reshape((n_near, n_near))
    base_mid = np.fromfile(mid_path, dtype='<f4').reshape((n_mid, n_mid))
    base_datum = float(meta.get('datum_m', base_near[n_near // 2, n_near // 2]))

    ns = 601
    t0 = time.time()
    with tempfile.TemporaryDirectory() as tmp:
        js_path = os.path.join(tmp, 'sample.js')
        with open(js_path, 'w', encoding='utf-8') as f:
            f.write(NODE_SCRIPT)
        proc = subprocess.run(['node', js_path, ROOT, str(ns), str(half_near), tmp], capture_output=True, text=True)
        if proc.returncode != 0:
            sys.exit('bake_station7_ground: node failed:\n' + proc.stderr)
        h_s = np.fromfile(os.path.join(tmp, 'h.bin'), dtype='<f4').reshape((ns, ns)).astype(np.float64)
        wet_s = np.fromfile(os.path.join(tmp, 'wet.bin'), dtype=np.uint8).reshape((ns, ns)).astype(np.float64)
        zn_s = np.fromfile(os.path.join(tmp, 'zn.bin'), dtype=np.uint8).reshape((ns, ns))
        with open(os.path.join(tmp, 'meta.json'), encoding='utf-8') as f:
            tm = json.load(f)
    if not quiet:
        print('sampled station 7 (%dx%d) via Node.js in %.2fs' % (ns, ns, time.time() - t0), flush=True)

    # Upsample 601x601 -> 1201x1201 (exact endpoints [-half_near, +half_near], 4 m cell)
    u = np.linspace(0.0, ns - 1, n_near)
    UU, VV = np.meshgrid(u, u)
    h_up = ndimage.map_coordinates(h_s, [VV, UU], order=1)
    wet_up = ndimage.map_coordinates(wet_s, [VV, UU], order=1)
    zn_up = ndimage.map_coordinates(zn_s, [VV, UU], order=0).astype(np.uint8)

    datum_shift = base_datum - float(tm.pop('h0'))
    tm.pop('N', None)
    tm.pop('half', None)
    h_st7 = h_up + datum_shift

    coords = np.linspace(-half_near, half_near, n_near)
    X, Z = np.meshgrid(coords, coords)
    R = np.hypot(X, Z)
    blend = 1.0 - smoothstep(1550.0, 2350.0, R)

    micro = 0.65 * np.sin(X * 0.083 + Z * 0.047) * np.cos(Z * 0.071 - X * 0.039)
    h_new = (base_near.astype(np.float64) * (1.0 - blend) + (h_st7 + micro * 0.4) * blend).astype('<f4')
    wet_new = np.clip(np.round(base_wet.astype(np.float64) * (1.0 - blend) + wet_up * blend), 0, 255).astype(np.uint8)

    mid_coords = np.linspace(-half_mid, half_mid, n_mid)
    MX, MZ = np.meshgrid(mid_coords, mid_coords)
    in_near = (np.abs(MX) <= half_near) & (np.abs(MZ) <= half_near)
    fi = (MX[in_near] + half_near) / (2.0 * half_near) * (n_near - 1)
    fj = (MZ[in_near] + half_near) / (2.0 * half_near) * (n_near - 1)
    mid_new = base_mid.copy()
    mid_new[in_near] = ndimage.map_coordinates(h_new, [fj, fi], order=1).astype('<f4')

    h_new.tofile(near_path)
    wet_new.tofile(near_wet_path)
    mid_new.tofile(mid_path)
    zn_up.tofile(os.path.join(out_dir, 'near_zones.bin'))

    tm['datum_shift_m'] = round(datum_shift, 2)
    tm['zones_file'] = 'near_zones.bin'
    tm['zones_note'] = 'uint8 per near cell: bits 0..2 belt (0=forest,1=mixed,2=taiga,3=gully,4=barren); bits 3..7 flags (8=terrace,16=cliff,32=sheet,64=spur,128=keep)'
    tm['skylight']['y'] = round(tm['skylight']['y'] + datum_shift, 2)
    tm['vault']['floor_y'] = round(tm['vault']['floor_y'] + datum_shift, 2)
    tm['spring']['level'] = round(tm['spring']['level'] + datum_shift, 2)
    for pt in tm['stream_pts']:
        pt[2] = round(pt[2] + datum_shift, 2)

    # Wire station 7's gully stream & spring pool into regional hydrology, keeping only outside lines (> 1550 m)
    def _outside_pts(pts):
        return [p for p in pts if abs(float(p[0])) > 1550.0 or abs(float(p[1])) > 1550.0]

    kept_streams = []
    for st in meta.get('streams_lines', []):
        if st.get('id') == 'tv.stream.gully':
            continue
        pts = _outside_pts(st.get('pts', []))
        if len(pts) >= 2:
            kept_streams.append({'id': st['id'], 'km2': st.get('km2', 1.0), 'w': st.get('w', 2.0), 'pts': pts})
    gully_stream = {'id': 'tv.stream.gully', 'km2': 18.0, 'w': 4.6, 'pts': tm['stream_pts']}
    meta['streams_lines'] = [gully_stream] + kept_streams

    sp = tm['spring']
    meta['lakes'] = [{
        'id': 'tv.pool.spring',
        'level': round(sp['level'], 2),
        'depth': 2.2,
        'x': round(sp['x'], 1),
        'z': round(sp['z'], 1),
        'box': [round(sp['x'] - 24.0, 1), round(sp['z'] - 24.0, 1), round(sp['x'] + 24.0, 1), round(sp['z'] + 24.0, 1)],
        'km2': 0.002,
    }]

    meta['holes'] = [{
        'id': tm['skylight']['id'],
        'x': tm['skylight']['x'],
        'z': tm['skylight']['z'],
        'r': tm['skylight']['r'],
        'rim': tm['skylight']['rim'],
    }]

    meta['near']['min'] = round(float(h_new.min()), 2)
    meta['near']['max'] = round(float(h_new.max()), 2)
    meta['mid']['min'] = round(float(mid_new.min()), 2)
    meta['mid']['max'] = round(float(mid_new.max()), 2)
    meta['datum_m'] = round(float(h_new[n_near // 2, n_near // 2]), 2)
    meta['tiguantin'] = tm

    with open(gjson_path, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(meta, f, ensure_ascii=False, indent=1, sort_keys=True)
        f.write('\n')

    if not quiet:
        print(
            'baked station 7 into %s: datum=%.1fm (shift=+%.1fm), near=[%.1f..%.1f], skylight=(%.1f, %.1f, y=%.1f, r=%.1f), vault=(%.1f, %.1f, floor=%.1f), gully_stream=%d pts'
            % (
                os.path.relpath(out_dir, ROOT).replace(os.sep, '/'),
                meta['datum_m'], datum_shift, meta['near']['min'], meta['near']['max'],
                tm['skylight']['x'], tm['skylight']['z'], tm['skylight']['y'], tm['skylight']['r'],
                tm['vault']['x'], tm['vault']['z'], tm['vault']['floor_y'], len(tm['stream_pts']),
            ),
            flush=True,
        )
    return meta


def main():
    apply_station7(OUT_DIR)


if __name__ == '__main__':
    main()
