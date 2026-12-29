import numpy as np, sys, env
from donors import *
from PIL import Image
row={'base_m':0,'base_f':1,'bronze':2,'scout':3,'bone':4,'f_scout':5,'f_bronze':6,'f_bone':7,'bald':8}
from donors import sk, get
H,W=sk.shape[0]//9,sk.shape[1]
def draw(tris,cols,c,span,px=420,yaw=0):
    # tris (n,3,3), cols (n,3) or (n,3,3); front view by painter with z buffer
    a=np.radians(yaw); R=np.array([[np.cos(a),0,-np.sin(a)],[0,1,0],[np.sin(a),0,np.cos(a)]]); P=(tris-c)@R.T; Z=np.full((px,px),-9.); I=np.zeros((px,px,3))+.12
    s=px/span; X=px/2+P[:,:,0]*s; Y=px/2-P[:,:,1]*s; N=np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]); N/=np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-12); sh=.45+.55*np.abs(N[:,2])
    for t in range(len(P)):
        x,y,z=X[t],Y[t],P[t,:,2]; x0,x1=int(max(0,x.min())),int(min(px-1,x.max()+1)); y0,y1=int(max(0,y.min())),int(min(px-1,y.max()+1))
        if x1<x0 or y1<y0: continue
        gx,gy=np.meshgrid(np.arange(x0,x1+1)+.5,np.arange(y0,y1+1)+.5); d=(y[1]-y[2])*(x[0]-x[2])+(x[2]-x[1])*(y[0]-y[2])
        if abs(d)<1e-9: continue
        a_=((y[1]-y[2])*(gx-x[2])+(x[2]-x[1])*(gy-y[2]))/d; b_=((y[2]-y[0])*(gx-x[2])+(x[0]-x[2])*(gy-y[2]))/d; c_=1-a_-b_; m=(a_>=0)&(b_>=0)&(c_>=0); zz=a_*z[0]+b_*z[1]+c_*z[2]; S=Z[y0:y1+1,x0:x1+1]; m&=zz>S; S[m]=zz[m]
        co=cols[t]; I[y0:y1+1,x0:x1+1][m]=(co*sh[t]) if co.ndim==1 else ((a_[...,None]*co[0]+b_[...,None]*co[1]+c_[...,None]*co[2])*sh[t])[m]
    return Image.fromarray((np.clip(I,0,1)*255).astype('u1'))
def headtris(key):
    q=get(key); v,uv,i=q['v'],q['uv'],q['i']; r=row[key.split('head_')[1].rsplit('_',1)[0]]; px=np.clip((uv[:,0]*W).astype(int),0,W-1); py=np.clip((uv[:,1]*H).astype(int),0,H-1)+r*H; c=sk[py,px]; return v[i],c[i]
if __name__=='__main__':
    G={s:np.load(env.S+'/tailor/out/game/robe_%s.npz'%s) for s in 'mf'}; ims=[]
    for key in sys.argv[1:]:
        s=key[0]; z=G[s]; a,ca=headtris(key); T=z['throat'][z['throat_t']]; C=z['collar'][z['collar_t']]; y0=1.55 if s=='m' else 1.345
        for yaw in (0,50):
            ims.append(draw(np.concatenate([a,T,C]),np.concatenate([ca,np.tile([[.55,.75,.55]],(len(T),1))[:,None].repeat(3,1),np.tile([[.9,.9,.95]],(len(C),1))[:,None].repeat(3,1)]),np.array([0,y0,0.]),.36,yaw=yaw))
    o=Image.new('RGB',(420*8,420*((len(ims)+7)//8)))
    for j,i in enumerate(ims): o.paste(i,(420*(j%8),420*(j//8)))
    o.save('out/necks.png')
