#!/usr/bin/env python3
"""tools/pack/scenes.py: pack 2's four scenes, as instance lists any engine places (ASSET-PACK-PLANS.md 1.1, 3).

A scene is a camp from camp.py dressed by rule: its common (a fire, or the well) at the hearth, gear set by each
tent's role about its door, the beasts tethered at the picket rails facing them, the herd downwind, the wagons
parked by the way in. Every piece takes the first spot of a fixed search that keeps it `GAP` metres from every
other by footprint (camp.py's exact test), so the scene is the same on every run and audit.overlaps is 0.

  scene = build(man, spec)    -> {name, title, records: [{id, role, piece, file, x, y, z, ry, footprint}],
                                  lights: [...], cameras: [...], short: [...], audit}
  write_all(pack_dir, man)    -> Scenes/<name>.json for each of SCENES

Lights are warm point lights at each tent's Socket_Hearth and Socket_Lamp and above each fire, brazier and lantern;
cameras an overview from the way in and one at eye height. Standard library only.
"""
import json
import math
import os

import camp

GAP = 0.35
FIRE = ('campfire', 'fire_pit', 'stone_fire_pit', 'coffee_hearth', 'roasting_spit', 'camp_cauldron', 'kettle_tripod',
        'brazier', 'brazier_tall')
