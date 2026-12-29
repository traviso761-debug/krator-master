import sys, env, moves, numpy as np, look, time
from body import Man, JX
from drape import LIN
from PIL import Image, ImageDraw
m = Man('m'); skin = LIN('#b98560'); ims = []; names = sys.argv[2:]
for n in names:
    t = time.time()
    try:
        A, T, loop, went, fps = m.rows(n)
    except Exception as e:
        print(n, 'FAILED', type(e).__name__, str(e)[:120]); continue
    hip = np.array([A[i][0] @ m.at[0] + T[i][0] for i in range(len(A))]); print('%-9s %4d rows loop %s went %.2f hip y %.2f..%.2f x %.2f..%.2f z %.2f..%.2f  %.0f s' % (n, len(A), loop, went, hip[:, 1].min(), hip[:, 1].max(), hip[:, 0].min(), hip[:, 0].max(), hip[:, 2].min(), hip[:, 2].max(), time.time() - t))
    for r in np.linspace(0, len(A) - 1, 7).astype(int)[:6]:
        ims.append(look.view([(m.skin(A[r], T[r]), m.T, skin)], 35, size=(220, 300), mid=(0, .85, 0), span=2.2, pitch=8))
print(look.sheet(ims, env.S + '/tailor/out/' + sys.argv[1], 12))
