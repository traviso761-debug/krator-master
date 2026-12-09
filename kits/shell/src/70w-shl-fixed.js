// ================================================================= 70w. SHELL: Tiered-Clamshell Arcology & Enclave Fixed Set
// [draw]. Seeds 8701..8749. Builds:
//   1. shl_clamshell_arcology — Ancient 6-tier cantilevered bivalve clamshell arcology (~112 m wide, ~92 m tall; 'mega'):
//      lower 3 tiers cleared & fortified by Shell's military governorate (battered ferrocrete cheeks, slab-iron blast walls,
//      chain-hoist gantries, Goto-coal & Steampits sulfur flues, glowing furnace mouths, anti-flyer ballista platforms);
//      upper 3 tiers cracked, rust-streaked & jungle-moss-grown.
//   2. shl_clamshell_tier     — Street-scale single cleared Ancient clamshell valve turned into a fortified garrison/foundry hall.
//   3. shl_blast_furnace      — Xelroda skarn-iron + Goto coal + vitrified fireclay blast furnace with buckstaves & slag launder.
//   4. shl_peon_lockup        — Iron-barred debt-peon stockade & Chain-Snapper cell block.
//   5. shl_flyer_battery      — Battered ferrocrete anti-flyer harpoon/ballista tower with chevaux-de-frise roof spikes.

function shlFixedFlushIx(item){
 const C=VERN.cur;
 if(C&&C.hollow&&C.hollow.length&&item&&typeof KratorInteriors!=='undefined'){
  if(!item.rooms)item.rooms=[];
  if(C.bands)vnBandsDraw(C);
  if(C._stoops&&typeof vnStoopsDraw==='function')vnStoopsDraw(C);
  vnHollowFlush(C);
  vnIxStructure(C,item);
  C.hollow.length=0;
 }
}

function shlRectPoly(w,d,cx,cz){
 cx=cx==null?0:cx;cz=cz==null?0:cz;
 return[[cx-w/2,cz-d/2],[cx+w/2,cz-d/2],[cx+w/2,cz+d/2],[cx-w/2,cz+d/2]];
}

