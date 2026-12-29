import json, math, sys
sys.path.insert(0,'work')
import vmap, plain
g=json.load(open('/home/user/krator-master/godot/data/oidong-valley/longsong/ground.json')) if True else None
import os
for s in g['streams_lines']:
    if s['id']=='ov.river.r105':
        P=[(p[0]/1000,p[1]/1000,p[2]) for p in s['pts']]
        r=[math.hypot(p[0],p[1]) for p in P]
        for i in range(len(P)-1):
            if (r[i]-10)*(r[i+1]-10)<0:
                t=(10-r[i])/(r[i+1]-r[i]); x=P[i][0]+(P[i+1][0]-P[i][0])*t; z=P[i][1]+(P[i+1][1]-P[i][1])*t; l=P[i][2]+(P[i+1][2]-P[i][2])*t
                print('crosses the rim at',round(x,3),round(z,3),'az',round(math.degrees(math.atan2(x,-z))%360,2),'level',round(l,1),'going','in' if r[i]>10 else 'out')
        print(len(P),'points')
az=math.radians(117.0)
for A in (124.8,):
    a=math.radians(A); d=(math.sin(a),-math.cos(a))
    for H in ((-8.6,-266.4),(-9.2,-267.0)):
        for run in (12.9,13.4):
            C=(H[0]-d[0]*(13.2+run),H[1]-d[1]*(13.2+run)); print('head',H,'run',run,'centre',[round(c,2) for c in C],'meadow',round(plain.plain(*C),2))
