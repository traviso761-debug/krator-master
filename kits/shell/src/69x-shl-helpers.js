// ================================================================= 69x. SHELL: Brutalist & Clamshell Building Blocks
// [draw]. Prefix shn* / shl*; local frame (+z front, y = base). Provides battered ferrocrete casemates, parkerized
// slab-iron straps & square rivets, Anvil-Sun bosses, hazard chevrons, cohort stencils, universal anti-flyer roof
// defenses, Goto-coal cressets, sulfur flues, and fluted clamshell arcology valves & scavenged rib-shields.

// Cyclopean slag-basalt plinth with battered base skirt and iron-pinned coping
function shnSlagPlinth(x,y,z,w,h,d,ry,slagC,ironC){
 if(h<=.05)return;
 kput('shlBatterSlag',[x,y,z],ry?qEuler(0,ry,0):null,[w+.9,h,d+.9],slagC);
 vB('shlSlag',x,y+h-.12,z,w+.24,.14,d+.24,ry,slagC.clone().multiplyScalar(1.12));
 for(const sx of[-1,1])for(const sz of[-1,1]){
  const p=loc(x,z,sx*(w/2+.08),sz*(d/2+.08),ry);
  vB('shlSlab',p[0],y+h-.18,p[1],.34,.22,.34,ry,ironC);
 }
}

// Battered brutalist ferrocrete/fireclay block: hollow vnBody inside + 14-deg battered corner buttresses & riveted iron straps
function shnBatteredBody(item,x,y,z,w,h,d,ry,wallC,ironC,bronzeC,wallT){
 const C=VERN.cur,t=wallT==null?.32:wallT;
 vnBody(item,x,y,z,w,h,d,ry,wallC,{t,floor:'vWood'});
 const batIt=item==='shlBrick'?'shlBatterB':'shlBatterC';
 /* 14-degree battered ferrocrete corner cheeks & mid-wall buttresses outside the hollow core */
 for(const sx of[-1,1])for(const sz of[-1,1]){
  const p=loc(x,z,sx*(w/2-.28),sz*(d/2-.28),ry);
  kput(batIt,[p[0],y,p[1]],ry?qEuler(0,ry,0):null,[1.15,h,1.15],wallC.clone().multiplyScalar(.92));
  /* parkerized slab-iron angle armour & square-head rivets */
  const q=loc(x,z,sx*(w/2+.04),sz*(d/2+.04),ry);
  vB('shlSlab',q[0],y,q[1],.24,h,.24,ry,ironC);
  const nr=Math.max(2,Math.round(h/.85));
  for(let k=0;k<nr;k++){
   vB('shlBronze',q[0],y+.28+k*((h-.45)/nr),q[1],.30,.07,.30,ry,bronzeC||ironC);
  }
 }
 return C&&C.hollow?C.hollow[C.hollow.length-1]:null;
}

// Soot-blackened parkerized slab-iron belt course with square rivets & spiked triangular gussets
function shnSlabIronBand(x,y,z,w,d,h,ry,ironC,rivetC,betweenHollow,wallT){
 const bw=w+.32,bd=d+.32;
 if(betweenHollow){
  vnBand('shlSlab',x,y,z,bw,h,bd,ry,ironC,(wallT==null?.32:wallT)+.16);
 }else{
  vB('shlSlab',x,y,z,bw,h,bd,ry,ironC);
 }
 const nx=Math.max(3,Math.round(w/1.4));
 for(const sz of[-1,1]){
  for(let i=0;i<=nx;i++){
   const lx=-w/2+w*i/nx,p=loc(x,z,lx,sz*(bd/2+.02),ry);
   vB('shlBronze',p[0],y+h*.35,p[1],.08,.08,.06,ry,rivetC);
  }
 }
 for(const sx of[-1,1]){
  const g=loc(x,z,sx*(w/2-.18),d/2+.04,ry);
  kput('shlGusset',[g[0],y-.34,g[1]],vQ(ry,Math.PI,0),[.10,.36,.36],ironC);
 }
 return y+h;
}