// ---------------------------------------------------------------- 1. THE TIERED-CLAMSHELL ARCOLOGY (shl_clamshell_arcology)
function buildShlClamshellArcology(G,o){reseed(8701+(o.v|0));
 const cConc=vC(SHLPAL.ferrocrete[0]),cSulf=vC(SHLPAL.sulfurConc[0]),cBrick=vC(SHLPAL.fireclay[0]);
 const cSlag=vC(SHLPAL.slag[0]),cIron=vC(SHLPAL.slabIron[0]),cDark=vC(SHLPAL.darkIron[0]);
 const cBronze=vC(SHLPAL.bronze[0]),cOx=vC(SHLPAL.oxblood[0]),cRed=vC(SHLPAL.redlead[0]),cLime=vC(SHLPAL.lime[0]);
 const cShell=vC(SHLPAL.shellWhite[0]),cShellW=vC(SHLPAL.shellWhite[2]),cSoff=vC(SHLPAL.shellSoffit[0]);

 vnReg('The Shell — Tiered-Clamshell Arcology',0,0,58,94,{
  culture:'ancient',state:'reclaimed',style:'shell',wealth:'civic',lit:true,landmark:true,type:['civic','military']
 });

 /* A. Cyclopean Slag-Basalt & Battered Ferrocrete Citadel Base (y = 0 .. 8.5 m) */
 kput('shlBatterSlag',[0,0,-2],null,[114,4.2,94],cSlag);
 kput('shlBatterC',[0,4.0,-2],null,[104,4.6,86],cConc);
 vB('shlSlab',0,8.3,-2,98,.45,80,0,cIron);

 /* Fortified Governorate Sally-Gate (+z front) + monumental Anvil-Sun crest + furnace casemates */
 for(const sx of[-1,1]){
  kput('shlBatterC',[sx*16,0,38],null,[11,11.5,12],cConc);
  vB('shlSlab',sx*16,0,43.8,9.5,10.8,1.1,0,cIron);
  shnCohortStencil(sx*16,7.4,44.4,0,sx<0?0:2,cLime,cOx);
  shnCoalCresset(sx*10.5,5.6,44.2,0,cIron,cDark);
 }
 vB('shlSlab',0,0,41.5,22,9.2,4.2,0,cDark);
 vnOpening(0,0,43.6,0,7.2,6.4,'door',cIron);
 shnHazardChevrons(0,6.6,43.65,0,9.4,.95,cRed,cDark);
 shnAnvilSunBoss(0,9.6,43.7,0,2.6,cIron,cBronze,cOx,cLime);
 vnStairs(0,0,46.2,0,9.0,1.2,5,'shlSlag',cSlag);

 /* Glowing Foundry & Hydrothermal Furnace Mouths recessed into lower casemate cheeks */
 for(const sx of[-1,1]){
  const fx=sx*34,fz=32;
  vB('shlBrick',fx,0,fz,12,7.6,9,0,cBrick);
  vB('vDarkB',fx,1.0,fz+4.35,4.4,3.8,.5,0,null);
  vBall('vEmber',fx,2.4,fz+4.1,1.55,null,.75);
  shnHazardChevrons(fx,5.1,fz+4.5,0,6.2,.65,cRed,cDark);
 }

 /* B. Central Ribbed Dorsal Hinge Spine (y = 8 .. 91 m, z = -18) */
 for(let s=0;s<6;s++){
  const sy=8+s*13.2,sw=38-s*3.1,sd=36-s*2.6;
  kput('shlBatterC',[0,sy,-18],null,[sw,13.8,sd],s<3?cConc:cShellW.clone().multiplyScalar(.88));
  /* dorsal spine buttress ribs */
  for(let r=-2;r<=2;r++){
   vB(s<3?'shlSlab':'vPanelB',r*(sw*.19),sy,-18-sd*.48,1.4,13.6,3.2,0,s<3?cIron:cShellW);
  }
 }

 /* C. Six Monumental Stacked Clamshell Valve Tiers (tiers 0..2 fortified by Shell, tiers 3..5 cracked Ancient) */
 const TIERS=[
  {y:8.5, w:108,d:76,h:15.5,z:2.5, fort:true},
  {y:22.5,w:98, d:70,h:14.8,z:0.5, fort:true},
  {y:36.0,w:88, d:64,h:14.0,z:-1.5,fort:true},
  {y:49.0,w:78, d:56,h:13.0,z:-3.5,fort:false},
  {y:61.2,w:68, d:48,h:12.0,z:-5.5,fort:false},
  {y:72.5,w:56, d:40,h:11.2,z:-7.5,fort:false}
 ];

 TIERS.forEach((T,ti)=>{
  const shC=T.fort?(ti===0?cShell:cShell.clone().multiplyScalar(.96)):cShellW.clone().multiplyScalar(.92-ti*.02);
  shnClamVault(0,T.y,T.z,T.w,T.h,T.d,0,shC,cSoff,cIron,{
   fortified:T.fort,
   antiFlyer:T.fort,
   ruin:!T.fort
  });

  /* Recessed interior terrace riser beneath the cantilevered shell arch */
  const rw=T.w*.68,rd=T.d*.48,rz=T.z+T.d*.04,rh=T.h*.58;
  vB(T.fort?'shlConc':'vPanelB',0,T.y,rz,rw,rh,rd,0,T.fort?cSulf:shC.clone().multiplyScalar(.86));

  if(T.fort){
   /* Fortified Brutalist Cheeks, Parkerized Slab-Iron Blast Walls & Lit Garrison Galleries */
   for(const sx of[-1,1]){
    const cx=sx*(T.w*.37),cz=T.z+T.d*.18;
    kput('shlBatterC',[cx,T.y-.4,cz],null,[T.w*.16,T.h*.68,T.d*.32],cConc);
    vB('shlSlab',cx,T.y,cz+T.d*.15,T.w*.14,T.h*.54,1.2,0,cIron);
   }
   /* Garrison slit windows along the fortified inner casemate wall */
   const nw=6-ti,zf=rz+rd/2+.08;
   vB('shlSlab',0,T.y+rh-.5,zf,rw+.8,.55,1.1,0,cIron);
   for(let i=0;i<nw;i++){
    const wx=-rw*.38+rw*.76*(i/(nw-1));
    vnGlowPlate(wx,T.y+2.2,zf,2.2,1.6,.22,0);
   }
   /* Projecting Anti-Flyer Ballista Outriggers on flanks of Tiers 0, 1, 2 */
   for(const sx of[-1,1]){
    const bx=sx*(T.w*.44),bz=T.z+T.d*.26,by=T.y+1.2;
    vB('shlConc',bx,by-1.2,bz,8.5,2.2,8.5,0,cConc);
    shnAntiFlyerRoof(bx,by+1.0,bz,8.2,8.2,0,'af_harpoon_pintle',cIron,cDark,cBronze);
    shnCoalCresset(bx,by+1.6,bz+4.2,0,cIron,cDark);
   }
   /* Chain-Hoist Gantries & Smoking Goto-Coal / Sulfur Flues on Tiers 0 & 1 */
   if(ti<2){
    const sgn=ti===0?-1:1,gx=sgn*(T.w*.22),gz=T.z+T.d*.42,gy=T.y+T.h*.46;
    vBeam([gx,gy,gz-8],[gx,gy+.6,gz+7.5],.65,cDark,'shlSlab');
    vBeam([gx,gy-3.2,gz-6],[gx,gy+.4,gz+5.5],.38,cIron,'shlSlab');
    vPst('vPipe',gx,gy-11,gz+6.6,.12,11.4,cDark);
    vB('shlSlab',gx,gy-12.2,gz+6.6,2.8,1.3,2.8,0,cIron);
    shnSulfurFlue(-sgn*(T.w*.33),T.y+1.5,T.z+T.d*.22,16.5-ti*2,1.05,cIron,cBrick,cSulf);
   }
  }else{
   /* Upper Cracked Ancient Valves: dead mullion bands, exposed rust ribs & broken shell notches */
   const nw=5,zf=rz+rd/2+.06;
   for(let i=0;i<nw;i++){
    const wx=-rw*.36+rw*.72*(i/(nw-1));
    vnPlate(wx,T.y+2.0,zf,2.6,2.2,.2,0);
   }
   kput('vRustB',[(ti%2?1:-1)*T.w*.24,T.y+T.h*.52,T.z+T.d*.28],vQ(.2,.18,-.14),[T.w*.18,.45,T.d*.22],null);
  }
 });

 /* Crown Umbo Lantern & Anti-Flyer Lightning/Signal Mast (reaching ~93 m) */
 vPst('vTankW',0,83.0,-11,6.5,5.5,cShellW);
 kput('vDomeC',[0,88.5,-11],null,[6.8,3.6,6.8],cShellW);
 vPst('vPipe',0,88.5,-11,.35,6.5,cIron);
}

