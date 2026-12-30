#!/usr/bin/env python3
"""The figures laid into the citadel's brickwork (godot/citadel/shaders/cd_brick.gdshader): one pixel to a header brick, 15 to a metre.
colour = the glaze, alpha 255 = glazed, 64 = a plain brick set proud, 0 = plain.   python3 godot/citadel/tools/make_bricks.py
No figure here has four bent arms, and none may."""
import os
import numpy as np
from PIL import Image

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data', 'art')
T = (0x2B, 0x86, 0x82, 255)      # copper in the glaze: the blue-green of every roof in the Vale
D = (0x17, 0x5C, 0x60, 255)      # the same, twice dipped
L = (0x1E, 0x39, 0x7A, 255)      # cobalt
W = (0xE2, 0xD9, 0xC2, 255)      # tin
K = (0x18, 0x17, 0x1C, 255)      # manganese
A = (0xB2, 0x79, 0x2A, 255)      # iron
UP = (0, 0, 0, 64)
NO = (0, 0, 0, 0)
IN = (255, 0, 0, 0)               # (figures without glaze only, their names begin with u: a brick laid back into the wall, where it is always in shadow)


def lay(name, w, h, f):
    """f(x, y) -> a brick, x from the figure's middle (half steps), y up from its foot"""
    a = np.zeros((h, w, 4), np.uint8)
    for j in range(h):
        for i in range(w):
            a[h - 1 - j, i] = f(i, j) or NO
    Image.fromarray(a, 'RGBA').save(os.path.join(OUT, 'br_%s.png' % name))
    print('br_%s %dx%d' % (name, w, h), 'glazed %.0f%%' % (100.0 * (a[..., 3] > 200).mean()))


def net(i, j):      # the plain wall: a lozenge net of proud bricks, one blue header at each crossing
    x, y = (i % 16) - 8, (j % 16) - 8
    m = abs(x) + abs(y)
    if m == 0:
        return T
    if (i + 8) % 16 - 8 == 0 and (j + 8) % 16 - 8 == 0:
        return L
    return UP if m == 8 or m == 4 else NO


def loz(i, j):      # lozenge in lozenge, 3.2 m wide and 4.3 high
    x, y = abs((i % 48) - 24 + 0.0), abs((j % 64) - 32 + 0.0)
    m = x * 4.0 / 3.0 + y
    if 30.6 < m <= 34.0:
        return T
    if m > 34.0:
        x, y = 24 - x, 32 - y
        q = x + y
        return A if q < 1.5 else (W if q < 3.0 else (L if q < 6.0 else (UP if 9.0 <= q < 10.5 else NO)))
    if 26.2 <= m < 27.6:
        return W if (i + j) % 2 == 0 else NO
    if 20.0 <= m < 22.4:
        return L
    if 15.0 <= m < 16.4:
        return UP
    x, y = (i % 48) - 24, (j % 64) - 32
    x, y = abs(x), abs(y)
    if max(x, y) <= 5 or x + y <= 8:
        if max(x, y) <= 1:
            return A
        if x + y <= 4:
            return W
        return T if (max(x, y) == 5 or x + y >= 7) else L
    return NO


def zig(i, j):      # chevrons, one above the other
    x = abs((i % 32) - 16)
    t = (j + x) % 24
    return {0: T, 1: T, 2: D, 4: W, 12: L, 13: L, 16: UP, 8: UP}.get(t, NO)


