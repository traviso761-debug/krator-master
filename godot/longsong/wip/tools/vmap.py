import json, sys, numpy as np
from PIL import Image, ImageDraw, ImageFont
D='/home/user/krator-master/godot/data/oidong-valley/longsong/'
g=json.load(open(D+'ground.json'))
near=np.fromfile(D+'near.bin','<f4').reshape(1201,1201)
mid=np.fromfile(D+'mid.bin','<f4').reshape(601,601)
wide=np.fromfile(D+'wide.bin','<f4').reshape(501,501)
def samp(a,step,half,x,z):
    u=(np.asarray(x)+half)/step; v=(np.asarray(z)+half)/step
    i=np.clip(np.floor(u).astype(int),0,a.shape[1]-2); j=np.clip(np.floor(v).astype(int),0,a.shape[0]-2)
    fu=np.clip(u-i,0,1); fv=np.clip(v-j,0,1)
    return (a[j,i]*(1-fu)+a[j,i+1]*fu)*(1-fv)+(a[j+1,i]*(1-fu)+a[j+1,i+1]*fu)*fv
def H(x,z):
    x=np.asarray(x,float); z=np.asarray(z,float)
    r=np.maximum(np.abs(x),np.abs(z))
    return np.where(r<2390, samp(near,4.0,2400.0,x,z), np.where(r<9590, samp(mid,32.0,9600.0,x,z), samp(wide,160.0,40000.0,x,z)))
old=[(q['name'],q['x'],q['z']) for q in json.load(open(D+'hamlets.json'))['hamlets']]
if __name__=='__main__':
    half=float(sys.argv[1]); cx=float(sys.argv[2]); cz=float(sys.argv[3]); out=sys.argv[4]; W=int(sys.argv[5]) if len(sys.argv)>5 else 1500
    new=json.load(open(sys.argv[6])) if len(sys.argv)>6 else []
    xs=np.linspace(cx-half,cx+half,W); zs=np.linspace(cz-half,cz+half,W)
    X,Z=np.meshgrid(xs,zs); h=H(X,Z)
    s=xs[1]-xs[0]
    gz,gx=np.gradient(h,s)
    n=np.dstack([-gx,-gz,np.ones_like(h)]); n/=np.linalg.norm(n,axis=2)[:,:,None]
    l=np.array([-0.5,-0.6,0.62]); l/=np.linalg.norm(l)
    sh=np.clip((n*l).sum(2),0,1)
    r=h-2103.07
    stops=[(-80,(70,110,80)),(-20,(96,140,84)),(0,(120,160,96)),(60,(160,176,110)),(200,(186,170,120)),(500,(172,150,122)),(1000,(160,146,138)),(1800,(215,215,220)),(4000,(250,250,255))]
    col=np.zeros(h.shape+(3,))
    for c in range(3): col[:,:,c]=np.interp(r,[a for a,_ in stops],[b[c] for _,b in stops])
    slope=np.degrees(np.arctan(np.hypot(gx,gz)))
    img=(col*(0.35+0.85*sh[:,:,None])).clip(0,255).astype(np.uint8)
    im=Image.fromarray(img); d=ImageDraw.Draw(im)
    T=lambda x,z:((x-cx+half)/s,(z-cz+half)/s)
    # contours
    for lev in range(-40,2000,20):
        pass
    for ln in g['streams_lines']:
        pts=ln.get('pts') or ln.get('line') or ln.get('p') or []
        q=[T(p[0],p[1]) for p in pts]
        w=max(1,int(float(ln.get('w',ln.get('width',6)))/s)) if isinstance(ln,dict) else 1
        if len(q)>1: d.line(q,fill=(40,90,170),width=max(1,w))
    for lk in g['lakes']:
        b=lk['box']; lev=lk['level']
        i0=max(0,int((b[0]-cx+half)/s)); i1=min(W,int((b[2]-cx+half)/s)+1); j0=max(0,int((b[1]-cz+half)/s)); j1=min(W,int((b[3]-cz+half)/s)+1)
        if i1>i0 and j1>j0:
            a=np.array(im); m=h[j0:j1,i0:i1]<lev
            a[j0:j1,i0:i1][m]=(50,100,175); im=Image.fromarray(a); d=ImageDraw.Draw(im)
    try: f=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',17)
    except Exception: f=None
    for k in range(int(-half//2000*2000),int(half)+1,2000):
        for a,b in (((cx+k,cz-half),(cx+k,cz+half)),((cx-half,cz+k),(cx+half,cz+k))):
            pass
    gx0=int(np.ceil((cx-half)/2000)*2000)
    for x in range(gx0,int(cx+half)+1,2000):
        p=T(x,0)[0]; d.line([(p,0),(p,W)],fill=(255,255,255,40),width=1); d.text((p+2,2),str(x),fill=(0,0,0),font=f)
    gz0=int(np.ceil((cz-half)/2000)*2000)
    for z in range(gz0,int(cz+half)+1,2000):
        p=T(0,z)[1]; d.line([(0,p),(W,p)],fill=(255,255,255,40),width=1); d.text((2,p+2),str(z),fill=(0,0,0),font=f)
    p=T(0,40); d.rectangle([p[0]-5,p[1]-5,p[0]+5,p[1]+5],fill=(255,255,255),outline=(0,0,0))
    for nme,x,z in old:
        p=T(x,z); d.ellipse([p[0]-4,p[1]-4,p[0]+4,p[1]+4],outline=(120,30,30),width=2); d.text((p[0]+6,p[1]-9),nme,fill=(120,30,30),font=f)
    for q in new:
        p=T(q['at'][0],q['at'][1]); d.ellipse([p[0]-6,p[1]-6,p[0]+6,p[1]+6],fill=(255,205,40),outline=(0,0,0)); d.text((p[0]+8,p[1]-9),q['name'],fill=(0,0,0),font=f)
    im.save(out)
