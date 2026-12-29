import env, numpy as np, look
from drape import *
m = measure(Man('m')); g = robe(m); sc = Scene(m); d = Drape(m, g, sc); M0 = m.tpose(.02); saff, skin = LIN('#d98a1f'), LIN('#b98560'); ims = [look.view([(m.skin(*M0), m.T, skin), (g.X, g.T, saff)], a, mid=(0, 1.0, 0), span=2.0, size=(520, 520)) for a in (0, 90)]
d.cl.mu[:] = .04
for i in range(44):
    d.step(M0, 1, .45 + .55 * min(1, i / 34), g=(0, -9.81 * min(1, max(0, i - 22) / 20), 0), damp=40.)
    if i in (16, 43):
        B = d.now[0][:sc.n]; ims.append(look.view([(B, m.T, skin), (d.cl.x, g.T, saff)], 0, mid=(-.1, 1.0, 0), span=2.0, size=(520, 520)))
        ims.append(look.view([(B, m.T, skin), (d.cl.x, g.T, saff)], 90, mid=(0, 1.0, 0), span=2.0, size=(520, 520)))
        continue
        cut = lambda P, T: T[(P[T][:, :, 2].mean(1) < .0)]
        ims.append(look.view([(B, cut(B, m.T), skin), (d.cl.x, cut(d.cl.x, g.T), saff)], 0, mid=(-.1, 1.0, 0), span=2.0, size=(520, 520)))
print(look.sheet(ims, env.S + '/tailor/out/pit.jpg', 4))
