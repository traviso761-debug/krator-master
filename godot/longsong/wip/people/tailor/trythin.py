import sys, time, pages
from pages import *
import thin
sex = sys.argv[1]; c = Cloth(sex); g = c.g; P = []
for q, f in (('talk', .3), ('walk', .1), ('walk', .6), ('bow', .4), ('debate', .3), ('kora', .7), ('sack', .4), ('sweep', .5), ('plant', .5), ('greet', .5), ('orate', .4), ('tell', .5), ('sit', .5), ('cross', .5), ('prostrate', .5), ('write', .5)):
    if os.path.exists(REC % (sex, q)):
        X = np.load(REC % (sex, q))['X']; P.append(X[int(f * len(X))].astype('f8') / 1e4)
P = np.array(P); print(len(P), 'postures'); t = time.time(); m = thin.Mesh(P, g.T, g.Tuv, g.UV, g.of, g.pid); print(m.sign, 'made ready %.0f s' % (time.time() - t), flush=True)
from look import view, sheet
im = []; full = [(P[k], g.T) for k in (0, 1, 4)]
for n in (len(P[0]), 8000, 2300, 600):
    T, Tu = m.to(n) if n < len(P[0]) else (g.T, g.Tuv); off = []
    from scipy.spatial import cKDTree
    for k in range(len(P)):
        d, _ = cKDTree(np.concatenate([(P[k][T] * w[None, :, None]).sum(1) for w in np.random.default_rng(1).dirichlet((1, 1, 1), max(6, 60000 // len(T)))])).query(P[k]); off.append(np.sqrt((d ** 2).mean()) * 1000)
    print(n, 'asked,', len(np.unique(T)), 'points,', len(T), 'triangles; the fine cloth lies off it by %.1f mm' % np.mean(off), '%.0f s' % (time.time() - t), flush=True); im += [view([(P[k], T, (.85, .52, .14))], a, (420, 640)) for k, a in ((0, 25), (1, 60), (4, -30))]
sheet(im, 'thin_%s.jpg' % sex, 6)
