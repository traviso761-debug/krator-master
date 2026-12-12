"""THE GROUND'S BAKED CELLS (the owner's ruling, 2026-12-11: bake the cells; xs01-perf-split-2026-12-11.md).

esper/es_ground.gdshader's far detail (24620caba: the sward's tussocks, bushes and clumps, and the far woods' canopy) found
each pixel's nearest cell by searching 9 cells a layer, which cost city_block 5-8 ms of GPU and most of it only by sitting
in the shader. This bakes the search: for every texel of a tile P cells square (T texels a cell), the nearest cell by the
shader's own metric (|p - c - o| / rad, its centre o and radius rad hashed from the cell with the shader's hsh and the same
salts), and writes

    R, G   dv = (p - c - o) / rad, the vector from that cell's centre (encoded dv / 4 + 0.5: -2..2)
    B      ch = hsh(c + (47, 29)), the cell's own draw (which cells hold a bush or a clump)
    A      cd = |dv| (encoded cd / 2: 0..2; the shader reads up to 1.45)

The hashes take the cell modulo P, so the tile repeats every P cells (tussocks 2.2 m: 282 m; bushes 8 m: 1 km; canopy crowns
11 m: 1.4 km); the cells' sizes, spacing and draws are the shader's, so the look's statistics are kept, not its exact
pattern. Layers (the Texture2DArray's, in order):

    0 tussock  the sward's 2.2 m cells (rad 0.62, centres 0.15..0.85 into the cell)
    1 bush     the sward's 8 m cells (rad 0.14 + 0.38 h^1.6); the bushes' shadows read it too
    2 clump    the sward's 30 m cells (as the bushes, their own salts)
    3 canopy   the far woods' crowns (rad 0.52 + 0.3 h, centres 0.1..0.9); its three scales (11, 42, 150 m) all read it

Rerun:  python godot/tools/bake_ground_cells.py [--godot <Godot console exe>]
It writes godot/esper/cells/ground_cells.json (the parameters) and godot/esper/cells/ground_cells.res (through
godot/tools/bake_ground_cells.gd, headless). Without --godot it looks for KRATOR_GODOT, then Godot on PATH.
"""
import argparse
import json
import os
import shutil
import subprocess
import sys
import tempfile

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT_DIR = os.path.dirname(HERE)
OUT_DIR = os.path.join(GODOT_DIR, 'esper', 'cells')

P = 128      # cells a tile side
T = 8        # texels a cell side

# each layer: the salts of its centre (ox, oy), its radius (a constant, or the bush or canopy form), and its centre's spread
LAYERS = [
    {"name": "tussock", "ox": [5, 61], "oy": [83, 2], "rad": 0.62, "spread": [0.7, 0.15], "ch": [47, 29]},
    {"name": "bush", "ox": [5, 74], "oy": [83, 9], "rad": "bush", "rad_salt": [19, 3], "spread": [0.7, 0.15], "ch": [47, 29]},
    {"name": "clump", "ox": [5, 87], "oy": [83, 16], "rad": "bush", "rad_salt": [19, 3], "spread": [0.7, 0.15], "ch": [47, 29]},
    {"name": "canopy", "ox": [13, 7], "oy": [71, 29], "rad": "canopy", "rad_salt": [3, 91], "spread": [0.8, 0.1], "ch": [47, 29]},
]


def hsh(x, y):
    """es_ground.gdshader hsh, bit for bit: int32 products wrapped, then the uint mix"""
    x = np.asarray(x, dtype=np.int64)
    y = np.asarray(y, dtype=np.int64)
    h = ((x * 73856093) & 0xFFFFFFFF) ^ ((y * 19349663) & 0xFFFFFFFF)
    h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
    h = h ^ (h >> 16)
    return (h & 16777215).astype(np.float64) / 16777215.0


