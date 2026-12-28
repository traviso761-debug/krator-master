#!/usr/bin/env python3
"""PICTURES OF LONGSONG WHILE A ROOM IS BEING BUILT (no GPU needed: about half a minute a picture on lavapipe).

    python3 godot/longsong/tools/shoot.py <out dir>/<set> <zones built, comma> [--size=960x540] [--no-gi] [--rebake] [--wait=n] [--rest=n] [--lane=rtx|arc] [--try=zone=res://...] [--real] < views.txt

views, one a line:  name | zone | eye x y z | at x y z | fov | hour | day | {json}
Eye and at are in the zone's own axes; the last four may be left out. The json is any key of a batch job (sanctum.gd _on_batch_hook: do, use, run, me ...).
Writes <set>/<name>.png, a sheet of them all in <set>/_sheet.jpg, and the run's log. --real: on this machine's own GPU, not on lavapipe."""
import json, os, re, subprocess, sys, time
R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..'))
plan = open(R + '/godot/longsong/ls_plan.gd', encoding='utf-8').read()
org = {m[0]: [float(q) for q in m[1].split(',')] for m in re.findall(r'"(\w+)": Vector3\(([^)]*)\)', plan[plan.index('const ORIGINS'):plan.index('static func frames')])}
opt = dict((q[2:].split('=', 1) + [''])[:2] for q in sys.argv[1:] if q.startswith('--'))
a = [q for q in sys.argv[1:] if not q.startswith('--')]
if len(a) < 2:
    sys.exit(__doc__)
out, build = os.path.abspath(a[0]).replace(os.sep, '/'), a[1]
name = os.path.basename(out)
os.makedirs(out, exist_ok=True)
jobs = []
for l in sys.stdin.read().splitlines():
    if not l.strip() or l.startswith('#'):
        continue
    c = [q.strip() for q in l.split('|')]
    o = org[c[1]]
    e = [float(q) + o[i] for i, q in enumerate(c[2].split())]
    t = [float(q) + o[i] for i, q in enumerate(c[3].split())]
    j = {'zone': c[1], 'eye': e, 'at': t, 'fov': float(c[4]) if len(c) > 4 and c[4] else 72, 'wait': int(opt.get('wait') or 6), 'rest': int(opt.get('rest') or 18), 'hide_ui': True, 'out': f'{out}/{c[0]}.png'}
    if len(c) > 5 and c[5]: j['hour'] = float(c[5])
    if len(c) > 6 and c[6]: j['day'] = float(c[6])
    if len(c) > 7 and c[7]: j.update(json.loads(c[7]))
    jobs.append(j)
b = f'{out}/_batch.json'
with open(b, 'w', encoding='utf-8', newline='\n') as f:
    json.dump(jobs, f, indent=1)
soft = 'real' not in opt
env = dict(os.environ, **({'VK_ICD_FILENAMES': '/opt/lavapipe/lvp_icd.json', 'KRATOR_VRAM': 'none'} if soft else {}))
cmd = ['python3', 'tools/harness.py', 'lock', '--desc', f'longsong: pictures {name}', '--priority', '--lane', opt.get('lane') or 'rtx', '--stall', '12', '--',
       *(['xvfb-run', '-a', '-s', '-screen 0 1920x1200x24'] if soft else []), 'godot', '--rendering-driver', 'vulkan', '--audio-driver', 'Dummy', '--path', 'godot', '--resolution', opt.get('size') or '960x540',
       'res://longsong.tscn', '--', f'--zones={build}', f'--shot-batch={b}', '--no-crowd'] + [q for q in ['--no-gi', '--rebake'] if q[2:] in opt] + ([f"--try={opt['try']}"] if opt.get('try') else [])
t0 = time.time()
log = f'{out}/_log.txt'
with open(log, 'w', encoding='utf-8') as f:
    r = subprocess.call(cmd, cwd=R, env=env, stdout=f, stderr=subprocess.STDOUT)
seen = set()
n = 0
for l in open(log, encoding='utf-8', errors='replace'):
    l = l.rstrip()[:300]
    if l and l not in seen and not l.startswith('Saved GPU') and 'sky.moon' not in l:
        seen.add(l)
        n += 1
        if n < 46:
            print(l)
print('exit', r, 'in %.0f s, %d pictures' % (time.time() - t0, len(jobs)))
from PIL import Image, ImageDraw
P = [j['out'] for j in jobs if os.path.exists(j['out'])]
if P:
    col = 2 if len(P) > 1 else 1
    w = 900
    ims = [Image.open(p).convert('RGB') for p in P]
    h = round(w * ims[0].height / ims[0].width)
    sh = Image.new('RGB', (col * w, ((len(P) + col - 1) // col) * h))
    for i, im in enumerate(ims):
        im = im.resize((w, h), Image.LANCZOS)
        ImageDraw.Draw(im).text((6, 4), os.path.basename(P[i])[:-4], fill=(255, 255, 0))
        sh.paste(im, ((i % col) * w, (i // col) * h))
    sh.save(f'{out}/_sheet.jpg', quality=88)
