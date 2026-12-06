/* ================================================================= LIZARDMEN: modular houses, drawer & defs (88r)
   [draw]. lmodDraw(H) draws an LMOD record (88p) across all 7 procedural massings (whorl, carapace, ribhall, vault, tower,
   terrace, court) and registers the six caste modular defs (lz-mod-tender..lz-mod-bulwark, seeds 7006-7011):
   - Sets CURREC.ix = H.interior so core/engine/91i-interiors.js plans, furnishes, tags, cuts away (X / [ ]), and lights
     every room when ?interiors=1 is active.
   - Without ?interiors=1, places light fallback catalog furniture (lzFurnRoom) so the regular sheet's cut-away stays dressed. */
function lmodWallCol(mk){
 if(mk==='cyclo'||mk==='basalt')return P('basalt');
 if(mk==='stoneP')return P('basaltD');
 if(mk==='brick')return P('brick');
 if(mk==='lacq')return P('lacq');
 if(mk==='lacqR')return P('oxblood');
 if(mk==='cane')return P('cane');
 if(mk==='reed')return P('reed');
 return P('earth');
}

function lmodPlinth(w,d,h,H){
 const id=H.slots.plinth,gs=H.style.greenStone;
 lzNoCut(()=>{
  if(id==='basaltPlinth'&&gs){
   box('stoneP',0,0,0,w,h,d,P('basaltD'));
   W(0,h*.6,d/2,0,()=>box('bronzeC',0,0,.02,w-.3,.05,.03,P('verd')));
  }else if(id==='brickPodium'){
   box('brick',0,0,0,w,h,d,P('brick'));
   W(0,h*.62,d/2,0,()=>box('lacqR',0,0,.02,w-.4,.05,.03,P('oxblood')));
  }else{
   box('earthR',0,0,0,w,h,d,P('earthP'));
  }
 });
}

function lmodDomeCell(cx,y0,cz,r,h,mk,col,doors,hornN,hornMk,eyeR,glow){
 const prof=[[r,0],[r*1.03,h*.28],[r*.92,h*.58],[r*.6,h*.86],[r*.18,h*1.12],[r*.03,h*1.3],[0,h*1.32]];
 W(cx,y0,cz,0,()=>{
  lzDome(0,0,prof,{mk,col,seg:14,doors});
  const hCol=P(hornMk==='stoneP'?'basaltD':hornMk==='ivory'?'tusk':hornMk==='bones'?'boneO':'horn');
  for(let i=0;i<hornN;i++){
   const a=i*TAU/hornN+.28,bx=Math.cos(a)*r*1.04,bz=Math.sin(a)*r*1.04;
   const nearDoor=(doors||[]).some(d=>Math.abs((((a-(PI/2-(d.ry||0)))%TAU)+TAU+PI)%TAU-PI)<.62);
   if(nearDoor)continue;
   lzHorn(bx,0,bz,Math.atan2(-bx,-bz),r*1.45,r*.2,{curl:.48,lean:-.24,mk:hornMk,col:hCol,nt:7,ns:6});
  }
  if(eyeR>0)lzDomeEye(prof,h*.72,eyeR,{mk:'bronze',glow:!!glow});
 });
}

