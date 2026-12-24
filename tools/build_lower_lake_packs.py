#!/usr/bin/env python3
"""Export Lower Lake hollow override packs & room records strictly into godot/data/lower-lake-survey/.

NEVER touches donor packs under godot/data/kits/, godot/data/xanadu-lake/kits/, or godot/data/qiblai/chapels/.
Outputs:
  godot/data/lower-lake-survey/kits/xanadu-temples.glb (+ .glb.json)
  godot/data/lower-lake-survey/kits/qiblai.glb (+ .glb.json)
  godot/data/lower-lake-survey/kits/xanadu-garden.glb (+ .glb.json)
  godot/data/lower-lake-survey/kits/xanadu.glb (+ .glb.json)
  godot/data/lower-lake-survey/lower-lake-rooms.json
"""
import json
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..'))
sys.path.insert(0, HERE)
import kit_pack  # noqa: E402

OUT_DIR = os.path.join(ROOT, 'godot', 'data', 'lower-lake-survey')
KITS_OUT = os.path.join(OUT_DIR, 'kits')
ROOMS_OUT = os.path.join(OUT_DIR, 'lower-lake-rooms.json')
CHAPELS_JSON = os.path.join(ROOT, 'godot', 'data', 'qiblai', 'chapels', 'chapels.json')

# Keys exported into godot/data/lower-lake-survey/kits/
TEMPLES_KEYS = ['xa_temple_grand', 'xa_temple_grand_hall']
QIBLAI_KEYS = [
    'qb_monastery', 'qb_monastery_half',
    'qb_gate_market_half',
    'qb_hall_decree', 'qb_guild_gold',
    'qb_court_house', 'qb_caravanserai', 'qb_hostel',
]
GARDEN_KEYS = [
    'xa_grand_temple_gold', 'xa_monastery_white', 'xa_monastery_violet',
    'xa_harbour_warehouse', 'xa_mint_hall', 'xa_assessors_hall', 'xa_treasury',
    'xa_rich_a_badgir', 'xa_rich_c_badgir', 'xa_mid_a_badgir', 'xa_house_turk_a_badgir',
]
XANADU_KEYS = [
    'xa_customs_house', 'xa_serai', 'xa_tea_factory', 'xa_latex_house',
    'xa_poor_b_badgir', 'xa_mid_b_badgir', 'xa_house_turk_b_badgir',
]


def _r3(v):
    return round(float(v), 3)


