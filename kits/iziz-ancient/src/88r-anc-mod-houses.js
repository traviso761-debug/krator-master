/* ================================================================= ANCIENT IZIZ: Modular Houses, Mid-Rises & Small Skyscrapers (88r)
   [draw]. Renders all 14 procedural Ancient Iziz massing kinds across 3 scale tiers and 4 lifecycle modes:
     - anc_mod_low     (2-3 st,  8-14 m): fluted_drum, parabolic_vault, piloti_bridge, undulant_villa, saffron_pod_shell
     - anc_mod_midrise (4-8 st, 16-32 m): lobed_shaft, sharkfin_arc, brut_frustum, stepped_trays
     - anc_mod_sky_sm  (9-18 st, 34-68 m): telescoping_setback, ribbed_canopy_spire, undulant_flatiron,
                                           room_column_cluster, mini_tripod_tower
   Seed block: 10201-10399 (collision-free across settlements/iziz & kits/iziz-vernacular). */

let ancmFitReady=false;
function ancmEnsureFit(){
 if(ancmFitReady||typeof KratorInteriors==='undefined')return;
 ancmFitReady=true;
 IZANC_MOD.setFit(it=>{
  try{
   return KratorInteriors.sets.instantiate(it,0,0,0,{baseY:0,register:false,seed:0,prefix:'fit.'})
    .buildings.every(B=>!((B.report||{}).warnings||[]).length&&!((B.report||{}).unreached||[]).length);
  }catch(e){return false;}
 });
}

