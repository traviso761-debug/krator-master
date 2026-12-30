#!/usr/bin/env python3
"""The Black Ninth's writing: the Xanadui script (its strokes and its spelling are those of lore/tongues-of-krator.html, "Xanadui")
baked to greyscale sheets the shaders ink or gild (white = ink).

    python3 godot/black_ninth/tools/make_script.py          writes godot/black_ninth/tex/song.png, signs.png and signs.json

song.png   eight strips side by side, a syllable to a line, top to bottom: the Song (Kubla Khan, kept by sound) BACKWARDS, from the
           sunless sea up to Xanadu. That is the house's scripture; the words are the Decree's own, the order is the heresy
signs.png  one word or two to a line, for boards, tags and doors; signs.json says where each stands ([u0, v0, u1, v1])
"""
import json
import math
import os
import random
import re
import unicodedata

from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', 'tex')

ASP = "M44 62 Q58 60 56 72 Q53 82 43 76"
RET = "M14 22 Q4 16 8 8 L16 6"
C = {
    'k': "M30 14 L30 60 Q30 68 22 66 M8 38 Q30 30 50 38 Q56 41 52 46",
    'g': "M6 64 L26 22 L50 64 M18 22 L36 22",
    'ṅ': "M8 22 L46 22 M26 22 Q12 38 26 44 Q42 50 38 60 L26 64",
    'q': "M12 22 L12 62 L46 62 L46 36 Q46 24 34 28 L22 40",
    'x': "M8 22 L48 64 M48 22 Q20 34 16 62",
    'c': "M48 22 L20 22 Q10 22 10 34 L10 50 Q10 62 22 62 L48 62 M30 62 L30 38",
    'j': "M46 22 L12 22 L12 42 L40 42 M12 42 L12 62 L46 62",
    'ñ': "M8 22 L8 62 M8 42 Q30 20 50 42 L50 62",
    't': "M10 22 L46 22 M28 22 L28 50 Q28 62 40 62 Q50 60 48 50",
    'd': "M12 22 L12 62 M12 22 Q50 22 50 42 Q50 62 12 62",
    'n': "M6 62 L50 62 M28 62 L28 22 L16 22",
    'p': "M10 22 L10 46 Q10 62 28 62 Q46 62 46 46 L46 22",
    'b': "M12 22 L48 22 L48 62 L12 62 L12 22 M12 22 L4 14",
    'm': "M8 22 Q28 70 50 22 M28 48 L28 62 M12 62 L44 62",
    'y': "M8 22 Q8 44 28 44 Q48 44 48 22 M28 22 L28 62",
    'r': "M38 16 Q14 30 28 42 Q42 54 22 66",
    'l': "M10 22 L10 50 Q10 62 22 62 L48 62 L48 40",
    'w': "M28 22 Q8 22 8 42 Q8 62 28 62 Q48 62 48 42 Q48 22 28 22 M28 22 L20 14",
    'ś': "M6 62 L26 22 L48 62 M14 46 L40 46 M26 22 L26 12",
    's': "M10 22 L10 46 Q10 62 28 62 Q46 62 46 46 L46 22 M46 40 L18 40",
}
BASE = {'k': ('k', ''), 'kh': ('k', ASP), 'g': ('g', ''), 'gh': ('g', ASP), 'ṅ': ('ṅ', ''), 'c': ('c', ''), 'ch': ('c', ASP), 'j': ('j', ''),
        'jh': ('j', ASP), 'ñ': ('ñ', ''), 'ṭ': ('t', RET), 'ṭh': ('t', RET + ' ' + ASP), 'ḍ': ('d', RET), 'ḍh': ('d', RET + ' ' + ASP), 'ṇ': ('n', RET),
        't': ('t', ''), 'th': ('t', ASP), 'd': ('d', ''), 'dh': ('d', ASP), 'n': ('n', ''), 'p': ('p', ''), 'ph': ('p', ASP), 'b': ('b', ''),
        'bh': ('b', ASP), 'm': ('m', ''), 'y': ('y', ''), 'r': ('r', ''), 'l': ('l', ''), 'w': ('w', ''), 'ś': ('ś', ''), 's': ('s', ''), 'q': ('q', ''), 'x': ('x', '')}