function lmodDraw(H){
 const F=H.frame,S=H.style,gs=S.greenStone;
 const wMk=S.wallMat,wCol=lmodWallCol(wMk);
 const rSkin=S.roofSkin,rCol=P(rSkin==='basalt'?'basaltD':rSkin==='shingle'?'oxblood':rSkin==='scaleOlive'?'jade':rSkin==='hideW'?'hide':'reed');
 const ribMk=S.ribMat,ribCol=P(ribMk==='stoneP'?'basaltC':ribMk==='ivory'?'tusk':ribMk==='horn'?'horn':ribMk==='bronzeC'?'verd':'bone');
 const hornMk=gs?'stoneP':(H.standing==='inner'?'ivory':'horn');
 const svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;
 const furnTier=H.standing==='inner'?'court':'common';

 lzCutFloor(F.plinth);

 W(0,0,0,F.skew*.35,()=>{
  /* ---------------------------------------------------------------- 1. WHORL */
  if(F.kind==='whorl'){
   lmodPlinth(H.lot.w-2.4,H.lot.d-2.6,F.plinth,H);
   for(let i=0;i<F.cells.length;i++){
    const C=F.cells[i],last=i===F.cells.length-1,doors=[];
    if(last)doors.push({dh:F.doorH,ry:0,leaf:false});
    if(i>0&&C.lived&&F.cells[i-1].lived){
     const P0=F.cells[i-1];doors.push({dh:Math.min(F.doorH,P0.h*.62),ry:Math.atan2(P0.cx-C.cx,P0.cz-C.cz),leaf:false});
    }
    if(i<F.cells.length-1&&C.lived&&F.cells[i+1].lived){
     const N0=F.cells[i+1];doors.push({dh:Math.min(F.doorH,N0.h*.62),ry:Math.atan2(N0.cx-C.cx,N0.cz-C.cz),leaf:false});
    }
    const eyeR=(S.eyes>0&&(last||(S.eyes>=3&&i>=F.cells.length-3)))?C.r*.15:0;
    lmodDomeCell(C.cx,F.plinth,C.cz,C.r,C.h,wMk==='reed'||wMk==='cane'?'earth':wMk,
     wMk==='reed'||wMk==='cane'?P('earth'):wCol,doors,i%2?5:7,hornMk,eyeR,last&&H.standing==='inner');
    if(i>0){
     const P0=F.cells[i-1],dhP=Math.min(F.doorH,Math.min(P0.r,C.r)*.95);
     W(0,F.plinth,0,0,()=>lzPassage([P0.cx,P0.cz,P0.r],[C.cx,C.cz,C.r],dhP,dhP*LZ_DW,wMk==='brick'?'brick':'earth',wMk==='brick'?P('brick'):P('earth')));
    }
   }
   const big=F.cells[F.cells.length-1];
   lmodPortalFrame(big.cx,F.plinth,big.cz+big.r*1.02,0,F.doorH,H);
   const shFn=LMOD_DRAW[H.slots['shade.0']];
   if(shFn)shFn({x:big.cx,y:F.plinth,z:big.cz+big.r,ry:0,dw:F.doorW,dh:F.doorH,H});
   const bFn=LMOD_DRAW[H.slots.bask];
   if(bFn)bFn({x:-F.chir*(H.lot.w*.26),y:0,z:H.lot.d*.26,H});
   if(!svixOn)lzFurnRoom(big.r*1.2,big.r*1.2,F.plinth,furnTier,{beds:2,ceil:big.h*.75});
   return;
  }

  /* ---------------------------------------------------------------- 2. VAULT (curling tusk lodge) */
  if(F.kind==='vault'){
   const M0=F.halls[0];
   lmodPlinth(M0.W+2.2,M0.L+2.4,F.plinth,H);
   W(0,0,0,-PI/2,()=>{
    lmodOpenTuskVault(M0.L,M0.W,M0.ridgeH,M0.tuskPairs,{
     y0:F.plinth,eaveY:F.plinth+M0.wallH,doorH:F.doorH,skinMk:rSkin,skinCol:rCol,
     wallMk:wMk,greenStone:gs,standing:H.standing,H
    });
    if(S.eyes>0){
     for(let i=0;i<S.eyes;i++){
      const z=(i-(S.eyes-1)/2)*1.35,ey=F.plinth+M0.ridgeH*(i===(S.eyes>>1)?.68:.52);
      lzNoCut(()=>lzEye(M0.L/2+.16,ey,z,PI/2,.3,{mk:'bronze'}));
     }
    }
   });
   const shFn=LMOD_DRAW[H.slots['shade.0']];
   if(shFn)shFn({x:0,y:F.plinth,z:M0.L/2+.14,ry:0,dw:F.doorW,dh:F.doorH,H});
   const bFn=LMOD_DRAW[H.slots.bask];
   if(bFn)bFn({x:F.chir*(M0.W/2+.95),y:0,z:M0.L*.22,H});
   if(!svixOn)lzFurnRoom(M0.W-1.0,M0.L-1.2,F.plinth,furnTier,{beds:3,ceil:M0.ridgeH*.62});
   return;
  }

  /* ---------------------------------------------------------------- 3. TOWER (Interpreter hall + twisted courses) */
  if(F.kind==='tower'){
   const M0=F.halls[0],y0=F.plinth;
   lmodPlinth(H.lot.w-2.2,H.lot.d-2.2,y0,H);
   W(M0.cx,0,M0.cz,0,()=>{
    const T=lzBatterRoom(M0.L,M0.W,y0,M0.wallH,wMk,wCol,{
     lean:F.lean,
     front:[{s:M0.L/2,w:F.doorW,h:F.doorH,openOnly:true}],
     back:[lzVent(F.maxCaste,M0.L/2,M0.wallH*.68)]
    });
    const ceilY=y0+M0.wallH,slabMk=gs?'stoneP':'brick',slabCol=P(gs?'basaltD':'brick');
    lzCourseRing(T.T,ceilY-.24,.24,1.0,slabMk,slabCol,F.doorH+.2>M0.wallH?F.doorW+.5:0);
    lzSlab(T.T,ceilY,.22,slabMk,slabCol,.24);
    const yTop=ceilY+.22,ch=M0.upperH/M0.courses;
    for(let i=0;i<M0.courses;i++){
     const t=M0.courses>1?i/(M0.courses-1):0,cw=lerp(M0.lw0,M0.lw1,t),ry=i*M0.twist;
     const cmk=gs?'cyclo':(i%2?'cane':'brick'),ccol=lmodWallCol(cmk);
     W(0,yTop+i*ch,0,ry,()=>{
      box(cmk,0,0,0,cw,ch+.02,cw,ccol);
      box(S.lacquer==='oxblood'?'lacqR':'lacq',0,ch-.11,0,cw+.14,.12,cw+.14,P(S.lacquer==='oxblood'?'oxblood':'lacq'));
      if(i<S.eyes){
       const face=(i%3)-1;
       lzEye(face*cw*.5+(face?.03:0),ch*.52,face?0:cw*.5+.03,face?face*PI/2:0,cw*.18,{mk:'bronze',glow:i===1&&H.standing==='inner'});
      }
     });
    }
    /* bone/ivory exoskeleton ribs & horn crown */
    for(let i=0;i<F.ribs;i++){
     const a=i*TAU/F.ribs,a1=a+M0.twist*(M0.courses-1);
     beam(ribMk,[Math.cos(a)*M0.lw0*.62,yTop,Math.sin(a)*M0.lw0*.62],[Math.cos(a1)*M0.lw1*.56,yTop+M0.upperH+.18,Math.sin(a1)*M0.lw1*.56],.09,ribCol,true,6);
     lzHorn(Math.cos(a1)*M0.lw1*.46,yTop+M0.upperH+.1,Math.sin(a1)*M0.lw1*.46,Math.atan2(Math.cos(a1),Math.sin(a1)),1.75,.11,{curl:.52,lean:.3,mk:hornMk});
    }
    cone('hideW',0,yTop+M0.upperH,0,M0.lw1*.58,1.55,P('hideD'),F.ribs);
   });
   LMOD_DRAW[H.slots['F.0.0']]({x:M0.cx,y:y0,z:M0.cz+M0.W/2,ry:0,dw:F.doorW,dh:F.doorH,H});
   const shFn=LMOD_DRAW[H.slots['shade.0']];
   if(shFn)shFn({x:M0.cx,y:y0,z:M0.cz+M0.W/2,ry:0,dw:F.doorW,dh:F.doorH,H});
   for(const C of F.cells){
    lmodDomeCell(C.cx,y0,C.cz,C.r,C.h,wMk==='cane'?'earth':wMk,wMk==='cane'?P('earth'):wCol,[{dh:LMOD.doorH(1),ry:0,leaf:false}],5,hornMk,0,false);
   }
   const bFn=LMOD_DRAW[H.slots.bask];
   if(bFn)bFn({x:-F.chir*(H.lot.w*.26),y:0,z:H.lot.d*.26,H});
   if(!svixOn)lzFurnRoom(M0.L-1.0,M0.W-1.0,y0,furnTier,{beds:2,ceil:M0.wallH-.3});
   return;
  }

  /* ---------------------------------------------------------------- 4. TERRACE (2-storey stepped house + caste stair) */
  if(F.kind==='terrace'){
   const M0=F.halls[0],U=F.upper,y0=F.plinth;
   lmodPlinth(M0.L+1.8,M0.W+1.8,y0,H);
   const T1=lzBatterRoom(M0.L,M0.W,y0,M0.wallH,wMk,wCol,{
    lean:F.lean,
    front:[{s:M0.L/2,w:F.doorW,h:F.doorH,openOnly:true}]
   });
   const slabMk=gs?'stoneP':'brick',slabCol=P(gs?'basaltD':'brick');
   lzCourseRing(T1.T,y0+M0.wallH-.24,.24,1.0,slabMk,slabCol,F.doorH+.2>M0.wallH?F.doorW+.5:0);
   lzSlab(T1.T,y0+M0.wallH,.28,slabMk,slabCol,.2);
   /* stepped-back upper storey */
   const dhU=LMOD.doorH(F.caste),dwU=LMOD.doorW(F.caste);
   W(U.cx,0,U.cz,0,()=>{
    const T2=lzBatterRoom(U.L,U.W,U.y,U.wallH,wMk,wCol,{
     lean:{front:.06,back:-.04,left:.06,right:-.03},
     front:[{s:U.L/2,w:dwU,h:dhU,openOnly:true}]
    });
    lzSlab(T2.T,U.y+U.wallH,.26,slabMk,slabCol,.18);
    door(0,U.y,U.W/2-.06,0,dwU);
    lmodPortalFrame(0,U.y,U.W/2+.03,0,dhU,H);
   });
   /* caste-scaled exterior stone/brick stair climbing to terrace deck (#5) */
   lzNoCut(()=>{
    const run=Math.min(M0.W*.78,U.steps*U.tread);
    W(U.stairX,y0,M0.W/2-.2,0,()=>{
     for(let i=0;i<U.steps;i++){
      const t=(i+1)/U.steps;
      box(slabMk,0,0,-t*run,1.05,t*(M0.wallH+.28),run/U.steps+.06,slabCol);
     }
    });
   });
   /* rooftop basking pergola on open terrace half */
   const topFn=LMOD_DRAW[H.slots['top.0']];
   if(topFn)topFn({x:-F.chir*(M0.L*.24),y:U.y,z:.2,L:M0.L*.42,H});
   LMOD_DRAW[H.slots['F.0.0']]({x:0,y:y0,z:M0.W/2,ry:0,dw:F.doorW,dh:F.doorH,H});
   LMOD_DRAW[H.slots['F.vent.0']]({x:-M0.L*.3,y:H.ventSill,z:M0.W/2-.08,ry:0,dh:F.doorH,spanW:1.5,H});
   LMOD_DRAW[H.slots['F.vent.1']]({x:M0.L*.3,y:H.ventSill,z:M0.W/2-.08,ry:0,dh:F.doorH,spanW:1.5,H});
   const shFn=LMOD_DRAW[H.slots['shade.0']];
   if(shFn)shFn({x:0,y:y0,z:M0.W/2,ry:0,dw:F.doorW,dh:F.doorH,H});
   const bFn=LMOD_DRAW[H.slots.bask];
   if(bFn)bFn({x:-F.chir*(M0.L*.24),y:U.y,z:M0.W*.26,H});
   const ornFn=LMOD_DRAW[H.slots['orn.0']];
   if(ornFn)ornFn({x:0,y:y0,z:M0.W/2,L:M0.L,wallH:M0.wallH,dw:F.doorW,dh:F.doorH,H});
   if(!svixOn)lzFurnRoom(M0.L-1.0,M0.W-1.0,y0,furnTier,{beds:3,ceil:M0.wallH-.3});
   return;
  }

  /* ---------------------------------------------------------------- 5. CARAPACE, RIBHALL, & COURT */
  const M0=F.halls[0],y0=F.plinth;
  lmodPlinth(H.lot.w-2.4,H.lot.d-2.4,y0,H);
  W(M0.cx,0,M0.cz,0,()=>{
   lzBatterRoom(M0.L,M0.W,y0,M0.wallH,wMk,wCol,{
    lean:F.lean,
    front:[{s:M0.L/2,w:F.doorW,h:F.doorH,openOnly:true}],
    back:[lzVent(F.maxCaste,M0.L*.32,M0.wallH*.66),lzVent(F.maxCaste,M0.L*.68,M0.wallH*.66)]
   });
   lzRibRoof(M0.L,M0.W,y0+M0.wallH-.04,y0+M0.ridgeH,M0.ribs,{
    mk:rSkin,col:rCol,over:.62,ribMk,ribCol,ribR:.14,
    past:M0.past||.28,ext:M0.ext||.48,
    endMk:wMk==='reed'||wMk==='cane'?'matW':wMk,endCol:wMk==='reed'||wMk==='cane'?P('reedL'):wCol,
    leanEnds:{left:F.lean.left,right:F.lean.right},y0
   });
  });
  LMOD_DRAW[H.slots['F.0.0']]({x:M0.cx,y:y0,z:M0.cz+M0.W/2,ry:0,dw:F.doorW,dh:F.doorH,H});
  LMOD_DRAW[H.slots['F.vent.0']]({x:M0.cx-M0.L*.3,y:y0+Math.min(M0.wallH*.62,H.ventSill*.75),z:M0.cz+M0.W/2-.06,ry:0,dh:F.doorH,spanW:1.4,H});
  LMOD_DRAW[H.slots['F.vent.1']]({x:M0.cx+M0.L*.3,y:y0+Math.min(M0.wallH*.62,H.ventSill*.75),z:M0.cz+M0.W/2-.06,ry:0,dh:F.doorH,spanW:1.4,H});
  const topFn=LMOD_DRAW[H.slots['top.0']];
  if(topFn&&H.slots['top.0']!=='baskPergola')topFn({x:M0.cx,y:y0+M0.ridgeH,z:M0.cz,L:M0.L,H});
  const shFn=LMOD_DRAW[H.slots['shade.0']];
  if(shFn)shFn({x:M0.cx,y:y0,z:M0.cz+M0.W/2,ry:0,dw:F.doorW,dh:F.doorH,H});
  const ornFn=LMOD_DRAW[H.slots['orn.0']];
  if(ornFn)ornFn({x:M0.cx,y:y0,z:M0.cz+M0.W/2,L:M0.L,wallH:M0.wallH,dw:F.doorW,dh:F.doorH,H});

  /* court secondary skewed wing */
  if(F.halls[1]){
   const W1=F.halls[1],dh1=LMOD.doorH(F.caste),dw1=LMOD.doorW(F.caste);
   W(W1.cx,0,W1.cz,W1.wingYaw||0,()=>{
    lzBatterRoom(W1.L,W1.W,y0,W1.wallH,wMk,wCol,{
     lean:{front:.06,back:-.05,left:.07,right:-.04},
     back:[{s:W1.L/2,w:dw1,h:dh1,openOnly:true}]
    });
    lzRibRoof(W1.L,W1.W,y0+W1.wallH-.04,y0+W1.ridgeH,5,{
     mk:rSkin,col:rCol,over:.48,ribMk,ribCol,ribR:.11,past:.24,ext:.32,
     endMk:wMk==='reed'||wMk==='cane'?'matW':wMk,endCol:wCol,leanEnds:{left:.07,right:-.04},y0
    });
    door(0,y0,-W1.W/2+.06,PI,dw1);
   });
  }
  /* budded dome annex or court kiln dome */
  for(const C of F.cells){
   lmodDomeCell(C.cx,y0,C.cz,C.r,C.h,wMk==='reed'||wMk==='cane'?'earth':wMk,
    wMk==='reed'||wMk==='cane'?P('earth'):wCol,[{dh:LMOD.doorH(Math.min(2,F.caste)),ry:0,leaf:false}],5,hornMk,
    S.eyes>=3?C.r*.14:0,false);
  }
  const bFn=LMOD_DRAW[H.slots.bask];
  if(bFn)bFn({x:-F.chir*(H.lot.w*.26),y:0,z:H.lot.d*.26,H});
  const yFn=LMOD_DRAW[H.slots['yard.0']];
  if(yFn)yFn({x:F.chir*(H.lot.w*.28),y:0,z:-H.lot.d*.24,H});
  if(!svixOn)lzFurnRoom(M0.L-.8,M0.W-.8,y0,furnTier,{beds:2,ceil:M0.ridgeH*.6});
 });
}

