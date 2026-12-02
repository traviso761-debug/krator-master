// ================================================================= HIGH RIFT — placement (PLAN.md sections 4 and 5)
// HRIFT.buildRift(R, q, o): the rift's own life on a station's ground, every cell seeded from KRAND.cell(seed, ix, iz) (never from how many draws came
// before it). o.heat(x, z) the ground's temperature (degC: KTHERM's bake, the host's), o.acid(x, z) 0..1 the acid ground (the springs' and vents'
// alteration), o.grass 0..1 the station's tussock (1 on the mild grabens, less on the horst and the gjar), o.keep(x, z) 0 where the host keeps the ground
// bare. Reads the fields wet, rock, slope, cold, mist, canyon (BIO.field). HRIFT.combs(list, q): the bladed quartz on the fissures' walls, from the host's
// wall points [{x, y, z, nx, nz, s}]. Returns the counts.
(function(){const {TAU,clamp,smooth,reseed,rng,rr,ri,qEuler}=BIO.fn,C=HRIFT.C,PAL=HRIFT.PAL;
const pickC=(a,j)=>{const c=C(a[Math.floor(rng()*a.length)%a.length]);if(j)c.offsetHSL(rr(-j,j)*.3,rr(-j,j),rr(-j,j));return c;};
const Y=(x,z)=>BIO.host.terrainH(x,z);
HRIFT.buildRift=function(R,q,o){o=o||{};q=q==null?1:q;R=R==null?2500:R;
 const st={canes:0,beads:0,worts:0,heath:0,tussock:0,sintercups:0,mirrorlich:0,cinnmoss:0,plumes:0,spindles:0,aufeis:0,bells:0,sulfcrowns:0,horstcush:0,vferns:0,spears:0,amcrust:0},
  seed=KRAND.child(1000019,'highrift/rift'),keep=o.keep||(()=>1),heat=o.heat||(()=>5),acid=o.acid||(()=>0),grass=o.grass==null?1:o.grass;
 const F=n=>(x,z)=>BIO.field(n,x,z),wet=F('wet'),rock=F('rock'),slope=F('slope'),cold=F('cold'),mist=F('mist'),slot=F('canyon');
 const Lv=BIO.LOD(),c0=BIO.center();
 const cellPass=(cell,salt,maxD,fn)=>{const N=Math.ceil(R*2/cell);for(let iz=0;iz<N;iz++)for(let ix=0;ix<N;ix++){
  const x=c0[0]-R+(ix+.5)*cell,z=c0[1]-R+(iz+.5)*cell;if(Math.hypot(x-c0[0],z-c0[1])>R)continue;const ld=BIO.lodD(x,z);if(ld>maxD)continue;
  reseed(KRAND.cell(seed+salt,ix,iz));const px=x+rr(-.5,.5)*cell,pz=z+rr(-.5,.5)*cell;if(BIO.mask(px,pz)<=0||keep(px,pz)<=0)continue;
  fn(px,Y(px,pz),pz,ld<Lv.floor[0]?2:ld<Lv.floor[1]?1:0);}};
 const band=(t,a,b,f)=>smooth(a-f,a+f,t)*smooth(b+f,b-f,t);
 // OPAL CANE: the warm run-off (30-70 degC and wet), and the gja's floor (its still, damp air)
 cellPass(4,1,Lv.mid,(x,y,z,lv)=>{const T=heat(x,z),a=Math.max(band(T,30,70,6)*smooth(.35,.6,wet(x,z)),.12*smooth(.5,.9,slot(x,z))*smooth(.4,.7,wet(x,z)))*(1-smooth(.5,.8,slope(x,z)))*q;
  if(rng()>a)return;const n=lv===2?ri(6,14):lv===1?ri(3,6):2,dead=rng()<.2;
  for(let k=0;k<n;k++){const ang=rr(0,TAU),d=rr(0,.9),px=x+Math.cos(ang)*d,pz=z+Math.sin(ang)*d;if(BIO.mask(px,pz)<=0)continue;const py=Y(px,pz),h=rr(1,2.5),lean=rr(-.18,.18);
   const col=pickC(dead?PAL.opalDead:PAL.opal,.02),qq=qEuler(lean,rr(0,TAU),rr(-.18,.18));BIO.put('hrcane',[px,py-.05,pz],qq,[h,h,h],col);
   if(lv===2)for(let j=1;j<4;j++){const t=j/4;BIO.put('hrnode',[px+Math.sin(lean)*h*t*.0,py+h*t,pz],qq,[.035,.04,.035],col);}st.canes++;}});
 // BEAD CAP: rings on the sinter at 25-50 degC, never in the water, on the flat
 cellPass(2.2,2,Lv.floor[1],(x,y,z,lv)=>{const T=heat(x,z),a=band(T,25,50,4)*(1-smooth(.35,.6,slope(x,z)))*.8*q;if(rng()>a)return;
  const n=lv===2?ri(2,6):1;for(let k=0;k<n;k++){const ang=rr(0,TAU),d=k?rr(.15,.6):0,px=x+Math.cos(ang)*d,pz=z+Math.sin(ang)*d;if(BIO.mask(px,pz)<=0)continue;
   const py=Y(px,pz),s=rr(.05,.3),hs=rr(.3,1.2)*s;if(lv===2)BIO.put('hrbeadstalk',[px,py-.02,pz],qEuler(0,rr(0,TAU),0),[s*.5,hs,s*.5],pickC(PAL.beadStalk,.03));
   BIO.put('hrbead',[px,py+hs*.9,pz],qEuler(rr(-.2,.2),rr(0,TAU),rr(-.2,.2)),[s,s,s],pickC(PAL.bead,.02));st.beads++;}});
 // VERDIGRIS WORT: the acid ground round the springs and the vents, 12-40 degC
 cellPass(3,3,Lv.floor[1],(x,y,z,lv)=>{const a=acid(x,z)*band(heat(x,z),12,40,5)*(1-rock(x,z))*.85*q;if(rng()>a)return;const s=rr(.18,.42);
  BIO.put('hrwort',[x,y-.01,z],qEuler(0,rr(0,TAU),0),[s,s*.8,s],pickC(PAL.verd,.03));
  if(lv>0&&rng()<.4){const h=rr(.3,.6);BIO.put('hrspike',[x,y,z],qEuler(rr(-.1,.1),0,rr(-.1,.1)),[h*.8,h,h*.8],pickC(PAL.verdFlower,.02));}st.worts++;});
 // STEAM HEATH: the warm margins (10-25 degC) and the spray zone (the mist field)
 cellPass(3.5,4,Lv.floor[1]*1.3,(x,y,z,lv)=>{const T=heat(x,z),a=Math.max(band(T,10,25,3),.7*smooth(.25,.6,mist(x,z)))*(1-smooth(.4,.75,rock(x,z)))*.75*q;if(rng()>a)return;
  const n=lv===2?ri(2,5):1;for(let k=0;k<n;k++){const ang=rr(0,TAU),d=k?rr(.3,1.1):0,px=x+Math.cos(ang)*d,pz=z+Math.sin(ang)*d;if(BIO.mask(px,pz)<=0)continue;const s=rr(.35,.8);
   BIO.put('hrheath',[px,Y(px,pz)-.04,pz],qEuler(0,rr(0,TAU),0),[s,s*.7,s],pickC(PAL.heath,.03));st.heath++;}});
 // TUSSOCK: the cold ground between, thinning on rock and with the cold, gone on hot ground
 cellPass(3,5,Lv.floor[1],(x,y,z,lv)=>{const a=grass*.5*(1-smooth(.35,.7,rock(x,z)))*(1-.6*smooth(.75,1,cold(x,z)))*smooth(18,8,heat(x,z))*(.5+.6*wet(x,z))*q;if(rng()>a)return;
  const s=rr(.3,.7);BIO.put('hrtuss',[x,y-.05,z],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[s,s*rr(.9,1.4),s],pickC(PAL.tussock,.03));st.tussock++;});
 // SINTER CUP: rimstone lips and wet sinter steps (35-65 degC, wet)
 cellPass(3.4,6,Lv.floor[1],(x,y,z,lv)=>{const a=band(heat(x,z),35,65,5)*smooth(.25,.55,wet(x,z))*(1-smooth(.4,.7,slope(x,z)))*.75*q;if(rng()>a)return;
  const n=lv===2?ri(2,4):1;for(let k=0;k<n;k++){const ang=rr(0,TAU),d=k?rr(.2,.7):0,px=x+Math.cos(ang)*d,pz=z+Math.sin(ang)*d;if(BIO.mask(px,pz)<=0)continue;
   const py=Y(px,pz),s=rr(.12,.28);BIO.put('hrsintercup',[px,py-.01,pz],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[s,s*.9,s],pickC(PAL.sintercup,.02));
   if(lv===2)BIO.put('hrsinterrim',[px,py+s*.35,pz],qEuler(0,rr(0,TAU),0),[s*1.08,s*.35,s*1.08],pickC(PAL.sinterrim,.02));st.sintercups++;}});
 // MIRROR-SCARP LICHEN: steep hematitic fault-mirror faces and dark scree (-15..20 degC)
 cellPass(4.2,7,Lv.floor[1],(x,y,z,lv)=>{const a=smooth(.3,.65,rock(x,z))*smooth(.2,.5,slope(x,z))*smooth(24,14,heat(x,z))*.65*q;if(rng()>a)return;
  const s=rr(.18,.48);BIO.put('hrmirrorlich',[x,y+.01,z],qEuler(rr(-.35,.35),rr(0,TAU),rr(-.35,.35)),[s,s*.5,s],pickC(PAL.mirrorlich,.03));st.mirrorlich++;});
 // CINNABAR VELVET: warm acid-sulfate gossan margins (18-55 degC, acid)
 cellPass(3.2,8,Lv.floor[1],(x,y,z,lv)=>{const a=smooth(.2,.55,acid(x,z))*band(heat(x,z),18,55,5)*(1-smooth(.5,.8,slope(x,z)))*.75*q;if(rng()>a)return;
  const n=lv===2?ri(2,4):1;for(let k=0;k<n;k++){const ang=rr(0,TAU),d=k?rr(.2,.65):0,px=x+Math.cos(ang)*d,pz=z+Math.sin(ang)*d;if(BIO.mask(px,pz)<=0)continue;
   const s=rr(.14,.34);BIO.put('hrcinnmoss',[px,Y(px,pz)-.01,pz],qEuler(rr(-.1,.1),rr(0,TAU),rr(-.1,.1)),[s,s*.75,s],pickC(PAL.cinnmoss,.03));st.cinnmoss++;}});
 // GEYSER PLUME: cataract spray and warm vent mist (15-45 degC, mist or wet)
 cellPass(4.5,9,Lv.mid,(x,y,z,lv)=>{const T=heat(x,z),a=Math.max(smooth(.22,.55,mist(x,z)),band(T,15,45,5)*smooth(.4,.7,wet(x,z)))*(1-smooth(.55,.85,slope(x,z)))*.65*q;if(rng()>a)return;
  const s=rr(.45,.95);BIO.put('hrplume',[x,y-.03,z],qEuler(rr(-.15,.15),rr(0,TAU),rr(-.15,.15)),[s*.85,s,s*.85],pickC(PAL.plume,.02));
  if(lv===2)BIO.put('hrplumestalk',[x,y-.02,z],qEuler(rr(-.12,.12),rr(0,TAU),rr(-.12,.12)),[s*.7,s*.9,s*.7],pickC(PAL.plumestalk,.02));st.plumes++;});
 // COULEE SPINDLE: gnarled dwarf spindles wedged in cool lava block-fields (rocky, < 18 degC)
 cellPass(6,10,Lv.mid,(x,y,z,lv)=>{const a=smooth(.22,.55,rock(x,z))*(1-smooth(.45,.75,slope(x,z)))*smooth(20,10,heat(x,z))*(1-smooth(.5,.8,wet(x,z)))*.42*q;if(rng()>a)return;
  const n=lv===2?ri(2,4):1;for(let k=0;k<n;k++){const h=rr(.45,1.25),a0=rr(0,TAU),d=k?rr(.15,.45):0,px=x+Math.cos(a0)*d,pz=z+Math.sin(a0)*d;if(BIO.mask(px,pz)<=0)continue;
   BIO.put('hrspindle',[px,Y(px,pz)-.04,pz],qEuler(rr(-.22,.22),rr(0,TAU),rr(-.22,.22)),[h*.8,h,h*.8],pickC(PAL.spindle,.03));st.spindles++;}});
 // AUFEIS RUSH: meltwater cobble bars along cold outburst channels (wet, < 16 degC)
 cellPass(3.8,11,Lv.floor[1],(x,y,z,lv)=>{const a=smooth(.25,.6,wet(x,z))*smooth(18,8,heat(x,z))*(1-smooth(.35,.65,slope(x,z)))*.65*q;if(rng()>a)return;
  const s=rr(.35,.75);BIO.put('hraufeis',[x,y-.04,z],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[s*.8,s*rr(.9,1.3),s*.8],pickC(PAL.aufeis,.03));st.aufeis++;});
 // GJAR CHIME-BELL: tension fissures' sheltered air (canyon > 0.3, 5-35 degC)
 cellPass(4.6,12,Lv.floor[1],(x,y,z,lv)=>{const a=smooth(.28,.65,slot(x,z))*band(heat(x,z),5,35,6)*.7*q;if(rng()>a)return;
  const h=rr(.35,.75),yaw=rr(0,TAU);BIO.put('hrbellstem',[x,y-.02,z],qEuler(0,yaw,0),[h*.7,h,h*.7],pickC(PAL.bellstem,.02));
  BIO.put('hrbell',[x+Math.cos(yaw)*h*.24,y+h*.92,z+Math.sin(yaw)*h*.24],qEuler(rr(-.1,.1),yaw,rr(-.1,.1)),[h*.22,h*.28,h*.22],pickC(PAL.gjarbell,.02));st.bells++;});
 // SULFUR CROWN: steaming acid-sulfur aprons (40-80 degC, acid)
 cellPass(3,13,Lv.floor[1],(x,y,z,lv)=>{const a=smooth(.25,.6,acid(x,z))*band(heat(x,z),40,80,6)*(1-smooth(.45,.75,slope(x,z)))*.72*q;if(rng()>a)return;
  const n=lv===2?ri(2,5):1;for(let k=0;k<n;k++){const ang=rr(0,TAU),d=k?rr(.12,.45):0,px=x+Math.cos(ang)*d,pz=z+Math.sin(ang)*d;if(BIO.mask(px,pz)<=0)continue;
   const s=rr(.09,.22);BIO.put('hrsulfcrown',[px,Y(px,pz)-.01,pz],qEuler(rr(-.12,.12),rr(0,TAU),rr(-.12,.12)),[s,s*1.15,s],pickC(PAL.sulfcrown,.03));st.sulfcrowns++;}});
 // WEDGE CUSHION: wind-planed hemispherical mounds on the cold Dorsal Wedge horst and high plateau
 cellPass(4.4,14,Lv.floor[1],(x,y,z,lv)=>{const a=smooth(.3,.7,cold(x,z))*smooth(14,4,heat(x,z))*(1-smooth(.4,.7,slope(x,z)))*.58*q;if(rng()>a)return;
  const s=rr(.24,.62);BIO.put('hrhorst',[x,y-.02,z],qEuler(rr(-.06,.06),rr(0,TAU),rr(-.06,.06)),[s,s*.62,s*rr(.85,1.15)],pickC(PAL.horstcush,.03));st.horstcush++;});
 // VITREOUS FERN: stiff glass-veined fronds on warm fissure ledges and wet travertine steps
 cellPass(3.8,15,Lv.floor[1],(x,y,z,lv)=>{const a=Math.max(smooth(.2,.55,mist(x,z)),smooth(.3,.65,wet(x,z))*smooth(.12,.4,slope(x,z)))*band(heat(x,z),15,45,6)*.68*q;if(rng()>a)return;
  const s=rr(.35,.78);BIO.put('hrvfern',[x,y-.03,z],qEuler(rr(-.15,.15),rr(0,TAU),rr(-.15,.15)),[s,s*.95,s],pickC(PAL.vfern,.03));st.vferns++;});
 // ALKALI SPEAR: glaucous bayonet blades ringing cooled travertine shelves and lake shores
 cellPass(4,16,Lv.floor[1],(x,y,z,lv)=>{const a=smooth(.18,.5,wet(x,z))*band(heat(x,z),8,32,5)*(1-smooth(.45,.75,acid(x,z)))*(1-smooth(.35,.65,slope(x,z)))*.55*q;if(rng()>a)return;
  const s=rr(.28,.62);BIO.put('hrspear',[x,y-.03,z],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[s*.85,s,s*.85],pickC(PAL.spear,.03));st.spears++;});
 // AMETHYST CRUST: violet-rimmed epithermal mats on quartz-vein tuff and fissure rims
 cellPass(4.2,17,Lv.floor[1],(x,y,z,lv)=>{const a=Math.max(smooth(.22,.6,slot(x,z)),smooth(.45,.8,rock(x,z)))*band(heat(x,z),0,35,6)*.55*q;if(rng()>a)return;
  const s=rr(.2,.52);BIO.put('hramcrust',[x,y+.01,z],qEuler(rr(-.22,.22),rr(0,TAU),rr(-.22,.22)),[s,s*.4,s],pickC(PAL.amcrust,.03));st.amcrust++;});
 return st;};
// THE SINGING CRYSTALS: combs of bladed quartz standing out of the fissures' walls, each comb a fan of 5-14 thin plates, pale to amethyst toward the vugs
HRIFT.combs=function(list,q){q=q==null?1:q;const st={combs:0,blades:0},seed=KRAND.child(1000029,'highrift/combs');
 list.forEach((w,i)=>{reseed(KRAND.hash(seed,i,7));if(rng()>q)return;const n=ri(5,14),az=Math.atan2(w.nx,w.nz),s=w.s==null?1:w.s;
  for(let k=0;k<n;k++){const L=rr(.15,.9)*s,a=az+rr(-.7,.7),tilt=rr(-.5,.5),d=rr(0,.5)*s;
   BIO.put('hrblade',[w.x+Math.cos(a)*0+rr(-.3,.3)*s,w.y+rr(-.4,.4)*s,w.z+rr(-.3,.3)*s],qEuler(tilt,a,rr(-.4,.4)),[L*rr(.3,.6),L*rr(.7,1.2),L],pickC(PAL.crystal,.01));st.blades++;void d;}
  st.combs++;});
 return st;};
})();
