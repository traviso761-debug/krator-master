#!/usr/bin/env python3
"""Compose the 12 Vulkan Forward+ renders of `res://ys.tscn` into two labelled contact sheets:
  1. `godot/krator/look/sheets/ys-1-krabi-lagoon-day.jpg`  (Cells 01-06: Open Krabi Lagoon, Drowned Skyscraper Forest & Original Landmarks)
  2. `godot/krator/look/sheets/ys-2-ecotones-and-dusk.jpg` (Cells 07-12: Pharos on Ruined Warden, Arena/Market, Sunk Ruins, Hongs & Dusk)
"""
import json
import os
import sys
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..'))
SHEETS_DIR = os.path.join(ROOT, 'godot', 'krator', 'look', 'sheets')

SHOTS = [
    # Sheet 1: Wide-Open Krabi Lagoon, Drowned Barnacled Skyscraper Forest & Original Hykkousoi Landmarks
    {
        'id': '01', 'hour': 10.3,
        'eye': [19.0, 14.5, -106.0], 'at': [56.0, 36.0, 205.0],
        'label': '01 · Opening View: Bone-Rib Drawbridge -> Original Amphitriton & Drowned Skyscraper Skyline',
    },
    {
        'id': '02', 'hour': 10.8,
        'eye': [-440.0, 178.0, -330.0], 'at': [140.0, 28.0, 480.0],
        'label': '02 · Wide-Open Krabi Lagoon Panorama: 38 Ruined Barnacled Skyscrapers & 12 Half-Sunk Ruins',
    },
    {
        'id': '03', 'hour': 11.1,
        'eye': [-135.0, 26.0, 315.0], 'at': [145.0, 42.0, 630.0],
        'label': '03 · Signature Drowned Skyscraper Canyon: Ruined Struts, Climbing Barnacles, Coral Pods & L1/L2 Spans',
    },
    {
        'id': '04', 'hour': 11.0,
        'eye': [132.0, 24.0, 92.0], 'at': [252.0, 18.0, 225.0],
        'label': '04 · Original Temple of the Tides & Library of Ys on Shell-Walled Moles Amid Drowned Towers',
    },
    {
        'id': '05', 'hour': 15.2,
        'eye': [848.0, 94.0, 782.0], 'at': [830.0, 88.0, 970.0],
        'label': "05 · Original Temple of the Winds Fused via SDF Coral Collar onto The Winds' Sea-Stack",
    },
    {
        'id': '06', 'hour': 15.5,
        'eye': [-405.0, 92.0, 835.0], 'at': [-560.0, 94.0, 990.0],
        'label': "06 · The Sentinel Stack: Original Archon's Citadel & Treasury Overlooking the Outer Lagoon",
    },
    # Sheet 2: Ruined Pharos, Marine Arena & Main Market, Half-Sunk Ruins, Hongs & Golden Dusk
    {
        'id': '07', 'hour': 14.8,
        'eye': [35.0, 78.0, 845.0], 'at': [215.0, 118.0, 1085.0],
        'label': '07 · The Pharos of Ys: Ruined skyH Warden Keep Encrusted in Barnacles + Seated Pharos Crown',
    },
    {
        'id': '08', 'hour': 10.5,
        'eye': [45.0, 46.0, -45.0], 'at': [42.0, 16.0, -195.0],
        'label': '08 · Mainland Waterfront: Original Marine Arena, Main Market Hall, Guilds & k-Guilin Fenglin',
    },
    {
        'id': '09', 'hour': 11.4,
        'eye': [310.0, 34.0, 330.0], 'at': [510.0, 12.0, 560.0],
        'label': '09 · Half-Sunk Un-Podded Ancient Civic Ruins & Barnacled Stumps in Clear Turquoise Shallows',
    },
    {
        'id': '10', 'hour': 10.6,
        'eye': [935.0, 58.0, 472.0], 'at': [1160.0, 18.0, 620.0],
        'label': '10 · The Sacred Hong on the East Bay Perimeter: Waterline Sea-Cave Arch & Ring-Stack Caldera',
    },
    {
        'id': '11', 'hour': 15.0,
        'eye': [-710.0, 38.0, 492.0], 'at': [-910.0, 14.0, 410.0],
        'label': '11 · West Headland Naval Wet-Pen Hong: Boom Chain, Military Sheds, Hexareme & Triremes',
    },
    {
        'id': '12', 'hour': 18.30,
        'eye': [-85.0, 38.0, 25.0], 'at': [85.0, 38.0, 355.0],
        'label': '12 · Golden Dusk Over Ys: Original Amphitriton, Glow-Pearl Lanterns & Drowned Skyscraper Forest',
    },
]


