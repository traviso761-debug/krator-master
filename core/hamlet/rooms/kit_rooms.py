#!/usr/bin/env python3
"""core/hamlet/rooms/kit_rooms.py: each village house's ground storey as the Godot kit packs draw it -> kit-rooms.json.

The village houses are the Xanadu and Qiblai kits' pieces (core/hamlet's Xanadu row; godot/oidong/ov_village.gd's mix). The
packs (godot/data/kits/<kit>.glb.json, made by tools/kit_pack.py; git-ignored) carry each piece's `lighting`: its interior
box, the floor's height (habY0), the storeys' fixtures (floorY, ceilY) and its doors (portals). This writes, for every
piece in KEYS, the ground storey in the piece's own frame (origin at its plot centre on the ground, +z the front):

    { key: { kit, open, box: [x0, z0, x1, z1], floor, ceil, door: { x, z, w, h, side, out }, outer: [x0, z0, x1, z1], storeys } }

`open`: the kit draws no walls round it (a teahouse's pavilion): furnished, no liner.

`door` is the ground storey's street door (the portal on the floor nearest the front) moved onto the face of the box it
opens in (`side`: +z, -z, +x, -x); `out` is where the kit draws it, on the body's outer face. bake_rooms.js furnishes these
rooms (kits/interiors' placer); the hosts draw the room's liner inside the piece, its furniture and its walk. Run it after a
repack:

    python core/hamlet/rooms/kit_rooms.py [--kits <dir>]      # default godot/data/kits

The output is committed (the packs are not), so the bake runs in any checkout."""
import argparse, json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
OUT = os.path.join(HERE, 'kit-rooms.json')

# the pieces a village lays that someone lives or works in (core/hamlet 20 xanadu row; ov_village.gd KINDS, EXTRAS, QB_FOR)
KEYS = {
    'xanadu': ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_mid_a', 'xa_mid_b', 'xa_mid_c', 'xa_rich_a', 'xa_farmhouse',
               'xa_smithy', 'xa_workshop', 'xa_granary', 'xa_warehouse', 'xa_teahouse', 'xa_dairy', 'xa_wayside_shrine',
               'xa_temple', 'xa_watermill', 'xa_boatshed', 'xa_net_loft', 'xa_watch', 'xa_fermentary', 'xa_loom_house',
               'xa_reeling_house', 'xa_dye_works', 'xa_saffron_house', 'xa_tea_factory', 'xa_shops', 'xa_sorting_shed'],
    'qiblai': ['qb_row_poor', 'qb_row_mid', 'qb_row_rich', 'qb_corner_house', 'qb_workshop', 'qb_bakery', 'qb_butcher',
               'qb_weaver', 'qb_brewhouse', 'qb_granary', 'qb_shrine', 'qb_wheel_house', 'qb_gate_temple'],
}
MIN_SIDE = 2.4      # a box narrower than this (a shrine's niche) is no room
CEIL_MAX = 3.4      # a ground storey's clear height when the pack has no fixture for it
DOOR_UP = 1.5       # a street door's sill may stand this far over the pack's floor (a house on a plinth, up its steps)


def r3(v):
    return round(float(v), 3)


