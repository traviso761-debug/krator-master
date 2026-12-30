#!/usr/bin/env python3
"""Pictures of the citadel from given standpoints, each by the scene's own camera.

  python3 godot/citadel/tools/look.py <zone> name:ex,ey,ez:ax,ay,az[:fov[:hour[:prompt@seconds[:day]]]] ... [options]
  python3 godot/citadel/tools/look.py --views=67,68,112 [options]          # the critic's pictures again, from the same spots (critique/views.json)
  python3 godot/citadel/tools/look.py --places=ice,dome [options]          # every room of these zones as the list of places sets one down in it (data/places.json)

The eye and what it looks at are in the zone's own axes (cd_plan.gd ZONES; `walls` = the world's), in metres; 1.65 is somebody's eyes. The hour is decimal (14.5 = half past two; the daily
eclipse is from about 8.5 to 10). A prompt is a thing one uses ("Open the door@2.5": use it, let two and a half seconds go by).
  --out=<folder>     where the pictures go (default: a new temporary one; it is printed)
  --zones=a,b        what is built. An inside view wants the room's own zone, and `shells`, or light falls in that is not there in the whole house; out of doors: walls,land,shells
  --size=1280x720    --print (say what would be run, and run nothing)
  anything else with two dashes goes to the scene: --no-people --no-gi --fx-off=...
GODOT=<path> if the executable is not called `godot`. On a machine without a graphics card (Mesa's lavapipe and xvfb): CITADEL_SOFT=1; CD_TEX=2 halves every texture if memory is short.
Look at every picture, and read the log beside them: SCRIPT ERROR, SHADER ERROR, `ERROR: citadel`. A shader that failed is plain white, a stuff that does not exist is magenta."""
import json
import math
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
WITH = {'walls': 'walls,land,shells', 'spine': 'spine,shells', 'gate': 'gate,walls,shells', 'court': 'court,gate,talar', 'talar': 'talar,court,shells', 'waiting': 'waiting,spine,shells',
        'feast': 'feast,spine,shells', 'kitchen': 'kitchen,chasm', 'ice': 'ice,dome', 'rills': 'rills,land,shells', 'night': 'night,dome,shells,walls', 'upper': 'upper,tower,shells',
        'temple': 'temple,forest,shells'}


def frames():
    out = {'walls': ([0.0, 0.0, 0.0], 0.0), 'land': ([0.0, 0.0, 0.0], 0.0), 'shells': ([0.0, 0.0, 0.0], 0.0)}
    text = open(os.path.join(HERE, '..', 'cd_plan.gd'), encoding='utf-8').read()
    text = text[text.index('const ZONES'):]
    for m in re.finditer(r'^\t"(\w+)": \{"at": \[([^\]]*)\]([^\n]*)', text, re.M):
        yaw = re.search(r'"yaw": (-?[\d.]+)', m.group(3))
        out.setdefault(m.group(1), ([float(v) for v in m.group(2).split(',')], math.radians(float(yaw.group(1))) if yaw else 0.0))
        if len(out) > 60:
            break
    return out