def bake_layer(L):
    n = P * T
    t = (np.arange(n, dtype=np.float64) + 0.5) / T
    px, py = np.meshgrid(t, t)            # px along x (columns), py along y (rows)
    fx = np.floor(px)
    fy = np.floor(py)
    best = np.full(px.shape, 1e9)
    bvx = np.zeros(px.shape)
    bvy = np.zeros(px.shape)
    bch = np.zeros(px.shape)
    for j in (-1, 0, 1):
        for i in (-1, 0, 1):
            cx = fx + i
            cy = fy + j
            wx = np.mod(cx, P).astype(np.int64)
            wy = np.mod(cy, P).astype(np.int64)
            s, b = L["spread"]
            ox = hsh(wx + L["ox"][0], wy + L["ox"][1]) * s + b
            oy = hsh(wx + L["oy"][0], wy + L["oy"][1]) * s + b
            if L["rad"] == "bush":
                rad = 0.14 + 0.38 * np.power(hsh(wx + L["rad_salt"][0], wy + L["rad_salt"][1]), 1.6)
            elif L["rad"] == "canopy":
                rad = 0.52 + 0.3 * hsh(wx + L["rad_salt"][0], wy + L["rad_salt"][1])
            else:
                rad = np.full(px.shape, float(L["rad"]))
            vx = (px - cx - ox) / rad
            vy = (py - cy - oy) / rad
            d = np.sqrt(vx * vx + vy * vy)
            m = d < best
            best = np.where(m, d, best)
            bvx = np.where(m, vx, bvx)
            bvy = np.where(m, vy, bvy)
            bch = np.where(m, hsh(wx + L["ch"][0], wy + L["ch"][1]), bch)
    enc = lambda v: np.clip(np.rint(v * 255.0), 0, 255).astype(np.uint8)
    rgba = np.stack([enc(bvx / 4.0 + 0.5), enc(bvy / 4.0 + 0.5), enc(bch), enc(best / 2.0)], axis=-1)
    return rgba


def find_godot(arg):
    for c in [arg, os.environ.get('KRATOR_GODOT'), shutil.which('godot'), shutil.which('Godot_v4.7.2-stable_win64_console.exe'),
              os.path.expanduser('~/Downloads/Godot_v4.7.2-stable_win64_console.exe')]:
        if c and os.path.exists(c):
            return c
    return None


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--godot', help='the Godot 4.7.2 console executable')
    a = ap.parse_args()
    godot = find_godot(a.godot)
    if godot is None:
        sys.exit('bake_ground_cells: no Godot found (pass --godot or set KRATOR_GODOT)')
    os.makedirs(OUT_DIR, exist_ok=True)
    tmp = tempfile.mkdtemp(prefix='ground_cells_')
    bins = []
    for k, L in enumerate(LAYERS):
        rgba = bake_layer(L)
        p = os.path.join(tmp, '%d_%s.bin' % (k, L['name']))
        rgba.tofile(p)
        bins.append(p)
        cd = rgba[..., 3].astype(np.float64) / 255.0 * 2.0
        print('bake_ground_cells: %-8s %dx%d, in a dome (cd < 1) %.1f%% of texels' % (L['name'], P * T, P * T, 100.0 * float(np.mean(cd < 1.0))))
    res = os.path.join(OUT_DIR, 'ground_cells.res')
    cmd = [godot, '--headless', '--path', GODOT_DIR, '--script', 'res://tools/bake_ground_cells.gd', '--',
           '--size=%d' % (P * T), '--out=' + res] + ['--layer=' + b for b in bins]
    r = subprocess.run(cmd, capture_output=True, text=True)
    sys.stdout.write(''.join(l + '\n' for l in r.stdout.splitlines() if 'bake_ground_cells' in l))
    shutil.rmtree(tmp, ignore_errors=True)
    if r.returncode != 0 or not os.path.exists(res):
        sys.stderr.write(r.stdout[-3000:] + r.stderr[-3000:])
        sys.exit('bake_ground_cells: the Godot step failed (%d)' % r.returncode)
    meta = {"tool": "godot/tools/bake_ground_cells.py", "tile_cells": P, "texels_per_cell": T, "size": P * T,
            "encoding": {"R": "dv.x / 4 + 0.5", "G": "dv.y / 4 + 0.5", "B": "ch = hsh(c + (47, 29))", "A": "cd / 2"},
            "hash": "es_ground.gdshader hsh, the cell taken modulo tile_cells", "layers": LAYERS}
    with open(os.path.join(OUT_DIR, 'ground_cells.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(meta, f, indent=1)
        f.write('\n')
    print('bake_ground_cells: wrote %s (%.1f MB) and ground_cells.json' % (os.path.relpath(res, GODOT_DIR).replace(os.sep, '/'), os.path.getsize(res) / 1e6))


if __name__ == '__main__':
    main()
