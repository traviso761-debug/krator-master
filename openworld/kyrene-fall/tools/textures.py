"""The library surfaces the crash sites use close up (godot/kyrene_fall/kf_steel.gdshader, kf_ground.gdshader): 1024 px copies in
godot/data/kyrene-fall/tex/. Albedo is lossy; a normal map is lossless, with the roughness in its blue channel (z is worked out in the shader).
    python3 openworld/kyrene-fall/tools/textures.py        # needs Pillow, and the sets pulled from LFS"""
import os
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
OUT = os.path.join(ROOT, 'godot', 'data', 'kyrene-fall', 'tex')
SETS = {'plate': 'metal.rust.plate', 'paint': 'metal.rusty_metal_04', 'rust': 'metal.rust.fine', 'pavement': 'ground.pavement.desert', 'sand': 'ground.gravelly_sand'}
N = 1024


def main():
    os.makedirs(OUT, exist_ok=True)
    for name, src in SETS.items():
        d = os.path.join(ROOT, 'core', 'materials', 'library', src)
        im = lambda f, mode: Image.open(os.path.join(d, f)).convert(mode).resize((N, N), Image.LANCZOS)
        a = im('albedo.jpg', 'RGB')
        a.save(os.path.join(OUT, name + '.albedo.webp'), quality=88, method=6)
        r, g, _ = im('normal.jpg', 'RGB').split()
        Image.merge('RGB', (r, g, im('roughness.png', 'L'))).save(os.path.join(OUT, name + '.nr.webp'), lossless=True, method=4)
        px = a.resize((1, 1), Image.BOX).getpixel((0, 0))
        print('%-9s %-24s mean %s' % (name, src, ' '.join('%.3f' % ((q / 255) ** 2.2) for q in px)))


if __name__ == '__main__':
    main()
