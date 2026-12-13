"""Compose hykkousoi_look.gd's 24 cell renders into labelled contact sheets:
   python3 godot/krator/look/compose_hykkousoi.py <out_dir>
"""
import json
import os
import sys

from PIL import Image, ImageDraw, ImageFont

OUT = sys.argv[1]
SHEETS = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'sheets')
CW, CH, BAR = 520, 424, 58

PLAN = [
    ('hyk-1-archetypes',
     'Hykkousoi Grown Vocabulary — 6 Archetypes (Hero 3/4 Lagoon & Eye-Level Walk-Up)',
     'archetypes', 4),
    ('hyk-2-fusion-and-reef',
     'Above/Below-Water Reef Cuts, SDF Concrete-to-Coral Fusion Joints & Encrustation/Porosity Sweeps',
     'reef', 4),
    ('hyk-3-dusk-glow',
     'Golden Dusk — Warm AreaLight3D & Pearl-Lamp Glow Through Porous Calcareous Shells',
     'dusk', 4),
]


def font(size):
    for p in ('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',
              '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
              'arial.ttf'):
        if os.path.exists(p) or p == 'arial.ttf':
            try:
                return ImageFont.truetype(p, size)
            except OSError:
                pass
    return ImageFont.load_default()


def main():
    with open(os.path.join(OUT, 'cells.json'), encoding='utf-8') as f:
        cells = json.load(f)
    os.makedirs(SHEETS, exist_ok=True)
    for name, heading, section, cols in PLAN:
        group = [c for c in cells if c['section'] == section]
        if not group:
            continue
        missing = [c['n'] for c in group if not os.path.exists(os.path.join(OUT, 'cells', '%03d.png' % c['n']))]
        if missing:
            print('skip', name, 'missing cells:', missing)
            continue
        rows = (len(group) + cols - 1) // cols
        sheet = Image.new('RGB', (cols * CW, 48 + rows * (CH + BAR)), (20, 24, 28))
        draw = ImageDraw.Draw(sheet)
        draw.text((14, 10), heading, font=font(21), fill=(245, 248, 250))
        for i, c in enumerate(group):
            x = (i % cols) * CW
            y = 48 + (i // cols) * (CH + BAR)
            img = Image.open(os.path.join(OUT, 'cells', '%03d.png' % c['n'])).convert('RGB')
            sheet.paste(img.resize((CW, CH), Image.LANCZOS), (x, y))
            st = c.get('stats', {})
            rec = c.get('rec', {})
            line1 = '#%02d  %s' % (c['n'], c['title'])
            line2 = 'seed %d   %dk tris   barnacles %d   reef corals %d   vines %d' % (
                rec.get('seed', 0),
                int(round(st.get('tris', 0) / 1000.0)),
                st.get('barnacles', 0),
                st.get('corals', 0),
                st.get('vines', 0),
            )
            draw.text((x + 8, y + CH + 4), line1, font=font(15), fill=(255, 216, 130))
            draw.text((x + 8, y + CH + 28), line2, font=font(12), fill=(185, 205, 210))
        out_p = os.path.join(SHEETS, name + '.jpg')
        sheet.save(out_p, quality=88)
        print('wrote', out_p, sheet.size)


if __name__ == '__main__':
    main()
