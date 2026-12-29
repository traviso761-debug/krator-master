"""the short cut on both bodies, standing, with its trims: python trytunic.py <m|f> [--new]"""
import sys, numpy as np, env, look
from drape import *
from trim import Trim, shirt as inner, throat
from record import dressed
sex = sys.argv[1]; m, g, d = dressed('tunic', sex, '--new' in sys.argv); A, T, *_ = m.rows('stand')
x = iron(d.cl.x[None].copy(), g.T)[0]; t = Trim(d); Y = np.vstack([x, t.lay(x, d.M)]); print(sex, g.n, 'points; trims', t.n, {k: len(v) for k, v in t.T.items()})
print('lowest', x[:, 1].min(), 'cuff', g.L, 'belt', g.V, g.vb)
skin, shirt = m.seen(); B = m.skin(A[0], T[0]); SP, SD, ST, _ = inner(m, d.sc.rest[:d.sc.n]); SX = m.skin(A[0], T[0], SP, SD); ims = []
saff, maro, dark = LIN('#d98a1f'), LIN('#6b2430'), LIN('#4a3a30')
for robe_, band, girdle, apron in ((saff, maro, maro, None), (LIN('#5a4a38'), LIN('#8a6a3a'), dark, dark)):
    for a in (0, 60, 180):
        p = [(B, skin, LIN('#b98560')), (SX, ST, LIN('#e8dcc0')), (Y, g.T, robe_)]
        for k in t.names:
            c = band if k == 'band' else girdle if k in ('girdle', 'ends0', 'ends1') else apron if k == 'apron' else None
            if c is not None:
                p.append((Y, t.T[k] + g.n, c))
        ims.append(look.view(p, a, size=(430, 640), mid=(0, .93, 0), span=2.0))
look.sheet(ims, env.S + '/tailor/out/tunic_%s.jpg' % sex, 6)
