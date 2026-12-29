"""every movement of a cut, let hang: python record.py <robe|tunic> <m|f> [movements...]   (what is there already is left alone)"""
import os, sys, time, pickle, env, moves, numpy as np
from drape import *
UPS = 'stand wait behind folded talk tell agree orate lamp bear sweep stir knead water paint peer eat applaud watch debate radio cipher point tinker lens pour bow greet give mend draw plant'
WALKS = 'walk stroll pace tray sack basket kora'
LIST = {'robe': UPS + ' ' + WALKS + ' pray prostrate sit sit2 sittalk sitdrink read write count doze hark rub cross chant nod horn sup gab scribe study listen',
        'tunic': 'stand wait behind folded talk tell agree spear lamp bear sweep stir knead water beat crank mend draw plant unload saw bellows tinker lens pour watch applaud cheer bow greet kata spar block debate walk pace tray sack basket kora litter yoke litter2 yoke2 pray prostrate sit sittalk sitdrink read write count doze cross chant nod sup gab scribe study listen'}
CUT = {'robe': robe, 'tunic': lambda m: robe(m, hem=.43, wide=.52, waist=.46, sleeve=.20, long=.80)}


def dressed(cut, sex, new=False):
    f = env.S + '/tailor/out/dressed_%s_%s.pkl' % (cut, sex); m = measure(Man(sex)); g = CUT[cut](m); A, T, *_ = m.rows('stand'); d = Drape(m, g, Scene(m))
    if new or not os.path.exists(f):
        d.dress((A[0], T[0])); pickle.dump(d.state()[:4] + (d.girded, d.ties, d.pins, d.shots), open(f, 'wb'))
    x, v, M, p, d.girded, d.ties, d.pins, d.shots = pickle.load(open(f, 'rb')); d.cl.x[:] = x; d.cl.v[:] = v; d.M = M; d.now = d.sc.at(*M); d.cl.attach(d.sc.col, d.now[0]); d.ring = d.girded[3]; return m, g, d


if __name__ == '__main__':
    cut, sex = sys.argv[1:3]; m, g, d = dressed(cut, sex, '--new' in sys.argv); q = d.state(); base = {'feet': q}; out = env.S + '/tailor/out/rec/'; os.makedirs(out, exist_ok=True); t0 = time.time(); print(cut, sex, g.n, 'points', flush=True)
    for name in ([a for a in sys.argv[3:] if a[0] != '-'] or LIST[cut].split()):
        f = out + '%s_%s_%s.npz' % (cut, sex, name)
        if os.path.exists(f) and '--again' not in sys.argv:
            continue
        try:
            k = postures(name)
            if k not in base:
                d.back(q); base[k] = d.bench() if k == 'chair' else d.floor()
            d.back(base[k]); X = d.play(name, log=lambda *a: print(*a, flush=True)); np.savez_compressed(f, X=np.round(X * 1e4).astype('i2'))
        except Exception as e:
            print('  FAILED', name, type(e).__name__, e, flush=True)
    print('done in %.0f s' % (time.time() - t0), flush=True)
