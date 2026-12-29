import numpy as np, look, sys
from donors import *
import env
from body import Man
g={'m':np.load(env.S+'/tailor/out/game/robe_m.npz'),'f':np.load(env.S+'/tailor/out/game/robe_f.npz')}
ims=[]
row={'base_m':0,'base_f':1,'bronze':2,'scout':3,'bone':4,'f_scout':5,'f_bronze':6,'f_bone':7,'bald':8}
for sex,h in (('m','base_m_0'),('m','bone_1'),('m','bronze_1'),('m','scout_0'),('f','f_bone_1'),('f','f_bronze_1'),('f','f_scout_1'),('f','f_scout_0')):
    q=get('%s/head_%s/0'%(sex,h)); v,n,uv,i=q['v'],q['n'],q['uv'],q['i']
    # colour of the picture at each point
    r=row[h.rsplit('_',1)[0]]; print(h,'uv',uv.min(0),uv.max(0), 'c', q['c'].min(0), q['c'].max(0))
    H,W=sk.shape[:2]; px=np.clip((uv[:,0]*W).astype(int),0,W-1); 
    for how in ('raw','row'):
        py=np.clip((uv[:,1]*H).astype(int),0,H-1) if how=='raw' else np.clip(((uv[:,1]%1)*H/9+r*H/9).astype(int),0,H-1)
        lum=sk[py,px].mean(1); low=v[:,1]<v[:,1].min()+.05
        print('   ',how,'dark points below:',int(((lum<.12)&low).sum()),'of',int(low.sum()),'| all',int((lum<.12).sum()))
