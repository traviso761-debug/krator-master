#!/usr/bin/env python3
"""Writes each cell's name on the prop audit's contact sheets: python label.py <dir> <name> [<name> ...] (what shots.gd wrote there)."""
import json
import os
import sys

from PIL import Image, ImageDraw, ImageFont

d = sys.argv[1]
for name in sys.argv[2:]:
    by = {}
    for r in json.load(open(os.path.join(d, name + '.json'), encoding='utf-8')):
        by.setdefault(r['sheet'], []).extend(r['cells'])
    for sheet, cells in by.items():
        p = os.path.join(d, sheet)
        im = Image.open(p).convert('RGB')
        q = ImageDraw.Draw(im)
        cell = 300 if im.width % 300 == 0 else im.width // 8
        f = ImageFont.truetype('arial.ttf', 15)
        for x, y, t in cells:
            x, y = x * cell + 4, y * cell + 2
            while t:
                k = len(t)
                while q.textlength(t[:k], f) > cell - 8:
                    k -= 1
                q.text((x, y), t[:k], 'white', f, stroke_width=2, stroke_fill='black')
                t, y = t[k:], y + 16
        im.save(p, quality=80)
