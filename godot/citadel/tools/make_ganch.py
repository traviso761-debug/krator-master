#!/usr/bin/env python3
"""The three depths of the library's carved plaster (core/materials/library/plaster.ganch.carved), so that each can have a colour of its own (shaders/cd_ganch.gdshader):
red = the ground behind the leaves, green = the straps that stand out before them; where neither is, there is a leaf. Read out of the plaster's own pictures: the straps
are the one net that hangs together over the whole sheet, smooth and light; the ground is what lies in shadow.

  python3 tools/make_ganch.py            (numpy, scipy, pillow) -> data/art/gn_deep.png"""
import os
import numpy as np
from PIL import Image
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__))
LIB = os.path.join(HERE, '..', '..', '..', 'core', 'materials', 'library', 'plaster.ganch.carved')
OUT = os.path.join(HERE, '..', 'data', 'art', 'gn_deep.png')


def soft(x, s):
    return nd.gaussian_filter(x, s, mode='wrap')


def main():
    a = np.asarray(Image.open(os.path.join(LIB, 'albedo.jpg')).convert('RGB'), float) / 255
    r = np.asarray(Image.open(os.path.join(LIB, 'roughness.png')).convert('L'), float) / 255
    light = (a ** 2.2) @ np.array([0.2126, 0.7152, 0.0722])
    n = light.shape[0]
    s = nd.median_filter((soft(r, 2.0) < 0.662).astype(float), size=7, mode='wrap') > 0.5
    big = np.tile(nd.binary_opening(np.tile(s, (3, 3)), np.ones((9, 9)))[n:2 * n, n:2 * n], (3, 3))
    lab, _ = nd.label(big)
    size = np.bincount(lab.ravel())
    size[0] = 0
    strap = soft((lab == size.argmax())[n:2 * n, n:2 * n].astype(float), 1.0)
    deep = np.clip((0.50 - soft(light, 1.2)) / 0.16, 0, 1) * (1 - strap)
    m = np.zeros((n, n, 3), np.uint8)
    m[..., 0] = np.round(deep * 255)
    m[..., 1] = np.round(strap * 255)
    Image.fromarray(m).save(OUT, optimize=True)
    print('gn_deep.png  ground %.2f  straps %.2f  %d KB' % (deep.mean(), strap.mean(), os.path.getsize(OUT) // 1024))


if __name__ == '__main__':
    main()
