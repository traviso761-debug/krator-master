// ================================================================= OUTLANDS — all nine colony types + three solitary decomposers placed
// PLAN.md section 4, "Placement": (1) the colony records, seeded per cell and registered in core/tags before anything is drawn;
// (2) their territories, a weighted Voronoi clipped to each type's ground (OUTLCOL, 48); (3) the seams between them, kept clear;
// (4) each colonial form placed inside its own colony's territory by its ROLE (collector, drinker, breeder, runner, warden, miner,
// nurse, pump); (5) the three solitary decomposers (logcrust, bonebloom, glowtubes) placed across fallen trunks, carrion sites and
// dark ravine hollows off every seam, carrying colony: null.
(function(){const {TAU,clamp,lerp,mix,smooth,rng,rr,ri,pick,qEuler,qUp}=BIO.fn;
const PAL=OUTL.PAL,C=OUTL.C,FG=BIO.fung,T3=BIO.host.THREE;
const topOf=(q,H)=>new T3.Vector3(0,H,0).applyQuaternion(q);
const Fd=n=>(x,z)=>BIO.field(n,x,z);
const fog=Fd('fog'),mast=Fd('mast'),dry=Fd('dry'),wadiX=Fd('wadiX'),oreX=Fd('oreX'),seep=Fd('seep'),rock=Fd('rock'),slope=Fd('slope'),band=Fd('band'),
 rim=Fd('rim'),salt=Fd('salt'),oasis=Fd('oasis'),nursery=Fd('nursery'),steppe=Fd('steppe'),canyon=Fd('canyon');
const Y=(x,z)=>BIO.terrainH(x,z),Yd=(x,z)=>BIO.drawnH(x,z,Y);
const col=(set,k)=>{const c=C(pick(set));if(k!=null)c.multiplyScalar(k);c.offsetHSL((rng()-.5)*.03,(rng()-.5)*.06,(rng()-.5)*.05);return c;};

// ---------------------------------------------------------------- the ground each of the nine colony types may hold
// 2: the core (it feeds there), 1: the reach (its cords only, for runners), 0: not.
function allow(t,x,z){const w=wadiX(x,z);
 if(t==='wadi')return w>=.99?2:w>=.5?1:0;
 if(w>=.5)return 0;
 const sl=salt(x,z),oa=oasis(x,z);
 if(t==='salt')return sl>.45?2:0;
 if(t==='river')return oa>.45?2:0;
 if(sl>.48||oa>.48)return 0;
 const rm=rim(x,z),fg=fog(x,z);
 if(t==='rim')return rm>.55&&fg<.42?2:(rm>.12&&fg<.58?1:0);
 if(t==='veil')return fg>.5?2:(fg>.06||band(x,z)>=.9)?1:0;
 if(t==='mast')return mast(x,z)>.28&&fg<.62?2:0;
 const nu=nursery(x,z),st=steppe(x,z);
 if(t==='nursery')return nu>.45?2:0;
 if(t==='steppe')return st>.45?2:0;
 if(t==='copper')return dry(x,z)>.35&&nu<=.55&&st<=.58?2:0;
 return 0;}
OUTL.allow=allow;
OUTL.STATION_TYPES=OUTL.TYPES.map(T=>T.key);

OUTL.colonyMap=function(R){if(OUTL.COLONY&&OUTL.COLONY._R===R)return OUTL.COLONY;
 const shares={wadi:3,salt:2,river:2,rim:1.5};
 const types=OUTL.STATION_TYPES.map(k=>({key:k,reach:OUTL.byType[k].reach,share:shares[k]==null?1:shares[k]}));
 const M=OUTLCOL.create({seed:KRAND.child(BIO.host.seed>>>0,'outl:colonies'),box:[-R,-R,R,R],cell:220,p:.8,types,allow,seamW:[2,8],warp:24,seeds:OUTL.SEEDS||[]});
 M._R=R;OUTL.COLONY=M;return M;};

OUTL.buildColonies=function(R,q,opt){opt=opt||{};
 const M=OUTL.colonyMap(R);
 const inMap=M.colonies.filter(c=>Math.abs(c.x)<R+c.R&&Math.abs(c.z)<R+c.R);
 inMap.forEach(c=>{c.rec=BIO.record({kind:'colony',key:'colony:'+c.id,name:OUTL.byType[c.type].name+' '+c.id,x:c.x,y:Yd(clamp(c.x,-R,R),clamp(c.z,-R,R)),z:c.z,r:c.R,h:60});});
 const A={},count={},forms=[];
 OUTL.PLACED=count;OUTL.INST=forms;
 const lab=(S,c)=>S.name+' (the '+OUTL.byType[c.type].name.toLowerCase()+' '+c.id+')';
 const note=(S,c,x,z,y,extra)=>{count[S.key]=(count[S.key]==null?0:count[S.key])+1;forms.push(Object.assign({key:S.key,role:S.role,type:c.type,colony:c.id,x,z,y},extra||{}));};
 const noteDec=(S,x,z,y,extra)=>{count[S.key]=(count[S.key]==null?0:count[S.key])+1;forms.push(Object.assign({key:S.key,role:'decomposer',type:null,colony:null,x,z,y},extra||{}));};
 const withOwner=(x,z,fn)=>{const prev=BIO.owner;BIO.owner=[x,z];try{fn();}finally{BIO.owner=prev;}};

 function pass(S,cell,score,fn,o){o=o||{};const T=S.type,warden=S.role==='warden',lvl=S.role==='runner'?1:2,r=o.r==null?0:o.r,gate=o.cliff!==true;
  return BIO.grid('outl:'+S.key,cell,(x,z)=>{M.at(x,z,A);const c=A.c;if(!c||c.type!==T)return 0;
    if(warden){if(!A.seam||A.level!==2)return 0;}else{if(A.seam||A.gap<r+.5)return 0;if(!o.both&&A.level!==lvl)return 0;}
    if(gate&&BIO.drawnOn()&&BIO.cliff(x,z,true)>=.99)return 0;
    return score(x,z,A);},
   (x,y,z,seed)=>{M.at(x,z,A);const c=A.c;if(!c)return;fn(x,Yd(x,z),z,c,A,seed);},
   Object.assign({box:o.box||[-R,-R,R,R],patch:o.patch==null?.4:o.patch},o.cliff?{cliff:true}:{},o.noMask?{noMask:true}:{}));}

 function decayPass(S,cell,score,fn,o){o=o||{};const r=o.r==null?.4:o.r,gate=o.cliff!==true;
  return BIO.grid('outl:dec:'+S.key,cell,(x,z)=>{M.at(x,z,A);
    if(A.seam||(A.c2&&A.gap<r+.5))return 0;
    if(gate&&BIO.drawnOn()&&BIO.cliff(x,z,true)>=.99)return 0;
    return score(x,z,A);},
   (x,y,z,seed)=>{fn(x,Yd(x,z),z,seed);},
   Object.assign({box:o.box||[-R,-R,R,R],patch:o.patch==null?.5:o.patch},o.cliff?{cliff:true}:{}));}

 const F=OUTL.byKey,Q=q==null?1:q;

 // ======================================================== PASS 1 (outl/colonies): VEIL, MAST, COPPER, WADI + SEAMS
 BIO.cur='outl/colonies';
 BIO.range=null;
 pass(F.veilcap,39/Math.sqrt(Q),(x,z,A)=>clamp((fog(x,z)-.45)*2.2,0,1)*(.55+.45*A.c.age),(x,y,z,c)=>{
  const H=rr(10,16)*(.8+.2*c.age),r=rr(.35,.55),cr=rr(2,3.5),L=rr(.35,.55)*H,y0=y-.3,ry=rr(0,TAU),q0=qEuler(rr(-.04,.04),ry,rr(-.04,.04)),S=F.veilcap,lb=lab(S,c);
  withOwner(x,z,()=>{
   BIO.put('stalk',[x,y0,z],q0,[r/.08,H,r/.08],col(PAL.flesh),{label:lb});const tp=topOf(q0,H);
   BIO.put('vcap',[x+tp.x,y0+tp.y,z+tp.z],qEuler(rr(-.05,.05),ry,rr(-.05,.05)),[cr,cr*rr(.9,1.1),cr],OUTL.LIB.has('cap.violet')?col([0xf0e8f4,0xe8eef4]):col(PAL.veil),{label:lb});
   BIO.put('fringe',[x+tp.x,y0+tp.y-.02*cr,z+tp.z],qEuler(0,ry,0),[cr*.92,L,cr*.92],col(PAL.thread),{label:lb});
   BIO.put('crust',[x,y+.04,z],qEuler(0,ry,0),[cr*.85,1,cr*.85],col(PAL.pelt,.8),{label:S.name+' (its drip ring)'});});
  note(S,c,x,z,y,{H,cr});},{r:3.6});
 pass(F.lantern,34/Math.sqrt(Q),(x,z,A)=>Math.pow(1-A.u,1.3)*clamp((fog(x,z)-.4)*2,0,1),(x,y,z,c)=>{
  const H=rr(4,7),r=rr(.12,.2),y0=y-.2,S=F.lantern,lb=lab(S,c);
  const qs=qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),tp=topOf(qs,H);
  withOwner(x,z,()=>{
   BIO.put('stalk',[x,y0,z],qs,[r/.08,H,r/.08],col(PAL.flesh,1.05),{label:lb});
   for(const p of FG.pods({at:[0,0,0],n:ri(4,6),r:.45,size:[.22,.4],tilt:.55,seed:KRAND.hash(5541,Math.floor(x*4),Math.floor(z*4))}))
    BIO.put('pod',[x+tp.x+p.p[0],y0+tp.y+p.p[1],z+tp.z+p.p[2]],FG.Q(p.q),p.s,col(PAL.lantern),{label:lb});});
  note(S,c,x,z,y,{H});},{r:1.2});
 BIO.range=520;
 pass(F.fogpelt,18/Math.sqrt(Q),(x,z)=>clamp((fog(x,z)-.35)*2,0,1)*.8,(x,y,z,c)=>{const s=rr(.7,1.8);
  BIO.put('crust',[x,y+.03,z],qEuler(rr(-.04,.04),rr(0,TAU),rr(-.04,.04)),[s,1,s*rr(.7,1)],col(PAL.pelt),{label:lab(F.fogpelt,c)});note(F.fogpelt,c,x,z,y);},{r:.5,patch:.7});
 BIO.range=null;
 pass(F.pleatcol,34/Math.sqrt(Q),(x,z,A)=>smooth(.25,.75,A.u)*(1-smooth(.1,.4,fog(x,z)))*(.4+.6*smooth(.1,.5,slope(x,z)))*.9,(x,y,z,c)=>{
  const H=rr(3,8)*(.75+.25*c.age),r=rr(.45,.9),S=F.pleatcol;
  BIO.put('crust',[x,y+.04,z],qEuler(0,rr(0,TAU),0),[r*2.6,1,r*2.4],col(PAL.pleat,.6),{label:S.name+' (its root mat)'});
  BIO.put('pleat',[x,y-H*.16,z],qEuler(rr(-.04,.04),rr(0,TAU),rr(-.04,.04)),[r,H/1.4,r],OUTL.LIB.has('pleat.skin')?col([0xe8ecf0,0xdde6ea]):col(PAL.pleat),{label:lab(S,c)});
  note(S,c,x,z,y,{H});},{r:1.2});

 pass(F.deckcap,31/Math.sqrt(Q),(x,z,A)=>(.5+.5*mast(x,z))*(.6+.4*A.c.age),(x,y,z,c)=>{
  const H=rr(6,10),r=rr(.18,.3),y0=y-.25,n=ri(3,4),S=F.deckcap,lb=lab(S,c),bend=rr(-.04,.04);
  withOwner(x,z,()=>{
   BIO.put('stalk',[x,y0,z],qEuler(bend,rr(0,TAU),rr(-.04,.04)),[r/.08,H,r/.08],col(PAL.deckStalk),{label:lb});
   for(let k=0;k<n;k++){const t=.45+.55*k/(n-1),cr=lerp(2.4,1.2,k/(n-1))*rr(.85,1.15);
    BIO.put('dcap',[x+bend*H*t*t,y0+H*t,z],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[cr,cr*rr(.75,1),cr],col(PAL.deck),{label:lb});}});
  note(S,c,x,z,y,{H});},{r:2.6});
 pass(F.curtain,18/Math.sqrt(Q),(x,z)=>clamp(seep(x,z)*1.6,0,1)*smooth(.25,.55,slope(x,z)),(x,y,z,c)=>{
  const L=rr(1.5,3.5),w=rr(.8,1.6),S=F.curtain;
  BIO.put('fringe',[x,y+L*.65,z],qEuler(0,rr(0,TAU),0),[w,L,w*.5],col(PAL.curtain),{label:lab(S,c)});note(S,c,x,z,y);},{r:.8,cliff:true});
 BIO.range=600;
 pass(F.capshrub,22/Math.sqrt(Q),(x,z,A)=>Math.pow(1-A.u,1.1)*.85,(x,y,z,c)=>{const S=F.capshrub,lb=lab(S,c),cc=col(PAL.capshrub);
  for(const p of FG.troop({n:ri(2,5),r:.9,size:[.28,.55],flat:[.9,1.2],tilt:.15,seed:KRAND.hash(5543,Math.floor(x*4),Math.floor(z*4))}))
   BIO.put('capsm',[x+p.p[0],Yd(x+p.p[0],z+p.p[2])-.05,z+p.p[2]],FG.Q(p.q),p.s,cc.clone().offsetHSL(0,0,(p.u-.5)*.08),{label:lb});
  note(S,c,x,z,y);},{r:1});
 BIO.range=null;
 pass(F.combmast,9,()=>.55,(x,y,z,c,A)=>{
  const H=rr(8,14),r=rr(.16,.26),y0=y-.25,ry=rr(0,TAU),S=F.combmast,lb=lab(S,c);
  withOwner(x,z,()=>{
   BIO.put('stalk',[x,y0,z],qEuler(rr(-.03,.03),ry,rr(-.03,.03)),[r/.08,H,r/.08*.9],col(PAL.mast),{label:lb});
   for(const p of FG.combs({a:[0,H*.25,0],b:[0,H*.98,0],n:ri(5,8),t0:0,t1:1,size:[2.4,1.1],seed:KRAND.hash(5545,Math.floor(x*4),Math.floor(z*4))}))
    BIO.put('comb',[x+p.p[0],y0+p.p[1],z+p.p[2]],FG.Q(p.q),p.s,col(PAL.comb),{label:lb});});
  note(S,c,x,z,y,{H,seam:true,c2:A.c2?A.c2.id:null,c2type:A.c2?A.c2.type:null});});

 BIO.range=900;
 pass(F.greenfan,26/Math.sqrt(Q),(x,z,A)=>.5*(1-wadiX(x,z))*(.6+.4*A.c.age),(x,y,z,c)=>{const S=F.greenfan,lb=lab(S,c),n=ri(1,3);
  for(let k=0;k<n;k++){const a=rr(0,TAU),d=k?rr(.3,.9):0,px=x+Math.cos(a)*d,pz=z+Math.sin(a)*d,s=rr(.45,.9);
   BIO.put('bracket',[px,Yd(px,pz)-.05,pz],qEuler(-Math.PI/2+rr(-.2,.2),rr(0,TAU),rr(-.15,.15)),[s,s,s*.8],col(PAL.green),{label:lb});}
  note(S,c,x,z,y);},{r:1});
 pass(F.drums,38/Math.sqrt(Q),(x,z,A)=>(.35+.65*(1-A.u))*.8,(x,y,z,c)=>{const S=F.drums,lb=lab(S,c);
  BIO.put('crust',[x,y+.04,z],qEuler(0,rr(0,TAU),0),[rr(1.6,2.6),1,rr(1.4,2.2)],col(PAL.drum,.7),{label:S.name+' (its root mat)'});
  for(const p of FG.troop({n:ri(3,6),r:1.3,size:[.35,.75],flat:[.9,1.4],tilt:.08,seed:KRAND.hash(5547,Math.floor(x*4),Math.floor(z*4))}))
   BIO.put('drum',[x+p.p[0],Yd(x+p.p[0],z+p.p[2])-.1,z+p.p[2]],FG.Q(p.q),p.s,col(p.u<.2?PAL.drumBand:PAL.drum),{label:lb});
  note(S,c,x,z,y);},{r:2});
 pass(F.tqshelf,13/Math.sqrt(Q),(x,z)=>clamp(oreX(x,z)*1.2+rock(x,z)*.35,0,1)*.9,(x,y,z,c)=>{const S=F.tqshelf,lb=lab(S,c);
  for(const p of FG.troop({n:ri(2,5),r:.7,size:[.25,.5],flat:[.4,.6],tilt:.4,seed:KRAND.hash(5549,Math.floor(x*4),Math.floor(z*4))}))
   BIO.put('bracket',[x+p.p[0],Yd(x+p.p[0],z+p.p[2])+.02,z+p.p[2]],FG.Q(p.q),p.s,col(PAL.tq),{label:lb});
  note(S,c,x,z,y);},{r:.8,cliff:true});
 BIO.range=650;
 pass(F.lacecrust,8/Math.sqrt(Q),(x,z)=>oreX(x,z)>.2?.85:0,(x,y,z,c)=>{const s=rr(.6,1.5),S=F.lacecrust,e=2,
  gx=(Yd(x+e,z)-Yd(x-e,z))/(2*e),gz=(Yd(x,z+e)-Yd(x,z-e))/(2*e),n=[-gx,1,-gz];
  BIO.put('crust',[x,y+.05,z],qUp(n),[s,1,s*rr(.6,1)],col(PAL.lace),{label:lab(S,c),n});note(S,c,x,z,y,{ore:oreX(x,z)});},{r:.4,cliff:true,patch:0});

 pass(F.ribbon,8/Math.sqrt(Q),(x,z)=>wadiX(x,z)>=.99?.6:0,(x,y,z,c)=>{const S=F.ribbon;
  BIO.put('crust',[x,y+.03,z],qEuler(0,rr(-.4,.4)+Math.PI/2,0),[rr(.25,.45),1,rr(1.6,3)],col(PAL.ribbon),{label:lab(S,c)});note(S,c,x,z,y);},{r:.3,patch:.6});
 BIO.range=null;
 (opt.pools||[]).forEach((P,k)=>{if(P.brine||P.seep)return;const S=F.bellpool;const n=Math.max(3,Math.round(P.r*1.3));
  for(let i=0;i<n;i++){const a=i/n*TAU+KRAND.unit(KRAND.hash(5551,k,i))*.4,x=P.x+Math.cos(a)*P.r*1.08,z=P.z+Math.sin(a)*P.r*1.08;
   M.at(x,z,A);if(!A.c||A.c.type!=='wadi'||A.seam||BIO.mask(x,z)<=0)continue;const y=Yd(x,z),lb=lab(S,A.c);
   BIO.put('stalk',[x,y-.1,z],qEuler(0,0,0),[.6,.5,.6],col(PAL.flesh),{label:lb});
   for(const p of FG.pods({at:[0,0,0],n:ri(3,5),r:.35,size:[.18,.32],hang:true,tilt:.3,seed:KRAND.hash(5553,k,i)}))
    BIO.put('bell',[x+p.p[0],y+.42+p.p[1],z+p.p[2]],FG.Q(p.q),p.s,col(PAL.bell),{label:lb});
   note(S,A.c,x,z,y);}});
 pass(F.stilt,15/Math.sqrt(Q),(x,z)=>wadiX(x,z)>=.5&&wadiX(x,z)<.99?.8:0,(x,y,z,c)=>{
  const R0=rr(.6,1.1),H=rr(.6,1.1),S=F.stilt,lb=lab(S,c),legs=ri(5,7),ry=rr(0,TAU);
  BIO.put('sdome',[x,y+H,z],qEuler(0,ry,0),[R0,R0*rr(.8,1.1),R0],col(PAL.stilt),{label:lb});
  for(let k=0;k<legs;k++){const a=ry+k/legs*TAU,ex=x+Math.cos(a)*R0*1.25,ez=z+Math.sin(a)*R0*1.25,ey=Yd(ex,ez)-.1,top=[x+Math.cos(a)*R0*.6,y+H+.05,z+Math.sin(a)*R0*.6];
   const dx=top[0]-ex,dy=top[1]-ey,dz=top[2]-ez,L=Math.hypot(dx,dy,dz);
   BIO.put('stalk',[ex,ey,ez],qUp([dx,dy,dz]),[.5,L,.5],col(PAL.stiltLeg),{label:lb});}
  note(S,c,x,z,y,{bank:wadiX(x,z)});},{r:1.6,both:true});

 BIO.range=380;
 let seams=0;BIO.grid('outl:seam',7,(x,z)=>{M.at(x,z,A);return A.seam?.7:0;},(x,y,z)=>{M.at(x,z,A);const s=rr(.5,1.1),yd=Yd(x,z);
  BIO.put('crust',[x,yd+.04,z],qEuler(0,rr(0,TAU),0),[s,1,s*rr(.5,.9)],col(PAL.seam),{label:'A seam ('+(A.c?A.c.id:'?')+' | '+(A.c2?A.c2.id:'?')+')'});seams++;},
  {box:[-R,-R,R,R],patch:.3,cliff:true});
 BIO.range=null;

 // ======================================================== PASS 2 (outl/basins): nursery, steppe, salt, river, rim
 BIO.cur='outl/basins';

 // ---- NURSERY COLONY (west dry sheltered pavement bench, Z5/N2) ----
 const NBOX=[-R,820,-1500,2500];
 BIO.range=650;
 pass(F.rosette,18/Math.sqrt(Q),(x,z)=>clamp(nursery(x,z)*1.2,0,1)*.85,(x,y,z,c)=>{const S=F.rosette,lb=lab(S,c),n=ri(1,3);
  for(let k=0;k<n;k++){const a=rr(0,TAU),d=k?rr(.25,.65):0,px=x+Math.cos(a)*d,pz=z+Math.sin(a)*d,s=rr(.22,.55);
   BIO.put('rosette',[px,Yd(px,pz)+.02,pz],qEuler(0,rr(0,TAU),0),[s,1,s*rr(.85,1.05)],col(PAL.rosette),{label:lb});}
  note(S,c,x,z,y);},{r:.5,box:NBOX,patch:.55});
 BIO.range=950;
 pass(F.gallstack,34/Math.sqrt(Q),(x,z,A)=>(.4+.6*(1-A.u))*clamp(nursery(x,z)*1.2,0,1)*.85,(x,y,z,c)=>{const S=F.gallstack,lb=lab(S,c),n=ri(2,4);
  let cy=y-.08,cr=rr(.42,.68);
  for(let k=0;k<n;k++){const h=cr*rr(.85,1.15),ox=k?rr(-.08,.08)*cr:0,oz=k?rr(-.08,.08)*cr:0;
   BIO.put('gall',[x+ox,cy,z+oz],qEuler(rr(-.06,.06),rr(0,TAU),rr(-.06,.06)),[cr,h,cr*rr(.9,1.08)],col(PAL.gall),{label:lb});
   cy+=h*.76;cr*=rr(.76,.88);}
  note(S,c,x,z,y,{H:cy-y+.1});},{r:1.2,box:NBOX});
 BIO.range=null;
 pass(F.podtower,40/Math.sqrt(Q),(x,z,A)=>Math.pow(1-A.u,1.1)*(.5+.5*A.c.age)*clamp(nursery(x,z)*1.3,0,1),(x,y,z,c)=>{
  const H=rr(3.2,5.8)*(.8+.2*c.age),r=rr(.55,.95),S=F.podtower,lb=lab(S,c),ry=rr(0,TAU);
  withOwner(x,z,()=>{
   BIO.put('ptower',[x,y-H*.12,z],qEuler(rr(-.03,.03),ry,rr(-.03,.03)),[r,H/1.6,r*rr(.92,1.06)],OUTL.LIB.has('pod.honeycomb')?col([0xf2b472,0xe8a462]):col(PAL.ptower),{label:lb});
   const m=ri(3,5);for(let k=0;k<m;k++){const a=ry+k/m*TAU+rr(-.25,.25),t=.28+.52*(k/m),ch=y+H*t,rad=r*(1-.42*t);
    BIO.put('pchamber',[x+Math.cos(a)*rad*.78,ch,z+Math.sin(a)*rad*.78],qUp([Math.cos(a),rr(.35,.75),Math.sin(a)]),[rr(.32,.48),rr(.28,.44),rr(.32,.48)],col(PAL.pchamber),{label:lb});}});
  note(S,c,x,z,y,{H});},{r:1.8,box:NBOX});
 BIO.range=800;
 pass(F.broodpad,32/Math.sqrt(Q),(x,z,A)=>(.45+.55*(1-A.u))*clamp(nursery(x,z)*1.25,0,1)*.85,(x,y,z,c)=>{
  const cr=rr(.75,1.5),S=F.broodpad,lb=lab(S,c),ry=rr(0,TAU);
  BIO.put('bpad',[x,y-.02,z],qEuler(rr(-.03,.03),ry,rr(-.03,.03)),[cr,cr*rr(.85,1.15),cr*rr(.88,1.08)],OUTL.LIB.has('cap.orange')?col([0xf6b07a,0xeea26c]):col(PAL.bpad),{label:lb});
  for(const p of FG.troop({n:ri(5,9),r:cr*.62,size:[.07,.13],flat:[.7,1.0],tilt:.2,seed:KRAND.hash(5651,Math.floor(x*4),Math.floor(z*4))}))
   BIO.put('begg',[x+p.p[0],Yd(x+p.p[0],z+p.p[2])+cr*.10,z+p.p[2]],FG.Q(p.q),p.s,col(PAL.begg),{label:lb});
  note(S,c,x,z,y,{cr});},{r:1.8,box:NBOX});

 // ---- STEPPE COLONY (east cold-steppe plains, Z4, ringed by scarlet ember wardens) ----
 const SBOX=[1200,740,R,2550];
 BIO.range=560;
 pass(F.needlefur,17/Math.sqrt(Q),(x,z)=>clamp(steppe(x,z)*1.2,0,1)*.85,(x,y,z,c)=>{const S=F.needlefur,lb=lab(S,c),h=rr(.28,.55),w=rr(.35,.65);
  BIO.put('nfur',[x,y-.03,z],qEuler(rr(-.05,.05),rr(0,TAU),rr(-.05,.05)),[w,h,w],col(PAL.nfur),{label:lb});
  note(S,c,x,z,y);},{r:.4,box:SBOX,patch:.6});
 BIO.range=850;
 pass(F.greycush,28/Math.sqrt(Q),(x,z,A)=>(.5+.5*steppe(x,z))*(.7+.3*A.c.age),(x,y,z,c)=>{const S=F.greycush,lb=lab(S,c),r=rr(.28,.62);
  BIO.put('gcush',[x,y-.04,z],qEuler(rr(-.05,.05),rr(0,TAU),rr(-.05,.05)),[r,r*rr(.75,1.05),r*rr(.88,1.08)],col(PAL.gcush),{label:lb});
  note(S,c,x,z,y);},{r:.8,box:SBOX});
 pass(F.sacbrush,30/Math.sqrt(Q),(x,z,A)=>Math.pow(1-A.u,1.05)*clamp(steppe(x,z)*1.2,0,1)*.85,(x,y,z,c)=>{const S=F.sacbrush,lb=lab(S,c),H=rr(.65,1.15),w=rr(.45,.75);
  BIO.put('sbrush',[x,y-.04,z],qEuler(0,rr(0,TAU),0),[w,H,w],col(PAL.sbrush),{label:lb});
  for(const p of FG.pods({at:[0,0,0],n:ri(4,7),r:w*.42,size:[.10,.18],tilt:.45,seed:KRAND.hash(5653,Math.floor(x*4),Math.floor(z*4))}))
   BIO.put('sbsac',[x+p.p[0],y+H*.78+p.p[1],z+p.p[2]],FG.Q(p.q),p.s,col(PAL.sbsac),{label:lb});
  note(S,c,x,z,y,{H});},{r:.9,box:SBOX});
 BIO.range=null;
 pass(F.ember,6,()=>.68,(x,y,z,c,A)=>{const S=F.ember,lb=lab(S,c),H=rr(.85,1.48),w=rr(.55,.95);
  BIO.put('ember',[x,y-.05,z],qEuler(rr(-.04,.04),rr(0,TAU),rr(-.04,.04)),[w,H,w],col(PAL.ember),{label:lb});
  note(S,c,x,z,y,{H,seam:true,c2:A.c2?A.c2.id:null,c2type:A.c2?A.c2.type:null});},{box:SBOX});

 // ---- SALT COLONY (SE closed terminal salt pan, Z6) ----
 const Z6BOX=[2120,2240,R,R];
 BIO.range=650;
 pass(F.brinefilm,16/Math.sqrt(Q),(x,z)=>clamp(salt(x,z)*1.25,0,1)*.85,(x,y,z,c)=>{const S=F.brinefilm,s=rr(.75,1.85);
  BIO.put('bfilm',[x,y+.02,z],qEuler(0,rr(0,TAU),0),[s,1,s*rr(.75,1.05)],col(PAL.bfilm),{label:lab(S,c)});
  note(S,c,x,z,y);},{r:.5,box:Z6BOX,patch:.5});
 BIO.range=900;
 pass(F.glasstube,24/Math.sqrt(Q),(x,z,A)=>(.4+.6*(1-A.u))*clamp(salt(x,z)*1.2,0,1)*.85,(x,y,z,c)=>{const S=F.glasstube,lb=lab(S,c),H=rr(.85,1.75),w=rr(.42,.72);
  BIO.put('gtube',[x,y-.05,z],qEuler(rr(-.03,.03),rr(0,TAU),rr(-.03,.03)),[w,H,w],col(PAL.gtube),{label:lb});
  note(S,c,x,z,y,{H});},{r:.8,box:Z6BOX});
 pass(F.saltfan,20/Math.sqrt(Q),(x,z,A)=>(.35+.65*A.u)*clamp(salt(x,z)*1.25,0,1)*.9,(x,y,z,c)=>{const S=F.saltfan,lb=lab(S,c),n=ri(2,4),ry=rr(0,TAU);
  for(let k=0;k<n;k++){const a=ry+k/n*TAU+rr(-.2,.2),d=rr(.12,.38),px=x+Math.cos(a)*d,pz=z+Math.sin(a)*d,s=rr(.42,.82);if(BIO.mask(px,pz)<=0)continue;   /* a fan off its colony's point: not into a brine pool */
   BIO.put('sfan',[px,Yd(px,pz)-.03,pz],qEuler(-Math.PI*.42+rr(-.12,.12),a,rr(-.1,.1)),[s,s,s*.85],col(PAL.sfan),{label:lb});}
  note(S,c,x,z,y);},{r:.9,box:Z6BOX});

 // ---- River colony (warm spring-fed seep tarn, Z1/Z2) ----
 const Z1BOX=[1120,1760,1920,2540];
 BIO.range=850;
 (opt.pools||[]).forEach((P,k)=>{if(!P.seep)return;const S=F.mirepad,n=Math.max(5,Math.round(P.r*.32));
  for(let i=0;i<n;i++){const u1=KRAND.unit(KRAND.hash(5661,k,i)),u2=KRAND.unit(KRAND.hash(5663,k,i)),a=i/n*TAU+u1*.5,rad=P.r*(.32+.56*u2),
   x=P.x+Math.cos(a)*rad,z=P.z+Math.sin(a)*rad;
   M.at(x,z,A);if(!A.c||A.c.type!=='river'||A.seam)continue;
   const y=Math.max(Yd(x,z),P.l)+.03,cr=rr(.65,1.25);
   BIO.put('mpad',[x,y,z],qEuler(0,u1*TAU,0),[cr,cr,cr*rr(.88,1.08)],col(PAL.mpad),{label:lab(S,A.c)});
   note(S,A.c,x,z,y,{cr});}});
 pass(F.mirepad,22/Math.sqrt(Q),(x,z)=>oasis(x,z)>.72?.65:0,(x,y,z,c)=>{const S=F.mirepad,cr=rr(.55,1.05);
  BIO.put('mpad',[x,y+.03,z],qEuler(0,rr(0,TAU),0),[cr,cr,cr*rr(.88,1.08)],col(PAL.mpad),{label:lab(S,c)});
  note(S,c,x,z,y,{cr});},{r:.9,box:Z1BOX});
 BIO.range=null;
 pass(F.pipereed,20/Math.sqrt(Q),(x,z)=>clamp((oasis(x,z)-.48)*2.2,0,1)*.9,(x,y,z,c)=>{const S=F.pipereed,lb=lab(S,c),H=rr(2.1,3.7),w=rr(.52,.88);
  BIO.put('preed',[x,y-.08,z],qEuler(rr(-.04,.04),rr(0,TAU),rr(-.04,.04)),[w,H,w],col(PAL.preed),{label:lb});
  note(S,c,x,z,y,{H});},{r:.8,box:Z1BOX});
 BIO.range=900;
 pass(F.glowbell,22/Math.sqrt(Q),(x,z,A)=>(.45+.55*(1-A.u))*clamp((oasis(x,z)-.45)*2,0,1)*.85,(x,y,z,c)=>{const S=F.glowbell,lb=lab(S,c),H=rr(.75,1.45),w=rr(.45,.75);
  BIO.put('gbell',[x,y-.05,z],qEuler(rr(-.05,.05),rr(0,TAU),rr(-.05,.05)),[w,H,w],col(PAL.gbell),{label:lb});
  note(S,c,x,z,y,{H});},{r:.7,box:Z1BOX});

 // ---- RIM COLONY (high exposed basalt crest and fellfield shoulder, Z8) ----
 const RBOX=[-R,-R,R,-2350];
 BIO.range=650;
 pass(F.icecrust,19/Math.sqrt(Q),(x,z)=>clamp((rim(x,z)-.52)*2.2,0,1)*.85,(x,y,z,c)=>{const S=F.icecrust,s=rr(.65,1.55),e=2,
  gx=(Yd(x+e,z)-Yd(x-e,z))/(2*e),gz=(Yd(x,z+e)-Yd(x,z-e))/(2*e);
  BIO.put('icrust',[x,y+.03,z],qUp([-gx,1,-gz]),[s,1,s*rr(.7,1)],col(PAL.icrust),{label:lab(S,c)});
  note(S,c,x,z,y);},{r:.5,box:RBOX,cliff:true,patch:.5});
 BIO.range=800;
 pass(F.frostpuff,25/Math.sqrt(Q),(x,z,A)=>(.45+.55*(1-A.u))*clamp((rim(x,z)-.52)*2.2,0,1)*.85,(x,y,z,c)=>{const S=F.frostpuff,lb=lab(S,c);
  for(const p of FG.troop({n:ri(2,5),r:.55,size:[.11,.24],flat:[.88,1.08],tilt:.12,seed:KRAND.hash(5665,Math.floor(x*4),Math.floor(z*4))}))
   BIO.put('fpuff',[x+p.p[0],Yd(x+p.p[0],z+p.p[2])-.02,z+p.p[2]],FG.Q(p.q),p.s,col(PAL.fpuff),{label:lb});
  note(S,c,x,z,y);},{r:.6,box:RBOX});
 pass(F.pebblemat,24/Math.sqrt(Q),(x,z,A)=>smooth(.15,.75,A.u)*.85,(x,y,z,c)=>{const S=F.pebblemat,lb=lab(S,c);
  for(const p of FG.troop({n:ri(4,8),r:.65,size:[.12,.26],flat:[.55,.82],tilt:.14,seed:KRAND.hash(5667,Math.floor(x*4),Math.floor(z*4))}))
   BIO.put('pmat',[x+p.p[0],Yd(x+p.p[0],z+p.p[2])-.02,z+p.p[2]],FG.Q(p.q),p.s,col(PAL.pmat),{label:lb});
  note(S,c,x,z,y);},{r:.7,box:RBOX});

 // ======================================================== PASS 3 (outl/decay): SOLITARY DECOMPOSERS (non-colonial saprophytes)
 BIO.cur='outl/decay';
 const dlab=S=>S.name+' (solitary decomposer, non-colonial)';
 BIO.range=700;
 decayPass(F.logcrust,58/Math.sqrt(Q),(x,z)=>(fog(x,z)>.42||mast(x,z)>.42)?.65:0,(x,y,z,seed)=>{
  const S=F.logcrust,lb=dlab(S),L=rr(2.6,4.8),rad=rr(.18,.30),az=rr(0,TAU),dx=Math.cos(az)*L,dz=Math.sin(az)*L,y2=Yd(x+dx,z+dz);
  BIO.put('stalk',[x,y+.12,z],qUp([dx,y2-y,dz]),[rad/.08,Math.hypot(dx,y2-y,dz),rad/.08],col(PAL.dlog),{label:'A fallen fog-comber trunk'});
  const n=ri(4,7);for(let k=0;k<n;k++){const t=.15+.72*(k/(n-1)),px=x+dx*t,pz=z+dz*t,py=lerp(y,y2,t)+rad*.55,s=rr(.24,.48);
   BIO.put('lcrust',[px,py,pz],qEuler(rr(-.18,.18),az+Math.PI*.5*(k%2?1:-1)+rr(-.3,.3),rr(-.12,.12)),[s,s*.8,s],col(PAL.lcrust),{label:lb});}
  noteDec(S,x,z,y);},{r:2.2,box:[-R,-2650,R,920]});
 BIO.range=650;
 decayPass(F.bonebloom,58/Math.sqrt(Q),(x,z)=>dry(x,z)>.45&&wadiX(x,z)===0&&salt(x,z)<.15&&oasis(x,z)<.15?.6:0,(x,y,z)=>{
  const S=F.bonebloom,lb=dlab(S);
  for(const p of FG.troop({n:ri(3,6),r:.55,size:[.15,.30],flat:[.95,1.25],tilt:.16,seed:KRAND.hash(5671,Math.floor(x*4),Math.floor(z*4))}))
   BIO.put('bbloom',[x+p.p[0],Yd(x+p.p[0],z+p.p[2])-.03,z+p.p[2]],FG.Q(p.q),p.s,col(PAL.bbloom),{label:lb});
  noteDec(S,x,z,y);},{r:.8,box:[-R,880,R,R]});
 BIO.range=650;
 decayPass(F.glowtubes,44/Math.sqrt(Q),(x,z)=>canyon(x,z)>.32&&(fog(x,z)>.25||mast(x,z)>.25)?.75:0,(x,y,z)=>{
  const S=F.glowtubes,lb=dlab(S),H=rr(.35,.78),w=rr(.32,.56);
  BIO.put('gtubes',[x,y-.04,z],qEuler(rr(-.1,.1),rr(0,TAU),rr(-.1,.1)),[w,H,w],col(PAL.gtubes),{label:lb});
  noteDec(S,x,z,y,{H});},{r:.6,box:[-2200,-2650,2200,900],cliff:true});
 BIO.range=null;
 BIO.cur=null;

 OUTL.SEAMS=seams;
 return{colonies:inMap.length,forms:forms.length,seams};};
})();