LAMP = ('floor_lantern', 'hanging_lantern', 'lantern_pole')
# gear by a tent's role: (piece, where), where is beside the door on the left or right, or out in front of it
DRESS = {
    'leader': [('armour_stand', 'left'), ('brazier_tall', 'right'), ('lantern_pole', 'front'), ('travel_chest', 'left'),
               ('rug_roll', 'right'), ('saddle_rack', 'left')],
    'council': [('camp_bench', 'front'), ('floor_lantern', 'left'), ('folding_table', 'front'), ('camp_bench', 'front'),
                ('travel_chest', 'right')],
    # a sleeping tent takes two or three of these in turn (build), so no two neighbours are dressed alike
    'sleep': [('waterskin_full', 'left'), ('travel_chest', 'right'), ('bedroll', 'front'), ('pots_in_net', 'left'),
              ('rug_roll', 'right'), ('waterskin_empty', 'left'), ('saddlebags', 'right'), ('bedroll_quilted', 'front'),
              ('hide_bucket', 'left'), ('saddlebags_striped', 'right'), ('pelt_mat', 'front'), ('cookpot', 'left')],
    'mess': [('camp_cauldron', 'front'), ('camp_bench', 'left'), ('woodpile', 'right'), ('stew_pot', 'front'),
             ('cookpot', 'front'), ('hide_bucket', 'left'), ('pots_in_net', 'right'), ('kettle_tripod', 'front')],
    'store': [('travel_chest', 'left'), ('pots_in_net', 'right'), ('rug_roll', 'front'), ('travel_chest', 'right'),
              ('waterskin_full', 'left'), ('woodpile', 'front')],
    'guard': [('brazier', 'front'), ('armour_stand', 'left'), ('floor_lantern', 'right'), ('waterskin_full', 'left')],
    'workshop': [('woodpile', 'left'), ('folding_table', 'front'), ('saddle_trestle', 'right'), ('hide_bucket', 'front')],
    'latrine': [('hide_bucket', 'front')],
}
# what a picket line has beside the rail (hay and water at its ends) and by its shelter (the tack)
RAIL_ENDS = ('hay_rack', 'hide_bucket')
SCENES = {
    'caravan_halt_at_a_well': {
        'title': 'A caravan halt at a well',
        'camp': ('desert', 'halt', 40), 'centre': 'well_head', 'centre_at': 'road_end',
        'seats': ['waterskin_full', 'hide_bucket', 'waterskin_full', 'hide_bucket'],
        'common': ['waterskin_stand', 'saddle_rack_camel', 'saddlebags_striped', 'rug_roll', 'waterskin_empty',
                   'saddle_rack_camel', 'saddlebags'],
        # coffee by the well, on either side of the road
        'fires': [{'piece': 'coffee_hearth', 'at': (8.5, -4.0),
                   'seats': ['pelt_mat', 'tray_table', 'pelt_mat', 'saddlebags_striped', 'pelt_mat']},
                  {'piece': 'fire_pit', 'at': (-8.5, -4.0),
                   'seats': ['bedroll', 'cookpot', 'bedroll_quilted', 'pots_in_net']}],
        'beasts': [('dromedary_full_load', 3), ('dromedary_half_load', 3), ('camel_bale_load', 2), ('dromedary', 2),
                   ('donkey_waterskins', 2), ('donkey_water_jars', 1)],
        'tack': ['saddle_rack_camel', 'saddle_rack_camel', 'saddlebags', 'waterskin_stand'],
        'herd': [('goat', 6)], 'wagons': ['camel_cart', 'hand_cart'],
    },
    'mercenary_camp': {
        'title': 'A mercenary camp',
        'camp': ('army', 'rows', 40), 'centre': 'campfire', 'centre_at': 'head',
        'seats': ['camp_bench', 'camp_bench', 'camp_bench', 'saddlebags'],
        'common': ['map_table', 'roasting_spit', 'kettle_tripod', 'woodpile', 'armour_stand', 'brazier_tall',
                   'travel_chest', 'armour_stand', 'lantern_pole'],
        'fires': [{'piece': 'brazier', 'at': (-9.0, 3.0), 'seats': ['camp_bench', 'folding_table', 'travel_chest']},
                  {'piece': 'brazier', 'at': (9.0, 3.0), 'seats': ['camp_bench', 'armour_stand', 'saddlebags']}],
        'beasts': [('horse_riding_saddle', 6), ('horse_pack_load', 2), ('mule_pack_load', 3), ('mule_pannier_saddle', 1)],
        'tack': ['saddle_trestle', 'saddle_rack_horse', 'saddle_rack_horse', 'saddle_rack', 'saddlebags'],
        'herd': [], 'wagons': ['covered_wagon', 'open_wagon', 'cask_dray'],
    },
    'nomad_ring_camp': {
        'title': 'A nomad ring camp',
        'camp': ('steppe', 'ring', 40), 'centre': 'stone_fire_pit', 'centre_at': 'hearth',
        'seats': ['pelt_mat', 'pelt_mat', 'bedroll_quilted', 'pelt_mat', 'pelt_mat', 'saddlebags'],
        'common': ['camp_cauldron', 'roasting_spit', 'skin_churn_tripod', 'saddle_rack_horse', 'saddle_rack',
                   'woodpile', 'waterskin_stand', 'pots_in_net', 'kettle_tripod'],
        'fires': [{'piece': 'fire_pit', 'at': (-10.0, -6.0), 'seats': ['pelt_mat', 'cookpot', 'pelt_mat', 'stew_pot']},
                  {'piece': 'fire_pit', 'at': (10.0, -6.0), 'seats': ['pelt_mat', 'skin_churn_tripod', 'hide_bucket']}],
        'beasts': [('horse', 4), ('horse_riding_saddle', 2), ('yak_caravan_load', 2), ('yak_pack_load', 2)],
        'tack': ['saddle_rack_horse', 'saddle_rack_horse', 'saddlebags_striped'],
        'herd': [('sheep', 10), ('goat', 6), ('herding_dog', 1)], 'wagons': ['felt_cart', 'bowtop_wagon'],
    },
    'expedition_base': {
        'title': 'An expedition base',
        'camp': ('expedition', 'horseshoe', 12), 'centre': 'campfire', 'centre_at': 'hearth',
        'seats': ['camp_bench', 'travel_chest', 'camp_bench', 'bedroll'],
        'common': ['map_table', 'folding_table', 'kettle_tripod', 'travel_chest', 'waterskin_stand', 'lantern_pole',
                   'woodpile', 'saddle_trestle', 'pots_in_net'],
        'fires': [],
        'beasts': [('mule_pannier_saddle', 2), ('mule_pack_load', 2), ('donkey_waterskins', 2)],
        'tack': ['saddle_rack', 'saddlebags', 'travel_chest'],
        'herd': [], 'wagons': ['hand_cart', 'plank_cart'],
    },
}

def _rot(x, z, ry):
    c, s = math.cos(ry), math.sin(ry)
    return c * x + s * z, -s * x + c * z


def _to_box(px, pz, r):
    """Distance from the point (px, pz) to a placed piece's footprint (0 inside it), in camp.corners' frame."""
    c, s = math.cos(r['ry']), math.sin(r['ry'])
    dx, dz = px - r['x'], pz - r['z']
    u, v = c * dx - s * dz - r['cx'], s * dx + c * dz - r['cz']
    ou, ov = max(0.0, abs(u) - r['w'] / 2.0), max(0.0, abs(v) - r['d'] / 2.0)
    return math.hypot(ou, ov)


def _spiral(step=0.6, rings=14):
    """Offsets (dx, dz) out from an anchor: the anchor first, then rings of 8k points, nearest first."""
    out = [(0.0, 0.0)]
    for k in range(1, rings + 1):
        n = 8 * k
        for j in range(n):
            a = 2 * math.pi * j / n
            out.append((math.cos(a) * k * step, math.sin(a) * k * step))
    return out


