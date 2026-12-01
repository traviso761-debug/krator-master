// ================================================================= THE LOOM-CHASMS — the builders: cables, epiphytes and guild records drawn
// A builder draws a record; it does not decide where (the working rules). The host and LOOM_DATA (49-biome-loom-data.js) find the anchors, wall hits
// and ground seats, register volumes in core/tags, and pass plain records here. Every draw comes from a stream seeded by the record's own seed.
(function(){const {TAU,clamp,lerp,mix,smooth,reseed,rng,rr,ri,pick,qEuler,qUp}=BIO.fn;
const T3=BIO.host.THREE,PAL=LOOM.PAL,SP=LOOM.SPAN,{bright,vary}=BIO.col;
const tone=(set,k)=>bright(vary(pick(set),.02,.06,.06),k==null?1:k);
const UP=new T3.Vector3(0,1,0),_v=new T3.Vector3(),_q=new T3.Quaternion();

function seg(item,p,q,r,col){_v.set(q[0]-p[0],q[1]-p[1],q[2]-p[2]);const L=_v.length();if(!(L>1e-4))return;_v.multiplyScalar(1/L);
 _q.setFromUnitVectors(UP,_v);BIO.put(item,[p[0],p[1],p[2]],_q.clone(),[r*2,L+r*.6,r*2],col);}
function tuber(p,n,R,col){const q=new T3.Quaternion().setFromUnitVectors(UP,new T3.Vector3(n[0],n[1],n[2]).normalize());
 BIO.put('tuber',[p[0]-n[0]*R*.35,p[1]-n[1]*R*.35,p[2]-n[2]*R*.35],q,[R*1.3,R*.9,R*1.1],col);}

/* THE CABLE: its KSPAN catenary or pioneer arch, its anchor tubers, beard strands, bladders, and cable-tier epiphytes (gallbulb, dewcomb, winchknot) */
LOOM.drawCable=function(rec){
 const own0=BIO.owner;BIO.owner=[(rec.a[0]+rec.b[0])*.5,(rec.a[2]+rec.b[2])*.5];
 try{
  reseed(rec.seed>>>0);const grown=rec.stage!=='shoot',r=rec.r==null?(grown?rr(SP.grownR[0],SP.grownR[1]):rr(SP.shootR[0],SP.shootR[1])):rec.r;
  const sl=rec.slack==null?(grown?rr(SP.grownSlack[0],SP.grownSlack[1]):rr(SP.shootSlack[0],SP.shootSlack[1])):rec.slack;
  const S=KSPAN.solve(rec.a,rec.b,{slack:sl,up:!grown}),n=Math.max(8,Math.ceil(S.length/9)),P=KSPAN.points(S,n),col=tone(grown?PAL.cable:PAL.shoot);
  for(let i=0;i<n;i++)seg(grown?'cable':'shoot',P[i],P[i+1],r,col);
  const tc=tone(PAL.tuber),R=grown?mix(1.1,2.4,(r-SP.grownR[0])/(SP.grownR[1]-SP.grownR[0])):.6;
  if(rec.na)tuber(rec.a,rec.na,R,tc);if(rec.nb)tuber(rec.b,rec.nb,R,tc);
  let beards=0,bladders=0,gallbulbs=0,dewcombs=0,winchknots=0;
  if(grown){
   let t=rr(.04,.1);while(t<.96){const p=KSPAN.at(S,t),h=rr(1.2,4.5);BIO.put('beard',[p[0],p[1]-r*.6,p[2]],qEuler(0,rr(0,TAU),0),[h*rr(.35,.6),h,1],tone(PAL.beard));beards++;
    t+=rr(SP.beardEvery[0],SP.beardEvery[1])/S.length;}
   if(LOOM.DATA&&!rec.noEpiphytes){
    const ep=LOOM.DATA.cableEpiphytes(rec,S,r);
    for(const k of ep.winchknots){reseed(k.seed>>>0);_v.set(k.dir[0],k.dir[1],k.dir[2]);const L=_v.length();if(L>1e-5){_v.multiplyScalar(1/L);_q.setFromUnitVectors(UP,_v);
     BIO.put('winchknot',[k.p[0]-_v.x*k.len*.5,k.p[1]-_v.y*k.len*.5,k.p[2]-_v.z*k.len*.5],_q.clone(),[k.r*2.2,k.len,k.r*2.2],tone(PAL.winchknot));winchknots++;}}
    for(const g of ep.gallbulbs){reseed(g.seed>>>0);
     BIO.put('gallbulb',[g.p[0],g.p[1]-g.sz*.6,g.p[2]],qEuler(g.tilt,g.yaw,rr(-.2,.2)),[g.sz,g.sz*rr(.9,1.25),g.sz],tone(PAL.gallbulb));gallbulbs++;}
    for(const d of ep.dewcombs){reseed(d.seed>>>0);
     BIO.put('dewcomb',d.p,qEuler(rr(-.08,.08),d.yaw,rr(-.08,.08)),[d.sz,d.sz*rr(.85,1.2),d.sz],tone(PAL.dewcomb));dewcombs++;}
   }
  }else{
   let t=rr(.08,.2);while(t<.92){const p=KSPAN.at(S,t),b=rr(.35,.8);BIO.put('bladder',[p[0],p[1]+b*.85,p[2]],null,[b,b*1.15,b],tone(PAL.bladder));bladders++;
    t+=rr(SP.bladderEvery[0],SP.bladderEvery[1])/S.length;}
  }
  const w=Math.PI*r*r*SP.density*7.4;
  return{S,n,beards,bladders,gallbulbs,dewcombs,winchknots,r,tension:grown?KSPAN.tension(S,w):null};
 }finally{BIO.owner=own0;}
};

/* Wall shade-lovers: curtain, basalt shade-shelf, fracture seep-ribbon, weeping mineral curtain */
LOOM.drawCurtain=function(rec){reseed(rec.seed>>>0);const n=rec.n,yaw=Math.atan2(n[0],n[2]),k=ri(1,3);
 for(let i=0;i<k;i++){const off=(i-(k-1)/2)*rec.w*.7,tx=Math.cos(yaw),tz=-Math.sin(yaw),h=rec.h*rr(.7,1.2);
  BIO.put('curtain',[rec.p[0]+tx*off+n[0]*.12,rec.p[1]-rr(0,.4),rec.p[2]+tz*off+n[2]*.12],qEuler(rr(-.05,.05),yaw,rr(-.04,.04)),[rec.w*rr(.8,1.2),h,1],0xffffff);}
 return k;};

LOOM.drawWallShelf=function(rec){reseed(rec.seed>>>0);const n=rec.n,yaw=Math.atan2(n[0],n[2]),tx=Math.cos(yaw),tz=-Math.sin(yaw),rows=rec.rows==null?1:rec.rows;
 let k=0;for(let r=0;r<rows;r++){const per=ri(1,3);for(let i=0;i<per;i++){const sz=rec.sz*rr(.7,1.15),off=(i-(per-1)*.5)*sz*.85,dy=-r*sz*.48;
  BIO.put('slotshelf',[rec.p[0]+tx*off+n[0]*.02,rec.p[1]+dy,rec.p[2]+tz*off+n[2]*.02],qEuler(rr(-.08,.08),yaw+rr(-.22,.22),rr(-.06,.06)),[sz,sz*.65,sz],tone(PAL.slotshelf));k++;}}
 return k;};

LOOM.drawSeepRibbon=function(rec){reseed(rec.seed>>>0);const n=rec.n,yaw=Math.atan2(n[0],n[2]),tx=Math.cos(yaw),tz=-Math.sin(yaw),k=ri(1,2);
 for(let i=0;i<k;i++){const off=(i-(k-1)*.5)*rec.w*.55;
  BIO.put('seepribbon',[rec.p[0]+tx*off+n[0]*.06,rec.p[1]-rr(0,.18),rec.p[2]+tz*off+n[2]*.06],qEuler(rr(-.04,.04),yaw,rr(-.04,.04)),[rec.w*rr(.8,1.15),rec.h*rr(.8,1.15),1],0xffffff);}
 return k;};

LOOM.drawWeepCurtain=function(rec){reseed(rec.seed>>>0);const n=rec.n,yaw=Math.atan2(n[0],n[2]),tx=Math.cos(yaw),tz=-Math.sin(yaw),k=ri(1,2);
 for(let i=0;i<k;i++){const off=(i-(k-1)*.5)*rec.w*.6;
  BIO.put('weepcurtain',[rec.p[0]+tx*off+n[0]*.03,rec.p[1]-rr(0,.15),rec.p[2]+tz*off+n[2]*.03],qEuler(rr(-.04,.04),yaw,rr(-.03,.03)),[rec.w*rr(.85,1.2),rec.h*rr(.8,1.2),rec.w],tone(PAL.weepcurtain));}
 return k;};

/* Rim, floor, fumarole and hypersaline playa builders (always seated on the ground as drawn) */
function seatQ(n,yaw){const q=qUp(n||[0,1,0]);if(yaw)q.multiply(qEuler(0,yaw,0));return q;}

LOOM.drawRimFlora=function(rec){reseed(rec.seed>>>0);const p=rec.p,n=rec.n||[0,1,0],sz=rec.sz==null?.6:rec.sz;
 if(rec.item==='anchorclaw'){
  BIO.put('anchorclaw',[p[0],p[1]-.02,p[2]],seatQ(n,rec.yaw),[sz,sz*rr(.75,1.1),sz*rr(.9,1.12)],tone(PAL.anchorclaw));return 1;
 }
 if(rec.item==='balloonpod'){
  const k=1+(rng()<.38?1:0);for(let i=0;i<k;i++){const a=rec.yaw+i*2.1,d=i?sz*.38:0,s=sz*(i?rr(.62,.85):1);
   BIO.put('balloonpod',[p[0]+Math.cos(a)*d,p[1]-.03,p[2]+Math.sin(a)*d],qEuler(rr(-.12,.12),a,rr(-.12,.12)),[s*.72,s,s*.72],tone(PAL.balloonpod));}
  return k;
 }
 BIO.put('dewcomb',[p[0],p[1]-.02,p[2]],seatQ(n,rec.yaw),[sz,sz*rr(.9,1.25),sz],tone(PAL.dewcomb));return 1;
};

LOOM.drawCryptCup=function(rec,groundFn){reseed(rec.seed>>>0);const p=rec.p,n=rec.n||[0,1,0],cnt=rec.count==null?2:rec.count;
 let k=0;for(let i=0;i<cnt;i++){const a=rec.yaw+i*TAU/cnt+rr(-.35,.35),d=i?rr(.18,.65):0,px=p[0]+Math.cos(a)*d,pz=p[2]+Math.sin(a)*d;
  const py=groundFn?groundFn(px,pz):p[1],s=rec.sz*rr(.75,1.2);
  BIO.put('cryptcup',[px,py-.02,pz],seatQ(n,a),[s,s*rr(.85,1.25),s],tone(PAL.cryptcup));k++;}
 return k;};

function addCount(tot,sp,n){tot[sp]=(tot[sp]||0)+n;}

LOOM.drawSlotGuilds=function(plan,groundFn){
 const tot={},c0=BIO.cur,r0=BIO.range,m0=BIO.minRange;
 try{
  BIO.cur='loom-chasms/walls';BIO.range=6000;BIO.minRange=0;
  for(const s of plan.shelves)addCount(tot,'slotshelf',LOOM.drawWallShelf(s));
  for(const s of plan.seeps)addCount(tot,'seepribbon',LOOM.drawSeepRibbon(s));
  for(const s of plan.weeps)addCount(tot,'weepcurtain',LOOM.drawWeepCurtain(s));
  BIO.cur='loom-chasms/xeno';BIO.range=2600;BIO.minRange=0;
  for(const r of plan.rims)addCount(tot,r.species,LOOM.drawRimFlora(r));
  for(const c of plan.crypts)addCount(tot,'cryptcup',LOOM.drawCryptCup(c,groundFn));
 }finally{BIO.cur=c0;BIO.range=r0;BIO.minRange=m0;}
 return tot;
};

LOOM.drawCradleGuilds=function(plan,groundFn){
 const tot={},c0=BIO.cur,r0=BIO.range,m0=BIO.minRange;
 try{
  BIO.cur='loom-chasms/xeno';BIO.range=2600;BIO.minRange=0;
  for(const r of plan.rims)addCount(tot,r.species,LOOM.drawRimFlora(r));
  for(const s of plan.shelves)addCount(tot,'slotshelf',LOOM.drawWallShelf(s));
  for(const s of plan.seeps)addCount(tot,'seepribbon',LOOM.drawSeepRibbon(s));
  for(const c of plan.crypts)addCount(tot,'cryptcup',LOOM.drawCryptCup(c,groundFn));
 }finally{BIO.cur=c0;BIO.range=r0;BIO.minRange=m0;}
 return tot;
};

LOOM.drawCaelumGuilds=function(plan){
 const tot={},c0=BIO.cur,r0=BIO.range,m0=BIO.minRange;
 try{
  BIO.cur='loom-chasms/xeno';BIO.range=2600;BIO.minRange=0;
  for(const b of plan.broods){reseed(b.seed>>>0);const p=b.p,s=b.sz;
   BIO.put('broodcone',[p[0],p[1]-.04,p[2]],seatQ(b.n,b.yaw),[s,s*rr(.85,1.3),s],tone(PAL.broodcone));addCount(tot,'broodcone',1);}
  for(const c of plan.cushions){reseed(c.seed>>>0);const p=c.p,s=c.sz;
   BIO.put('ashcush',[p[0],p[1]-.03,p[2]],seatQ(c.n,c.yaw),[s,s*rr(.65,.95),s*rr(.88,1.12)],tone(PAL.ashcush));addCount(tot,'ashcushion',1);}
  for(const c of plan.crusts){reseed(c.seed>>>0);const p=c.p,s=c.sz;
   BIO.put('silicacrust',[p[0],p[1]+.005,p[2]],seatQ(c.n,c.yaw),[s,1,s*rr(.85,1.15)],tone(PAL.silicacrust));addCount(tot,'silicacrust',1);}
  for(const r of plan.rims)addCount(tot,r.species,LOOM.drawRimFlora(r));
 }finally{BIO.cur=c0;BIO.range=r0;BIO.minRange=m0;}
 return tot;
};

LOOM.drawWhiteLoomGuilds=function(plan,groundFn){
 const tot={},c0=BIO.cur,r0=BIO.range,m0=BIO.minRange;
 try{
  BIO.cur='loom-chasms/xeno';BIO.range=2800;BIO.minRange=0;
  for(const m of plan.mats){reseed(m.seed>>>0);const p=m.p,s=m.sz;
   BIO.put('brinemat',[p[0],p[1],p[2]],seatQ(m.n,m.yaw),[s,rr(.85,1.3),s*rr(.82,1.18)],tone(PAL.brinemat));addCount(tot,'brinemat',1);}
  for(const r of plan.reeds){reseed(r.seed>>>0);const p=r.p,cnt=r.count==null?1:r.count;
   for(let i=0;i<cnt;i++){const a=r.yaw+i*2.4,d=i?rr(.25,.75):0,px=p[0]+Math.cos(a)*d,pz=p[2]+Math.sin(a)*d,py=groundFn?groundFn(px,pz):p[1],h=r.sz*rr(.8,1.25);
    BIO.put('glassreed',[px,py-.03,pz],qEuler(rr(-.05,.05),rr(0,TAU),rr(-.05,.05)),[h*rr(.65,.95),h,h*rr(.65,.95)],tone(PAL.glassreed));addCount(tot,'glassreed',1);}}
  for(const w of plan.warts){reseed(w.seed>>>0);const p=w.p,cnt=w.count==null?2:w.count;
   for(let i=0;i<cnt;i++){const a=w.yaw+i*TAU/cnt+rr(-.3,.3),d=i?rr(.15,.55):0,px=p[0]+Math.cos(a)*d,pz=p[2]+Math.sin(a)*d,py=groundFn?groundFn(px,pz):p[1],s=w.sz*rr(.7,1.15);
    BIO.put('saltwart',[px,py-.02,pz],seatQ(w.n,a),[s,s*rr(.75,1.05),s],tone(PAL.saltwart));addCount(tot,'bladderwart',1);}}
  for(const c of plan.cushions){reseed(c.seed>>>0);const p=c.p,s=c.sz;
   BIO.put('saltrimcush',[p[0],p[1]-.025,p[2]],seatQ(c.n,c.yaw),[s,s*rr(.7,1),s*rr(.88,1.12)],tone(PAL.saltrimcush));addCount(tot,'mirabilitecush',1);}
 }finally{BIO.cur=c0;BIO.range=r0;BIO.minRange=m0;}
 return tot;
};

LOOM.canopyH=function(){return 0;};
})();
