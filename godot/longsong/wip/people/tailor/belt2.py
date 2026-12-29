import sys, env, moves, numpy as np
from drape import *
from record import dressed
from trim import Trim
cut,sex=sys.argv[1:3]
m,g,d=dressed(cut,sex); t=Trim(d)
X,mid=d.girded[0],d.girded[3][0]; y=d.girded[3][2]
b=np.abs(X[:,1]-y)<.066*.62; b&=g.sleeve<.01
a=np.arctan2(X[b,0]-mid[0],X[b,2]-mid[2])%(2*np.pi); r=np.hypot(X[b,0]-mid[0],X[b,2]-mid[2]); nt=24; k=(a/(2*np.pi)*nt).astype(int)
P=m.P; q=(np.abs(P[:,1]-y)<.03)&(m.cls==1); A=np.arctan2(P[q,0]-mid[0],P[q,2]-mid[2])%(2*np.pi); R=np.hypot(P[q,0]-mid[0],P[q,2]-mid[2]); K=(A/(2*np.pi)*nt).astype(int)
print('belt at',round(float(y),3),'mid',np.round(mid,3), 'line', round(float(g.vb),3))
print('deg  body  cloth 10 50 90 max')
for j in range(nt): print('%4d  %.3f   %s  %.3f'%(j*15+7, R[K==j].max() if (K==j).any() else -1, ' '.join('%.3f'%v for v in np.percentile(r[k==j],[10,50,90])), r[k==j].max()))
G=t.rides[0][:960].reshape(80,12,3); print('girdle outer', np.round(np.hypot(G[::8,:,0]-mid[0],G[::8,:,2]-mid[2]).max(1),3))