function lmodMakeDef(key,name,seedNum,caste,w,d,h){
 defBuilding({
  key,name,seed:seedNum,caste,cut:true,w,d,h,budget:115000,
  tags:{types:['dwelling-multi'],wealth:'middle',role:'dwelling'},
  note:'Modular Lizardmen dwelling (caste '+caste+'): standing x caste procedural massing, open triangle entrance sized for all castes housed, unglazed screened vents, sun-basking slab/terrace, and hollow kits/interiors rooms.',
  build(o){
   o=o||{};const v=o.v|0;
   const standing=o.standing||(['outer','middle','inner'][v%3]);
   const site=o.site||(standing==='inner'&&v>=23?'basilisk':'gila');
   const hSeed=o.seed!=null?o.seed:(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.seedFor?KMODHOUSE.seedFor(seedNum,caste,v):KRAND.hash(seedNum,caste,v));
   const id=o.id!=null?o.id:(key+'#'+v);
   const H=o.house||LMOD.house({caste,standing,seed:hSeed,id,site,world:o.world,rain:o.rain});
   if(typeof CURREC!=='undefined'&&CURREC){CURREC.ix=H.interior;CURREC.lmod=H;}
   lmodDraw(H);
  }
 });
}

if(typeof defBuilding==='function'){
 lmodMakeDef('lz-mod-tender','Modular Tender house',7006,1,26,24,13);
 lmodMakeDef('lz-mod-maker','Modular Maker house',7007,2,28,26,14);
 lmodMakeDef('lz-mod-drover','Modular Drover house',7008,3,34,26,15);
 lmodMakeDef('lz-mod-warrior','Modular Warrior lodge',7009,4,34,28,16);
 lmodMakeDef('lz-mod-seer','Modular Interpreter tower',7010,5,32,28,24);
 lmodMakeDef('lz-mod-bulwark','Modular Bulwark vault',7011,6,28,30,17);
}
if(typeof module!=='undefined')module.exports={lmodDraw,lmodMakeDef};
