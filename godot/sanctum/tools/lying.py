#!/usr/bin/env python3
"""Stuffs that are made for lying flat (a floor, a yard, water, dye in a vat: their shaders set the normal from "up", or read a floor's plan), on faces that stand.

    python3 godot/sanctum/tools/lying.py <dump_tris dir> [zone ...] [--least=0.02]

Such a face is lit as if it lay, and whatever the shader draws on it (rings of drops, a skin that goes round) stands upright in the picture: eight widths of wet
cloth on a line looked like panes of glass with swirls in them, and nobody could say why. Reads what tools/dump_tris.gd wrote; a second or two a zone."""
import glob
import json
import os
import re
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import peep  # noqa: E402


def lying():
    """the shaders that set NORMAL from the world's up without asking the mesh for its own"""
    got = set()
    for f in glob.glob(os.path.join(peep.GODOT, '*', 'shaders', '*.gdshader')):
        code = re.sub(r'//.*', '', open(f, encoding='utf-8').read())
        frag = code[code.find('void fragment'):]
        if re.search(r'\bNORMAL\s*=[^;]*VIEW_MATRIX', frag) and re.search(r'vec3\s+up\b|vec3\([^()]*(\([^()]*\))?[^()]*,\s*1\.0\s*,', frag):
            got.add(os.path.basename(f))
    return got | {'sn_floor.gdshader', 'bn_stain.gdshader'}


def main():
    d = sys.argv[1]
    zones = [a for a in sys.argv[2:] if not a.startswith('--')]
    least = next((float(a[8:]) for a in sys.argv if a.startswith('--least=')), 0.02)
    fr = peep.frames(d)
    flat = lying()
    print('lying:', ' '.join(sorted(flat)))
    for z in zones or sorted(fr):
        out = []
        for row, v, t, places in peep.surfaces(d, z, z, fr, True, False):
            if row['sh'] not in flat or not len(t):
                continue
            for m, o in places[:400]:
                p = v @ m + o
                a, b, c = p[t[:, 0]], p[t[:, 1]], p[t[:, 2]]
                n = np.cross(b - a, c - a)
                s = np.linalg.norm(n, axis=1) + 1e-12
                up = np.abs(n[:, 1]) / s < 0.5
                area = s[up].sum() * 0.5
                if area >= least:
                    j = np.argmax(np.where(up, s, 0))
                    q = (a[j] + b[j] + c[j]) / 3
                    out.append((area, row['name'], row['key'], q))
        out.sort(key=lambda e: -e[0])
        print('== %s: %d' % (z, len(out)))
        for area, name, key, q in out[:12]:
            print('  %8.2f m2  %s [%s] at (%.2f, %.2f, %.2f)' % (area, name, key, *q))


main()
