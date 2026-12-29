import sys, os
from PIL import Image, ImageDraw
L = '/home/user/krator-master/core/materials/library'
names = [l.strip() for l in open(sys.argv[1]) if l.strip()]
W = 210; cols = 8
rows = (len(names) + cols - 1) // cols
S = Image.new('RGB', (cols * W, rows * (W + 16)), (24, 24, 24)); d = ImageDraw.Draw(S)
for i, n in enumerate(names):
    p = None
    for f in ('albedo.jpg', 'albedo.png', 'albedo.webp'):
        if os.path.exists(f'{L}/{n}/{f}'): p = f'{L}/{n}/{f}'; break
    x, y = (i % cols) * W, (i // cols) * (W + 16)
    if p:
        im = Image.open(p)
        if im.mode == 'RGBA':
            b = Image.new('RGB', im.size, (90, 110, 130)); b.paste(im, mask=im.split()[3]); im = b
        S.paste(im.convert('RGB').resize((W - 4, W - 4)), (x, y))
    d.text((x + 3, y + W - 3), n, fill=(255, 255, 255))
S.save(sys.argv[2], quality=88)
