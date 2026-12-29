import env, numpy as np, look, sys
from body import Man, JX
from drape import LIN
m = Man('m'); skin = LIN('#b98560'); ims = []
for n, rs in (('sit', (0,)), ('read', (0,)), ('write', (0,)), ('cross', (0,)), ('chant', (10,)), ('study', (0,)), ('sup', (30,)), ('kneel', (0,)), ('pray', (0,)), ('prostrate', (0, 25, 45, 62, 80, 100)), ('bow', (40,)), ('horn', (0,)), ('sweep', (8,)), ('spear', (0,))):
    A, T, loop, went, fps = m.rows(n)
    for r in rs:
        B = m.skin(A[r], T[r]); hip = A[r][0] @ m.at[0] + T[r][0]; low = lambda k: B[m.D[:, [JX[q] for q in k]].sum(1) > .6][:, 1].min().round(3)
        near = (np.abs(B[:, 0] - hip[0]) < .16) & (np.abs(B[:, 2] - hip[2]) < .16) & (m.cls == 1)
        print(n, r, 'of', len(A), 'hip', hip.round(3), 'under the hips', B[near, 1].min().round(3), 'shins', low(['LeftLeg', 'RightLeg']), 'feet', low(['LeftFoot', 'RightFoot', 'LeftToeBase', 'RightToeBase']), 'hands', low(['LeftHand', 'RightHand']))
        ims += [look.view([(B, m.T, skin)], a, size=(300, 400), mid=(0, .75, 0), span=2.1, pitch=6) for a in (20, 90)]
print(look.sheet(ims, env.S + '/tailor/out/poses.jpg', 10))