def room_of(kit, key, P):
    L = P.get('lighting') or {}
    ib, b = L.get('interiorBox'), L.get('bounds')
    if not ib or len(ib) < 6 or not b:
        return None
    hab = float(L.get('habY0', ib[1]))
    x0, z0, x1, z1 = float(ib[0]), float(ib[2]), float(ib[3]), float(ib[5])
    if x1 - x0 < MIN_SIDE or z1 - z0 < MIN_SIDE:
        return None
    # the street door: a door on the ground storey (its sill at the floor, or up a few steps: a house on a plinth), the
    # one nearest the front (+z). The room's floor is the door's sill: what the kit draws the threshold at
    doors = [p for p in L.get('portals', []) if p.get('kind') == 'door' and p.get('pos') and hab - 0.6 <= float(p['pos'][1]) <= hab + DOOR_UP]
    if not doors:
        return None
    d = max(doors, key=lambda p: float(p['pos'][2]))
    floor = max(hab, float(d['pos'][1]))
    ceils = [float(f['ceilY']) for f in L.get('fixtures', []) if f.get('ceilY') is not None and abs(float(f.get('floorY', -9)) - hab) < 0.3]
    ceil = min(ceils) if ceils else min(float(ib[4]), floor + CEIL_MAX)
    if ceil - floor < 2.2:
        ceil = floor + min(CEIL_MAX, max(2.4, float(ib[4]) - floor))
    dx, dz = float(d['pos'][0]), float(d['pos'][2])
    # the face of the box the door is cut through: the one it stands outside of, the farthest; else the nearest
    outside = {'+z': dz - z1, '-z': z0 - dz, '+x': dx - x1, '-x': x0 - dx}
    side = max(outside, key=outside.get)
    # a door drawn inside the box (a portico the box takes in: the rich house's, the temple's) moves that face of the room
    # to the door's plane, when the door is in the box's outer third (deeper, it is a court's door: the face stays)
    inset = -outside[side]
    span = (z1 - z0) if side in ('+z', '-z') else (x1 - x0)
    if 0 < inset < span / 3:
        if side == '+z':
            z1 = dz
        elif side == '-z':
            z0 = dz
        elif side == '+x':
            x1 = dx
        else:
            x0 = dx
    # where the kit's door stands (the passage's far end, the flight's head); a door deep inside the box (a court's door,
    # xa_mid_b's) is no street door: the room's own door, on its face, is
    out = [float(d['pos'][0]), float(d['pos'][2])]
    if inset >= span / 3:
        out = None
    w = min(float(d.get('w', 1.1)), 1.4)
    h = min(float(d.get('h', 2.1)), ceil - floor - 0.05)
    if side in ('+z', '-z'):
        dx = min(max(dx, x0 + w / 2 + 0.2), x1 - w / 2 - 0.2)
        dz = z1 if side == '+z' else z0
    else:
        dz = min(max(dz, z0 + w / 2 + 0.2), z1 - w / 2 - 0.2)
        dx = x1 if side == '+x' else x0
    # the passage runs straight out from the room's door: a kit door to one side of it (the butcher's, past the room's
    # end) is taken where the passage meets the body's face, within the door's width less a walker and the walk cells' reach (0.35)
    if out is not None:
        m = max(0.0, w / 2 - 0.35)
        if side in ('+z', '-z'):
            out[0] = min(max(out[0], dx - m), dx + m)
        else:
            out[1] = min(max(out[1], dz - m), dz + m)
    return {'kit': kit, 'open': not L.get('enclosed'), 'box': [r3(x0), r3(z0), r3(x1), r3(z1)], 'floor': r3(floor), 'ceil': r3(ceil),
            'door': {'x': r3(dx), 'z': r3(dz), 'w': r3(w), 'h': r3(h), 'side': side, 'out': [r3(v) for v in (out or (dx, dz))]},
            'outer': [r3(b[0]), r3(b[2]), r3(b[3]), r3(b[5])], 'storeys': int(L.get('storeys', 1))}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--kits', default=os.path.join(ROOT, 'godot', 'data', 'kits'))
    a = ap.parse_args()
    out, missing = {}, []
    for kit, keys in KEYS.items():
        path = os.path.join(a.kits, kit + '.glb.json')
        if not os.path.isfile(path):
            sys.exit('kit_rooms: no pack manifest %s (godot/data/kits is git-ignored: copy or link the packs)' % path)
        with open(path, encoding='utf-8') as f:
            protos = json.load(f)['prototypes']
        for key in keys:
            P = protos.get(key + '#0')
            R = room_of(kit, key, P) if P else None
            if R:
                out[key] = R
            else:
                missing.append(key)
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        json.dump({'note': 'core/hamlet/rooms/kit_rooms.py from the Godot kit packs; do not edit', 'rooms': out}, f, indent=1, sort_keys=True)
        f.write('\n')
    print('kit-rooms.json: %d rooms; no room: %s' % (len(out), ' '.join(missing) or 'none'))


if __name__ == '__main__':
    main()
