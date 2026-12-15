/* ================================================================= JIMJAM: Modular Houses — The Planner (JJPLAN, 88q)
   [G data]: plain records, no three.js and no DOM. Lays a JJMOD record (88p) out in its house frame (origin the lot's centre
   on the ground, +z the street) as records the drawer (88r) turns into the Vernacular's hollow bodies, doors and windows,
   and plain primitives for everything else:
     JJPLAN.plan(H) -> {bodies, doors, wins, prims, lot:{x0,x1,z0,z1}, tris}
       bodies  [{id, x, z, w, d, y (the plinth's top), h (every storey), t, hs}]: the walls, hollow round the record's rooms
       doors   [{body, face, x, y, z, ry, w, h, part, street}]: a door leaf each (the ground storey's are the record's planned
               doors; a chawl's upper doors open onto its galleries)
       wins    [{body, face, s, x, y, z, ry, w, h, cover}]: cover shutter | jali | gut | glass (no hole: the owner's rule)
       prims   [{k: box | cyl | dome | vault | hip | band | jali, m, x, y, z, w, h, d, ry, c}] (y the foot; a dome's w its
               diameter, h its rise; a vault's w its length along x before ry, h its rise, d its span; a band is a string
               course round a body, open at its doors (the drawer's vnBand))
   m is a material key the drawer binds: wall (the style's brick or plaster), trim, plinth, marble, clinker, plaster,
   terracotta, timber, dark, water, reed, brass, cloth, alabaster, mud, leaf. c a colour (the fired reading, the worn).
   A window is kept off every door on its face and storey, off a jharokha, and off a face where another body abuts. */