def strap(i, j):    # two straps that go over and under each other, slantwise; in every mesh a lozenge
    P = 28
    u, v = (i + j) % P, (i - j) % P
    a, b = u < 3, v < 3
    if a and b:
        a, b = ((i + j) // P + (i - j) // P) % 2 == 0, ((i + j) // P + (i - j) // P) % 2 == 1
    if a:
        return T if u != 1 else D
    if b:
        return W if v != 1 else L
    if u in (3, P - 1) or v in (3, P - 1):
        return NO
    du, dv = abs(u - 15.5), abs(v - 15.5)
    m = max(du, dv)
    if m <= 2.0:
        return A if m <= 0.6 else L
    if 5.0 <= m <= 6.4:
        return UP
    return NO


def star(i, j):     # stars of eight points, and between them crosses whose arms are straight and pointed
    P = 36
    x, y = abs((i % P) - P / 2.0 + 0.5), abs((j % P) - P / 2.0 + 0.5)
    s = max(min(max(x, y) - 10.0, 99), -99)
    d = (x + y) / 1.4142 - 10.0
    m = min(s, d)       # a square and the same square turned: their union
    if m <= 0.4:
        if m > -1.2:
            return T
        if x + y < 6.4:        # in it a smaller lozenge, and in that a smaller
            return W if x + y < 2.4 else L
        return UP if 8.0 < x + y < 9.4 else NO
    x2, y2 = P / 2.0 - x, P / 2.0 - y
    q = min(x2, y2)
    if q < 1.0:
        return W if q < 0.6 and (i + j) % 2 else NO
    return NO


def reed(i, j):     # for a tall narrow panel: lozenges end to end up its middle, a white thread on either side. 1.87 m wide
    x, y = abs((i % 28) - 13.5), abs((j % 36) - 17.5)
    if x > 12.6:
        return T
    if 11.4 < x < 12.6:
        return NO
    m = x * 1.7 + y
    if m < 1.6:
        return A
    if m < 5.0:
        return W
    if m < 9.0:
        return L
    if 12.0 <= m < 14.2:
        return T
    if 15.4 <= m < 16.6:
        return W if (i + j) % 2 == 0 else NO
    if m > 18.4:
        q = (11.4 - x) + (18 - y)
        return D if q > 9.6 and m > 20.4 and x < 11 else (UP if 19.2 < m else NO)
    return NO


def rug(i, j):      # what fills a blind arch: small lozenges close together, 1.6 m wide and 1.87 high, two kinds of them by turns
    P, Q = 24, 28
    a, b = i % P, j % Q
    x, y = abs(a - 11.5), abs(b - 13.5)
    m = x * Q / P + y
    other = m > 14.0
    if other:
        x, y = 12.0 - x, 14.0 - y
        m = x * Q / P + y
    if m > 12.2:
        return T
    if 10.0 < m <= 11.2:
        return W if (i + j) % 2 == 0 else NO
    if m < 1.7:
        return A if not other else W
    if m < 3.9:
        return W if not other else T
    if m < 6.2:
        return L if not other else D
    return UP if 7.4 < m < 8.6 else NO


def step(i, j):     # the Andes: pyramids of steps, one row up, one row down, a white line between
    x = abs((i % 36) - 18 + 0.5)
    y = j % 24
    h = 24 - 4 * int(x / 3.0)        # how high the pyramid stands here
    up = y < h
    nb = [abs(((i + a) % 36) - 18 + 0.5) for a in (-1, 1)]
    edge = up and (y == h - 1 or any(y >= 24 - 4 * int(q / 3.0) for q in nb))
    if y == 0 or y == 23:
        return W if (y == 0) != up or True else L
    if edge:
        return W
    return D if up else L


def ribbon(i, j):   # what winds round a column
    t = (i + j) % 32
    if t < 6:
        return T
    if t == 7 or t == 21:
        return W
    if 9 <= t < 13:
        return L
    if 15 <= t < 17:
        return A
    return UP if 24 <= t < 28 else NO


def belt(col, other):
    def f(i, j):
        return other if (i * 7 + j * 5) % 23 == 0 else col
    return f


def chain(i, j):    # a belt eight courses high: lozenges end to end
    x, y = abs((i % 16) - 8), abs((j % 12) - 5.5)
    if y > 5:
        return W
    m = x + y
    return L if m < 2 else (W if m < 3.6 else (T if m < 7.4 else L))


# THE SAME WITHOUT ANY GLAZE: what a mason can do who has been given bricks and nothing else (the tomb at Bukhara is built so)
def ubask(i, j):    # laid like the canes of a basket: three courses lying, three standing
    a, b = i % 16, j % 16
    lying = (a < 8) == (b < 8)
    q = (b if lying else a) % 8
    r = (a if lying else b) % 8
    if r == 7 or q == 7:
        return IN
    return UP if q % 3 != 2 else IN


def uloz(i, j):     # a net of lozenges, cut deep, in every mesh a smaller one
    x, y = abs((i % 24) - 12), abs((j % 24) - 12)
    m = x + y
    if m in (12, 11):
        return UP
    if m in (10, 13, 9, 14):
        return IN
    x2, y2 = 12 - x, 12 - y
    q = min(m, x2 + y2)
    return UP if q in (0, 4) else (IN if q in (2, 6) else NO)


def uzig(i, j):     # chevrons
    t = (j + abs((i % 16) - 8)) % 6
    return UP if t < 2 else (IN if t in (3, 4) else NO)


if __name__ == '__main__':
    lay('ubask', 16, 16, ubask)
    lay('uloz', 24, 24, uloz)
    lay('uzig', 16, 6, uzig)
    lay('net', 16, 16, net)
    lay('loz', 48, 64, loz)
    lay('zig', 32, 24, zig)
    lay('strap', 28 * 2, 28 * 2, strap)
    lay('star', 36, 36, star)
    lay('step', 36, 24, step)
    lay('reed', 28, 36, reed)
    lay('rug', 24, 28, rug)
    lay('ribbon', 32, 32, ribbon)
    lay('chain', 16, 12, chain)
    lay('t', 23, 23, belt(T, D))
    lay('l', 23, 23, belt(L, (0x2B, 0x4C, 0x96, 255)))
    lay('w', 23, 23, belt(W, (0xC9, 0xB8, 0x92, 255)))
    lay('k', 23, 23, belt(K, (0x30, 0x2C, 0x33, 255)))
    lay('plain', 8, 8, lambda i, j: NO)
