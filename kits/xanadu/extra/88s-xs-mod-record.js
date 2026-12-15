/* ================================================================= SCRAP XANADU: modular houses, the record (PLAN-SCRAP.md)
   [G data]: plain records and pure functions on core/modhouse (KMODHOUSE.create); no three.js, no DOM.
   Owner rulings (2026-12-05):
     1. Poor vs middle/rich split kept: poor uses tasteful as-found salvage (whole tanks/silos, unpainted/copper lapped sheets,
        mud walls with rainbow bottle-end arcs, lid-clad glint cones, ordered tarps, zero electric light); middle & rich use
        dressed masonry salvage (battered whitewash ground + coursed painted Ancient shell panels, bronze bands, dressed girder
        columns/quoins, cholet/bronze-jali glazing, taut cable balustrades, glazed/verdigris lanterns; lit on rich).
     2. Poor includes hollow stood-up tanks/silos alongside lapped-sheet & bottle-arc houses.
     3. Street-front salvage shops and artisan/tinker workshops supported on middle and poor (always keeping living quarters).
     4. Procedural massing variation: seeded proportions, storey heights, asymmetric L-wings, upper stepbacks, corner verdigris
        turret drums, stood-up tank clusters, and U-courts. */
const XSMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const ALL=['poor','middle','rich'],MR=['middle','rich'];
 const PARTS={
  /* ground doors */
  board_door:         {slot:'door',minBay:1.8,proj:.35,wealth:['poor'],tris:140,name:'salvage board door'},
  pointed_bottle_door:{slot:'door',minBay:2.2,proj:.4,wealth:['poor'],tris:280,poorOnly:true,name:'mud door with bottle-end arcs'},
  poor_workshop:      {slot:'door',minBay:2.4,proj:1.1,wealth:['poor'],tris:340,poorOnly:true,work:'workshop',name:'tinker salvage workshop bay'},
  panel_door:         {slot:'door',minBay:1.9,proj:.45,wealth:MR,tris:210,name:'cholet-framed panel door'},
  girder_porch:       {slot:'door',minBay:2.5,proj:1.55,rises:'storey',wealth:MR,tris:520,name:'dressed girder porch'},
  salvage_shop:       {slot:'door',minBay:2.6,proj:.85,wealth:['middle'],tris:420,work:'shop',name:'bronze-glazed salvage shop'},
  artisan_workshop:   {slot:'door',minBay:2.6,proj:1.15,wealth:['middle'],tris:460,work:'workshop',name:'dressed-girder artisan workshop'},
  girder_portal:      {slot:'door',minBay:2.8,proj:1.25,rises:'storey',wealth:['rich'],tris:780,name:'double girder portal with Wheel'},

  /* windows & upper bays */
  porthole:      {slot:'window',storeys:'any',minBay:1.2,proj:.15,wealth:['poor'],tris:90,poorOnly:true,name:'bronze-ringed porthole'},
  board_win:     {slot:'window',storeys:'any',minBay:1.6,proj:.2,wealth:['poor'],tris:110,poorOnly:true,name:'board-framed salvage window'},
  bottle_arc_win:{slot:'window',storeys:'any',minBay:1.8,proj:.22,wealth:['poor'],tris:220,poorOnly:true,name:'rainbow bottle-arc window'},
  cholet_win:    {slot:'window',storeys:'any',minBay:1.9,proj:.28,wealth:MR,tris:260,name:'stepped cholet bronze-jali window'},
  pointed_win:   {slot:'window',storeys:'any',minBay:2.0,proj:.3,wealth:MR,tris:290,name:'pointed-hood bronze-jali window'},
  lit_jali_win:  {slot:'window',storeys:'any',minBay:2.0,proj:.3,wealth:['rich'],tris:310,lit:true,name:'lit bronze-jali window'},
  blank:         {slot:'window',storeys:'any',minBay:0,proj:0,wealth:ALL,tris:0,name:'coursed panel or mud wall'},
  glaze_bay:     {slot:'window',storeys:'upper',minBay:2.5,proj:1.05,bay:true,wealth:MR,tris:640,name:'girder-bracketed glazed bay'},
  cable_balcony: {slot:'window',storeys:'upper',minBay:2.3,proj:1.1,bay:true,wealth:MR,tris:480,name:'panel & taut-cable balcony'},
  covered:       {slot:'window',storeys:'upper',minBay:0,proj:0,wealth:ALL,tris:0,name:'covered slot'},

  /* rooflines */
  tarp_parapet:  {slot:'roof',wealth:['poor'],tris:220,poorOnly:true,walk:false,name:'mud/sheet coping with water butt'},
  glint_cap:     {slot:'roof',wealth:['poor'],tris:380,poorOnly:true,walk:false,name:'lid-clad glint or tank dome cap'},
  panel_coping:  {slot:'roof',wealth:MR,tris:260,walk:false,name:'painted whole-panel coping'},
  cable_terrace: {slot:'roof',wealth:MR,tris:460,walk:true,name:'panel roof with taut cable balustrade'},
  bronze_cornice:{slot:'roof',wealth:['rich'],tris:620,walk:true,name:'stepped panel cornice & bronze finials'},

  /* roof tops */
  top_none:       {slot:'top',wealth:ALL,tris:0,name:'plain roof'},
  rain_dish:      {slot:'top',wealth:['poor'],tris:160,poorOnly:true,name:'upturned dish rain-catcher'},
  glint_turret:   {slot:'top',wealth:['poor'],tris:420,poorOnly:true,name:'glinting lid cone turret'},
  lattice_mast:   {slot:'top',wealth:['poor','middle'],tris:280,name:'braced girder & cable mast'},
  glass_lantern:  {slot:'top',wealth:MR,tris:680,name:'glazed clerestory lantern dome'},
  verd_lantern:   {slot:'top',wealth:MR,tris:660,name:'verdigris copper dome lantern'},
  girder_pavilion:{slot:'top',wealth:['rich'],tris:920,name:'octagonal girder & glass-dome kiosk'},
  wheel_crest:    {slot:'top',wealth:['rich'],tris:340,name:'eight-spoked bronze Decree Wheel'},

  /* awnings */
  awn_none:    {slot:'awn',proj:0,wealth:ALL,tris:0,name:'no awning'},
  ordered_tarp:{slot:'awn',proj:1.45,wealth:['poor'],tris:90,poorOnly:true,name:'single ordered salvage tarp'},
  panel_hood:  {slot:'awn',proj:1.0,wealth:MR,tris:180,name:'whole-panel hood on girder brackets'},
  bulb_strand: {slot:'awn',proj:.65,wealth:MR,tris:160,name:'taut cable with bronze lantern cups'}
 };

 const WEALTH={
  poor:{
   lot:[14,14],front:2.5,back:1.0,side:1.0,
   frame:[['tank',4],['tank_pair',3],['shack_box',4],['shack_ell',3]],
   storeys:[[1,5],[2,4]],bays:[2,3],bayW:[2.6,3.1],h0:[2.85,3.2],h:[2.55,2.8],plinth:[.22,.44],
   skin:[['rough_sheet',5],['mud_bottle',4],['tank_white',3],['tank_verd',2]],
   door:[['board_door',4],['pointed_bottle_door',3],['poor_workshop',3]],
   gwin:[['porthole',4],['board_win',3],['bottle_arc_win',3]],
   uwin:[['porthole',5],['board_win',4]],
   feature:[['none',1]],
   roof:[['tarp_parapet',5],['glint_cap',4]],
   top:[['top_none',3],['rain_dish',4],['glint_turret',3],['lattice_mast',3]],
   awn:[['awn_none',4],['ordered_tarp',6]]
  },
  middle:{
   lot:[17,17],front:3.0,back:1.1,side:1.1,
   frame:[['panel_block',4],['stepback',3],['panel_ell',3],['turret',3]],
   storeys:[[2,6],[3,2]],bays:[2,4],bayW:[2.75,3.25],h0:[3.15,3.45],h:[2.8,3.05],plinth:[.28,.48],
   pat:[['checker',3],['band',3],['diamond',2],['stripe',2],['quoin',2]],
   door:[['panel_door',3],['girder_porch',3],['salvage_shop',3],['artisan_workshop',3]],
   gwin:[['cholet_win',5],['pointed_win',4]],
   uwin:[['cholet_win',5],['pointed_win',4]],
   feature:[['none',2],['glaze_bay',4],['cable_balcony',4]],
   roof:[['cable_terrace',5],['panel_coping',3]],
   top:[['top_none',2],['glass_lantern',4],['verd_lantern',3],['lattice_mast',2]],
   awn:[['awn_none',3],['panel_hood',4],['bulb_strand',3]]
  },
  rich:{
   lot:[24,23],front:3.6,back:1.3,side:1.3,
   frame:[['grand_block',3],['turret_manor',4],['lantern_step',3],['court_ranges',3]],
   storeys:[[2,5],[3,4]],bays:[3,5],bayW:[2.95,3.35],h0:[3.3,3.6],h:[2.9,3.15],plinth:[.36,.6],
   pat:[['checker',4],['diamond',3],['band',3],['quoin',2]],
   door:[['girder_portal',5],['girder_porch',3]],
   gwin:[['pointed_win',4],['lit_jali_win',5],['cholet_win',2]],
   uwin:[['lit_jali_win',5],['pointed_win',4],['cholet_win',2]],
   feature:[['glaze_bay',5],['cable_balcony',4]],
   roof:[['bronze_cornice',5],['cable_terrace',4]],
   top:[['glass_lantern',4],['girder_pavilion',3],['verd_lantern',2],['wheel_crest',3]],
   awn:[['awn_none',4],['panel_hood',3],['bulb_strand',3]]
  }
 };

 const CAP={poor:6500,middle:15000,rich:32000};
 const H_UNDER_DOOR={poor:'board_door',middle:'panel_door',rich:'panel_door'};
 const FRAME_TRIS={poor:650,middle:1350,rich:2400};
 const SLAB=0.25,WALL_T=0.32;
 const STEEP={w:0.9,riser:0.22,tread:0.24};

 /* ---------------------------------------------------------------- the hill adaptation (settlements/theodiga/PLAN-PROVINCE.md
    2d; the Atitlan kit's XATMOD.DROPS, 88ob, is the model). A slope house stands on the DOWNHILL side of its street: its front and
    its street door at the street's level (the def's origin), its back stepping down the slope in one or two undercroft storeys of
    salvage stone under the house's main body, never a tall plinth. An undercroft is a store or a workshop with its own door in the
    back wall onto the terrace below; a cellar is a low store lit by grilles (no door, no room). F.drop is how far the back's ground
    stands under the street: the plan takes the largest form whose drop is not over its lot's (takes). A tank house takes a form as
    a shack box (a stood-up tank does not stand on a storey). o.drop forces a form, o.frame a frame (row below) */
 const DROPS={flat:{lower:[]},cellar:{lower:[1.2],cellar:true},one:{lower:[2.8]},'one-tall':{lower:[4.0]},two:{lower:[2.8,2.8]},'two-tall':{lower:[4.0,2.8]}};
 const SILL=.15;   /* the back door's sill over the terrace below */
 const plinthMid=wealth=>r2((WEALTH[wealth].plinth[0]+WEALTH[wealth].plinth[1])/2);
 const dropOf=(wealth,id,plinth)=>{const d=DROPS[id];if(!d.lower.length)return 0;const p=plinth==null?plinthMid(wealth):plinth;return r2(d.lower.reduce((a,b)=>a+b,0)-p+SILL);};
 function takes(wealth){const L=Object.keys(DROPS).map(id=>[id,dropOf(wealth,id)]).sort((a,b)=>a[1]-b[1]),o={};
  L.forEach((e,i)=>{o[e[0]]={drop:e[1],take:[e[1],i+1<L.length?L[i+1][1]:r2(e[1]+1.6)],undercrofts:DROPS[e[0]].cellar?0:DROPS[e[0]].lower.length};});return o;}
 /* the row frame (MC6, a scrap row): wall to wall along a street, a party wall on both lot lines, its lot exactly the house's width,
    no side windows; poor and middle */
 const ROW={poor:{bays:[2,3],D:[7.2,8.4]},middle:{bays:[2,3],D:[8.0,9.4]}};
 const KINDS_FORCED=['row'];
 const SLOPE_KINDS=['row','shack_box','panel_block','stepback','grand_block','lantern_step'];

 /* ---------------------------------------------------------------- procedural massing (frameOf) */
 function frameOf(seed,wealth,kind0,o){
  o=o||{};const M=WEALTH[wealth];let kind=kind0||pickW(seed,'frame',M.frame);
  if(o.frame){if(!M.frame.some(e=>e[0]===o.frame)&&!(KINDS_FORCED.indexOf(o.frame)>=0&&ROW[wealth]))throw new Error('XSMOD: no frame '+o.frame+' for '+wealth);kind=o.frame;}
  const dk=o.drop||'flat';if(!DROPS[dk])throw new Error('XSMOD: no drop '+dk);
  /* a slope form stands on one box: a wing, a tank or a court beside the undercroft would hang over the fall (the undercroft
     spans the main box only), so a free-standing house takes its wealth's single-box frames (weighted as its menu weights them) */
  if(dk!=='flat'&&!o.frame&&SLOPE_KINDS.indexOf(kind)<0){const L=M.frame.filter(e=>SLOPE_KINDS.indexOf(e[0])>=0);kind=pickW(seed,'slopeFrame',L);}
  const R=frameCore(seed,wealth,kind);
  addDrop(R.frame,wealth,dk);
  return R;
 }
 function addDrop(F,wealth,dk){const lower=DROPS[dk].lower;
  F.dropKind=dk;F.lower=lower.slice();F.nd=DROPS[dk].cellar?0:lower.length;F.cellar=!!DROPS[dk].cellar;
  F.drop=dropOf(wealth,dk,F.plinth);
  /* the undercroft under the main body: its floor F.yU, its top the main body's floor (F.plinth) */
  F.yU=lower.length?r2(F.plinth-lower.reduce((a,b)=>a+b,0)):F.plinth;}
 function frameRow(seed,wealth){const M=WEALTH[wealth],Rw=ROW[wealth];
  const storeys=pickW(seed,'storeys',M.storeys),bays=irng(seed,'bays',Rw.bays[0],Rw.bays[1]),bayW=r2(rng(seed,'bayW',M.bayW[0],M.bayW[1]));
  const W=r2(bays*bayW),D=r2(rng(seed,'depth',Rw.D[0],Rw.D[1])),lot={w:W,d:r2(D+M.front+M.back)};
  const plinth=r2(rng(seed,'plinth',M.plinth[0],M.plinth[1]));
  const h0=r2(rng(seed,'h0',M.h0[0],M.h0[1])),h1=r2(rng(seed,'h1',M.h[0],M.h[1]));
  const hs=[];for(let s=0;s<storeys;s++)hs.push(s===0?h0:s===1?h1:r2(h1-.15));
  const cz=r2(lot.d/2-M.front-D/2);
  const F={kind:'row',plinth,sideSign:1,wallT:WALL_T,storeys,hs,bays,bayW,party:'both',boxes:[{id:'main',cx:0,cz,y:plinth,W,D,hs,storeys,bays,flat:true}],tanks:[],pool:null};
  return{lot,frame:F};}
 function frameCore(seed,wealth,kind0){
  if(kind0==='row')return frameRow(seed,wealth);
  const M=WEALTH[wealth],kind=kind0;
  const lot={w:M.lot[0],d:M.lot[1]};
  const plinth=r2(rng(seed,'plinth',M.plinth[0],M.plinth[1]));
  const sideSign=u(seed,'sideSign',1)<.5?-1:1;
  const F={kind,plinth,sideSign,wallT:WALL_T,storeys:1,hs:[],boxes:[],tanks:[],pool:null};

  if(kind==='tank'||kind==='tank_pair'){
   const r0=r2(rng(seed,'tr0',2.65,3.1)),h0=r2(rng(seed,'th0',3.15,3.95));
   const hasWing=kind==='tank'&&u(seed,'tankWing',2)<.55;
   const cx0=kind==='tank_pair'?r2(-sideSign*1.85):hasWing?r2(-sideSign*1.7):0;
   const cz0=r2(rng(seed,'tz0',-.5,.6));
   F.tanks.push({id:'main',cx:cx0,cz:cz0,y:plinth,r:r0,h:h0,facets:16,verd:u(seed,'tv0',3)<.22,doorA:0});
   if(kind==='tank_pair'){
    const r1=r2(rng(seed,'tr1',1.95,2.25)),h1=r2(rng(seed,'th1',2.85,4.4));
    F.tanks.push({id:'sec',cx:r2(sideSign*(r0+r1-.15)),cz:r2(cz0-.55),y:plinth,r:r1,h:h1,facets:14,verd:u(seed,'tv1',4)<.5,doorA:r2(-sideSign*.65)});
   }else if(hasWing){
    const wW=r2(rng(seed,'twW',3.5,4.1)),wD=r2(rng(seed,'twD',4.2,4.9)),wh=r2(rng(seed,'twh',2.75,3.0));
    F.boxes.push({id:'wing',cx:r2(cx0+sideSign*(r0+wW/2-.25)),cz:r2(cz0+.2),y:plinth,W:wW,D:wD,hs:[wh],storeys:1,bays:1,flat:true});
   }else if(u(seed,'upPod',5)<.5){
    /* small copper roof turret pod (decorative upper cap; workshops ensure hasWing or tank_pair below) */
    F.upperPod={r:r2(rng(seed,'upr',1.35,1.65)),h:r2(rng(seed,'uph',1.85,2.25)),verd:true};
   }
   F.hs=[h0];F.bays=1;F.bayW=r2(r0*1.4);
   return{lot,frame:F};
  }

  if(kind==='court_ranges'){
   const storeys=pickW(seed,'storeys',M.storeys);
   const h0=r2(rng(seed,'h0',M.h0[0],M.h0[1])),h1=r2(rng(seed,'h1',M.h[0],M.h[1]));
   const hs=[h0,h1];if(storeys>2)hs.push(r2(h1-.15));
   const bays=irng(seed,'bays',3,4),bayW=r2(rng(seed,'bayW',2.95,3.3));
   const mW=r2(bays*bayW),mD=r2(rng(seed,'mD',6.2,7.2)),mZ=r2(-lot.d/2+M.back+mD/2);
   F.storeys=storeys;F.hs=hs;F.bays=bays;F.bayW=bayW;
   F.boxes.push({id:'main',cx:0,cz:mZ,y:plinth,W:mW,D:mD,hs,storeys,bays,flat:false});
   /* two asymmetric side wings framing a mosaic pool */
   for(const [si,id] of[[-1,'wingL'],[1,'wingR']]){
    const wW=r2(rng(seed,'wW'+id,3.9,4.3)),wD=r2(rng(seed,'wD'+id,5.4,6.4));
    const wx=r2(si*(lot.w/2-M.side-wW/2)),wz=r2(mZ+mD/2+wD/2-.4);
    F.boxes.push({id,cx:wx,cz:wz,y:plinth,W:wW,D:wD,hs:[h0],storeys:1,bays:1,flat:true,doorFace:si<0?'E':'W'});
   }
   if(u(seed,'ctTurret',7)<.55){
    const tr=r2(rng(seed,'ctr',1.8,2.15)),th=r2(hs.reduce((a,b)=>a+b,0)+rng(seed,'cth',2.0,3.2));
    F.tanks.push({id:'turret',cx:r2(sideSign*(mW/2-.35)),cz:r2(mZ+mD/2-.35),y:plinth,r:tr,h:th,facets:14,verd:true,turret:true,doorA:0});
   }
   F.pool={cx:0,cz:r2(mZ+mD/2+2.9),w:r2(rng(seed,'pw',3.2,4.2)),d:r2(rng(seed,'pd',3.8,5.0))};
   return{lot,frame:F};
  }

  /* rectangular / stepback / L-wing / turret-manor frames with procedural massing */
  let storeys=(kind==='stepback'||kind==='lantern_step'||kind==='turret'||kind==='turret_manor')?Math.max(2,pickW(seed,'storeys',M.storeys)):pickW(seed,'storeys',M.storeys);
  let bays=irng(seed,'bays',M.bays[0],M.bays[1]);
  const bayW=r2(rng(seed,'bayW',M.bayW[0],M.bayW[1]));
  const hasEll=(kind==='shack_ell'||kind==='panel_ell')||(kind==='turret_manor'&&u(seed,'manorWing',8)<.45);
  if(hasEll&&bays*bayW+4.2>lot.w-2*M.side)bays=Math.max(2,bays-1);
  const W=r2(bays*bayW);
  const Dmax=lot.d-M.front-M.back;
  const D=r2(Math.min(Dmax,rng(seed,'depth',Math.max(5.4,W*.6),Math.max(6.4,W*.88))));
  const h0=r2(rng(seed,'h0',M.h0[0],M.h0[1])),h1=r2(rng(seed,'h1',M.h[0],M.h[1]));
  const hs=[];for(let s=0;s<storeys;s++)hs.push(s===0?h0:s===1?h1:r2(h1-.15));

  const wW=hasEll?r2(rng(seed,'wingW',3.6,4.4)):0;
  const totalW=W+wW;
  const cx=hasEll?r2(-sideSign*(wW/2)):0;
  const cz=r2(lot.d/2-M.front-D/2-.2);

  const main={id:'main',cx,cz,y:plinth,W,D,hs,storeys,bays,flat:wealth==='poor'};
  if(kind==='stepback'||kind==='lantern_step'){
   /* upper panel block steps back onto rear 62-76% of depth (flush at back wall so stairs always fit!) */
   main.stepDepth=r2(Math.max(4.4,D*rng(seed,'stepFrac',.64,.76)));
  }
  F.boxes.push(main);

  if(hasEll){
   const wD=r2(Math.max(4.6,D*rng(seed,'wingD',.64,.82)));
   const wx=r2(cx+sideSign*(W/2+wW/2)),wz=r2(cz+D/2-wD/2-rng(seed,'wingSetback',0,.8));
   F.boxes.push({id:'wing',cx:wx,cz:wz,y:plinth,W:wW,D:wD,hs:[h0],storeys:1,bays:1,flat:true});
  }

  if(kind==='turret'||kind==='turret_manor'){
   const tr=r2(rng(seed,'turR',wealth==='rich'?1.9:1.65,wealth==='rich'?2.25:1.95));
   const th=r2(hs.reduce((a,b)=>a+b,0)+rng(seed,'turExtra',1.8,3.1));
   const tx=r2(cx-sideSign*(W/2-.25)),tz=r2(cz+D/2-.25);
   /* clamp turret inside lot */
   const maxX=lot.w/2-tr-.55,clampedTx=r2(Math.max(-maxX,Math.min(maxX,tx)));
   F.tanks.push({id:'turret',cx:clampedTx,cz:tz,y:plinth,r:tr,h:th,facets:14,verd:u(seed,'turVerd',10)<.72,turret:true,doorA:0});
  }

  F.storeys=storeys;F.hs=hs;F.bays=bays;F.bayW=bayW;
  return{lot,frame:F};
 }

 /* ---------------------------------------------------------------- style & slots */
 function styleOf(seed,wealth,F,o){
  const M=WEALTH[wealth],S={};
  S.lit=wealth==='rich';
  S.scheme=irng(seed,'scheme',0,2);
  S.tarpIdx=irng(seed,'tarpIdx',0,5);
  if(wealth==='poor'){
   S.skin=F.tanks.length?(F.tanks[0].verd?'tank_verd':'tank_white'):pickW(seed,'skin',M.skin.filter(e=>!e[0].startsWith('tank_')));
   S.pat='as_found';
  }else{
   S.skin='panel_course';
   S.pat=pickW(seed,'pat',M.pat);
  }
  const multiRoom=F.storeys>1||F.boxes.length>1||F.tanks.length>1;
  const doorMenu=M.door.filter(e=>{
   const P=PARTS[e[0]];
   if(P.minBay>F.bayW+.4)return false;
   if(P.work&&!multiRoom)return false;
   if(F.tanks.length&&!F.boxes.length&&e[0]==='poor_workshop')return false;
   return true;
  });
  S.door=pickW(seed,'door',doorMenu.length?doorMenu:[[wealth==='poor'?'board_door':'panel_door',1]]);
  S.gwin=pickW(seed,'gwin',M.gwin);
  S.uwin=pickW(seed,'uwin',M.uwin);
  S.feature=(F.storeys>1&&F.boxes.length)?pickW(seed,'feature',M.feature.filter(e=>e[0]==='none'||PARTS[e[0]].minBay<=F.bayW)):'none';
  if(S.feature!=='none'&&PARTS[S.door].rises&&F.bays<2)S.feature='none';
  S.roof=F.tanks.length&&!F.boxes.length?'glint_cap':pickW(seed,'roof',M.roof);
  if((F.kind==='stepback'||F.kind==='lantern_step')&&!PARTS[S.roof].walk)S.roof='cable_terrace';
  S.top=pickW(seed,'top',M.top);
  if(F.kind==='lantern_step'&&S.top==='top_none')S.top='glass_lantern';
  S.awn=pickW(seed,'awn',M.awn);
  S.doorBay=PARTS[S.door].work&&F.bays>1?(u(seed,'workSide',4)<.5?0:F.bays-1):(F.bays%2?(F.bays-1)/2:0);
  return S;
 }

 function fill(seed,wealth,F,S){
  const slots={};
  if(F.boxes.length){
   const B0=F.boxes[0],n=B0.bays;
   for(let b=0;b<n;b++)slots['F.0.'+b]=b===S.doorBay?S.door:S.gwin;
   for(let s=1;s<B0.storeys;s++)for(let b=0;b<n;b++)slots['F.'+s+'.'+b]=S.uwin;
   if(S.feature!=='none'&&B0.storeys>1){
    const fb=PARTS[S.door].rises?(S.doorBay===0?n-1:0):S.doorBay;
    if(fb>=0&&fb<n&&!(fb===S.doorBay&&PARTS[S.door].rises))slots['F.1.'+fb]=S.feature;
   }
   /* side windows on main block (a row house's sides are party walls: none) */
   if(F.party!=='both'){slots['E.0.0']=S.gwin;slots['W.0.0']=S.gwin;
    if(B0.storeys>1){slots['E.1.0']=S.uwin;slots['W.1.0']=S.uwin;}}
   /* the undercroft's back door onto the terrace below (a cellar has grilles, no door) */
   if(F.nd>0)slots['U.0.0']=H_UNDER_DOOR[wealth];
   /* secondary wing openings */
   if(F.boxes[1]){
    slots['L.0.0']=wealth==='poor'&&S.door!=='poor_workshop'&&u(seed,'wingWork',11)<.45?'poor_workshop':(wealth==='poor'?'board_door':'panel_door');
    if(F.boxes[1].storeys>1)slots['L.1.0']=S.uwin;
   }
   if(F.boxes[2])slots['R.0.0']='panel_door';
  }
  if(F.tanks.length&&!F.boxes.length){
   slots['T.0.0']=S.door;
   slots['T.0.1']=S.gwin;
   slots['T.0.2']=S.gwin;
   if(F.tanks[1]){
    slots['T1.0.0']=u(seed,'t1Work',12)<.4?'poor_workshop':'board_door';
    slots['T1.0.1']='porthole';
   }
  }else if(F.tanks.length&&F.boxes.length&&!F.tanks[0].turret){
   /* tank + wing house: main door on tank, secondary door on wing */
   slots['T.0.0']=S.door==='poor_workshop'?'board_door':S.door;
   slots['T.0.1']=S.gwin;
   slots['L.0.0']=S.door==='poor_workshop'?'poor_workshop':'board_door';
  }
  slots['F.roof']=S.roof;
  slots['top.0']=S.top;
  if(S.awn!=='awn_none'){
   /* poor rule: at most ONE tarp per house */
   slots['F.awn.'+S.doorBay]=S.awn;
  }
  return slots;
 }

 function needOf(H){
  let front=1.0;
  for(const k in H.slots){const P=PARTS[H.slots[k]];if(P&&P.proj&&P.proj+.3>front)front=P.proj+.3;}
  return{front:r2(front)};
 }

 function extraTris(H){
  const F=H.frame;
  return F.boxes.length*520+F.tanks.length*720+(F.storeys-1)*480+(F.pool?240:0);
 }

 /* ---------------------------------------------------------------- hollow openings & kits/interiors item */
 /* the undercroft's back door: under the main body's middle bay, mirrored to the side away from a wing */
 function underDoorX(F){const B=F.boxes[0];return r3(B.cx+(B.bays>1?-F.sideSign*B.W/B.bays*.5:0));}
 function batK(w,h,d){const want=1-2*h*.088/Math.min(w,d);return want>.94?.96:want>.89?.92:want>.83?.86:.8;}

 function ringPoly(r,n,cx,cz,a){
  a=a||0;const out=[];
  for(let i=0;i<n;i++){const t=a+(i-.5)/n*Math.PI*2;out.push([r3(cx+r*Math.sin(t)),r3(cz+r*Math.cos(t))]);}
  return out;
 }
 function ringDoorAt(r,n,cx,cz,a){
  const ap=r*Math.cos(Math.PI/n);
  return[r3(cx+ap*Math.sin(a)),r3(cz+ap*Math.cos(a))];
 }

 function interior(H){
  const F=H.frame,S=H.style,wNum=H.wealth==='poor'?.22:H.wealth==='middle'?.54:.84;
  const bodies=[],rooms=[];
  const mainWork=PARTS[S.door]&&PARTS[S.door].work;
  const wingWork=H.slots['L.0.0']&&PARTS[H.slots['L.0.0']]&&PARTS[H.slots['L.0.0']].work;

  /* 1. Rectangular bodies */
  for(let bi=0;bi<F.boxes.length;bi++){
   const B=F.boxes[bi];
   /* compute shared footprint (accounting for battered ground wash + upper stepback) */
   let x0=B.cx-B.W/2,x1=B.cx+B.W/2,z0=B.cz-B.D/2,z1=B.cz+B.D/2;
   if(!B.flat){
    const k=batK(B.W,B.hs[0],B.D),wu=B.W*k-.2,du=B.D*k-.2;
    x0=B.cx-wu/2;x1=B.cx+wu/2;z0=B.cz-du/2;z1=B.cz+du/2;
   }
   if(B.stepDepth&&B.storeys>1){
    const sd=Math.min(B.stepDepth,z1-z0-.4);
    /* stepback sits flush with back wall z0 so interior stair shares lower rear wall */
    const bW=r3(x1-x0),bD=r3(z1-z0);
    const bw=B.W/B.bays,doorX=r3(Math.max(x0+.65,Math.min(x1-.65,B.cx-B.W/2+bw*(S.doorBay+.5))));
    const gProg=mainWork?[mainWork,'kitchen']:['living','kitchen','bedroom'];
    const uProg=B.storeys>2?[['living','bedroom'],['bedroom','study']]:[['cottage','bedroom']];
    const lv=[{h:r3(B.hs[0]-SLAB)}];
    for(let s=1;s<B.storeys;s++)lv.push({h:r3(B.hs[s]-SLAB),poly:rect(bW,r3(sd),r3((x0+x1)/2),r3(z0+sd/2))});
    bodies.push({
     id:B.id,poly:rect(bW,bD,r3((x0+x1)/2),r3((z0+z1)/2)),y:B.y,levels:lv,
     wall:WALL_T,roof:'flat',inset:!B.flat,stair:STEEP,
     doors:[{at:[doorX,r3(z1)],w:1.1}],
     program:[gProg].concat(uProg)
    });
    continue;
   }
   const bW=r3(x1-x0),bD=r3(z1-z0),bcx=r3((x0+x1)/2),bcz=r3((z0+z1)/2);
   let doorAt=[bcx,r3(z1)];
   if(bi===0){
    const bw=B.W/B.bays;
    const dx=r3(Math.max(x0+.65,Math.min(x1-.65,B.cx-B.W/2+bw*(S.doorBay+.5))));
    doorAt=[dx,r3(z1)];
   }else if(B.doorFace==='E'){
    doorAt=[r3(x1),bcz];
   }else if(B.doorFace==='W'){
    doorAt=[r3(x0),bcz];
   }
   let prog;
   if(bi===0){
    if(B.storeys===1){
     prog=mainWork?[mainWork,'cottage']:(F.boxes.length>1&&wingWork)?['cottage']:['cottage','store'];
    }else if(H.wealth==='rich'){
     prog=B.storeys>2?[['hall','kitchen','living'],['bedroom','study'],['bedroom','shrine']]:[['hall','kitchen','living'],['bedroom','study','shrine']];
    }else{
     prog=mainWork?(B.storeys>2?[[mainWork,'kitchen'],['living','bedroom'],['bedroom']]:[[mainWork],['cottage','bedroom']]):[['living','kitchen'],['bedroom','store']];
    }
   }else{
    if(B.storeys>1)prog=[[wingWork||'kitchen','store'],['bedroom']];
    else prog=[wingWork||(H.wealth==='rich'?'study':'bedroom')];
   }
   bodies.push({
    id:B.id,poly:rect(bW,bD,bcx,bcz),y:B.y,
    levels:B.hs.map(hh=>({h:r3(hh-SLAB)})),
    wall:WALL_T,roof:'flat',inset:!B.flat,stair:STEEP,
    doors:[{at:doorAt,w:1.05}],
    program:prog
   });
  }

  /* 1b. The undercroft (a slope form's lower storeys under the main body): a store or a workshop with its own door in the back
     wall onto the terrace below; a cellar is solid (no room) */
  if(F.nd>0&&F.boxes.length){
   const B=F.boxes[0],x0=B.cx-B.W/2,x1=B.cx+B.W/2,z0=B.cz-B.D/2,z1=B.cz+B.D/2,bW=r3(x1-x0),bD=r3(z1-z0);
   bodies.push({
    id:'under',poly:rect(bW,bD,r3(B.cx),r3(B.cz)),y:F.yU,
    levels:F.lower.map(hh=>({h:r3(hh-SLAB)})),
    wall:WALL_T,roof:'flat',inset:false,stair:STEEP,
    doors:[{at:[underDoorX(F),r3(z0)],w:1.05}],
    program:F.nd>1?[['workshop','store'],['store']]:[[H.wealth==='poor'?'store':'workshop','store']]
   });
  }

  /* 2. Hollow tank & turret rooms */
  for(let ti=0;ti<F.tanks.length;ti++){
   const T0=F.tanks[ti];
   if(T0.turret)continue; /* narrow corner turrets keep exterior drum shell */
   const rIn=r3(Math.max(1.35,T0.r-WALL_T));
   const a=T0.doorA||0;
   const t1Slot=H.slots['T1.0.0'];
   const kind=ti===0?'xs_drum':(t1Slot==='poor_workshop'?'workshop':'xs_bunk');
   rooms.push({
    id:'tank_'+T0.id,kind,
    poly:ringPoly(rIn,12,T0.cx,T0.cz,a),
    y:T0.y,h:r3(Math.min(3.4,T0.h-.25)),
    doors:[{at:ringDoorAt(rIn,12,T0.cx,T0.cz,a),w:.95,to:'street'}]
   });
  }

  return{
   key:'xa_scrap_mod_'+H.wealth+'@'+H.seed,
   name:'Modular Scrap Xanadu house ('+H.wealth+', '+F.kind+')',
   set:'xanadu-scrap',
   culture:H.wealth==='poor'?'scrap':'xanadu',
   wealth:wNum,
   types:['single-family dwelling'],
   residence:true,house:true,units:1,
   lot:[H.lot.w,H.lot.d],
   bodies,rooms
  };
 }

 /* ---------------------------------------------------------------- rules */
 const RULES={
  'wealth-menu':H=>{
   const o=[];
   for(const k in H.slots){const P=PARTS[H.slots[k]];if(!P)o.push(k+': unknown '+H.slots[k]);
    else if(P.wealth.indexOf(H.wealth)<0)o.push(k+': '+H.slots[k]+' not in '+H.wealth);}
   return o;
  },
  'no-poor-lights':H=>{
   if(H.wealth!=='poor')return[];
   const o=[];if(H.style.lit)o.push('poor house has lit=true');
   for(const k in H.slots){const P=PARTS[H.slots[k]];if(P&&P.lit)o.push(k+' carries lit part on poor house');}
   return o;
  },
  'whole-panels-middle-rich':H=>{
   if(H.wealth==='poor')return[];
   const o=[];if(H.style.skin!=='panel_course')o.push('middle/rich must use coursed panels, got '+H.style.skin);
   for(const k in H.slots){const P=PARTS[H.slots[k]];if(P&&P.poorOnly)o.push(k+' uses poor as-found part '+H.slots[k]+' on '+H.wealth);}
   return o;
  },
  'upper-only-bays':H=>{
   const o=[];
   for(const k in H.slots){const P=PARTS[H.slots[k]];
    if(P&&P.storeys==='upper'&&/^[A-Z]+\.0\./.test(k))o.push(k+' places upper bay '+H.slots[k]+' on ground storey');}
   return o;
  },
  'one-tarp-order':H=>{
   let n=0;for(const k in H.slots)if(H.slots[k]==='ordered_tarp')n++;
   return n>1?['poor house has '+n+' tarps (max 1 in order)']:[];
  },
  'shop-workshop-has-home':H=>{
   let hasWork=false;
   for(const k in H.slots){const P=PARTS[H.slots[k]];if(P&&P.work)hasWork=true;}
   if(!hasWork)return[];
   const F=H.frame;
   return(F.storeys<2&&F.boxes.length<2&&F.tanks.length<2)?['shop/workshop house lacks upper storey, wing, or living tank']:[];
  },
  'triangle-cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' > cap '+CAP[H.wealth]]:[],
  /* a row house's sides are party walls: nothing opens on them, and it fills its lot's width */
  'row-party-walls':H=>{const F=H.frame;if(F.kind!=='row')return[];const o=[];
   for(const k in H.slots)if(/^[EW]\./.test(k))o.push(k+': a row house opens on a party wall');
   if(Math.abs(F.boxes[0].W-H.lot.w)>.01)o.push('row house '+F.boxes[0].W+' m wide on a '+H.lot.w+' m lot');return o;},
  /* a slope form: an undercroft has its door onto the terrace below, a cellar none; the street floor stands where it was */
  'undercroft':H=>{const F=H.frame;if(!F.lower||!F.lower.length)return H.slots['U.0.0']?['a flat house has an undercroft door']:[];const o=[];
   if(!F.boxes.length)o.push('a slope form with no box to stand on');
   if(F.nd>0&&!H.slots['U.0.0'])o.push('an undercroft with no door');if(F.cellar&&H.slots['U.0.0'])o.push('a cellar with a door');
   if(Math.abs(F.yU+F.lower.reduce((a,b)=>a+b,0)-F.plinth)>.01)o.push('the undercroft does not reach the street floor');return o;}
 };

 const E=KMH.create({
  name:'XSMOD',idPrefix:'xsmod-',defaultWealth:'middle',
  parts:PARTS,wealth:WEALTH,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,interior,rules:RULES,
  signature:H=>{
   const F=H.frame,S=H.style;
   const sk=Object.keys(H.slots).sort().map(k=>k+':'+H.slots[k]).join(',');
   const mDim=F.boxes[0]?(F.boxes[0].W+'x'+F.boxes[0].D):(F.tanks[0].r+'x'+F.tanks[0].h);
   return[H.wealth,F.kind,F.storeys,F.boxes.length,F.tanks.length,mDim,S.skin,S.pat,S.scheme,sk].concat(F.dropKind&&F.dropKind!=='flat'?[F.dropKind]:[]).join('|');
  }
 });
 E.batK=batK;E.ringPoly=ringPoly;E.ringDoorAt=ringDoorAt;
 E.DROPS=DROPS;E.takes=takes;E.dropOf=dropOf;E.ROW=ROW;E.SILL=SILL;E.underDoorX=underDoorX;
 return E;
})();
if(typeof module!=='undefined')module.exports=XSMOD;