def build_temple_room_records():
    """Generate clean room & walk records for xa_temple_grand#0..7 from chapels.json."""
    with open(CHAPELS_JSON, encoding='utf-8') as fh:
        doc = json.load(fh)
    out = {}
    for c in doc.get('chapels', []):
        ch = c.get('chapel', {})
        if ch.get('key') != 'xa_temple_grand':
            continue
        v = int(ch.get('v', 0))
        h = c.get('hall', {})
        door = ch.get('door', [0, 0, 0])
        hdoor = h.get('door', {'w': 1.6, 'h': 3.0, 'z': 0.0})
        nave = h['nave']
        sanc = h['sanctum']
        portal = h['portal']
        floor_y = _r3(door[1])
        t = _r3(nave.get('t', 0.7))
        nx0, nx1, nz0, nz1, nh = _r3(nave['x0']), _r3(nave['x1']), _r3(nave['z0']), _r3(nave['z1']), _r3(nave['h'])
        sx0, sx1, sz0, sz1, sh = _r3(sanc['x0']), _r3(sanc['x1']), _r3(sanc['z0']), _r3(sanc['z1']), _r3(sanc['h'])
        pw, ph, pz = _r3(portal['w']), _r3(portal['h']), _r3(portal['z'])
        dw, dh, dz = _r3(hdoor['w']), _r3(hdoor['h']), _r3(hdoor['z'])
        # Exact door & portal x=0; include portal passage room so nave <-> portal <-> sanctum connects cleanly
        rooms = [
            {
                'id': 'nave', 'kind': 'hall', 'level': 0,
                'y': floor_y, 'h': nh,
                'box': [nx0, nz0, nx1, nz1],
                'open': True,
                'doors': [
                    {'id': 'entry', 'at': [0.0, _r3(nz1)], 'w': dw, 'h': dh, 'to': 'street', 'n': [0, -1]},
                    {'id': 'portal', 'at': [0.0, _r3(nz0)], 'w': pw, 'h': ph, 'to': 'portal', 'n': [0, 1]},
                ],
            },
            {
                'id': 'portal', 'kind': 'passage', 'level': 0,
                'y': floor_y, 'h': ph,
                'box': [_r3(-pw * 0.5), sz1, _r3(pw * 0.5), nz0],
                'open': True,
                'doors': [
                    {'id': 'to_nave', 'at': [0.0, _r3(nz0)], 'w': pw, 'h': ph, 'to': 'nave', 'n': [0, -1]},
                    {'id': 'to_sanctum', 'at': [0.0, _r3(sz1)], 'w': pw, 'h': ph, 'to': 'sanctum', 'n': [0, 1]},
                ],
            },
            {
                'id': 'sanctum', 'kind': 'sanctum', 'level': 0,
                'y': floor_y, 'h': sh,
                'box': [sx0, sz0, sx1, sz1],
                'open': True,
                'doors': [
                    {'id': 'portal', 'at': [0.0, _r3(sz1)], 'w': pw, 'h': ph, 'to': 'portal', 'n': [0, -1]},
                ],
            },
        ]
        # Build volumetric wall blocks matching the nave/sanctum shell (gapped at doors/portal)
        blocks = []
        def add_wall_x(x0, x1, zc, y0, y1, gap_w=0.0, gap_h=0.0):
            z0, z1 = _r3(zc - t * 0.5), _r3(zc + t * 0.5)
            if gap_w <= 0.0:
                blocks.append([_r3(x0), _r3(x1), z0, z1, _r3(y0), _r3(y1)])
                return
            hw = gap_w * 0.5
            if -hw > x0 + 0.05:
                blocks.append([_r3(x0), _r3(-hw), z0, z1, _r3(y0), _r3(y1)])
            if x1 > hw + 0.05:
                blocks.append([_r3(hw), _r3(x1), z0, z1, _r3(y0), _r3(y1)])
            if y1 > y0 + gap_h + 0.05:
                blocks.append([_r3(-hw), _r3(hw), z0, z1, _r3(y0 + gap_h), _r3(y1)])

        # Nave outer walls (leave side opening on spoke 4 Turquoise's Light Wall? Keep wall block with glazing)
        blocks.append([_r3(nx0 - t), _r3(nx0), nz0, nz1, floor_y, _r3(floor_y + nh)])
        blocks.append([_r3(nx1), _r3(nx1 + t), nz0, nz1, floor_y, _r3(floor_y + nh)])
        add_wall_x(nx0 - t, nx1 + t, nz1 + t * 0.5, floor_y, floor_y + nh, dw, dh)
        add_wall_x(nx0 - t, nx1 + t, pz, floor_y, floor_y + nh, pw, ph)
        # Sanctum outer walls
        blocks.append([_r3(sx0 - t), _r3(sx0), sz0, sz1, floor_y, _r3(floor_y + sh)])
        blocks.append([_r3(sx1), _r3(sx1 + t), sz0, sz1, floor_y, _r3(floor_y + sh)])
        add_wall_x(sx0 - t, sx1 + t, sz0 - t * 0.5, floor_y, floor_y + sh)
        floors = [
            {'pts': [[nx0, nz0], [nx1, nz0], [nx1, nz1], [nx0, nz1]], 'y': floor_y},
            {'pts': [[sx0, sz0], [sx1, sz0], [sx1, sz1], [sx0, sz1]], 'y': floor_y},
        ]
        # Porch / entry ramp if elevated (e.g. spoke 6 Violet stacked plan at y=5.04)
        strips = []
        if floor_y > 0.6:
            strips.append({'a': [0.0, _r3(nz1 + 11.0), 0.0], 'b': [0.0, _r3(nz1 + 0.6), floor_y], 'w': 3.6})
        elif _r3(door[2]) > nz1 + 1.5:
            # Court or long approach plinth flush with floor_y
            floors.append({'pts': [[-3.2, nz1], [3.2, nz1], [3.2, _r3(door[2] + 0.5)], [-3.2, _r3(door[2] + 0.5)]], 'y': floor_y})
            strips.append({'a': [0.0, _r3(door[2] + 4.0), 0.0], 'b': [0.0, _r3(door[2] + 0.4), floor_y], 'w': 3.2})
        else:
            strips.append({'a': [0.0, _r3(door[2] + 4.0), 0.0], 'b': [0.0, _r3(nz1 + 0.6), floor_y], 'w': 3.2})
        out[f'xa_temple_grand#{v}'] = {
            'hollow': True,
            'rooms': rooms,
            'walk': {'blocks': blocks, 'floors': floors, 'strips': strips},
            'elevated': [],
        }
    return out