// ---------------------------------------------------------------- 2. CLEARED CLAMSHELL TIER HALL (shl_clamshell_tier)
function buildShlClamshellTier(G,o){reseed(8711+(o.v|0));
 const cConc=vC(vPick(SHLPAL.ferrocrete)),cSlag=vC(vPick(SHLPAL.slag)),cIron=vC(vPick(SHLPAL.slabIron));
 const cDark=vC(vPick(SHLPAL.darkIron)),cBronze=vC(vPick(SHLPAL.bronze)),cOx=vC(SHLPAL.oxblood[0]);
 const cRed=vC(SHLPAL.redlead[0]),cLime=vC(SHLPAL.lime[0]),cShell=vC(SHLPAL.shellWhite[0]),cSoff=vC(SHLPAL.shellSoffit[0]);
 const cBrick=vC(SHLPAL.fireclay[0]),cSulf=vC(SHLPAL.sulfurConc[0]);

 const W=16.0,D=12.4,H=4.6,Y0=.85;
 vnReg('Cleared clamshell garrison hall',0,0,13.5,14.8,{
  culture:'iziz',style:'shell',wealth:'civic',lit:true,type:['military','civic']
 });

 shnSlagPlinth(0,0,-.4,W+5.2,Y0,D+3.8,0,cSlag,cIron);
 shnBatteredBody('shlConc',0,Y0,-.4,W,H,D,0,cConc,cIron,cBronze,.36);
 shnSlabIronBand(0,Y0+H,-.4,W,D,.34,0,cIron,cBronze,false,.36);

 /* Soot-weathered Ancient Clamshell rib-vault gripped between massive battered ferrocrete flank bastions */
 const weatheredShell=cShell.clone().multiplyScalar(.76);
 shnClamVault(0,Y0+H-.6,-1.1,21.2,5.6,15.6,0,weatheredShell,cSoff,cIron,{fortified:true,antiFlyer:true});
 for(const sx of[-1,1]){
  kput('shlBatterC',[sx*9.4,0,-.4],null,[4.6,Y0+H+4.6,9.8],cConc);
  vB('shlSlab',sx*9.4,Y0+H+4.4,-.4,4.4,.32,9.4,0,cIron);
  shnAntiFlyerRoof(sx*9.4,Y0+H+4.72,-.4,4.2,9.2,0,'af_harpoon_pintle',cIron,cDark,cBronze);
 }

 /* Front blast-portal, steps, Anvil-Sun boss, lit garrison slits, cressets & harpoon parapet */
 const zf=-.4+D/2;
 vnDoor(0,Y0,zf,0,1.65,2.65,'shlSlab',cIron,cDark,false);
 const steps=4;
 vB('shlSlag',0,0,zf+.6,3.4,Y0,1.2,0,cSlag);
 vnStairs(0,0,zf+1.2+steps*.16,0,3.0,Y0,steps,'shlSlag',cSlag);
 shnHazardChevrons(0,Y0+2.85,zf,0,2.8,.38,cRed,cDark);
 shnAnvilSunBoss(0,Y0+3.75,zf,0,1.05,cIron,cBronze,cOx,cLime);
 for(const sx of[-1,1]){
  vnWin(sx*4.8,Y0+1.35,zf,0,1.3,1.5,'lit','shlSlab',cIron);
  shnCoalCresset(sx*2.6,Y0+2.3,zf,0,cIron,cDark);
  vnWin(sx*(W/2),Y0+1.4,-.4,sx*Math.PI/2,1.25,1.45,'lit','shlSlab',cIron);
  shnHarpoonPintle(sx*8.8,Y0+H+.1,zf-.8,sx*.25,cIron,cDark,cBronze);
 }
 shnSulfurFlue(-W/2-.9,Y0,-.4-D/2+1.4,9.6,.48,cIron,cBrick,cSulf);

 shlFixedFlushIx({
  key:'shl_clamshell_tier@'+(o.v|0),set:'shell-fixed',name:'Cleared clamshell garrison hall',
  culture:'iziz',wealth:.65,types:['military','civic'],lot:[26,22],residence:false,
  bodies:[{id:'hall',poly:shlRectPoly(W,D,0,-.4),y:Y0,levels:[{h:H}],wall:.36,slab:.25,roof:'flat',
   doors:[{at:[0,zf],w:1.65}],program:[['iz_vassal_hall','izwork_smith']]}]
 });
}

