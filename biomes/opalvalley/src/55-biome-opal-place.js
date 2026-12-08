// ================================================================= OPAL VALLEY — placement (PLAN.md sections 3.2 and 6)
// OPAL.buildKin(R, q, o): the Xanadu kin (OPAL.KIN; and a station's edge species, OPAL.EDGE) on the station's ground: each species a cell pass, every
// cell seeded from KRAND.cell(seed, ix, iz) (never from how many draws came before it), its builder's stream reseeded from the same hash; the tree
// made and grown by its SOURCE kit's builder (BIO.kin: make, grow), heroes near the spine, the far tier beyond (the builder's own impostors).
// OPAL.buildOwn(R, q, o): the kit's own plants (cushion, fern, pad, chalice, tussock). Both read the fields wet, rock, slope, upland, mist, flow, cold,
// ice (BIO.field) and the host's o.station (the key), o.keep(x, z) (0 where the host keeps the ground bare: the diggings, the sites), o.water(x, z)
// and o.ground(x, z) (BIO.host's). Nothing roots on the ice or in the water (BIO.mask). Returns the counts.
(function(){const {TAU,clamp,smooth,reseed,rng,rr,ri,qEuler}=BIO.fn,C=OPAL.C,PAL=OPAL.PAL;
const pickC=(a,j)=>{const c=C(a[Math.floor(rng()*a.length)%a.length]);if(j)c.offsetHSL(rr(-j,j)*.3,rr(-j,j),rr(-j,j));return c;};
const Y=(x,z)=>BIO.host.terrainH(x,z);
const F=n=>(x,z)=>BIO.field(n,x,z);
// where a ground kind is, 0..1, from the fields (55's own words for PLAN.md section 3.2's "terrace zone")
const GROUND={
 forest:(x,z)=>smooth(.85,.55,F('upland')(x,z))*smooth(.5,.3,F('rock')(x,z))*smooth(.35,.55,F('wet')(x,z))*smooth(.92,.8,F('wet')(x,z)),
 shore:(x,z)=>smooth(.7,.85,F('wet')(x,z))*smooth(.4,.2,F('upland')(x,z))*smooth(.45,.25,F('rock')(x,z)),
 dry:(x,z)=>smooth(.75,.5,F('wet')(x,z))*smooth(.55,.3,F('rock')(x,z))*smooth(.8,.5,F('upland')(x,z)),
 rim:(x,z)=>smooth(.12,.35,F('mist')(x,z))*smooth(.7,.45,F('rock')(x,z)),
 mist:(x,z)=>smooth(.3,.55,F('mist')(x,z))*smooth(.6,.4,F('rock')(x,z)),
 fan:(x,z)=>smooth(.45,.25,F('rock')(x,z))*smooth(.7,.4,F('upland')(x,z))};
OPAL.GROUND=GROUND;
// 5-stage botanical allometry (seedling, sapling, juvenile, mature, veteran) applied to source tree records before grow()
const STAGES=['seedling','sapling','juvenile','mature','veteran'];
const pickStage=(u,near)=>{if(!near)return u<.22?'juvenile':u<.78?'mature':'veteran';
 return u<.10?'seedling':u<.25?'sapling':u<.46?'juvenile':u<.80?'mature':'veteran';};
const applyStage=(T,y,stg)=>{if(!T||typeof T!=='object')return;T.stage=stg;
 if(stg==='seedling'){if(T.H!=null)T.H=Math.max(3.2,T.H*rr(.16,.24));if(T.rb!=null)T.rb=Math.max(.08,T.rb*rr(.16,.22));if(T.crownR!=null)T.crownR=Math.max(.75,T.crownR*rr(.22,.32));if(T.y0!=null)T.y0=y-.06;}
 else if(stg==='sapling'){if(T.H!=null)T.H=Math.max(4.4,T.H*rr(.32,.46));if(T.rb!=null)T.rb=Math.max(.12,T.rb*rr(.28,.40));if(T.crownR!=null)T.crownR=Math.max(1.1,T.crownR*rr(.34,.48));if(T.y0!=null)T.y0=y-.14;}
 else if(stg==='juvenile'){if(T.H!=null)T.H=Math.max(5.8,T.H*rr(.56,.74));if(T.rb!=null)T.rb*=rr(.46,.62);if(T.crownR!=null)T.crownR*=rr(.52,.66);if(T.y0!=null)T.y0=y-.24;}
 else if(stg==='veteran'){if(T.H!=null)T.H*=rr(1.10,1.32);if(T.rb!=null)T.rb*=rr(1.28,1.58);if(T.crownR!=null)T.crownR*=rr(1.16,1.38);}
 else{if(T.H!=null)T.H*=rr(.88,1.08);if(T.rb!=null)T.rb*=rr(.88,1.08);if(T.crownR!=null)T.crownR*=rr(.90,1.08);}};
const grow=(K,x,z,seedH,lv,st,label,stg)=>{const y=Y(x,z);reseed(seedH);const T=K.make(x,y,z);applyStage(T,y,stg);
 const lvUse=lv===0?0:(T.H!=null&&T.H<5.8?2:lv);const o0=BIO.owner;BIO.owner=[x,z];
 try{K.grow(T,lvUse);st[label]=(st[label]==null?0:st[label])+1;st.trees++;if(st.stages)st.stages[stg]=(st.stages[stg]==null?0:st.stages[stg])+1;}
 catch(e){BIO.err(label+': '+(e.stack||e));st.errors++;}finally{BIO.owner=o0;}};
OPAL.KINS={};   /* the kin made on this page, by key (BIO.kin's records: what the inspector names) */
OPAL.buildKin=function(R,q,o){o=o||{};q=q==null?1:q;R=R==null?2500:R;
 const st={trees:0,errors:0,missing:[],stages:{seedling:0,sapling:0,juvenile:0,mature:0,veteran:0}},keep=o.keep||(()=>1),Lv=BIO.LOD(),c0=BIO.center();
 const list=OPAL.KIN.filter(k=>k.zone[o.station]).map(k=>({k,w:k.zone[o.station],cell:o.cell==null?36:o.cell})).concat((OPAL.EDGE[o.station]||[]).map(k=>({k,w:k.w,cell:44})));
 list.forEach(({k,w,cell},si)=>{const K=OPAL.KINS[k.key]||BIO.kin(k.from,Object.assign({key:k.key,name:k.name,tags:k.tags||{}},k.delta||{}));if(!K){st.missing.push(k.from);return;}OPAL.KINS[k.key]=K;
  const seed=KRAND.child(1000057,'opalvalley/kin/'+k.key),N=Math.ceil(2*R/cell),gf=GROUND[k.ground],c1=BIO.cur;BIO.cur='opalvalley/kin';
  for(let iz=0;iz<N;iz++)for(let ix=0;ix<N;ix++){const cx=c0[0]-R+(ix+.5)*cell,cz=c0[1]-R+(iz+.5)*cell;if(Math.hypot(cx-c0[0],cz-c0[1])>R)continue;
   reseed(KRAND.cell(seed,ix,iz));const x=cx+rr(-.45,.45)*cell,z=cz+rr(-.45,.45)*cell;
   const a=.3*w*q*gf(x,z)*(1-F('ice')(x,z))*smooth(.4,.62,BIO.fn.fbm(x*.0035,z*.0035,700+si,2));   /* groves, with meadow between */if(rng()>a||BIO.mask(x,z)<=0||keep(x,z)<=0||F('ice')(x,z)>.25)continue;
   const ld=BIO.lodD(x,z),lv=ld<Lv.hero?2:ld<Lv.mid?1:0,uStg=KRAND.unit(KRAND.hash(seed,ix,iz,19)),stg=pickStage(uStg,ld<Lv.mid);
   grow(K,x,z,KRAND.hash(seed,ix,iz,11),lv,st,k.key,stg);if(st.errors>3)break;
   /* conspecific seed-parent dispersal halo around near-camera mature and veteran elders */
   if(ld<Lv.hero&&(stg==='mature'||stg==='veteran')&&KRAND.unit(KRAND.hash(seed,ix,iz,23))<(stg==='veteran'?.44:.28)){
    const nKids=stg==='veteran'&&KRAND.unit(KRAND.hash(seed,ix,iz,29))<.38?2:1;
    for(let ki=0;ki<nKids;ki++){reseed(KRAND.hash(seed,ix,iz,37+ki*13));const ka=rr(0,TAU),kd=rr(3.4,7.6),kx=x+Math.cos(ka)*kd,kz=z+Math.sin(ka)*kd;
     if(Math.hypot(kx-c0[0],kz-c0[1])>R||BIO.mask(kx,kz)<=0||keep(kx,kz)<=0||F('ice')(kx,kz)>.25||gf(kx,kz)<.08)continue;
     grow(K,kx,kz,KRAND.hash(seed,ix,iz,53+ki*17),1,st,k.key,KRAND.unit(KRAND.hash(seed,ix,iz,61+ki))<.56?'seedling':'sapling');}}}
  BIO.cur=c1;});
 return st;};
OPAL.buildOwn=function(R,q,o){o=o||{};q=q==null?1:q;R=R==null?2500:R;const S=o.station,keep=o.keep||(()=>1),water=o.water||(()=>-1e9),heat=o.heat||(()=>10),bare=o.bare||(()=>0);   /* bare: the host's sinter crust, 0..1 */
 const st={cushions:0,ferns:0,pads:0,chalices:0,tussock:0,cryospire:0,sintercandelabra:0,nacrepagoda:0,ownStages:{seedling:0,sapling:0,juvenile:0,mature:0,veteran:0}},seed=KRAND.child(1000059,'opalvalley/own');
 const wet=F('wet'),rock=F('rock'),slope=F('slope'),cold=F('cold'),mist=F('mist'),up=F('upland'),ice=F('ice');
 const Lv=BIO.LOD(),c0=BIO.center();
 const snoutApron=(px,pz)=>S==='glacier'&&px>-324&&Math.abs(pz)<286;
 const okPt=(px,pz)=>Math.hypot(px-c0[0],pz-c0[1])<=R&&BIO.mask(px,pz)>0&&keep(px,pz)>0&&ice(px,pz)<=.15&&!snoutApron(px,pz);
 const cellPass=(cell,salt,maxD,fn,dry)=>{const N=Math.ceil(R*2/cell);for(let iz=0;iz<N;iz++)for(let ix=0;ix<N;ix++){
  const x=c0[0]-R+(ix+.5)*cell,z=c0[1]-R+(iz+.5)*cell;if(Math.hypot(x-c0[0],z-c0[1])>R)continue;const ld=BIO.lodD(x,z);if(ld>maxD)continue;
  reseed(KRAND.cell(seed+salt,ix,iz));const px=x+rr(-.5,.5)*cell,pz=z+rr(-.5,.5)*cell;if(dry!==false&&!okPt(px,pz))continue;
  fn(px,Y(px,pz),pz,ld<Lv.floor[0]?2:ld<Lv.floor[1]?1:0,ld);}};
 const at=k=>OPAL.byKey[k]&&OPAL.byKey[k].tags.zone.indexOf(S)>=0;
 // SILICA CUSHION: the moraines and the ice's margins, the cold open ground
 if(at('silicacushion'))cellPass(3.2,1,Lv.floor[1],(x,y,z,lv)=>{const a=.28*q*smooth(.4,.75,cold(x,z))*(1-smooth(.3,.6,rock(x,z)))*smooth(.9,.6,wet(x,z))*(1-ice(x,z));if(rng()>a)return;
  const n=lv===2?ri(1,4):1;for(let k=0;k<n;k++){const ang=rr(0,TAU),d=k?rr(.3,1.2):0,px=x+Math.cos(ang)*d,pz=z+Math.sin(ang)*d;if(!okPt(px,pz))continue;const s=rr(.12,.64);
   BIO.put('opcushion',[px,Y(px,pz)-.03,pz],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[s,s*rr(.5,.8),s],pickC(PAL.cushion,.02));st.cushions++;}});
 // PRISM FERN: the falls' mist and the canyon's damp shade, off the open water
 if(at('prismfern'))cellPass(2.6,2,Lv.floor[1],(x,y,z,lv)=>{const a=.3*q*Math.max(smooth(.25,.6,mist(x,z)),.35*smooth(.75,.9,wet(x,z)))*(1-smooth(.55,.8,rock(x,z)))*(1-smooth(.2,.5,bare(x,z)))*smooth(.42,.58,BIO.fn.fbm(x*.03,z*.03,741,2));if(rng()>a)return;   /* in the damp margins' patches, never on the bare sinter crust */
  const n=lv===2?ri(1,3):1;for(let k=0;k<n;k++){const ang=rr(0,TAU),d=k?rr(.3,1):0,px=x+Math.cos(ang)*d,pz=z+Math.sin(ang)*d;if(!okPt(px,pz))continue;const s=rr(.36,.96);
   BIO.put('opfern',[px,Y(px,pz)-.04,pz],qEuler(0,rr(0,TAU),0),[s,s*rr(.8,1.2),s],pickC(PAL.fern,.03),{n:[0,1,0],c2:pickC(PAL.fernC2,.02)});st.ferns++;}});
 // OPAL LOTUS PAD: on the lakes' still margins (water 0.4-2.5 m deep over the bed), floating at the water's level
 if(at('opalpad'))cellPass(2.2,3,Lv.floor[1],(x,y,z,lv)=>{const w=water(x,z);if(w<-1e8)return;const d=w-y;if(d<.4||d>2.5)return;
  const a=.2*q*smooth(2.5,1.2,d)*(o.lake?o.lake(x,z):1)*smooth(.45,.6,BIO.fn.fbm(x*.02,z*.02,733,2));if(rng()>a)return;   /* rafts, not a carpet */const n=lv===2?ri(2,6):1;
  for(let k=0;k<n;k++){const ang=rr(0,TAU),r=k?rr(.6,2.2):0,px=x+Math.cos(ang)*r,pz=z+Math.sin(ang)*r,ww=water(px,pz);if(ww<-1e8||ww-Y(px,pz)<.3)continue;const s=rr(.5,1.4);
   BIO.put('oppad',[px,ww+.03,pz],qEuler(0,rr(0,TAU),0),[s,1,s],pickC(PAL.pad,.03),{n:[0,1,0],c2:pickC(PAL.padC2,.02)});st.pads++;
   if(lv===2&&k===0&&rng()<.35)BIO.put('opirislily',[px,ww+.08,pz],qEuler(0,rr(0,TAU),0),[s*.38,s*.42,s*.38],pickC(PAL.nacrebell,.03),{n:[0,1,0],c2:pickC(PAL.padC2,.02)});}},false);
 // SINTER CHALICE: the warm sinter by the seeps (20-45 degC) and the falls' mist (multi-stage sprout to mature cup)
 if(at('sinterchalice'))cellPass(9,4,Lv.mid,(x,y,z,lv)=>{const T=heat(x,z),a=.4*q*Math.max(smooth(18,26,T)*smooth(48,38,T),.25*smooth(.35,.6,mist(x,z))*smooth(.5,.62,BIO.fn.fbm(x*.008,z*.008,742,2)))*(1-smooth(.4,.7,rock(x,z)));if(rng()>a)return;   /* round the seeps, and a few stands in the mist */
  const h=rr(.55,3.2),r=h*rr(.34,.56),c=pickC(PAL.chalice,.02);BIO.put('opstalk',[x,y-.05,z],qEuler(rr(-.06,.06),rr(0,TAU),rr(-.06,.06)),[h*.48,h,h*.48],pickC(PAL.stalk,.03));
  BIO.put('opchalice',[x,y+h*.96,z],qEuler(rr(-.1,.1),rr(0,TAU),rr(-.1,.1)),[r,r*.78,r],c);st.chalices++;});
 // TUSSOCK: the open ground everywhere, thinning on rock, with the cold, on the warm ground and on the ice
 cellPass(3,5,Lv.floor[1],(x,y,z,lv)=>{const a=(o.grass==null?.5:o.grass)*(1-smooth(.35,.7,rock(x,z)))*(1-.6*smooth(.8,1,cold(x,z)))*smooth(30,18,heat(x,z))*(1-ice(x,z))*(.45+.5*wet(x,z))*q;if(rng()>a)return;
  const s=rr(.26,.74);BIO.put('optuss',[x,y-.05,z],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[s,s*rr(.9,1.4),s],pickC(PAL.tussock,.03));st.tussock++;});
 // POTCH ROCK-LICHEN & GLACIAL OPAL-BELL (stalk + nodding translucent bell whorl on glacier & upperbed)
 if(at('glacierlichen'))cellPass(5.2,6,Lv.floor[0],(x,y,z,lv)=>{const a=.35*q*smooth(.35,.7,cold(x,z))*smooth(.25,.65,rock(x,z))*(1-ice(x,z));if(rng()>a)return;
  const s=rr(.2,.6);BIO.put('opglacierlichen',[x,y+.02,z],qEuler(rr(-.15,.15),rr(0,TAU),rr(-.15,.15)),[s,s*.45,s],pickC(PAL.glacierlichen,.03));st.glacierlichen=(st.glacierlichen==null?0:st.glacierlichen)+1;});
 if(at('icebell'))cellPass(5.8,7,Lv.floor[0],(x,y,z,lv)=>{const a=.32*q*smooth(.35,.75,cold(x,z))*smooth(.45,.8,wet(x,z))*(1-ice(x,z))*(1-smooth(.5,.75,rock(x,z)));if(rng()>a)return;
  const h=rr(.32,.68),nb=lv===2?ri(2,3):1;BIO.put('opstalk',[x,y-.03,z],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[.18*h,h,.18*h],pickC(PAL.silicasedge,.03));
  for(let b=0;b<nb;b++){const ba=b/nb*TAU+rr(-.2,.2),bs=h*rr(.30,.42);BIO.put('opicebell',[x+Math.cos(ba)*h*.12,y+h*(.78+.14*(b/nb)),z+Math.sin(ba)*h*.12],qEuler(.22,ba,0),[bs,bs*1.15,bs],pickC(PAL.icebell,.03));}
  st.icebell=(st.icebell==null?0:st.icebell)+1;});
 // GLASS-EDGE SEDGE & HYALITE SCOURING-RUSH (jointed silica culms + nodal whorl collars)
 if(at('silicasedge'))cellPass(4.8,8,Lv.floor[0],(x,y,z,lv)=>{const a=.34*q*smooth(.6,.88,wet(x,z))*(1-smooth(.4,.7,rock(x,z)))*(1-ice(x,z));if(rng()>a)return;
  const s=rr(.35,.85);BIO.put('opsedge',[x,y-.04,z],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[s*.9,s*rr(1.0,1.4),s*.9],pickC(PAL.silicasedge,.03));st.silicasedge=(st.silicasedge==null?0:st.silicasedge)+1;});
 if(at('hyalitehorsetail'))cellPass(5.8,9,Lv.floor[0],(x,y,z,lv)=>{const a=.3*q*smooth(.55,.85,wet(x,z))*(1-smooth(.45,.7,rock(x,z)))*(1-ice(x,z));if(rng()>a)return;
  const n=lv===2?ri(2,3):1;for(let k=0;k<n;k++){const px=x+rr(-.55,.55),pz=z+rr(-.55,.55);if(!okPt(px,pz))continue;const h=rr(.48,1.15),py=Y(px,pz);
   BIO.put('ophorsetail',[px,py-.03,pz],qEuler(rr(-.07,.07),rr(0,TAU),rr(-.07,.07)),[h*.55,h,h*.55],pickC(PAL.horsetail,.03));
   if(lv===2)BIO.put('opchalice',[px,py+h*.62,pz],qEuler(0,rr(0,TAU),0),[h*.14,h*.12,h*.14],pickC(PAL.silicasedge,.02));}
  st.hyalitehorsetail=(st.hyalitehorsetail==null?0:st.hyalitehorsetail)+1;});
 // NACRE MIST-BEGONIA, FIRE-OPAL SUNDEW, CALCITE-PLUME REED & PEACOCK-SHEEN MOSS
 if(at('mistbegonia'))cellPass(5.4,10,Lv.floor[0],(x,y,z,lv)=>{const a=.34*q*Math.max(smooth(.2,.55,mist(x,z)),smooth(.65,.9,wet(x,z))*.4)*(1-smooth(.5,.8,rock(x,z)));if(rng()>a)return;
  const s=rr(.24,.56),nl=lv===2?2:1;for(let k=0;k<nl;k++){const la=k/nl*TAU+rr(-.2,.2),r=k?s*.34:0;
   BIO.put('opmistbegonia',[x+Math.cos(la)*r,y+.01+k*.03,z+Math.sin(la)*r],qEuler(.18,la,rr(-.1,.1)),[s*(1-.14*k),s*.65,s*(1-.14*k)],pickC(PAL.mistbegonia,.03));}
  if(lv===2&&rng()<.45)BIO.put('opirislily',[x,y+s*.28,z],qEuler(0,rr(0,TAU),0),[s*.55,s*.6,s*.55],pickC(PAL.nacrebell,.03),{n:[0,1,0],c2:pickC(PAL.fernC2,.02)});
  st.mistbegonia=(st.mistbegonia==null?0:st.mistbegonia)+1;});
 if(at('opalsundew'))cellPass(6.2,11,Lv.floor[0],(x,y,z,lv)=>{const a=.28*q*smooth(.58,.88,wet(x,z))*(1-smooth(.4,.65,rock(x,z)))*(1-ice(x,z));if(rng()>a)return;
  const s=rr(.16,.36);BIO.put('opsundew',[x,y+.01,z],qEuler(0,rr(0,TAU),0),[s,s*.65,s],pickC(PAL.sundew,.03));
  if(lv===2&&rng()<.65)BIO.put('opirislily',[x,y+s*.16,z],qEuler(0,rr(0,TAU),0),[s*.65,s*.45,s*.65],pickC(PAL.firebract,.03),{n:[0,1,0],c2:pickC(PAL.padC2,.02)});
  st.opalsundew=(st.opalsundew==null?0:st.opalsundew)+1;});
 if(at('sinterreed'))cellPass(5.6,12,Lv.floor[0],(x,y,z,lv)=>{const a=.32*q*smooth(.72,.92,wet(x,z))*(1-smooth(.4,.7,rock(x,z)));if(rng()>a)return;
  const h=rr(1.1,2.0);BIO.put('opreed',[x,y-.05,z],qEuler(rr(-.06,.06),rr(0,TAU),rr(-.06,.06)),[h*.55,h,h*.55],pickC(PAL.sinterreed,.03));st.sinterreed=(st.sinterreed==null?0:st.sinterreed)+1;});
 if(at('peacockmoss'))cellPass(5.2,13,Lv.floor[0],(x,y,z,lv)=>{const a=.32*q*Math.max(smooth(.2,.55,mist(x,z)),smooth(.5,.8,wet(x,z))*.45)*(1-ice(x,z));if(rng()>a)return;
  const s=rr(.22,.65);BIO.put('oppeacockmoss',[x,y-.03,z],qEuler(rr(-.1,.1),rr(0,TAU),rr(-.1,.1)),[s,s*.45,s],pickC(PAL.peacockmoss,.03));st.peacockmoss=(st.peacockmoss==null?0:st.peacockmoss)+1;});
 // HARLEQUIN BRACT-LILY, POTCH-SHELF BRACKET, CHALCEDONY HEATH, SPRAY-LACE LIVERWORT & THRESHOLD PRISM-GINGER
 if(at('firebract'))cellPass(6.8,14,Lv.floor[0],(x,y,z,lv)=>{const a=.3*q*Math.max(smooth(.18,.5,mist(x,z)),smooth(.35,.65,rock(x,z))*.45)*(1-ice(x,z));if(rng()>a)return;
  const s=rr(.30,.68);BIO.put('opstalk',[x,y-.03,z],qEuler(0,rr(0,TAU),0),[s*.32,s*1.25,s*.32],pickC(PAL.horsetail,.03));
  BIO.put('opfirebract',[x,y+s*.65,z],qEuler(rr(-.1,.1),rr(0,TAU),rr(-.1,.1)),[s*.72,s*.85,s*.72],pickC(PAL.firebract,.03));
  if(lv===2)BIO.put('opirislily',[x,y+s*1.08,z],qEuler(0,rr(0,TAU),0),[s*.62,s*.55,s*.62],pickC(PAL.nacrebell,.03),{n:[0,1,0],c2:pickC(PAL.padC2,.02)});
  st.firebract=(st.firebract==null?0:st.firebract)+1;});
 if(at('aditfungus'))cellPass(7.2,15,Lv.floor[0],(x,y,z,lv)=>{const a=.28*q*smooth(.25,.65,rock(x,z))*Math.max(.35,wet(x,z));if(rng()>a)return;
  const s=rr(.2,.5);BIO.put('opaditfungus',[x,y+.04,z],qEuler(rr(-.12,.12),rr(0,TAU),rr(-.12,.12)),[s,s*.65,s],pickC(PAL.aditfungus,.03));st.aditfungus=(st.aditfungus==null?0:st.aditfungus)+1;});
 if(at('chalcedonyheath'))cellPass(6.0,16,Lv.floor[0],(x,y,z,lv)=>{const a=.32*q*smooth(.75,.35,wet(x,z))*(1-smooth(.45,.75,rock(x,z)))*(1-ice(x,z));if(rng()>a)return;
  const s=rr(.26,.62);BIO.put('opheath',[x,y-.04,z],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[s,s*.65,s],pickC(PAL.heath,.03));st.chalcedonyheath=(st.chalcedonyheath==null?0:st.chalcedonyheath)+1;});
 if(at('cataractcurtain'))cellPass(5.8,17,Lv.floor[0],(x,y,z,lv)=>{const a=.34*q*Math.max(smooth(.25,.6,mist(x,z)),smooth(.7,.92,wet(x,z))*.45);if(rng()>a)return;
  const s=rr(.28,.7);BIO.put('opcurtain',[x,y+.01,z],qEuler(rr(-.15,.15),rr(0,TAU),rr(-.15,.15)),[s,s*.4,s],pickC(PAL.curtain,.03));st.cataractcurtain=(st.cataractcurtain==null?0:st.cataractcurtain)+1;});
 if(at('riftginger'))cellPass(6.2,18,Lv.floor[0],(x,y,z,lv)=>{const a=.34*q*smooth(.45,.82,wet(x,z))*(1-smooth(.45,.75,rock(x,z)));if(rng()>a)return;
  const h=rr(.70,1.45);BIO.put('opstalk',[x,y-.03,z],qEuler(rr(-.06,.06),rr(0,TAU),rr(-.06,.06)),[h*.26,h*.75,h*.26],pickC(PAL.horsetail,.03));
  BIO.put('opginger',[x,y+h*.52,z],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[h*.28,h*.52,h*.28],pickC(PAL.riftginger,.03));
  if(lv===2)BIO.put('opprismribbon',[x,y+h*.18,z],qEuler(0,rr(0,TAU),0),[h*.52,h*.48,h*.52],pickC(PAL.prismcurtain,.03),{n:[0,1,0],c2:pickC(PAL.prismcurtainC2,.02)});
  st.riftginger=(st.riftginger==null?0:st.riftginger)+1;});

 // ---------------------------------------------------------------- 3 ARCHITECTURAL EXTREME-CLIMATE OPAL SPECIES (ALL 5 GROWTH STAGES + DISPERSAL HALOS)
 // 1. CRYOSPIRE (glacier & upperbed periglacial moraines & cold meltwater tarn bars: translucent hyalite glasshouse pagoda across 5 growth stages)
 const putCryo=(px,py,pz,stg,lv)=>{
  const H=stg==='seedling'?rr(.42,.68):stg==='sapling'?rr(1.10,1.72):stg==='juvenile'?rr(2.05,2.95):stg==='mature'?rr(3.25,4.55):rr(4.65,5.85);
  const tiers=stg==='seedling'?2:stg==='sapling'?3:stg==='juvenile'?4:stg==='mature'?6:7;
  const rb=H*(stg==='seedling'?.46:stg==='veteran'?.34:.30);
  BIO.put('opcushion',[px,py-.04,pz],qEuler(0,rr(0,TAU),0),[rb*1.05,rb*.36,rb*1.05],pickC(PAL.cushion,.02));
  BIO.put('opstalk',[px,py-.04,pz],qEuler(rr(-.03,.03),rr(0,TAU),rr(-.03,.03)),[rb*.38,H*.96,rb*.38],pickC(PAL.cryocore,.03));
  for(let t=0;t<tiers;t++){const f=tiers===1?.5:t/(tiers-1),ty=py+H*(.14+.76*f),tr=rb*(1.04-.64*Math.pow(f,.88));
   BIO.put('ophyalitebract',[px,ty,pz],qEuler(rr(-.06,.06),t*1.18+rr(-.15,.15),rr(-.06,.06)),[tr,tr*(.72+.32*f),tr],pickC(PAL.cryospire,.03));
   if(lv>=1&&(t%2===0||t===tiers-1))BIO.put('opirislily',[px,ty+tr*.16,pz],qEuler(0,t*1.7,0),[tr*.74,tr*.58,tr*.74],pickC(PAL.cryocore,.03),{n:[0,1,0],c2:pickC(PAL.cushionC2,.02)});}
  BIO.put('opicebell',[px,py+H*.96,pz],qEuler(Math.PI,rr(0,TAU),0),[rb*.28,rb*.44,rb*.28],pickC(PAL.cryocore,.03));
  if(stg==='veteran'){for(let d=0;d<2;d++){const da=rr(0,TAU),dr=rb*rr(.88,1.28),dx=px+Math.cos(da)*dr,dz=pz+Math.sin(da)*dr;if(!okPt(dx,dz))continue;
   const dh=H*rr(.38,.56),dy=Y(dx,dz);BIO.put('opstalk',[dx,dy-.03,dz],qEuler(0,da,0),[rb*.22,dh*.92,rb*.22],pickC(PAL.cryocore,.02));
   for(let t2=0;t2<3;t2++){const f2=t2/2;BIO.put('ophyalitebract',[dx,dy+dh*(.16+.68*f2),dz],qEuler(0,da+t2,0),[rb*.48*(1-.5*f2),rb*.38,rb*.48*(1-.5*f2)],pickC(PAL.cryospire,.03));}}}
  st.cryospire++;st.ownStages[stg]++;};
 if(at('cryospire'))cellPass(S==='glacier'?16:22,21,Lv.mid,(x,y,z,lv,ld)=>{
  const coldW=S==='glacier'?smooth(.30,.75,cold(x,z)):Math.max(smooth(.10,.50,cold(x,z)),.72*smooth(.58,.88,wet(x,z))*smooth(.45,.15,up(x,z)),.48*smooth(.16,.46,up(x,z)));
  const a=(S==='glacier'?.42:.28)*q*coldW*(1-smooth(.55,.82,rock(x,z)))*(1-smooth(.65,.92,slope(x,z)))*smooth(.36,.64,BIO.fn.fbm(x*.012,z*.012,811,2));
  if(rng()>a)return;const stg=pickStage(rng(),ld<Lv.floor[1]);putCryo(x,y,z,stg,lv);
  if(ld<Lv.floor[0]&&(stg==='mature'||stg==='veteran')&&rng()<.46){const nk=stg==='veteran'?2:1;
   for(let k=0;k<nk;k++){const ka=rr(0,TAU),kd=rr(2.2,5.2),kx=x+Math.cos(ka)*kd,kz=z+Math.sin(ka)*kd;if(!okPt(kx,kz))continue;
    putCryo(kx,Y(kx,kz),kz,rng()<.58?'seedling':'sapling',1);}}});

 // 2. SINTERCANDELABRA (middlebed & lowerbed steaming thin-crust opaline sinter vents 20..68 degC & geyserite dam rims, across 5 growth stages)
 const putCandelabra=(px,py,pz,stg,lv)=>{
  const H=stg==='seedling'?rr(.55,.88):stg==='sapling'?rr(1.35,2.15):stg==='juvenile'?rr(2.65,3.85):stg==='mature'?rr(4.2,6.3):rr(6.4,8.6);
  const arms=stg==='seedling'?1:stg==='sapling'?2:stg==='juvenile'?3:stg==='mature'?5:7;
  const rb=H*.14;BIO.put('opstalk',[px,py-.08,pz],qEuler(0,rr(0,TAU),0),[rb*2.2,H*.48,rb*2.2],pickC(PAL.sintertree,.02));
  for(let i=0;i<arms;i++){const aa=i/arms*TAU+rr(-.18,.18),sp=arms===1?0:H*rr(.16,.34)*(0.6+0.4*(i%2)),ax=px+Math.cos(aa)*sp,az=pz+Math.sin(aa)*sp;
   const ah=H*(arms===1?.94:rr(.52,.96)),ay=py+H*(arms===1?.02:.24),tilt=arms===1?0:rr(.10,.26);
   BIO.put('opstalk',[ax,ay,az],qEuler(Math.sin(aa)*tilt,aa,-Math.cos(aa)*tilt),[rb*1.35,ah*.76,rb*1.35],pickC(PAL.sintertree,.03));
   const topY=ay+ah*.74,cr=H*(stg==='seedling'?.30:rr(.22,.34));
   BIO.put('opchalice',[ax,topY,az],qEuler(rr(-.06,.06),aa,rr(-.06,.06)),[cr,cr*.72,cr],pickC(PAL.sintercap,.03));
   if(lv>=1&&stg!=='seedling'){BIO.put('opirislily',[ax,topY+cr*.18,az],qEuler(0,aa+.5,0),[cr*.72,cr*.6,cr*.72],pickC(PAL.nacrebell,.03),{n:[0,1,0],c2:pickC(PAL.padC2,.02)});
    if(i%2===0)BIO.put('opprismribbon',[ax,topY-.05,az],qEuler(0,aa,0),[cr*.85,cr*.95,cr*.85],pickC(PAL.prismcurtain,.03),{n:[0,1,0],c2:pickC(PAL.prismcurtainC2,.02)});}}
  st.sintercandelabra++;st.ownStages[stg]++;};
 if(at('sintercandelabra'))cellPass(18,22,Lv.mid,(x,y,z,lv,ld)=>{
  const T=heat(x,z),hotW=Math.max(smooth(19,28,T)*smooth(70,56,T),bare(x,z)*.75,.32*smooth(.35,.65,mist(x,z)));
  const a=.38*q*hotW*(1-smooth(.55,.82,rock(x,z)))*smooth(.36,.64,BIO.fn.fbm(x*.011,z*.011,823,2));
  if(rng()>a)return;const stg=pickStage(rng(),ld<Lv.floor[1]);putCandelabra(x,y,z,stg,lv);
  if(ld<Lv.floor[0]&&(stg==='mature'||stg==='veteran')&&rng()<.44){const ka=rr(0,TAU),kd=rr(2.8,6.2),kx=x+Math.cos(ka)*kd,kz=z+Math.sin(ka)*kd;
   if(okPt(kx,kz))putCandelabra(kx,Y(kx,kz),kz,rng()<.55?'seedling':'sapling',1);}});

 // 3. NACREPAGODA (middlebed, lowerbed & riftmouth waterfall-spray gorges & warm canyon lake margins, across 5 growth stages)
 const putPagoda=(px,py,pz,stg,lv)=>{
  const H=stg==='seedling'?rr(.65,1.05):stg==='sapling'?rr(1.75,2.75):stg==='juvenile'?rr(3.4,5.1):stg==='mature'?rr(5.8,8.5):rr(8.6,11.2);
  const decks=stg==='seedling'?1:stg==='sapling'?2:stg==='juvenile'?3:stg==='mature'?4:5;
  const rb=H*.085;BIO.put('opstalk',[px,py-.10,pz],qEuler(rr(-.05,.05),rr(0,TAU),rr(-.05,.05)),[rb*2.1,H*.94,rb*2.1],pickC(PAL.stalk,.03));
  for(let d=0;d<decks;d++){const f=decks===1?1:(d+1)/decks,dy=py+H*(.42+.52*f),dr=H*(stg==='juvenile'?.22:stg==='veteran'?.36:.30)*(1.18-.48*f);
   const ox=decks>2?Math.cos(d*2.2)*dr*.18:0,oz=decks>2?Math.sin(d*2.2)*dr*.18:0;
   BIO.put('opnacrecap',[px+ox,dy,pz+oz],qEuler(rr(-.06,.06),d*1.4,rr(-.06,.06)),[dr,dr*.44,dr],pickC(PAL.nacrecap,.03));
   if(lv>=1&&stg!=='seedling'){const nc=stg==='veteran'?3:2;for(let c=0;c<nc;c++){const ca=d*1.3+c/nc*TAU,cx=px+ox+Math.cos(ca)*dr*.72,cz=pz+oz+Math.sin(ca)*dr*.72;
    BIO.put('opprismribbon',[cx,dy-.08,cz],qEuler(0,ca,0),[dr*.46,dr*.78,dr*.46],pickC(PAL.prismcurtain,.03),{n:[0,1,0],c2:pickC(PAL.prismcurtainC2,.02)});
    if(lv===2&&c===0)BIO.put('opirislily',[cx,dy-.14,cz],qEuler(0,ca,0),[dr*.32,dr*.36,dr*.32],pickC(PAL.nacrebell,.03),{n:[0,1,0],c2:pickC(PAL.padC2,.02)});}}}
  st.nacrepagoda++;st.ownStages[stg]++;};
 if(at('nacrepagoda'))cellPass(24,23,Lv.mid,(x,y,z,lv,ld)=>{
  const sprayW=Math.max(smooth(.22,.58,mist(x,z)),.55*smooth(.68,.88,wet(x,z))*smooth(.45,.18,up(x,z)));
  const a=(S==='riftmouth'?.44:S==='lowerbed'?.36:.26)*q*sprayW*(1-smooth(.52,.78,rock(x,z)))*smooth(.38,.64,BIO.fn.fbm(x*.009,z*.009,839,2));
  if(rng()>a)return;const stg=pickStage(rng(),ld<Lv.floor[1]);putPagoda(x,y,z,stg,lv);
  if(ld<Lv.floor[0]&&(stg==='mature'||stg==='veteran')&&rng()<.45){const ka=rr(0,TAU),kd=rr(3.2,6.8),kx=x+Math.cos(ka)*kd,kz=z+Math.sin(ka)*kd;
   if(okPt(kx,kz))putPagoda(kx,Y(kx,kz),kz,rng()<.56?'seedling':'sapling',1);}});
 return st;};
})();
