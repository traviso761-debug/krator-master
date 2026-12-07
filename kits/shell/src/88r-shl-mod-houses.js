/* ================================================================= SHELL: modular brutalist & clamshell houses, drawer & defs (88r)
   [draw]. shlmodDraw(H) builds a 3D Shell brutalist/clamshell dwelling from a SHLMOD record (88p) and its parts (88q),
   complete with hollow furnished interiors (keyed 'shl_mod_<wealth>@<seed>') and cross-kit donor accents (88g izGraftDraw).
   Registers shl_mod_poor, shl_mod_middle, shl_mod_rich (nv: 8; seeds 8791..8896 inside free Shell seed block 8701..8899). */

const SHLMOD_FIT=(function(){
 let wired=false;
 return function(){
  if(wired||typeof SHLMOD==='undefined'||typeof KratorInteriors==='undefined')return;
  wired=true;
  const S=KratorInteriors.sets;
  SHLMOD.setFit(function(it){
   const inst=S.instantiate(it,0,0,0,{baseY:0,register:false,seed:0,prefix:'fit.'});
   return inst.buildings.every(function(B){
    const rep=B.report||{};
    return!(rep.warnings&&rep.warnings.length)&&!(rep.unreached&&rep.unreached.length)&&!(rep.dropped&&rep.dropped.length);
   });
  });
 };
})();

function shlmodColors(H){
 const S=H.style;
 const wallHex=S.wall==='sulfur_conc'?vPick(SHLPAL.sulfurConc):S.wall==='fireclay'?vPick(SHLPAL.fireclay):vPick(SHLPAL.ferrocrete);
 const wall=vC(wallHex);
 return{
  wall,
  upWall:wall.clone().multiplyScalar(1.05),
  brick:vC(vPick(SHLPAL.fireclay)),
  slag:vC(vPick(SHLPAL.slag)),
  iron:vC(vPick(SHLPAL.slabIron)),
  dark:vC(vPick(SHLPAL.darkIron)),
  bronze:vC(vPick(SHLPAL.bronze)),
  oxblood:vC(vPick(SHLPAL.oxblood)),
  redlead:vC(vPick(SHLPAL.redlead)),
  accent:vC(S.palette==='redlead_sulfur'?SHLPAL.redlead[0]:SHLPAL.oxblood[0]),
  lime:vC(SHLPAL.lime[0]),
  shell:vC(vPick(SHLPAL.shellWhite)),
  soffit:vC(SHLPAL.shellSoffit[0])
 };
}

function shlmodSlotCtx(H,slot,y1,col,gctx){
 const F=H.frame,p=slot.split('.'),face=p[0],s=+p[1],b=+p[2];
 const wallT=H.wealth==='poor'?.28:H.wealth==='rich'?.36:.32;
 if(face==='F'){
  const y=s===0?F.plinth:y1,h=F.hs[s],bw=F.W/F.bays;
  let x=F.cx-F.W/2+bw*(b+.5);
  const id=H.slots[slot];
  if(s===0&&SHLMOD.PARTS[id]&&SHLMOD.PARTS[id].slot==='door'&&H.interior&&H.interior.bodies[0]&&H.interior.bodies[0].doors[0]){
   x=H.interior.bodies[0].doors[0].at[0];
  }
  return{x,y,z:F.cz+F.D/2,ry:0,bw,h,s,b,sill:s===0?.98:.88,face:'F',col,H,gctx,wallT};
 }
 if(face==='L'&&F.wing){
  const Wg=F.wing;
  return{x:Wg.cx,y:F.plinth,z:Wg.cz+Wg.D/2,ry:0,bw:Wg.W,h:Wg.h,s:0,b:0,sill:.95,face:'L',col,H,gctx,wallT:.26};
 }
 const fc=F.faces.find(q=>q.id===face);
 if(!fc)return null;
 const y=s===0?F.plinth:y1,h=F.hs[s],bw=F.D/fc.bays,lz=-F.D/2+bw*(b+.5);
 return{x:F.cx+fc.side*(F.W/2),y,z:F.cz+lz,ry:fc.side*(Math.PI/2),bw,h,s,b,sill:s===0?1.05:.92,face,col,H,gctx,wallT};
}