// ---------------------------------------------------------------- 3. XELRODA BLAST FURNACE (shl_blast_furnace)
function buildShlBlastFurnace(G,o){reseed(8721+(o.v|0));
 const cConc=vC(vPick(SHLPAL.sulfurConc)),cBrick=vC(vPick(SHLPAL.fireclay)),cSlag=vC(vPick(SHLPAL.slag));
 const cIron=vC(vPick(SHLPAL.slabIron)),cDark=vC(vPick(SHLPAL.darkIron)),cBronze=vC(vPick(SHLPAL.bronze));
 const cOx=vC(SHLPAL.oxblood[0]),cRed=vC(SHLPAL.redlead[0]),cLime=vC(SHLPAL.lime[0]);

 vnReg('Xelroda skarn-iron blast furnace',0,0,11.5,16.5,{
  culture:'iziz',style:'shell',wealth:'middle',lit:false,type:['industry']
 });

 shnSlagPlinth(0,0,0,19.2,.65,16.8,0,cSlag,cIron);

 /* Left: Battered vitrified-fireclay Blast Furnace Stack with iron buckstaves & charging bridge */
 const fx=-4.6,fz=-1.4;
 kput('shlBatterB',[fx,.65,fz],null,[7.2,8.4,7.2],cBrick);
 kput('shlBatterB',[fx,8.8,fz],null,[5.2,4.8,5.2],cBrick.clone().multiplyScalar(1.08));
 for(const h of[2.6,5.4,8.6,11.4])vB('shlSlab',fx,h,fz,h<8?7.0:5.1,.24,h<8?7.0:5.1,0,cIron);
 for(const sx of[-1,1])for(const sz of[-1,1]){
  vB('shlSlab',fx+sx*3.25,.65,fz+sz*3.25,.28,8.4,.28,0,cDark);
 }
 shnSulfurFlue(fx,13.4,fz,3.4,.85,cIron,cBrick,cConc);
 shnAnvilSunBoss(fx,6.6,fz+3.45,0,1.15,cIron,cBronze,cOx,cLime);

 /* Tuyere arch, glowing molten tap-hole & sloped slag launder into pig-iron casting bed */
 vB('vDarkB',fx,.65,fz+3.45,1.8,1.9,.35,0,null);
 vBall('vEmber',fx,1.35,fz+3.4,.68,null,.8);
 vBeam([fx,1.15,fz+3.6],[fx,0.72,5.6],.42,cDark,'shlSlab');
 vBeam([fx,1.24,fz+3.6],[fx,0.80,5.6],.22,vC(0xff6a1e),'vEmber');
 vB('shlSlag',fx,.65,6.5,5.4,.28,2.6,0,cSlag);
 for(let k=-2;k<=2;k++)vB('vEmber',fx+k*.85,.92,6.5,.32,.08,1.8,0,null);

 /* Right: Enclosed Casting & Tuyere Blower House (hollow furnished izwork_smith) */
 const cx=4.2,cz=-.6,cw=8.8,cd=10.6,ch=4.0,Y0=.65,zf=cz+cd/2;
 shnBatteredBody('shlConc',cx,Y0,cz,cw,ch,cd,0,cConc,cIron,cBronze,.30);
 shnAntiFlyerRoof(cx,Y0+ch,cz,cw+.2,cd+.2,0,'af_chevaux_spikes',cIron,cDark,cBronze);
 vB('shlConc',cx,Y0+ch-.18,cz,cw+.2,.22,cd+.2,0,cConc);
 shlBeamBridge(fx+2.8,7.2,fz,cx-cw/2+.4,Y0+ch+.2,cz,cIron);

 vnDoor(cx-.8,Y0,zf,0,1.2,2.25,'shlSlab',cIron,cDark,true);
 shnHazardChevrons(cx-.8,Y0+2.45,zf,0,2.2,.32,cRed,cDark);
 vnWin(cx+2.2,Y0+1.25,zf,0,1.15,1.15,'open','shlSlab',cIron);
 vnWin(cx+cw/2,Y0+1.3,cz,Math.PI/2,1.15,1.15,'open','shlSlab',cIron);
 shnCoalCresset(cx-2.4,Y0+2.2,zf,0,cIron,cDark);

 shlFixedFlushIx({
  key:'shl_blast_furnace@'+(o.v|0),set:'shell-fixed',name:'Xelroda blast furnace casting house',
  culture:'iziz',wealth:.45,types:['industry'],lot:[22,20],residence:false,
  bodies:[{id:'casthouse',poly:shlRectPoly(cw,cd,cx,cz),y:Y0,levels:[{h:ch}],wall:.30,slab:.25,roof:'flat',
   doors:[{at:[cx-.8,zf],w:1.2}],program:[['izwork_smith']]}]
 });
}