IV = {'a': "M8 30 L28 20 L50 30 M28 20 L28 62 M12 46 L44 46 L44 62", 'i': "M16 28 L21 36 M38 28 L43 36 M27 50 L32 58",
      'u': "M14 22 L14 62 L48 62 M14 22 L22 16", 'e': "M12 22 L48 42 L12 62 L12 22", 'o': "M28 20 L48 42 L28 64 L8 42 L28 20"}
VS = {'ā': ("M50 22 L58 22 L58 38", 0), 'i': ("M24 18 Q28 4 42 10", 0), 'ī': ("M14 16 Q26 0 44 8 L48 16", 0), 'u': ("M28 66 L28 78 L38 78", 1),
      'ū': ("M22 66 L22 78 M34 66 L34 78", 1), 'e': ("M20 18 L12 8", 0), 'ai': ("M20 18 L12 8 M30 18 L22 8", 0),
      'o': ("M20 18 L12 8 M50 22 L58 22 L58 38", 0), 'au': ("M20 18 L12 8 M30 18 L22 8 M50 22 L58 22 L58 38", 0)}
CK = sorted(BASE, key=lambda q: -len(q))
VK = ["ai", "au", "ā", "ī", "ū", "a", "i", "u", "e", "o"]
STK = 26


def parse(text):
    s = unicodedata.normalize('NFC', text).lower()
    for a, b in (('ã', 'aṃ'), ('ĩ', 'iṃ'), ('ũ', 'uṃ'), ('õ', 'oṃ'), ('ẽ', 'eṃ')):
        s = s.replace(a, b)
    out, cl, i = [], [], 0

    def flush():
        if cl:
            out.append({'c': cl[:], 'v': None})
            cl.clear()
    while i < len(s):
        ch = s[i]
        if ch.isspace() or ch in "-'":
            if ch.isspace():
                flush()
                out.append({'p': 'gap'})
            i += 1
            continue
        if ch == '.':
            flush()
            out.append({'p': 'wheel'})
            i += 1
            continue
        if ch == 'ṃ':
            if out and 'v' in out[-1] and not cl:
                out[-1]['n'] = 1
            i += 1
            continue
        k = next((k for k in CK if s.startswith(k, i)), None)
        if k:
            cl.append(k)
            i += len(k)
            continue
        v = next((v for v in VK if s.startswith(v, i)), None)
        if v:
            out.append({'c': cl[:], 'v': v})
            cl.clear()
            i += len(v)
            continue
        raise SystemExit('no letter for %r in %r' % (ch, text))
    flush()
    return out


def poly(d):
    """an SVG path of M, L and Q as lists of points"""
    lines, cur = [], []
    for cmd, args in re.findall(r'([MLQ])([^MLQ]*)', d):
        n = [float(q) for q in args.split()]
        if cmd == 'M':
            if len(cur) > 1:
                lines.append(cur)
            cur = [(n[0], n[1])]
        elif cmd == 'L':
            cur.append((n[0], n[1]))
        else:
            x0, y0 = cur[-1]
            for j in range(1, 13):
                t = j / 12.0
                cur.append(((1 - t) ** 2 * x0 + 2 * t * (1 - t) * n[0] + t * t * n[2], (1 - t) ** 2 * y0 + 2 * t * (1 - t) * n[1] + t * t * n[3]))
    if len(cur) > 1:
        lines.append(cur)
    return lines


