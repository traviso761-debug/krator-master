# python trybelt.py <robe|tunic> <m|f> movement@share ...
import sys, env, moves, numpy as np, look
from drape import *
from record import dressed
import bake2 as bake
cut,sex=sys.argv[1:3]; c=bake.Cloth(cut,sex); g,t=c.g,c.t; ims=[]
COL=dict(robe=(.80,.47,.13),band=(.45,.08,.12),girdle=(.40,.07,.10),ends0=(.40,.07,.10),ends1=(.40,.07,.10),sash=(.85,.55,.2),apron=(.4,.4,.42),cape=(.35,.2,.15),plates=(.25,.22,.2),flaps=(.25,.22,.2),mirror=(.7,.55,.25))
show=[q for q in ('band','girdle','ends0','ends1','plates','flaps','mirror') if q in t.names]
for q in sys.argv[3:]:
    nm,f=q.split('@'); X=np.load(bake.REC%(cut,sex,nm))['X'].astype('f8')/1e4; A,T,*_=c.m.rows(nm); i=min(len(X)-1,int(float(f)*len(X))); Y=c.all(X[i],(A[i],T[i]))[0]
    for yaw in (0,60):
        ims.append(look.view([(Y[:g.n],g.T,COL['robe'])]+[(Y[g.n+t.from_[k][0]:g.n+t.from_[k][1]],t.T[k]-t.from_[k][0],COL[k]) for k in show],yaw,size=(420,700)))
print(look.sheet(ims,env.S+'/tailor/out/beltw_%s_%s.jpg'%(cut,sex)))