def write_batch_json(out_dir: str) -> str:
    os.makedirs(out_dir, exist_ok=True)
    jobs = []
    for s in SHOTS:
        jobs.append({
            'out': os.path.join(out_dir, f"cell_{s['id']}.png"),
            'wait': 3,
            'hour': s['hour'],
            'clock_rate': 0.0,
            'eye': s['eye'],
            'at': s['at'],
            'fly': True,
            'hide_ui': True,
        })
    bp = os.path.join(out_dir, 'ys_shot_batch.json')
    with open(bp, 'w', encoding='utf-8') as f:
        json.dump(jobs, f, indent=2)
    return bp


def compose_sheet(out_dir: str, subset, out_jpg: str, title: str):
    cw, ch = 640, 380
    cols, rows = 2, 3
    pad = 14
    hdr = 52
    W = cols * cw + (cols + 1) * pad
    H = hdr + rows * (ch + 32) + (rows + 1) * pad
    canvas = Image.new('RGB', (W, H), (16, 22, 26))
    draw = ImageDraw.Draw(canvas)
    try:
        f_title = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 20)
        f_lbl = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 13)
    except Exception:
        f_title = ImageFont.load_default()
        f_lbl = f_title

    draw.text((pad, 15), title, fill=(235, 228, 210), font=f_title)
    for idx, s in enumerate(subset):
        r = idx // cols
        c = idx % cols
        x0 = pad + c * (cw + pad)
        y0 = hdr + pad + r * (ch + 32 + pad)
        img_p = os.path.join(out_dir, f"cell_{s['id']}.png")
        if os.path.exists(img_p):
            im = Image.open(img_p).convert('RGB').resize((cw, ch), Image.Resampling.LANCZOS)
            canvas.paste(im, (x0, y0))
        draw.rectangle([x0, y0 + ch, x0 + cw, y0 + ch + 28], fill=(26, 36, 42))
        draw.text((x0 + 8, y0 + ch + 6), s['label'], fill=(220, 234, 230), font=f_lbl)

    os.makedirs(os.path.dirname(out_jpg), exist_ok=True)
    canvas.save(out_jpg, 'JPEG', quality=92)
    print('wrote', out_jpg)


def main():
    out_dir = sys.argv[1] if len(sys.argv) > 1 else '/tmp/ys_showcase'
    if '--write-batch' in sys.argv:
        print(write_batch_json(out_dir))
        return
    compose_sheet(
        out_dir, SHOTS[:6],
        os.path.join(SHEETS_DIR, 'ys-1-krabi-lagoon-day.jpg'),
        'YS REDESIGN v2 (GODOT 4.7.2) — OPEN KRABI LAGOON, 38 RUINED BARNACLED SKYSCRAPERS & ORIGINAL LANDMARKS',
    )
    compose_sheet(
        out_dir, SHOTS[6:],
        os.path.join(SHEETS_DIR, 'ys-2-ecotones-and-dusk.jpg'),
        'YS REDESIGN v2 (GODOT 4.7.2) — RUINED PHAROS, MARINE ARENA, HALF-SUNK RUINS, HONGS & GOLDEN DUSK',
    )


if __name__ == '__main__':
    main()
