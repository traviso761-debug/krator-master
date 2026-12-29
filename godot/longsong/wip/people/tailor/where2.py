import pickle, numpy as np, env
from drape import *
m = measure(Man('m')); g = robe(m); d = Drape(m, g, Scene(m)); x, ring = pickle.load(open('out/dressed_m.npy','rb')); mid, h, y = ring; i = d.belt; f = i[~g.back[i]]; o = np.argsort(g.V[f, 0]); f = f[o]; th = np.degrees(np.arctan2(x[f, 0] - mid[0], x[f, 2] - mid[2])); r = np.hypot(x[f, 0] - mid[0], x[f, 2] - mid[2])
for a in np.linspace(-.5, .5, 21):
    j = np.argmin(np.abs(g.V[f, 0] - a)); print('pattern x %.3f  angle %6.1f  r %.3f  world x %.3f z %.3f y %.3f' % (g.V[f[j], 0], th[j], r[j], x[f[j], 0], x[f[j], 2], x[f[j], 1]))
print('mid', mid, 'ring', h.min(), h.max(), 'y', y, 'side', np.interp(g.vb, *g.side_line))
