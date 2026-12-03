// ================================================================= SIPHON PITS — placement (PLAN.md sections 3, 4 and 7)
// Every cell seeded from KRAND.cell(seed, ix, iz), every record from KRAND.hash (never from how many draws came before it). Reads the fields wet, rock,
// slope, cold, flat, deck (BIO.field); o.heat(x, z) the ground's temperature (KTHERM's bake), o.keep(x, z) 0 where the host keeps the ground bare
// (the water, the road, the camp, the farmsteads). Returns the counts.
//   SIPHON.buildPit(R, q, o)       station 3: woolly siphon groves (the sole tree: true species, capped at o.cap), wax-pot cisterns, bellows-root
//                                  bladders, sulfur-wax vent collars, chimney-spore candles, siphon felt, suture galls & condensate-veil curtains
//   SIPHON.buildCold(R, q, o)      stations 2 and 4 (and biomes/slabfields): cushion moss, rock lichen, scree sedge, rim-wax thermal crust, dwarf
//                                  frost-siphon, frost-polygon cord-rib & rime-feather wirebush; ZERO trees
//   SIPHON.buildTerraces(R, q, o)  stations 1 and 14: crops on terrace treads, dwarf blue willow, wax-sheathed braid-straw, steam-lead wax bladders,
//                                  cushion moss & scree sedge (plus upland frost-polygon cord-rib & rime-feather wirebush on station 1); ZERO trees
(function(){const {TAU,clamp,smooth,reseed,rng,rr,ri,qEuler,qUp}=BIO.fn,C=SIPHON.C,PAL=SIPHON.PAL;
const pickC=(a,j)=>{const c=C(a[Math.floor(rng()*a.length)%a.length]);if(j)c.offsetHSL(rr(-j,j)*.3,rr(-j,j),rr(-j,j));return c;};
const Y=(x,z)=>BIO.host.terrainH(x,z);
const band=(t,a,b,f)=>smooth(a-f,a+f,t)*smooth(b+f,b-f,t);
const F=n=>(x,z)=>BIO.field(n,x,z);
// a pass over a square of cells: fn(x, y, z, lv) with lv 2 near, 1 mid, 0 far; skipped past maxD from the LOD's centres
function cellPass(R,seed,cell,salt,maxD,keep,fn){const Lv=BIO.LOD(),c0=BIO.center(),N=Math.ceil(R*2/cell);
 for(let iz=0;iz<N;iz++)for(let ix=0;ix<N;ix++){const x=c0[0]-R+(ix+.5)*cell,z=c0[1]-R+(iz+.5)*cell;if(Math.abs(x-c0[0])>R||Math.abs(z-c0[1])>R)continue;
  const ld=BIO.lodD(x,z);if(ld>maxD)continue;reseed(KRAND.cell(seed+salt,ix,iz));const px=x+rr(-.5,.5)*cell,pz=z+rr(-.5,.5)*cell;if(BIO.mask(px,pz)<=0||keep(px,pz)<=0)continue;
  fn(px,Y(px,pz),pz,ld<Lv.floor[0]?2:ld<Lv.floor[1]?1:0);}}

// ---------------------------------------------------------------- station 3: the maar-floor inversion guild
SIPHON.buildPit=function(R,q,o){o=o||{};q=q==null?1:q;
 const st={trees:0,pelts:0,felt:0,galls:0,waxpot:0,bellowsroot:0,acidventcollar:0,chimneyspore:0,condensateveil:0,cap:o.cap==null?250:o.cap,candidates:0};
 const seed=KRAND.child(1000098,'siphon/pit'),keep=o.keep||(()=>1),heat=o.heat||(()=>18);
 const rock=F('rock'),wet=F('wet'),deck=F('deck'),Lv=BIO.LOD(),prevR=BIO.range;
 try{
  // THE WOOLLY SIPHON: the Throne's siphon as a kin, its machine-wax pelt and hanging fleece this kit's, all parts inside one BIO.tree scope
  const K=BIO.kin('throne.siphon',{key:'woollysiphon',name:'Woolly siphon',scale:{H:1.0,rb:1.15,crownR:.75},colour:{bark:[0x6e5a40,0x76603e,0x665238],leaf:[0x6a7a3a,0x5e6e34,0x76844a]},
   tags:{koppen:['Cfa'],aridity:'subhumid',climate:'temperate',stations:['pitfloor'],tree:true,native:true,alien:true,heat:[22,60]}});
  SIPHON.KIN=K;if(!K){st.missing='throne.siphon (the Throne kit not on the page)';return st;}
  const cands=[],cell=24,N=Math.ceil(R*2/cell);
  for(let iz=0;iz<N;iz++)for(let ix=0;ix<N;ix++){const h=KRAND.hash(seed,ix,iz,0x51F),x=-R+(ix+KRAND.unit(KRAND.hash(seed,ix,iz,1)))*cell,z=-R+(iz+KRAND.unit(KRAND.hash(seed,ix,iz,2)))*cell;
   if(BIO.mask(x,z)<=0||keep(x,z)<=0||rock(x,z)>.25||deck(x,z)<.5)continue;const T=heat(x,z),grove=smooth(.45,.7,KRAND.fbm(x*.0035,.7,z*.0035,2,seed&0xffff));
   const sc=band(T,22,60,5)*grove;if(sc<.05)continue;cands.push({x,z,s:sc*KRAND.unit(h),ix,iz});}
  st.candidates=cands.length;cands.sort((a,b)=>b.s-a.s||a.ix-b.ix||a.iz-b.iz);
  const keepOut=[];for(const c of cands){if(st.trees>=st.cap)break;if(keepOut.some(k=>Math.hypot(k[0]-c.x,k[1]-c.z)<16))continue;keepOut.push([c.x,c.z]);
   const y=Y(c.x,c.z),ld=BIO.lodD(c.x,c.z),lv=ld<Lv.hero?2:ld<Lv.mid?1:0;reseed(KRAND.cell(seed+7,c.ix,c.iz));
   const T=K.make(c.x,y,c.z);
   BIO.tree(T.x,T.z,()=>{
    BIO.cur='throne/trees';K.grow(T,lv);BIO.cur='siphon/pit';
    reseed(KRAND.hash(seed,c.ix,c.iz,0x7E1));const n=lv===2?ri(6,9):lv===1?4:2,col=pickC(PAL.fleece,.03);
    for(let k=0;k<n;k++){const t=.12+.68*k/Math.max(1,n-1),hy=T.y0+T.H*t,rad=T.rb*(1.25+.25*Math.sin(k*1.7))*(1+.2*smooth(.2,0,t)),seg=T.H*.72/n*1.25;
     BIO.put('spfleece',[T.x,hy,T.z],qEuler(rr(-.04,.04),rr(0,TAU),rr(-.04,.04)),[rad,seg,rad],col.clone().offsetHSL(0,0,rr(-.05,.05)));st.pelts++;
     if(lv>0){const Lf=rr(1.2,2.4);BIO.put('spfringe',[T.x,hy+seg*.9,T.z],qEuler(0,rr(0,TAU),0),[rad*1.08,Lf,rad*1.08],pickC(PAL.fleeceTip,.03));}}
   },{range:1800});
   SIPHON.TREES.push({key:'woollysiphon',kin:'throne.siphon',x:T.x,z:T.z,y0:T.y0,H:T.H,rb:T.rb,ix:c.ix,iz:c.iz});st.trees++;}
  if(st.trees>0){
   if(typeof KMAT!=='undefined'&&KMAT.packed){const tf=KMAT.packed('throne','card.treefern');
    if(tf&&tf.map){const im=KMAT.imaged||(KMAT.imaged=[]);if(im.indexOf(tf.map)<0)im.push(tf.map);}}
   const thKit=BIO.kits&&BIO.kits.throne;
   let wm=null;const fixM=d=>{if(!d||!d.mat)return;const ms=Array.isArray(d.mat)?d.mat:[d.mat];
    for(const m of ms)if(m&&!m.map){if(!wm)wm=BIO.canvasTex(2,2,g=>{g.fillStyle='#fff';g.fillRect(0,0,2,2);});m.map=wm;m.needsUpdate=true;}};
   if(thKit&&thKit.defs)for(const k in thKit.defs)fixM(thKit.defs[k]);
   if(thKit&&thKit.buckets)for(const k in thKit.buckets)fixM(thKit.buckets[k]);
   if(BIO.defs)for(const nm of ['funnel','far'])fixM(BIO.defs[nm]);
   if(BIO.buckets&&BIO.buckets.far)fixM(BIO.buckets.far);}
  // WAX-POT CISTERNS: fluted amber cups catching condensate in the drip rings (3.2-10.5 m) round woolly siphons
  BIO.range=780;
  for(let ti=0;ti<SIPHON.TREES.length;ti++){const T=SIPHON.TREES[ti];if(BIO.lodD(T.x,T.z)>Lv.floor[1]*1.5)continue;
   reseed(KRAND.hash(seed,ti,0x7A4));const n=Math.max(1,Math.round(ri(2,5)*q));
   for(let k=0;k<n;k++){const a=rr(0,TAU),d=T.rb*1.9+rr(1.4,7.5),px=T.x+Math.cos(a)*d,pz=T.z+Math.sin(a)*d;
    if(BIO.mask(px,pz)<=0||keep(px,pz)<=0||rock(px,pz)>.35)continue;const tp=heat(px,pz);if(tp<16||tp>56)continue;
    const py=Y(px,pz),sx=rr(.22,.46),sy=rr(.32,.68),yaw=rr(0,TAU),tx=rr(-.06,.06),tz=rr(-.06,.06);
    BIO.put('spwaxpot',[px,py-.03,pz],qEuler(tx,yaw,tz),[sx,sy,sx],pickC(PAL.waxpot,.03));
    BIO.put('spwaxpotlip',[px,py-.03+sy*1.06,pz],qEuler(tx,yaw,tz),[sx*.88,sy*.34,sx*.88],pickC(PAL.waxpotLip,.03));st.waxpot++;}}
  // BELLOWS-ROOT BLADDERS: pleated pneumatic root-bladders clustered on 18-45 degC spongy maar ground
  BIO.range=760;
  cellPass(R,seed,13,14,Lv.floor[1]*1.3,keep,(x,y,z,lv)=>{const T=heat(x,z),a=deck(x,z)*(1-smooth(.25,.5,rock(x,z)))*band(T,18,45,4)*(.4+.5*wet(x,z))*q*(lv===2?.55:.28);
   if(rng()>a)return;const n=lv===2?ri(2,4):ri(1,2);
   for(let k=0;k<n;k++){const bx=x+rr(-1.3,1.3),bz=z+rr(-1.3,1.3);if(BIO.mask(bx,bz)<=0||keep(bx,bz)<=0)continue;
    const by=Y(bx,bz),sx=rr(.22,.44),sy=rr(.28,.56),yaw=rr(0,TAU);
    BIO.put('spbellows',[bx,by-.04,bz],qEuler(rr(-.08,.08),yaw,rr(-.08,.08)),[sx,sy,sx],pickC(PAL.bellows,.03));
    BIO.put('spbellowsvalve',[bx,by-.04+sy*1.16,bz],qEuler(0,yaw,0),[sx*.46,sy*.28,sx*.46],pickC(PAL.bellowsValve,.03));st.bellowsroot++;}});
  // SULFUR-WAX VENT COLLARS: crusty ochre-yellow collars and fumarolic chimneylets ringing 45-68 degC hot spots where felt thins out
  BIO.range=900;
  cellPass(R,seed,4.6,15,Lv.floor[1]*2.0,keep,(x,y,z,lv)=>{const T=heat(x,z);if(T<42||T>70)return;
   const a=deck(x,z)*(1-smooth(.35,.65,rock(x,z)))*band(T,45,68,4)*q*(lv===2?.72:.45);if(rng()>a)return;
   const s=rr(.55,1.35),yaw=rr(0,TAU);
   BIO.put('spventcollar',[x,y+.02,z],qEuler(rr(-.06,.06),yaw,rr(-.06,.06)),[s,s*rr(.7,1.1),s],pickC(PAL.ventcollar,.03));
   if(lv>0||rng()<.5){const fh=rr(.22,.52);BIO.put('spventflue',[x+rr(-.2,.2),y-.03,z+rr(-.2,.2)],qEuler(0,rr(0,TAU),0),[s*.52,fh,s*.52],pickC(PAL.ventflue,.03));}
   st.acidventcollar++;});
  // CHIMNEY-SPORE CANDLES: tall (0.8-1.8 m) hollow wax spore-candles in small troops on floor mist ground (tree: false)
  BIO.range=840;
  cellPass(R,seed,15,16,Lv.floor[1]*1.35,keep,(x,y,z,lv)=>{const T=heat(x,z),a=deck(x,z)*(1-smooth(.25,.5,rock(x,z)))*band(T,16,48,4)*q*(lv===2?.48:.24);
   if(rng()>a)return;const n=lv===2?ri(1,3):1;
   for(let k=0;k<n;k++){const cx=x+rr(-1.4,1.4),cz=z+rr(-1.4,1.4);if(BIO.mask(cx,cz)<=0||keep(cx,cz)<=0)continue;
    const cy=Y(cx,cz),sy=rr(.82,1.76),sx=sy*rr(.24,.34),yaw=rr(0,TAU);
    BIO.put('spchimneyspore',[cx,cy-.04,cz],qEuler(rr(-.04,.04),yaw,rr(-.04,.04)),[sx,sy,sx],pickC(PAL.chimneyspore,.03));
    BIO.put('spchimneycap',[cx,cy-.04+sy*.64,cz],qEuler(0,yaw+.5,0),[sx*.72,sy*.16,sx*.72],pickC(PAL.chimneyCap,.03));st.chimneyspore++;}});
  // THE FELT: crusts everywhere on the floor's warm damp ground, hummocks near; thinning and browning toward 60 degC, gone over it
  BIO.range=650;
  cellPass(R,seed,3.8,11,Lv.floor[1],keep,(x,y,z,lv)=>{if(lv===0&&rng()<.75)return;const T=heat(x,z);if(T>61)return;
   const a=deck(x,z)*(1-smooth(.3,.55,rock(x,z)))*smooth(61,48,T)*(.55+.45*wet(x,z))*q;if(rng()>a)return;
   const dry=smooth(40,58,T),s=rr(.6,1.6);BIO.put('spfelt',[x,y+.02,z],qEuler(0,rr(0,TAU),0),[s,s*rr(.6,1),s],pickC(dry>.5?PAL.feltDry:PAL.felt,.03));st.felt++;
   if(lv===2&&rng()<.35){const h=rr(.25,.6);BIO.put('spfelthum',[x+rr(-.4,.4),y-.05,z+rr(-.4,.4)],qEuler(0,rr(0,TAU),0),[h*1.4,h,h*1.4],pickC(PAL.felt,.03));}});
  // THE GALLS & CONDENSATE-VEIL CURTAINS: rows of wax bulbs and anchored hanging wax-thread curtains on damp columnar basalt fractures
  BIO.range=950;
  (o.galls||[]).forEach((w,i)=>{reseed(KRAND.hash(seed,i,0x6A1));if(rng()>q)return;const n=ri(3,9);
   for(let k=0;k<n;k++){const s=rr(.18,.6)*(w.s==null?1:w.s),dy=rr(.1,2.2),dx=rr(-1.1,1.1),gx=w.x+w.tx*dx+w.nx*.12,gz=w.z+w.tz*dx+w.nz*.12;
    if(BIO.mask(gx,gz)<=0)continue;
    BIO.put('spgall',[gx,Y(gx,gz)+dy,gz],qEuler(rr(-.4,.4),rr(0,TAU),rr(-.4,.4)),[s,s*rr(.8,1.3),s],pickC(PAL.gall,.03));st.galls++;}
   reseed(KRAND.hash(seed,i,0x6A2));if(rng()<.58*q){const nv=ri(1,3);
    for(let k=0;k<nv;k++){const dx=rr(-1.0,1.0),vx=w.x+w.tx*dx+w.nx*.08,vz=w.z+w.tz*dx+w.nz*.08;if(BIO.mask(vx,vz)<=0)continue;
     const vy=Y(vx,vz)+rr(.8,2.4),as=rr(.28,.52)*(w.s==null?1:w.s),vs=as*rr(.85,1.15),vl=rr(.9,1.9);
     BIO.tree(vx,vz,()=>{
      BIO.put('spveilanchor',[vx,vy,vz],qUp([w.nx,.32,w.nz]),[as,as*.68,as],pickC(PAL.veilAnchor,.03));
      BIO.put('spveil',[vx,vy-.02,vz],qEuler(0,rr(0,TAU),0),[vs,vl,vs],pickC(PAL.veil,.03));
     },{range:950});st.condensateveil++;}}});
 }finally{BIO.range=prevR;}
 return st;};

// ---------------------------------------------------------------- stations 2 and 4 (and slabfields): the cold scarp & arete guild (ZERO trees)
SIPHON.buildCold=function(R,q,o){o=o||{};q=q==null?1:q;
 const st={cushion:0,lichen:0,sedge:0,rimwaxcrust:0,frostsiphon:0,polygonrib:0,rimefeatherbush:0};
 const seed=KRAND.child(1000099,'siphon/cold'),keep=o.keep||(()=>1),Lv=BIO.LOD(),prevR=BIO.range;
 const rock=F('rock'),cold=F('cold'),slope=o.slope||F('slope'),shelter=o.shelter||(()=>1),grass=o.grass==null?1:o.grass,trough=o.trough||null;
 try{
  BIO.range=650;
  cellPass(R,seed,3.4,21,Lv.floor[1],keep,(x,y,z,lv)=>{const a=(lv===2?.5:.18)*(1-smooth(.45,.75,slope(x,z)))*shelter(x,z)*(1-.4*smooth(.8,1,cold(x,z)))*q;if(rng()>a)return;
   const s=rr(.12,.45);BIO.put('spcushion',[x,y-.03,z],qEuler(rr(-.1,.1),rr(0,TAU),rr(-.1,.1)),[s,s*rr(.5,.8),s],pickC(PAL.cushion,.03));st.cushion++;});
  cellPass(R,seed,3.2,22,Lv.floor[1],keep,(x,y,z,lv)=>{const sl=slope(x,z),a=(lv===2?.6:.3)*smooth(.25,.6,sl)*q;if(rng()>a)return;
   const nn=o.normal?o.normal(x,z):[0,1,0],s=rr(.12,.4);BIO.put('splichen',[x+nn[0]*.04,y+.02,z+nn[2]*.04],qUp(nn),[s,1,s],pickC(PAL.lichen,.04));st.lichen++;});
  cellPass(R,seed,3.2,23,Lv.floor[1],keep,(x,y,z,lv)=>{const a=grass*(lv===2?.5:.25)*(1-smooth(.4,.65,slope(x,z)))*(1-.62*smooth(.75,1,cold(x,z)))*shelter(x,z)*q;if(rng()>a)return;
   const s=rr(.3,.65);BIO.put('spsedge',[x,y-.05,z],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[s,s*rr(.9,1.3),s],pickC(PAL.sedge,.03));st.sedge++;});
  // RIM-WAX THERMAL CRUST: dark hydrocarbon thermal-absorbing plates and amber wax beads on wind-scoured basalt faces and rims
  BIO.range=750;
  cellPass(R,seed,5.2,24,Lv.floor[1],keep,(x,y,z,lv)=>{const sl=slope(x,z),rk=Math.max(smooth(.18,.55,sl),rock(x,z)),a=(lv===2?.58:.28)*rk*q;if(rng()>a)return;
   const nn=o.normal?o.normal(x,z):[0,1,0],s=rr(.2,.56);
   BIO.put('sprimcrust',[x+nn[0]*.03,y+.02,z+nn[2]*.03],qUp(nn),[s,1,s],pickC(PAL.rimcrust,.03));
   if(lv===2||rng()<.55){const bs=s*rr(.22,.38);BIO.put('sprimbead',[x+nn[0]*.04,y+.02,z+nn[2]*.04],qUp(nn),[bs,bs*.7,bs],pickC(PAL.rimbead,.03));}
   st.rimwaxcrust++;});
  // DWARF FROST-SIPHON: squat (0.2-0.5 m) insulated wax-dome cousin hugging subzero rock cracks and lee pockets
  BIO.range=750;
  cellPass(R,seed,8.8,25,Lv.floor[1],keep,(x,y,z,lv)=>{const sl=slope(x,z),a=(lv===2?.46:.2)*(1-smooth(.48,.76,sl))*(.25+.75*shelter(x,z))*q;if(rng()>a)return;
   const h=rr(.2,.48),r=h*rr(.68,.92),yaw=rr(0,TAU),tx=rr(-.08,.08),tz=rr(-.08,.08);
   BIO.put('spfrostsiphon',[x,y-.03,z],qEuler(tx,yaw,tz),[r,h,r],pickC(PAL.frostsiphon,.03));
   BIO.put('spfrostlip',[x,y-.03+h*.78,z],qEuler(tx,yaw,tz),[r*.62,h*.28,r*.62],pickC(PAL.frostlip,.03));st.frostsiphon++;});
  // FROST-POLYGON CORD-RIB: spongy grey-amber insulating cords colonizing frost-polygon troughs and periglacial hollows
  BIO.range=700;
  cellPass(R,seed,6.2,26,Lv.floor[1],keep,(x,y,z,lv)=>{const tw=trough?trough(x,z):(1-smooth(.22,.5,slope(x,z))),a=(lv===2?.52:.24)*tw*(.3+.7*shelter(x,z))*q;if(rng()>a)return;
   const s=rr(.22,.48),yaw=rr(0,TAU);
   BIO.put('sppolyrib',[x,y-.03,z],qEuler(rr(-.08,.08),yaw,rr(-.08,.08)),[s*1.75,s*.55,s*.74],pickC(PAL.polyrib,.03));
   BIO.put('sppolynode',[x+Math.cos(yaw)*s*.55,y-.02,z-Math.sin(yaw)*s*.55],qEuler(rr(-.12,.12),yaw,rr(-.12,.12)),[s*.36,s*.32,s*.36],pickC(PAL.polynode,.03));
   st.polygonrib++;});
  // RIME-FEATHER WIREBUSH: stiff wire-branched (0.3-0.7 m) wax-twigged sub-shrub shedding blizzard rime
  BIO.range=700;
  cellPass(R,seed,7.2,27,Lv.floor[1],keep,(x,y,z,lv)=>{const a=(lv===2?.48:.22)*(1-smooth(.42,.68,slope(x,z)))*(.25+.75*shelter(x,z))*q;if(rng()>a)return;
   const s=rr(.3,.68),yaw=rr(0,TAU);
   BIO.put('sprimestem',[x,y-.04,z],qEuler(0,yaw,0),[s*.48,s*.55,s*.48],pickC(PAL.rimestem,.03));
   BIO.put('sprimebush',[x,y-.04,z],qEuler(rr(-.06,.06),yaw,rr(-.06,.06)),[s*1.12,s,s*1.12],pickC(PAL.rimebush,.03));
   st.rimefeatherbush++;});
 }finally{BIO.range=prevR;}
 return st;};

// ---------------------------------------------------------------- stations 1 and 14: terraces, meltwater braids & polynya shore (ZERO trees)
SIPHON.buildTerraces=function(R,q,o){o=o||{};q=q==null?1:q;
 const st={crops:0,willow:0,sedge:0,cushion:0,braidstraw:0,polynyabladder:0,polygonrib:0,rimefeatherbush:0,byCrop:{}};
 const seed=KRAND.child(1000097,'siphon/terraces'),keep=o.keep||(()=>1),Lv=BIO.LOD(),prevR=BIO.range;
 const slope=F('slope'),fieldAt=o.fieldAt||(()=>null),braid=o.braid||(()=>1e9),heat=o.heat||(()=>12),lead=o.lead||null,isPoly=o.station==='polynya';
 try{
  // THE CROPS: rows on each field's tread (kits/crops), dense near, thinner to the floor's far tier
  BIO.range=700;
  cellPass(R,seed,1.6,31,Lv.floor[0]*1.4,keep,(x,y,z,lv)=>{const f=fieldAt(x,z);if(!f||!f.crop)return;const row=Math.abs(((x*Math.cos(f.rows)+z*Math.sin(f.rows))/1.1)%1);
   if(row>.45||rng()>.9*q*(lv===2?1:.4))return;const it=SIPHON.CROP_ITEMS[f.crop.bucket]||'spgrain',s=f.crop.bucket==='grain'?rr(.45,.75):rr(.3,.55);
   BIO.put(it,[x,y-.04,z],qEuler(rr(-.06,.06),rr(0,TAU),rr(-.06,.06)),[s,s*(f.crop.bucket==='grain'?rr(1.1,1.5):rr(.7,1)),s],pickC(PAL[f.crop.bucket]||PAL.grain,.03));
   st.crops++;st.byCrop[f.crop.id]=(st.byCrop[f.crop.id]||0)+1;});
  // THE WILLOW: knee-high clumps on the banks and the bars, 5-42 m from the water (core/mask's distance field: o.braid)
  BIO.range=760;
  const wb=o.willow||[5,42];
  cellPass(R,seed,3.2,32,Lv.floor[1]*1.5,keep,(x,y,z,lv)=>{const d=braid(x,z),a=smooth(wb[0]-2,wb[0]+2,d)*smooth(wb[1],wb[0]+8,d)*.7*q;if(rng()>a)return;
   const n=lv===2?ri(2,4):1;for(let k=0;k<n;k++){const px=x+rr(-1,1),pz=z+rr(-1,1);if(BIO.mask(px,pz)<=0||keep(px,pz)<=0)continue;
    const s=rr(.5,1.1);BIO.put('spwillow',[px,Y(px,pz)-.06,pz],qEuler(0,rr(0,TAU),0),[s*1.2,s,s*1.2],pickC(PAL.willow,.03));st.willow++;}});
  // WAX-SHEATHED BRAID-STRAW: hollow wax-coated culm tufts (0.5-1.3 m) lining meltwater braids, qanat runs and shore seeps
  BIO.range=760;
  cellPass(R,seed,3.6,34,Lv.floor[1]*1.5,keep,(x,y,z,lv)=>{if(fieldAt(x,z))return;const d=braid(x,z),lw=lead?lead(x,z):0;
   const w=Math.max(smooth(1.0,3.5,d)*smooth(28,8,d),lw*.85);if(w<=.02||rng()>w*.72*q)return;
   const n=lv===2?ri(1,3):1;for(let k=0;k<n;k++){const px=x+rr(-.9,.9),pz=z+rr(-.9,.9);if(BIO.mask(px,pz)<=0||keep(px,pz)<=0)continue;
    const py=Y(px,pz),sh=rr(.52,1.24),sw=sh*rr(.5,.68),yaw=rr(0,TAU);
    BIO.put('spbraidsheath',[px,py-.05,pz],qEuler(0,yaw,0),[sw*.55,sh*.62,sw*.55],pickC(PAL.braidsheath,.03));
    BIO.put('spbraidstraw',[px,py-.05,pz],qEuler(rr(-.06,.06),yaw,rr(-.06,.06)),[sw,sh,sw],pickC(PAL.braidstraw,.03));st.braidstraw++;}});
  // STEAM-LEAD WAX BLADDER: warm-amber translucent wax-bladder clusters along steaming polynya shore-leads, springs & warm braid bars
  BIO.range=760;
  cellPass(R,seed,4.2,35,Lv.floor[1]*1.7,keep,(x,y,z,lv)=>{if(fieldAt(x,z))return;
   const w=lead?lead(x,z):smooth(1.5,4,braid(x,z))*smooth(18,5,braid(x,z))*(1-smooth(.2,.42,slope(x,z)))*smooth(8,14,heat(x,z));
   if(w<=.02||rng()>w*(lv===2?.78:.45)*q)return;
   const cs=rr(.32,.68),yaw=rr(0,TAU),nb=lv===2?ri(2,4):ri(1,2);
   BIO.put('spsteamcollar',[x,y+.02,z],qEuler(0,yaw,0),[cs,cs*.8,cs],pickC(PAL.steamcollar,.03));
   for(let k=0;k<nb;k++){const a=k/nb*TAU+yaw,r=k?cs*rr(.18,.42):0,bx=x+Math.cos(a)*r,bz=z+Math.sin(a)*r;if(BIO.mask(bx,bz)<=0||keep(bx,bz)<=0)continue;
    const by=Y(bx,bz),bh=rr(.24,.58),br=bh*rr(.55,.78);
    BIO.put('spsteambladder',[bx,by-.02,bz],qEuler(rr(-.12,.12),rr(0,TAU),rr(-.12,.12)),[br,bh,br],pickC(PAL.steambladder,.03));}
   st.polynyabladder++;});
  // THE SEDGE & CUSHION MOSS: on the risers and uncut ground off the cultivated treads
  BIO.range=650;
  cellPass(R,seed,2.6,33,Lv.floor[1],keep,(x,y,z,lv)=>{if(fieldAt(x,z))return;const a=.35*(1-smooth(.45,.7,slope(x,z)))*q;if(rng()>a)return;
   const s=rr(.3,.6);BIO.put('spsedge',[x,y-.05,z],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[s,s*rr(.9,1.3),s],pickC(PAL.sedge,.03));st.sedge++;});
  cellPass(R,seed,4.8,36,Lv.floor[1],keep,(x,y,z,lv)=>{if(fieldAt(x,z))return;const a=(lv===2?.34:.15)*(1-smooth(.48,.74,slope(x,z)))*q;if(rng()>a)return;
   const s=rr(.14,.38);BIO.put('spcushion',[x,y-.03,z],qEuler(rr(-.1,.1),rr(0,TAU),rr(-.1,.1)),[s,s*rr(.5,.8),s],pickC(PAL.cushion,.03));st.cushion++;});
  // UPLAND TERRACE MARGIN XENO TRANSITION (station 1): frost-polygon cord-ribs and rime-feather wirebushes on uncultivated upper slopes
  if(!isPoly){BIO.range=700;
   cellPass(R,seed,8.4,37,Lv.floor[1]*1.3,keep,(x,y,z,lv)=>{if(fieldAt(x,z)||braid(x,z)<65)return;const a=(lv===2?.38:.18)*(1-smooth(.38,.65,slope(x,z)))*q;if(rng()>a)return;
    const s=rr(.22,.44),yaw=rr(0,TAU);
    BIO.put('sppolyrib',[x,y-.03,z],qEuler(rr(-.08,.08),yaw,rr(-.08,.08)),[s*1.7,s*.55,s*.72],pickC(PAL.polyrib,.03));
    BIO.put('sppolynode',[x+Math.cos(yaw)*s*.5,y-.02,z-Math.sin(yaw)*s*.5],qEuler(0,yaw,0),[s*.34,s*.3,s*.34],pickC(PAL.polynode,.03));st.polygonrib++;});
   cellPass(R,seed,8.8,38,Lv.floor[1]*1.3,keep,(x,y,z,lv)=>{if(fieldAt(x,z)||braid(x,z)<55)return;const a=(lv===2?.36:.18)*(1-smooth(.42,.68,slope(x,z)))*q;if(rng()>a)return;
    const s=rr(.3,.62),yaw=rr(0,TAU);
    BIO.put('sprimestem',[x,y-.04,z],qEuler(0,yaw,0),[s*.48,s*.55,s*.48],pickC(PAL.rimestem,.03));
    BIO.put('sprimebush',[x,y-.04,z],qEuler(rr(-.06,.06),yaw,rr(-.06,.06)),[s*1.1,s,s*1.1],pickC(PAL.rimebush,.03));st.rimefeatherbush++;});}
 }finally{BIO.range=prevR;}
 return st;};
})();