function shlBeamBridge(x0,y0,z0,x1,y1,z1,cIron){
 for(const dz of[-.45,.45])vBeam([x0,y0,z0+dz],[x1,y1,z1+dz],.16,cIron,'shlSlab');
 vBeam([x0,y0+.85,z0-.45],[x1,y1+.85,z1-.45],.07,cIron,'shlSlab');
}

// ---------------------------------------------------------------- 4. DEBT-PEON LOCKUP & STOCKADE (shl_peon_lockup)
function buildShlPeonLockup(G,o){reseed(8731+(o.v|0));
 const cConc=vC(vPick(SHLPAL.ferrocrete)),cSlag=vC(vPick(SHLPAL.slag)),cIron=vC(vPick(SHLPAL.slabIron));
 const cDark=vC(vPick(SHLPAL.darkIron)),cBronze=vC(vPick(SHLPAL.bronze)),cOx=vC(SHLPAL.oxblood[0]);
 const cRed=vC(SHLPAL.redlead[0]),cLime=vC(SHLPAL.lime[0]);

 const W=11.6,D=8.8,H=3.8,Y0=.60,cz=-2.4,zf=cz+D/2;
 vnReg('Debt-peon stockade & Chain-Snapper lockup',0,0,10.5,10.2,{
  culture:'iziz',style:'shell',wealth:'middle',lit:false,type:['military','civic']
 });

 shnSlagPlinth(0,0,cz,W+.8,Y0,D+.8,0,cSlag,cIron);
 shnBatteredBody('shlConc',0,Y0,cz,W,H,D,0,cConc,cIron,cBronze,.34);
 vB('shlConc',0,Y0+H-.16,cz,W+.24,.22,D+.24,0,cConc);
 shnAntiFlyerRoof(0,Y0+H,cz,W+.24,D+.24,0,'af_chevaux_spikes',cIron,cDark,cBronze);

 /* Bailiff corner watch-turret */
 const tx=W/2-.9,tz=cz-D/2+.9;
 vB('shlConc',tx,Y0+H,tz,3.2,3.4,3.2,0,cConc);
 shnAntiFlyerRoof(tx,Y0+H+3.4,tz,3.4,3.4,0,'af_shear_fins',cIron,cDark,cBronze);
 for(let k=0;k<4;k++){const a=k*Math.PI/2,p=loc(tx,tz,0,1.62,a);vnPlate(p[0],Y0+H+1.6,p[1],.75,.55,.14,a);}

 /* Barred cell embrasures + blast door + Anvil-Sun & cohort stencil */
 vnDoor(0,Y0,zf,0,1.25,2.25,'shlSlab',cIron,cDark,true);
 shnHazardChevrons(0,Y0+2.45,zf,0,2.4,.32,cRed,cDark);
 shnCohortStencil(-3.6,Y0+2.85,zf,0,3,cLime,cOx);
 shnAnvilSunBoss(3.6,Y0+2.85,zf,0,.78,cIron,cBronze,cOx,cLime);
 for(const sx of[-3.6,3.6]){
  vnWin(sx,Y0+1.45,zf,0,1.2,.75,'open','shlSlab',cIron);
  for(let b=-2;b<=2;b++)vB('shlSlab',sx+b*.22,Y0+1.4,zf+.14,.055,.86,.06,0,cDark);
 }
 vnWin(0,Y0+1.45,cz-D/2,Math.PI,1.2,.75,'open','shlSlab',cIron);

 /* Front iron-barred stockade exercise yard + manacle bollard */
 const yz=zf+3.2,yw=13.4,yd=5.6;
 vnPaving(0,.02,yz,yw-.6,yd-.6,0,cSlag,10);
 const postY=2.5;
 for(const sx of[-1,1]){
  for(let j=0;j<=4;j++){
   const zz=yz-yd/2+yd*j/4;
   vB('shlSlab',sx*yw/2,0,zz,.16,postY,.16,0,cIron);
   kput('shlSpike',[sx*yw/2,postY,zz],null,[.065,.48,.065],cDark);
  }
  vB('shlSlab',sx*yw/2,postY-.35,yz,.12,.12,yd,0,cDark);
 }
 for(const sx of[-1,1]){
  const seg=yw/2-1.3;
  for(let i=0;i<=4;i++){
   const xx=sx*(1.3+seg*i/4);
   vB('shlSlab',xx,0,yz+yd/2,.14,postY,.14,0,cIron);
   kput('shlSpike',[xx,postY,yz+yd/2],null,[.06,.48,.06],cDark);
  }
  vB('shlSlab',sx*(1.3+seg/2),postY-.35,yz+yd/2,seg,.12,.12,0,cDark);
  shnCoalCresset(sx*1.55,2.05,yz+yd/2,0,cIron,cDark);
 }
 vPst('vPipe',-3.2,0,yz,.18,1.15,cDark);
 vBq('vHoop',-3.2,.88,yz,.22,.22,1,qEuler(0,0,0),cBronze);

 shlFixedFlushIx({
  key:'shl_peon_lockup@'+(o.v|0),set:'shell-fixed',name:'Debt-peon stockade & lockup',
  culture:'iziz',wealth:.35,types:['military','civic'],lot:[20,18],residence:false,
  bodies:[{id:'lockup',poly:shlRectPoly(W,D,0,cz),y:Y0,levels:[{h:H}],wall:.34,slab:.25,roof:'flat',
   doors:[{at:[0,zf],w:1.25}],program:[['iz_vassal_lockup','store']]}]
 });
}

