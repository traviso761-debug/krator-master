"""Compose megalith_look.gd's cell renders into labelled contact sheets: python compose.py <out dir>."""
import json
import os
import sys

from PIL import Image, ImageDraw, ImageFont

OUT = sys.argv[1]
SUFFIX = sys.argv[2] if len(sys.argv) > 2 else ''
SHEETS = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'sheets')
CW, CH, BAR = 400, 520, 58

# (file, heading, sections, first, last, columns)
PLAN = [
    ('1-kinds-a', 'Kinds 1-7: columns are one kind, rows are design seeds 11, 204, 3779', 'kinds', 0, 21, 7),
    ('2-kinds-b', 'Kinds 8-14', 'kinds', 21, 42, 7),
    ('3-kinds-c', 'Kinds 15-21', 'kinds', 42, 63, 7),
    ('4-size-state', 'Size (one camera) and state of ruin', 'size state', 0, 99, 5),
    ('5-formation', 'Formations, flat and on a slope', 'formation', 0, 99, 4),
    ('6-surface', 'Surface close-ups', 'surface', 0, 99, 4),
    ('7-glow-night', 'Night: glow materials held at full activity', 'glow', 0, 99, 5),
    ('8-cycle-night', 'Night: lunar phase, and the shipped flicker cycle', 'cycle', 0, 99, 4),
    ('9-material', 'Body stone x metal (rows); carved and relief bodies take no gold; last row: relief tints', 'material', 0, 99, 4),
    ('12-outlines', 'Outlines: every kind, design seed 3779, one camera', 'outline', 0, 99, 7),
    ('13-ruined', 'Ruined: every kind, design seed 3779', 'ruined', 0, 99, 7),
    ('14-semi', 'Semi-ruined: every kind, design seed 3779', 'semi', 0, 99, 7),
    ('15-wear', 'Weathering, close to: wear 0, 0.55 (intact default), 1', 'wear', 0, 99, 6),
    ('16-inlay', 'Inlay: eight patterns, then layouts, sizes and metals', 'inlay', 0, 99, 7),
    ('17-inlay-night', 'Inlay by night: the eight patterns lit', 'inlaynight', 0, 99, 4),
    ('18-foot', 'The foot: close to, and footings on a slope', 'foot', 0, 99, 4),
]


def font(size):
    try:
        return ImageFont.truetype('arial.ttf', size)
    except OSError:
        return ImageFont.load_default()


def describe(c):
    d, r = c['dna'], c['rec']
    extra = [k for k, on in (('comb', d['comb_teeth']), ('flange', d['flange_rings']), ('gold', d['gold_inlays']),
                             ('spurs', d['crown_spurs'])) if on]
    a = 'seed %d  %.1f m tall  %s/%s' % (r['design_seed'], c['height_m'], d['body_style'], d['metal_style'][5:])
    b = 'base %s  %s' % (d['base_style'], ' '.join(extra) or 'plain')
    return a, b


def main():
    cells = json.load(open(os.path.join(OUT, 'cells.json'), encoding='utf-8'))
    os.makedirs(SHEETS, exist_ok=True)
    for name, heading, sections, lo, hi, cols in PLAN:
        group = [c for c in cells if c['section'] in sections.split()]
        group = group[lo:hi]
        if name.startswith('1-') or name.startswith('2-') or name.startswith('3-'):
            # three seeds of a kind stack in one column
            group = [group[k * 3 + s] for s in range(3) for k in range(len(group) // 3)]
        if not group or any(not os.path.exists(os.path.join(OUT, 'cells', '%03d.png' % c['n'])) for c in group):
            print('skip', name)
            continue
        rows = (len(group) + cols - 1) // cols
        sheet = Image.new('RGB', (cols * CW, 44 + rows * (CH + BAR)), (24, 24, 26))
        draw = ImageDraw.Draw(sheet)
        draw.text((12, 8), heading, font=font(26), fill=(255, 255, 255))
        for i, c in enumerate(group):
            x, y = (i % cols) * CW, 44 + (i // cols) * (CH + BAR)
            img = Image.open(os.path.join(OUT, 'cells', '%03d.png' % c['n'])).convert('RGB')
            sheet.paste(img.resize((CW, CH), Image.LANCZOS), (x, y))
            a, b = describe(c)
            draw.text((x + 6, y + CH + 2), '#%d  %s' % (c['n'], c['title']), font=font(19), fill=(255, 214, 120))
            draw.text((x + 6, y + CH + 24), a, font=font(13), fill=(205, 205, 205))
            draw.text((x + 6, y + CH + 40), b, font=font(13), fill=(170, 170, 170))
        sheet.save(os.path.join(SHEETS, name + SUFFIX + '.jpg'), quality=84)
        print(name, sheet.size)


main()
