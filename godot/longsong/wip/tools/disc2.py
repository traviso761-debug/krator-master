# the valley underfoot seen from above, before it is built: which stones, how the joints and lines read
import sys, json, math, numpy as np
sys.path.insert(0,'/tmp/claude-0/s/204396838936/scratchpad/work')
import vmap
from PIL import Image
S='/tmp/claude-0/s/204396838936/scratchpad/work/stones/'
W=1100; R=10.0
ids=['','jang','shingkha','serpo','shar','nub','lho','tsomo','nyima','dzoling','ngonpo','drokri','dongkar','ribo','chumig','darling']
at={'':(0,0),'jang':(-.2,-1.33),'shingkha':(.85,1.5),'serpo':(2.45,-1.85),'shar':(4.3,-.64),'nub':(-4.9,-1.0),'lho':(2.7,5.3),'tsomo':(-.56,-6.05),'nyima':(-2.6,6.08),'dzoling':(5.4,-4.3),'ngonpo':(-1.65,7.35),'drokri':(6.7,4.9),'dongkar':(-4.35,7.1),'ribo':(-8.928,.384),'chumig':(-6.3,6.44),'darling':(-6.6,-6.5)}
P=np.array([at[i] for i in ids])
sheet=np.asarray(Image.open(S+'valley_stones.jpg'),np.float32)/255.; sheet=sheet**2.2
g=np.linspace(-R*1.05,R*1.05,W); X,Z=np.meshgrid(g,g)
H=vmap.H(X*1000.,Z*1000.)
if H.max()>1500: H=H-2103.07
d=np.stack([(X-p[0])**2+(Z-p[1])**2 for p in P],0); o=np.argsort(d,0); own=o[0]
d1=np.take_along_axis(d,o[:1],0)[0]; d2=np.take_along_axis(d,o[1:2],0)[0]
sep=np.hypot(P[o[0],0]-P[o[1],0],P[o[0],1]-P[o[1],1]); edge=(d2-d1)/(2*sep)
T=1.45; u=((X/T)%1*512).astype(int)%512; v=((Z/T)%1*512).astype(int)%512
c=sheet[(own//4)*512+v,(own%4)*512+u]
gz,gx=np.gradient(H/1000.,g,g); n=np.stack([-gx,np.ones_like(gx),-gz],2); n/=np.linalg.norm(n,axis=2,keepdims=True)
sun=np.array([0.45,0.5,-0.74]); sun/=np.linalg.norm(sun); sh=np.clip((n@sun)/sun[1],0,2.2)
c=c*(0.25+0.75*sh)[...,None]
# lines cut into it, 25 m apart
L=H/25.; f=np.abs(L-np.round(L)); gr=np.hypot(*np.gradient(L)); line=np.clip(1.2-f/np.maximum(gr,1e-5),0,1)*np.clip(gr*30,0,1)
c*=1-0.45*line[...,None]
c=np.where((edge<0.011)[...,None],np.array([.55,.36,.12]),c)
gj=json.load(open('/home/user/krator-master/godot/data/oidong-valley/longsong/ground.json'))
im=np.where((np.hypot(X,Z)<R)[...,None],c,np.array([.20,.19,.17])*0.8)
im=np.clip(im,0,1)**(1/2.2)
from PIL import ImageDraw
I=Image.fromarray((im*255).astype(np.uint8)); D=ImageDraw.Draw(I)
px=lambda x,z:((x/(R*1.05)+1)*W/2,(z/(R*1.05)+1)*W/2)
for s in gj['streams_lines']:
    pts=[(p[0]/1000,p[1]/1000) for p in s['pts'] if math.hypot(p[0],p[1])<10000]
    if len(pts)>1: D.line([px(*p) for p in pts],fill=(40,62,66) if s['id']=='ov.river.r105' else (70,74,78),width=6 if s['id']=='ov.river.r105' else 1)
for i in ids[1:]:
    x,y=px(*at[i]); D.rectangle([x-6,y-6,x+6,y+6],fill=(235,225,205),outline=(30,20,10))
x,y=px(0,0); D.rectangle([x-7,y-4,x+7,y+4],fill=(255,255,250))
I.save('/tmp/claude-0/s/204396838936/scratchpad/work/disc2.png')
