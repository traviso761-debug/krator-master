"""The citadel's plan drawn from its own data: two sheets, above ground and below, and the water on both.
    godot --headless --path godot -s res://citadel/tools/dump_plan.gd -- /tmp/plan.json      (in a lane)
    python3 godot/citadel/tools/draw_plan.py /tmp/plan.json godot/citadel/plans/site
writes site-above.png and site-below.png (through the Chromium the repo's checks already use)."""
import io, json, math, os, subprocess, sys, tempfile
d = json.load(io.open(sys.argv[1], encoding='utf-8'))
out = os.path.abspath(sys.argv[2])
os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
S = 5.0                                    # px a metre
X0, Z0, X1, Z1 = -222, -62, 268, 262
INK = '#2b211b'
FILL = {'g': '#e9b872', 'h': '#d98c8c', 's': '#a9b98a', 'w': '#7fb3c4', 'o': '#b9a3cf'}
OPEN = {'g': '#f3e3bf', 'h': '#f0d3cb', 's': '#dfe4cc', 'w': '#cfe3e8', 'o': '#e4dbee'}
NAME = {'g': "guests are led here", 'h': "the household's own", 's': "servants", 'w': "the water's people", 'o': "officials"}
SHORT = {}


def P(x, z):
    return (x - X0) * S, (z - Z0) * S


def poly(pts, **k):
    return '<polygon points="%s" %s/>' % (' '.join('%.1f,%.1f' % P(*p) for p in pts), ' '.join('%s="%s"' % (a.replace('_', '-'), b) for a, b in k.items()))


def text(x, z, s, size, fill=INK, w=400, anchor='middle', rot=0, style='normal'):
    px, pz = P(x, z)
    return '<text x="%.1f" y="%.1f" font-size="%.1f" fill="%s" font-weight="%d" font-style="%s" text-anchor="%s"%s>%s</text>' % (
        px, pz, size, fill, w, style, anchor, ' transform="rotate(%d %.1f %.1f)"' % (rot, px, pz) if rot else '', s)


def wrap(s, n):
    o, l = [], ''
    for w in s.split():
        if len(l) + len(w) + 1 > n and l:
            o.append(l); l = w
        else:
            l = (l + ' ' + w).strip()
    return o + [l]


def label(r):
    xs = [p[0] for p in r['poly']]; zs = [p[1] for p in r['poly']]
    cx, cz = (min(xs) + max(xs)) / 2, (min(zs) + max(zs)) / 2
    w, h = max(xs) - min(xs), max(zs) - min(zs)
    rot = 90 if h > w * 1.6 and w < 14 else 0
    if rot:
        w, h = h, w
    best = None
    for size in (17, 14, 12, 10.5, 9, 8):
        for n in (30, 22, 16, 12, 9):
            ls = wrap(r['name'], n)
            if max(len(l) for l in ls) * size * 0.50 < w * S * 0.94 and len(ls) * size * 1.12 < h * S * 0.94:
                best = (size, ls); break
        if best:
            break
    if not best:
        return ''
    size, ls = best
    o = []
    for i, l in enumerate(ls):
        off = (i - (len(ls) - 1) / 2) * size * 1.12 / S
        o.append(text(cx - (off if rot else 0), cz + (0 if rot else off) + (0 if rot else size * 0.33 / S), l, size, rot=rot, w=500))
    return ''.join(o)


