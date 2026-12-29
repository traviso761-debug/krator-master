import numpy as np, sys
from necks2 import draw, get, row, W, H, sk
from PIL import Image
ims=[]; cut=float(sys.argv[1]) if len(sys.argv)>1 else 0
for key in ('m/head_base_m_0/0','m/head_bone_0/0','m/head_bronze_0/0','m/head_scout_0/0'):
    q=get(key); v,uv,i,c=q['v'],q['uv'],q['i'],q['c']; r=row[key.split('head_')[1].rsplit('_',1)[0]]; px=np.clip((uv[:,0]*W).astype(int),0,W-1); py=np.clip((uv[:,1]*H).astype(int),0,H-1)+r*H; col=sk[py,px]*.6+.25
    hair=c[:,0]; print(key,'hair share values',np.unique(np.round(hair,1)),np.unique(np.round(c[:,1],1)), 'hair points below 1.62:',int(((hair>.5)&(v[:,1]<1.62)).sum()),'lowest hair',v[hair>.5,1].min() if (hair>.5).any() else None)
    col=np.where(hair[:,None]>.5,np.array([.85,.85,.95]),col); t=v[i]; cc=col[i]
    if cut:
        k=~((hair[i]>.5).all(1)&(v[i][:,:,1].mean(1)<cut)); t,cc=t[k],cc[k]
    for yaw in (0,90,180): ims.append(draw(t,cc,np.array([0,1.72,0.]),.46,300,yaw))
o=Image.new('RGB',(300*6,600))
for j,a in enumerate(ims): o.paste(a,(300*(j%6),300*(j//6)))
o.save('out/hairs.png')