// ---------------------------------------------------------------- 5. ANTI-FLYER HARPOON BATTERY (shl_flyer_battery)
function buildShlFlyerBattery(G,o){reseed(8741+(o.v|0));
 const cConc=vC(vPick(SHLPAL.ferrocrete)),cSlag=vC(vPick(SHLPAL.slag)),cIron=vC(vPick(SHLPAL.slabIron));
 const cDark=vC(vPick(SHLPAL.darkIron)),cBronze=vC(vPick(SHLPAL.bronze)),cOx=vC(SHLPAL.oxblood[0]);
 const cRed=vC(SHLPAL.redlead[0]),cLime=vC(SHLPAL.lime[0]);

 const W=9.2,D=9.2,H1=4.4,H2=4.6,Y0=.80,zf=D/2;
 vnReg('Anti-flyer harpoon & ballista battery',0,0,9.0,15.8,{
  culture:'iziz',style:'shell',wealth:'civic',lit:true,type:['military']
 });

 shnSlagPlinth(0,0,0,W+1.8,Y0,D+1.8,0,cSlag,cIron);
 shnBatteredBody('shlConc',0,Y0,0,W,H1,D,0,cConc,cIron,cBronze,.36);
 shnSlabIronBand(0,Y0+H1,0,W,D,.34,0,cIron,cBronze,false,.36);

 /* Upper battered gun-casemate stage + cantilevered armored gun-deck */
 const W2=7.6,D2=7.6,Y1=Y0+H1+.34;
 kput('shlBatterC',[0,Y1,0],null,[W2,H2,D2],cConc.clone().multiplyScalar(1.04));
 vB('shlSlab',0,Y1+H2-.1,0,W+.6,.55,D+.6,0,cIron);
 for(const sx of[-1,1])for(const sz of[-1,1]){
  kput('shlGusset',[sx*(W2*.42),Y1+H2-.9,sz*(D/2+.1)],vQ(sz>0?0:Math.PI,Math.PI,0),[.14,.85,.85],cDark);
 }

 /* Twin rooftop swivel anti-flyer harpoon/ballista mounts + chevaux spikes */
 const yd=Y1+H2+.45;
 shnAntiFlyerRoof(0,yd,0,W+.5,D+.5,0,'af_chevaux_spikes',cIron,cDark,cBronze);
 shnHarpoonPintle(-2.1,yd,0,-.35,cIron,cDark,cBronze);
 shnHarpoonPintle(2.1,yd,0,.35,cIron,cDark,cBronze);

 /* Ground ordnance door, slit windows, Anvil-Sun crest & coal cressets */
 vnDoor(0,Y0,zf,0,1.25,2.3,'shlSlab',cIron,cDark,false);
 vB('shlSlag',0,0,zf+.55,2.8,Y0,1.1,0,cSlag);
 vnStairs(0,0,zf+1.1+.48,0,2.4,Y0,3,'shlSlag',cSlag);
 shnHazardChevrons(0,Y0+2.5,zf,0,2.4,.32,cRed,cDark);
 shnAnvilSunBoss(0,Y1+2.4,D2*.45,0,1.1,cIron,cBronze,cOx,cLime);
 shnCohortStencil(0,Y0+3.4,zf,0,1,cLime,cOx);
 for(let k=0;k<4;k++){
  const a=k*Math.PI/2,p=loc(0,0,0,D2*.44,a);
  if(k!==0)vnGlowPlate(p[0],Y1+2.2,p[1],1.35,.55,.16,a);
 }
 for(const sx of[-1,1]){
  vnWin(sx*(W/2),Y0+1.5,0,sx*Math.PI/2,1.1,.85,'lit','shlSlab',cIron);
  shnCoalCresset(sx*2.3,Y0+2.3,zf,0,cIron,cDark);
 }

 shlFixedFlushIx({
  key:'shl_flyer_battery@'+(o.v|0),set:'shell-fixed',name:'Anti-flyer harpoon battery magazine',
  culture:'iziz',wealth:.65,types:['military'],lot:[16,16],residence:false,
  bodies:[{id:'magazine',poly:shlRectPoly(W,D,0,0),y:Y0,levels:[{h:H1}],wall:.36,slab:.25,roof:'flat',
   doors:[{at:[0,zf],w:1.25}],program:[['iz_vassal_signals']]}]
 });
}

