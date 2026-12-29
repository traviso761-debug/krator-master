"""the woven bands of the house, for hems, cuffs and collars: eight of them, 32 cords across and 128 throws long.   python bands.py <out.png>
R which of its two yarns lies on top, G how high it stands, B where a third (gold) is laid in. One under the other, 64 pixels high and 256 long each"""
import sys, numpy as np
from PIL import Image
W, L = 32, 128; y, x = np.mgrid[0:W, 0:L]; c = (W - 1) / 2; d = np.abs(y - c)


def rim(m, k=2):
    m = m.copy(); m[:k] = 1; m[-k:] = 1; m[k:k + 2] = 0; m[-k - 2:-k] = 0; return m


def lozenge(per, r, st=2):
    u = np.abs((x % per) - per / 2 + .5) // st * st; v = d // st * st; return u + v, r


out = []
out.append((((x + y) // 2 % 4 == 0) * 1., np.zeros((W, L))))                                          # 0 plain, a twill
a, r = lozenge(32, 12); out.append((rim(((a < 13) & (a >= 9)) | (a < 5)), (a < 3) * 1.))                # 1 stepped lozenges
u = np.abs((x % 32) - 15.5); h = u < np.maximum(1.0, d * .92); g = (d < 11) & h; frame = (d >= 10) & (d < 12) & (u < 11.5); out.append((rim(g | frame | ((np.abs(u - 15.5) < 1.6) & (d < 1.6))), ((d > 4) & (d < 9) & (u < d * .55) & (y > c)) * 1.))      # 2 hourglasses, the lower half full
u = x % 32; k = np.zeros((W, L), bool); k |= (y >= 24) & (y < 27); k |= (u < 3) & (y >= 6) & (y < 27); k |= (y >= 5) & (y < 8) & (u < 23); k |= (u >= 20) & (u < 23) & (y >= 5) & (y < 21); k |= (y >= 18) & (y < 21) & (u >= 9) & (u < 23); k |= (u >= 9) & (u < 12) & (y >= 12) & (y < 21); out.append((rim(k), np.zeros((W, L))))      # 3 a key
v = y - c; u = (x % 32) - 15.5; q = np.hypot(u, v); t = np.degrees(np.arctan2(v, u)) % 45; sp = np.minimum(t, 45 - t) / 57.3 * q; wheel = ((q < 11.5) & (q > 9)) | ((sp < .95) & (q < 10)) | (q < 2.6); u2 = np.abs((x + 16) % 32 - 15.5); out.append((rim(wheel | (u2 + d < 4)), (q < 1.6) * 1.))      # 4 the wheel
z = np.abs((x % 32) - 15.5) * 1.15 - 2; out.append((rim((np.abs(y - 6 - z) < 2.6) | (np.abs(25 - y - z) < .9)), np.zeros((W, L))))      # 5 a zigzag
s = c + 6 * np.sin(x / 32 * 2 * np.pi) * 1.0; out.append((rim((np.abs(y - s) < 2.2) | (np.abs(y - (2 * c - s)) < 1.1)), np.zeros((W, L))))      # 6 water
out.append((((d < 1.6) | ((d > 5) & (d < 7)) | ((d > 11) & (d < 14))) * 1., ((d > 8) & (d < 9.6) & (x % 8 < 4)) * 1.))                         # 7 lines
im = []
for fig, gold in out:
    fig = np.asarray(fig, float); F = np.kron(fig, np.ones((2, 2))); G = np.kron(gold, np.ones((2, 2))); Y, X = np.mgrid[0:64, 0:256]; cord = .5 + .5 * np.cos((Y + .5) / 2 * 2 * np.pi - np.pi); twist = .5 + .5 * np.cos((X + (Y // 2 % 2 * 2 - 1) * (Y % 2) * 1.3) / 4 * 2 * np.pi); im.append(np.stack([F, np.clip(.30 + .35 * cord + .20 * twist + .15 * F, 0, 1), G], 2))
Image.fromarray((np.concatenate(im) * 255).astype('u1')).save(sys.argv[1])