// Canonical Shell Anvil-Sun heraldic boss: slab-iron shield, oxblood fess, bronze siege anvil & lime-white sun disc/rays
function shnAnvilSunBoss(x,yc,z,ry,s,ironC,bronzeC,oxC,limeC){
 s=s==null?1:s;
 const p0=loc(x,z,0,.09,ry),p1=loc(x,z,0,.14,ry),p2=loc(x,z,0,.18,ry);
 vB('shlSlab',p0[0],yc-.44*s,p0[1],1.15*s,.88*s,.10,ry,ironC);
 vB('vPlaster',p1[0],yc-.36*s,p1[1],1.02*s,.18*s,.08,ry,oxC);
 /* forged antique-bronze double-horned anvil */
 vB('shlBronze',p2[0],yc-.32*s,p2[1],.46*s,.12*s,.10,ry,bronzeC);
 vB('shlBronze',p2[0],yc-.20*s,p2[1],.30*s,.13*s,.11,ry,bronzeC);
 vB('shlBronze',p2[0],yc-.09*s,p2[1],.66*s,.10*s,.12,ry,bronzeC);
 /* stark lime-white solar disc & rays rising from the anvil face */
 vBall('vBallW',p2[0],yc+.16*s,p2[1],.15*s,limeC);
 for(let k=-2;k<=2;k++){
  const ang=k*.42,q=loc(x,z,Math.sin(ang)*.28*s,.18,ry);
  vBq('vPlaster',q[0],yc+.14*s+Math.cos(ang)*.24*s,q[1],.06*s,.18*s,.06,vQ(ry,0,-ang),limeC);
 }
}

// Burnt-redlead (#c45e2c) & soot-iron diagonal hazard chevrons over blast lintels
function shnHazardChevrons(x,y,z,ry,w,h,redC,darkC){
 const bg=loc(x,z,0,.07,ry);
 vB('shlSlab',bg[0],y,bg[1],w,h,.06,ry,darkC);
 const n=Math.max(3,Math.round(w/.42));
 for(let i=0;i<n;i++){
  if(i%2)continue;
  const u=-w/2+(i+.5)*(w/n),p=loc(x,z,u,.10,ry);
  vBq('vPlaster',p[0],y+h/2,p[1],w/n*.72,h*.86,.04,vQ(ry,0,.35),redC);
 }
}

// Stark lime-white cohort numeral plaque (I .. VI) on oxblood ground
function shnCohortStencil(x,yc,z,ry,num,limeC,oxC){
 const n=Math.max(1,Math.min(4,(num|0)+1)),w=.22*n+.28;
 const bg=loc(x,z,0,.08,ry);
 vB('vPlaster',bg[0],yc-.22,bg[1],w,.44,.05,ry,oxC);
 for(let i=0;i<n;i++){
  const u=-(n-1)*.11+i*.22,p=loc(x,z,u,.11,ry);
  vB('vPlaster',p[0],yc-.16,p[1],.065,.32,.04,ry,limeC);
 }
 for(const dy of[-.17,.15])vB('vPlaster',bg[0],yc+dy,bg[1],w-.12,.04,.07,ry,limeC);
}

// Goto-coal fire cresset (vEmber: non-electric open coal brazier on spiked iron wall/post bracket)
function shnCoalCresset(x,y,z,ry,ironC,darkC){
 const a=loc(x,z,0,.04,ry),b=loc(x,z,0,.46,ry);
 vBeam([a[0],y-.22,a[1]],[b[0],y+.02,b[1]],.06,darkC,'shlSlab');
 vPst('vConeI',b[0],y-.04,b[1],.20,.30,ironC);
 vBall('vEmber',b[0],y+.24,b[1],.15);
 for(let k=0;k<4;k++){
  const ang=k*Math.PI/2+.4;
  kput('shlSpike',[b[0]+Math.cos(ang)*.17,y+.22,b[1]+Math.sin(ang)*.17],null,[.035,.18,.035],darkC);
 }
}