def stroke(g, d, tf, sc, org, wide=1.0):
    """a broad nib held at 45 degrees: each piece of a line is the shape a slanted edge sweeps"""
    ox, oy, s = tf
    e = 2.6 * wide
    for ln in poly(d):
        p = [((x * s + ox) * sc + org[0], (y * s + oy) * sc + org[1]) for x, y in ln]
        w = e * sc * (0.62 + 0.38 * s)
        r = 1.15 * sc * (0.7 + 0.3 * s) * wide
        for (x0, y0), (x1, y1) in zip(p, p[1:]):
            a, b = (x0 - w, y0 + w), (x0 + w, y0 - w)
            c, q = (x1 + w, y1 - w), (x1 - w, y1 + w)
            g.polygon([a, b, c, q], fill=255)
            g.line([a, b, c, q, a], fill=255, width=max(1, int(r)))
        for x, y in p:
            g.line([(x - w, y + w), (x + w, y - w)], fill=255, width=max(1, int(r * 1.6)))


def syllable(g, q, org, sc, wide=1.0):
    if q.get('p') == 'wheel':      # (a full stop: eight straight spokes that reach the rim)
        cx, cy, R = org[0] + 28 * sc, org[1] + 42 * sc, 20 * sc
        for rr, ww in ((R, 3.2), (R * 0.24, 2.6)):
            g.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=255, width=max(1, int(ww * sc)))
        for i in range(8):
            a = i * math.pi / 4 + math.pi / 8
            g.line([(cx + math.cos(a) * R * 0.24, cy + math.sin(a) * R * 0.24), (cx + math.cos(a) * R, cy + math.sin(a) * R)], fill=255, width=max(1, int(2.6 * sc)))
        return
    cons, v = q['c'], q['v']
    if not cons:
        b = {'ā': 'a', 'ī': 'i', 'ū': 'u', 'ai': 'a', 'au': 'a'}.get(v, v)
        stroke(g, IV[b], (0, 0, 1), sc, org, wide)
        if v in ('ā', 'ī', 'ū'):
            stroke(g, VS['ā'][0], (0, 0, 1), sc, org, wide)
        if v in ('ai', 'au'):
            stroke(g, VS[v][0], (0, 0, 1), sc, org, wide)
    else:
        for i, k in enumerate(cons):
            tf = (0, 0, 1) if i == 0 else (13, 52 + STK * (i - 1), 0.55)
            b, m = BASE[k]
            stroke(g, C[b], tf, sc, org, wide)
            if m:
                stroke(g, m, tf, sc, org, wide)
        low = STK * (len(cons) - 1)
        if v and v != 'a':
            stroke(g, VS[v][0], (0, low if VS[v][1] else 0, 1), sc, org, wide)
        if v is None:
            stroke(g, "M46 68 L56 80", (0, low, 1), sc, org, wide)
    if q.get('n'):
        g.ellipse([org[0] + 31 * sc, org[1] + 1 * sc, org[0] + 41 * sc, org[1] + 11 * sc], fill=255)


SONG = ["In Xānaḍu ḍiḍ Qublā Xān", "e sateṭlī peleśā ḍhom ḍikrī.", "Wer Ālph, de sekraḍ riwā, ran".replace(',', ''), "thrū kewarãl mejālas ṭu mãn",
        "ḍāun ṭu e sãlas sī.", "Biwer, biwer, xij phalāśĩ āij, xij phaloṭĩ xer".replace(',', ''), "Wīw e sarkal rāund xim tharāis", "enḍ kaloj yor āij wid xolī ḍareḍ."]


def song(n=8, per=12, cell=128):
    toks = [t for ln in SONG for t in parse(ln) if t.get('p') != 'gap']
    toks.reverse()      # (the heresy)
    W = 256
    im = Image.new('L', (W * n, per * cell), 0)
    g = ImageDraw.Draw(im)
    j = 0
    for c in range(n):
        for r in range(per):
            q = toks[j % len(toks)]
            j += 1
            tall = 66 + (STK * (len(q.get('c', [])) - 1) if len(q.get('c', [])) > 1 else 0)
            sc = 1.62 * min(1.0, 74.0 / max(tall, 66))
            syllable(g, q, (c * W + W * 0.5 - 30 * sc, r * cell + cell * 0.5 - (42 + (tall - 66) * 0.42) * sc), sc, 1.25)
    return im


