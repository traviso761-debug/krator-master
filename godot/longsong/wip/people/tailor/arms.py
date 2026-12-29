import env, numpy as np, look, sys
from body import Man, JX
from drape import *
"""the arms coming down, from the right side and the front: where does the sleeve take hold of the skirt?"""
m = measure(Man('m')); g = robe(m); skin, col = LIN('#b98560'), np.repeat(np.array(LIN('#d98a1f'))[None], g.n, 0); sl = g.sleeve > .5; col[sl & (g.V[:, 0] < 0)] = LIN('#8a3324'); col[sl & (g.V[:, 0] > 0)] = LIN('#2e5a8a')
A, T, *_ = m.rows('stand'); d = Drape(m, g, Scene(m)); ims = []; n = [0]; st = d.step
def step(M, *a, **k):
    st(M, *a, **k); n[0] += 1
    if n[0] in (124, 142, 152, 162, 170, 178, 200, 258):
        B = d.now[0][:d.sc.n]
        for yaw in (0, -60, -120):
            ims.append(look.view([(B, m.T, skin), (d.cl.x, g.T, col)], yaw, size=(330, 420), mid=(0, 1.02, 0), span=1.35))
d.step = step; d.dress((A[0], T[0])); print(n[0], look.sheet(ims, env.S + '/tailor/out/arms.jpg', 6))