SPIRAL = _spiral()


def build(man, name, spec):
    pieces = {p['id']: p for p in man['pieces']}
    style, formation, heads = spec['camp']
    base = camp.layout(man, heads, style, formation)
    placed = [dict(r, y=0.0, **r['footprint']) for r in base['records']]
    short = list(base['short'])
    count = {}

    halt = formation == 'halt'

    def put(pid, role, ax, az, ry, keep_road=None):
        """The first spot of the search about (ax, az) clear of everything; in a halt nothing but the centre stands
        on the road (|x| < 3)."""
        if pid not in pieces:
            raise KeyError('scene %s names %s, which the pack does not have' % (name, pid))
        keep_road = halt if keep_road is None else keep_road
        w, d, fx, fz = camp.footprint(pieces[pid])
        for dx, dz in SPIRAL:
            r = {'role': role, 'piece': pid, 'file': pieces[pid]['file'], 'x': ax + dx, 'y': 0.0, 'z': az + dz,
                 'ry': ry, 'w': w, 'd': d, 'cx': fx, 'cz': fz}
            if keep_road and any(abs(q[0]) < 3.0 for q in camp.corners(r)):
                continue
            if all(not camp.overlaps(r, q, GAP) for q in placed):
                count[pid] = count.get(pid, 0) + 1
                r['id'] = '%s_%d' % (pid, count[pid])
                placed.append(r)
                return r
        short.append(pid)
        return None

    tents = list(placed)
    # where the common is: the hearth, the far end of the road, or before the leader's door
    if spec['centre_at'] == 'road_end':
        cx, cz = 0.0, max(max(q[1] for q in camp.corners(t)) for t in tents) + 9.0
    elif spec['centre_at'] == 'head':
        # an army's parade ground: past the head of its streets, the far end from the way in
        lines = [t for t in tents if t['role'] not in camp.OUTSIDE]
        xs = [q[0] for t in lines for q in camp.corners(t)]
        cx = (min(xs) + max(xs)) / 2.0
        cz = min(q[1] for t in lines for q in camp.corners(t)) - 9.0
    else:
        cx, cz = 0.0, 0.0
    centre = put(spec['centre'], 'common', cx, cz, 0.0, keep_road=False)

    def ring_about(ax0, az0, items, rad, role, turn=0.3):
        """Items in a ring about (ax0, az0), each turned to face it."""
        for k, pid in enumerate(items):
            a = 2 * math.pi * k / len(items) + turn
            ax, az = ax0 + math.cos(a) * rad, az0 + math.sin(a) * rad
            put(pid, role, ax, az, math.atan2(ax0 - ax, az0 - az))

    reach0 = max(centre['w'], centre['d']) / 2.0 if centre else 0.6
    # the seats close about the fire (or the well's buckets), the working gear in a ring outside them
    ring_about(cx, cz, spec.get('seats', []), reach0 + 1.4, 'common', 0.0)
    ring_about(cx, cz, spec['common'], reach0 + 3.6, 'common', 0.3)
    # the other fires, each with its own seats: where people sit apart from the common
    for f in spec.get('fires', []):
        fr = put(f['piece'], 'common', cx + f['at'][0], cz + f['at'][1], 0.0)
        if fr:
            ring_about(fr['x'], fr['z'], f['seats'], max(fr['w'], fr['d']) / 2.0 + 1.2, 'common', 0.5)
    # gear by each tent's door
    seen = {}
    for t in tents:
        gear = DRESS.get(t['role'], [])
        if not gear:
            continue
        p = pieces[t['piece']]
        door = next((s['position'] for s in p.get('sockets', []) if s['name'] == 'Socket_Door'), None)
        front = (door[0], door[2]) if door else (t['cx'], t['cz'] + t['d'] / 2.0)
        lo, hi = p['bounds']['min'], p['bounds']['max']
        n = seen.get(t['role'], 0)
        seen[t['role']] = n + 1
        # a sleeping tent takes two or three pieces in turn, the others all theirs
        take = gear if t['role'] != 'sleep' else [gear[(3 * n + 5 * k) % len(gear)] for k in range(2 + n % 2)]
        for pid, where in take:
            if where == 'front':
                lx, lz = front[0], hi[2] + 1.2
            else:
                lx = (lo[0] - 0.9) if where == 'left' else (hi[0] + 0.9)
                lz = hi[2] - 0.6
            ox, oz = _rot(lx, lz, t['ry'])
            put(pid, 'gear', t['x'] + ox, t['z'] + oz, t['ry'])
    # the beasts at the picket rails: a rail in front of each picket shelter, the beasts in a line before it
    rails = [t for t in tents if t['role'] == 'pickets']
    beasts = [pid for pid, n in spec['beasts'] for _ in range(n)]
    per = int(math.ceil(len(beasts) / float(max(1, len(rails)))))
    for i, t in enumerate(rails):
        p = pieces[t['piece']]
        hi = p['bounds']['max']
        rx, rz = _rot(0.0, hi[2] + 1.0, t['ry'])
        mine = beasts[i * per:(i + 1) * per]
        # one rail for every three beasts, side by side across the shelter's front, hay and water at the line's ends
        nr = max(1, int(math.ceil(len(mine) / 3.0)))
        for j in range(nr):
            ax, az = _rot((j - (nr - 1) / 2.0) * 4.8, hi[2] + 1.0, t['ry'])
            put('hitching_rail', 'pickets', t['x'] + ax, t['z'] + az, t['ry'])
        for j, pid in enumerate(RAIL_ENDS):
            ex_, ez_ = _rot((1 if j == 0 else -1) * (nr * 2.4 + 1.2), hi[2] + 1.0, t['ry'])
            put(pid, 'pickets', t['x'] + ex_, t['z'] + ez_, t['ry'])
        # the tack beside the shelter, out of the beasts' way
        lo = p['bounds']['min']
        for j, pid in enumerate(spec.get('tack', [])):
            ax, az = _rot(hi[0] + 1.0 if j % 2 == 0 else lo[0] - 1.0, hi[2] - 0.8 - (j // 2) * 1.6, t['ry'])
            put(pid, 'pickets', t['x'] + ax, t['z'] + az, t['ry'] + math.pi / 2)
        for k, pid in enumerate(mine):
            # beasts side by side along the rail (it runs across the shelter's front), heads to it
            along = (k - (len(mine) - 1) / 2.0) * 1.6
            out = hi[2] + 1.0 + 0.6 + pieces[pid]['size'][2] / 2.0
            bx, bz = _rot(along, out, t['ry'])
            put(pid, 'beast', t['x'] + bx, t['z'] + bz, t['ry'] + math.pi)
    if not rails:
        for pid in beasts:
            put(pid, 'beast', cx + 10.0, cz, 0.0)
    # the herd downwind, past the latrines and pickets
    wx, wz = base['wind']
    reach = max(math.hypot(t['x'], t['z']) + max(t['w'], t['d']) for t in tents)
    hx, hz = wx * (reach + 12.0), wz * (reach + 12.0)
    for pid, n in spec['herd']:
        for k in range(n):
            a = 2.399963 * k
            rr = 1.4 * math.sqrt(k + 1)
            put(pid, 'herd', hx + math.cos(a) * rr, hz + math.sin(a) * rr, a)
    # the wagons parked side by side by the way in (+Z), past the camp, each facing out along it
    wy = max(max(q[1] for q in camp.corners(r)) for r in placed) + 4.0
    for k, pid in enumerate(spec['wagons']):
        x = (k - (len(spec['wagons']) - 1) / 2.0) * 4.5 + (7.0 if halt else 0.0)
        put(pid, 'wagon', x, wy + pieces[pid]['size'][2] / 2.0, 0.0)

    recs = [{'id': r['id'], 'role': r['role'], 'piece': r['piece'], 'file': r['file'], 'x': round(r['x'], 3),
             'y': 0.0, 'z': round(r['z'], 3), 'ry': round(r['ry'], 5),
             'footprint': {'w': round(r['w'], 3), 'd': round(r['d'], 3), 'cx': round(r['cx'], 3), 'cz': round(r['cz'], 3)}}
            for r in placed]
    lights = []
    for r in recs:
        p = pieces[r['piece']]
        for s in p.get('sockets', []):
            if s['name'].startswith(('Socket_Hearth', 'Socket_Lamp')):
                ox, oz = _rot(s['position'][0], s['position'][2], r['ry'])
                hearth = s['name'].startswith('Socket_Hearth')
                lights.append({'type': 'point', 'of': r['id'], 'position': [round(r['x'] + ox, 3), round(s['position'][1] + 0.3, 3),
                                                                               round(r['z'] + oz, 3)],
                               'colour': [1.0, 0.62, 0.32] if hearth else [1.0, 0.74, 0.46],
                               'intensity': 2.0 if hearth else 1.0, 'range': 7.0 if hearth else 5.0})
        if r['piece'] in FIRE or r['piece'] in LAMP:
            top = p['bounds']['max'][1]
            fire = r['piece'] in FIRE
            lights.append({'type': 'point', 'of': r['id'],
                           'position': [r['x'], round(top * (0.55 if fire else 0.8), 3), r['z']],
                           'colour': [1.0, 0.55, 0.25] if fire else [1.0, 0.74, 0.46],
                           'intensity': 3.0 if fire else 1.0, 'range': 9.0 if fire else 5.0})
    pts = [q for r in placed for q in camp.corners(r)]
    x0, x1 = min(q[0] for q in pts), max(q[0] for q in pts)
    z0, z1 = min(q[1] for q in pts), max(q[1] for q in pts)
    span = max(x1 - x0, z1 - z0)
    mx, mz = (x0 + x1) / 2.0, (z0 + z1) / 2.0
    tx = [q[0] for t in tents for q in camp.corners(t)]
    tz = [q[1] for t in tents for q in camp.corners(t)]
    ex, ez = cx - (min(tx) + max(tx)) / 2.0, cz - (min(tz) + max(tz)) / 2.0
    el = math.hypot(ex, ez)
    ex, ez = (ex / el, ez / el) if el > 3.0 else (0.0, 1.0)
    def stand(dist, need):
        """The camera's spot `dist` out from the common on the side away from the camp's middle, turned about the
        common by the least angle that keeps it `need` metres from every piece's footprint."""
        # (and, if no turn within a quarter round will do, the same search a few metres further out)
        for more in range(0, 40, 4):
            for k in range(0, 37):
                turn = (1 if k % 2 else -1) * math.radians(5.0 * ((k + 1) // 2))
                c, s = math.cos(turn), math.sin(turn)
                dx, dz = ex * c - ez * s, ex * s + ez * c
                px, pz = cx + dx * (dist + more), cz + dz * (dist + more)
                if all(_to_box(px, pz, r) >= need for r in placed):
                    return px, pz, dx, dz
        return cx + ex * dist, cz + ez * dist, ex, ez

    # eye level: 10 m out at a standing head's height, a little above, looking down through the common to the tents
    # behind it, so the common's gear fills the foot of the frame and the tents its middle (fov is vertical, as in
    # Godot and Unity)
    px, pz, dx, dz = stand(10.0, 1.5)
    eye = {'name': 'eye_level', 'position': [round(px, 2), 2.1, round(pz, 2)],
           'look_at': [round(cx - dx * 4.0, 2), 0.7, round(cz - dz * 4.0, 2)], 'fov': 42.0}
    # wide: outside the tents on that side (16 m past the farthest), up 0.3 of its distance, pitched down 14 degrees
    # in a 40 degree view, so a sixth of the frame is sky and the near tents stand at its foot
    out = max(10.0, max(((q[0] - cx) * ex + (q[1] - cz) * ez) for t in tents for q in camp.corners(t))) + 16.0
    h = min(16.0, max(7.0, 0.3 * out))
    # clear by the distance at which the frame's foot (34 degrees down) meets the ground, so no piece is cut by it
    px, pz, dx, dz = stand(out, h / math.tan(math.radians(34.0)))
    ahead = h / math.tan(math.radians(14.0))
    wide = {'name': 'wide', 'position': [round(px, 2), round(h, 2), round(pz, 2)],
            'look_at': [round(px - dx * ahead, 2), 0.0, round(pz - dz * ahead, 2)], 'fov': 40.0}
    cams = [eye, wide,
            {'name': 'overview', 'position': [round(mx, 2), round(span * 0.55, 2), round(z1 + span * 0.35, 2)],
             'look_at': [round(mx, 2), 0.0, round(mz, 2)], 'fov': 50.0}]
    check = [dict(q, **q['footprint']) for q in recs]
    return {'name': name, 'title': spec['title'], 'camp': {'style': style, 'formation': formation, 'heads': heads},
            'gap': GAP, 'hearth': [round(cx, 3), round(cz, 3)], 'records': recs, 'lights': lights, 'cameras': cams,
            'short': short, 'audit': camp.audit(check, GAP)}


def write_all(pack_dir, man):
    out = os.path.join(pack_dir, 'Scenes')
    os.makedirs(out, exist_ok=True)
    made = []
    for name, spec in SCENES.items():
        s = build(man, name, spec)
        with open(os.path.join(out, name + '.json'), 'w', encoding='utf-8', newline='\n') as f:
            json.dump(s, f, indent=1)
            f.write('\n')
        made.append(s)
    return made
