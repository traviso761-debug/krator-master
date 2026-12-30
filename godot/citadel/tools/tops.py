"""WHAT IS DRAWN, SEEN FROM ABOVE: the triangles of a zone out of the folder tools/drawn.gd wrote (CITADEL_RAW/drawn), as heights in the zone's own axes. make_walk.py asks it how
high a seat is, map.py draws a room with it."""
import json, os
import numpy as np
D = os.path.join(os.environ.get('CITADEL_RAW', '.'), 'drawn') + '/'
RES = 0.05


def tris(zone, y0, y1, box=None):
    """all triangles whose highest corner lies in y0..y1 (zone's axes), as (n,3,3)"""
    J=json.load(open(D+zone+'.json')); raw=np.memmap(D+zone+'.bin',np.uint8,'r')
    out=[]
    for key,off,nv,ni,xs in J['meshes']:
        v=np.frombuffer(raw[off:off+nv*12].tobytes(),np.float32).reshape(-1,3).astype(np.float64)
        ix=np.frombuffer(raw[off+nv*12:off+nv*12+ni*4].tobytes(),np.int32).reshape(-1,3)
        lo,hi=v.min(0),v.max(0)
        c=np.array([[a,b,d] for a in (lo[0],hi[0]) for b in (lo[1],hi[1]) for d in (lo[2],hi[2])])
        for x in xs:
            M=np.array(x).reshape(3,4)
            q=c@M[:,:3].T+M[:,3]
            if q[:,1].min()>y1 or q[:,1].max()<y0: continue
            if box is not None and (q[:,0].min()>box[2] or q[:,0].max()<box[0] or q[:,2].min()>box[3] or q[:,2].max()<box[1]): continue
            w=(v@M[:,:3].T+M[:,3])[ix]
            t=w[:,:,1].max(1)
            m=(t>=y0)&(t<=y1)
            if box is not None:
                m&=(w[:,:,0].min(1)<box[2])&(w[:,:,0].max(1)>box[0])&(w[:,:,2].min(1)<box[3])&(w[:,:,2].max(1)>box[1])
            if m.any(): out.append(w[m])
    return np.concatenate(out) if out else np.zeros((0,3,3))


def raster(T, box, flat=.5):
    """highest point per cell of the triangles that are rather flat"""
    W=int(round((box[2]-box[0])/RES)); L=int(round((box[3]-box[1])/RES))
    H=np.full(W*L,-1e9)
    n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); ln=np.linalg.norm(n,axis=1)
    ok=(ln>1e-9)&(np.abs(n[:,1])>flat*ln)
    T=T[ok]; n=n[ok]
    a=(T[:,:,0]-box[0])/RES-.5; b=(T[:,:,2]-box[1])/RES-.5
    i0=np.ceil(a.min(1)).astype(int); i1=np.floor(a.max(1)).astype(int); j0=np.ceil(b.min(1)).astype(int); j1=np.floor(b.max(1)).astype(int)
    size=np.maximum(i1-i0,j1-j0)+1
    d=(b[:,1]-b[:,2])*(a[:,0]-a[:,2])+(a[:,2]-a[:,1])*(b[:,0]-b[:,2])
    d=np.where(np.abs(d)<1e-12,1e-12,d)
    # the small ones: their middle
    s=size<=0
    ci=np.round(a[s].mean(1)).astype(int); cj=np.round(b[s].mean(1)).astype(int); y=T[s][:,:,1].mean(1)
    m=(ci>=0)&(ci<W)&(cj>=0)&(cj<L); np.maximum.at(H,ci[m]*L+cj[m],y[m])
    for lo,hi in ((1,2),(3,4),(5,8),(9,16),(17,40),(41,100)):
        q=np.nonzero((size>=lo)&(size<=hi))[0]
        for c in range(0,len(q),200000):
            r=q[c:c+200000]
            A,B,Dn=a[r],b[r],d[r]
            for di in range(hi):
                I=i0[r]+di
                for dj in range(hi):
                    Jx=j0[r]+dj
                    m=(I<=i1[r])&(Jx<=j1[r])&(I>=0)&(I<W)&(Jx>=0)&(Jx<L)
                    if not m.any(): continue
                    k=np.nonzero(m)[0]
                    u=((B[k,1]-B[k,2])*(I[k]-A[k,2])+(A[k,2]-A[k,1])*(Jx[k]-B[k,2]))/Dn[k]
                    v=((B[k,2]-B[k,0])*(I[k]-A[k,2])+(A[k,0]-A[k,2])*(Jx[k]-B[k,2]))/Dn[k]
                    w=1-u-v
                    g=(u>=-1e-6)&(v>=-1e-6)&(w>=-1e-6)
                    k=k[g]
                    if len(k)==0: continue
                    Y=T[r[k]][:,:,1]
                    np.maximum.at(H,I[k]*L+Jx[k],u[g]*Y[:,0]+v[g]*Y[:,1]+w[g]*Y[:,2])
    for r in np.nonzero(size>100)[0]:
        I=np.arange(max(i0[r],0),min(i1[r],W-1)+1); Jx=np.arange(max(j0[r],0),min(j1[r],L-1)+1)
        if len(I)==0 or len(Jx)==0: continue
        II,JJ=np.meshgrid(I,Jx,indexing='ij')
        u=((b[r,1]-b[r,2])*(II-a[r,2])+(a[r,2]-a[r,1])*(JJ-b[r,2]))/d[r]
        v=((b[r,2]-b[r,0])*(II-a[r,2])+(a[r,0]-a[r,2])*(JJ-b[r,2]))/d[r]
        w=1-u-v
        g=(u>=-1e-6)&(v>=-1e-6)&(w>=-1e-6)
        k=II[g]*L+JJ[g]
        H[k]=np.maximum(H[k],u[g]*T[r,0,1]+v[g]*T[r,1,1]+w[g]*T[r,2,1])
    H=H.reshape(W,L); H[H<-1e8]=np.nan
    return H


def heights(zone, pts, y0, y1):
    """all flat faces over or under each point (x,z) between y0 and y1: sorted lists"""
    P=np.array(pts,float); box=(P[:,0].min()-.1,P[:,1].min()-.1,P[:,0].max()+.1,P[:,1].max()+.1)
    T=tris(zone,y0,y1,box); n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); ln=np.linalg.norm(n,axis=1)
    T=T[(ln>1e-9)&(np.abs(n[:,1])>.6*ln)]
    out=[]
    for p in P:
        a,b=T[:,:,0]-p[0],T[:,:,2]-p[1]
        c=(a.min(1)<=0)&(a.max(1)>=0)&(b.min(1)<=0)&(b.max(1)>=0)
        a,b,Y=a[c],b[c],T[c][:,:,1]
        d=(b[:,1]-b[:,2])*(a[:,0]-a[:,2])+(a[:,2]-a[:,1])*(b[:,0]-b[:,2]); d=np.where(np.abs(d)<1e-12,1e-12,d)
        u=((b[:,1]-b[:,2])*(-a[:,2])+(a[:,2]-a[:,1])*(-b[:,2]))/d; v=((b[:,2]-b[:,0])*(-a[:,2])+(a[:,0]-a[:,2])*(-b[:,2]))/d; w=1-u-v
        g=(u>=-1e-6)&(v>=-1e-6)&(w>=-1e-6)
        y=np.unique(np.round(u[g]*Y[g][:,0]+v[g]*Y[g][:,1]+w[g]*Y[g][:,2],2))
        out.append(y.tolist())
    return out
