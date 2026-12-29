"""a warden and a traveller: the short cut with plates and mirror, and with a cape: python trywarden.py <m|f> [movement@share ...]"""
import sys, pickle, os, numpy as np, env, look
from drape import *
from trim import Trim, shirt as inner, throat
from record import dressed
from extra import trousers, crest
sex = sys.argv[1]; m, g, d = dressed('tunic', sex); t = Trim(d); skin, _ = m.seen(); SP, SD, ST, _ = inner(m, d.sc.rest[:d.sc.n]); O = trousers(m); ims = []; size, mid, span = (430, 640), (0, .93, 0), 2.0
print({k: len(v) for k, v in t.T.items()})
saff, maro, dark, iron_, brass = LIN('#cf7f1c'), LIN('#5e1f27'), LIN('#3a271b'), LIN('#4b4340'), LIN('#c9a05a')
for q in sys.argv[2:] or ['stand@.1', 'spear@.5', 'walk@.4']:
    nm, f = q.split('@'); A, T, *_ = m.rows(nm); X = np.load(env.S + '/tailor/out/rec/tunic_%s_%s.npz' % (sex, nm))['X']; i = int(float(f) * (len(A) - 1)); x = X[i].astype('f8') / 1e4; Y = np.vstack([x, t.lay(x, (A[i], T[i]))]); B = m.skin(A[i], T[i]); c = m.at[0] * [0, 0, 0] + [A[i][0][0, 0] * 0 + (A[i][0] @ m.at[0] + T[i][0])[0], .93, (A[i][0] @ m.at[0] + T[i][0])[2]]
    for who, yaw in (('warden', 15), ('warden', 60), ('warden', 180), ('traveller', 15), ('traveller', 180)):
        p = [(B, skin, LIN('#b98560')), (m.skin(A[i], T[i], SP, SD), ST, LIN('#e8dcc0')), (Y, g.T, saff if who == 'warden' else LIN('#5c4630')), (m.skin(A[i], T[i], O['trousers'][0], O['trousers'][3]), O['trousers'][4], maro if who == 'warden' else LIN('#3a3028'))]
        for k, col in ((('band', maro), ('girdle', dark), ('ends0', dark), ('ends1', dark), ('plates', iron_), ('flaps', iron_), ('mirror', brass)) if who == 'warden' else (('band', dark), ('girdle', dark), ('ends0', dark), ('cape', LIN('#6a3a24')))):
            p.append((Y, t.T[k] + g.n, col))
        ims.append(look.view(p, yaw, size=size, mid=tuple(c), span=span))
look.sheet(ims, env.S + '/tailor/out/warden_%s.jpg' % sex, 5)
