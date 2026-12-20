"""Lays the dinosaur trial's PNG shots out as labelled JPG sheets for TRIAL.md.

  python -I tools/dino_trial/compose.py <png dir> <out dir> [name ...]   (default: velociraptor triceratops)
"""
import os, sys
from PIL import Image, ImageDraw, ImageFont

src, out = sys.argv[1:3]
os.makedirs(out, exist_ok=True)
try:
    FONT = ImageFont.truetype('arial.ttf', 26)
except OSError:
    FONT = ImageFont.load_default()


def tile(name, label, w):
    p = os.path.join(src, name + '.png')
    if not os.path.exists(p):
        return None
    im = Image.open(p).convert('RGB')
    im = im.resize((w, round(im.height * w / im.width)), Image.LANCZOS)
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, d.textlength(label, font=FONT) + 16, 38], fill=(0, 0, 0))
    d.text((8, 5), label, fill=(255, 255, 255), font=FONT)
    return im


def sheet(fname, rows, w=800):
    rows = [[t for t in (tile(n, l, w) for n, l in r) if t] for r in rows]
    rows = [r for r in rows if r]
    if not rows:
        return
    W = max(sum(t.width for t in r) for r in rows)
    H = sum(max(t.height for t in r) for r in rows)
    S = Image.new('RGB', (W, H), (20, 20, 20))
    y = 0
    for r in rows:
        x = 0
        for t in r:
            S.paste(t, (x, y)); x += t.width
        y += max(t.height for t in r)
    S.save(os.path.join(out, fname), quality=88)
    print(fname, S.size)


for d in sys.argv[3:] or ('velociraptor', 'triceratops'):
    sheet(f'{d}_before_after.jpg', [[(f'{d}_asis', 'as-is (Quaternius)'), (f'{d}_styl', 'care: stylised'),
                                     (f'{d}_real', 'care: realistic')],
                                    [(f'{d}_asis_head', 'as-is'), (f'{d}_real_head', 'care: realistic')]], w=640)
    sheet(f'{d}_lods.jpg', [[(f'{d}_wire_asis', 'as-is wire')] + [(f'{d}_wire_lod{i}', f'LOD{i} wire') for i in range(3)],
                            [(f'{d}_real_lod{i}', f'LOD{i}') for i in range(3)]], w=520)
    sheet(f'{d}_clips.jpg', [[(f'{d}_asis_{c}', f'as-is {c}') for c in ('walk', 'run', 'attack', 'jump')],
                             [(f'{d}_real_{c}', f'care {c}') for c in ('walk', 'run', 'attack', 'jump')]], w=520)
for f in sorted(os.listdir(src)):
    if f.startswith('world') and f.endswith('.png'):
        n, p = f[:-4], os.path.join(src, f)
        Image.open(p).convert('RGB').save(os.path.join(out, n + '.jpg'), quality=88)
        print(n)