// Fireclay & riveted-iron blast/sulfur flue (registers with window.CHIMNEYS when active)
function shnSulfurFlue(x,y,z,h,r,ironC,brickC,sulfurC){
 vB('shlBrick',x,y,z,r*2.8,h*.36,r*2.8,0,brickC);
 vPst('vPipe',x,y+h*.32,z,r,h*.68,ironC);
 for(const f of[.48,.72,.94])vB('shlSlab',x,y+h*f,z,r*2.35,.10,r*2.35,0,ironC);
 /* sulfur-stained crown & anti-flyer spark-arrestor spikes */
 vB('shlConc',x,y+h-.24,z,r*2.2,.24,r*2.2,0,sulfurC);
 for(let k=0;k<4;k++){
  const a=k*Math.PI/2;
  kput('shlSpike',[x+Math.cos(a)*r*1.05,y+h,z+Math.sin(a)*r*1.05],vQ(a,.32,0),[.045,.42,.045],ironC);
 }
 if(typeof window!=='undefined'&&window.CHIMNEYS&&VERN.cur){
  const c=VERN.cur,sc=c.o.scale==null?1:c.o.scale,wp=loc(c.x,c.z,x*sc,z*sc,c.ry);
  window.CHIMNEYS.push([wp[0],(c.o.y==null?0:c.o.y)+(y+h+.25)*sc,wp[1],0]);
 }
}

// Swivel anti-flyer harpoon / siege ballista pintle mount
function shnHarpoonPintle(x,y,z,ry,ironC,darkC,bronzeC){
 vB('shlSlab',x,y,z,1.15,.22,1.15,ry,darkC);
 vPst('vPipe',x,y+.22,z,.16,.78,ironC);
 vB('shlBronze',x,y+.92,z,.46,.16,.58,ry,bronzeC); /* elevation trunnion */
 const a=loc(x,z,0,-.75,ry),b=loc(x,z,0,1.25,ry);
 vBeam([a[0],y+1.02,a[1]],[b[0],y+1.38,b[1]],.09,ironC,'shlSlab'); /* prod / harpoon rail */
 const bowL=loc(x,z,-.95,.65,ry),bowR=loc(x,z,.95,.65,ry),bowC=loc(x,z,0,.88,ry);
 vBeam([bowC[0],y+1.28,bowC[1]],[bowL[0],y+1.22,bowL[1]],.065,bronzeC,'shlBronze');
 vBeam([bowC[0],y+1.28,bowC[1]],[bowR[0],y+1.22,bowR[1]],.065,bronzeC,'shlBronze');
 kput('shlSpike',[b[0],y+1.40,b[1]],vQ(ry,Math.PI/2-.18,0),[.07,.55,.07],darkC);
}

