/* ================================================================= CHICHANI: modular houses, 11-frame 3D drawer & defs (88r)
   [draw]. chModDraw(H) draws any CHICMOD record (88p) across all 11 Archaic Shim & Chichani Homelands massings:
     - poor:   horned_pile_hut, battered_fret_cottage, moss_basalt_cell
     - middle: tapered_drum_court, kund_courtyard_house, ribbed_vault_hall, keyhole_rowhouse
     - rich:   nymphaeum_oculus_manor, mandapa_oculus_compound, rekha_clan_sanctuary, lotus_terrace_villa
   Registers:
     - chic-mod-poor (seed 8801, w: 11.6, d: 12.0, h: 6.8)
     - chic-mod-middle (seed 8802, w: 15.6, d: 16.4, h: 10.4)
     - chic-mod-rich (seed 8803, w: 21.0, d: 22.0, h: 15.0)
     - chic-mod-moss-shrine (seed 8804, w: 15.6, d: 16.4, h: 10.4 — moss: 0.80 & Vothic detailMix showcase)
   Binds CURREC.ix = H.interior, CURREC.xmod = H, and places scene marker userData.xmod = H for Randomize seed / Copy seed. */

function chModFurnishFallback(H){
 const F=H.frame,M=F.main,y=F.plinth+.02;
 if(F.kind==='tapered_drum_court'){
  const D0=F.drums[0];
  FURNISH('voth_prayer_mat',D0.cx,y,D0.cz-.85,0);
  FURNISH('voth_offering_table',D0.cx,y,D0.cz-1.55,0);
  FURNISH('voth_tavern_table',D0.cx-.95,y,D0.cz+.35,PI*.5);
  FURNISH('generic_poor_straw_bed',D0.cx+1.05,y,D0.cz-.25,-PI*.5);
  FURNISH('generic_storage_jar',D0.cx-1.35,y,D0.cz-.95,0);
  return 5;
 }
 if(F.kind==='mandapa_oculus_compound'){
  const WL=F.wings[0],WR=F.wings[1];
  FURNISH('voth_court_sun_altar',M.cx,y,M.cz-2.65,0);
  FURNISH('voth_offering_table',WL.cx,y,WL.cz-2.2,0);
  FURNISH('voth_tavern_table',WL.cx,y,WL.cz+.8,0);
  FURNISH('voth_court_baldachin_bed',WR.cx,y,WR.cz-1.8,0);
  FURNISH('voth_court_strongbox',WR.cx,y,WR.cz+2.1,PI);
  return 5;
 }
 if(F.kind==='rekha_clan_sanctuary'){
  const SP=F.spire;
  FURNISH('voth_court_sun_altar',SP.cx,y,SP.cz-.65,0);
  FURNISH('voth_court_sun_throne',M.cx,y,M.cz-1.85,0);
  FURNISH('voth_court_baldachin_bed',F.wings[0].cx,y,F.wings[0].cz-1.2,0);
  FURNISH('voth_court_strongbox',M.cx-2.6,y,M.cz-1.6,0);
  FURNISH('voth_shrine_urn',SP.cx-1.4,y,SP.cz-.8,0);
  return 5;
 }
 const hw=Math.max(.9,M.w*.5-1.15),hd=Math.max(.9,M.d*.5-1.15);
 if(H.wealth==='poor'){
  FURNISH('generic_poor_straw_bed',M.cx-hw+.2,y,M.cz-.35,PI*.5);
  FURNISH('voth_shrine_urn',M.cx+hw-.2,y,M.cz-hd+.25,-PI*.5);
  FURNISH('generic_chest',M.cx+hw-.2,y,M.cz+.65,-PI*.5);
  FURNISH('generic_storage_jar',M.cx-hw+.25,y,M.cz+hd-.25,0);
  FURNISH('generic_veg_basket',M.cx+.45,y,M.cz-.65,0);
  return 5;
 }
 if(H.wealth==='middle'){
  FURNISH('voth_tavern_table',M.cx-.85,y,M.cz-.25,0);
  FURNISH('voth_tavern_bench',M.cx-.85,y,M.cz+.55,PI);
  FURNISH('voth_offering_table',M.cx+hw-.25,y,M.cz-hd+.35,-PI*.5);
  FURNISH('generic_poor_straw_bed',M.cx-hw+.3,y,M.cz-hd+.45,0);
  FURNISH('generic_chest',M.cx+hw-.25,y,M.cz+.75,-PI*.5);
  return 5;
 }
 /* rich */
 FURNISH('voth_court_baldachin_bed',M.cx+hw-.65,y,M.cz-.45,-PI*.5);
 FURNISH('voth_court_sun_altar',M.cx-hw+.65,y,M.cz-hd+.45,0);
 FURNISH('voth_court_strongbox',M.cx+hw-.45,y,M.cz+hd-.55,PI);
 FURNISH('voth_court_lectern',M.cx-1.35,y,M.cz+.45,0);
 FURNISH('voth_shrine_lantern',M.cx,y,M.cz-hd+.35,0);
 return 5;
}

/* Calibrated lot curb & corner markers so every seed spans its exact plot footprint cleanly within 3.5% of defBuilding(w, d) */
function chLotCurb(lotW,lotD,plinthH,mossAmt,seed,o){
 const opt=o||{};
 const hw=lotW*.5-.16,hd=lotD*.5-.16;
 const curbH=Math.min(.28,plinthH*.55);
 svNoWalk(()=>{
  box('paving',0,.01,0,lotW-.12,.04,lotD-.12,P('cobble'));
  /* Back & side low mossed boundary curbs + corner lakeside bollards */
  box('basalt',0,.04,-hd,lotW-.16,curbH,.26,P('basaltWet'));
  box('basalt',-hw,.04,0,.26,curbH,lotD-.48,P('basaltWet'));
  box('basalt',hw,.04,0,.26,curbH,lotD-.48,P('basaltWet'));
  const gap=opt.frontGap==null?3.6:opt.frontGap;
  const segW=(lotW-.16-gap)*.5;
  if(segW>.4){
   box('basalt',-(gap*.5+segW*.5),.04,hd,segW,curbH,.26,P('basaltWet'));
   box('basalt',gap*.5+segW*.5,.04,hd,segW,curbH,.26,P('basaltWet'));
  }
  for(const sx of[-1,1])for(const sz of[-1,1]){
   box('basalt',sx*hw,.04,sz*hd,.36,curbH+.14,.36,P('basaltDark'));
  }
  chMossDress(0,curbH+.04,0,lotW-.2,lotD-.2,mossAmt,seed^0x51a3);
 });
}

function chPeakStandard(x,y0,z,targetY,o){
 const opt=o||{};
 const h=targetY-y0;
 if(h<=.08)return;
 svNoWalk(()=>{
  W(x,y0,z,0,()=>{
   const rRing=Math.min(.24,h*.28);
   const shaftH=Math.max(.06,h-rRing*2);
   cyl(opt.mk||'bronze',0,0,0,.045,shaftH,P('brassWorn'),8);
   ring(opt.ringMk||'gilt',0,shaftH+rRing,0,rRing,.03,P(opt.ringMk==='gilt'?'gilt':'brassWorn'),0,PI*.5,0,12);
  });
 });
}

