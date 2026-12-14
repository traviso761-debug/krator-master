"""Shots of the owner's flagged outfits in the Godot Character Lab, idle and mid-walk, for before/after comparison.

    python godot/tools/outfit_review_shots.py <out dir> [--ids a.b,c.d] [--list tests/character/outfit_review_2026_12_14.json]
        writes <out dir>/batch.json (a character_lab.tscn --shot-batch); run it windowed on a GPU lane:
    python tools/harness.py lock --lane rtx -- <godot> --path godot res://character_lab.tscn -- --shot-batch=<out dir>/batch.json
    python godot/tools/outfit_review_shots.py <out dir> --sheets
        stitches each outfit's shots into <out dir>/<outfit>.png (one row: the views side by side)

Each outfit gets the same five views every run (the Lab steps its clip at 30 Hz from a stop): idle from the front
three-quarter and from the back three-quarter, the walk from the side and from the front three-quarter at the same
frame, and a close frame on the outfit's focus (head, upper body, torso).
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT = os.path.dirname(HERE)
LIST = os.path.join(GODOT, 'tests', 'character', 'outfit_review_2026_12_14.json')

WALK_STEPS = 37            # 1.23 s into the walk from a stop: the stride open, the cloth moving
FOCUS = {                  # target y, distance, pitch
    'head': (1.62, 1.15, -0.05),
    'upper': (1.38, 1.55, -0.08),
    'torso': (1.10, 1.75, -0.05),
    'body': (0.95, 3.4, -0.06),
}


def jobs_for(oid, focus, out):
    people, tier = oid.split('.', 1)
    base = {'tab': 'wardrobe', 'body': 'mpfb_male', 'people': people, 'tier': tier, 'hide_ui': True, 'wait_frames': 8}
    t, d, p = FOCUS.get(focus, FOCUS['body'])
    views = [
        ('idle_front', 'idle', 30, 0.42, [0, 0.95, 0], 3.4, -0.06),
        ('idle_back', 'idle', 30, 3.14 + 0.42, [0, 0.95, 0], 3.4, -0.06),
        ('walk_side', 'walk', WALK_STEPS, 1.57, [0, 0.95, 0], 3.4, -0.06),
        ('walk_front', 'walk', WALK_STEPS, 0.42, [0, 0.95, 0], 3.4, -0.06),
        ('walk_close', 'walk', WALK_STEPS, 0.80, [0, t, 0], d, p),
    ]
    jobs = []
    for name, clip, steps, yaw, target, dist, pitch in views:
        j = dict(base, clip=clip, steps=steps, yaw=yaw, target=target, dist=dist, pitch=pitch)
        j['out'] = os.path.join(out, '%s__%s.png' % (oid, name)).replace('\\', '/')
        jobs.append(j)
    return jobs


def sheets(out):
    from PIL import Image
    groups = {}
    for f in sorted(os.listdir(out)):
        if '__' in f and f.endswith('.png'):
            groups.setdefault(f.split('__')[0], []).append(f)
    order = ['idle_front', 'idle_back', 'walk_side', 'walk_front', 'walk_close']
    for oid, fs in groups.items():
        fs.sort(key=lambda f: order.index(f.split('__')[1][:-4]) if f.split('__')[1][:-4] in order else 9)
        ims = [Image.open(os.path.join(out, f)).convert('RGB') for f in fs]
        h = 520
        ims = [im.resize((int(im.width * h / im.height), h)) for im in ims]
        sheet = Image.new('RGB', (sum(im.width for im in ims), h), (30, 30, 30))
        x = 0
        for im in ims:
            sheet.paste(im, (x, 0))
            x += im.width
        os.makedirs(os.path.join(out, 'sheets'), exist_ok=True)
        sheet.save(os.path.join(out, 'sheets', oid + '.jpg'), quality=88)
        print('sheet', oid)


def main(a):
    out = os.path.abspath(a[0])
    os.makedirs(out, exist_ok=True)
    if '--sheets' in a:
        return sheets(out)
    lst = a[a.index('--list') + 1] if '--list' in a else LIST
    outfits = json.load(open(lst, encoding='utf-8'))['outfits']
    if '--ids' in a:
        want = a[a.index('--ids') + 1].split(',')
        outfits = [o for o in outfits if o['id'] in want]
    jobs = []
    for o in outfits:
        jobs.extend(jobs_for(o['id'], o.get('focus', 'body'), out))
    with open(os.path.join(out, 'batch.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump({'jobs': jobs}, f, indent=1)
    print('%d jobs for %d outfits -> %s' % (len(jobs), len(outfits), os.path.join(out, 'batch.json')))


if __name__ == '__main__':
    main(sys.argv[1:])