// Universal Shell anti-flyer roof defenses (chevaux-de-frise spikes, shear-blades, or harpoon pintle)
function shnAntiFlyerRoof(x,y,z,w,d,ry,kind,ironC,darkC,bronzeC){
 /* perimeter crenellated slab-iron parapet lip */
 const t=.18,ph=.42;
 for(const sz of[-1,1]){const p=loc(x,z,0,sz*(d/2-t/2),ry);vB('shlSlab',p[0],y,p[1],w,ph,t,ry,ironC);}
 for(const sx of[-1,1]){const q=loc(x,z,sx*(w/2-t/2),0,ry);vB('shlSlab',q[0],y,q[1],t,ph,Math.max(.2,d-2*t),ry,ironC);}

 if(kind==='af_shear_fins'){
  const nf=Math.max(3,Math.round(w/2.2));
  for(let i=0;i<nf;i++){
   const lx=-w/2+(i+.5)*(w/nf);
   for(const sz of[-.28,.28]){
    const p=loc(x,z,lx,sz*d,ry);
    kput('shlGusset',[p[0],y+.1,p[1]],vQ(ry,0,0),[.08,1.15,1.45],darkC);
    kput('shlSpike',[p[0],y+1.15,p[1]],vQ(ry,.22,0),[.06,.65,.06],ironC);
   }
  }
  for(const sx of[-1,1])for(const sz of[-1,1]){
   const c=loc(x,z,sx*(w/2-.22),sz*(d/2-.22),ry);
   kput('shlSpike',[c[0],y+ph,c[1]],vQ(ry+Math.atan2(sx,sz),.48,0),[.07,.95,.07],darkC);
  }
 }else if(kind==='af_harpoon_pintle'){
  shnHarpoonPintle(x,y,z,ry+.22,ironC,darkC,bronzeC);
  const nx=Math.max(3,Math.round(w/2.0));
  for(const sz of[-1,1]){
   for(let i=0;i<=nx;i++){
    const p=loc(x,z,-w/2+w*i/nx,sz*(d/2-.1),ry);
    kput('shlSpike',[p[0],y+ph-.05,p[1]],vQ(ry+(sz>0?0:Math.PI),.52,0),[.065,.88,.065],darkC);
   }
  }
 }else{ /* af_chevaux_spikes: perimeter + central chevaux-de-frise beam */
  const nx=Math.max(3,Math.round(w/1.6)),nz=Math.max(2,Math.round(d/1.8));
  for(const sz of[-1,1]){
   for(let i=0;i<=nx;i++){
    const p=loc(x,z,-w/2+w*i/nx,sz*(d/2-.1),ry);
    kput('shlSpike',[p[0],y+ph-.05,p[1]],vQ(ry+(sz>0?0:Math.PI),.55,0),[.06,.85,.06],darkC);
   }
  }
  for(const sx of[-1,1]){
   for(let j=1;j<nz;j++){
    const q=loc(x,z,sx*(w/2-.1),-d/2+d*j/nz,ry);
    kput('shlSpike',[q[0],y+ph-.05,q[1]],vQ(ry+sx*Math.PI/2,.55,0),[.06,.85,.06],darkC);
   }
  }
  const a=loc(x,z,-w*.36,0,ry),b=loc(x,z,w*.36,0,ry);
  vBeam([a[0],y+.38,a[1]],[b[0],y+.38,b[1]],.12,ironC,'shlSlab');
  const nc=Math.max(3,Math.round(w*0.72/1.1));
  for(let k=0;k<=nc;k++){
   const p=loc(x,z,-w*.36+(w*.72)*k/nc,0,ry);
   for(const sg of[-1,1])kput('shlSpike',[p[0],y+.38,p[1]],vQ(ry+(sg>0?0:Math.PI),.62,0),[.055,.78,.055],darkC);
  }
 }
}

// Fluted Ancient clamshell valve (shared by shl_clamshell_arcology, shl_clamshell_tier, and rich clamshell houses!)
// opts: { ruin: bool, fortified: bool, antiFlyer: bool, bronzeC }
function shnClamVault(x,y,z,w,h,d,ry,shellC,soffitC,ironC,opts){
 opts=opts||{};
 kput('shlValveTop',[x,y,z],ry?qEuler(0,ry,0):null,[w,h,d],shellC);
 kput('shlValveSoffit',[x,y,z],ry?qEuler(0,ry,0):null,[w*.985,h*.97,d*.985],soffitC);
 /* 9 radial structural shell ribs fanning from rear umbo to scalloped brow */
 const umbo=loc(x,z,0,-d*.46,ry);
 for(let i=0;i<9;i++){
  const u=i/8,th=(u-.5)*Math.PI*.88;
  const tip=loc(x,z,Math.sin(th)*w*.48,(-0.46+(.26+.72*Math.cos(th*.82)))*d,ry);
  const midY=y+h*(.34+.56*Math.cos(th*.9));
  const mid=loc(x,z,Math.sin(th)*w*.27,(-0.46+.52*Math.cos(th*.82))*d,ry);
  const ribIt=opts.ruin&&(i===1||i===7)?'vRustB':'vPanelB';
  const ribW=Math.max(.14,w*.018);
  vBeam([umbo[0],y+h*.12,umbo[1]],[mid[0],midY,mid[1]],ribW,ribIt==='vRustB'?null:shellC,ribIt);
  vBeam([mid[0],midY,mid[1]],[tip[0],y+h*(.24+.38*Math.cos(th*.9)),tip[1]],ribW*.9,ribIt==='vRustB'?null:shellC,ribIt);
 }
 /* fortified iron collar & anti-flyer ridge spikes when held by Shell garrison */
 if(opts.fortified){
  for(const sx of[-1,1]){
   const ck=loc(x,z,sx*(w*.42),d*.08,ry);
   vB('shlSlab',ck[0],y,ck[1],Math.max(.35,w*.06),h*.48,Math.max(.8,d*.36),ry,ironC);
  }
 }
 if(opts.antiFlyer){
  const ns=Math.max(5,Math.round(w/2.2));
  for(let i=0;i<ns;i++){
   const u=(i+.5)/ns,th=(u-.5)*Math.PI*.82;
   const lp=loc(x,z,Math.sin(th)*w*.45,(-0.46+(.24+.74*Math.cos(th*.82)))*d,ry);
   const ly=y+h*(.24+.40*Math.cos(th*.9));
   kput('shlSpike',[lp[0],ly,lp[1]],vQ(ry+th*.6,.42,0),[.07,Math.max(.75,h*.14),.07],ironC);
  }
 }
 if(opts.ruin){
  /* rust streaks & hyperjungle moss cushions colonizing cracked upper clamshell margins */
  const mossC=vC(SHLPAL.moss[0]),mossC2=vC(SHLPAL.moss[1]);
  for(let k=0;k<7;k++){
   const th=((k/6)-.5)*Math.PI*.78;
   const mp=loc(x,z,Math.sin(th)*w*.42,(-0.46+(.28+.68*Math.cos(th*.82)))*d,ry);
   const my=y+h*(.26+.42*Math.cos(th*.9));
   vBall('vLeaf',mp[0],my,mp[1],Math.max(.45,w*.035),k%2?mossC:mossC2,.55);
  }
 }
}