function chModDraw(H){
 const F=H.frame,S=H.style,M=F.main;
 const lotW=H.lot.w,lotD=H.lot.d,y0=F.plinth,moss=S.moss;
 const wMk=CHICMOD.PARTS[H.slots.masonry].mk||'tuff';
 const svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;

 chLotCurb(lotW,lotD,y0,moss,H.seed,{frontGap:Math.max(3.2,F.doorW+1.8)});

 /* ================================================================ 1. HORNED PILE HUT (poor) */
 if(F.kind==='horned_pile_hut'){
  /* Lakeside stout timber piles + plank deck */
  const dw=M.w+1.4,dd=M.d+1.6;
  svNoWalk(()=>{
   W(M.cx,0,M.cz,0,()=>{
    const nx=3,nz=3;
    for(let ix=0;ix<=nx;ix++)for(let iz=0;iz<=nz;iz++){
     const px=lerp(-dw*.46,dw*.46,ix/nx),pz=lerp(-dd*.46,dd*.46,iz/nz);
     cyl('beam',px,0,pz,.13,y0-.08,P('woodDark'),8);
    }
   });
  });
  W(M.cx,0,M.cz,0,()=>box('wood',0,y0-.12,0,dw,.12,dd,P('wood')));
  const stRun=1.35,stFootZ=M.cz+dd*.5+stRun;
  svStair(M.cx,stFootZ,0,y0,PI,{w:1.35,run:stRun,style:'open',mk:'wood',col:P('wood')});

  W(M.cx,0,M.cz,0,()=>{
   chHollowBlock(M.w,M.d,y0,M.wallH,{
    t:.34,mk:'banco',floorMk:'wood',floorCol:P('wood'),
    front:[{x:0,y:y0,w:F.doorW+.16,h:F.doorH+.12,kind:'door'}],
    back:[chModWindowSpec(0,y0+1.10,H,{})],
    left:[chModWindowSpec(0,y0+1.10,H,{})],
    right:[chModWindowSpec(0,y0+1.10,H,{})]
   });
   if(H.slots.frieze==='blitrit_key_fret'){
    chKeyFretWrap(M.w,M.d,y0+M.wallH-.52,.42,{frontGapW:F.doorW+.9,frontGapX:0});
   }
   const roofBase=y0+M.wallH;
   const avail=F.peakH-roofBase-.62;
   const rise=avail*.68,hornLift=avail*.32;
   chHornedRoof(M.w,M.d,roofBase,rise,{mk:'thatch',hornLift});
   chMossDress(0,roofBase,0,M.w+.8,M.d+.8,moss*.85,H.seed);
  });
  CHICMOD_DRAW[H.slots.portal]({x:M.cx,y:y0,z:M.cz+M.d*.5,ry:0,dw:F.doorW,dh:F.doorH,H,name:'pile-hut-door'});
  CHICMOD_DRAW[H.slots.yard]({x:F.chir*(lotW*.30),y:.05,z:lotD*.28,spanX:.85,ry:.2});
  chDrawGrafts(H,{
   door:{x:M.cx,y:y0,z:M.cz+M.d*.5,ry:0,w:F.doorW,h:F.doorH},
   parapet:{x:M.cx,y:y0+M.wallH,z:M.cz,w:M.w,d:M.d},
   yard:{x:-F.chir*(lotW*.30),y:.05,z:lotD*.26,ry:0}
  });
  if(!svixOn)chModFurnishFallback(H);
  chWalkTarget('approach',M.cx,0,stFootZ+.35,{outside:true});
  chWalkTarget('interior',M.cx,y0,M.cz,{});
  return;
 }

 /* ================================================================ 2. BATTERED FRET COTTAGE (poor) */
 if(F.kind==='battered_fret_cottage'){
  W(M.cx,0,M.cz,0,()=>chPlinth(M.w+.9,M.d+.9,y0,{mk:'basalt'}));
  const stRun=1.10,stFootZ=M.cz+(M.d+.9)*.5+stRun;
  svStair(M.cx,stFootZ,0,y0,PI,{w:1.45,run:stRun,style:'solid',mk:'basalt',col:P('basalt')});

  const roofY=y0+M.wallH;
  W(M.cx,0,M.cz,0,()=>{
   chBatteredBlock(M.w,M.d,y0,M.wallH,{
    t:.44,mk:wMk,
    front:[{x:0,y:y0,w:F.doorW+.20,h:F.doorH+.16,kind:'door'}],
    back:[chModWindowSpec(-M.w*.22,y0+1.15,H,{}),chModWindowSpec(M.w*.22,y0+1.15,H,{})],
    left:[chModWindowSpec(0,y0+1.15,H,{})],
    right:[chModWindowSpec(0,y0+1.15,H,{})]
   });
   /* Signature recessed Blitrit crimson key-fret frieze belting upper battered wall */
   chKeyFretWrap(M.w,M.d,y0+M.wallH-.96,.66,{frontGapW:F.doorW+1.25,frontGapX:0});
   CHICMOD_DRAW.corbel_tuff_parapet({x:0,z:0,w:M.w,d:M.d,y:roofY,topH:F.peakH-roofY});
   chMossDress(0,roofY+.30,0,M.w+.2,M.d+.2,moss,H.seed);
  });
  CHICMOD_DRAW[H.slots.portal]({x:M.cx,y:y0,z:M.cz+M.d*.5,ry:0,dw:F.doorW,dh:F.doorH,H,name:'fret-cottage-door'});
  CHICMOD_DRAW.pithoi_urn_pair({x:M.cx,y:y0,z:M.cz+M.d*.5+.42,spanX:F.doorW*.5+1.05});
  if(H.slots.yard==='bloodreed_drying_rack'){
   chBloodReedRack(F.chir*(lotW*.30),.05,lotD*.26,.18,{L:2.1,h:1.7});
  }
  chDrawGrafts(H,{
   door:{x:M.cx,y:y0,z:M.cz+M.d*.5,ry:0,w:F.doorW,h:F.doorH},
   parapet:{x:M.cx,y:roofY-.42,z:M.cz,w:M.w,d:M.d},
   yard:{x:-F.chir*(lotW*.32),y:.05,z:lotD*.28,ry:0}
  });
  if(!svixOn)chModFurnishFallback(H);
  chWalkTarget('approach',M.cx,0,stFootZ+.35,{outside:true});
  chWalkTarget('interior',M.cx,y0,M.cz,{});
  return;
 }

 /* ================================================================ 3. MOSS BASALT CELL (poor) */
 if(F.kind==='moss_basalt_cell'){
  W(M.cx,0,M.cz,0,()=>chPlinth(M.w+.8,M.d+.8,y0,{mk:'basalt'}));
  const stRun=1.10,stFootZ=M.cz+(M.d+.8)*.5+stRun;
  svStair(M.cx,stFootZ,0,y0,PI,{w:1.40,run:stRun,style:'solid',mk:'basalt',col:P('basalt')});

  const roofY=y0+M.wallH;
  W(M.cx,0,M.cz,0,()=>{
   chHollowBlock(M.w,M.d,y0,M.wallH,{
    t:.44,mk:'basalt',
    front:[{x:0,y:y0,w:F.doorW+.18,h:F.doorH+.14,kind:'door'}],
    back:[chModWindowSpec(0,y0+1.10,H,{})],
    left:[chModWindowSpec(0,y0+1.10,H,{})],
    right:[chModWindowSpec(0,y0+1.10,H,{})]
   });
   if(H.slots.frieze==='blitrit_key_fret'){
    chKeyFretWrap(M.w,M.d,y0+M.wallH-.74,.52,{frontGapW:F.doorW+1.1,frontGapX:0,barMk:'ashlar'});
   }
   CHICMOD_DRAW.stepped_basalt_slab({x:0,z:0,w:M.w+.16,d:M.d+.16,y:roofY,rise:F.peakH-roofY});
   chMossDress(0,roofY+.15,0,M.w+.2,M.d+.2,Math.min(1,moss+.18),H.seed);
  });
  CHICMOD_DRAW[H.slots.portal]({x:M.cx,y:y0,z:M.cz+M.d*.5,ry:0,dw:F.doorW,dh:F.doorH,H,name:'basalt-cell-door'});
  chBloodReedRack(F.chir*(lotW*.31),.05,lotD*.22,-.22,{L:2.2,h:1.75});
  chDrawGrafts(H,{
   door:{x:M.cx,y:y0,z:M.cz+M.d*.5,ry:0,w:F.doorW,h:F.doorH},
   parapet:{x:M.cx,y:roofY,z:M.cz,w:M.w,d:M.d},
   yard:{x:-F.chir*(lotW*.31),y:.05,z:lotD*.26,ry:0}
  });
  if(!svixOn)chModFurnishFallback(H);
  chWalkTarget('approach',M.cx,0,stFootZ+.35,{outside:true});
  chWalkTarget('interior',M.cx,y0,M.cz,{});
  return;
 }

 /* ================================================================ 4. TAPERED DRUM COURT (middle) */
 if(F.kind==='tapered_drum_court'){
  const cw=lotW-1.2,cd=lotD-1.6;
  W(0,0,-.35,0,()=>chPlinth(cw,cd,y0,{mk:'ashlar',topMk:'mosaic'}));
  const stRun=1.15,stFootZ=-.35+cd*.5+stRun;
  svStair(0,stFootZ,0,y0,PI,{w:2.2,run:stRun,style:'solid',mk:'ashlar',col:P('ashlar')});

  /* Curved front walled courtyard parapet with brass trim (40babeb35159a35da747c0c1ce5454d1.jpg) */
  svNoWalk(()=>{
   for(const sx of[-1,1]){
    W(sx*(cw*.30),y0,-.35+cd*.5-.26,0,()=>{
     box('stucco',0,0,0,cw*.32,1.62,.36,P('stucco'));
     box('bronze',0,1.62,0,cw*.33,.08,.42,P('brassWorn'));
    });
   }
   medallion('sun_medallion',0,y0+.01,2.2,3.2,{round:true,seg:24});
  });

  /* Primary 2-storey tapered clan drum + navigable exterior stone flight to upper door */
  const D0=F.drums[0];
  const floor1Y=y0+3.15;
  chTaperedDrum(D0.cx,y0,D0.cz,D0.rBot,D0.rTop,D0.h,{
   seg:12,mk:'stucco',doorYaw:0,doorH:F.doorH,
   capH:Math.max(2.2,F.peakH-(y0+D0.h)-.95)
  });
  /* Calibrate spire tip precisely to F.peakH */
  chPeakStandard(D0.cx,y0+D0.h+Math.max(2.2,F.peakH-(y0+D0.h)-.95),D0.cz,F.peakH,{ringMk:'gilt'});
  CHICMOD_DRAW[H.slots.portal]({x:D0.cx,y:y0,z:D0.cz+D0.rBot,ry:0,dw:1.35,dh:F.doorH,H,name:'drum0-door'});
  /* Walkable upper drum floor + exterior stone stair climbing alongside drum */
  const pUp=[];
  for(let i=0;i<12;i++){
   const a=(i/12)*TAU;
   pUp.push([D0.cx+Math.sin(a)*(D0.rTop-.44),D0.cz+Math.cos(a)*(D0.rTop-.44)]);
  }
  svFloor(pUp,floor1Y);
  const stX=D0.cx+F.chir*(D0.rBot+.68);
  svStair(stX,D0.cz+2.85,y0,floor1Y,PI,{w:1.25,run:3.6,style:'solid',mk:'ashlar',col:P('ashlar')});
  svLanding(stX,D0.cz-.95,floor1Y,1.45,1.25,{mk:'ashlar',col:P('ashlar'),t:.22});

  if(F.drums[1]){
   const D1=F.drums[1];
   chTaperedDrum(D1.cx,y0,D1.cz,D1.rBot,D1.rTop,D1.h,{seg:12,mk:'stucco',doorYaw:0,doorH:2.20,capH:2.05});
   chKeyholePortal(D1.cx,y0,D1.cz+D1.rBot,0,{doorW:1.15,doorH:2.18,collarMk:'basalt',lit:false,registerDoor:false,name:'drum1-door'});
  }
  chMossDress(0,y0+1.6,-.35,cw,cd,moss,H.seed);
  CHICMOD_DRAW[H.slots.yard]({x:-F.chir*(cw*.34),y:y0,z:3.2,spanX:.85});
  chDrawGrafts(H,{
   door:{x:D0.cx,y:y0,z:D0.cz+D0.rBot,ry:0,w:1.35,h:F.doorH},
   parapet:{x:0,y:y0+1.62,z:-.35,w:cw-.4,d:cd-.4},
   yard:{x:F.chir*(cw*.34),y:y0,z:3.4,ry:0}
  });
  if(!svixOn)chModFurnishFallback(H);
  chWalkTarget('approach',0,0,stFootZ+.35,{outside:true});
  chWalkTarget('drum0',D0.cx,y0,D0.cz,{});
  return;
 }

 /* ================================================================ 5. KUND COURTYARD HOUSE (middle) */
 if(F.kind==='kund_courtyard_house'){
  const cw=lotW-1.1,cd=lotD-1.5;
  W(0,0,-.30,0,()=>chPlinth(cw,cd,y0,{mk:'basalt'}));
  const stRun=1.10,stFootZ=-.30+cd*.5+stRun;
  svStair(0,stFootZ,0,y0,PI,{w:2.0,run:stRun,style:'solid',mk:'basalt',col:P('basalt')});

  /* Rear basalt main hall + stepped corbelled roof + central Sun-lantern spirelet */
  const roofY=y0+M.wallH;
  W(M.cx,0,M.cz,0,()=>{
   chHollowBlock(M.w,M.d,y0,M.wallH,{
    t:.44,mk:'basalt',
    front:[
     {x:0,y:y0,w:F.doorW+.20,h:F.doorH+.16,kind:'door'},
     chModWindowSpec(-M.w*.30,y0+1.15,H,{}),
     chModWindowSpec(M.w*.30,y0+1.15,H,{})
    ],
    back:[chModWindowSpec(-M.w*.25,y0+1.15,H,{}),chModWindowSpec(M.w*.25,y0+1.15,H,{})],
    left:[chModWindowSpec(0,y0+1.15,H,{})],
    right:[chModWindowSpec(0,y0+1.15,H,{})]
   });
   CHICMOD_DRAW.stepped_kund_eave({w:M.w+.2,d:M.d+.2,y:roofY});
   /* Central Deccan basalt shikharika turret rising to F.peakH */
   const turBase=roofY+.96,turH=Math.max(1.8,F.peakH-turBase-.85);
   svNoWalk(()=>{
    box('basalt',0,turBase,0,2.8,turH*.58,2.8,P('basalt'));
    box('basaltPol',0,turBase+turH*.58,0,2.0,turH*.42,2.0,P('basaltDark'));
    cone('basalt',0,turBase+turH,0,1.35,.55,P('basaltWet'),8);
   });
   chPeakStandard(0,turBase+turH+.52,0,F.peakH,{});
   chMossDress(0,roofY+.35,0,M.w+.2,M.d+.2,Math.min(1,moss+.20),H.seed);
  });
  CHICMOD_DRAW[H.slots.portal]({x:M.cx,y:y0,z:M.cz+M.d*.5,ry:0,dw:F.doorW,dh:F.doorH,H,name:'kund-main-door'});

  /* Flanking U-wings with turned Hoysala porch pillars & Deccan cusped arches around central kund */
  for(let wi=0;wi<F.wings.length;wi++){
   const Wg=F.wings[wi],sign=wi===0?1:-1;
   W(Wg.cx,0,Wg.cz,0,()=>{
    chHollowBlock(Wg.w,Wg.d,y0,Wg.wallH,{
     t:.42,mk:'basalt',
     front:[chModWindowSpec(0,y0+1.10,H,{})],
     back:[],
     left:sign<0?[{x:0,y:y0,w:1.25,h:2.20,kind:'door'}]:[chModWindowSpec(0,y0+1.10,H,{})],
     right:sign>0?[{x:0,y:y0,w:1.25,h:2.20,kind:'door'}]:[chModWindowSpec(0,y0+1.10,H,{})]
    });
    CHICMOD_DRAW.stepped_kund_eave({w:Wg.w+.16,d:Wg.d+.16,y:y0+Wg.wallH});
    chMossDress(0,y0+Wg.wallH+.30,0,Wg.w,Wg.d,Math.min(1,moss+.20),H.seed+wi*31);
   });
   chCuspedArch(Wg.cx+sign*(Wg.w*.5),y0,Wg.cz,sign*PI*.5,1.20,2.18,{mk:'basalt',leaf:true,name:'kund-wing-'+wi});
   for(const pz of[-1.65,1.65]){
    chHoysalaPillar(Wg.cx+sign*(Wg.w*.5+.65),y0,Wg.cz+pz,Wg.wallH-.15,{mk:'basaltPol',r:.22});
   }
  }
  /* Central sunken/curbed stepped kund spout-basin */
  chKundBasin(F.kund.cx,y0,F.kund.cz,F.kund.w,F.kund.d,{moss:Math.min(1,moss+.25)});
  chDrawGrafts(H,{
   door:{x:M.cx,y:y0,z:M.cz+M.d*.5,ry:0,w:F.doorW,h:F.doorH},
   parapet:{x:M.cx,y:roofY,z:M.cz,w:M.w,d:M.d},
   yard:{x:0,y:y0,z:F.kund.cz+2.65,ry:0}
  });
  if(!svixOn)chModFurnishFallback(H);
  chWalkTarget('approach',0,0,stFootZ+.35,{outside:true});
  chWalkTarget('rear_hall',M.cx,y0,M.cz,{});
  return;
 }

 /* ================================================================ 6. RIBBED VAULT HALL (middle) */
 if(F.kind==='ribbed_vault_hall'){
  W(M.cx,0,M.cz,0,()=>chPlinth(M.w+2.0,M.d+1.4,y0,{mk:'basalt'}));
  const stRun=1.15,stFootZ=M.cz+(M.d+1.4)*.5+stRun;
  svStair(M.cx,stFootZ,0,y0,PI,{w:1.85,run:stRun,style:'solid',mk:'basalt',col:P('basalt')});

  const roofY=y0+M.wallH;
  const vaultRise=Math.max(2.6,F.peakH-roofY-1.22);
  W(M.cx,0,M.cz,0,()=>{
   chHollowBlock(M.w,M.d,y0,M.wallH,{
    t:.46,mk:wMk,
    front:[
     {x:0,y:y0,w:F.doorW+.22,h:F.doorH+.16,kind:'door'},
     chModWindowSpec(-M.w*.30,y0+1.25,H,{}),
     chModWindowSpec(M.w*.30,y0+1.25,H,{})
    ],
    back:[chModWindowSpec(-M.w*.25,y0+1.25,H,{}),chModWindowSpec(M.w*.25,y0+1.25,H,{})],
    left:[chModWindowSpec(-2.2,y0+1.25,H,{}),chModWindowSpec(2.2,y0+1.25,H,{})],
    right:[chModWindowSpec(-2.2,y0+1.25,H,{}),chModWindowSpec(2.2,y0+1.25,H,{})]
   });
   /* Internal cross-wall with open arched doorway connecting vault_front and vault_back */
   chWallPanel(M.w-.9,y0,M.wallH,[{x:0,y:y0,w:1.38,h:2.35,kind:'door'}],{t:.34,mk:wMk});
   if(H.slots.frieze==='blitrit_key_fret'){
    chKeyFretWrap(M.w,M.d,roofY-.72,.54,{frontGapW:F.doorW+1.2,frontGapX:0});
   }
   CHICMOD_DRAW.buttress_stone_vault({x:0,z:0,w:M.w,d:M.d,y:roofY,rise:vaultRise,ribs:F.ribs});
   chPeakStandard(0,roofY+vaultRise+1.05,0,F.peakH,{});
   chMossDress(0,roofY,0,M.w+.8,M.d+.4,moss,H.seed);
  });
  CHICMOD_DRAW[H.slots.portal]({x:M.cx,y:y0,z:M.cz+M.d*.5,ry:0,dw:F.doorW,dh:F.doorH,H,name:'vault-hall-door'});
  CHICMOD_DRAW[H.slots.yard]({x:F.chir*(lotW*.33),y:.05,z:lotD*.28,spanX:.85});
  chDrawGrafts(H,{
   door:{x:M.cx,y:y0,z:M.cz+M.d*.5,ry:0,w:F.doorW,h:F.doorH},
   parapet:{x:M.cx,y:roofY,z:M.cz,w:M.w,d:M.d},
   yard:{x:-F.chir*(lotW*.33),y:.05,z:lotD*.28,ry:0}
  });
  if(!svixOn)chModFurnishFallback(H);
  chWalkTarget('approach',M.cx,0,stFootZ+.35,{outside:true});
  chWalkTarget('vault_front',M.cx,y0,M.cz+M.d*.22,{});
  return;
 }

 /* ================================================================ 7. KEYHOLE ROWHOUSE (middle, 2 st + terrace + KWALK stair) */
 if(F.kind==='keyhole_rowhouse'){
  W(M.cx,0,M.cz,0,()=>chPlinth(M.w+1.0,M.d+1.0,y0,{mk:'basalt'}));
  const stRun=1.10,stFootZ=M.cz+(M.d+1.0)*.5+stRun;
  svStair(M.cx,stFootZ,0,y0,PI,{w:1.65,run:stRun,style:'solid',mk:'basalt',col:P('basalt')});

  const y1=y0+M.wallH+.22;
  const uw=+(M.w*.68).toFixed(2),ud=+(M.d-.40).toFixed(2);
  const ucx=+(M.cx-F.chir*(M.w-uw)*.5).toFixed(2);

  /* Ground storey battered block + walkable roof/terrace slab */
  W(M.cx,0,M.cz,0,()=>{
   chBatteredBlock(M.w,M.d,y0,M.wallH,{
    t:.44,mk:wMk,
    front:[
     {x:0,y:y0,w:F.doorW+.20,h:F.doorH+.16,kind:'door'},
     chModWindowSpec(-M.w*.32,y0+1.15,H,{}),
     chModWindowSpec(M.w*.32,y0+1.15,H,{})
    ],
    back:[chModWindowSpec(-M.w*.25,y0+1.15,H,{}),chModWindowSpec(M.w*.25,y0+1.15,H,{})],
    left:[chModWindowSpec(0,y0+1.15,H,{})],
    right:[chModWindowSpec(0,y0+1.15,H,{})]
   });
   box('paving',0,y0+M.wallH,0,M.w-.16,.22,M.d-.16,P('paving'));
  });
  CHICMOD_DRAW[H.slots.portal]({x:M.cx,y:y0,z:M.cz+M.d*.5,ry:0,dw:F.doorW,dh:F.doorH,H,name:'rowhouse-door'});

  /* Stepped-back upper storey with upper Blitrit crimson key-fret frieze + operable terrace door */
  const topY=y1+M.upperH;
  W(ucx,0,M.cz,0,()=>{
   chBatteredBlock(uw,ud,y1,M.upperH,{
    t:.40,mk:wMk,floor:false,
    front:[chModWindowSpec(-uw*.24,y1+1.05,H,{}),chModWindowSpec(uw*.24,y1+1.05,H,{})],
    back:[chModWindowSpec(0,y1+1.05,H,{})],
    left:F.chir<0?[{x:0,y:y1,w:1.25,h:2.18,kind:'door'}]:[chModWindowSpec(0,y1+1.05,H,{})],
    right:F.chir>0?[{x:0,y:y1,w:1.25,h:2.18,kind:'door'}]:[chModWindowSpec(0,y1+1.05,H,{})]
   });
   chKeyFretWrap(uw,ud,topY-.82,.58,{frontGapW:0});
   box('tuff',0,topY,0,uw+.12,.26,ud+.12,P('tuffWarm'));
   chPeakStandard(0,topY+.26,0,F.peakH,{});
   chMossDress(0,topY+.24,0,uw,ud,moss,H.seed+17);
  });
  chChaityaArch(ucx+F.chir*(uw*.5),y1,M.cz,F.chir*PI*.5,1.20,2.14,{mk:'tuff',leaf:true,name:'rowhouse-terrace-door'});

  /* Shaded lived-in roof terrace pergola + navigable exterior KWALK stone stair climbing side wall! */
  const terrX=M.cx+F.chir*(uw*.5+.10);
  CHICMOD_DRAW.shaded_terrace_deck({x:terrX,y:y1,z:M.cz-.65,w:Math.max(2.4,M.w-uw-.5),d:ud*.56,pergH:2.25});
  /* Low terrace safety parapet leaving stair arrival clear */
  svNoWalk(()=>{
   box('tuff',terrX,y1,M.cz-ud*.5+.16,M.w-uw-.2,.72,.26,P('tuffWarm'));
  });
  const extStairX=M.cx+F.chir*(M.w*.5+.68);
  svStair(extStairX,M.cz+3.85,0,y1,PI,{w:1.25,run:4.6,style:'solid',mk:'ashlar',col:P('ashlar')});
  svLanding(extStairX-.35*F.chir,M.cz-1.25,y1,1.65,1.35,{mk:'ashlar',col:P('ashlar'),t:.22});

  CHICMOD_DRAW.pithoi_urn_pair({x:M.cx,y:y0,z:M.cz+M.d*.5+.44,spanX:F.doorW*.5+1.05});
  chDrawGrafts(H,{
   door:{x:M.cx,y:y0,z:M.cz+M.d*.5,ry:0,w:F.doorW,h:F.doorH},
   parapet:{x:ucx,y:topY+.26,z:M.cz,w:uw,d:ud},
   yard:{x:F.chir*(lotW*.30),y:.05,z:lotD*.32,ry:0}
  });
  if(!svixOn)chModFurnishFallback(H);
  chWalkTarget('approach',M.cx,0,stFootZ+.35,{outside:true});
  chWalkTarget('row_ground',M.cx,y0,M.cz,{});
  return;
 }

 /* ================================================================ 8. NYMPHAEUM OCULUS MANOR (rich) */
 if(F.kind==='nymphaeum_oculus_manor'){
  W(M.cx,0,M.cz,0,()=>chPlinth(M.w+2.8,M.d+2.2,y0,{mk:'ashlar',topMk:'mosaic'}));
  /* Broad stepped cascade stair flanked by water rills & verdigris Sun-mask urns (2aff4c426ae6f59df00c862f27a73458.jpg) */
  const stRun=2.85,stFootZ=M.cz+(M.d+2.2)*.5+stRun;
  svStair(M.cx,stFootZ,0,y0,PI,{w:3.2,run:stRun,style:'solid',mk:'ashlar',col:P('ashlar')});
  svNoWalk(()=>{
   for(const sx of[-1,1]){
    const rx=M.cx+sx*2.55;
    box('verdigris',rx,0,stFootZ-stRun*.5,1.25,y0*.72,stRun+.2,P('verdigris'));
    box('water',rx,y0*.72,stFootZ-stRun*.5,.88,.06,stRun-.1,P('waterJet'));
    chSunUrn(rx,0,stFootZ+.45,1.35);
   }
  });

  const roofY=y0+M.wallH;
  const vaultRise=Math.max(4.6,F.peakH-roofY-1.15);
  W(M.cx,0,M.cz,0,()=>{
   chBatteredBlock(M.w,M.d,y0,M.wallH,{
    t:.48,mk:wMk,
    front:[
     {x:0,y:y0,w:1.82,h:F.doorH+.24,kind:'door'},
     chModWindowSpec(-M.w*.31,y0+1.55,H,{w:1.30,h:1.75}),
     chModWindowSpec(M.w*.31,y0+1.55,H,{w:1.30,h:1.75})
    ],
    back:[chModWindowSpec(-M.w*.25,y0+1.45,H,{w:1.35,h:1.85}),chModWindowSpec(M.w*.25,y0+1.45,H,{w:1.35,h:1.85})],
    left:[chModWindowSpec(-2.6,y0+1.45,H,{}),chModWindowSpec(2.6,y0+1.45,H,{})],
    right:[chModWindowSpec(-2.6,y0+1.45,H,{}),chModWindowSpec(2.6,y0+1.45,H,{})]
   });
   /* Internal transverse cross-wall with doorway between front nymphaeum_hall and rear nymphaeum_suite */
   chWallPanel(M.w-.95,y0,M.wallH,[{x:0,y:y0,w:1.45,h:2.55,kind:'door'}],{t:.36,mk:wMk});
   /* Polychrome jade dado (split cleanly around central portal) & carved bronze side colonnade engaged pilasters */
   svNoWalk(()=>{
    const frontBandW=(M.w*.5-1.30);
    for(const sx of[-1,1]){
     box('jade',sx*(1.30+frontBandW*.5),y0+.55,M.d*.5+.02,frontBandW,.48,.06,0xffffff);
    }
    box('jade',0,y0+.55,-M.d*.5-.02,M.w+.08,.48,.06,0xffffff);
    for(const sx of[-1,1]){
     box('jade',sx*(M.w*.5+.02),y0+.55,0,.06,.48,M.d+.08,0xffffff);
     for(let k=0;k<5;k++){
      const pz=lerp(-M.d*.38,M.d*.38,k/4);
      cyl('bronze',sx*(M.w*.5+.06),y0+.15,pz,.18,M.wallH-.35,P('bronze'),10);
     }
    }
   });
   chKeyFretWrap(M.w,M.d,roofY-.88,.62,{frontGapW:M.w*.7,frontGapX:0});
   /* Scalloped verdigris-copper shell barrel-vault + giant semicircular radial stained-glass oculus! */
   const ocR=Math.min(vaultRise-.65,M.w*.40),ocCy=roofY+.08;
   chScallopVault(M.w+.2,M.d+.2,roofY,vaultRise,{petals:17,oculusR:ocR,oculusCy:ocCy,backMk:wMk});
   chRadialOculus(0,ocCy,(M.d+.2)*.5-.05,0,ocR,{semicircle:true,spokes:12});
   /* Symmetrical low octagonal basalt & verdigris wall-fountain basins under side windows with solar-mask spouts */
   svNoWalk(()=>{
    for(const sx of[-1,1]){
     W(sx*M.w*.31,y0,M.d*.5+.42,0,()=>{
      cyl('basalt',0,0,0,.74,.52,P('basaltWet'),8);
      ring('verdigris',0,.52,0,.72,.06,P('verdigrisLight'),PI*.5,0,0,8);
      cyl('water',0,.44,0,.62,.05,P('waterJet'),8);
      /* Wall-mounted bronze solar spout plaque + pouring water stream */
      box('bronze',0,.88,-.34,.44,.44,.10,P('bronze'));
      WX(0,1.10,-.28,0,PI*.5,0,()=>medallion('sun_medallion',0,0,0,.36,{round:true,seg:16}));
      cyl('bronze',0,.96,-.20,.055,.16,P('gilt'),8);
      beam('water',[0,.96,-.14],[0,.46,.04],.038,P('waterJet'),false,6,.055);
     });
    }
   });
   chPeakStandard(0,roofY+vaultRise+.52,M.d*.5+.12,F.peakH,{ringMk:'gilt'});
   chMossDress(0,roofY,0,M.w+.6,M.d+.6,moss,H.seed);
  });
  CHICMOD_DRAW.keyhole_bronze_collar({
   x:M.cx,y:y0,z:M.cz+M.d*.5,ry:0,dw:1.68,dh:F.doorH+.16,H,name:'nymphaeum-door'
  });
  chDrawGrafts(H,{
   door:{x:M.cx,y:y0,z:M.cz+M.d*.5,ry:0,w:1.68,h:F.doorH+.16},
   parapet:{x:M.cx,y:roofY,z:M.cz,w:M.w,d:M.d},
   yard:{x:F.chir*(lotW*.36),y:.05,z:lotD*.34,ry:0}
  });
  if(!svixOn)chModFurnishFallback(H);
  chWalkTarget('approach',M.cx,0,stFootZ+.45,{outside:true});
  chWalkTarget('nymphaeum_hall',M.cx,y0,M.cz+M.d*.22,{});
  return;
 }

 /* ================================================================ 9. MANDAPA OCULUS COMPOUND (rich) */
 if(F.kind==='mandapa_oculus_compound'){
  const cw=lotW-1.2,cd=lotD-1.6;
  W(0,0,-.35,0,()=>chPlinth(cw,cd,y0,{mk:'basalt',topMk:'mosaic'}));
  const stRun=1.35,stFootZ=-.35+cd*.5+stRun;
  svStair(0,stFootZ,0,y0,PI,{w:2.6,run:stRun,style:'solid',mk:'basalt',col:P('basalt')});

  /* Central open hypostyle mandapa of 12 lathe-turned Hoysala multi-ring basalt pillars + open circular sky-oculus */
  const roofY=y0+M.wallH;
  W(M.cx,0,M.cz,0,()=>{
   const ringPos=[
    [-M.w*.42,-M.d*.42],[0,-M.d*.42],[M.w*.42,-M.d*.42],
    [-M.w*.42,0],[M.w*.42,0],
    [-M.w*.42,M.d*.42],[0,M.d*.42],[M.w*.42,M.d*.42],
    [-2.35,-2.35],[2.35,-2.35],[-2.35,2.35],[2.35,2.35]
   ];
   for(let i=0;i<ringPos.length;i++){
    chHoysalaPillar(ringPos[i][0],y0,ringPos[i][1],M.wallH,{mk:'basaltPol',r:.26});
   }
   CHICMOD_DRAW.mandapa_oculus_roof({x:0,z:0,w:M.w,d:M.d,y:roofY,oculusR:F.oculusR});
   /* Lustral oculus basin directly beneath open sky-ring */
   chKundBasin(0,y0,0,3.4,3.4,{moss:Math.min(1,moss+.15)});
   /* Twin sculpted sandstone belvedere turrets with winged bull guardian acroteria rising to F.peakH (f1c1b39ea1d21e2a0620c2d346330113.jpg) */
   const turBase=roofY+.60,turH=Math.max(4.2,F.peakH-turBase-1.15);
   for(const sx of[-1,1]){
    W(sx*3.45,turBase,-2.25,0,()=>{
     svNoWalk(()=>{
      box('sandstone',0,0,0,2.85,turH*.46,2.85,P('sandstone'));
      cyl('sandstone',0,turH*.44,0,1.32,turH*.44,P('tuffWarm'),14);
      cyl('basalt',0,turH*.84,0,1.40,.06,P('basalt'),14);
      lathe('basalt',0,0,[[1.38,turH*.88],[.95,turH+.22],[.25,turH+.52],[0,turH+.56]],14,P('slate'),{});
     });
     CHICMOD_DRAW.triple_belvedere_win({x:0,y:turH*.48,z:1.34,ry:0});
     chAcroterion(-1.25,turH*.42,1.15,-.25,{scale:.92});
     chAcroterion(1.25,turH*.42,1.15,.25,{scale:.92});
     chPeakStandard(0,turH+.54,0,F.peakH-turBase,{ringMk:'gilt'});
    });
   }
   chMossDress(0,roofY+.60,0,M.w+.6,M.d+.6,moss,H.seed);
  });

  /* Side hollow residential wings opening onto the hypostyle mandapa */
  for(let wi=0;wi<F.wings.length;wi++){
   const Wg=F.wings[wi],sign=wi===0?1:-1;
   W(Wg.cx,0,Wg.cz,0,()=>{
    chBatteredBlock(Wg.w,Wg.d,y0,Wg.wallH,{
     t:.42,mk:wMk,
     front:[chModWindowSpec(0,y0+1.25,H,{})],
     back:[chModWindowSpec(0,y0+1.25,H,{})],
     left:sign<0?[{x:0,y:y0,w:1.42,h:2.45,kind:'door'}]:[chModWindowSpec(-2.5,y0+1.25,H,{}),chModWindowSpec(2.5,y0+1.25,H,{})],
     right:sign>0?[{x:0,y:y0,w:1.42,h:2.45,kind:'door'}]:[chModWindowSpec(-2.5,y0+1.25,H,{}),chModWindowSpec(2.5,y0+1.25,H,{})]
    });
    chKeyFretWrap(Wg.w,Wg.d,y0+Wg.wallH-.72,.52,{frontGapW:0});
    svNoWalk(()=>box('tuff',0,y0+Wg.wallH,0,Wg.w+.12,.26,Wg.d+.12,P('tuffWarm')));
    chMossDress(0,y0+Wg.wallH+.26,0,Wg.w,Wg.d,moss,H.seed+41+wi);
   });
   chKeyholePortal(Wg.cx+sign*(Wg.w*.5),y0,Wg.cz,sign*PI*.5,{
    doorW:1.35,doorH:2.40,collarMk:'bronze',lit:true,name:'mandapa-wing-'+wi
   });
  }
  /* Front ceremonial court portal */
  door(0,y0,-.35+cd*.5,0,2.2,3.0);
  chCuspedArch(0,y0,-.35+cd*.5-.22,0,2.2,3.1,{mk:'basalt',leaf:false});
  chDrawGrafts(H,{
   door:{x:0,y:y0,z:-.35+cd*.5-.22,ry:0,w:2.2,h:3.1},
   parapet:{x:M.cx,y:roofY+.60,z:M.cz,w:M.w,d:M.d},
   yard:{x:F.chir*(cw*.34),y:y0,z:5.8,ry:0}
  });
  if(!svixOn)chModFurnishFallback(H);
  chWalkTarget('approach',0,0,stFootZ+.45,{outside:true});
  chWalkTarget('wing_living',F.wings[0].cx,y0,F.wings[0].cz,{});
  return;
 }

 /* ================================================================ 10. REKHA CLAN SANCTUARY (rich) */
 if(F.kind==='rekha_clan_sanctuary'){
  const cw=lotW-1.2,cd=lotD-1.6;
  W(0,0,-.35,0,()=>chPlinth(cw,cd,y0,{mk:'basalt',topMk:'paving'}));
  const stRun=1.35,stFootZ=-.35+cd*.5+stRun;
  svStair(0,stFootZ,0,y0,PI,{w:2.6,run:stRun,style:'solid',mk:'basalt',col:P('basalt')});

  /* Walled frontage-court perimeter with crowned kala-makara gate */
  const frontZ=-.35+cd*.5-.24;
  W(0,0,frontZ,0,()=>chWallPanel(cw,y0,3.25,[
   {x:0,y:y0,w:2.15,h:3.05,kind:'door'},
   chModWindowSpec(-5.2,y0+1.25,H,{}),
   chModWindowSpec(5.2,y0+1.25,H,{})
  ],{t:.44,mk:'basalt'}));
  CHICMOD_DRAW.kala_makara_gate({x:0,y:y0,z:frontZ+.22,ry:0,dw:2.05,dh:2.95,H,openOnly:true,name:'sanctuary-court-gate'});

  /* Soaring curvilinear ribbed rekha-deula Sun sanctuary tower + fluted amalaka Sun-wheel & brass trident! */
  const SP=F.spire,spRoofY=y0+SP.wallH;
  W(SP.cx,0,SP.cz,0,()=>{
   chBatteredBlock(SP.w,SP.d,y0,SP.wallH,{
    t:.48,mk:'sandstone',
    front:[{x:0,y:y0,w:1.52,h:2.65,kind:'door'}],
    back:[chModWindowSpec(0,y0+1.45,H,{})],
    left:[chModWindowSpec(0,y0+1.45,H,{})],
    right:[chModWindowSpec(0,y0+1.45,H,{})]
   });
   chRekhaSpire(0,spRoofY,0,SP.w-.25,Math.max(7.2,F.peakH-spRoofY),{mk:'sandstone',tiers:9});
   for(const sx of[-1,1]){
    chAcroterion(sx*(SP.w*.44),spRoofY,SP.d*.42,sx*.2,{scale:.95});
   }
   chMossDress(0,spRoofY,0,SP.w,SP.d,moss,H.seed+61);
  });
  chKeyholePortal(SP.cx,y0,SP.cz+SP.d*.5,0,{
   doorW:1.45,doorH:2.58,collarMk:'bronze',lit:true,registerDoor:false,name:'rekha-cella-door'
  });

  /* Clan chief's audience hall + retainer residential wing */
  W(M.cx,0,M.cz,0,()=>{
   chBatteredBlock(M.w,M.d,y0,M.wallH,{
    t:.46,mk:wMk,
    front:[
     {x:0,y:y0,w:F.doorW+.20,h:F.doorH+.16,kind:'door'},
     chModWindowSpec(-M.w*.30,y0+1.35,H,{}),
     chModWindowSpec(M.w*.30,y0+1.35,H,{})
    ],
    back:[chModWindowSpec(-M.w*.25,y0+1.35,H,{}),chModWindowSpec(M.w*.25,y0+1.35,H,{})],
    left:[chModWindowSpec(0,y0+1.35,H,{})],
    right:[chModWindowSpec(0,y0+1.35,H,{})]
   });
   chKeyFretWrap(M.w,M.d,y0+M.wallH-.82,.58,{frontGapW:F.doorW+1.3,frontGapX:0});
   svNoWalk(()=>box('sandstone',0,y0+M.wallH,0,M.w+.16,.32,M.d+.16,P('sandstone')));
   chMossDress(0,y0+M.wallH+.30,0,M.w,M.d,moss,H.seed+67);
  });
  chKeyholePortal(M.cx,y0,M.cz+M.d*.5,0,{
   doorW:F.doorW,doorH:F.doorH,collarMk:'bronze',lit:true,registerDoor:false,name:'clan-hall-door'
  });

  const RW=F.wings[0],rSign=-F.chir;
  W(RW.cx,0,RW.cz,0,()=>{
   chBatteredBlock(RW.w,RW.d,y0,RW.wallH,{
    t:.42,mk:wMk,
    front:[chModWindowSpec(0,y0+1.20,H,{})],
    back:[chModWindowSpec(0,y0+1.20,H,{})],
    left:rSign<0?[{x:0,y:y0,w:1.30,h:2.30,kind:'door'}]:[chModWindowSpec(0,y0+1.20,H,{})],
    right:rSign>0?[{x:0,y:y0,w:1.30,h:2.30,kind:'door'}]:[chModWindowSpec(0,y0+1.20,H,{})]
   });
   svNoWalk(()=>box('tuff',0,y0+RW.wallH,0,RW.w+.12,.26,RW.d+.12,P('tuffWarm')));
  });
  chCuspedArch(RW.cx+rSign*(RW.w*.5),y0,RW.cz,rSign*PI*.5,1.25,2.25,{mk:'basalt',leaf:true,name:'retainer-door'});
  CHICMOD_DRAW.chronicle_stela({x:-F.chir*2.2,y:y0,z:3.8,ry:0});
  chDrawGrafts(H,{
   door:{x:0,y:y0,z:frontZ+.22,ry:0,w:2.05,h:2.95},
   parapet:{x:M.cx,y:y0+M.wallH+.32,z:M.cz,w:M.w,d:M.d},
   yard:{x:-F.chir*5.4,y:y0,z:4.2,ry:0}
  });
  if(!svixOn)chModFurnishFallback(H);
  chWalkTarget('approach',0,0,stFootZ+.45,{outside:true});
  chWalkTarget('clan_hall',M.cx,y0,M.cz,{});
  return;
 }

 /* ================================================================ 11. LOTUS TERRACE VILLA (rich) */
 const cw=lotW-1.2,cd=lotD-1.6;
 W(0,0,-.35,0,()=>chPlinth(cw,cd,y0,{mk:'ashlar',topMk:'paving'}));
 const stRun=1.35,stFootZ=-.35+cd*.5+stRun;
 svStair(0,stFootZ,0,y0,PI,{w:2.6,run:stRun,style:'solid',mk:'ashlar',col:P('ashlar')});

 const y1=y0+M.wallH+.22;
 const uw=+(M.w*.66).toFixed(2),ud=+(M.d-.40).toFixed(2);
 const ucx=+(M.cx+F.chir*(M.w-uw)*.5).toFixed(2);

 /* Rear 2-storey terraced stone villa + navigable exterior KWALK stone stair */
 W(M.cx,0,M.cz,0,()=>{
  chBatteredBlock(M.w,M.d,y0,M.wallH,{
   t:.46,mk:wMk,
   front:[
    {x:0,y:y0,w:F.doorW+.20,h:F.doorH+.16,kind:'door'},
    chModWindowSpec(-M.w*.32,y0+1.35,H,{w:1.25,h:1.65}),
    chModWindowSpec(M.w*.32,y0+1.35,H,{w:1.25,h:1.65})
   ],
   back:[chModWindowSpec(-M.w*.25,y0+1.35,H,{}),chModWindowSpec(M.w*.25,y0+1.35,H,{})],
   left:[chModWindowSpec(0,y0+1.35,H,{})],
   right:[chModWindowSpec(0,y0+1.35,H,{})]
  });
  box('paving',0,y0+M.wallH,0,M.w-.16,.22,M.d-.16,P('paving'));
 });
 CHICMOD_DRAW.keyhole_bronze_collar({
  x:M.cx,y:y0,z:M.cz+M.d*.5,ry:0,dw:F.doorW,dh:F.doorH,H,name:'villa-door'
 });

 const topY=y1+M.upperH;
 W(ucx,0,M.cz,0,()=>{
  chBatteredBlock(uw,ud,y1,M.upperH,{
   t:.42,mk:wMk,floor:false,
   front:[chModWindowSpec(-uw*.25,y1+1.15,H,{}),chModWindowSpec(uw*.25,y1+1.15,H,{})],
   back:[chModWindowSpec(0,y1+1.15,H,{})],
   left:F.chir>0?[{x:0,y:y1,w:1.30,h:2.28,kind:'door'}]:[chModWindowSpec(0,y1+1.15,H,{})],
   right:F.chir<0?[{x:0,y:y1,w:1.30,h:2.28,kind:'door'}]:[chModWindowSpec(0,y1+1.15,H,{})]
  });
  chKeyFretWrap(uw,ud,topY-.82,.58,{frontGapW:0});
  svNoWalk(()=>box('sandstone',0,topY,0,uw+.14,.28,ud+.14,P('sandstone')));
  /* Domed belvedere turret rising cleanly to F.peakH */
  const belY=topY+.28,belAvail=Math.max(3.6,F.peakH-belY-.75);
  CHICMOD_DRAW.lotus_belvedere_dome({x:0,y:belY,z:0,r:2.35,domeH:belAvail-.92});
  chPeakStandard(0,belY+belAvail,0,F.peakH,{ringMk:'gilt'});
  chMossDress(0,topY+.28,0,uw,ud,moss,H.seed+83);
 });
 chCuspedArch(ucx-F.chir*(uw*.5),y1,M.cz,-F.chir*PI*.5,1.25,2.24,{mk:'sandstone',leaf:true,name:'villa-terrace-door'});

 /* Open arcaded terrace pergola + exterior navigable KWALK stone stair */
 const openX=M.cx-F.chir*(uw*.5+.10);
 CHICMOD_DRAW.shaded_terrace_deck({x:openX,y:y1,z:M.cz-.45,w:Math.max(2.6,M.w-uw-.6),d:ud*.62,pergH:2.45});
 svStair(openX,M.cz+M.d*.5+3.95,y0,y1,PI,{w:1.45,run:4.2,style:'solid',mk:'ashlar',col:P('ashlar')});

 /* Reflecting lotus-pond court + arched stone bridge + domed Hoysala water-pavilion */
 const PV=F.pavilion;
 svNoWalk(()=>{
  /* Lotus water pool + green lily pads */
  W(PV.cx*.55,y0,PV.cz,0,()=>{
   box('basalt',0,0,0,10.8,.36,6.8,P('basaltWet'));
   box('water',0,.24,0,10.1,.08,6.1,P('water'));
   for(let lp=0;lp<7;lp++){
    const lx=lerp(-3.8,3.8,(lp*37%11)/10),lz=lerp(-2.2,2.2,(lp*53%9)/8);
    cyl('moss',lx,.31,lz,.34,.02,P('mossBright'),10);
   }
  });
  /* Arched basalt footbridge to lotus pavilion */
  W(PV.cx+F.chir*3.25,y0+.18,PV.cz,0,()=>{
   for(let b=0;b<5;b++){
    const bx=lerp(-1.45,1.45,b/4),archLift=.38*Math.cos(((b/4)-.5)*PI);
    box('ashlar',bx,archLift,0,.68,.16,1.45,P('ashlar'));
   }
  });
  /* Octagonal/round domed lotus-pond pavilion on turned Hoysala pillars */
  W(PV.cx,y0+.26,PV.cz,0,()=>{
   cyl('mosaic',0,0,0,PV.r,.22,0xffffff,12);
   for(let p=0;p<6;p++){
    const a=(p/6)*TAU;
    chHoysalaPillar(Math.sin(a)*(PV.r-.36),.22,Math.cos(a)*(PV.r-.36),2.65,{mk:'hoysala_sandstone_ring'===H.slots.pillar?'sandstone':'basaltPol',r:.18});
   }
   cyl('verdigris',0,2.87,0,PV.r+.18,.20,P('verdigris'),12);
   lathe('verdigris',0,0,[[PV.r+.08,3.05],[PV.r*.72,3.95],[PV.r*.28,4.65],[0,4.82]],12,P('verdigrisLight'),{});
   cone('gilt',0,4.80,0,.12,.58,P('gilt'),8);
  });
 });
 chDrawGrafts(H,{
  door:{x:M.cx,y:y0,z:M.cz+M.d*.5,ry:0,w:F.doorW,h:F.doorH},
  parapet:{x:ucx,y:topY+.28,z:M.cz,w:uw,d:ud},
  yard:{x:F.chir*(cw*.34),y:y0,z:4.8,ry:0}
 });
 if(!svixOn)chModFurnishFallback(H);
 chWalkTarget('approach',0,0,stFootZ+.45,{outside:true});
 chWalkTarget('villa_ground',M.cx,y0,M.cz,{});
}

