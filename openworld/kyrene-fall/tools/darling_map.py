#!/usr/bin/env python3
"""Darling's plan drawn as a map: reads godot/kyrene_fall/darling.json, writes openworld/kyrene-fall/darling-map.jpg."""
import json, math, os
from PIL import Image, ImageDraw, ImageFont
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
P = json.load(open(os.path.join(HERE, '..', '..', 'godot', 'kyrene_fall', 'darling.json'), encoding='utf-8'))
K, S0, C0 = 2.0, -660, -470
W, H = int(1180 * K), int(720 * K)
COL = {'home': (176, 112, 72), 'shop': (222, 160, 70), 'tube market': (222, 160, 70), 'ranger post': (232, 208, 60), 'wall': (90, 84, 80), 'gate': (30, 30, 30), 'cistern': (70, 130, 170),
       'breaking': (150, 60, 44), 'sorting': (186, 90, 60), 'heap': (120, 60, 46), 'shed': (150, 124, 96)}
im = Image.new('RGB', (W, H), (205, 178, 138)); d = ImageDraw.Draw(im)
at = lambda s, c: ((c - C0) * K, (S0 * -1 + s) * K)                                   # south to the right, the terrace down the page
t, e = P['tube'], P['cap']
sm = lambda a, b, x: (lambda q: q * q * (3 - 2 * q))(min(1, max(0, (x - a) / (b - a))))
kink = lambda u: 9 * sm(-20, 20, u) - 40 * sm(340, 400, u)
ta, ca = math.radians(t['ang']), math.radians(e['ang'])
def tube(u, o): o += kink(u); return at(t['s'] + u * math.sin(ta) + o * math.cos(ta), t['c'] + u * math.cos(ta) - o * math.sin(ta))
def cap(q, up):
    a = q / e['arc']; m = (e['arc'] + up) * math.cos(a) - e['arc']; n = (e['arc'] + up) * math.sin(a)
    return at(e['s'] + m * math.cos(ca) - n * math.sin(ca), e['c'] + m * math.sin(ca) + n * math.cos(ca))
for a, b in ((t['from'], -t['gate']), (t['gate'], t['to'])):
    r = [a + (b - a) * i / 40 for i in range(41)]
    d.polygon([tube(u, -t['r']) for u in r] + [tube(u, t['r']) for u in reversed(r)], fill=(168, 146, 126), outline=(60, 40, 30))
for k in range(9):
    r = [-330 + 660 * i / 40 for i in range(41)]
    d.polygon([cap(q, 27 * k) for q in r] + [cap(q, 27 * k + 27) for q in reversed(r)], fill=(150, 150, 96) if k > 3 else (178, 150, 116), outline=(80, 60, 44))
for L in P['streets']: d.line([at(*q) for q in L['line']], fill=(228, 208, 172), width=int(L['w'] * K), joint='curve')
m = P['market']; x, y = at(m['s'], m['c']); R = m['r'] * K; d.ellipse((x - R, y - R, x + R, y + R), fill=(228, 208, 172))
for f in P['fences']: d.line([at(*f['a']), at(*f['b'])], fill=(90, 60, 44), width=3)
for p in P['sheds'] + P['pieces']:
    X = (p['fc'], -p['fs']); q = [(p['s'] + X[0] * a * p['w'] / 2 + p['fs'] * b * p['d'] / 2, p['c'] + X[1] * a * p['w'] / 2 + p['fc'] * b * p['d'] / 2) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    d.polygon([at(*k) for k in q], fill=COL.get(p['use'], (116, 60, 130)), outline=(50, 34, 26))
    d.line([at(p['s'], p['c']), at(p['s'] + p['fs'] * p['d'] / 2, p['c'] + p['fc'] * p['d'] / 2)], fill=(50, 34, 26))
for h in P['heaps']: x, y = at(h['s'], h['c']); R = h['r'] * K; d.ellipse((x - R, y - R, x + R, y + R), fill=COL['heap'])
try: F = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 24)
except OSError: F = ImageFont.load_default()
def say(s, c, w): d.text(at(s, c), w, font=F, fill='white', anchor='mm', stroke_width=4, stroke_fill=(30, 24, 20))
say(-555, 0, 'THE GATE (road)'); say(-505, -230, 'the sun tube: covered market'); say(m['s'], m['c'], 'market'); say(P['post']['s'], P['post']['c'], 'ranger post'); say(e['s'] + 150, -10, "the steps: homes below, fields above"); say(-250, 440, "breakers' yard")
d.line([(40, H - 40), (40 + 100 * K, H - 40)], fill='white', width=8); say(-S0 * 0 + (H - 70) / K + S0, C0 + 45, '100 m')
im.save(os.path.join(HERE, 'darling-map.jpg'), quality=88)
