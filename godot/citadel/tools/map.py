"""A ROOM FROM ABOVE, to place people in: python3 map.py <out.png> <zone> [x0 z0 x1 z1] [y0=0] [px a metre] [x: no names]. Whatever is drawn below 1.35 m over the floor y0, in the
zone's own axes, coloured by its height (grey the floor, green a bench, blue a table, orange over one's head); white dots the cells one can stand on, red the things, yellow the seats,
pink the beds with a dot at the head; and, if data/walk.json is there and WAYS=1, the residents' ways and where they stand. Reads CITADEL_RAW (tools/walk_raw.gd, drawn.gd, dump_plan.gd)."""
import json, os, sys
import numpy as np
import tops
from PIL import Image, ImageDraw, ImageFont
S = os.environ.get('CITADEL_RAW', '.') + '/'
P = json.load(open(S + 'plan.json'))
R = json.load(open(S + 'walk.json'))
cells = np.frombuffer(open(S + 'cells.bin', 'rb').read(), np.float32).reshape(-1, 3).astype(float)


def frame(zone):
    J=json.load(open(tops.D+zone+'.json')); M=np.array(J['xf']).reshape(3,4); return M


def draw(out, zone, box=None, y0=0.0, px=24, up=1.35, small=False):
    M=frame(zone); inv=np.linalg.inv(np.vstack([M,[0,0,0,1]]))
    loc=lambda p: (np.asarray(p,float)@inv[:3,:3].T+inv[:3,3])
    if box is None:
        rs=[r for r in P['rooms'] if r['id'].split('.')[0]==zone]
        q=np.concatenate([loc([[v[0],r['y'],v[1]] for v in r['poly']]) for r in rs]); box=(q[:,0].min()-1,q[:,2].min()-1,q[:,0].max()+1,q[:,2].max()+1)
    T=tops.tris(zone,y0-.4,y0+up,box)
    H=tops.raster(T,box)-y0
    k=px*tops.RES
    # colours by height
    h=np.nan_to_num(H,nan=-9)
    stops=[(-9,(20,20,24)),(-.4,(60,50,48)),(-.1,(86,82,78)),(0,(120,116,110)),(.05,(140,136,128)),(.12,(150,150,120)),(.25,(120,160,120)),(.40,(90,170,120)),(.50,(70,180,160)),(.62,(70,150,200)),(.80,(110,110,220)),(.95,(170,100,210)),(1.1,(220,100,150)),(1.35,(250,150,90))]
    xs=[s[0] for s in stops]; im=np.stack([np.interp(h,xs,[s[1][c] for s in stops]) for c in range(3)],-1)
    gx=np.abs(np.diff(h,axis=0,prepend=h[:1]))>.06; gz=np.abs(np.diff(h,axis=1,prepend=h[:,:1]))>.06
    im[gx|gz]*=.55
    I=Image.fromarray(im.astype(np.uint8).transpose(1,0,2)).resize((int(H.shape[0]*k),int(H.shape[1]*k)),Image.NEAREST if k>=1 else Image.BILINEAR)
    d=ImageDraw.Draw(I); f=ImageFont.load_default(11); g=ImageFont.load_default(10)
    X=lambda x:(x-box[0])*px; Z=lambda z:(z-box[1])*px
    st=2 if px>=14 else 5
    for x in range(int(np.ceil(box[0]/st))*st,int(box[2])+1,st):
        d.line([(X(x),0),(X(x),I.size[1])],fill=(255,255,255) if x%10==0 else (95,95,105),width=1); d.text((X(x)+2,1),str(x),fill=(255,255,120),font=f)
    for z in range(int(np.ceil(box[1]/st))*st,int(box[3])+1,st):
        d.line([(0,Z(z)),(I.size[0],Z(z))],fill=(255,255,255) if z%10==0 else (95,95,105),width=1); d.text((1,Z(z)+1),str(z),fill=(255,255,120),font=f)
    c=loc(cells); m=(c[:,0]>box[0])&(c[:,0]<box[2])&(c[:,2]>box[1])&(c[:,2]<box[3])&(c[:,1]>y0-.6)&(c[:,1]<y0+up)
    for q in c[m]: d.ellipse([X(q[0])-1,Z(q[2])-1,X(q[0])+1,Z(q[2])+1],fill=(255,255,255))
    for t in R['things']:
        q=loc(t['p'])
        if box[0]<q[0]<box[2] and box[1]<q[2]<box[3] and y0-.4<q[1]<y0+3.4 and (t['zone']==zone):
            d.ellipse([X(q[0])-3,Z(q[2])-3,X(q[0])+3,Z(q[2])+3],fill=(255,60,40) if t['kind']!='sit' else (255,230,60))
            if not small: d.text((X(q[0])+4,Z(q[2])-6),t['id'].replace(zone+'.','').replace('viz.',''),fill=(255,235,225),font=g,stroke_width=1,stroke_fill=(0,0,0))
    for b in R['beds']:
        if b['zone']!=zone: continue
        q=loc(b['p']); fe=np.array(b['feet'])@M[:,:3]
        if abs(q[1]-y0)<1.6: d.line([(X(q[0]-fe[0]*.85),Z(q[2]-fe[2]*.85)),(X(q[0]+fe[0]*.85),Z(q[2]+fe[2]*.85))],fill=(255,90,220),width=3); d.ellipse([X(q[0]-fe[0]*.85)-4,Z(q[2]-fe[2]*.85)-4,X(q[0]-fe[0]*.85)+4,Z(q[2]-fe[2]*.85)+4],fill=(255,90,220))
    if os.environ.get('WAYS'):
        W=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','data','walk.json')))
        n=loc(np.array([q[:3] for q in W['node']]))
        near=lambda q: box[0]<q[0]<box[2] and box[1]<q[2]<box[3] and y0-1.4<q[1]<y0+2.6
        for e in W['edge']:
            p,q=n[e[0]],n[e[1]]
            if near(p) or near(q): d.line([(X(p[0]),Z(p[2])),(X(q[0]),Z(q[2]))],fill=(255,120,255) if e[4]&1 else (255,230,90),width=1)
        for q in n:
            if near(q): d.rectangle([X(q[0])-1.5,Z(q[2])-1.5,X(q[0])+1.5,Z(q[2])+1.5],fill=(255,240,120))
        for nm,l in W['spots'].items():
            for s in l:
                q=loc(s[:3])
                if not near(q): continue
                a=s[3]; f_=np.array([np.sin(a),0,np.cos(a)])@M[:,:3]
                k=n[s[4]]
                d.line([(X(k[0]),Z(k[2])),(X(q[0]),Z(q[2]))],fill=(120,220,255),width=1)
                col=(80,255,120) if s[7]=='at' else (255,140,60)
                d.ellipse([X(q[0])-4,Z(q[2])-4,X(q[0])+4,Z(q[2])+4],fill=col); d.line([(X(q[0]),Z(q[2])),(X(q[0]+f_[0]*.5),Z(q[2]+f_[2]*.5))],fill=col,width=2)
    I.save(out)
    print(out, I.size)


if __name__ == '__main__':
    a=sys.argv[1:]; box=tuple(float(q) for q in a[2:6]) if len(a)>=6 else None
    draw(a[0],a[1],box,float(a[6]) if len(a)>6 else 0.0,float(a[7]) if len(a)>7 else 24,small=len(a)>8)
