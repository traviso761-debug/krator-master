"""a close look at one moment of a recorded movement: python close.py m sit 55 "30,150" y0 span [out]"""
import sys, numpy as np, env
from body import *
from drape import *
import look
LIN = lambda h: [(int(h[i:i+2],16)/255)**2.2 for i in (1,3,5)]
sex, name, i, yaws, y, span = sys.argv[1], sys.argv[2], int(sys.argv[3]), [float(a) for a in sys.argv[4].split(',')], float(sys.argv[5]), float(sys.argv[6])
m = measure(Man(sex)); g = robe(m); X = np.load(env.S + '/tailor/out/play_%s_%s.npz' % (sex, name))['X']; A, T, *_ = m.rows(name); i = min(i, len(A) - 1)
B = m.skin(A[i], T[i]); skin, shirt = m.seen(); h = m.spot((A[i], T[i]), 'Hips')
ims = [look.view([(B, skin, LIN('#b98560')), (B, shirt, LIN('#5a2018')), (X[i], g.T, LIN('#d98a1f'))], a, size=(760, 760), mid=(h[0], y, h[2]), span=span) for a in yaws]
look.sheet(ims, env.S + '/tailor/out/%s.jpg' % (sys.argv[7] if len(sys.argv) > 7 else 'close'), len(ims))
