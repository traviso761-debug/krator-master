"""a monk, an elder and a keeper, standing: python trytrim.py [m|f] [full|bust|waist]"""
import sys, pickle, os, numpy as np, env, look
from drape import *
from trim import Trim, shirt as inner
sex = sys.argv[1] if len(sys.argv) > 1 else 'm'; view = sys.argv[2] if len(sys.argv) > 2 else 'full'; m = measure(Man(sex)); g = robe(m); A, T, *_ = m.rows('stand'); f = env.S + '/tailor/out/dressed_%s.npy' % sex; d = Drape(m, g, Scene(m))
if os.path.exists(f) and '--new' not in sys.argv:
    x, d.girded = pickle.load(open(f, 'rb')); d.cl.x[:] = x; d.M = (A[0], T[0]); d.now = d.sc.at(*d.M)
else:
    d.dress((A[0], T[0])); pickle.dump((d.cl.x.copy(), d.girded), open(f, 'wb'))
x = iron(d.cl.x[None].copy(), g.T)[0]; t = Trim(d); Y = np.vstack([x, t.lay(x, d.M)]); print('trims', t.n, 'points', {k: len(v) for k, v in t.T.items()})
skin, shirt = m.seen(); B = m.skin(A[0], T[0]); SP, SD, ST, _ = inner(m, d.sc.rest[:d.sc.n]); SX = m.skin(A[0], T[0], SP, SD); ims = []; saff, maro, dark = LIN('#d98a1f'), LIN('#6b2430'), LIN('#4a3a30')
size, mid, span = {'full': ((430, 640), (0, .93, 0), 2.0), 'bust': ((620, 560), (0, 1.38, 0), .85), 'waist': ((620, 560), (0, 1.0, 0), .8)}[view]
for robe_, band, girdle, sash, apron in ((saff, maro, maro, None, None), (maro, saff, LIN('#8a5a2a'), saff, None), (maro, saff, dark, None, dark)):
    for a in ((0, 60, 180) if view == 'full' else (20, -60, 170)):
        p = [(B, skin, LIN('#b98560')), (SX, ST, LIN('#e8dcc0') if robe_ == saff else LIN('#c9a05a')), (Y, g.T, robe_)]
        for k in t.names:
            c = band if k == 'band' else girdle if k in ('girdle', 'ends0', 'ends1') else sash if k == 'sash' else apron
            if c is not None:
                p.append((Y, t.T[k] + g.n, c))
        ims.append(look.view(p, a, size=size, mid=mid, span=span))
look.sheet(ims, env.S + '/tailor/out/trim_%s_%s.jpg' % (sex, view), 3 if view != 'full' else 9)