def sheet(below):
    o = []
    W, H = (X1 - X0) * S, (Z1 - Z0) * S
    o.append('<rect width="%d" height="%d" fill="#f6efe0"/>' % (W, H))
    # the cliff, the lake side, the wall
    for i in range(26):
        z = -12 - 2.0 * i
        o.append('<path d="M%.1f %.1f L%.1f %.1f" stroke="#8d7a66" stroke-width="%.2f" opacity="%.2f"/>' % (*P(X0, z), *P(X1 - 6, z), 1.4 - i * 0.04, 0.5 - i * 0.017))
    o.append(poly([(-208, 0), (208, 0), (208, 244), (-208, 244)], fill='#efe4c9', stroke='none'))
    rooms = [r for r in d['rooms'] if (r['y'] < -2.0 and not r.get('ground')) == below and not (r.get('in') and not below)]
    if below:
        for r in d['rooms']:
            if not (r['y'] < -2.0 and not r.get('ground')) and not r.get('open') and not r.get('in') and not r['zone'] == 'sultan':
                o.append(poly(r['poly'], fill='none', stroke='#b7a78e', stroke_width='1', stroke_dasharray='3 3'))
    rooms = [r for r in rooms if r['zone'] != 'sultan' and r['id'] not in ('tower.organ', 'tower.basin')]
    for r in sorted(rooms, key=lambda r: (not r.get('ground'), not r.get('open'), -r['area'])):
        op = r.get('open')
        o.append(poly(r['poly'], fill=(OPEN if op else FILL)[r['who']], stroke='#8a7a62' if op else INK, stroke_width='1' if op else '5', stroke_linejoin='miter', **({'stroke_dasharray': '6 3'} if r.get('ground') else {})))
        if r.get('hole') and not r.get('open'):
            o.append(poly(r['hole'], fill='#efe4c9', stroke=INK, stroke_width='4'))
    if not below:
        q = 0.7071
        dx, dz = d['dome']
        for r_, f in ((14, '#ffffff'), (9.3, '#2b211b'), (4.7, '#ffffff')):
            x, z = P(dx, dz); o.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" stroke="%s" stroke-width="1.5" opacity="0.9"/>' % (x, z, r_ * S, f, INK))
        o.append(poly([(dx + 26 * q + a * q, dz - 26 * q + a * q) for a in (9, -9)] + [(dx + 66 * q + a * q, dz - 66 * q + a * q) for a in (-9, 9)], fill='#5fa3b8', stroke=INK, stroke_width='2'))
        bx, bz, br = d['bowl']
        for i in range(7):
            x, z = P(bx, bz); o.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="none" stroke="#7d8f55" stroke-width="2"/>' % (x, z, (br - i * 3.6) * S))
        for i in range(16):      # the figure in the court (cd_z_court.gd draws it out)
            pass
    # doors
    for l in d['links']:
        ys = [next(r for r in d['rooms'] if r['id'] == q) for q in l[:2]]
        if any(r in rooms for r in ys) and l[6] not in ('hoist', 'spiral'):
            x, z = P(l[2], l[3])
            o.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#f6efe0" stroke="%s" stroke-width="1"/>' % (x, z, max(2.2, l[4] * S * 0.32), INK))
    # the wall, its gates, the aqueduct
    for a, b in (((-208, 0), (-26, 0)), ((26, 0), (208, 0)), ((-208, 0), (-208, 193)), ((-208, 201), (-208, 244)), ((208, 0), (208, 244)), ((-208, 244), (-12, 244)), ((12, 244), (170, 244)), ((178, 244), (208, 244))):
        o.append('<path d="M%.1f %.1f L%.1f %.1f" stroke="%s" stroke-width="16"/>' % (*P(*a), *P(*b), INK))
    # water
    pl = d['places']
    for l in d['lines']:
        a, b = pl[l[0]], pl[l[1]]
        foul = l[5].get('clean') is False
        deep = a[2] < -5 or b[2] < -5
        if below != (deep or foul or l[2] in ('pipe', 'siphon')) and not (l[2] in ('channel', 'stair', 'wheel') and not below):
            continue
        q = max(l[3], l[5].get('full', 0))
        o.append('<path d="M%.1f %.1f L%.1f %.1f" stroke="%s" stroke-width="%.1f" stroke-linecap="round" opacity="0.85"%s/>' % (*P(a[0], a[1]), *P(b[0], b[1]), '#7a5a2e' if foul else '#1f6f94', 1.6 + math.sqrt(q) * 0.45, ' stroke-dasharray="7 6"' if l[2] in ('pipe', 'siphon') else ''))
    for r in sorted(rooms, key=lambda r: -r['area']):
        if r['id'] in ('night.garden', 'rills.garden', 'forest.wood', 'chasm.floor', 'bowl.rings', 'court.yard'):
            continue
        o.append(label(r))
    if not below:
        for x, z, t, s_ in ((-128, 100.5, '', 0), (0, 36, 'THE COURT OF THE THOUSAND', 20), (-92, 12, 'THE NIGHT GARDEN', 13), (-108, 137, 'THE GARDEN OF THE RILLS', 18), (-128, 185, 'THE OLD FOREST', 17), (168, 44, 'THE BOWL OF CLIMATES', 13)):
            if t:
                o.append(text(x, z, t, s_, w=700))
        o.append(text(77, 168, 'THE CHASM', 18, rot=90, w=700))
        o.append(text(150, 251.5, "the south wall is the aqueduct", 13, style='italic'))
        o.append(text(236, 330 - 90, "from the Alph", 13, style='italic', rot=0))
    o.append(text(X0 + 8, Z0 + 14, "THE CITADEL OF EREWHON" + (": UNDER THE GROUND" if below else ""), 30, w=700, anchor='start'))
    o.append(text(X0 + 8, Z0 + 21, "drawn from godot/citadel/cd_plan.gd and cd_water.gd: %d rooms, %d ways. North is up; the giant hangs in the north-east" % (len(d['rooms']), len(d['links'])), 13, anchor='start'))
    for i, k in enumerate('ghosw'):
        x, z = P(X0 + 8 + i * 46, Z0 + 27)
        o.append('<rect x="%.1f" y="%.1f" width="26" height="14" fill="%s" stroke="%s"/>' % (x, z, FILL[k], INK))
        o.append(text(X0 + 15 + i * 46, Z0 + 29.6, NAME[k], 12.5, anchor='start'))
    # 50 m, north, the sun and the giant
    x, z = P(200, Z0 + 14); o.append('<path d="M%.1f %.1f h%.1f" stroke="%s" stroke-width="5"/>' % (x, z, 50 * S, INK)); o.append(text(225, Z0 + 12, '50 m', 13))
    x, z = P(228, -28)
    o.append('<circle cx="%.1f" cy="%.1f" r="44" fill="none" stroke="%s"/><path d="M%.1f %.1f v-60" stroke="#c9771a" stroke-width="4"/><path d="M%.1f %.1f l42 -46" stroke="#5a6f96" stroke-width="10" opacity="0.7"/>' % (x, z, INK, x, z, x, z))
    o.append(text(228, -41.5, 'noon sun', 11, fill='#a35f10')); o.append(text(240, -38.5, 'the giant', 11, fill='#41557c', anchor='start'))
    return '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" font-family="Georgia, serif">%s</svg>' % (W, H, ''.join(o))


JS = """const {chromium}=require('playwright');(async()=>{const b=await chromium.launch();const [a,o,w,h]=process.argv.slice(2);
const p=await b.newPage({viewport:{width:+w,height:+h}});await p.goto('file://'+a);await p.screenshot({path:o});await b.close()})()"""
with tempfile.TemporaryDirectory() as t:
    js = os.path.join(t, 'r.js')
    io.open(js, 'w', encoding='utf-8').write(JS)
    for nm, b in (('above', False), ('below', True)):
        h = os.path.join(t, nm + '.html')
        io.open(h, 'w', encoding='utf-8').write('<!doctype html><meta charset="utf-8"><body style="margin:0">' + sheet(b))
        r = subprocess.run(['node', js, h, '%s-%s.png' % (out, nm), str(int((X1 - X0) * S)), str(int((Z1 - Z0) * S))], capture_output=True, text=True, cwd=os.path.dirname(os.path.abspath(__file__)))
        if r.returncode:
            sys.exit(r.stderr[-900:])
        print('%s-%s.png' % (out, nm), os.path.getsize('%s-%s.png' % (out, nm)) // 1024, 'KB')
