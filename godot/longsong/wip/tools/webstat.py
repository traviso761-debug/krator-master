import json,collections,math,sys
d=json.load(open('/home/user/krator-master/godot/longsong/data/walk.json',encoding='utf-8'))
N=d['nodes'];E=d['edges'];R=d['rooms']
print('zones',d['zones'])
print('nodes',len(N),'edges',len(E),'rooms',len(R),'places',len(d['places']),'stores',len(d['stores']))
par=list(range(len(N)))
def up(i):
    while par[i]!=i:
        par[i]=par[par[i]];i=par[i]
    return i
for e in E:
    a,b=up(e[0]),up(e[1])
    if a!=b: par[max(a,b)]=min(a,b)
c=collections.Counter(up(i) for i in range(len(N)))
print('pieces',c.most_common(12))
rc=collections.Counter(R[n[4]] if n[4]>=0 else None for n in N)
print('outside any room',rc[None])
print(' '.join('%s:%d'%(k,v) for k,v in sorted(rc.items(),key=lambda t:str(t[0]))))
L=[math.dist(N[e[0]][:3],N[e[1]][:3]) for e in E]
L.sort()
print('edge m median',L[len(L)//2],'max',L[-1],'min',L[0])
print('ladders',[e for e in E if len(e)>2])
cl=collections.Counter(round(n[3]*2)/2 for n in N)
print('clearance',sorted(cl.items()))