function ancmDraw(H,G){
 const drawSeed=10280+(H.seed%119);
 reseed(drawSeed);
 const F=H.frame,S=H.style,mode=S.mode,col=ancmColors(H);
 const broken=mode==='ruined'||mode==='reclaimed';
 const cutY=broken?Math.max(F.fh*1.8,F.shaftH*S.cutFrac):F.shaftH;
 const jagFn=(u,s)=>broken?(fbm(u*6+s,1.9,s*.4,2)-.5)*(mode==='ruined'?2.8:1.6):0;
 const holeD=mode==='ruined'?.65:mode==='reclaimed'?.38:mode==='rehab'?.16:0;
 const hPred=holeD>0?holeFn(holeD,drawSeed,broken?cutY:null,1.5):null;

 /* Register inspector volume with mode-appropriate culture tag */
 const cultureTag=mode==='intact'?'ancients':mode==='ruined'?'ancients-ruin':'ancients-reclaimed';
 vnReg('Ancient Iziz '+H.scaleTier+' — '+F.kind+' ('+mode+')',0,0,Math.max(H.lot.w,H.lot.d)*.47,F.height+2.5,{culture:cultureTag});

 const gctx={door:null,wins:[],roof:null,yard:{x:-F.W*.34,y:0,z:F.D*.36+1.1,ry:0}};
 const core=ancmHollowCore(H,col,gctx);
 const pCx=core?core.fp.cx:0,pZf=core?core.zf:(F.D*.42),pHw=core?(core.fp.w*.34):1.4,pHh=core?3.3:0;
 const shellGeos=[],trimGeos=[],lawnGeos=[];
 let dressR=Math.min(F.W,F.D)*.45,dressCx=0,dressCz=0;

 /* ================================================================ TIER 1: LOW-RISE (2-3 st, 8-14 m) */
 if(F.kind==='fluted_drum'){
  const r0=F.r,fl=F.flutes,seN=F.seN;
  const rAt=(th,y)=>r0*se(th,seN)*(1+.065*Math.pow(.5+.5*Math.cos(th*fl),2))*(1-.10*(y/F.shaftH));
  shellGeos.push(gridSurface((u,v)=>{
   const th=u*TAU,top=Math.max(3.2,cutY+jagFn(u,drawSeed)),y=v*top,rr=rAt(th,y);
   return[rr*Math.cos(th),y,rr*Math.sin(th)];
  },56,16,{uS:r0*2,vS:F.shaftH/4,hole:(u,v)=>{
   const th=u*TAU,y=v*cutY,rr=rAt(th,y),x=rr*Math.cos(th),z=rr*Math.sin(th);
   return(core&&ancmPortalCut(x,y,z,pCx,pZf,pHw,pHh))||!!(hPred&&hPred(u,y));
  }}));
  if(!broken)shellGeos.push(gridSurface((u,v)=>{const th=u*TAU,rr=rAt(th,F.shaftH)*v;return[rr*Math.cos(th),F.shaftH,rr*Math.sin(th)];},40,2,{uS:r0,vS:r0}));
  kput(col.ringItem,[0,Math.min(cutY,F.shaftH)-.22,0],qEuler(Math.PI/2,0,0),[r0*.96,r0*.96,2.2],col.trimC);
  const nw=Math.max(6,fl);
  for(let s=0;s<F.storeys;s++){
   const wy=s*F.fh+1.85;if(wy>cutY-.6)continue;
   for(let k=0;k<nw;k++){
    const th=(k+.5)/nw*TAU,rr=rAt(th,wy)+.08,wx=rr*Math.cos(th),wz=rr*Math.sin(th);
    if(s===0&&ancmPortalCut(wx,wy,wz,pCx,pZf,pHw+.8,pHh+.6))continue;
    ancmPutWin(H,col,wx,wy,wz,Math.cos(th),Math.sin(th),.95,1.25,s*17+k);
   }
  }
  ancmAddCrown(H,col,shellGeos,trimGeos,G,0,F.shaftH,0,r0*.88,F.crownH);
  dressR=r0*.92;
 }

 else if(F.kind==='parabolic_vault'){
  const W=F.W,D=F.D,Hh=F.height,nr=F.ribs;
  for(let i=0;i<=nr;i++){
   const lz=(i/nr-.5)*D;
   if(broken&&i===nr&&mode==='ruined')continue;
   const rg=adUV(arcShape(W+.35,Hh+.22,W*.055,.46));
   rg.translate(0,0,lz);trimGeos.push(rg);
  }
  shellGeos.push(gridSurface((u,v)=>{
   const lx=(u-.5)*(W-.25),lz=(v-.5)*D,y=(Hh-.2)*(1-Math.pow(2*lx/(W-.25),2));
   return[lx,Math.min(y,cutY+1.6+jagFn(u,drawSeed)),lz];
  },28,12,{uS:W/2,vS:D/3,hole:(u,v)=>{
   const lx=(u-.5)*(W-.25),lz=(v-.5)*D,y=(Hh-.2)*(1-Math.pow(2*lx/(W-.25),2));
   return(mode==='intact'&&Math.abs(u-.5)<.06)||(core&&ancmPortalCut(lx,y,lz,pCx,pZf,pHw,pHh))||!!(hPred&&hPred(u,y));
  }}));
  for(const sz of[-1,1]){
   const dw=sz>0?Math.max(2.6,pHw*2.1):W*.34,dh=sz>0?Math.max(3.3,pHh+.2):Hh*.52;
   const eg=adUV(paraFill(W-.3,Hh-.22,dw,dh));eg.translate(0,0,sz*D/2);shellGeos.push(eg);
   if(sz<0&&mode!=='ruined'){
    const gg=paraFill(dw,dh,0,0);mesh(gg,col.glassMat,G,0,0,sz*D/2-.04);
   }
   for(let k=-2;k<=2;k++){
    if(sz>0&&Math.abs(k)<=1)continue;
    kput(col.mullItem,[k*W*.17,Hh*.28,sz*D/2],null,[.38,Hh*.5*(1-Math.pow(k/2.8,2)),.38],col.trimC);
   }
  }
  if(mode==='intact'){
   for(let i=0;i<3;i++)kput('strip',[0,Hh-.45,(i-1)*D*.3],null,[W*.42,1,1],CYAN);
  }
  dressR=Math.min(W,D)*.42;
 }

 else if(F.kind==='piloti_bridge'){
  const W=F.W,D=F.D,yL=F.legH,tH=F.tubeH;
  const sec=[[-D*.46,0],[D*.46,0],[D*.52,tH*.45],[D*.42,tH],[-D*.42,tH],[-D*.52,tH*.48]];
  for(let e=0;e<6;e++){
   const a=sec[e],b=sec[(e+1)%6];
   shellGeos.push(gridSurface((u,v)=>{
    const lx=(u-.5)*W,y=yL+lerp(a[1],b[1],v),lz=lerp(a[0],b[0],v);
    return[lx,Math.min(y,yL+tH*(mode==='ruined'&&u>.78?.55:1)),lz];
   },20,4,{uS:W/6,vS:1,hole:(u,v)=>!!(hPred&&hPred(u+e*.13,yL+v*tH))}));
  }
  /* End frames & splayed trapezoid wall-legs */
  for(const sx of[-1,1]){
   const sh=adShape(sec.map(p=>[-p[0],p[1]]));
   sh.holes.push(adShape(sec.map(p=>[-p[0]*.84,p[1]*.82+.28])));
   const fg=adUV(new THREE.ExtrudeGeometry(sh,{depth:.45,bevelEnabled:false}));
   fg.rotateY(Math.PI/2);fg.translate(sx*W/2-(sx>0?.45:0),yL,0);trimGeos.push(fg);
   if(mode!=='ruined'||sx<0){
    const gg=new THREE.ShapeGeometry(adShape(sec.map(p=>[-p[0]*.83,p[1]*.82+.28])));
    gg.rotateY(Math.PI/2);mesh(gg,col.glassMat,G,sx*(W/2-.24),yL,0);
   }
   const lx0=sx*(W*.34),lx1=sx*(W*.46);
   const pts=[[lx0,0],[lx1,0],[sx*(W*.38),yL],[sx*(W*.28),yL]];
   adExtZ(trimGeos,sx<0?pts.slice().reverse():pts,-D*.38,D*.38);
  }
  const nb=Math.max(4,Math.round(W/2.4));
  for(let i=1;i<nb;i++){
   const wx=(i/nb-.5)*W;
   ancmPutWin(H,col,wx,yL+tH*.52,D*.49,0,1,1.35,1.15,i);
  }
  dressR=Math.min(W,D)*.42;
 }

 else if(F.kind==='undulant_villa'){
  const A=F.W*.5,B=F.D*.5,wav=(th,f)=>f<=0?0:.32*Math.sin(th*5+f*1.6)+.14*Math.sin(th*9+f);
  const plan=(th,off)=>{const s=se(th,2.8)*(1+.04*Math.cos(5*th+.5)),x=A*s*Math.cos(th),z=B*s*Math.sin(th),L=Math.hypot(x,z)||1;return[x+x/L*off,z+z/L*off];};
  const bulge=(th,y)=>{let b=0;for(let f=1;f<=F.storeys;f++){const t=(y-(f*F.fh-.2+wav(th,f)))/.65;b+=.48*Math.exp(-t*t);}return b;};
  shellGeos.push(gridSurface((u,v)=>{
   const th=u*TAU,top=Math.max(3.2,cutY+jagFn(u,drawSeed)),y=v*top,p=plan(th,bulge(th,y));
   return[p[0],y,p[1]];
  },64,20,{uS:A*2,vS:F.shaftH/4,hole:(u,v)=>{
   const th=u*TAU,y=v*cutY,p=plan(th,0);
   return(core&&ancmPortalCut(p[0],y,p[1],pCx,pZf,pHw,pHh))||!!(hPred&&hPred(u,y));
  }}));
  if(!broken){
   shellGeos.push(gridSurface((u,v)=>{
    const th=u*TAU,p=plan(th,.2*(1-v)),k=1-.96*Math.pow(v,1.1);
    return[p[0]*k,F.shaftH+F.crownH*.78*Math.sin(v*Math.PI/2),p[1]*k];
   },56,6,{uS:A*1.5,vS:2}));
  }
  const nw=12;
  for(let f=0;f<F.storeys;f++){
   for(let i=0;i<nw;i++){
    const th=(i+.5)/nw*TAU,wy=f*F.fh+wav(th,f)+1.75;if(wy>cutY-.5)continue;
    const p=plan(th,.12);
    if(f===0&&ancmPortalCut(p[0],wy,p[1],pCx,pZf,pHw+.8,pHh+.6))continue;
    ancmPutWin(H,col,p[0],wy,p[1],Math.cos(th),Math.sin(th),1.05,1.3,f*19+i);
   }
  }
  ancmAddCrown(H,col,shellGeos,trimGeos,G,0,F.shaftH+F.crownH*.55,0,Math.min(A,B)*.65,F.crownH*.75);
  dressR=Math.min(A,B)*.86;
 }

 else if(F.kind==='saffron_pod_shell'){
  /* Main frustum pod + linked satellite pod + radial saffron blade fins */
  const cxM=-F.satR*.45,cxS=F.mainR*.88+F.satR*.55,rM=F.mainR,rS=F.satR;
  const rFnM=y=>rM*(1-.26*(y/F.shaftH));
  shellGeos.push(gridSurface((u,v)=>{
   const th=u*TAU,top=Math.max(3.2,cutY+jagFn(u,drawSeed)),y=v*top,rr=rFnM(y);
   return[cxM+rr*Math.cos(th),y,rr*Math.sin(th)];
  },48,14,{uS:rM*2,vS:F.shaftH/4,hole:(u,v)=>{
   const th=u*TAU,y=v*cutY,rr=rFnM(y),x=cxM+rr*Math.cos(th),z=rr*Math.sin(th);
   return(core&&ancmPortalCut(x,y,z,pCx,pZf,pHw,pHh))||!!(hPred&&hPred(u,y));
  }}));
  const satH=Math.min(cutY,F.shaftH*.74);
  const satG=lathe({rFn:y=>rS*(1-.28*(y/satH)),H:satH,nu:32,nv:8});
  satG.translate(cxS,0,0);shellGeos.push(satG);
  vBeam([cxM+rM*.6,3.1,0],[cxS-rS*.5,3.1,0],1.55,col.saffronC,'vPlaster');

  /* Radial saffron fins around main pod */
  for(let k=0;k<F.fins;k++){
   const th=k/F.fins*TAU+.22;
   if(Math.sin(th)>.72&&Math.abs(Math.cos(th))<.45)continue; /* keep +z portal clear */
   const fh=Math.min(cutY,F.shaftH*.94),rm=rFnM(fh*.5)+.28;
   const fg=adUV(new THREE.BoxGeometry(.22,fh,.75));
   fg.rotateY(-th+Math.PI/2);fg.translate(cxM+Math.cos(th)*rm,fh/2,Math.sin(th)*rm);
   trimGeos.push(fg);
  }
  for(let s=0;s<F.storeys;s++){
   const wy=s*F.fh+1.8;if(wy>cutY-.5)continue;
   for(let k=0;k<8;k++){
    const th=(k+.5)/8*TAU,rr=rFnM(wy)+.08,wx=cxM+rr*Math.cos(th),wz=rr*Math.sin(th);
    if(s===0&&ancmPortalCut(wx,wy,wz,pCx,pZf,pHw+.8,pHh+.6))continue;
    ancmPutWin(H,col,wx,wy,wz,Math.cos(th),Math.sin(th),.85,1.2,s*13+k);
   }
  }
  ancmAddCrown(H,col,shellGeos,trimGeos,G,cxM,Math.min(cutY,F.shaftH),0,rFnM(F.shaftH),F.crownH);
  dressCx=cxM;dressR=rM*.88;
 }

 /* ================================================================ TIER 2: MID-RISE (4-8 st, 16-32 m) */
 else if(F.kind==='lobed_shaft'){
  const r0=F.r0,lb=F.lobes,tp=F.taper;
  const rAt=(th,y)=>r0*(1-tp*(y/F.shaftH))*(1+.09*Math.pow(.5+.5*Math.cos(th*lb),1.8));
  shellGeos.push(gridSurface((u,v)=>{
   const th=u*TAU,top=Math.max(5,cutY+jagFn(u,drawSeed)),y=v*top,rr=rAt(th,y);
   return[rr*Math.cos(th),y,rr*Math.sin(th)];
  },64,28,{uS:r0*2,vS:F.shaftH/6,hole:(u,v)=>{
   const th=u*TAU,y=v*cutY,rr=rAt(th,y),x=rr*Math.cos(th),z=rr*Math.sin(th);
   return(core&&ancmPortalCut(x,y,z,pCx,pZf,pHw,pHh))||!!(hPred&&hPred(u,y));
  }}));
  if(!broken)shellGeos.push(gridSurface((u,v)=>{const th=u*TAU,rr=rAt(th,F.shaftH)*v;return[rr*Math.cos(th),F.shaftH,rr*Math.sin(th)];},44,2,{uS:r0,vS:r0}));
  for(let s=2;s<=F.storeys;s+=2){
   const ry=s*F.fh;if(ry>cutY-.4)continue;
   const rr=r0*(1-tp*(ry/F.shaftH))*1.04;
   kput(col.ringItem,[0,ry,0],qEuler(Math.PI/2,0,0),[rr,rr,2.2],col.trimC);
  }
  const nw=Math.max(8,lb*2);
  for(let s=0;s<F.storeys;s++){
   const wy=s*F.fh+1.85;if(wy>cutY-.6)continue;
   for(let k=0;k<nw;k++){
    const th=(k+.5)/nw*TAU,rr=rAt(th,wy)+.08,wx=rr*Math.cos(th),wz=rr*Math.sin(th);
    if(s===0&&ancmPortalCut(wx,wy,wz,pCx,pZf,pHw+.9,pHh+.6))continue;
    ancmPutWin(H,col,wx,wy,wz,Math.cos(th),Math.sin(th),1.05,1.45,s*23+k);
   }
  }
  ancmAddCrown(H,col,shellGeos,trimGeos,G,0,F.shaftH,0,r0*(1-tp),F.crownH);
  dressR=r0*(1-tp*.8)*.92;
 }

 else if(F.kind==='sharkfin_arc'){
  const W=F.W,sD=F.slabD,sag=F.arcSag,NB=F.bays;
  const zOff=u=>-sag*4*u*(1-u);
  /* Front & rear curved slab faces + end walls */
  for(const side of[1,-1]){
   const zBase=side*(sD*.5);
   shellGeos.push(gridSurface((u,v)=>{
    const lx=(u-.5)*W,top=Math.max(5,cutY+jagFn(u,drawSeed)),y=v*top,lz=zBase+zOff(u);
    return[lx,y,lz];
   },NB*6,F.storeys*3,{uS:W/6,vS:F.shaftH/6,hole:(u,v)=>{
    const lx=(u-.5)*W,y=v*cutY,lz=zBase+zOff(u);
    return(side>0&&core&&ancmPortalCut(lx,y,lz,pCx,pZf,pHw,pHh))||!!(hPred&&hPred(u,y));
   }}));
  }
  for(const sx of[-1,1]){
   const uE=sx<0?0:1;
   shellGeos.push(gridSurface((u,v)=>{
    const lz=(u-.5)*sD+zOff(uE),y=v*Math.max(5,cutY+jagFn(uE,drawSeed));
    return[sx*W*.5,y,lz];
   },6,F.storeys*2,{uS:sD/6,vS:F.shaftH/6}));
  }
  if(!broken){
   shellGeos.push(gridSurface((u,v)=>[(u-.5)*W,F.shaftH,(v-.5)*sD+zOff(u)],NB*3,3,{uS:W/6,vS:sD/6}));
  }
  /* Full-height tapering shark-fin blades + warm-soffit balcony trays */
  const HT=broken?cutY+1.6:F.height;
  for(let i=0;i<=NB;i++){
   const u=i/NB,lx=(u-.5)*W,lz=sD*.5+zOff(u);
   const pts=[[0,0]];
   for(let k=0;k<=10;k++){const y=HT*k/10;pts.push([.45+2.1*Math.pow(1-y/HT,1.4)+.85*Math.pow(y/HT,3),y]);}
   pts.push([0,HT]);
   const fg=adUV(new THREE.ExtrudeGeometry(adShape(pts),{depth:.32,bevelEnabled:false,curveSegments:2}));
   fg.rotateY(-Math.PI/2);fg.translate(lx+.16,0,lz);
   trimGeos.push(fg);
  }
  const bw=W/NB-.42;
  for(let b=0;b<NB;b++){
   const u=(b+.5)/NB,bx=(u-.5)*W,bz=sD*.5+zOff(u);
   for(let f=1;f<F.storeys;f++){
    const by=f*F.fh;if(by>cutY-.3)continue;
    vB('vPlaster',bx,by-.16,bz+.85,bw,.20,1.65,0,col.accC);
    vB('vPlaster',bx,by+.04,bz+1.60,bw,.78,.14,0,col.shellC);
    ancmPutWin(H,col,bx,by+1.55,bz+.06,0,1,Math.min(1.8,bw*.68),1.45,b*17+f);
   }
  }
  dressR=Math.min(W,sD)*.42;
 }

 else if(F.kind==='brut_frustum'){
  const r0=F.r0,N=F.sides,bt=F.batter;
  const polyR=(th,y)=>{
   const sec=TAU/N,f=((th%sec)+sec)%sec-sec/2;
   return r0*(1-bt*(y/F.shaftH))*Math.cos(sec/2)/Math.cos(f);
  };
  shellGeos.push(gridSurface((u,v)=>{
   const th=u*TAU,top=Math.max(5,cutY+jagFn(u,drawSeed)),y=v*top,rr=polyR(th,y);
   return[rr*Math.cos(th),y,rr*Math.sin(th)];
  },N*8,24,{uS:r0*2,vS:F.shaftH/6,hole:(u,v)=>{
   const th=u*TAU,y=v*cutY,rr=polyR(th,y),x=rr*Math.cos(th),z=rr*Math.sin(th);
   return(core&&ancmPortalCut(x,y,z,pCx,pZf,pHw,pHh))||!!(hPred&&hPred(u,y));
  }}));
  if(!broken)shellGeos.push(gridSurface((u,v)=>{const th=u*TAU,rr=polyR(th,F.shaftH)*v;return[rr*Math.cos(th),F.shaftH,rr*Math.sin(th)];},N*4,2,{uS:r0,vS:r0}));
  /* External battered buttress ribs on polygon corners */
  for(let k=0;k<N;k++){
   const th=k/N*TAU+Math.PI/N,topB=Math.min(cutY,F.shaftH);
   const rB0=r0+.45,rB1=r0*(1-bt*(topB/F.shaftH))+.25;
   rbeam(col.strutItem,[Math.cos(th)*rB0,0,Math.sin(th)*rB0],[Math.cos(th)*rB1,topB,Math.sin(th)*rB1],.62,.78,col.trimC);
  }
  for(let s=0;s<F.storeys;s++){
   const wy=s*F.fh+1.85;if(wy>cutY-.6)continue;
   for(let k=0;k<N;k++){
    const th=k/N*TAU,rr=polyR(th,wy)+.06,wx=rr*Math.cos(th),wz=rr*Math.sin(th);
    if(s===0&&ancmPortalCut(wx,wy,wz,pCx,pZf,pHw+.9,pHh+.6))continue;
    ancmPutWin(H,col,wx,wy,wz,Math.cos(th),Math.sin(th),1.25,1.55,s*11+k);
   }
  }
  ancmAddCrown(H,col,shellGeos,trimGeos,G,0,F.shaftH,0,r0*(1-bt)*.9,F.crownH);
  dressR=r0*(1-bt*.8)*.88;
 }

 else if(F.kind==='stepped_trays'){
  const sr=F.stemR,tr0=F.trayR,nt=F.trayCount;
  /* Central fluted stem */
  shellGeos.push(gridSurface((u,v)=>{
   const th=u*TAU,top=Math.max(5,cutY+jagFn(u,drawSeed)),y=v*top;
   const rr=sr*(1+.06*Math.cos(th*10))*(1-.08*(y/F.shaftH));
   return[rr*Math.cos(th),y,rr*Math.sin(th)];
  },48,22,{uS:sr*2,vS:F.shaftH/6,hole:(u,v)=>{
   const th=u*TAU,y=v*cutY,x=sr*Math.cos(th),z=sr*Math.sin(th);
   return(core&&ancmPortalCut(x,y,z,pCx,pZf,pHw,pHh))||!!(hPred&&hPred(u,y));
  }}));
  /* Cantilevered planted garden trays */
  for(let k=0;k<nt;k++){
   const ty=F.fh*(1+Math.round(k*(F.storeys-1)/nt));
   if(ty>cutY-.4)continue;
   const tr=tr0*(1-.09*k),ox=(k%2===0?1:-1)*.45;
   trimGeos.push(gridSurface((u,v)=>{const th=u*TAU,rr=lerp(sr*.85,tr,v);return[ox+rr*Math.cos(th),ty,rr*Math.sin(th)];},40,2,{uS:tr,vS:2}));
   trimGeos.push(gridSurface((u,v)=>{const th=u*TAU;return[ox+tr*Math.cos(th),ty-.35+v*.95,tr*Math.sin(th)];},44,1,{uS:tr*2,vS:.4}));
   lawnGeos.push(gridSurface((u,v)=>{const th=u*TAU,rr=lerp(sr+.35,tr-.35,v);return[ox+rr*Math.cos(th),ty+.08,rr*Math.sin(th)];},36,1,{uS:4,vS:1}));
   for(let j=0;j<5;j++){
    const a=j/5*TAU+k*.7,rr=lerp(sr+.6,tr-.6,.55);
    kput('leafCard',[ox+Math.cos(a)*rr,ty+.65,Math.sin(a)*rr],null,[.85,.75,.85],null);
   }
   if(mode==='intact')stripRing(ox,ty-.28,0,tr+.08,0,18);
  }
  for(let s=0;s<F.storeys;s++){
   const wy=s*F.fh+1.8;if(wy>cutY-.6)continue;
   for(let k=0;k<8;k++){
    const th=(k+.5)/8*TAU,wx=(sr+.08)*Math.cos(th),wz=(sr+.08)*Math.sin(th);
    if(s===0&&ancmPortalCut(wx,wy,wz,pCx,pZf,pHw+.8,pHh+.6))continue;
    ancmPutWin(H,col,wx,wy,wz,Math.cos(th),Math.sin(th),1.0,1.35,s*13+k);
   }
  }
  ancmAddCrown(H,col,shellGeos,trimGeos,G,0,F.shaftH,0,sr*.9,F.crownH);
  dressR=sr*.92;
 }

 /* ================================================================ TIER 3: SMALL SKYSCRAPER (9-18 st, 34-68 m) */
 else if(F.kind==='telescoping_setback'){
  const nT=F.tiers,fl=F.flutes;
  let yBase=0,rCur=F.r0;
  for(let t=0;t<nT;t++){
   const collarH=t<nT-1?2.1:0;
   const segH=(F.shaftH-(nT-1)*2.1)/nT;
   if(yBase<cutY){
    const topSeg=Math.min(yBase+segH,cutY);
    const rThis=rCur;
    shellGeos.push(gridSurface((u,v)=>{
     const th=u*TAU,top=Math.max(yBase+.8,Math.min(yBase+segH,cutY+jagFn(u,drawSeed+t*7))),y=lerp(yBase,top,v);
     const rr=rThis*(1-.07*v)*(1+.07*Math.pow(.5+.5*Math.cos(th*fl),2));
     return[rr*Math.cos(th),y,rr*Math.sin(th)];
    },60,18,{uS:rThis*2,vS:segH/5,hole:(u,v)=>{
     const th=u*TAU,y=lerp(yBase,topSeg,v),x=rThis*Math.cos(th),z=rThis*Math.sin(th);
     return(t===0&&core&&ancmPortalCut(x,y,z,pCx,pZf,pHw,pHh))||!!(hPred&&hPred(u,y));
    }}));
    kput(col.ringItem,[0,topSeg-.18,0],qEuler(Math.PI/2,0,0),[rThis*.96,rThis*.96,2.4],col.trimC);
    /* Windows on this drum tier */
    const nw=Math.max(8,fl);
    for(let wy=yBase+1.9;wy<topSeg-1.0;wy+=F.fh){
     for(let k=0;k<nw;k++){
      const th=(k+.5)/nw*TAU,rr=rThis*.97+.08,wx=rr*Math.cos(th),wz=rr*Math.sin(th);
      if(wy<4.2&&ancmPortalCut(wx,wy,wz,pCx,pZf,pHw+.9,pHh+.6))continue;
      ancmPutWin(H,col,wx,wy,wz,Math.cos(th),Math.sin(th),1.05,1.5,Math.round(wy)*7+k);
     }
    }
    /* Recessed glazed mullion collar between stepped drums */
    if(collarH>0&&yBase+segH+collarH<cutY){
     const rc=rThis*.78,yc=yBase+segH;
     if(mode!=='ruined')mesh(lathe({rFn:()=>rc,H:collarH,nu:36,nv:2}),col.glassMat,G,0,yc,0);
     ancmMullions(0,yc,0,rc+.06,collarH,14,mode==='intact'?0:1);
     if(mode==='intact')stripRing(0,yc+collarH*.5,0,rc*.92,0,14);
    }
   }
   yBase+=segH+collarH;
   rCur*=.74;
  }
  /* the top drum's roof deck, as the other forms close theirs (the rooftop dress stands on it) */
  if(!broken){const rT=rCur/.74*.93;shellGeos.push(gridSurface((u,v)=>{const th=u*TAU,rr=rT*v;return[rr*Math.cos(th),F.shaftH,rr*Math.sin(th)];},40,2,{uS:rT,vS:rT}));}
  ancmAddCrown(H,col,shellGeos,trimGeos,G,0,F.shaftH,0,rCur/.74*.9,F.crownH);
  dressR=rCur/.74*.88;
 }

 else if(F.kind==='ribbed_canopy_spire'){
  const cr=F.coreR,rr0=F.ribR,nR=F.ribCount,nS=F.saucerCount;
  /* Central fluted core */
  shellGeos.push(gridSurface((u,v)=>{
   const th=u*TAU,top=Math.max(6,cutY+jagFn(u,drawSeed)),y=v*top;
   const r=cr*(1-.14*(y/F.shaftH))*(1+.06*Math.cos(th*10));
   return[r*Math.cos(th),y,r*Math.sin(th)];
  },52,32,{uS:cr*2,vS:F.shaftH/6,hole:(u,v)=>{
   const th=u*TAU,y=v*cutY,x=cr*Math.cos(th),z=cr*Math.sin(th);
   return(core&&ancmPortalCut(x,y,z,pCx,pZf,pHw,pHh))||!!(hPred&&hPred(u,y));
  }}));

  /* Outer twisting structural ribs rising from root pads */
  for(let i=0;i<nR;i++){
   const a0=i/nR*TAU+.38,pts=[];
   const topRib=broken&&i%2===1?cutY*.88:Math.min(cutY+1.5,F.shaftH);
   for(let k=0;k<=18;k++){
    const t=k/18,y=t*topRib,a=a0+.46*t;
    const rad=lerp(rr0+1.4,cr+1.3,Math.pow(t,.65))+.8*Math.sin(t*Math.PI);
    pts.push([rad*Math.cos(a),y,rad*Math.sin(a)]);
   }
   trimGeos.push(ancmSweep(pts,v=>.55+.52*Math.pow(1-v,2),8));
   kput(col.worn?'boxCR':'boxC',[pts[0][0],.45,pts[0][2]],qEuler(0,-a0,0),[2.4,.9,1.8],null);
  }

  /* Alternating planted terrace saucers up the spire */
  const nPlates=nS+2;
  for(let k=0;k<nPlates;k++){
   const py=F.fh*(2+Math.round(k*(F.storeys-3)/Math.max(1,nPlates-1)));
   if(py>cutY-.8)continue;
   const isSaucer=k>=nPlates-nS;
   const pr=isSaucer?rr0*(.96-.06*(k-(nPlates-nS))):rr0*.82;
   const ox=isSaucer?Math.cos(k*2.1)*1.1:0,oz=isSaucer?Math.sin(k*2.1)*1.1:0;
   trimGeos.push(gridSurface((u,v)=>{const th=u*TAU,r=v*pr;return[ox+r*Math.cos(th),py-1.3*(1-v*v),oz+r*Math.sin(th)];},44,4,{uS:pr*2,vS:pr/4}));
   trimGeos.push(gridSurface((u,v)=>{const th=u*TAU;return[ox+pr*Math.cos(th),py-.2+v*.9,oz+pr*Math.sin(th)];},48,1,{uS:pr*2,vS:.4}));
   lawnGeos.push(gridSurface((u,v)=>{const th=u*TAU,r=lerp(cr*.95,pr-.4,v);return[ox+r*Math.cos(th),py+.1,oz+r*Math.sin(th)];},40,2,{uS:4,vS:2}));
   for(let j=0;j<6;j++){
    const a=j/6*TAU+k*.9,r=lerp(cr+.8,pr-.8,.55);
    kput('leafCard',[ox+Math.cos(a)*r,py+.75,oz+Math.sin(a)*r],null,[1.0,.9,1.0],null);
   }
   if(mode==='intact')stripRing(ox,py-.45,oz,pr+.08,0,22);
  }

  for(let s=0;s<F.storeys;s++){
   const wy=s*F.fh+1.85;if(wy>cutY-.6)continue;
   for(let k=0;k<10;k++){
    const th=(k+.5)/10*TAU,r=cr*(1-.14*(wy/F.shaftH))+.08,wx=r*Math.cos(th),wz=r*Math.sin(th);
    if(s===0&&ancmPortalCut(wx,wy,wz,pCx,pZf,pHw+.9,pHh+.6))continue;
    ancmPutWin(H,col,wx,wy,wz,Math.cos(th),Math.sin(th),1.05,1.5,s*17+k);
   }
  }
  /* the core's roof deck (the rooftop dress stands on it) */
  if(!broken){const rT=cr*.86*.94;shellGeos.push(gridSurface((u,v)=>{const th=u*TAU,rr=rT*v;return[rr*Math.cos(th),F.shaftH,rr*Math.sin(th)];},40,2,{uS:rT,vS:rT}));}
  ancmAddCrown(H,col,shellGeos,trimGeos,G,0,F.shaftH,0,cr*.86,F.crownH);
  dressR=cr*.9;
 }

 else if(F.kind==='undulant_flatiron'){
  /* Filleted acute triangular wedge with out-of-phase waving balcony lips on every storey */
  const hw=F.W*.46,hd=F.D*.46;
  const C=[[0,hd],[-hw,-hd*.85],[hw,-hd*.85]],RAD=[2.2,2.8,2.8],pts=[];
  for(let i=0;i<3;i++){
   const A=C[(i+2)%3],B=C[i],D=C[(i+1)%3];
   const nv=v=>{const L=Math.hypot(v[0],v[1])||1;return[v[0]/L,v[1]/L];};
   const u1=nv([A[0]-B[0],A[1]-B[1]]),u2=nv([D[0]-B[0],D[1]-B[1]]);
   const ph=Math.acos(clamp(u1[0]*u2[0]+u1[1]*u2[1],-.99,.99))/2,r=RAD[i];
   const bi=nv([u1[0]+u2[0],u1[1]+u2[1]]),O=[B[0]+bi[0]*r/Math.sin(ph),B[1]+bi[1]*r/Math.sin(ph)];
   const t=r/Math.tan(ph),T1=[B[0]+u1[0]*t,B[1]+u1[1]*t],T2=[B[0]+u2[0]*t,B[1]+u2[1]*t];
   let a1=Math.atan2(T1[1]-O[1],T1[0]-O[0]),a2=Math.atan2(T2[1]-O[1],T2[0]-O[0]);
   while(a2<a1)a2+=TAU;if(a2-a1>Math.PI)a2-=TAU;
   for(let k=0;k<=10;k++){const a=lerp(a1,a2,k/10);pts.push([O[0]+r*Math.cos(a),O[1]+r*Math.sin(a)]);}
  }
  const cum=[0];
  for(let i=1;i<=pts.length;i++){
   const a=pts[i-1],b=pts[i%pts.length];
   cum.push(cum[i-1]+Math.hypot(b[0]-a[0],b[1]-a[1]));
  }
  const LP=cum[pts.length];
  const atU=u=>{
   const L=((u%1)+1)%1*LP;let i=0;while(i<pts.length-1&&cum[i+1]<L)i++;
   const seg=Math.max(1e-4,cum[i+1]-cum[i]),t=(L-cum[i])/seg,a=pts[i],b=pts[(i+1)%pts.length];
   const tx=(b[0]-a[0])/seg,tz=(b[1]-a[1])/seg;
   return{x:lerp(a[0],b[0],t),z:lerp(a[1],b[1],t),nx:-tz,nz:tx,tx,tz};
  };
  const NP=84,PS=[];for(let i=0;i<=NP;i++)PS.push(atU(i/NP));
  const P=u=>PS[Math.min(NP,Math.max(0,Math.round(((u%1)+1)%1*NP)))];
  const wallSw=(u,y)=>.35*Math.sin(u*LP/7*TAU+y*.14);
  const lipOut=(u,f)=>.55+.48*Math.sin(u*LP/9*TAU+f*.85)+.24*Math.sin(u*LP/4.5*TAU-f*1.3);

  shellGeos.push(gridSurface((u,v)=>{
   const p=P(u),top=Math.max(6,cutY+jagFn(u,drawSeed)),y=v*top,w=wallSw(u,y);
   return[p.x+p.nx*w,y,p.z+p.nz*w];
  },NP,36,{uS:LP/8,vS:F.shaftH/8,hole:(u,v)=>{
   const p=P(u),y=v*cutY;
   return(core&&ancmPortalCut(p.x,y,p.z,pCx,pZf,pHw+.4,pHh))||!!(hPred&&hPred(u,y));
  }}));
  if(!broken){
   shellGeos.push(gridSurface((u,v)=>{const p=P(u);return[p.x*v,F.shaftH,-hd*.2*(1-v)+p.z*v];},NP,2,{uS:LP/8,vS:4}));
  }
  /* Out-of-phase waving floor balcony lips & windows */
  for(let f=1;f<F.storeys;f++){
   const y=f*F.fh;if(y>cutY-.5)continue;
   trimGeos.push(gridSurface((u,v)=>{
    const p=P(u),e=wallSw(u,y)+lipOut(u,f);
    return[p.x+p.nx*e,y-.28+v*.52,p.z+p.nz*e];
   },NP,1,{uS:LP/8,vS:.3}));
   trimGeos.push(gridSurface((u,v)=>{
    const p=P(u),e=lerp(wallSw(u,y),wallSw(u,y)+lipOut(u,f),v);
    return[p.x+p.nx*e,y+.24,p.z+p.nz*e];
   },NP,1,{uS:LP/8,vS:.4}));
   for(let i=0;i<NP;i+=6){
    const u=(i+(f%2)*3)/NP,p=P(u),wy=y+1.75;if(wy>cutY-.6)continue;
    const w=wallSw(u,wy)+.12;
    ancmPutWin(H,col,p.x+p.nx*w,wy,p.z+p.nz*w,p.nx,p.nz,1.15,1.55,f*19+i);
   }
  }
  ancmAddCrown(H,col,shellGeos,trimGeos,G,0,F.shaftH,-hd*.18,Math.min(hw,hd)*.75,F.crownH);
  dressCz=-hd*.18;dressR=Math.min(hw,hd)*.72;
 }

 else if(F.kind==='room_column_cluster'){
  const nD=F.drumCount,rD=F.diam*.5,sp=F.spread;
  const offs=nD===2?[[-sp*.65,-sp*.25,1],[sp*.65,sp*.25,.82]]:
   nD===3?[[0,sp*.45,1],[-sp*.78,-sp*.42,.84],[sp*.78,-sp*.42,.72]]:
   [[0,sp*.45,1],[-sp*.82,0,.86],[sp*.82,0,.76],[0,-sp*.55,.66]];

  offs.forEach((o,idx)=>{
   const dx=o[0],dz=o[1],hFull=F.shaftH*o[2],hTop=Math.min(hFull,cutY+(idx?1.2:0));
   shellGeos.push(gridSurface((u,v)=>{
    const th=u*TAU,top=Math.max(6,hTop+jagFn(u,drawSeed+idx*11)),y=v*top;
    const rr=rD*(1-.06*(y/hFull))*(1+.065*Math.cos(th*8));
    return[dx+rr*Math.cos(th),y,dz+rr*Math.sin(th)];
   },40,24,{uS:rD*2,vS:hFull/6,hole:(u,v)=>{
    const th=u*TAU,y=v*hTop,x=dx+rD*Math.cos(th),z=dz+rD*Math.sin(th);
    return(idx===0&&core&&ancmPortalCut(x,y,z,pCx,pZf,pHw,pHh))||!!(hPred&&hPred(u,y));
   }}));
   kput(col.ringItem,[dx,hTop-.2,dz],qEuler(Math.PI/2,0,0),[rD*.98,rD*.98,1.8],col.trimC);
   for(let wy=1.9;wy<hTop-1.0;wy+=F.fh){
    for(let k=0;k<6;k++){
     const th=(k+.5)/6*TAU,wx=dx+(rD+.08)*Math.cos(th),wz=dz+(rD+.08)*Math.sin(th);
     if(idx===0&&wy<4.0&&ancmPortalCut(wx,wy,wz,pCx,pZf,pHw+.8,pHh+.6))continue;
     ancmPutWin(H,col,wx,wy,wz,Math.cos(th),Math.sin(th),.92,1.45,idx*31+Math.round(wy)*5+k);
    }
   }
   if(!broken)ancmAddCrown(H,col,shellGeos,trimGeos,G,dx,hFull,dz,rD*.92,F.crownH*(idx===0?1:.68));
  });
  /* Covered skybridges linking the residential columns */
  for(let i=1;i<offs.length;i++){
   const A=offs[0],B=offs[i],maxB=Math.min(A[2],B[2])*F.shaftH;
   for(const frac of[.38,.72]){
    const by=maxB*frac;if(by>cutY-1.2)continue;
    vBeam([A[0],by,A[1]],[B[0],by,B[1]],1.65,col.trimC,'vPlaster');
    if(mode==='intact')rbeam('strip',[A[0],by-.92,A[1]],[B[0],by-.92,B[1]],.18,.18,CYAN);
   }
  }
  dressCx=offs[0][0];dressCz=offs[0][1];dressR=rD*.95;
 }

 else{
  /* ---- mini_tripod_tower: 3 splayed legs over an open plaza court + hanging mini-tripodMarket ---- */
  const legs=[Math.PI/6,5*Math.PI/6,3*Math.PI/2]; /* leaves +z (Math.PI/2) wide open for street portal! */
  const lfR=F.legFootR,shR=F.shaftR,jY=F.joinY;
  for(let k=0;k<3;k++){
   const th=legs[k],pts=[];
   for(let j=0;j<=12;j++){
    const t=j/12,y=t*(jY+1.6),rr=lerp(lfR,shR*.52,Math.pow(t,.82));
    pts.push([Math.cos(th)*rr,y,Math.sin(th)*rr]);
   }
   trimGeos.push(ancmSweep(pts,v=>1.35-.38*v,10));
   kput(col.worn?'boxCR':'boxC',[pts[0][0],.42,pts[0][2]],qEuler(0,-th,0),[2.8,.84,2.4],null);
  }
  /* Collector collar slab at joinY + upper fluted residential tower */
  kput(col.ringItem,[0,jY+.2,0],qEuler(Math.PI/2,0,0),[shR*1.08,shR*1.08,2.6],col.trimC);
  shellGeos.push(gridSurface((u,v)=>{const th=u*TAU,r=shR*1.05*v;return[r*Math.cos(th),jY,r*Math.sin(th)];},40,2,{uS:shR,vS:shR}));

  const topS=Math.max(jY+3.5,cutY);
  shellGeos.push(gridSurface((u,v)=>{
   const th=u*TAU,top=Math.max(jY+3.2,topS+jagFn(u,drawSeed)),y=lerp(jY,top,v);
   const rr=shR*(1-.14*v)*(1+.075*Math.pow(.5+.5*Math.cos(th*12),2));
   return[rr*Math.cos(th),y,rr*Math.sin(th)];
  },56,24,{uS:shR*2,vS:(F.shaftH-jY)/5,hole:(u,v)=>!!(hPred&&hPred(u,lerp(jY,topS,v)))}));
  if(!broken)shellGeos.push(gridSurface((u,v)=>{const th=u*TAU,r=shR*.86*v;return[r*Math.cos(th),F.shaftH,r*Math.sin(th)];},40,2,{uS:shR,vS:shR}));

  for(let wy=jY+1.9;wy<topS-1.0;wy+=F.fh){
   const v=(wy-jY)/Math.max(1,F.shaftH-jY),rr=shR*(1-.14*v)+.08;
   for(let k=0;k<10;k++){
    const th=(k+.5)/10*TAU;
    ancmPutWin(H,col,rr*Math.cos(th),wy,rr*Math.sin(th),Math.cos(th),Math.sin(th),1.0,1.48,Math.round(wy)*9+k);
   }
  }
  ancmAddCrown(H,col,shellGeos,trimGeos,G,0,F.shaftH,0,shR*.86,F.crownH);
  if(mode==='rehab'||mode==='reclaimed'){
   ancmTripodMarket(H,col,G,legs,lfR,jY);
  }
  dressR=shR*.86;
 }

 /* Merge all custom BufferGeometry parts per material (1-3 meshes total per building!) */
 if(shellGeos.length)meshMerged(shellGeos,col.shellMat,G);
 if(trimGeos.length)meshMerged(trimGeos,col.trimMat,G);
 if(lawnGeos.length)meshMerged(lawnGeos,col.worn?MAT.turfR:MAT.lawn,G);

 /* Lifecycle surface/rooftop/talus dressings */
 ancmLifecycleDress(H,col,G,dressCx,dressCz,dressR,F.shaftH,cutY,gctx);

 /* Cross-kit detail grafts (enabled on inhabited 'rehab'/'reclaimed' modes) */
 if(typeof izGraftDraw==='function')izGraftDraw(H,gctx);

 /* Flush walkable hollow lower-storey rooms & register with KratorInteriors */
 const C=VERN.cur;
 if(C&&C.hollow&&C.hollow.length&&H.interior){
  if(C.bands&&typeof vnBandsDraw==='function')vnBandsDraw(C);
  if(C._stoops&&typeof vnStoopsDraw==='function')vnStoopsDraw(C);
  vnHollowFlush(C);
  vnIxStructure(C,H.interior);
  ancmDressIxStairs(H,col);
  C.hollow.length=0;
 }
}