// Scavenged curved clamshell arcology rib-shields bolted onto brutalist poor & middle houses
function shnClamSalvage(x,y,z,w,d,h,ry,mode,shellC,soffitC,ironC,bronzeC){
 const shardC=shellC.clone().multiplyScalar(.78);
 if(mode==='clam_roof_shield'){
  /* Asymmetric soot-weathered salvage shard bolted over one side of the bunker deck (never a full white roof cap) */
  const sw=w*.54,sd=d*.62,sh=Math.max(.72,w*.12);
  const p=loc(x,z,-w*.18,d*.08,ry);
  kput('shlShieldTop',[p[0],y+.26,p[1]],vQ(ry,-.12,.06),[sw,sh,sd],shardC);
  kput('shlShieldSoffit',[p[0],y+.24,p[1]],vQ(ry,-.12,.06),[sw*.98,sh*.94,sd*.98],soffitC);
  /* heavy parkerized slab-iron hold-down straps & bronze bolts */
  for(const sx of[-1,1])for(const sz of[-1,1]){
   const q=loc(p[0],p[1],sx*(sw*.38),sz*(sd*.36),ry);
   vBeam([q[0],y,q[1]],[q[0],y+.52,q[1]],.12,ironC,'shlSlab');
   vB('shlBronze',q[0],y+.48,q[1],.18,.12,.18,ry,bronzeC);
  }
 }else if(mode==='clam_forge_hood'){
  const hw=Math.min(3.2,w*.48),hd=1.55,hh=1.10;
  const p=loc(x,z,0,d/2+hd*.36,ry);
  kput('shlShieldTop',[p[0],y+h*.62,p[1]],vQ(ry,.32,0),[hw,hh,hd],shardC);
  kput('shlShieldSoffit',[p[0],y+h*.60,p[1]],vQ(ry,.32,0),[hw*.97,hh*.92,hd*.97],soffitC);
  for(const sx of[-1,1]){
   const a=loc(x,z,sx*(hw*.42),.05,ry),b=loc(x,z,sx*(hw*.40),hd*.72,ry);
   vBeam([a[0],y+h*.42,a[1]],[b[0],y+h*.66,b[1]],.10,ironC,'shlSlab');
  }
 }else if(mode==='clam_corner_bastion'){
  for(const sx of[-1,1]){
   const p=loc(x,z,sx*(w/2+.16),d/2-.12,ry), yaw=ry+sx*.68;
   kput('shlShieldTop',[p[0],y+h*.46,p[1]],vQ(yaw,Math.PI/2-.18,0),[1.85,.65,Math.min(2.8,h*.84)],shardC);
   vB('shlSlab',p[0],y+h*.18,p[1],.34,.22,.34,yaw,ironC);
   vB('shlSlab',p[0],y+h*.72,p[1],.34,.22,.34,yaw,ironC);
  }
 }
}