VERN.def({key:'shl_clamshell_arcology',name:'The Shell (Tiered-Clamshell Arcology)',family:'arcology',
 tags:{culture:'ancient',state:'reclaimed',style:'shell',wealth:'civic',lit:true,landmark:true,type:['civic','military']},
 w:118,d:108,h:96,build:buildShlClamshellArcology});

VERN.def({key:'shl_clamshell_tier',name:'Cleared clamshell valve hall',family:'civic',
 tags:{culture:'iziz',style:'shell',wealth:'civic',lit:true,type:['military','civic']},
 w:26,d:22,h:15,build:buildShlClamshellTier});

VERN.def({key:'shl_blast_furnace',name:'Xelroda blast furnace',family:'industry',
 tags:{culture:'iziz',style:'shell',wealth:'middle',lit:false,type:['industry']},
 w:22,d:20,h:17,build:buildShlBlastFurnace});

VERN.def({key:'shl_peon_lockup',name:'Debt-peon stockade & lockup',family:'military',
 tags:{culture:'iziz',style:'shell',wealth:'middle',lit:false,type:['military','civic']},
 w:20,d:18,h:11,build:buildShlPeonLockup});

VERN.def({key:'shl_flyer_battery',name:'Anti-flyer harpoon battery',family:'military',
 tags:{culture:'iziz',style:'shell',wealth:'civic',lit:true,type:['military']},
 w:16,d:16,h:16,build:buildShlFlyerBattery});