const JJPLAN=(function(){
 'use strict';
 const JM=typeof JJMOD!=='undefined'?JJMOD:require('./88p-jj-mod-record.js');
 const PI=Math.PI,r3=x=>Math.round(x*1000)/1000;
 const FACE={F:0,B:PI,E:PI/2,W:-PI/2};
 const FIRED_C={rust:'#9a3b2a',crown:'#c9a240',ash:'#3a3634',veil:'#e4e0d6'};
 const COVER={winShutter:'shutter',winJali:'jali',winGut:'gut',winPane:'glass'};
 const TRIS={box:12,cyl:64,dome:400,vault:64,hip:40,band:48,jali:120};
 function prim(k,m,x,y,z,w,h,d,ry,c){const p={k,m,x:r3(x),y:r3(y),z:r3(z),w:r3(w),h:r3(h),d:r3(d),ry:r3(ry||0)};if(c)p.c=c;return p;}
 const box=(m,x,y,z,w,h,d,ry,c)=>prim('box',m,x,y,z,w,h,d,ry,c);
 const cyl=(m,x,y,z,dia,h,c)=>prim('cyl',m,x,y,z,dia,h,dia,0,c);
 const dome=(m,x,y,z,dia,rise,c)=>prim('dome',m,x,y,z,dia,rise,dia,0,c);
 /* a point on a body's face: u along it (x for F/B, z for E/W), out the distance off the face */
 function onFace(b,face,u,out){out=out||0;
  if(face==='F')return[b.x+u,b.z+b.d/2+out];if(face==='B')return[b.x+u,b.z-b.d/2-out];
  if(face==='E')return[b.x+b.w/2+out,b.z+u];return[b.x-b.w/2-out,b.z+u];}
 const inside=(b,x,z,e)=>x>b.x-b.w/2-e&&x<b.x+b.w/2+e&&z>b.z-b.d/2-e&&z<b.z+b.d/2+e;
 /* the foot of storey s of a body */
 const storeyY=(b,s)=>b.y+b.hs.slice(0,s).reduce((a,h)=>a+h,0);
 const sumH=b=>b.hs.reduce((a,h)=>a+h,0);

 function plan(H){
  const F=H.frame,S=H.style,W=H.wealth,sl=H.slots,t=JM.T[W],fc=FIRED_C[S.fired]||FIRED_C.rust;
  const wearC=S.state==='worn'?'#8a7a6a':null;
  const bodies=[],doors=[],wins=[],prims=[];
  for(const fb of F.bodies)bodies.push({id:fb.id,x:fb.x,z:fb.z,w:fb.w,d:fb.d,y:fb.y,h:r3(sumH(fb)),t,hs:fb.hs.slice()});
  const others=b=>bodies.filter(o=>o!==b);
  /* ---- plinths: brick or stone, the rich's a stepped marble podium */
  for(const b of bodies){
   if(sl.plinth==='plinthMarble'){prims.push(box('marble',b.x,0,b.z,b.w+.9,b.y*.5,b.d+.9),box('marble',b.x,b.y*.5,b.z,b.w+.4,b.y*.5,b.d+.4));}
   else prims.push(box(sl.plinth==='plinthStone'?'plinth':'clinker',b.x,0,b.z,b.w+.3,b.y,b.d+.3));}
  /* ---- the doors: the record's, on the ground storey */
  const dh=JM.doorH(H);
  for(const fb of F.bodies){const b=bodies.find(q=>q.id===fb.id);
   fb.doors.forEach((d,i)=>{const [x,z]=JM.doorAt(fb,d),w=JM.doorW(H,fb,d);
    doors.push({body:b.id,face:d.face,x,y:b.y,z,ry:FACE[d.face],w,h:d.shop?Math.min(dh+.3,b.hs[0]-.5):dh,part:sl['door.'+b.id+'.'+i],street:d.face==='F'&&b.id!=='back',u:d.face==='F'||d.face==='B'?(d.x||0):(d.z||0),s:0});});}
  /* steps up the plinth before every door that is not into a court the plinth already reaches */
  for(const d of doors){const b=bodies.find(q=>q.id===d.body),n=Math.max(1,Math.round(b.y/.18)),run=.3;
   for(let i=0;i<n;i++){const [x,z]=onFace(b,d.face,d.u,(sl.plinth==='plinthMarble'?.45:.15)+run*(n-i)-run/2);
    prims.push(box(sl.plinth==='plinthMarble'?'marble':'clinker',x,0,z,d.face==='E'||d.face==='W'?run:d.w+.4,b.y*(i+1)/n,d.face==='E'||d.face==='W'?d.w+.4:run,0));}}
  /* ---- a chawl's galleries and outside stair; its upper doors onto the galleries */
  const m0=bodies[0];
  if(F.kind==='chawl'){const g=F.gallery,st=m0.hs.length,zf=m0.z+m0.d/2,x1=m0.x+m0.w/2+2.2;
   for(let s=1;s<st;s++){const y=storeyY(m0,s);
    prims.push(box('timber',(m0.x-m0.w/2+x1)/2,y-.2,zf+g/2,x1-(m0.x-m0.w/2),.2,g));   /* the deck, on to the stair's landing */
    prims.push(box('timber',(m0.x-m0.w/2+x1)/2,y+.95,zf+g-.05,x1-(m0.x-m0.w/2),.08,.08),box('timber',m0.x-m0.w/2+.04,y,zf+g/2,.08,1.0,g));   /* the rail and its end */
    for(let i=0;i<=F.bays;i++)prims.push(box('timber',m0.x-m0.w/2+i*F.bayW,y,zf+g-.05,.08,1.0,.08));
    const ux=m0.w/2-F.bayW/2;doors.push({body:m0.id,face:'F',x:r3(m0.x+ux),y,z:r3(zf),ry:0,w:.9,h:dh,part:sl['door.main.0'],street:false,u:ux,s});}
   for(let i=0;i<=F.bays;i++)prims.push(box('timber',m0.x-m0.w/2+i*F.bayW,0,zf+g-.08,.16,storeyY(m0,st-1),.16));   /* the posts down to the ground */
   /* the stair: a flight a storey, turning at each landing, beyond the east end */
   const sx=m0.x+m0.w/2+1.1,run=3.6;
   for(let s=0;s<st-1;s++){const y0=storeyY(m0,s)-(s?0:m0.y),y1=storeyY(m0,s+1),n=Math.max(8,Math.round((y1-y0)/.22)),fw=s%2===0;
    for(let i=0;i<n;i++){const f=(i+.5)/n,z=fw?zf+g-.3-f*(run-.6):zf+g-run+.3+f*(run-.6);prims.push(box('clinker',sx,y0,z,1.0,(y1-y0)*(i+1)/n,(run-.6)/n));}
    prims.push(box('timber',sx,y1-.2,fw?zf+g-run+.15:zf+g-.15,1.2,.2,.9));}}
  /* ---- a gallery house's balcony over its court */
  if(F.kind==='gallery'){const g=F.gallery,y=storeyY(m0,1),zf=m0.z+m0.d/2;
   prims.push(box('timber',m0.x,y-.2,zf+g/2,m0.w,.2,g),box('timber',m0.x,y+.95,zf+g-.05,m0.w,.08,.08));
   const n=Math.max(3,Math.round(m0.w/2.2));for(let i=0;i<=n;i++){const x=m0.x-m0.w/2+.1+i*(m0.w-.2)/n;prims.push(box('timber',x,0,zf+g-.08,.14,y+1.0,.14));}}
  /* ---- a shophouse's arcade: piers on the street, the first floor's balcony over them */
  if(F.kind==='shophouse'){const a=F.arcade,zf=m0.z+m0.d/2,y=storeyY(m0,1);
   for(let i=0;i<=F.bays;i++){const x=m0.x-m0.w/2+.2+i*(m0.w-.4)/F.bays;prims.push(box('wall',x,0,zf+a-.25,.4,y-.35,.4));}
   prims.push(box('trim',m0.x,y-.35,zf+a/2,m0.w,.35,a),box('wall',m0.x,y,zf+a-.1,m0.w,.9,.2));
   /* the counter in front of the shop's glass */
   prims.push(box('timber',m0.x-m0.w/4,m0.y,zf+.45,m0.w/3,.9,.6));}
  /* ---- the oriel: a jharokha on corbels at the front's first floor (middle of the main or front range) */
  let oriel=null;
  if(sl.oriel==='jharokha'){const b=bodies.find(q=>q.id==='front')||m0;
   if(b.hs.length>1){const u=(b.w>8?b.w/4:0),y=storeyY(b,1)+.5,[x,z]=onFace(b,'F',u,.35),ow=1.6;oriel={body:b.id,u,w:ow+1.0,s:1};
    prims.push(box('trim',x,y-.3,z,ow+.2,.3,.8),box('alabaster',x,y,z+.36,ow,1.5,.06),box('trim',x,y+1.5,z,ow+.3,.2,.9));
    for(const s of[-1,1])prims.push(box('trim',x+s*(ow/2+.05),y,z,.12,1.5,.7),box('trim',x+s*.5,y-.9,z-.1,.2,.6,.5));
    prims.push(dome(W==='rich'?'marble':'terracotta',x,y+1.7,z,ow*.8,.6));}}
  /* ---- the windows: per face and storey, kept off doors, the oriel and abutting bodies */
  const sill=W==='poor'?.95:1.0,wh=W==='rich'?1.5:W==='middle'?1.3:1.05,ww=W==='rich'?1.0:W==='middle'?.85:.7;
  for(const fb of F.bodies){const b=bodies.find(q=>q.id===fb.id);
   for(const face of JM.winFaces(F,fb))for(let s=0;s<fb.hs.length;s++){
    const part=sl['win.'+b.id+'.'+face+'.'+s];if(!part)continue;
    const shop=F.kind==='shophouse'&&face==='F'&&s===0;
    for(const u of JM.windowsOf(H,fb,face,s)){
     const w=shop?1.8:ww,h=shop?Math.min(2.0,fb.hs[0]-1.4):wh,y=storeyY(b,s)+(shop?.5:sill);
     if(doors.some(d=>d.body===b.id&&d.face===face&&d.s===s&&Math.abs(d.u-u)<d.w/2+w/2+.3))continue;
     if(oriel&&oriel.body===b.id&&face==='F'&&s===oriel.s&&Math.abs(oriel.u-u)<oriel.w/2+w/2)continue;
     const [px,pz]=onFace(b,face,u,.4);if(others(b).some(o=>inside(o,px,pz,.05)))continue;
     const [x,z]=onFace(b,face,u,0);
     wins.push({body:b.id,face,s,x:r3(x),y:r3(y),z:r3(z),ry:FACE[face],w,h,cover:COVER[part]||'shutter',part});}}}
  /* ---- string courses at each floor line, in the trim (the banded style's in the fired colour) */
  for(const b of bodies)for(let s=1;s<b.hs.length;s++)prims.push(prim('band',S.walls==='banded'?'trim':'trim',b.x,storeyY(b,s)-.12,b.z,b.w+.08,.24,b.d+.08,0,S.walls==='banded'?fc:null));
  /* ---- roofs: a slab, parapet and spouts on the flat; a dome on a drum over the domed body; a barrel vault on a yard cell */
  for(const b of bodies){const r=sl['roof.'+b.id],top=b.y+b.h,P=JM.PARTS[r]||{};
   if(r==='vaultBrick'){const rise=b.d*.32;prims.push(prim('vault','wall',b.x,top,b.z,b.w,rise,b.d,0));
    for(const s of[-1,1])prims.push(box('wall',b.x+s*(b.w/2-t/2),top,b.z,t,rise+.2,b.d));   /* the end walls closing the vault */
    continue;}
   prims.push(box('plaster',b.x,top,b.z,b.w,.25,b.d));
   const ph=r==='flatCrenel'?.8:1.0,y=top+.25;
   prims.push(box('wall',b.x,y,b.z+b.d/2-.13,b.w,ph,.26),box('wall',b.x,y,b.z-b.d/2+.13,b.w,ph,.26),
    box('wall',b.x+b.w/2-.13,y,b.z,.26,ph,b.d-.52),box('wall',b.x-b.w/2+.13,y,b.z,.26,ph,b.d-.52));
   prims.push(box('trim',b.x,y+ph,b.z+b.d/2-.13,b.w+.1,.1,.34),box('trim',b.x,y+ph,b.z-b.d/2+.13,b.w+.1,.1,.34));
   if(r==='flatCrenel'){const n=Math.max(3,Math.round(b.w/.9));for(let i=0;i<n;i++){const x=b.x-b.w/2+(i+.5)*b.w/n;
     for(const s of[-1,1])prims.push(box('wall',x,y+ph+.1,b.z+s*(b.d/2-.13),.4,.45,.26));}}
   if(P.dome){const dia=Math.min(b.w,b.d)*.55,dx=b.x,dz=b.z;
    prims.push(cyl('wall',dx,y,dz,dia,.7),box('trim',dx,y+.7,dz,dia*.75,.12,dia*.75));
    if(r==='domeOnion'){prims.push(dome('marble',dx,y+.82,dz,dia*1.08,dia*.75),cyl('marble',dx,y+.82+dia*.72,dz,dia*.3,dia*.25),cyl('brass',dx,y+.82+dia*.95,dz,.1,.8));}
    else prims.push(dome('terracotta',dx,y+.82,dz,dia,dia*.5),cyl('brass',dx,y+.82+dia*.48,dz,.08,.5));}
   if(sl.gutter==='spouts')for(const s of[-1,1])for(const f of[-.3,.3])prims.push(box('terracotta',b.x+f*b.w,top+.05,b.z+s*(b.d/2+.25),.16,.14,.5));}
  /* ---- roof life, on the main body's terrace, clear of a dome */
  const flatTop=b=>{const r=sl['roof.'+b.id];return r==='flatParapet'||r==='flatCrenel'||(JM.PARTS[r]||{}).dome;};
  const tb=bodies.find(b=>flatTop(b)),tY=tb?tb.y+tb.h+.25:0,cnr=(b,sx,sz,e)=>[b.x+sx*(b.w/2-e),b.z+sz*(b.d/2-e)];
  if(tb){
   if(sl.life==='lifeCharpoy'){const [x,z]=cnr(tb,-1,1,1.4);prims.push(box('timber',x,tY+.3,z,1.0,.1,1.9),box('cloth',x,tY+.4,z,.9,.06,1.8));
    for(const a of[-1,1])for(const c of[-1,1])prims.push(box('timber',x+a*.45,tY,z+c*.9,.06,.32,.06));
    const [x2,z2]=cnr(tb,1,-1,.6);prims.push(box('timber',x2,tY,z2,.06,1.8,.06),box('timber',x2-2.2,tY,z2,.06,1.8,.06),box('cloth',x2-1.1,tY+1.1,z2,1.6,.6,.02,0,fc));}
   else if(sl.life==='lifePots'){for(let i=0;i<3;i++){const [x,z]=cnr(tb,-1,1,.6);prims.push(cyl('terracotta',x+i*.6,tY,z,.4,.45));}
    const [x,z]=cnr(tb,1,1,1.4);prims.push(box('cloth',x,tY+2.0,z,2.0,.05,1.6,0,fc));for(const a of[-1,1])prims.push(box('timber',x+a*.95,tY,z+.75,.06,2.0,.06));}
   else if(sl.life==='lifePavilion'){const [x,z]=cnr(tb,-1,-1,1.8);for(const a of[-1,1])for(const c of[-1,1])prims.push(box('timber',x+a*1.1,tY,z+c*1.1,.1,2.2,.1));
    for(let i=0;i<5;i++)prims.push(box('cloth',x-1.2+i*.48+.24,tY+2.2,z,.48,.06,2.4,0,i%2?fc:'#efe6d2'));}}
  /* ---- the stacks, at the back corner of the main body's roof */
  if(tb&&sl.chimney!=='stackNone'){const [x,z]=cnr(tb,1,-1,.7),n=sl.chimney==='stackCluster'?4:sl.chimney==='stackPair'?2:1;
   if(n===4)prims.push(box('wall',x-.3,tY,z+.3,1.3,.5,1.3));
   for(let i=0;i<n;i++){const ox=n===1?0:(i%2?.3:-.3)-.3,oz=n===4?(i<2?.0:.6):0;prims.push(box('wall',x+ox,tY+(n===4?.5:0),z+oz,.45,1.8,.45),box('trim',x+ox,tY+(n===4?2.3:1.8),z+oz,.6,.12,.6));}}
  /* ---- the shrine niche beside the first street door: a frame and the count-wheel in the household's colour */
  const sd=doors.find(d=>d.street)||doors[0];
  if(sd){const b=bodies.find(q=>q.id===sd.body),[x,z]=onFace(b,sd.face,sd.u+sd.w/2+.55,.06);
   prims.push(box('trim',x,b.y+1.1,z,.5,.6,.12,sd.ry));if(sl.shrine==='shrineWheel')prims.push(prim('cyl','brass',x,b.y+1.25,z,.3,.04,.3,sd.ry,fc));
   else prims.push(box('cloth',x,b.y+1.2,z+.04,.3,.4,.04,sd.ry,fc));}
  /* ---- the court */
  if(F.court){const c=F.court;
   prims.push(box('clinker',c.x,0,c.z,c.w-.2,.04,c.d-.2));
   if(c.walled){const wh=W==='poor'?2.0:2.6,zf=c.z+c.d/2,gate=1.6;
    for(const s of[-1,1]){const sx=c.x+s*(c.w/2-.15);
     /* the sides, but not where a body stands along it (the gallery's wing is that side of its court) */
     if(!bodies.some(b=>Math.abs(b.x-s*b.w/2-(c.x+s*c.w/2))<.6&&b.z+b.d/2>c.z-c.d/2+.5&&b.z-b.d/2<c.z+c.d/2-.5))prims.push(box('wall',sx,0,c.z,.3,wh,c.d));
     const seg=(c.w-gate)/2;prims.push(box('wall',c.x+s*(gate/2+seg/2),0,zf-.15,seg,wh,.3));}   /* the front, less the gate */
    prims.push(box('trim',c.x,wh,zf-.15,gate+.6,.3,.4));
    for(const s of[-1,1])prims.push(box('timber',c.x+s*(gate/2+.02),0,zf-.15-.45,.06,wh-.2,.8,0,fc));}   /* the gate's leaves, swung in */
   if(sl.court==='courtWell'){prims.push(cyl('wall',c.x,0,c.z,1.3,.8),cyl('dark',c.x,.78,c.z,1.0,.04));
    for(const s of[-1,1])prims.push(box('timber',c.x+s*.65,0,c.z,.1,1.9,.1));prims.push(box('timber',c.x,1.85,c.z,1.5,.1,.1));}
   if(sl.court==='courtTank'){prims.push(box('marble',c.x,0,c.z,c.w*.5,.35,c.d*.5),box('water',c.x,.3,c.z,c.w*.5-.4,.04,c.d*.5-.4));
    for(let i=0;i<4;i++)prims.push(cyl('leaf',c.x-c.w*.12+i*c.w*.08,.34,c.z+(i%2?.4:-.3),.5,.02));}}
  /* ---- the frame's own work */
  const feats=Object.keys(sl).filter(k=>k.indexOf('feat.')===0).map(k=>sl[k]);
  for(const f of feats){
   if(f==='kilnClamp'){const x=F.kilnX;prims.push(cyl('clinker',x,0,0,3.4,1.2),dome('clinker',x,1.2,0,3.4,1.6),cyl('wall',x+1.2,0,-1.2,.6,3.6),box('dark',x,0,1.72,.8,.9,.05));}
   else if(f==='dryingHack'){const x=F.kilnX;for(let r=0;r<3;r++){const z=2.2+r*.7;prims.push(box('timber',x,0,z,3.0,.08,.4));
     for(let i=0;i<8;i++)prims.push(box(F.trade==='mason'?'clinker':'terracotta',x-1.3+i*.37,.08,z,.25,.3,.3));}
    prims.push(prim('hip','reed',x,1.6,2.9,3.6,.6,2.6,0));for(const a of[-1,1])for(const c of[-1,1])prims.push(box('timber',x+a*1.6,0,2.9+c*1.1,.1,1.6,.1));}
   else if(f==='boatShed'){const x=F.shedX,d=m0.d+.6;for(const a of[-1,1])for(const c of[-1,1])prims.push(box('timber',x+a*1.8,0,c*d/2,.14,2.6,.14));
    prims.push(prim('hip','reed',x,2.6,0,4.0,1.2,d+.4,0),box('timber',x,.3,0,1.2,.5,d-1.2),box('timber',x,.8,0,1.4,.06,d-1.0));}
   else if(f==='netLoft'&&tb){const [x,z]=cnr(tb,1,1,1.3);for(const a of[-1,1])for(const c of[-1,1])prims.push(box('timber',x+a*.9,tY,z+c*.9,.08,1.8,.08));
    prims.push(prim('hip','reed',x,tY+1.8,z,2.2,.7,2.2,0),box('cloth',x,tY+.5,z+.9,1.6,1.1,.02,0,'#7a8a6a'));}
   else if(f==='ghatSteps'){const z0=m0.z+m0.d/2+.9;for(let i=0;i<4;i++)prims.push(box('clinker',0,-.2*i-.2,z0+i*.5+.25,m0.w,.2,.5));
    prims.push(box('water',0,-.85,z0+2.4,m0.w+2,.04,1.6));}
   else if(f==='yardWall'){/* drawn with the court */}
   else if(f==='byre'){const B=F.byre;prims.push(box('mud',B.x,0,B.z,B.w,2.4,B.d),prim('hip','reed',B.x,2.4,B.z,B.w+.6,1.4,B.d+.6,0));
    doors.push({body:null,face:'F',x:B.x,y:0,z:r3(B.z+B.d/2),ry:0,w:1.6,h:2.0,part:'doorPlank',street:false,u:0,s:0,solid:true});}
   else if(f==='threshFloor'){prims.push(cyl('mud',0,0,m0.z+m0.d/2+3.4,4.8,.08),box('timber',0,.08,m0.z+m0.d/2+3.4,.2,.2,2.4,.6));}
   else if(f==='granary'){const x=-(m0.w/2+2.2),z=-m0.d/2+1.2;prims.push(cyl('mud',x,0,z,2.2,2.0),dome('mud',x,2.0,z,2.2,1.0),box('timber',x,1.2,z+1.08,.5,.6,.06));}
   else if(f==='chhatri'){const b=bodies.find(q=>q.id==='back')||tb||m0,top=b.y+b.h+.25,[x,z]=cnr(b,-1,-1,1.3);
    for(const a of[-1,1])for(const c of[-1,1])prims.push(box('trim',x+a*.7,top,z+c*.7,.16,1.9,.16));
    prims.push(box('trim',x,top+1.9,z,1.8,.2,1.8),dome(W==='rich'?'marble':'terracotta',x,top+2.1,z,1.5,.8),cyl('brass',x,top+2.85,z,.08,.5));}
   else if(f==='lotusTank'){const T=F.tank;prims.push(box('marble',T.x,0,T.z,T.w,.4,T.d),box('water',T.x,.36,T.z,T.w-.6,.04,T.d-.6));
    for(let i=0;i<6;i++)prims.push(cyl('leaf',T.x-T.w*.3+i*T.w*.12,.4,T.z+((i*7)%3-1)*T.d*.2,.6,.02));}
   else if(f==='gateway'){const b=bodies.find(q=>q.id==='front'),d=doors.find(q=>q.body==='front'&&q.face==='F');
    if(b&&d){const [x,z]=onFace(b,'F',d.u,.2);for(const s of[-1,1])prims.push(box('marble',x+s*(d.w/2+.45),b.y,z,.5,d.h+1.0,.4));prims.push(box('marble',x,b.y+d.h+1.0,z,d.w+1.6,.5,.5));}}}
  /* ---- the worn: spalled render and a fallen coping stone or two (never a ruin: the owner's default) */
  if(S.state==='worn')for(const b of bodies){const n=2+Math.round(JM.u(H.seed,'spall.'+b.id,1)*3);
   for(let i=0;i<n;i++){const u=(JM.u(H.seed,'sp.'+b.id+i,2)-.5)*(b.w-1.2),y=b.y+.4+JM.u(H.seed,'sy.'+b.id+i,3)*(b.h-1.2);
    const [x,z]=onFace(b,'F',u,.02);if(!wins.some(w=>w.body===b.id&&w.face==='F'&&Math.abs(w.x-x)<w.w/2+.5&&y>w.y-.6&&y<w.y+w.h+.2)&&!doors.some(d=>d.body===b.id&&Math.abs(d.x-x)<d.w/2+.6&&y<d.y+d.h+.4))
     prims.push(box('clinker',x,y,z,.5+.4*JM.u(H.seed,'sw'+i,4),.4,.03,0,wearC));}}
  /* ---- the lot, centred on the origin (the record's frame already is) */
  const L={x0:-H.lot.w/2,x1:H.lot.w/2,z0:-H.lot.d/2,z1:H.lot.d/2};
  const tris=prims.reduce((a,p)=>a+(TRIS[p.k]||0),0)+bodies.reduce((a,b)=>a+60,0)+doors.length*40+wins.length*40;
  return{bodies,doors,wins,prims,lot:L,tris,fired:fc,worn:S.state==='worn'};
 }
 return{plan,onFace,storeyY,FIRED_C,COVER,TRIS};
})();
if(typeof module!=='undefined'&&module.exports)module.exports=JJPLAN;