def dry(im, seed=9):
    """a loaded brush that runs dry: streaks along the nib's slant, and an edge that has bled a little"""
    rnd = random.Random(seed)
    w, h = im.size
    t = Image.new('L', (w // 4, h // 4))
    t.putdata([rnd.randrange(256) for _ in range((w // 4) * (h // 4))])
    t = t.resize((w // 4, h // 32), Image.BOX).resize((w, h), Image.BICUBIC).filter(ImageFilter.GaussianBlur(0.7))
    s = im.filter(ImageFilter.GaussianBlur(0.8))
    a, b = s.load(), t.load()
    for y in range(h):
        for x in range(w):
            v = a[x, y]
            if v:
                k = 1.0 if b[x, y] > 100 else 0.55 + 0.45 * b[x, y] / 100.0
                a[x, y] = int(v * k)
    return s


SIGNS = {      # (the script has no letter for f: Firaiḍē, as LORE.md spells it for us, is written with a ph)
    "nainth": "Balāk Nāinth", "widarshinj": "Widarśinj", "lepht": "Lephaṭ xanḍ ṭu de wīl", "shoes": "Śūj", "sixth": "De Sikasth", "charity": "Cerāṭī",
    "yard": "Yārḍ", "comb": "Qom", "storm": "Isaṭorm", "kindness": "Eiṭ Kāinḍnesāl", "library": "Buk rom", "counting": "Qāunṭĩ rom", "garden": "Gārḍan",
    "wardrobe": "Kaloḍ rom", "sleepers": "Isalīpāl", "veil": "Wel", "abbots": "Nāin Abaṭāl", "none": "Nobaḍī", "goat": "Goṭ", "tea": "Ṭī", "poison": "Poijan",
    "raid": "Reḍ", "sande": "Sanḍe", "mande": "Manḍe", "tyusde": "Ṭyūsḍe", "vensde": "Wensḍe", "tarsde": "Tarsḍe", "phiraide": "Phirāiḍe", "saarde": "Saarḍe",
    "crimson": "Karimsan", "saffron": "Sapharan", "gold": "Ghol", "green": "Garīn", "turquoise": "Ṭarkois", "blue": "Balū", "violet": "Wāyalaṭ", "white": "Wāiṭ", "black": "Balāk"}


def signs(cell=64):
    W = 1024
    rows = []
    for k, t in SIGNS.items():
        toks = [q for q in parse(t)]
        rows.append((k, toks, sum(34 if q.get('p') == 'gap' else 64 for q in toks)))
    sc = cell / 100.0
    x = y = 0
    at = {}
    H = 0
    place = []
    for k, toks, w in rows:
        w2 = int(w * sc) + 12
        if x + w2 > W:
            x, y = 0, y + cell
        place.append((k, toks, x, y, w2))
        x += w2
    H = y + cell
    H2 = 1
    while H2 < H:
        H2 *= 2
    im = Image.new('L', (W, H2), 0)
    g = ImageDraw.Draw(im)
    for k, toks, x, y, w2 in place:
        px = x + 6
        for q in toks:
            if q.get('p') == 'gap':
                px += 34 * sc
                continue
            tall = len(q.get('c', []))
            s = sc * (0.86 if tall > 1 else 1.0)
            syllable(g, q, (px, y + 3), s, 1.1)
            px += 64 * sc
        at[k] = [round(x / W, 5), round(y / H2, 5), round((x + w2) / W, 5), round((y + cell) / H2, 5)]
    return im, at


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    dry(song()).save(os.path.join(OUT, 'song.png'), optimize=True)
    im, at = signs()
    im.save(os.path.join(OUT, 'signs.png'), optimize=True)
    with open(os.path.join(OUT, 'signs.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(at, f, ensure_ascii=False, indent=0, sort_keys=True)
        f.write('\n')
    print('song', Image.open(os.path.join(OUT, 'song.png')).size, 'signs', im.size, len(at))
