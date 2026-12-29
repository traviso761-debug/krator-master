"""the same man standing and in mid-step, with other cloth: python tryfold.py"""
import sys, numpy as np, env, look
from drape import *
m = measure(Man('m')); ims = []; saff = LIN('#d98a1f'); skin, shirt = m.seen(); A, T, loop, went, fps = m.rows('stand')
soft = dict(compress=1.2e-3, density=.42, bend=5e-5)
for label, cut, mat in (('waist .50', dict(waist=.50), soft), ('waist .50, chest .40', dict(waist=.50, chest=.40), soft), ('waist .56, hem .70', dict(waist=.56, wide=.70), soft), ('waist .50, softer still', dict(waist=.50), dict(compress=8e-4, density=.5, bend=2.5e-5))):
    g = robe(m, **cut); d = Drape(m, g, Scene(m), **mat); d.dress((A[0], T[0]), log=lambda *a: None); x = iron(d.cl.x[None].copy(), g.T)[0]; print(label, d.cl.stretch_stats(), round(d.ms, 1), 's')
    B = m.skin(A[0], T[0]); ims += [look.view([(B, skin, LIN('#b98560')), (B, shirt, LIN('#5a2018')), (x, g.T, saff)], a, size=(430, 640), mid=(0, .93, 0)) for a in (0, 60, 180)]
look.sheet(ims, env.S + '/tailor/out/fold.jpg', 6)