function chModMakeDef(key,name,seedNum,wealth,w,d,h,defaultMoss,defaultDetailMix){
 defBuilding({
  key,
  name,
  seed:seedNum,
  variants:6,
  cls:'building',
  cut:true,
  w,
  d,
  h,
  budget:145000,
  tags:{
   types:wealth==='rich'?['dwelling-multi']:['dwelling-single'],
   wealth,
   style:'chichani',
   role:'dwelling',
   lit:wealth==='rich'
  },
  note:'Modular Archaic Shim and Chichani Homelands '+wealth+' dwelling: KMODHOUSE CHICMOD engine, moss dial, socketed battered/keyhole/Hoysala/verdigris grammar, hollow KratorInteriors rooms, and Vothic detailMix support.',
  build(o){
   const opt=o||{};
   const v=opt.v|0;
   const wIdx=wealth==='poor'?1:(wealth==='middle'?2:3);
   const hSeed=opt.seed!=null?opt.seed:(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.seedFor?KMODHOUSE.seedFor(seedNum,wIdx,v):KRAND.hash(seedNum,wIdx,v));
   const id=opt.id!=null?opt.id:(key+'#'+v);
   const mossVal=opt.moss!=null?opt.moss:defaultMoss;
   const dm=opt.detailMix!==undefined?opt.detailMix:defaultDetailMix;
   const frames=CHICMOD.FRAMES_BY_WEALTH[wealth];
   /* Deterministic frame coverage across variants v=0..5 when opt.frame is omitted and batchSeed===0 */
   const autoFrame=(opt.frame==null&&opt.seed==null&&(typeof KMODHOUSE==='undefined'||!KMODHOUSE.batchSeed()))?frames[v%frames.length]:opt.frame;
   const H=opt.house||CHICMOD.house({
    wealth,
    frame:autoFrame,
    moss:mossVal,
    seed:hSeed,
    id,
    world:opt.world,
    detailMix:dm
   });
   if(typeof CURREC!=='undefined'&&CURREC){
    CURREC.ix=H.interior;
    CURREC.xmod=H;
    CURREC.chicmod=H;
    if(!PLACE_DRY&&typeof WORLD!=='undefined'&&WORLD){
     const mk=new THREE.Object3D();
     mk.name='xmod:'+id;
     mk.position.set(CURREC.x,CURREC.y,CURREC.z);
     mk.userData.xmod=H;
     mk.userData.probeSkip=true;
     WORLD.add(mk);
    }
   }
   chModDraw(H);
  }
 });
}

if(typeof defBuilding==='function'){
 chModMakeDef('chic-mod-poor','Modular Archaic Chichani Poor Dwelling',8801,'poor',11.6,12.0,6.8,CH_DEFAULT_MOSS,null);
 chModMakeDef('chic-mod-middle','Modular Archaic Chichani Middle Clan House',8802,'middle',15.6,16.4,10.4,CH_DEFAULT_MOSS,null);
 chModMakeDef('chic-mod-rich','Modular Archaic Chichani Rich Sanctuary Manor',8803,'rich',21.0,22.0,15.0,CH_DEFAULT_MOSS,null);
 chModMakeDef('chic-mod-moss-shrine','Modular Shim Old-Capital Moss and Vothic Mix House',8804,'middle',15.6,16.4,10.4,CH_SHRINE_MOSS,
  typeof KMODHOUSE!=='undefined'&&KMODHOUSE.PRESET_POLICIES?KMODHOUSE.PRESET_POLICIES.shim_old_capital.detailMix:{rate:.18,donors:{voth:1.0}});
}

if(typeof module!=='undefined'){
 module.exports={chModDraw,chModMakeDef,chModFurnishFallback};
}