function ancmBuild(scaleTier,G,o){
 o=o||{};
 ancmEnsureFit();
 const wi=['low','midrise','sky_sm'].indexOf(scaleTier),v=o.v|0;
 const seed=o.seed!=null?(o.seed>>>0):KMODHOUSE.seedFor(10201,wi,v);
 const H=o.house||IZANC_MOD.house({
  wealth:scaleTier,seed,mode:o.mode,
  id:o.id!=null?o.id:'anc_mod_'+scaleTier+'#'+v,
  world:o.world,detailMix:o.detailMix
 });
 G.userData.xmod=H;
 ancmDraw(H,G);
}

function buildAncModLow(G,o){reseed(10211+(o.v|0));ancmBuild('low',G,o);}
function buildAncModMidrise(G,o){reseed(10231+(o.v|0));ancmBuild('midrise',G,o);}
function buildAncModSkySm(G,o){reseed(10251+(o.v|0));ancmBuild('sky_sm',G,o);}

VERN.def({
 key:'anc_mod_low',name:'Ancient Iziz Low-Rise (2-3 st)',family:'ancients-modular',w:22,d:22,h:14,nv:8,
 tags:{culture:'ancients-reclaimed',style:'iziz-ancient',wealth:'poor',type:['dwelling-single']},
 build:buildAncModLow
});
VERN.def({
 key:'anc_mod_midrise',name:'Ancient Iziz Mid-Rise (4-8 st)',family:'ancients-modular',w:26,d:26,h:32,nv:8,
 tags:{culture:'ancients-reclaimed',style:'iziz-ancient',wealth:'middle',lit:true,type:['dwelling-multi']},
 build:buildAncModMidrise
});
VERN.def({
 key:'anc_mod_sky_sm',name:'Ancient Iziz Small Skyscraper (9-18 st)',family:'ancients-modular',w:34,d:34,h:68,nv:8,
 tags:{culture:'ancients-reclaimed',style:'iziz-ancient',wealth:'rich',lit:true,type:['dwelling-multi']},
 build:buildAncModSkySm
});
