# ls_land.gd's `plain` (the meadow without its low swells of 0.8 m), for trying things without the engine
import sys, math, numpy as np
sys.path.insert(0,'/tmp/claude-0/s/204396838936/scratchpad/work')
import vmap
SEA=2103.07; RY=-0.49964413; PAD=[-356.0,-292.0,336.0,264.0]; APRON=260.0
def near(x,z): return float(vmap.samp(vmap.near,4.0,2400.0,x,z))
def off_pad(x,z):
    c,s=math.cos(RY),math.sin(RY); px=x*c-z*s; pz=x*s+z*c
    return math.hypot(max(PAD[0]-px,px-PAD[2],0),max(PAD[1]-pz,pz-PAD[3],0))
c,s=math.cos(RY),math.sin(RY); out=APRON+22; ring=[]
for q in [(PAD[0],PAD[1],math.pi,1.5*math.pi),(PAD[2],PAD[1],1.5*math.pi,2*math.pi),(PAD[2],PAD[3],0,.5*math.pi),(PAD[0],PAD[3],.5*math.pi,math.pi)]:
    for j in range(9):
        a=q[2]+(q[3]-q[2])*j/8; ring.append((q[0]+math.cos(a)*out,q[1]+math.sin(a)*out))
for j in range(1,18):
    t=j/18
    for e in (PAD[1]-out,PAD[3]+out): ring.append((PAD[0]+(PAD[2]-PAD[0])*t,e))
    for e in (PAD[0]-out,PAD[2]+out): ring.append((e,PAD[1]+(PAD[3]-PAD[1])*t))
R=[]
for (px,pz) in ring:
    x=px*c+pz*s; z=-px*s+pz*c; R.append((x,near(x,z)-SEA,z))
R=np.array(R)
def plain(x,z):
    o=off_pad(x,z)
    if o>300: return near(x,z)-SEA
    if o>out: y=near(x,z)-SEA
    else:
        w=1/((R[:,0]-x)**2+(R[:,2]-z)**2+400.0)**1.35; y=float((R[:,1]*w).sum()/w.sum())
    if o<262: return y
    t=min(1,max(0,(o-262)/38)); t=t*t*(3-2*t); return y+(near(x,z)-SEA-y)*t
if __name__=='__main__':
    xs=range(-60,33,8)
    print('z\\x ',' '.join('%6d'%x for x in xs))
    for z in range(-360,-239,8): print('%4d'%z,' '.join('%6.1f'%plain(x,z) for x in xs))
