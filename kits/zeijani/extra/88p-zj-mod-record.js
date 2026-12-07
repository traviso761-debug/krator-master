/* ================================================================= ZEIJANI: modular buildings, the record (88p)
   [G data]: plain records and pure functions on core/modhouse (KMODHOUSE.create); no three.js, no DOM, no || numeric defaults.
   Covers all three canonical Zeijani building modes:
     1. 'wooden'      (Kipuka outpost dwellings: stilt_round_hut, oval_plank_thatch, twin_drum_wood_house)
     2. 'constructed' (Tuff & basalt dome / terrace houses: single_corbel_dome, dome_cluster_court,
                       ziggurat_terrace_house, jali_sanctuary_manor)
     3. 'carved'      (Cappadocian tuff & prized red-room oxidised-basalt rock-cut dwellings:
                       cappadocia_cell_spine, mushroom_hood_gallery, plastered_cliff_house, sunken_hearth_house,
                       petra_column_estate, red_oxide_sanctuary; rock-safe KCAVERN void plans + KratorInteriors rooms)
   Locked slots: ['frame', 'style_mode', 'F.roof', 'rock'].
   Opt-in accent graft slots: G.awning (awning -> dasri), G.parapet (parapet_accent -> dasri), G.yard (yard_dress -> dasri)
   for KMODHOUSE.PRESET_POLICIES.dhelv_outpost_trade.detailMix. */
const ZJMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 if(typeof KMH.PRESET_POLICIES==='undefined'&&typeof require==='function'){
  require('../../../core/modhouse/20-modhouse-donors.js');
 }
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const STYLES=['wooden','constructed','carved'];
 const WEALTHS=['poor','middle','rich'];
 const ALL=['poor','middle','rich'],PM=['poor','middle'],MR=['middle','rich'],POOR=['poor'],MID=['middle'],RICH=['rich'];

 /* Polygon helpers (pure [G data], deterministic rounded coordinates) */
 function rrect(x0,x1,z0,z1){
  return[[r3(x0),r3(z0)],[r3(x1),r3(z0)],[r3(x1),r3(z1)],[r3(x0),r3(z1)]];
 }
 /* An n-gon with a horizontal +z front chord at z = cz + rz * cos(PI/n) so street doors sit exactly on an edge */
 function flatPoly(rx,rz,n,cx,cz){
  const out=[],x0=cx==null?0:cx,z0=cz==null?0:cz,step=Math.PI*2/n;
  for(let i=0;i<n;i++){
   const a=Math.PI*.5+(i+.5)*step;
   out.push([r3(x0+Math.cos(a)*rx),r3(z0+Math.sin(a)*rz)]);
  }
  return out;
 }
 /* A D-shaped room with a straight flat -z back chord of width `chord`, matching sets/zeijani.js dee() */
 function deePoly(rad,chord,n,cx,cz){
  const x0=cx==null?0:cx,z0=cz==null?0:cz;
  const zc=-Math.sqrt(Math.max(0,rad*rad-chord*chord*.25));
  const a0=Math.atan2(zc,chord*.5),a1=Math.atan2(zc,-chord*.5)+Math.PI*2,out=[];
  for(let i=0;i<=n;i++){
   const a=a0+(a1-a0)*i/n;
   out.push([r3(x0+Math.cos(a)*rad),r3(z0+Math.sin(a)*rad)]);
  }
  return out;
 }
 function fx(id,kind,x,z,w,d,o){
  return Object.assign({id,kind,x:r3(x),z:r3(z),ry:0,w:r3(w),d:r3(d),reach:false},o||{});
 }

 function normStyle(s,wealth,seed){
  if(s==='wooden'||s==='wood')return wealth==='rich'?'constructed':'wooden';
  if(s==='constructed'||s==='built')return'constructed';
  if(s==='carved'||s==='rock')return'carved';
  if(wealth==='rich')return u(seed,'autoStyle',1)<.5?'constructed':'carved';
  return pickW(seed,'autoStyle',[['wooden',3],['constructed',4],['carved',4]]);
 }

 const PARTS={
  /* locked slot: style_mode */
  mode_wooden:           {slot:'style_mode',wealth:PM,tris:0,mode:'wooden',name:'kipuka timber, wattle and thatch construction'},
  mode_constructed:      {slot:'style_mode',wealth:ALL,tris:0,mode:'constructed',name:'constructed tuff and basalt ashlar domes and terraces'},
  mode_carved:           {slot:'style_mode',wealth:ALL,tris:0,mode:'carved',name:'rock-cut Cappadocian tuff and oxidised-basalt chambers'},

  /* locked slot: rock */
  kipuka_timber:         {slot:'rock',wealth:PM,tris:120,mode:'wooden',name:'old-growth kipuka hardwood logs and split planks'},
  tuff:                  {slot:'rock',wealth:ALL,tris:160,rock:'tuff',name:'cream-to-rose Throne ignimbrite tuff'},
  basalt:                {slot:'rock',wealth:ALL,tris:180,rock:'basalt',name:'blue-grey lava basalt and prized crimson-purple oxide'},

  /* locked slot: F.roof */
  conical_thatch:        {slot:'F.roof',wealth:PM,tris:420,mode:'wooden',name:'layered conical kipuka reed thatch with smoke vent'},
  oval_steep_thatch:     {slot:'F.roof',wealth:PM,tris:480,mode:'wooden',name:'steep oval thatch hood over timber porch'},
  domed_loft_thatch:     {slot:'F.roof',wealth:MID,tris:620,mode:'wooden',name:'twin-drum domed thatch with carved loft finial'},
  corbel_smoke_dome:     {slot:'F.roof',wealth:POOR,tris:520,mode:'constructed',name:'corbelled ashlar beehive dome with smoke hole'},
  cluster_corbel_domes:  {slot:'F.roof',wealth:MID,tris:1280,mode:'constructed',name:'clustered corbelled ashlar domes around walled yard'},
  ziggurat_merlon_terrace:{slot:'F.roof',wealth:RICH,tris:1450,mode:'constructed',name:'stepped Babylonian merlon terrace, central dome and felt awning'},
  jali_lantern_terrace:  {slot:'F.roof',wealth:RICH,tris:1620,mode:'constructed',name:'pierced jali stone lantern dome over stepped parapet'},
  cliff_dovecote_brow:   {slot:'F.roof',wealth:POOR,tris:340,mode:'carved',name:'hewn tuff cliff brow with Cappadocian dovecote holes'},
  plastered_cliff_brow:  {slot:'F.roof',wealth:MID,tris:420,mode:'carved',name:'painted plaster stringcourse and stepped cliff cornice'},
  stepped_entablature:   {slot:'F.roof',wealth:RICH,tris:780,mode:'carved',name:'Petra-and-Babylon stepped crown over skylight rock mass'},

  /* wall / finish treatments */
  wattle_daub_wall:      {slot:'wall',wealth:POOR,tris:220,mode:'wooden',name:'woven wattle-and-daub drum braced by kipuka poles'},
  kipuka_plank_wall:     {slot:'wall',wealth:PM,tris:280,mode:'wooden',name:'dressed kipuka plank and log-ring wall'},
  tuff_ashlar_wall:      {slot:'wall',wealth:ALL,tris:320,mode:'constructed',name:'coursed cream tuff ashlar masonry'},
  basalt_ashlar_wall:    {slot:'wall',wealth:ALL,tris:340,mode:'constructed',name:'coursed dark basalt ashlar with white tuff quoins'},
  jali_screen_ashlar:    {slot:'wall',wealth:RICH,tris:540,mode:'constructed',name:'ashlar with pierced jali lattice screens and pilasters'},
  hewn_tuff_face:        {slot:'wall',wealth:POOR,tris:240,mode:'carved',finish:'hewn',name:'pick-hewn tuff rock face'},
  plaster_painted_face:  {slot:'wall',wealth:MID,tris:280,mode:'carved',finish:'plaster',name:'plastered tuff face with ochre and turquoise bands'},
  polished_tuff_face:    {slot:'wall',wealth:RICH,tris:460,mode:'carved',finish:'polished',name:'satin-polished rose tuff relief facade'},
  polished_oxide_face:   {slot:'wall',wealth:RICH,tris:520,mode:'carved',finish:'polished',oxide:true,name:'prized polished crimson-and-purple oxidised basalt facade'},

  /* doors & portals */
  ribbed_round_door:     {slot:'door',wealth:PM,tris:180,name:'round ribbed kipuka plank door with copper ring'},
  hide_curtain_door:     {slot:'door',wealth:POOR,tris:90,name:'tanned beast-hide doorway hanging'},
  plank_leaf_door:       {slot:'door',wealth:ALL,tris:140,name:'operable timber plank door leaf'},
  yard_stepped_gate:     {slot:'door',wealth:MID,tris:260,name:'stepped-lintel courtyard gate with operable plank leaf'},
  cappadocia_arch_portal:{slot:'door',wealth:PM,tris:310,name:'voussoir round-headed rock portal with slipper-lamp niches'},
  mushroom_hood_portal:  {slot:'door',wealth:POOR,tris:360,name:'stepped lintel under sculpted mushroom-rock hood'},
  petra_column_portal:   {slot:'door',wealth:RICH,tris:680,name:'engaged-column portal with stepped lintel and glow basins'},

  /* lintels & friezes */
  timber_beam_lintel:    {slot:'lintel',wealth:PM,tris:90,name:'heavy kipuka log lintel'},
  spirit_carved_lintel:  {slot:'lintel',wealth:MID,tris:210,name:'carved spirit-frieze timber lintel'},
  stepped_white_lintel:  {slot:'lintel',wealth:ALL,tris:180,name:'stepped white polished tuff lintel'},
  pigment_band_frieze:   {slot:'lintel',wealth:PM,tris:140,name:'painted cinnabar, turquoise and ochre band'},
  spirit_relief_frieze:  {slot:'lintel',wealth:RICH,tris:320,frieze:'patFrieze',name:'carved Hidden-Ones and labyrinth relief band'},
  glazed_beetle_frieze:  {slot:'lintel',wealth:RICH,tris:340,frieze:'patGlazed',name:'turquoise-glazed tile and beetle relief band'},

  /* outdoor & rooftop accents */
  olla_and_basket:       {slot:'yard',wealth:ALL,tris:130,name:'painted terracotta water olla and alecap basket'},
  drying_trays_and_olla: {slot:'yard',wealth:ALL,tris:165,name:'five-tier fungus drying rack and water olla'},
  bench_and_olla:        {slot:'yard',wealth:MR,tris:160,name:'tuff slab bench and water olla'},
  glow_basin_pair:       {slot:'yard',wealth:RICH,tris:210,name:'paired glow-fungus stone basins and tuff bench'}
 };

 const MODE_FRAMES={
  wooden:{
   poor:[['stilt_round_hut',5],['oval_plank_thatch',5]],
   middle:[['oval_plank_thatch',4],['twin_drum_wood_house',6]],
   rich:[['twin_drum_wood_house',1]]
  },
  constructed:{
   poor:[['single_corbel_dome',1]],
   middle:[['dome_cluster_court',1]],
   rich:[['ziggurat_terrace_house',5],['jali_sanctuary_manor',5]]
  },
  carved:{
   poor:[['cappadocia_cell_spine',6],['mushroom_hood_gallery',4]],
   middle:[['plastered_cliff_house',5],['sunken_hearth_house',5]],
   rich:[['petra_column_estate',5],['red_oxide_sanctuary',5]]
  }
 };

 const WEALTH_MENU={
  poor:{
   frame:[['stilt_round_hut',3],['oval_plank_thatch',2],['single_corbel_dome',3],['cappadocia_cell_spine',3],['mushroom_hood_gallery',2]]
  },
  middle:{
   frame:[['oval_plank_thatch',2],['twin_drum_wood_house',3],['dome_cluster_court',4],['plastered_cliff_house',3],['sunken_hearth_house',2]]
  },
  rich:{
   frame:[['ziggurat_terrace_house',3],['jali_sanctuary_manor',3],['petra_column_estate',3],['red_oxide_sanctuary',3]]
  }
 };

 const FRAME_TO_MODE={
  stilt_round_hut:'wooden',
  oval_plank_thatch:'wooden',
  twin_drum_wood_house:'wooden',
  single_corbel_dome:'constructed',
  dome_cluster_court:'constructed',
  ziggurat_terrace_house:'constructed',
  jali_sanctuary_manor:'constructed',
  cappadocia_cell_spine:'carved',
  mushroom_hood_gallery:'carved',
  plastered_cliff_house:'carved',
  sunken_hearth_house:'carved',
  petra_column_estate:'carved',
  red_oxide_sanctuary:'carved'
 };

 const CAP={poor:55000,middle:85000,rich:118000};
 const FRAME_TRIS={poor:2200,middle:3800,rich:5800};
 const LOCKED_SLOTS=['frame','style_mode','F.roof','rock'];
 const GRAFT_SLOTS={
  'G.awning':{
   category:'awning',
   allowDonors:['dasri'],
   forbidTags:['futuristic','brutalist','imperial']
  },
  'G.parapet':{
   category:'parapet_accent',
   allowDonors:['dasri'],
   forbidTags:['futuristic','brutalist','imperial']
  },
  'G.yard':{
   category:'yard_dress',
   allowDonors:['dasri'],
   forbidTags:['futuristic','brutalist','salvage']
  }
 };

 function checkCarvedSafety(F){
  const bad=[],M=F.mass;
  if(!M)return['missing rock mass'];
  const mx0=M.x0,mx1=M.x1,mz0=M.z0,mz1=M.z1,my1=M.y1;
  for(let i=0;i<F.carvedRooms.length;i++){
   const rm=F.carvedRooms[i],b=rm.bounds;
   if(b[0]-mx0<1.4)bad.push(rm.id+' west margin '+r2(b[0]-mx0)+' < 1.4');
   if(mx1-b[1]<1.4)bad.push(rm.id+' east margin '+r2(mx1-b[1])+' < 1.4');
   if(b[2]-mz0<1.4)bad.push(rm.id+' back margin '+r2(b[2]-mz0)+' < 1.4');
   if(mz1-b[3]<1.4)bad.push(rm.id+' front margin '+r2(mz1-b[3])+' < 1.4');
   const topY=rm.y+rm.h+(rm.rise==null?0:rm.rise);
   if(my1-topY<1.4)bad.push(rm.id+' roof margin '+r2(my1-topY)+' < 1.4');
  }
  return bad;
 }

 /* ---------------------------------------------------------------- frameOf */
 function frameOf(seed,wealth,kind0,o){
  const opt=o||{};
  const reqStyle=opt.style!=null?opt.style:(opt.mode!=null?opt.mode:null);
  let mode=reqStyle!=null?normStyle(reqStyle,wealth,seed):(FRAME_TO_MODE[kind0]!=null?FRAME_TO_MODE[kind0]:normStyle(null,wealth,seed));
  if(opt.frame!=null&&FRAME_TO_MODE[String(opt.frame)]!=null){
   mode=FRAME_TO_MODE[String(opt.frame)];
  }
  const menu=MODE_FRAMES[mode][wealth];
  const allowed=menu.map(e=>e[0]);
  let kind=kind0;
  if(opt.frame!=null&&allowed.indexOf(String(opt.frame))>=0){
   kind=String(opt.frame);
  }else if(allowed.indexOf(kind)<0){
   kind=pickW(seed,'modeFrame:'+mode,menu);
  }
  const chir=u(seed,'chir',4)<.5?-1:1;

  /* ======================== 1. WOODEN KIPUKA OUTPOST DWELLINGS ======================== */
  if(mode==='wooden'){
   if(kind==='stilt_round_hut'){
    const r=r2(rng(seed,'rad',2.35,2.75));
    const stiltH=r2(rng(seed,'stilt',.38,.42));
    const wallH=r2(rng(seed,'wh',1.95,2.22));
    const coneH=r2(rng(seed,'ch',2.75,3.25));
    const stilts=irng(seed,'nst',8,10);
    const cz=-0.35;
    const F={
     kind,mode:'wooden',originFront:false,chir,storeys:1,rock:'kipuka_timber',
     stiltH,r,cz,wallH,coneH,stilts,layers:irng(seed,'lay',2,3),
     doorW:.90,doorH:1.85,
     totalH:r2(stiltH+wallH+coneH)
    };
    return{lot:{w:r2(r*2+3.4),d:r2(r*2+3.8)},frame:F};
   }

   if(kind==='oval_plank_thatch'){
    const isMid=wealth!=='poor';
    const rx=r2(isMid?rng(seed,'rx',3.35,3.75):rng(seed,'rx',2.45,2.80));
    const rz=r2(isMid?rng(seed,'rz',3.75,4.15):rng(seed,'rz',3.00,3.35));
    const baseY=r2(rng(seed,'by',.36,.42));
    const wallH=r2(isMid?rng(seed,'wh',2.45,2.70):rng(seed,'wh',2.15,2.38));
    const roofTop=r2(baseY+wallH+rng(seed,'rh',3.10,3.55));
    const cz=-0.55;
    const porchD=r2(rng(seed,'pd',1.45,1.75));
    const porchW=r2(Math.min(rx*1.35,3.6));
    const F={
     kind,mode:'wooden',originFront:false,chir,storeys:1,rock:'kipuka_timber',
     rx,rz,cz,baseY,wallH,roofTop,porchD,porchW,
     posts:isMid?4:2,
     planned:isMid,
     doorW:isMid?1.00:.92,doorH:2.00,
     totalH:roofTop
    };
    return{lot:{w:r2(rx*2+3.4),d:r2(rz*2+porchD+2.8)},frame:F};
   }

   /* twin_drum_wood_house (middle: linked living + sleeping round timber drums) */
   const r1=r2(rng(seed,'r1',2.75,3.05));
   const r2d=r2(rng(seed,'r2',2.25,2.50));
   const baseY=r2(rng(seed,'by',.36,.42));
   const wallH1=r2(rng(seed,'wh1',2.55,2.80));
   const wallH2=r2(rng(seed,'wh2',2.30,2.52));
   const domeH1=r2(rng(seed,'dh1',2.95,3.35));
   const coneH2=r2(rng(seed,'dh2',2.45,2.80));
   const sep=r2(r1+r2d-.35);
   const cx1=r2(-chir*r2d*.78),cz1=0.35;
   const cx2=r2(cx1+chir*sep),cz2=-0.45;
   const F={
    kind:'twin_drum_wood_house',mode:'wooden',originFront:false,chir,storeys:1,rock:'kipuka_timber',
    baseY,
    drum1:{cx:cx1,cz:cz1,r:r1,wallH:wallH1,roofH:domeH1},
    drum2:{cx:cx2,cz:cz2,r:r2d,wallH:wallH2,roofH:coneH2},
    doorW:1.04,doorH:2.05,
    totalH:r2(baseY+wallH1+domeH1+.55)
   };
   const spanX=Math.abs(cx2-cx1)+r1+r2d+2.8;
   const spanZ=Math.max(r1,r2d)*2+3.8;
   return{lot:{w:r2(spanX),d:r2(spanZ)},frame:F};
  }

  /* ======================== 2. CONSTRUCTED TUFF & BASALT DWELLINGS ======================== */
  if(mode==='constructed'){
   const forcedRock=opt.rock==='basalt'||opt.rock==='tuff'?opt.rock:null;
   const rock=forcedRock||(u(seed,'cRock',5)<(wealth==='poor'?.28:.38)?'basalt':'tuff');

   if(kind==='single_corbel_dome'){
    const r=r2(rng(seed,'rad',2.35,2.70));
    const drumY=r2(rng(seed,'dy',2.05,2.28));
    const rise=r2(rng(seed,'rs',1.75,2.10));
    const hole=r2(rng(seed,'hl',.26,.34));
    const F={
     kind,mode:'constructed',originFront:false,chir,storeys:1,rock,
     r,drumY,rise,hole,cz:0,
     doorW:.92,doorH:1.95,
     totalH:r2(drumY+rise+.25)
    };
    return{lot:{w:r2(r*2+2.8),d:r2(r*2+3.0)},frame:F};
   }

   if(kind==='dome_cluster_court'){
    const domeCount=opt.domes!=null?Math.max(2,Math.min(4,opt.domes|0)):pickW(seed,'ndomes',[[3,6],[4,3],[2,2]]);
    const yardW=domeCount>=4?r2(rng(seed,'yw4',7.4,8.0)):r2(rng(seed,'yw',5.2,6.0));
    const yardD=r2(rng(seed,'yd',4.8,5.6));
    const yardCz=r2(rng(seed,'ycz',1.6,2.1));
    const rMain=domeCount>=4?r2(rng(seed,'rm4',2.05,2.22)):r2(rng(seed,'rm',2.25,2.50));
    const rSide=r2(rng(seed,'rs',2.05,2.30));
    const wallH=r2(rng(seed,'wh',1.75,1.95));
    const backCx=domeCount>=4?r2(-chir*1.85):0;
    const domes=[
     {id:'back',kind:'living',cx:backCx,cz:r2(yardCz-yardD*.5-rMain-.22),r:rMain,da:r3(Math.PI*.5),y1:2.18,rise:r2(rng(seed,'rb',1.75,2.00)),hole:0},
     {id:'west',kind:'bedroom',cx:r2(-yardW*.5-rSide-.22),cz:r2(yardCz+(domeCount>=4?.45:0)),r:rSide,da:0,y1:2.10,rise:r2(rng(seed,'rw',1.65,1.88)),hole:0}
    ];
    if(domeCount>=3){
     domes.push({id:'east',kind:'kitchen',cx:r2(yardW*.5+rSide+.22),cz:r2(yardCz+(domeCount>=4?.45:0)),r:rSide,da:r3(Math.PI),y1:2.10,rise:r2(rng(seed,'re',1.65,1.88)),hole:.26});
    }
    if(domeCount>=4){
     const rAn=r2(rng(seed,'ra',1.72,1.88));
     domes.push({id:'annex',kind:'store',cx:r2(chir*2.35),cz:r2(yardCz-yardD*.5-rAn-.22),r:rAn,da:r3(Math.PI*.5),y1:2.02,rise:1.58,hole:0});
    }
    const maxR=Math.max(rMain,rSide);
    const spanW=yardW+(domeCount>=3?(rSide*2+1.2):(rSide+1.4))+2.4;
    const spanD=yardD+rMain*2+3.0;
    const F={
     kind,mode:'constructed',originFront:false,chir,storeys:1,rock,
     domeCount,
     yard:{cx:0,cz:yardCz,w:yardW,d:yardD,wallH,frontZ:r2(yardCz+yardD*.5)},
     domes,
     doorW:1.20,doorH:2.20,
     totalH:r2(2.18+2.05),
     maxR
    };
    return{lot:{w:r2(spanW),d:r2(spanD)},frame:F};
   }

   /* rich constructed: ziggurat_terrace_house or jali_sanctuary_manor (2-storey planned ashlar) */
   const mainW=r2(rng(seed,'mw',9.6,10.8));
   const mainD=r2(rng(seed,'md',7.8,8.8));
   const plinth=.30;
   const h0=r2(rng(seed,'h0',3.00,3.20));
   const h1=r2(rng(seed,'h1',2.80,3.00));
   const roofY=r2(plinth+h0+h1);
   const domeR=r2(rng(seed,'dr',2.10,2.45));
   const domeRise=r2(rng(seed,'drs',1.65,2.05));
   const isJali=kind==='jali_sanctuary_manor';
   const F={
    kind,mode:'constructed',originFront:false,chir,storeys:2,rock,
    plinth,
    main:{cx:0,cz:0,w:mainW,d:mainD,levels:[h0,h1],wallH:r2(h0+h1)},
    crown:{cz:-0.55,r:domeR,drumH:isJali?1.15:.62,rise:domeRise,jali:isJali},
    awning:!isJali||u(seed,'jAwn',14)<.55,
    doorW:1.20,doorH:2.10,
    totalH:r2(roofY+.25+(isJali?1.15:.62)+domeRise+.95)
   };
   return{lot:{w:r2(mainW+2.6),d:r2(mainD+2.8)},frame:F};
  }

  /* ======================== 3. CARVED CAPPADOCIAN & RED-OXIDE DWELLINGS ======================== */
  if(wealth==='poor'){
   const nCells=kind==='mushroom_hood_gallery'?irng(seed,'nc',2,3):irng(seed,'nc',2,4);
   const cw=r2(rng(seed,'cw',3.40,3.75)),cd=3.60;
   const nSide=nCells-1;
   const hasSecondSide=nSide>=3;
   const backZ1=hasSecondSide?-17.0:-11.8;
   const backZ0=r2(backZ1-cd);
   const massHalfW=r2(rng(seed,'mhw',8.2,9.0));
   const massBackZ=r2((hasSecondSide?-23.0:-17.8)-rng(seed,'mbz',0,1.2));
   const massH=r2(rng(seed,'mh',7.6,8.8));
   const cells=[];
   const slots=[[-1,-9.0],[1,-9.0],[chir,-14.2]];
   const startOff=chir<0?0:1;
   for(let i=0;i<nSide;i++){
    const sl=i<2?slots[(i+startOff)%2]:slots[2];
    const side=sl[0],cz=sl[1];
    const x0=side>0?2.0:r2(-2.0-cw),x1=side>0?r2(2.0+cw):-2.0;
    cells.push({id:'cell'+i,axial:false,side,cz,x0,x1,z0:r2(cz-cd*.5),z1:r2(cz+cd*.5),w:cw,d:cd});
   }
   const bx0=r2(-cw*.5),bx1=r2(cw*.5);
   cells.push({id:'cell'+nSide,axial:true,side:chir,cz:r2((backZ0+backZ1)*.5),x0:bx0,x1:bx1,z0:backZ0,z1:backZ1,w:cw,d:cd});
   const carvedRooms=[
    {id:'vest',kind:'antechamber',y:0,h:2.7,rise:.5,bounds:[-2.8,2.8,-6.2,-2.0]}
   ];
   for(let i=0;i<cells.length;i++){
    const c=cells[i];
    carvedRooms.push({id:c.id,kind:'cell',y:0,h:2.3,rise:.45,bounds:[c.x0,c.x1,c.z0,c.z1]});
   }
   const F={
    kind,mode:'carved',originFront:true,chir,storeys:1,rock:'tuff',finish:'hewn',
    mass:{x0:-massHalfW,x1:massHalfW,z0:massBackZ,z1:0,y0:-.5,y1:massH,cap:1.1},
    spineEndZ:r2(backZ1-.65),backCellId:'cell'+nSide,
    nCells,cells,carvedRooms,
    dovecoteCols:irng(seed,'dvc',5,8),dovecoteRows:irng(seed,'dvr',2,3),
    doorW:1.80,doorH:2.75,
    totalH:r2(massH+1.1)
   };
   return{lot:{w:r2(massHalfW*2+2.0),d:r2(-massBackZ+2.4)},frame:F};
  }

  if(wealth==='middle'){
   const sunkenRear=kind==='sunken_hearth_house';
   const bw=r2(rng(seed,'bw',3.80,4.30));
   const kw=r2(rng(seed,'kw',3.80,4.30));
   const rearY=sunkenRear?-2.0:0;
   const rearZ0=sunkenRear?-17.6:-14.2,rearZ1=sunkenRear?-13.2:-10.0;
   const massHalfW=r2(rng(seed,'mhw',10.8,11.6));
   const massBackZ=r2((sunkenRear?-20.2:-17.0)-rng(seed,'mbz',0,1.2));
   const massH=r2(rng(seed,'mh',8.2,9.4));
   const carvedRooms=[
    {id:'living',kind:'living',y:0,h:2.9,rise:.6,bounds:[-3.4,3.4,-8.6,-2.2]},
    {id:'bed',kind:'bedroom',y:0,h:2.6,rise:.45,bounds:[r2(-4.6-bw),-4.6,-7.6,-3.2]},
    {id:'kitchen',kind:'kitchen',y:0,h:2.6,rise:.45,bounds:[4.6,r2(4.6+kw),-7.6,-3.2]},
    {id:'store',kind:'store',y:rearY,h:2.5,rise:.4,bounds:[-3.0,3.0,rearZ0,rearZ1]}
   ];
   const F={
    kind,mode:'carved',originFront:true,chir,storeys:1,rock:'tuff',finish:'plaster',
    sunkenRear,bw,kw,rearY,rearZ0,rearZ1,
    mass:{x0:-massHalfW,x1:massHalfW,z0:massBackZ,z1:0,y0:-.5,y1:massH,cap:1.2},
    carvedRooms,
    doorW:1.80,doorH:2.85,
    totalH:r2(massH+1.2)
   };
   return{lot:{w:r2(massHalfW*2+2.0),d:r2(-massBackZ+2.4)},frame:F};
  }

  /* rich carved: petra_column_estate or red_oxide_sanctuary (tuff OR prized polished oxidised basalt "red room") */
  const forcedRock=opt.rock==='basalt'||opt.rock==='tuff'?opt.rock:null;
  const rock=forcedRock||(kind==='red_oxide_sanctuary'?(u(seed,'rRock',6)<.72?'basalt':'tuff'):(u(seed,'rRock',6)<.35?'basalt':'tuff'));
  const sanctKind=u(seed,'sanct',19)<.5?'kiva':'shrine';
  const massHalfW=r2(rng(seed,'mhw',12.4,13.2)),massBackZ=r2(-30.4-rng(seed,'mbz',0,1.2));
  const massH=r2(rng(seed,'mh',10.0,11.0));
  const carvedRooms=[
   {id:'hall',kind:'hall',y:0,h:3.6,rise:kind==='red_oxide_sanctuary'?1.1:0,bounds:[-5.2,5.2,-11.4,-2.2]},
   {id:'court',kind:'court',y:0,h:3.2,rise:.5,bounds:[-4.4,4.4,-21.2,-13.2]},
   {id:'living',kind:'living',y:0,h:2.8,rise:.5,bounds:[-10.4,-6.4,-9.2,-4.4]},
   {id:'kitchen',kind:'kitchen',y:0,h:2.8,rise:.5,bounds:[6.4,10.4,-9.2,-4.4]},
   {id:'bed1',kind:'bedroom',y:0,h:2.8,rise:.5,bounds:[-9.8,-5.6,-19.6,-14.8]},
   {id:'bed2',kind:'bedroom',y:0,h:2.8,rise:.5,bounds:[5.6,9.8,-19.6,-14.8]},
   {id:'sanct',kind:sanctKind,y:0,h:2.8,rise:.9,bounds:[-3.0,3.0,-28.6,-22.6]}
  ];
  const F={
   kind,mode:'carved',originFront:true,chir,storeys:1,rock,finish:'polished',
   redRoom:rock==='basalt',
   sanctKind,
   skylight:{cx:0,cz:-17.2,r0:2.1,r1:2.4,y0:2.8,y1:r2(massH+1.8),doorY:r2(massH-1.2),doorR:3.5},
   columns:kind==='petra_column_estate'?[-5.6,-2.3,2.3,5.6]:[-4.6,4.6],
   mass:{x0:-massHalfW,x1:massHalfW,z0:massBackZ,z1:0,y0:-.5,y1:massH,cap:1.3},
   carvedRooms,
   doorW:2.20,doorH:3.25,
   totalH:r2(massH+1.3)
  };
  return{lot:{w:r2(massHalfW*2+2.0),d:r2(-massBackZ+2.4)},frame:F};
 }

 /* ---------------------------------------------------------------- styleOf & fill */
 function styleOf(seed,wealth,F){
  const S={mode:F.mode,rock:F.rock,chirality:F.chir>0?'right':'left'};
  S.pigment=pickW(seed,'pigment',[['cinnabar',4],['turquoise',4],['ochre',3],['alecap',3]]);
  S.pigment2=pickW(seed,'pigment2',[['turquoise',4],['ochre',4],['cinnabar',3]]);

  if(F.mode==='wooden'){
   S.styleMode='mode_wooden';
   S.roof=F.kind==='stilt_round_hut'?'conical_thatch':(F.kind==='oval_plank_thatch'?'oval_steep_thatch':'domed_loft_thatch');
   S.wall=F.kind==='stilt_round_hut'?(u(seed,'wWall',7)<.65?'wattle_daub_wall':'kipuka_plank_wall'):'kipuka_plank_wall';
   S.door=F.kind==='stilt_round_hut'?(u(seed,'wDoor',8)<.55?'ribbed_round_door':'hide_curtain_door'):
    (F.kind==='twin_drum_wood_house'?'ribbed_round_door':(u(seed,'wDoor',8)<.6?'plank_leaf_door':'ribbed_round_door'));
   S.lintel=wealth==='middle'?'spirit_carved_lintel':'timber_beam_lintel';
   S.yard=u(seed,'wYard',9)<.55?'drying_trays_and_olla':'olla_and_basket';
   return S;
  }

  if(F.mode==='constructed'){
   S.styleMode='mode_constructed';
   S.roof=F.kind==='single_corbel_dome'?'corbel_smoke_dome':
    (F.kind==='dome_cluster_court'?'cluster_corbel_domes':
    (F.kind==='ziggurat_terrace_house'?'ziggurat_merlon_terrace':'jali_lantern_terrace'));
   S.wall=F.kind==='jali_sanctuary_manor'?'jali_screen_ashlar':(F.rock==='basalt'?'basalt_ashlar_wall':'tuff_ashlar_wall');
   S.door=wealth==='poor'?(u(seed,'bDoor',8)<.5?'hide_curtain_door':'plank_leaf_door'):
    (wealth==='middle'?'yard_stepped_gate':'plank_leaf_door');
   S.lintel=wealth==='rich'?(u(seed,'bFrieze',10)<.55?'spirit_relief_frieze':'glazed_beetle_frieze'):
    (wealth==='middle'?'pigment_band_frieze':'stepped_white_lintel');
   S.friezeKey=S.lintel==='glazed_beetle_frieze'?(u(seed,'gfz',11)<.5?'patGlazed':'patGlazedBeetle'):
    (u(seed,'sfz',11)<.55?'patFrieze':'patLabyrinth');
   S.yard=wealth==='rich'?'bench_and_olla':(u(seed,'bYard',9)<.5?'drying_trays_and_olla':'olla_and_basket');
   return S;
  }

  /* carved */
  S.styleMode='mode_carved';
  S.finish=F.finish;
  S.roof=wealth==='poor'?'cliff_dovecote_brow':(wealth==='middle'?'plastered_cliff_brow':'stepped_entablature');
  S.wall=wealth==='poor'?'hewn_tuff_face':(wealth==='middle'?'plaster_painted_face':(F.rock==='basalt'?'polished_oxide_face':'polished_tuff_face'));
  S.door=F.kind==='mushroom_hood_gallery'?'mushroom_hood_portal':
   (wealth==='rich'?'petra_column_portal':'cappadocia_arch_portal');
  S.lintel=wealth==='rich'?(u(seed,'cFrieze',10)<.5?'spirit_relief_frieze':'glazed_beetle_frieze'):'pigment_band_frieze';
  S.friezeKey=S.lintel==='glazed_beetle_frieze'?'patGlazed':(u(seed,'cfz',11)<.5?'patFriezeB':'patLabyrinth');
  S.yard=wealth==='rich'?'glow_basin_pair':(wealth==='middle'?'bench_and_olla':'drying_trays_and_olla');
  return S;
 }

 function fill(seed,wealth,F,S){
  void seed;void wealth;
  return{
   style_mode:S.styleMode,
   rock:F.rock,
   'F.roof':S.roof,
   wall:S.wall,
   door:S.door,
   lintel:S.lintel,
   yard:S.yard
  };
 }

 function needOf(H){
  const F=H.frame;
  return{w:H.lot.w,d:H.lot.d,front:F.originFront?1.8:1.2,originFront:!!F.originFront};
 }

 function extraTris(H){
  const F=H.frame;
  if(F.mode==='carved')return F.carvedRooms.length*950+1800;
  if(F.kind==='dome_cluster_court')return F.domes.length*820+480;
  if(F.kind==='twin_drum_wood_house')return 1150;
  return 450;
 }

 /* ---------------------------------------------------------------- interior(H) -> KratorInteriors + KCAVERN item */
 function normItem(it){
  if(!it.bodies)it.bodies=[];
  if(!it.rooms)it.rooms=[];
  if(it.units==null)it.units=1;
  return it;
 }
 function interior(H){
  return normItem(interiorRaw(H));
 }
 function interiorRaw(H){
  const F=H.frame,wealth=H.wealth;
  const wNum=wealth==='poor'?.22:(wealth==='middle'?.52:.86);
  const ikey='zj_mod_'+F.mode+'_'+wealth+'@'+H.seed;

  /* 1. WOODEN */
  if(F.mode==='wooden'){
   if(F.kind==='stilt_round_hut'){
    const rIn=r3(F.r-.14);
    const poly=flatPoly(rIn,rIn,12,0,F.cz);
    const frontZ=r3(F.cz+rIn*Math.cos(Math.PI/12));
    return{
     key:ikey,name:'Modular kipuka stilt hut',set:'zeijani',culture:'zeijani',
     wealth:wNum,types:['dwelling-single'],residence:true,lot:[H.lot.w,H.lot.d],
     rooms:[{id:'hut',kind:'cottage',poly,y:F.stiltH,h:r2(F.wallH+.25),doors:[{at:[0,frontZ],w:.88,swing:'none'}]}],
     routeFrom:[0,r2(F.cz+F.r+1.8)],
     route:[['porch steps',0,r2(F.cz+F.r+.25)],['inside hut',0,F.cz],['hearth side',0,r2(F.cz-rIn*.45)],['out',0,r2(F.cz+F.r+1.5)]]
    };
   }

   if(F.kind==='oval_plank_thatch'){
    if(F.planned){
     const poly=flatPoly(F.rx,F.rz,12,0,F.cz);
     const frontZ=r3(F.cz+F.rz*Math.cos(Math.PI/12));
     return{
      key:ikey,name:'Modular oval kipuka house',set:'zeijani',culture:'zeijani',
      wealth:wNum,types:['dwelling-single'],residence:true,lot:[H.lot.w,H.lot.d],
      bodies:[{id:'house',poly,y:F.baseY,levels:[{h:F.wallH}],wall:.28,roof:'flat',door:1.2,
       doors:[{at:[0,frontZ],w:1.0}],program:['living','bedroom']}],
      route:'planned'
     };
    }
    const rxIn=r3(F.rx-.15),rzIn=r3(F.rz-.15);
    const poly=flatPoly(rxIn,rzIn,12,0,F.cz);
    const frontZ=r3(F.cz+rzIn*Math.cos(Math.PI/12));
    return{
     key:ikey,name:'Modular oval plank hut',set:'zeijani',culture:'zeijani',
     wealth:wNum,types:['dwelling-single'],residence:true,lot:[H.lot.w,H.lot.d],
     rooms:[{id:'hut',kind:'cottage',poly,y:F.baseY,h:r2(F.wallH+.2),doors:[{at:[0,frontZ],w:.92,swing:'none'}]}],
     routeFrom:[0,r2(F.cz+F.rz+F.porchD+1.4)],
     route:[['porch',0,r2(F.cz+F.rz+.5)],['inside',0,F.cz],['back',0,r2(F.cz-rzIn*.45)],['out',0,r2(F.cz+F.rz+F.porchD+1.2)]]
    };
   }

   /* twin_drum_wood_house */
   const D1=F.drum1,D2=F.drum2;
   const r1In=r3(D1.r-.16),r2In=r3(D2.r-.16);
   const p1=flatPoly(r1In,r1In,12,D1.cx,D1.cz);
   const p2=flatPoly(r2In,r2In,12,D2.cx,D2.cz);
   const frontZ1=r3(D1.cz+r1In*Math.cos(Math.PI/12));
   const dx=D2.cx-D1.cx,dz=D2.cz-D1.cz,L=Math.hypot(dx,dz);
   const ux=dx/L,uz=dz/L;
   const j1=[r3(D1.cx+ux*r1In*Math.cos(Math.PI/12)),r3(D1.cz+uz*r1In*Math.cos(Math.PI/12))];
   const j2=[r3(D2.cx-ux*r2In*Math.cos(Math.PI/12)),r3(D2.cz-uz*r2In*Math.cos(Math.PI/12))];
   return{
    key:ikey,name:'Modular twin-drum kipuka house',set:'zeijani',culture:'zeijani',
    wealth:wNum,types:['dwelling-single'],residence:true,lot:[H.lot.w,H.lot.d],
    rooms:[
     {id:'living',kind:'living',poly:p1,y:F.baseY,h:D1.wallH,
      doors:[{at:[D1.cx,frontZ1],w:1.0,swing:'none'},{id:'link',at:j1,w:1.0,to:'.bedroom',swing:'none'}]},
     {id:'bedroom',kind:'bedroom',poly:p2,y:F.baseY,h:D2.wallH,
      doors:[{id:'link',at:j2,w:1.0,to:'.living',swing:'none'}]}
    ],
    routeFrom:[D1.cx,r2(D1.cz+D1.r+1.8)],
    route:[['front step',D1.cx,r2(D1.cz+D1.r+.2)],['living drum',D1.cx,D1.cz],
     ['throat',r2((D1.cx+D2.cx)*.5),r2((D1.cz+D2.cz)*.5)],['sleeping drum',D2.cx,D2.cz],
     ['back to living',D1.cx,D1.cz],['out',D1.cx,r2(D1.cz+D1.r+1.5)]]
   };
  }

  /* 2. CONSTRUCTED */
  if(F.mode==='constructed'){
   if(F.kind==='single_corbel_dome'){
    const rIn=r3(F.r-.12);
    const poly=flatPoly(rIn,rIn,12,0,0);
    const frontZ=r3(rIn*Math.cos(Math.PI/12));
    return{
     key:ikey,name:'Modular corbelled dome hut',set:'zeijani',culture:'zeijani',
     wealth:wNum,types:['dwelling-single'],residence:true,lot:[H.lot.w,H.lot.d],
     rooms:[{id:'home',kind:'cottage',poly,y:.15,h:2.25,doors:[{at:[0,frontZ],w:.90,swing:'none'}]}],
     routeFrom:[0,r2(F.r+2.0)],
     route:[['doorway',0,r2(F.r+.1)],['inside dome',0,0],['back wall',0,r2(-rIn*.5)],['out',0,r2(F.r+1.6)]]
    };
   }

   if(F.kind==='dome_cluster_court'){
    const Y=F.yard;
    const yx0=r3(-Y.w*.5),yx1=r3(Y.w*.5),yz0=r3(Y.cz-Y.d*.5),yz1=r3(Y.cz+Y.d*.5);
    const yardDoors=[{at:[0,yz1],w:1.2,swing:'none'}];
    const rooms=[];
    const route=[['the gate',0,yz1],['the yard',0,Y.cz]];
    for(let i=0;i<F.domes.length;i++){
     const d=F.domes[i],rIn=r3(d.r-.12);
     const poly=flatPoly(rIn,rIn,12,d.cx,d.cz);
     const dx=Math.cos(d.da),dz=Math.sin(d.da);
     const rc=rIn*Math.cos(Math.PI/12);
     const dAt=[r3(d.cx+dx*rc),r3(d.cz+dz*rc)];
     const yAt=[
      r3(Math.abs(dx)>.5?(dx>0?yx0:yx1):d.cx),
      r3(Math.abs(dz)>.5?(dz>0?yz0:yz1):d.cz)
     ];
     const pre=[r2(yAt[0]+dx*1.15),r2(yAt[1]+dz*1.15)];
     yardDoors.push({id:'d_'+d.id,at:yAt,w:1.05,to:'.'+d.id,swing:'none'});
     rooms.push({
      id:d.id,kind:d.kind,poly,y:.15,h:2.35,
      doors:[{id:'d_'+d.id,at:dAt,w:1.05,to:'.yard',swing:'none'}]
     });
     route.push(
      ['before '+d.id,pre[0],pre[1]],
      ['into '+d.id,d.cx,d.cz],
      ['out of '+d.id,pre[0],pre[1]],
      ['yard from '+d.id,0,Y.cz]
     );
    }
    route.push(['out',0,r2(yz1+1.8)]);
    rooms.unshift({id:'yard',kind:'court',poly:rrect(yx0,yx1,yz0,yz1),y:.02,h:Y.wallH,doors:yardDoors});
    return{
     key:ikey,name:'Modular dome-cluster court',set:'zeijani',culture:'zeijani',
     wealth:wNum,types:['dwelling-single'],residence:true,lot:[H.lot.w,H.lot.d],
     rooms,
     routeFrom:[0,r2(yz1+2.2)],
     route
    };
   }

   /* ziggurat_terrace_house & jali_sanctuary_manor */
   const M=F.main;
   const groundProg=F.kind==='jali_sanctuary_manor'?['hall','kitchen','shrine']:['hall','kitchen','store'];
   return{
    key:ikey,name:'Modular two-storey Zeijani ashlar house',set:'zeijani',culture:'zeijani',
    wealth:wNum,types:['dwelling-single'],residence:true,lot:[H.lot.w,H.lot.d],
    bodies:[{
     id:'house',poly:rect(M.w,M.d,M.cx,M.cz),y:F.plinth,
     levels:[{h:M.levels[0]},{h:M.levels[1]}],wall:.45,roof:'flat',door:1.25,
     doors:[{at:[0,r3(M.d*.5)],w:F.doorW}],
     program:[groundProg,['living','bedroom','bedroom']]
    }],
    route:'planned'
   };
  }

  /* 3. CARVED (KCAVERN void plan + KratorInteriors carved rooms + fixtures + route) */
  const M=F.mass;
  const voids=[
   {kind:'mass',id:'rock',poly:rrect(M.x0,M.x1,M.z0,M.z1),y0:M.y0,y1:M.y1,cap:M.cap,rock:F.rock,finish:'raw'}
  ];
  const rooms=[];

  if(wealth==='poor'){
   voids.push(
    {kind:'door',id:'portal',c:[0,0],y:0,r:2.1,h:3.1},
    {kind:'stair',id:'way-in',joins:['vest'],a:[0,0,1.2],b:[0,0,-2.6],w:1.8,h:2.6},
    {kind:'stair',id:'spine',joins:['vest',F.backCellId],a:[0,0,-5.6],b:[0,0,F.spineEndZ],w:2.0,h:2.6}
   );
   rooms.push({
    id:'vest',kind:'antechamber',carved:true,poly:rrect(-2.8,2.8,-6.2,-2.0),round:.4,
    y:0,h:2.7,ceil:'vault',rise:.5,finish:'hewn',rock:'tuff',
    doors:[{at:[0,-2.0],w:1.6,swing:'none'},{at:[0,-6.2],w:1.6,swing:'none'}]
   });
   const route=[['portal',0,.5],['vestibule',0,-4.0]];
   for(let i=0;i<F.cells.length;i++){
    const c=F.cells[i];
    if(c.axial){
     rooms.push({
      id:c.id,kind:'cell',carved:true,poly:rrect(c.x0,c.x1,c.z0,c.z1),round:.4,
      y:0,h:2.3,ceil:'vault',rise:.45,finish:'hewn',rock:'tuff',
      doors:[{at:[0,c.z1],w:1.4,swing:'none'}],
      fixtures:[
       fx('bed','bedshelf',c.side>0?c.x1-.45:c.x0+.45,c.cz,.80,1.90,{bed:1,h:.45}),
       fx('hearth','hearth',-c.side*.35,c.z0+.32,.70,.50,{h:.90})
      ]
     });
     route.push(['into '+c.id,0,c.cz],['spine from '+c.id,0,r2(c.z1+1.2)]);
    }else{
     const dx=c.side>0?c.x0:c.x1;
     rooms.push({
      id:c.id,kind:'cell',carved:true,poly:rrect(c.x0,c.x1,c.z0,c.z1),round:.4,
      y:0,h:2.3,ceil:'vault',rise:.45,finish:'hewn',rock:'tuff',
      doors:[{at:[dx,c.cz],w:1.1,swing:'none'}],
      fixtures:[
       fx('bed','bedshelf',c.side>0?c.x1-.45:c.x0+.45,c.cz-.30,.80,1.90,{bed:1,h:.45}),
       fx('hearth','hearth',(c.x0+c.x1)*.5-c.side*.20,c.z0+.32,.70,.50,{h:.90})
      ]
     });
     voids.push({
      kind:'stair',id:c.id+'-door',joins:['spine',c.id],
      a:[c.side*.5,0,c.cz],b:[dx+c.side*.65,0,c.cz],w:1.1,h:2.05
     });
     route.push(['spine at '+c.id,0,c.cz],['into '+c.id,r2(c.side*3.05),c.cz],['back to spine '+c.id,0,c.cz]);
    }
   }
   route.push(['vestibule out',0,-4.0],['out',0,2.0]);
   return{
    key:ikey,name:'Modular Cappadocian rock gallery',set:'zeijani',culture:'zeijani',
    carved:true,wealth:wNum,types:[F.nCells>=3?'dwelling-multi':'dwelling-single'],units:F.nCells,residence:true,
    lot:[H.lot.w,H.lot.d],rooms,voids,routeFrom:[0,3],route
   };
  }

  if(wealth==='middle'){
   voids.push(
    {kind:'door',id:'portal',c:[0,0],y:0,r:2.1,h:3.1},
    {kind:'stair',id:'way-in',joins:['living'],a:[0,0,1.2],b:[0,0,-2.8],w:1.8,h:2.7},
    {kind:'stair',id:'bed-door',joins:['living','bed'],a:[-2.8,0,-5.4],b:[-5.25,0,-5.4],w:1.1,h:2.2},
    {kind:'stair',id:'kitchen-door',joins:['living','kitchen'],a:[2.8,0,-5.4],b:[5.25,0,-5.4],w:1.1,h:2.2},
    {kind:'stair',id:'store-door',joins:['living','store'],a:[0,0,-8.0],b:[0,F.rearY,r2(F.rearZ1-.6)],w:1.3,h:2.3}
   );
   rooms.push(
    {id:'living',kind:'living',carved:true,poly:rrect(-3.4,3.4,-8.6,-2.2),round:.5,
     y:0,h:2.9,ceil:'vault',rise:.6,finish:'plaster',rock:'tuff',
     doors:[{at:[0,-2.2],w:1.6,swing:'none'},{at:[-3.4,-5.4],w:1.1,swing:'none'},{at:[3.4,-5.4],w:1.1,swing:'none'},{at:[0,-8.6],w:1.3,swing:'none'}]},
    {id:'bed',kind:'bedroom',carved:true,poly:rrect(r2(-4.6-F.bw),-4.6,-7.6,-3.2),round:.45,
     y:0,h:2.6,ceil:'vault',rise:.45,finish:'plaster',rock:'tuff',
     doors:[{at:[-4.6,-5.4],w:1.1,swing:'none'}]},
    {id:'kitchen',kind:'kitchen',carved:true,poly:rrect(4.6,r2(4.6+F.kw),-7.6,-3.2),round:.45,
     y:0,h:2.6,ceil:'vault',rise:.45,finish:'hewn',rock:'tuff',
     doors:[{at:[4.6,-5.4],w:1.1,swing:'none'}],
     fixtures:[fx('hearth','hearth',4.6+F.kw-.40,-5.4,.60,1.40,{h:1.0})]},
    {id:'store',kind:'store',carved:true,poly:rrect(-3.0,3.0,F.rearZ0,F.rearZ1),round:.45,
     y:F.rearY,h:2.5,ceil:'vault',rise:.4,finish:'hewn',rock:'tuff',
     doors:[{at:[0,F.rearZ1],w:1.3,swing:'none'}]}
   );
   const route=[
    ['portal',0,.5],['living hall',0,-5.4],
    ['bedroom',-6.4,-5.4],['back to hall',0,-5.4],
    ['kitchen',6.2,-5.4],['back to hall',0,-5.4],
    ['rear store',0,r2((F.rearZ0+F.rearZ1)*.5)],['hall again',0,-5.4],['out',0,2.0]
   ];
   return{
    key:ikey,name:'Modular plastered rock house',set:'zeijani',culture:'zeijani',
    carved:true,wealth:wNum,types:['dwelling-single'],residence:true,
    lot:[H.lot.w,H.lot.d],rooms,voids,routeFrom:[0,3],route
   };
  }

  /* rich carved: Petra columned estate or prized red-oxide basalt sanctuary */
  const SK=F.skylight;
  voids.push(
   {kind:'door',id:'portal',c:[0,0],y:0,r:2.4,h:3.6},
   {kind:'stair',id:'way-in',joins:['hall'],a:[0,0,1.3],b:[0,0,-2.8],w:2.4,h:3.2},
   {kind:'stair',id:'court-door',joins:['hall','court'],a:[0,0,-10.8],b:[0,0,-13.8],w:1.8,h:2.9},
   {kind:'shaft',id:'light',joins:['court'],c:[SK.cx,SK.cz],y0:SK.y0,y1:SK.y1,r0:SK.r0,r1:SK.r1,rock:F.rock,finish:'polished'},
   {kind:'door',id:'sky',c:[SK.cx,SK.cz],y:SK.doorY,r:SK.doorR,h:4.0},
   {kind:'stair',id:'living-door',joins:['hall','living'],a:[-4.6,0,-6.8],b:[-7.0,0,-6.8],w:1.2,h:2.3},
   {kind:'stair',id:'kitchen-door',joins:['hall','kitchen'],a:[4.6,0,-6.8],b:[7.0,0,-6.8],w:1.2,h:2.3},
   {kind:'stair',id:'bed1-door',joins:['court','bed1'],a:[-3.8,0,-17.2],b:[-6.2,0,-17.2],w:1.2,h:2.3},
   {kind:'stair',id:'bed2-door',joins:['court','bed2'],a:[3.8,0,-17.2],b:[6.2,0,-17.2],w:1.2,h:2.3},
   {kind:'stair',id:'sanct-door',joins:['court','sanct'],a:[0,0,-20.6],b:[0,0,-23.3],w:1.4,h:2.4}
  );
  const hallPillars=[
   fx('p0','pillar',-2.8,-4.8,.75,.75,{h:3.6}),
   fx('p1','pillar',2.8,-4.8,.75,.75,{h:3.6}),
   fx('p2','pillar',-2.8,-8.8,.75,.75,{h:3.6}),
   fx('p3','pillar',2.8,-8.8,.75,.75,{h:3.6})
  ];
  const sanctFx=F.sanctKind==='kiva'?[
   fx('burner','incense-burner',-1.8,-25.6,.90,.90,{h:1.2}),
   fx('sipapu','sipapu',1.2,-26.2,.30,.30,{h:.02})
  ]:[];
  rooms.push(
   {id:'hall',kind:'hall',carved:true,poly:rrect(-5.2,5.2,-11.4,-2.2),round:.6,
    y:0,h:3.6,ceil:F.kind==='red_oxide_sanctuary'?'dome':'flat',rise:F.kind==='red_oxide_sanctuary'?1.1:0,
    finish:'polished',rock:F.rock,
    doors:[{at:[0,-2.2],w:2.2,swing:'none'},{at:[0,-11.4],w:1.8,swing:'none'},{at:[-5.2,-6.8],w:1.2,swing:'none'},{at:[5.2,-6.8],w:1.2,swing:'none'}],
    fixtures:hallPillars},
   {id:'court',kind:'court',carved:true,poly:rrect(-4.4,4.4,-21.2,-13.2),round:.7,
    y:0,h:3.2,ceil:'vault',rise:.5,finish:'plaster',rock:F.rock,
    doors:[{at:[0,-13.2],w:1.8,swing:'none'},{at:[0,-21.2],w:1.4,swing:'none'},{at:[-4.4,-17.2],w:1.2,swing:'none'},{at:[4.4,-17.2],w:1.2,swing:'none'}],
    fixtures:[fx('basin','pool',0,-17.2,1.8,1.8,{h:.45})]},
   {id:'living',kind:'living',carved:true,poly:rrect(-10.4,-6.4,-9.2,-4.4),round:.45,
    y:0,h:2.8,ceil:'vault',rise:.5,finish:'polished',rock:F.rock,doors:[{at:[-6.4,-6.8],w:1.2,swing:'none'}]},
   {id:'kitchen',kind:'kitchen',carved:true,poly:rrect(6.4,10.4,-9.2,-4.4),round:.45,
    y:0,h:2.8,ceil:'vault',rise:.5,finish:'hewn',rock:F.rock,doors:[{at:[6.4,-6.8],w:1.2,swing:'none'}],
    fixtures:[fx('hearth','hearth',9.95,-6.8,.60,1.40,{h:1.0})]},
   {id:'bed1',kind:'bedroom',carved:true,poly:rrect(-9.8,-5.6,-19.6,-14.8),round:.45,
    y:0,h:2.8,ceil:'vault',rise:.5,finish:'polished',rock:F.rock,doors:[{at:[-5.6,-17.2],w:1.2,swing:'none'}]},
   {id:'bed2',kind:'bedroom',carved:true,poly:rrect(5.6,9.8,-19.6,-14.8),round:.45,
    y:0,h:2.8,ceil:'vault',rise:.5,finish:'polished',rock:F.rock,doors:[{at:[5.6,-17.2],w:1.2,swing:'none'}]},
   {id:'sanct',kind:F.sanctKind,carved:true,poly:deePoly(3.0,2.4,16,0,-25.6),
    y:0,h:2.8,ceil:'dome',rise:.9,finish:'polished',rock:F.rock,doors:[{at:[0,-22.6],w:1.4,swing:'none'}],
    fixtures:sanctFx}
  );
  const route=[
   ['portal',0,.5],['reception hall',0,-6.8],
   ['living room',-8.2,-6.8],['hall from living',0,-6.8],
   ['kitchen',8.2,-6.8],['hall from kitchen',0,-6.8],
   ['court north',0,-14.4],['east of basin',2.4,-17.2],['east bedroom',7.5,-17.2],['court east',2.4,-17.2],
   ['court south',0,-20.0],['sanctuary',0,-25.0],['court south again',0,-20.0],
   ['west of basin',-2.4,-17.2],['west bedroom',-7.5,-17.2],['court west',-2.4,-17.2],
   ['court north again',0,-14.4],['reception hall out',0,-6.8],['out',0,2.0]
  ];
  return{
   key:ikey,name:F.redRoom?'Modular polished red-oxide basalt estate':'Modular Petra-style tuff estate',
   set:'zeijani',culture:'zeijani',carved:true,wealth:wNum,types:['dwelling-single'],residence:true,
   lot:[H.lot.w,H.lot.d],rooms,voids,routeFrom:[0,3],route
  };
 }

 /* ---------------------------------------------------------------- canon rules */
 const RULES={
  'style-mode-and-wealth':H=>{
   const F=H.frame,bad=[];
   const mp=PARTS[H.slots.style_mode];
   if(!mp)return['unknown style_mode '+H.slots.style_mode];
   if(mp.mode!==F.mode)bad.push('slot style_mode '+mp.mode+' != frame.mode '+F.mode);
   if(F.mode==='wooden'&&H.wealth==='rich')bad.push('wooden kipuka mode restricted to poor and middle wealth');
   for(const k in H.slots){
    const P=PARTS[H.slots[k]];
    if(!P)bad.push(k+': unknown part '+H.slots[k]);
    else{
     if(P.wealth.indexOf(H.wealth)<0)bad.push(k+': '+H.slots[k]+' disallowed on '+H.wealth);
     if(P.mode&&P.mode!==F.mode)bad.push(k+': '+H.slots[k]+' mode '+P.mode+' != '+F.mode);
    }
   }
   return bad;
  },
  'rock-and-finish-coherence':H=>{
   const F=H.frame,rk=H.slots.rock,bad=[];
   if(F.mode==='wooden'&&rk!=='kipuka_timber')bad.push('wooden house must use kipuka_timber, got '+rk);
   if(F.mode!=='wooden'&&rk!=='tuff'&&rk!=='basalt')bad.push(F.mode+' house must use tuff or basalt, got '+rk);
   if(F.mode==='carved'&&H.wealth!=='rich'&&rk!=='tuff')bad.push('poor/middle carved galleries cut soft tuff, got '+rk);
   if(H.slots.wall==='polished_oxide_face'&&rk!=='basalt')bad.push('polished_oxide_face requires oxidised basalt rock');
   return bad;
  },
  'carved-cavern-rock-safety':H=>{
   const F=H.frame;
   if(F.mode!=='carved')return[];
   const bad=checkCarvedSafety(F);
   const it=H.interior;
   if(!it||!it.carved||!Array.isArray(it.voids))bad.push('carved house lacks carved KCAVERN void plan');
   else{
    const hasPortal=it.voids.some(v=>v.kind==='door'&&v.id==='portal');
    if(!hasPortal)bad.push('carved house lacks portal door opening');
    const shaft=it.voids.find(v=>v.kind==='shaft');
    if(shaft){
     const sky=it.voids.find(v=>v.kind==='door'&&v.id==='sky');
     if(!sky)bad.push('skylight shaft lacks top sky door opening');
    }
   }
   return bad;
  },
  'interior-and-route-present':H=>{
   const it=H.interior,bad=[];
   if(!it||!it.key)return['missing H.interior'];
   if(!it.route)bad.push('missing interior walkable route');
   if(H.frame.kind==='dome_cluster_court'&&(H.frame.domes.length<2||H.frame.domes.length>4)){
    bad.push('dome_cluster_court dome count '+H.frame.domes.length+' outside [2, 4]');
   }
   return bad;
  },
  'triangle-cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' > cap '+CAP[H.wealth]]:[]
 };

 const BASE=KMH.create({
  name:'ZJMOD',
  idPrefix:'zjmod-',
  kitId:'zeijani',
  defaultWealth:'middle',
  lockedSlots:LOCKED_SLOTS,
  graftSlots:GRAFT_SLOTS,
  parts:PARTS,
  wealth:WEALTH_MENU,
  cap:CAP,
  frameTris:FRAME_TRIS,
  frameOf,
  styleOf,
  fill,
  needOf,
  extraTris,
  interior,
  rules:RULES,
  signature:H=>{
   const F=H.frame,S=H.style;
   const sk=Object.keys(H.slots).sort().map(k=>k+'='+H.slots[k]).join(',');
   const gk=H.grafts?Object.keys(H.grafts).sort():[];
   const gStr=gk.length?'~'+gk.map(k=>k+'='+H.grafts[k]).join(','):'';
   return[H.wealth,F.mode,F.kind,F.rock,S.chirality,S.pigment,H.lot.w+'x'+H.lot.d+'x'+F.totalH,sk].join('|')+gStr;
  }
 });

 BASE.STYLES=STYLES;
 BASE.WEALTHS=WEALTHS;
 BASE.MODE_FRAMES=MODE_FRAMES;
 return BASE;
})();
if(typeof module!=='undefined')module.exports=ZJMOD;
