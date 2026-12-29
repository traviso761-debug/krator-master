# survey sheets of the hamlets' ground: heights every metre or two as lines, water, slope; 640 m across, north up. python sites.py <id> <x> <z> [half] ...
import sys, json, numpy as np
sys.path.insert(0,'/tmp/claude-0/s/204396838936/scratchpad/work')
from vmap import H as H0, g
from PIL import Image, ImageDraw, ImageFont
SEA=2103.07
def ss(a,b,x):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def H(X,Z):
    X=np.asarray(X,float); Z=np.asarray(Z,float); h=np.array(H0(X,Z),float)-SEA
    x0,x1,z0,z1=X.min()-200,X.max()+200,Z.min()-200,Z.max()+200
    for l in g['lakes']:
        b=l['box']
        if l['id']=='ov.tarn.13' or b[0]>x1 or b[2]<x0 or b[1]>z1 or b[3]<z0: continue
        cx,cz,hx,hz=(b[0]+b[2])/2,(b[1]+b[3])/2,(b[2]-b[0])/2,(b[3]-b[1])/2; L=l['level']-SEA; c=min(130,.7*min(hx,hz))
        qx=np.abs(X-cx)-hx+c; qz=np.abs(Z-cz)-hz+c
        e=c-np.hypot(np.maximum(qx,0),np.maximum(qz,0))-np.minimum(np.maximum(qx,qz),0)
        qx-=c; qz-=c; o=np.hypot(np.maximum(qx,0),np.maximum(qz,0))+np.minimum(np.maximum(qx,qz),0)
        d=L+.75-5.2*ss(44,138,e)-6.5*ss(-10,62,o)-h
        k=np.ones(h.shape)
        for s in g['streams_lines']:
            p=np.array(s['pts'],float)[:,:2]; m=(p[:,0]>b[0]-130)&(p[:,0]<b[2]+130)&(p[:,1]>b[1]-130)&(p[:,1]<b[3]+130); i=np.where(m)[0]
            for j in i:
                if j+1>=len(p): continue
                v=p[j+1]-p[j]; LL=(v@v) or 1e-9; u=np.clip(((X-p[j,0])*v[0]+(Z-p[j,1])*v[1])/LL,0,1)
                k=np.minimum(k,ss(2,16,np.hypot(X-p[j,0]-u*v[0],Z-p[j,1]-u*v[1])-s['w']*.5))
        on=(h<=L+1.2)&(o<80)&(o>-175)&(d>-1.6)
        h=np.where(on,h+k*.5*(d+np.sqrt(d*d+.36)),h)
    return h+SEA
f=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',13)
def sheet(name,cx,cz,half=320.0,W=800,every=None):
    xs=np.linspace(-half,half,W); X,Z=np.meshgrid(cx+xs,cz+xs); h=H(X,Z)-SEA
    y0=float(H(cx,cz))-SEA
    d=h-y0; rng=d.max()-d.min()
    e=every or (1.0 if rng<25 else (2.0 if rng<60 else 5.0))
    gz,gx=np.gradient(h,xs[1]-xs[0]); sl=np.degrees(np.arctan(np.hypot(gx,gz)))
    n=np.dstack([-gx,-gz,np.ones_like(h)]); n/=np.linalg.norm(n,axis=2)[:,:,None]
    sh=np.clip((n*np.array([-.5,-.6,.62])/np.linalg.norm([.5,.6,.62])).sum(2),0,1)
    base=np.zeros(h.shape+(3,)); t=np.clip((d-d.min())/max(rng,1),0,1)
    for c,(a,b) in enumerate(((118,206),(150,190),(96,150))): base[:,:,c]=a+(b-a)*t
    base*= (0.55+0.6*sh)[:,:,None]
    wet=np.zeros(h.shape,bool)
    for l in g['lakes']:
        b=l['box']
        if b[0]-5<=cx+half and b[2]+5>=cx-half and b[1]-5<=cz+half and b[3]+5>=cz-half and l['id']!='ov.tarn.13':
            wet|=(h<l['level']-SEA)&(X>=b[0])&(X<=b[2])&(Z>=b[1])&(Z<=b[3])
    near=[]
    for s in g['streams_lines']:
        p=np.array(s['pts'],float)
        m=(np.abs(p[:,0]-cx)<half+300)&(np.abs(p[:,1]-cz)<half+300)
        idx=np.where(m)[0]
        if not len(idx): continue
        q=p[max(0,idx.min()-1):idx.max()+2]
        best=np.full(h.shape,1e9); lev=np.zeros(h.shape)
        for a,b in zip(q[:-1],q[1:]):
            v=b[:2]-a[:2]; L=(v@v) or 1e-9
            u=np.clip(((X-a[0])*v[0]+(Z-a[1])*v[1])/L,0,1)
            dd=np.hypot(X-a[0]-u*v[0],Z-a[1]-u*v[1]); m2=dd<best; best=np.where(m2,dd,best); lev=np.where(m2,a[2]+(b[2]-a[2])*u,lev)
        w=(best<s['w']*.5)
        if w.any(): near.append((s['id'],s['w'],float(np.median((lev-SEA)[w]))))
        wet|=w
    base[wet]=base[wet]*.35+np.array([60,110,170])*.65
    k=np.floor(d/e); line=(k!=np.roll(k,1,0))|(k!=np.roll(k,1,1)); line[0]=line[:,0]=False
    big=(np.floor(d/(5*e))!=np.roll(np.floor(d/(5*e)),1,0))|(np.floor(d/(5*e))!=np.roll(np.floor(d/(5*e)),1,1)); big[0]=big[:,0]=False
    base[line]*=.72; base[big]*=.55
    im=Image.fromarray(np.clip(base,0,255).astype('uint8')); dr=ImageDraw.Draw(im)
    s=W/(2*half)
    for r in (110,235):
        dr.ellipse([W/2-r*s,W/2-r*s,W/2+r*s,W/2+r*s],outline=(255,240,200) if r==110 else (255,170,90))
    for q in range(-300,301,100):
        for p in range(-300,301,100):
            u,v=(q/ (2*half)+.5)*W,(p/(2*half)+.5)*W
            y=float(H(cx+q,cz+p))-SEA-y0
            dr.point((u,v),(0,0,0)); dr.text((u+2,v-6),'%.1f'%y,(20,10,0),font=f)
    a=np.radians(np.arange(0,360,15))
    dr.text((6,4),'%s (%d, %d)  y %.1f over the forecourt; lines every %g m; slope mid %.0f, most %.0f; %s'%(name,cx,cz,y0,e,np.median(sl[np.hypot(X-cx,Z-cz)<110]),sl[np.hypot(X-cx,Z-cz)<235].max(),near),(0,0,0),font=f)
    # toward the house
    v=np.array([-cx,-cz]); v=v/np.linalg.norm(v)
    dr.line([W/2,W/2,W/2+v[0]*60,W/2+v[1]*60],(200,30,30),2)
    return im
if __name__=='__main__':
    q=json.loads(sys.argv[1]); out=sys.argv[2]; cols=int(sys.argv[3]) if len(sys.argv)>3 else 2
    ims=[sheet(*r) for r in q]
    w,h=ims[0].size; S=Image.new('RGB',(w*cols,h*((len(ims)+cols-1)//cols)),(255,255,255))
    for i,m in enumerate(ims): S.paste(m,((i%cols)*w,(i//cols)*h))
    S.save(out)
