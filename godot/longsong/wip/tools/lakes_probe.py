import sys, numpy as np
sys.path.insert(0,'/tmp/claude-0/s/204396838936/scratchpad/work')
from vmap import H, g
from scipy import ndimage
SEA=2103.07
for l in g['lakes']:
    b=l['box']; L=l['level']
    d=np.hypot((b[0]+b[2])/2,(b[1]+b[3])/2)
    if d>12000: continue
    st=8.0
    xs=np.arange(b[0],b[2]+.1,st); zs=np.arange(b[1],b[3]+.1,st)
    X,Z=np.meshgrid(xs,zs); w=H(X,Z)<L
    e=[]
    for nm,m,al in (('N',w[0],H(X[0],Z[0])),('S',w[-1],H(X[-1],Z[-1])),('W',w[:,0],H(X[:,0],Z[:,0])),('E',w[:,-1],H(X[:,-1],Z[:,-1]))):
        if m.any(): e.append('%s %d m, up to %.1f deep'%(nm,m.sum()*st,L-al.min()))
    lab,n=ndimage.label(w)
    print('%-12s level %7.1f box %s  wet %4.1f ha in %d pieces  %s'%(l['id'],L-SEA,[int(v) for v in b],w.sum()*st*st/1e4,n,'; '.join(e)))
