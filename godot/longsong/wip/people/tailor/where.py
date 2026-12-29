import env, sys, numpy as np
from body import Man
from drape import *
"""where the threads are drawn out most, in the pattern, once he stands"""
m = measure(Man(sys.argv[1] if len(sys.argv) > 1 else 'm')); g = robe(m); A, T, *_ = m.rows('stand'); d = Drape(m, g, Scene(m)); c = d.cl
def tell(t):
    E = c.E; r = np.linalg.norm(c.x[E[:, 0]] - c.x[E[:, 1]], axis=1) / c.L; V = (g.V[E[:, 0]] + g.V[E[:, 1]]) / 2; b = np.argsort(-r)[:len(r) // 100]; x, y = np.abs(V[b, 0]), V[b, 1]; h = {}
    for a, q, l in zip(x, y, r[b]):
        k = (round(float(a) / .08) * .08, round(float(q) / .08) * .08); h.setdefault(k, []).append(l)
    print(t, 'worst hundredth: at pattern (out, up): many, how far drawn', sorted(((len(v), (round(k[0], 2), round(k[1], 2)), round(float(np.mean(v)), 2)) for k, v in h.items()), reverse=True)[:9])
o = d.fix
d.fix = lambda idx: (tell('girded'), o(idx)); d.dress((A[0], T[0])); tell('standing')