function shlmodDraw(H){
 reseed(8801+((H.seed>>>0)%79));
 const F=H.frame,S=H.style,col=shlmodColors(H);
 const wallT=H.wealth==='poor'?.28:H.wealth==='rich'?.36:.32;
 const wIt=S.wall==='fireclay'?'shlBrick':'shlConc';
 const hCrown=F.kind==='ziggurat_citadel'?4.6:F.kind==='iron_baron_keep'?4.2:2.6;
 const hTot=F.plinth+F.hs.reduce((a,b)=>a+b,0)+hCrown;
 const rSpan=F.court?Math.max(F.court.W,F.court.D)*.54:Math.max(F.W+(F.wing?F.wing.W:0),F.D)*.65+1.4;

 vnReg('Modular Shell dwelling ('+H.wealth+', '+F.kind+')',0,0,rSpan,hTot,{
  culture:'iziz',style:'shell',wealth:H.wealth,lit:!!S.lit,
  type:H.interior?H.interior.types:['single-family dwelling']
 });

 /* 1. Cyclopean slag-basalt plinth + ground battered casemate body */
 shnSlagPlinth(F.cx,0,F.cz,F.W+.65,F.plinth,F.D+.65,0,col.slag,col.iron);
 shnBatteredBody(wIt,F.cx,F.plinth,F.cz,F.W,F.hs[0],F.D,0,col.wall,col.iron,col.bronze,wallT);

 /* 2. Upper storey + riveted slab-iron belt course + roof & anti-flyer armor */
 const gctx={door:null,wins:[],roof:null,yard:null};
 let y1=F.plinth+F.hs[0];
 if(F.storeys===2){
  y1=shnSlabIronBand(F.cx,F.plinth+F.hs[0],F.cz,F.W,F.D,.32,0,col.iron,col.bronze,true,wallT);
  shnBatteredBody(wIt,F.cx,y1,F.cz,F.W,F.hs[1],F.D,0,col.upWall,col.iron,col.bronze,wallT);
  shlmodDrawRoof(H,F.cx,y1+F.hs[1],F.cz,F.W,F.D,col,gctx);
 }else{
  shlmodDrawRoof(H,F.cx,F.plinth+F.hs[0],F.cz,F.W,F.D,col,gctx);
 }

 /* L-wing on stockade_compound */
 if(F.wing){
  const Wg=F.wing;
  shnSlagPlinth(Wg.cx,0,Wg.cz,Wg.W+.45,F.plinth,Wg.D+.45,0,col.slag,col.iron);
  shnBatteredBody(wIt,Wg.cx,F.plinth,Wg.cz,Wg.W,Wg.h,Wg.D,0,col.wall,col.iron,col.bronze,.26);
  vB('shlConc',Wg.cx,F.plinth+Wg.h-.12,Wg.cz,Wg.W+.2,.22,Wg.D+.2,0,col.wall);
  shnAntiFlyerRoof(Wg.cx,F.plinth+Wg.h+.10,Wg.cz,Wg.W+.18,Wg.D+.18,0,'af_chevaux_spikes',col.iron,col.dark,col.bronze);
 }

 /* 3. Scavenged Clamshell Arcology Rib-Shields (~35% on poor & middle) */
 const clamMode=H.slots['clam.salvage'];
 if(clamMode&&clamMode!=='clam_none'){
  const topH=F.hs.reduce((a,b)=>a+b,0)+(F.storeys===2?.32:0);
  shnClamSalvage(F.cx,F.plinth+(clamMode==='clam_roof_shield'?topH:0),F.cz,F.W,F.D,topH,0,
   clamMode,col.shell,col.soffit,col.iron,col.bronze);
 }

 /* 4. Facade openings, blast visors, enclave yards & Anvil-Sun / cohort emblems */
 for(const slot of Object.keys(H.slots).sort()){
  if(slot==='F.roof'||slot==='roof.antiflyer'||slot==='clam.salvage')continue;
  const id=H.slots[slot],fn=SHLMOD_DRAW[id];
  if(!fn)continue;
  if(slot.indexOf('yard.')===0||slot.indexOf('emblem.')===0){
   fn({H,col,gctx,slot});continue;
  }
  if(slot.indexOf('F.awn.')===0){
   const b=+slot.split('.')[2],dc=shlmodSlotCtx(H,'F.0.'+b,y1,col,gctx);
   if(dc){dc.slot=slot;fn(dc);}
   continue;
  }
  const c=shlmodSlotCtx(H,slot,y1,col,gctx);
  if(c)fn(c);
 }

 /* Rear embrasure slit for daylight */
 vnWin(F.cx,F.plinth+1.25,F.cz-F.D/2,Math.PI,.95,.88,H.wealth==='poor'?'open':'glass','shlSlab',col.iron);

 /* 5. Cross-kit donor accents (88g) */
 if(typeof izGraftDraw==='function')izGraftDraw(H,gctx);

 /* 6. Hollow walls & planned room structure (69e) */
 const C=VERN.cur;
 if(C&&C.hollow&&C.hollow.length&&H.interior&&typeof KratorInteriors!=='undefined'){
  if(C.bands)vnBandsDraw(C);
  if(C._stoops&&typeof vnStoopsDraw==='function')vnStoopsDraw(C);
  vnHollowFlush(C);
  vnIxStructure(C,H.interior);
  shlmodDressIxStairs(H,col);
  C.hollow.length=0;
 }
}