def main():
    given = [a for a in sys.argv[1:] if not a.startswith('--')]
    opts = dict((a[2:].split('=', 1) + [''])[:2] for a in sys.argv[1:] if a.startswith('--'))
    out = os.path.abspath(opts.pop('out', '') or tempfile.mkdtemp(prefix='citadel_look_'))
    size = opts.pop('size', '') or '1280x720'
    only_say = opts.pop('print', None) is not None
    zones = opts.pop('zones', '')
    jobs = []
    if 'views' in opts:
        views = json.load(open(os.path.join(HERE, '..', 'critique', 'views.json'), encoding='utf-8'))
        for n in opts.pop('views').split(','):
            v = dict(views[n])
            v.pop('what', None)
            jobs.append(dict(v, out=os.path.join(out, '%s_%s.png' % (n, v['zone']))))
    elif 'places' in opts:
        want = opts.pop('places').split(',')
        for room, (x, y, z, yaw, pitch) in json.load(open(os.path.join(HERE, '..', 'data', 'places.json'), encoding='utf-8'))['rooms'].items():
            if room.split('.')[0] in want or room in want:
                a, b = math.radians(yaw), math.radians(pitch)
                eye = [x, round(y + 1.62, 2), z]
                jobs.append({'zone': room.split('.')[0], 'eye': eye, 'at': [round(eye[0] - 5 * math.sin(a) * math.cos(b), 2), round(eye[1] + 5 * math.sin(b), 2), round(eye[2] - 5 * math.cos(a) * math.cos(b), 2)],
                             'fov': 70.0, 'hour': 11.9, 'out': os.path.join(out, 'at_%s.png' % room.replace('.', '_'))})
    elif len(given) > 1:
        at, yaw = frames()[given[0]]
        c, s = math.cos(yaw), math.sin(yaw)

        def world(t):
            x, y, z = (float(v) for v in t.split(','))
            return [round(at[0] + c * x + s * z, 3), round(at[1] + y, 3), round(at[2] - s * x + c * z, 3)]
        for a in given[1:]:
            q = a.split(':') + [''] * 8
            j = {'zone': given[0], 'eye': world(q[1]), 'at': world(q[2]), 'fov': float(q[3] or 66), 'hour': float(q[4] or 11.9), 'out': os.path.join(out, '%s_%s.png' % (given[0], q[0]))}
            if q[5]:
                j['use'], _, wait = q[5].partition('@')
                j['run'] = float(wait or 0)
            if q[6]:
                j['day'] = int(q[6])
            jobs.append(j)
    else:
        sys.exit(__doc__)
    os.makedirs(out, exist_ok=True)
    groups = {}
    for j in jobs:
        j['out'] = j['out'].replace(os.sep, '/')
        groups.setdefault(zones or WITH.get(j['zone'], j['zone'] + ',shells'), []).append(j)
    for z, some in groups.items():
        name = os.path.join(out, 'jobs_' + z.replace(',', '_'))
        with open(name + '.json', 'w', encoding='utf-8', newline='\n') as f:
            json.dump(some, f, indent=1)
        soft = os.environ.get('CITADEL_SOFT')
        cmd = [sys.executable, os.path.join(ROOT, 'tools', 'harness.py'), 'lock', '--priority', '--lane', 'rtx', '--stall', '20', '--desc', 'citadel look', '--']
        cmd += ['xvfb-run', '-a', '-s', '-screen 0 1920x1200x24'] if soft else []
        cmd += [os.environ.get('GODOT', 'godot'), '--rendering-driver', 'vulkan', '--audio-driver', 'Dummy', '--path', os.path.join(ROOT, 'godot'), '--resolution', size, 'res://citadel.tscn', '--',
                '--zones=' + z, '--shot-batch=' + (name + '.json').replace(os.sep, '/')] + ['--' + k + ('=' + v if v else '') for k, v in opts.items()]
        print(' '.join(cmd), flush=True)
        if only_say:
            continue
        env = dict(os.environ)
        if soft:
            env.setdefault('VK_ICD_FILENAMES', '/opt/lavapipe/lvp_icd.json')
            env.setdefault('KRATOR_VRAM', 'none')
        with open(name + '.log', 'w', encoding='utf-8') as f:
            subprocess.run(cmd, stdout=f, stderr=subprocess.STDOUT, cwd=ROOT, env=env)
        said = set()
        for line in open(name + '.log', encoding='utf-8', errors='replace'):
            if ('SCRIPT ERROR' in line or 'SHADER ERROR' in line or 'ERROR: citadel' in line) and line not in said and len(said) < 12:
                said.add(line)
                print('  ' + line.strip()[:240])
        for j in some:
            print(('  ' if os.path.exists(j['out']) else '  NOT DRAWN: ') + j['out'], flush=True)


if __name__ == '__main__':
    main()
