// ================================================================= GALVANIC — placement (PLAN.md sections 7 and 12)
// GALV.place(R, q, o): deterministic KRAND cell/hash placement of all 18 electro-trophic native species across the five circuit guilds.
// Strictly obeys:
//   - zero battery placement on leached dry gossan caps (hat >= 0.12 or mound dome summits) or neutral soil (pH >= 4.9)
//   - stature ceiling 0.05-3.2 m across all native forms; cards seated on BIO.drawnH (Yd) so 0 cards float
//   - BIO.range set per pass (650 m floor/stream guilds, 1600 m reefs & cathode towers) for chunk culling
// Writes GALV.PLACED: [speciesKey, x, yDefined, z, live01, why, heightM] for probe & node verification.
(function(){
 const {TAU,clamp,lerp,smooth,reseed,rng,rr,ri,qEuler}=BIO.fn,C=GALV.C,PAL=GALV.PAL;
 const pickC=(a,j)=>{const c=C(a[Math.floor(rng()*a.length)%a.length]);if(j)c.offsetHSL(rr(-j,j)*.3,rr(-j,j),rr(-j,j));return c;};
 const Y=(x,z)=>BIO.host.terrainH(x,z);
 const Yd=(x,z)=>BIO.drawnH?BIO.drawnH(x,z,Y):Y(x,z);
 const LIVE_DAYS=60;
 GALV.PLACED=[];

 GALV.place=function(R,q,o){
  o=o||{};q=q==null?1:q;R=R==null?2500:R;
  const st={
   crusts:0,crustsDead:0,runners:0,runnerSegs:0,masts:0,mastsDead:0,reefs:0,reefsDead:0,jars:0,jarsSpent:0,
   crust:0,runner:0,mast:0,reef:0,jar:0,
   vitriolmat:0,sphaleriteweb:0,sulfurchimney:0,
   ochreweir:0,compassvane:0,copperplume:0,vitriolhair:0,
   cathodetower:0,ionbladder:0,greigitesponge:0,brineshunt:0,
   tidevalve:0,gossanseep:0};
  const P=GALV.PLACED;P.length=0;
  const seed=KRAND.child(1000043,o.world||'galvanic/strand');
  const keep=o.keep||(()=>1),ph=o.ph||(()=>6.5),flood=o.flood||(()=>0),hat=o.hat||(()=>0);
  const store=o.store||(()=>({alive:true,charge:1}));
  const hasBrine=o.brine==null?!!o.deep:!!o.brine;
  const mounds=o.mounds||[],seeps=o.seeps||mounds.filter(m=>!(m.h>0));
  const rock=(x,z)=>BIO.field('rock',x,z),Lv=BIO.LOD(),c0=BIO.center();
  const acidK=(x,z)=>smooth(4.6,3.4,ph(x,z));
  const live=(x,z)=>flood(x,z)<=LIVE_DAYS;
  const inBand=(x,z)=>{const d=flood(x,z);return d>0&&d<=LIVE_DAYS;};
  // Never place battery life on dry leached mound gossan caps (d < 0.84*r on domes with h > 0) or station 3's iron hat
  const onMoundCap=(x,z)=>{for(let i=0;i<mounds.length;i++){const M=mounds[i];if(M.h>0&&M.r>=20&&Math.hypot(x-M.x,z-M.z)<M.r*.84)return true;}return false;};
  const valid=(x,z)=>Math.abs(x-c0[0])<=R&&Math.abs(z-c0[1])<=R&&keep(x,z)>0&&hat(x,z)<.12&&ph(x,z)<4.9&&!onMoundCap(x,z);
  const SPACE=KSPACE.create({cell:8});
  const prevRange=BIO.range,prevOwner=BIO.owner;

  const cellPass=(cell,salt,maxD,fn)=>{
   const N=Math.ceil(R*2/cell);
   for(let iz=0;iz<N;iz++)for(let ix=0;ix<N;ix++){
    const x=c0[0]-R+(ix+.5)*cell,z=c0[1]-R+(iz+.5)*cell;
    const ld=BIO.lodD(x,z);if(ld>maxD)continue;
    reseed(KRAND.cell(seed+salt,ix,iz));
    const px=x+rr(-.5,.5)*cell,pz=z+rr(-.5,.5)*cell;
    if(!valid(px,pz))continue;
    fn(px,Y(px,pz),pz,ld<Lv.floor[0]?2:ld<Lv.floor[1]?1:0);}};

  try{
   BIO.owner=null;BIO.range=650;

   // ---------------------------------------------------------------- 1. RUNNER & JAR (insulated sulfur cords + flood capacitors)
   const lay=(x,z,a,n,r,bud)=>{
    if(!valid(x,z))return;
    let segs=0;const alive=live(x,z),col=pickC(alive?PAL.sulfur:PAL.sulfurDead,.03);
    for(let k=0;k<n;k++){
     const L=rr(1.2,2),x1=x+Math.cos(a)*L,z1=z+Math.sin(a)*L;
     if(BIO.mask(x1,z1)<=0||!valid(x1,z1)||rock(x1,z1)>.6)break;
     const y0=Yd(x,z),y1=Yd(x1,z1),dy=y1-y0,len=Math.hypot(L,dy),pitch=Math.atan2(dy,L);
     BIO.put('gvrunner',[x,y0+r*.6,z],qEuler(0,-a,-Math.PI/2+pitch),[r,len,r],col);segs++;
     if(bud&&inBand(x1,z1)&&rng()<.22){
      const S=store(x1,z1),s=rr(.12,.3)*(S.alive?1:.8),taut=S.alive?.55+.45*S.charge:.4,jh=s*taut;
      BIO.put('gvjar',[x1,Yd(x1,z1)-.01,z1],qEuler(rr(-.25,.25),rr(0,TAU),rr(-.25,.25)),[s,jh,s],pickC(S.alive&&S.charge>.3?PAL.jar:PAL.jarSpent,.02));
      P.push(['jar',x1,Y(x1,z1),z1,S.alive?1:0,'flood',jh]);st.jars++;st.jar++;if(!S.alive||S.charge<.3)st.jarsSpent++;}
     x=x1;z=z1;a+=rr(-.35,.35);}
    if(segs>0){P.push(['runner',x,Y(x,z),z,alive?1:0,'cord',r*2]);st.runners++;st.runner++;st.runnerSegs+=segs;}};

   mounds.forEach((M,mi)=>{reseed(KRAND.hash(seed,mi,1,0x51));const n=Math.round(ri(8,18)*q);
    for(let k=0;k<n;k++){const a=k/n*TAU+rr(-.2,.2),d=M.h>0?M.r*rr(.95,1.18):M.r*rr(1.2,3.5),x=M.x+Math.cos(a)*d,z=M.z+Math.sin(a)*d;
     if(BIO.lodD(x,z)>Lv.floor[1])continue;lay(x,z,a+rr(-.3,.3),ri(5,24),rr(.012,.03),inBand(x,z));}});
   cellPass(16,3,Lv.floor[1],(x,y,z,lv)=>{const a=acidK(x,z)*(1-smooth(.3,.6,rock(x,z)))*.20*q;if(rng()>a||BIO.waterH(x,z)>y-.05)return;
    const n=lv===2?ri(2,3):1;for(let k=0;k<n;k++)lay(x+rr(-3,3),z+rr(-3,3),rr(0,TAU),ri(2,7),rr(.01,.022),inBand(x,z));});
   cellPass(7.5,4,Lv.floor[1]*1.2,(x,y,z,lv)=>{if(!inBand(x,z)||BIO.waterH(x,z)>y-.03)return;const a=acidK(x,z)*.48*q;if(rng()>a)return;
    lay(x,z,rr(0,TAU),ri(2,5),rr(.012,.026),true);});

   // ---------------------------------------------------------------- 2. WIRE CRUST (contact lines on oxidising mud)
   cellPass(7.5,5,Lv.floor[1],(x,y,z,lv)=>{const a=acidK(x,z)*(1-smooth(.35,.65,rock(x,z)))*.32*q;if(rng()>a)return;const w=BIO.waterH(x,z);if(w>y+.05)return;
    const L=live(x,z),n=lv===2?ri(1,3):1;if(lv===0&&rng()<.5)return;
    for(let k=0;k<n;k++){const px=x+rr(-1.2,1.2),pz=z+rr(-1.2,1.2),s=rr(.25,1.05);if(BIO.mask(px,pz)<=0||!valid(px,pz))continue;
     const c=L?(rng()<.25?pickC(PAL.crustLive,.03):pickC(PAL.crust,.02)):pickC(PAL.crustDead,.02);
     BIO.put('gvcrust',[px,Yd(px,pz)+.005,pz],qEuler(0,rr(0,TAU),0),[s,1,s*rr(.6,1)],c);
     if(k===0)P.push(['crust',px,Y(px,pz),pz,L?1:0,'mud',.03]);
     if(L)st.crusts++;else st.crustsDead++;st.crust++;}});

   // ---------------------------------------------------------------- 3. GUILD 1 — ANODE & SULFIDE-GRAIN GUILD (vitriolmat, sphaleriteweb, sulfurchimney)
   const putVitriol=(x,z,why)=>{
    if(!valid(x,z)||BIO.mask(x,z)<=0)return;
    const y=Y(x,z),w=BIO.waterH(x,z),fd=flood(x,z);
    if(GALV_PHYS.niche('anode',{pH:ph(x,z),hat:hat(x,z),floodDays:fd,water:w>-1e8?w-y:-1})<=.15||ph(x,z)>3.9)return;
    const yd=Yd(x,z),s=rr(.16,.48),h=s*rr(.32,.46);
    BIO.put('gvvitmat',[x,yd-.01,z],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[s,h/.36,s*rr(.82,1.15)],pickC(PAL.vitriol,.03));
    const cs=s*rr(.38,.62),ch=h*rr(.75,1.15);
    BIO.put('gvvitcryst',[x,yd+h*.45,z],qEuler(rr(-.1,.1),rr(0,TAU),rr(-.1,.1)),[cs,ch,cs],pickC(PAL.vitriolCryst,.02));
    P.push(['vitriolmat',x,y,z,1,why,Math.min(.24,h*.45+ch)]);st.vitriolmat++;};

   const putSphalWeb=(x,z,why)=>{
    if(!valid(x,z)||BIO.mask(x,z)<=0)return;
    const y=Y(x,z),w=BIO.waterH(x,z),fd=flood(x,z);
    if(GALV_PHYS.niche('anode',{pH:ph(x,z),hat:hat(x,z),floodDays:fd,water:w>-1e8?w-y:-1})<=.12)return;
    const yd=Yd(x,z),s=rr(.28,.74);
    BIO.put('gvwebmat',[x,yd+.014,z],qEuler(0,rr(0,TAU),0),[s,1,s*rr(.85,1.15)],pickC(PAL.webLace,.03));
    const hs=s*rr(.22,.36);
    BIO.put('gvwebhub',[x,yd+.018,z],qEuler(0,rr(0,TAU),0),[hs,1.4,hs],pickC(PAL.webHub,.02));
    P.push(['sphaleriteweb',x,y,z,1,why,.08]);st.sphaleriteweb++;};

   const putSulfChimney=(x,z,why)=>{
    if(!valid(x,z)||BIO.mask(x,z)<=0)return;
    const y=Y(x,z),w=BIO.waterH(x,z),fd=flood(x,z);
    if(ph(x,z)>3.65||fd>LIVE_DAYS||w>y+.02||SPACE.some(x,z,.6,()=>true))return;
    const yd=Yd(x,z),h=rr(.20,.82),r=h*rr(.32,.52);
    BIO.put('gvsulfcone',[x,yd-.02,z],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[r,h,r],pickC(PAL.sulfVent,.03));
    BIO.put('gvsulflip',[x,yd+.01,z],qEuler(rr(-.06,.06),rr(0,TAU),rr(-.06,.06)),[r*1.35,r*.65,r*1.35],pickC(PAL.sulfur,.02));
    SPACE.insert({x,z,s:r},x,z,r);
    P.push(['sulfurchimney',x,y,z,1,why,h]);st.sulfurchimney++;};

   mounds.forEach((M,mi)=>{
    reseed(KRAND.hash(seed,mi,11,0x91));
    const nv=Math.round(ri(8,15)*q),nw=Math.round(ri(8,14)*q),ns=Math.round(ri(6,12)*q);
    for(let k=0;k<nv;k++){const a=rr(0,TAU),d=M.h>0?M.r*rr(1.06,1.85):rr(16,74),x=M.x+Math.cos(a)*d,z=M.z+Math.sin(a)*(M.h>0?d:Math.abs(d)+1);
     if(BIO.lodD(x,z)<=Lv.floor[1]*1.15)putVitriol(x,z,'mound-skirt');}
    for(let k=0;k<nw;k++){const a=rr(0,TAU),d=M.h>0?M.r*rr(.90,1.38):rr(16,72),x=M.x+Math.cos(a)*d,z=M.z+(M.h>0?Math.sin(a)*d:Math.abs(Math.sin(a)*d)+.5);
     if(BIO.lodD(x,z)<=Lv.floor[1]*1.15)putSphalWeb(x,z,'sulfide-outcrop');}
    for(let k=0;k<ns;k++){const a=rr(0,TAU),d=M.h>0?M.r*rr(.94,1.42):rr(18,76),x=M.x+Math.cos(a)*d,z=M.z+(M.h>0?Math.sin(a)*d:Math.abs(Math.sin(a)*d)+.5);
     if(BIO.lodD(x,z)<=Lv.floor[1]*1.15)putSulfChimney(x,z,'anode-vent');}});
   cellPass(20,11,Lv.floor[1],(x,y,z)=>{if(ph(x,z)<3.75&&BIO.waterH(x,z)<=y-.05&&rng()<.25*q)putVitriol(x,z,'vitriol-pan');});
   cellPass(22,12,Lv.floor[1],(x,y,z)=>{if(ph(x,z)<4.0&&BIO.waterH(x,z)<=y-.04&&rng()<(.14+.26*rock(x,z))*q)putSphalWeb(x,z,'grain-web');});
   cellPass(26,13,Lv.floor[1],(x,y,z)=>{if(ph(x,z)<3.6&&BIO.waterH(x,z)<=y-.04&&rng()<.24*q)putSulfChimney(x,z,'sulfide-vent');});

   // ---------------------------------------------------------------- 4. MASTS & GUILD 2 — ACID STREAM & OCHRE-DROP GUILD
   // (mast, ochreweir, compassvane, copperplume, vitriolhair)
   (o.streams||[]).forEach((S,si)=>{
    for(let s=4,k=0;s<S.F.L;s+=1.3,k++){
     reseed(KRAND.hash(seed,si,k,0x6a));
     const p=S.F.point(s);if(BIO.lodD(p[0],p[1])>Lv.floor[1]*1.2)continue;
     const t=S.tread(s),hw=t?t.w/2-.6:S.w/2-.6;if(ph(p[0],p[1])>=4)continue;
     const dead=!live(p[0],p[1]),n=t?(rng()<.25?1:0):dead?(rng()<.25?1:0):(rng()<.74*q?ri(1,3):0);
     const g=S.F.seg.find(g0=>s>=g0.s0&&s<=g0.s0+g0.L)||S.F.seg[0];
     for(let j=0;j<n;j++){
      const off=rr(-hw,hw),xx=p[0]+g.uz*off+rr(-.3,.3),zz=p[1]-g.ux*off+rr(-.3,.3);
      if(!valid(xx,zz))continue;
      const L=live(xx,zz),w=BIO.waterH(xx,zz),y=Y(xx,zz);if(!(w>y))continue;
      const yb=Math.min(y,Yd(xx,zz)),h=L?rr(.25,1.4):rr(.08,.3),r=rr(.8,1.4);
      BIO.put('gvmast',[xx,yb-.02,zz],qEuler(rr(-.12,.12),rr(0,TAU),rr(-.12,.12)),[r,h,r],pickC(L?PAL.mast:PAL.reefDead,.03));
      if(L)BIO.put('gvfrill',[xx,yb+h*.98,zz],qEuler(rr(-.15,.15),rr(0,TAU),rr(-.15,.15)),[.16*r,.16*r,.16*r],pickC(PAL.frill,.02));
      P.push(['mast',xx,y,zz,L?1:0,'stream',h]);if(L)st.masts++;else st.mastsDead++;st.mast++;}}

    // Ochre weir: stepped schwertmannite/jarosite rimstone shelves on pH 2.8-4.05 terrace rims
    S.T.forEach((t,ti)=>{
     reseed(KRAND.hash(seed,si,ti,0x92));
     const nw=Math.max(1,Math.round(ri(2,4)*q));
     for(let k=0;k<nw;k++){
      const s=k===0?lerp(t.s0,t.s1,.92):rr(t.s0,t.s1),p=S.F.point(s);
      if(BIO.lodD(p[0],p[1])>Lv.floor[1]*1.25)continue;
      const g=S.F.seg.find(g0=>s>=g0.s0&&s<=g0.s0+g0.L)||S.F.seg[0];
      const side=rng()<.5?-1:1,off=k===0?rr(-t.w*.38,t.w*.38):side*(t.w*.48+rr(-.3,.6));
      const xx=p[0]+g.uz*off,zz=p[1]-g.ux*off;
      if(!valid(xx,zz))continue;
      const pHere=GALV_PHYS.stream(Object.assign({},S,{s})).pH;if(pHere<2.6||pHere>4.2)continue;
      const yd=Yd(xx,zz),wy=BIO.waterH(xx,zz),yb=wy>-1e8?Math.min(yd,wy+.04):yd;
      const sc=rr(.24,.56),sh=sc*rr(.45,.75),yaw=Math.atan2(g.ux,g.uz)+rr(-.35,.35);
      BIO.put('gvweirshelf',[xx,yb+.02,zz],qEuler(rr(-.05,.05),yaw,rr(-.05,.05)),[sc,sh,sc],pickC(PAL.ochre,.03));
      BIO.put('gvweirlip',[xx+g.ux*sc*.35,yb+.01,zz+g.uz*sc*.35],qEuler(0,yaw,0),[sc*.72,sh*.65,sc*.72],pickC(PAL.ochre,.02));
      P.push(['ochreweir',xx,Y(xx,zz),zz,live(xx,zz)?1:0,'terrace-rim',sh]);st.ochreweir++;}});

    // Compass vane, Copper plume & Vitriol hair along shallow acid runs
    for(let s=6,k=0;s<S.F.L-4;s+=5.0,k++){
     reseed(KRAND.hash(seed,si,k,0x93));
     const p=S.F.point(s);if(BIO.lodD(p[0],p[1])>Lv.floor[1]*1.2)continue;
     const g=S.F.seg.find(g0=>s>=g0.s0&&s<=g0.s0+g0.L)||S.F.seg[0];
     const t=S.tread(s),hw=Math.max(.8,(t?t.w:S.w)*.42),flowYaw=-Math.atan2(g.uz,g.ux);

     // Compass vane: flat greigite-ribbed blade rows aligned between stream flow and N-S magnetic meridian
     if(rng()<.44*q){
      const off=rr(-hw,hw),xx=p[0]+g.uz*off,zz=p[1]-g.ux*off;
      if(valid(xx,zz)&&ph(xx,zz)<4.2&&live(xx,zz)){
       const y=Y(xx,zz),w=BIO.waterH(xx,zz);
       if(w>y-.04&&w-y<.65){
        const yd=Yd(xx,zz),meridian=0,vaneYaw=lerp(flowYaw,meridian,.45)+rr(-.08,.08),nb=ri(2,4),step=.26;
        let maxV=.2;
        for(let b=0;b<nb;b++){
         const bx=xx+g.ux*(b-(nb-1)/2)*step,bz=zz+g.uz*(b-(nb-1)/2)*step;if(!valid(bx,bz))continue;
         const by=Yd(bx,bz),vh=rr(.22,.68),vw=vh*rr(.55,.8);if(vh>maxV)maxV=vh;
         BIO.put('gvvanecomb',[bx,by+.03,bz],qEuler(0,vaneYaw,0),[vw*.55,vh*.5,vw*.55],pickC(PAL.vane,.02));
         BIO.put('gvvaneblade',[bx,by+vh*.38,bz],qEuler(0,vaneYaw,0),[vw,vh*.76,vw],pickC(PAL.vaneBlade,.03));}
        P.push(['compassvane',xx,y,zz,1,'stream-row',maxV]);st.compassvane++;}}}

     // Copper plume: feathery peacock-bornite cathode gill tuft in swift low-pH riffles
     if(!t&&rng()<.52*q){
      const off=rr(-hw*.85,hw*.85),xx=p[0]+g.uz*off,zz=p[1]-g.ux*off;
      if(valid(xx,zz)&&ph(xx,zz)<3.85&&live(xx,zz)){
       const y=Y(xx,zz),w=BIO.waterH(xx,zz);
       if(w>y+.01){
        const yd=Yd(xx,zz),sh=rr(.16,.44),sr=rr(.85,1.25),nf=ri(3,5),fs=rr(.22,.46);
        BIO.put('gvplumerod',[xx,yd-.02,zz],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[sr,sh,sr],pickC(PAL.plumeStem,.03));
        const pc=pickC(PAL.plumeGill,.03),a0=rr(0,TAU);
        for(let f=0;f<nf;f++){
         const fa=a0+f/nf*TAU+rr(-.18,.18);
         BIO.put('gvplumefrond',[xx,yd+sh*.92,zz],qEuler(rr(-.08,.08),fa,rr(.22,.48)),[fs,fs*.85,fs*.85],pc);}
        P.push(['copperplume',xx,y,zz,1,'riffle',Math.min(.95,sh+fs*.48)]);st.copperplume++;}}}

     // Vitriol hair: streaming acid-green filamentous streamer mat trailing downstream
     if(rng()<.58*q){
      const off=rr(-hw,hw),xx=p[0]+g.uz*off,zz=p[1]-g.ux*off;
      if(valid(xx,zz)&&ph(xx,zz)<4.1){
       const y=Y(xx,zz),w=BIO.waterH(xx,zz);
       if(w>y-.03){
        const yd=Yd(xx,zz),hs=rr(.12,.26),fl=rr(.28,.64),nh=ri(2,3);
        BIO.put('gvhairhold',[xx,yd+.008,zz],qEuler(0,rr(0,TAU),0),[hs,1.2,hs],pickC(PAL.hairHold,.02));
        const hc=pickC(PAL.hair,.03);
        for(let f=0;f<nh;f++){
         BIO.put('gvhairstream',[xx,yd+.022,zz],qEuler(0,flowYaw+rr(-.16,.16),rr(-.08,.04)),[fl,fl*.55,fl*.65],hc);}
        P.push(['vitriolhair',xx,y,zz,live(xx,zz)?1:0,'streamer',Math.min(.38,fl*.35)]);st.vitriolhair++;}}}}});

   // ---------------------------------------------------------------- 5. GUILD 3 — DEEP-CELL & SEASONAL ANOXIC FLOOD GUILD
   // (ionbladder, greigitesponge on all flood zones; brineshunt & cathodetower on pooled brine stations)
   const putIonBladder=(x,z,why)=>{
    if(!valid(x,z)||BIO.mask(x,z)<=0)return;
    const fd=flood(x,z);if(fd<=2||fd>170||ph(x,z)>4.5)return;
    const S=store(x,z),yd=Yd(x,z),bs=rr(.16,.34),nSac=ri(3,5);let maxH=.14;
    BIO.put('gvionstem',[x,yd+.006,z],qEuler(0,rr(0,TAU),0),[bs,1.2,bs],pickC(PAL.sulfur,.02));
    for(let k=0;k<nSac;k++){
     const a=k/nSac*TAU+rr(-.3,.3),d=k?bs*rr(.25,.65):0,sh=rr(.10,.32)*(S.alive?.75+.25*S.charge:.65),sr=sh*rr(.55,.8);
     if(sh*1.35>maxH)maxH=sh*1.35;
     BIO.put('gvionsac',[x+Math.cos(a)*d,yd-.01,z+Math.sin(a)*d],qEuler(rr(-.18,.18),rr(0,TAU),rr(-.18,.18)),[sr,sh,sr],pickC(S.charge>.3?PAL.ionSac:PAL.ionSpent,.03));}
    P.push(['ionbladder',x,Y(x,z),z,S.alive?1:0,why,Math.min(.48,maxH)]);st.ionbladder++;};

   const putGreigiteSponge=(x,z,why)=>{
    if(!valid(x,z))return;
    const fd=flood(x,z);if(fd<=4||fd>220||ph(x,z)>4.55||SPACE.some(x,z,.55,()=>true))return;
    const yd=Yd(x,z),s=rr(.22,.56),h=s*rr(.48,.82);
    BIO.put('gvsponge',[x,yd-.02,z],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[s,h/.58,s*rr(.85,1.15)],pickC(PAL.sponge,.03));
    BIO.put('gvspongepore',[x,yd+h*.52,z],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[s*.45,h*.55,s*.45],pickC(PAL.spongePore,.02));
    SPACE.insert({x,z,s:s*.7},x,z,s*.7);
    P.push(['greigitesponge',x,Y(x,z),z,fd<=LIVE_DAYS?1:0,why,Math.min(.62,h*.52+h*.55)]);st.greigitesponge++;};

   const putBrineShunt=(x,z,a,why)=>{
    if(!hasBrine||!valid(x,z))return;
    const span=rr(1.2,2.5),xB=x+Math.cos(a)*span,zB=z+Math.sin(a)*span;
    if(!valid(xB,zB)||SPACE.some((x+xB)/2,(z+zB)/2,span*.55,()=>true))return;
    const fd=Math.max(flood(x,z),flood(xB,zB));if(fd<=4||ph(x,z)>4.5||ph(xB,zB)>4.5)return;
    const yA=Yd(x,z),yB=Yd(xB,zB),archH=rr(.28,1.05),r=rr(.022,.042),segs=5;
    const stH=rr(.16,.30);
    BIO.put('gvshuntstilt',[x,yA-.02,z],qEuler(0,a,0),[stH*.55,stH,stH*.55],pickC(PAL.shuntStilt,.02));
    BIO.put('gvshuntstilt',[xB,yB-.02,zB],qEuler(0,a+Math.PI,0),[stH*.55,stH,stH*.55],pickC(PAL.shuntStilt,.02));
    const col=pickC(PAL.shunt,.03);
    for(let k=0;k<segs;k++){
     const t0=k/segs,t1=(k+1)/segs;
     const px0=lerp(x,xB,t0),pz0=lerp(z,zB,t0),py0=lerp(yA,yB,t0)+stH*.7+4*archH*t0*(1-t0);
     const px1=lerp(x,xB,t1),pz1=lerp(z,zB,t1),py1=lerp(yA,yB,t1)+stH*.7+4*archH*t1*(1-t1);
     const dh=Math.hypot(px1-px0,pz1-pz0),dy=py1-py0,len=Math.hypot(dh,dy),pitch=Math.atan2(dy,dh);
     BIO.put('gvshuntseg',[px0,py0,pz0],qEuler(0,-a,-Math.PI/2+pitch),[r,len*1.04,r],col);}
    SPACE.insert({x:(x+xB)/2,z:(z+zB)/2,s:span*.5},(x+xB)/2,(z+zB)/2,span*.5);
    P.push(['brineshunt',x,Y(x,z),z,fd<=LIVE_DAYS?1:0,why,Math.min(1.25,stH*.7+archH)]);st.brineshunt++;};

   cellPass(18,22,Lv.floor[1]*1.25,(x,y,z)=>{if(flood(x,z)>4&&rng()<.28*q)putIonBladder(x,z,'flood-hollow');});
   cellPass(19,23,Lv.floor[1]*1.25,(x,y,z)=>{if(flood(x,z)>6&&rng()<.28*q)putGreigiteSponge(x,z,'anoxic-floor');});
   if(hasBrine)cellPass(26,24,Lv.floor[1]*1.25,(x,y,z)=>{if(flood(x,z)>8&&flood(x,z)<=150&&rng()<.26*q)putBrineShunt(x,z,rr(0,TAU),'brine-pan');});
   if(o.deep){
    const D=o.deep;reseed(KRAND.hash(seed,0,25,0x94));const nb=Math.round(48*q);
    for(let k=0;k<nb;k++){
     const a=k/nb*TAU+rr(-.06,.06),d=D.r*rr(.87,1.03),x=D.x+Math.cos(a)*d,z=D.z+Math.sin(a)*d;
     if(BIO.lodD(x,z)>Lv.mid)continue;
     if(k%3===0)putIonBladder(x,z,'deep-shelf');
     else if(k%3===1)putGreigiteSponge(x,z,'deep-shelf');
     else putBrineShunt(x,z,a+Math.PI*.5,'deep-shelf');}}
   // Along drowned stream troughs (important on station 3's seep stream as well as strand flood mouths)
   (o.streams||[]).forEach((S,si)=>{
    for(let s=12,k=0;s<S.F.L;s+=14,k++){
     reseed(KRAND.hash(seed,si,k,0x95));
     const p=S.F.point(s);if(BIO.lodD(p[0],p[1])>Lv.floor[1]*1.2)continue;
     const g=S.F.seg.find(g0=>s>=g0.s0&&s<=g0.s0+g0.L)||S.F.seg[0];
     const off=(rng()<.5?-1:1)*rr(S.w*.55,S.w*1.6),xx=p[0]+g.uz*off,zz=p[1]-g.ux*off;
     if(flood(xx,zz)>4){if(k%2===0)putIonBladder(xx,zz,'trough-margin');else putGreigiteSponge(xx,zz,'trough-margin');}}});

   // ---------------------------------------------------------------- 6. GUILD 4 — TIDAL-LIBRATION CRACK & GOSSAN-TOE BOUNDARY GUILD
   // (tidevalve along tidal fault cracks; gossanseep strictly at the wet redox toe below the gossan water-table line)
   const putTideValve=(x,z,why)=>{
    if(!valid(x,z)||BIO.mask(x,z)<=0)return;
    const y=Y(x,z),w=BIO.waterH(x,z);
    if(ph(x,z)>4.2||!live(x,z)||w>y+.02||hat(x,z)>.05)return;
    const yd=Yd(x,z),h=rr(.14,.48),r=h*rr(.42,.62);
    BIO.put('gvvalvebulb',[x,yd-.01,z],qEuler(rr(-.1,.1),rr(0,TAU),rr(-.1,.1)),[r,h/1.15,r],pickC(PAL.valve,.03));
    BIO.put('gvvalvelip',[x,yd+h*.88,z],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[r*.68,r*.45,r*.68],pickC(PAL.valveLip,.02));
    P.push(['tidevalve',x,y,z,1,why,Math.min(.52,h+r*.12)]);st.tidevalve++;};

   const putGossanSeep=(x,z,why)=>{
    if(!valid(x,z))return;
    const y=Y(x,z),w=BIO.waterH(x,z);
    // Strictly at the wet redox toe below any gossan cap: hat < 0.04, acid seep pH < 3.85, never on dry leached caps
    if(hat(x,z)>=.04||ph(x,z)>3.85||w>y+.12||SPACE.some(x,z,.5,()=>true))return;
    const yd=Yd(x,z),sr=rr(.20,.54),sh=sr*rr(.55,.95),th=Math.min(.66,sh*1.25);
    BIO.put('gvseepskirt',[x,yd+.008,z],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[sr,sh/.42,sr*rr(.88,1.12)],pickC(PAL.seepSkirt,.03));
    BIO.put('gvseepthroat',[x,yd+.01,z],qEuler(rr(-.06,.06),rr(0,TAU),rr(-.06,.06)),[sr*.42,th,sr*.42],pickC(PAL.seepThroat,.02));
    SPACE.insert({x,z,s:sr*.8},x,z,sr*.8);
    P.push(['gossanseep',x,y,z,live(x,z)?1:0,why,th]);st.gossanseep++;};

   // Around gossan-capped mounds (strand & deep): tidal fault lines & wet spring moats at the mound's foot (d >= 1.02 * r)
   mounds.forEach((M,mi)=>{
    reseed(KRAND.hash(seed,mi,31,0x96));
    if(M.h>0){
     const nCracks=ri(3,5);
     for(let c=0;c<nCracks;c++){
      const ca=c/nCracks*TAU+rr(-.2,.2),nv=Math.max(1,Math.round(ri(2,5)*q));
      for(let k=0;k<nv;k++){
       const d=M.r*rr(.96,1.58),x=M.x+Math.cos(ca)*d+rr(-.8,.8),z=M.z+Math.sin(ca)*d+rr(-.8,.8);
       if(BIO.lodD(x,z)<=Lv.floor[1]*1.2)putTideValve(x,z,'tidal-crack');}}
     const ng=Math.max(2,Math.round(ri(4,9)*q));
     for(let k=0;k<ng;k++){
      const a=-.9+mi*.7+rr(-.85,.85),d=M.r*rr(1.03,1.24),x=M.x+Math.cos(a)*d,z=M.z+Math.sin(a)*d;
      if(BIO.lodD(x,z)<=Lv.floor[1]*1.2)putGossanSeep(x,z,'mound-toe');}}});

   // Around water-table seeps (station 3 gossan's wet redox toe strictly below the iron hat!)
   seeps.forEach((M,si)=>{
    reseed(KRAND.hash(seed,si,32,0x97));
    const nv=Math.max(3,Math.round(ri(5,10)*q)),ng=Math.max(4,Math.round(ri(6,12)*q));
    for(let k=0;k<nv;k++){
     const a=rr(-.15,Math.PI+.15),d=M.r*rr(1.3,5.5),x=M.x+Math.cos(a)*d,z=M.z+Math.abs(Math.sin(a))*d;
     if(BIO.lodD(x,z)<=Lv.floor[1]*1.25)putTideValve(x,z,'table-crack');}
    for(let k=0;k<ng;k++){
     const a=rr(-.1,Math.PI+.1),d=M.r*rr(1.15,4.6),x=M.x+Math.cos(a)*d,z=M.z+Math.abs(Math.sin(a))*d+.5;
     if(BIO.lodD(x,z)<=Lv.floor[1]*1.25)putGossanSeep(x,z,'gossan-toe');}});

   // ---------------------------------------------------------------- 7. LANDMARK CATHODES — REEFS & CATHODE STACKS (BIO.range = 1600)
   BIO.range=1600;
   (o.spires||[]).forEach(Ch=>SPACE.insert({x:Ch.x,z:Ch.z,s:Ch.r},Ch.x,Ch.z,Ch.r));

   const reef=(x,z,smax,why)=>{
    if(!valid(x,z))return;
    const s=rr(.5,smax);if(SPACE.some(x,z,s*1.1,()=>true))return;
    const y=Y(x,z),yd=Yd(x,z),L=live(x,z),w=BIO.waterH(x,z),sy=s*rr(.6,1.15);
    BIO.put('gvreef',[x,Math.min(yd,w>-1e8?w:yd)-.15*s,z],qEuler(rr(-.1,.1),rr(0,TAU),rr(-.1,.1)),[s,sy,s*rr(.8,1.1)],pickC(L?PAL.reef:PAL.reefDead,.03));
    SPACE.insert({x,z,s},x,z,s);
    P.push(['reef',x,y,z,L?1:0,why,Math.min(3.05,sy*.75)]);if(L)st.reefs++;else st.reefsDead++;st.reef++;};

   const putCathodeTower=(x,z,hmax,why)=>{
    if(!hasBrine||!valid(x,z))return;
    const y=Y(x,z),w=BIO.waterH(x,z),fd=flood(x,z);
    if(ph(x,z)>4.45||(fd<=0&&!(w>y-.08)))return;
    const h=rr(.72,Math.min(3.05,hmax)),r=rr(.85,1.55),footR=.16*r*1.5;
    if(SPACE.some(x,z,footR+.45,()=>true))return;
    const yb=Math.min(Yd(x,z),y);
    BIO.put('gvtowerstack',[x,yb-.06,z],qEuler(rr(-.06,.06),rr(0,TAU),rr(-.06,.06)),[r,h,r],pickC(PAL.tower,.03));
    const ch=Math.min(.22,3.15-h),cr=.11*r*1.8;
    BIO.put('gvtowercrown',[x,yb+h*.96,z],qEuler(rr(-.06,.06),rr(0,TAU),rr(-.06,.06)),[cr,Math.max(.08,ch),cr],pickC(PAL.towerCrown,.02));
    SPACE.insert({x,z,s:footR+.3},x,z,footR+.3);
    P.push(['cathodetower',x,y,z,live(x,z)?1:0,why,Math.min(3.15,h*.96+Math.max(.08,ch))]);st.cathodetower++;};

   (o.streams||[]).forEach((S,si)=>{S.T.forEach((t,ti)=>{reseed(KRAND.hash(seed,si,ti,0x7e));const n=Math.round(ri(1,4)*q);
    for(let k=0;k<n;k++){const s=rr(t.s0,t.s1),p=S.F.point(s);if(BIO.lodD(p[0],p[1])>Lv.mid)continue;const off=(rng()<.5?-1:1)*rr(0,t.w/2+1.5);
     const g=S.F.seg.find(g0=>s>=g0.s0&&s<=g0.s0+g0.L)||S.F.seg[0];reef(p[0]+g.uz*off,p[1]-g.ux*off,rr(.8,2.6),'terrace');}});});
   mounds.forEach((M,mi)=>{reseed(KRAND.hash(seed,mi,2,0x7f));const n=Math.round(ri(3,9)*q);
    for(let k=0;k<n;k++){const a=rr(0,TAU),d=M.h>0?M.r*rr(1.02,1.2):M.r*rr(1.5,3.5);reef(M.x+Math.cos(a)*d,M.z+(M.h>0?Math.sin(a)*d:Math.abs(Math.sin(a)*d)+1),1.8,'moat');}});
   if(o.deep){
    const D=o.deep;reseed(KRAND.hash(seed,0,3,0x80));const n=Math.round(56*q);
    for(let k=0;k<n;k++){const a=rr(0,TAU),d=D.r*rr(.97,1.08),x=D.x+Math.cos(a)*d,z=D.z+Math.sin(a)*d;if(BIO.lodD(x,z)<Lv.mid)reef(x,z,2.9,'deep');}
    reseed(KRAND.hash(seed,1,3,0x98));const nt=Math.round(46*q);
    for(let k=0;k<nt;k++){const a=k/nt*TAU+rr(-.08,.08),d=D.r*rr(.91,1.03),x=D.x+Math.cos(a)*d,z=D.z+Math.sin(a)*d;
     if(BIO.lodD(x,z)<Lv.mid*1.15)putCathodeTower(x,z,3.05,'deep-brine');}}
   if(hasBrine)cellPass(32,26,Lv.mid,(x,y,z)=>{if(flood(x,z)>30&&flood(x,z)<=200&&ph(x,z)<4.4&&rng()<.32*q)putCathodeTower(x,z,2.4,'brine-flood');});

   // Relict chimneys (station 2): reefs, cathode towers, sphalerite webs, sulfur chimneys & runners around their sulfide rubble
   (o.spires||[]).forEach((Ch,ci)=>{
    reseed(KRAND.hash(seed,ci,4,0x81));if(BIO.lodD(Ch.x,Ch.z)>Lv.mid)return;
    const n=Math.round(ri(3,7)*q);
    for(let k=0;k<n;k++){const a=rr(0,TAU),d=Ch.r*rr(1.15,2.4);reef(Ch.x+Math.cos(a)*d,Ch.z+Math.sin(a)*d,1.4,'chimney');}
    BIO.range=650;
    const m=Math.round(ri(4,8)*q);
    for(let k=0;k<m;k++){const a=k/m*TAU+rr(-.3,.3),x=Ch.x+Math.cos(a)*Ch.r*rr(1.3,2.1),z=Ch.z+Math.sin(a)*Ch.r*rr(1.3,2.1);
     lay(x,z,a+rr(-.4,.4),ri(4,14),rr(.012,.026),inBand(x,z));
     if(k%2===0)putSphalWeb(x,z,'chimney-rubble');else putSulfChimney(x,z,'chimney-foot');}
    BIO.range=1600;
    if(hasBrine){const a=rr(0,TAU),d=Ch.r*rr(1.4,2.6);putCathodeTower(Ch.x+Math.cos(a)*d,Ch.z+Math.sin(a)*d,2.6,'chimney-brine');}});

  }finally{BIO.range=prevRange;BIO.owner=prevOwner;}
  return st;};
})();