def main():
    only_qiblai = '--only-qiblai' in sys.argv
    only_xanadu = '--only-xanadu' in sys.argv
    os.makedirs(KITS_OUT, exist_ok=True)
    if not only_qiblai and not only_xanadu:
        # 1. xanadu-temples (in-memory hollow override — NEVER mutates tools/kit_pack.py!)
        kit_pack.KIT_BY_ID['xanadu-temples']['proto_opts'] = {'lit': True, 'hollow': True}
        print('=== Exporting xanadu-temples (hollow, variants=8) ===', flush=True)
        s = kit_pack.export_kit_glbs(KITS_OUT, ['xanadu-temples'], variants=8, only_keys=TEMPLES_KEYS, no_menu=True)
        print(json.dumps(s, indent=2), flush=True)

    if not only_xanadu:
        # 2. qiblai (variants=8 for all 8 spoke monasteries; --no-menu avoids unrelated qb_mod options)
        print('=== Exporting qiblai (hollow, variants=8) ===', flush=True)
        s = kit_pack.export_kit_glbs(KITS_OUT, ['qiblai'], variants=8, only_keys=QIBLAI_KEYS, no_menu=True)
        print(json.dumps(s, indent=2), flush=True)

    if not only_qiblai:
        # 3. xanadu-garden (variants=3 for xa_harbour_warehouse#0..2 and Gihon/Kirstabal monuments & badgirs)
        print('=== Exporting xanadu-garden (hollow, variants=3) ===', flush=True)
        s = kit_pack.export_kit_glbs(KITS_OUT, ['xanadu-garden'], variants=3, only_keys=GARDEN_KEYS, no_menu=True)
        print(json.dumps(s, indent=2), flush=True)

        # 4. xanadu (xa_customs_house, xa_serai, xa_tea_factory, xa_latex_house + 3 Kirstabal badgir twins)
        # Note: those 3 badgir twins live in kits-manifest.json under 'xanadu', not 'xanadu-garden'.
        print('=== Exporting xanadu (hollow, variants=2) ===', flush=True)
        s = kit_pack.export_kit_glbs(KITS_OUT, ['xanadu'], variants=2, only_keys=XANADU_KEYS, no_menu=True)
        print(json.dumps(s, indent=2), flush=True)

    # 5. Build lower-lake-rooms.json via tools/kit_rooms.py against our newly exported GLBs
    print('=== Building lower-lake-rooms.json ===', flush=True)
    wanted_bases = set(QIBLAI_KEYS + GARDEN_KEYS + XANADU_KEYS)
    with tempfile.TemporaryDirectory() as td:
        full_rooms = os.path.join(td, 'rooms.json')
        cmd = [
            sys.executable, os.path.join(HERE, 'kit_rooms.py'),
            'xanadu', 'xanadu-lake', 'qiblai',
            '--out', full_rooms,
            '--pack', os.path.join(KITS_OUT, 'qiblai.glb'),
            '--pack', os.path.join(KITS_OUT, 'xanadu-garden.glb'),
            '--pack', os.path.join(KITS_OUT, 'xanadu.glb'),
        ]
        res = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True, encoding='utf-8')
        if res.returncode != 0:
            raise RuntimeError(f'kit_rooms.py failed:\n{res.stderr[-3000:] or res.stdout[-3000:]}')
        print(res.stdout[-1500:], flush=True)
        with open(full_rooms, encoding='utf-8') as fh:
            raw = json.load(fh)

    keep = {}
    for k, v in raw.get('items', {}).items():
        base = k.split('#', 1)[0]
        if base in wanted_bases:
            keep[k] = v

    # Merge grand chapel room records
    temple_items = build_temple_room_records()
    keep.update(temple_items)

    out_doc = {
        'sets': ['xanadu', 'qiblai', 'xanadu-temples'],
        'packs': ['lower-lake-survey/kits/qiblai.glb', 'lower-lake-survey/kits/xanadu-garden.glb',
                  'lower-lake-survey/kits/xanadu.glb', 'lower-lake-survey/kits/xanadu-temples.glb'],
        'items': keep,
    }
    with open(ROOMS_OUT, 'w', encoding='utf-8', newline='\n') as fh:
        json.dump(out_doc, fh, separators=(',', ':'), ensure_ascii=False)

    print(f'=== Wrote {ROOMS_OUT} with {len(keep)} items ===', flush=True)
    for k in sorted(keep.keys()):
        it = keep[k]
        rms = it.get('rooms', [])
        op = sum(1 for r in rms if r.get('open'))
        print(f'  {k:32s} hollow={str(it.get("hollow")):5s} open={op}/{len(rms)}')

    for fn in sorted(os.listdir(KITS_OUT)):
        p = os.path.join(KITS_OUT, fn)
        print(f'  FILE {fn:32s} {os.path.getsize(p)/1024/1024:.2f} MB')


if __name__ == '__main__':
    main()
