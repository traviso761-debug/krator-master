import json, sys, numpy as np
sys.path.insert(0,'/tmp/claude-0/s/204396838936/scratchpad/work')
from vmap import H, g, D
SEA=2103.07
lakes=g['lakes']; streams=g['streams_lines']
def water(x,z):
    best=(1e9,'')
    for l in streams:
        p=np.array(l['pts'])[:, :2]
        d=np.hypot(p[:,0]-x,p[:,1]-z).min()-l['w']/2
        if d<best[0]: best=(d,l['id'])
    for l in lakes:
        b=l['box']
        if x<b[0]-2500 or x>b[2]+2500 or z<b[1]-2500 or z>b[3]+2500: continue
        X,Z=np.meshgrid(np.arange(b[0],b[2]+1,32.0),np.arange(b[1],b[3]+1,32.0))
        m=H(X,Z)<l['level']
        if not m.any(): continue
        d=np.hypot(X[m]-x,Z[m]-z).min()
        if d<best[0]: best=(d,l['id'])
    return best
def flat(x,z,r=110.0):
    a=np.linspace(-r,r,12); X,Z=np.meshgrid(x+a,z+a); h=H(X,Z)
    A=np.c_[X.ravel()-x,Z.ravel()-z,np.ones(X.size)]
    c,_,_,_=np.linalg.lstsq(A,h.ravel(),rcond=None)
    res=h.ravel()-A@c
    return np.degrees(np.arctan(np.hypot(c[0],c[1]))), np.degrees(np.arctan2(c[0],-c[1]))%360, res.std()
def horizon(x,z,az,far=14000.0):
    # altitude of the land's edge toward azimuth az (0 north, 90 east)
    d=np.concatenate([np.arange(60,2000,20.0),np.arange(2000,far,120.0)])
    X=x+d*np.sin(np.radians(az)); Z=z-d*np.cos(np.radians(az))
    e=H(x,z)+1.7
    return float(np.degrees(np.arctan2(H(X,Z)-e-d*d/(2*6.4e6),d)).max())
def seen(x,z,eye=(0.0,0.0,33.0),top=8.0):
    e=np.array([eye[0],eye[1]]); t=np.array([x,z]); L=np.hypot(*(t-e))
    u=np.linspace(0.06,0.985,400); X=e[0]+(x-e[0])*u; Z=e[1]+(z-e[1])*u
    y0=SEA+eye[2]; y1=H(x,z)+top
    line=y0+(y1-y0)*u
    return bool((line-H(X,Z)>0).all())
def row(n,x,z):
    s,a,r=flat(x,z); w=water(x,z)
    return "%-9s (%6d,%6d)  %5.1f km  h %6.1f  slope %4.1f to %3d  rough %4.1f  water %5d %-12s seen %-5s  N horizon %4.1f  E %4.1f W %4.1f"%(n,x,z,np.hypot(x,z)/1000,H(x,z)-SEA,s,a,r,w[0],w[1],seen(x,z),horizon(x,z,0),horizon(x,z,75),horizon(x,z,285))
if __name__=='__main__':
    c=json.loads(sys.argv[1]) if len(sys.argv)>1 else []
    for q in c: print(row(*q))