function shlmodDressIxStairs(H,col){
 if(!H.interior||typeof VHOLLOW==='undefined'||!VHOLLOW.plans)return;
 const inst=VHOLLOW.plans[H.interior.key];if(!inst||!inst.buildings)return;
 const stC=col.iron,rlC=col.bronze;
 for(const Bd of inst.buildings){
  for(const S of Bd.stairs||[]){
   if(!S.foot||!S.top||!S.dir)continue;
   const d=S.dir,side=[-d[1],d[0]],hw=S.w*.5+.04;
   for(const sg of[-1,1]){
    const ox=side[0]*sg*hw,oz=side[1]*sg*hw;
    vBeam([S.foot[0]+ox,S.y0+.12,S.foot[1]+oz],[S.top[0]+ox,S.y1-.06,S.top[1]+oz],.14,stC,'shlSlab');
    vBeam([S.foot[0]+ox,S.y0+.96,S.foot[1]+oz],[S.top[0]+ox,S.y1+.88,S.top[1]+oz],.06,rlC,'shlSlab');
    vB('shlSlab',S.foot[0]+ox,S.y0,S.foot[1]+oz,.07,.96,.07,0,stC);
    vB('shlSlab',S.top[0]+ox,S.y1,S.top[1]+oz,.07,.88,.07,0,stC);
   }
   if(S.kind!=='stair'){
    const rise=S.y1-S.y0,n=Math.max(10,Math.round(rise/.22));
    for(let i=1;i<n;i++){
     const f=i/n;
     vB('shlSlab',S.foot[0]+(S.top[0]-S.foot[0])*f,S.y0+rise*f-.04,S.foot[1]+(S.top[1]-S.foot[1])*f,S.w,.05,.18,S.ry,stC);
    }
   }
  }
 }
}

function shlmodBuild(wealth,G,o){
 SHLMOD_FIT();
 o=o||{};
 const wi=['poor','middle','rich'].indexOf(wealth),v=o.v|0;
 const seed=o.seed!=null?(o.seed>>>0):KMODHOUSE.seedFor(8801,wi,v);
 const id=o.id!=null?String(o.id):'shl_mod_'+wealth+'#'+v;
 const H=o.house||SHLMOD.house({wealth,seed,id,world:o.world,detailMix:o.detailMix});
 G.userData.xmod=H;
 shlmodDraw(H);
}

function buildShlModPoor(G,o){reseed(8881+(o.v|0));shlmodBuild('poor',G,o);}
function buildShlModMiddle(G,o){reseed(8889+(o.v|0));shlmodBuild('middle',G,o);}
function buildShlModRich(G,o){reseed(8791+(o.v|0));shlmodBuild('rich',G,o);}

VERN.def({key:'shl_mod_poor',name:'Shell modular bunker (poor)',family:'dwelling',
 tags:{culture:'iziz',style:'shell',wealth:'poor',lit:false,type:['single-family dwelling']},
 w:12,d:13,h:7,nv:8,build:buildShlModPoor});
VERN.def({key:'shl_mod_middle',name:'Shell modular blockhouse (middle)',family:'dwelling',
 tags:{culture:'iziz',style:'shell',wealth:'middle',lit:false,type:['single-family dwelling']},
 w:16,d:17,h:11,nv:8,build:buildShlModMiddle});
VERN.def({key:'shl_mod_rich',name:'Shell modular bastion keep & citadel (rich)',family:'dwelling',
 tags:{culture:'iziz',style:'shell',wealth:'rich',lit:true,type:['single-family dwelling']},
 w:26,d:24,h:16,nv:8,build:buildShlModRich});
