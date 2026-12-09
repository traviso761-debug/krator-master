/* ================================================================= SHUMARI: modular houses, the record (PLAN-MODULAR-HOUSES.md)
   [G data]: plain records and pure functions on core/modhouse (KMODHOUSE.create); no three.js, no DOM, no || numeric defaults.
   Covers:
     1. Mandatory grammatical castes:
        - 'cadet'  (-ko / upland herders & probationers: basalt_cell, ishigaki_split, gedu_cadet_hall)
        - 'hearth' (-ra commons: hearth_townhouse, gorge_cantilever, artisan_ell_court, sabil_corner_house)
        - 'sword'  (-su elite, STRICTLY GIANT-CLEARED across all seeds: domed_qa_a_villa, twin_qubba_compound,
                    mamluk_bayt_court, kars_tower_house; doorH >= 4.4 m, vaultH >= 5.2 m, compound dual-scale KWALK stair)
     2. Regional climate & cultural mode (o.place):
        - 'highland' (default Shumar plateau Dsb): snow-load blade-shurafat or lime parapets, wind-slit/jali lancets,
          crimson-lacquered winter mashrabiya bays, right-handed (+1) spiral or star-carved Mamluk qubba domes.
        - 'doriyan' | 'south_dalab' (assimilated lowland Doriyan & southern Dalab borderlands): overhanging timber-and-tile
          eaves replacing snow parapets, wider travertine/plaster arcaded loggias, mirror-handed (-1) Doriyan mourning
          qubba domes when domed, and opt-in Dalab accents (dalab:biolum_coldlamp, dalab:hedgerow_planter) via detailMix.
     3. Socketed masonry, domes, shoulders, portals & guardrails:
        - Masonry: basalt_rubble, kars_quoins, ablaq_two, ablaq_crimson (+ Sumaru-kattu epigraphic frieze on sword).
        - Locked architectural slots: ['frame', 'caste', 'F.roof', 'dome', 'portal'].
        - Opt-in accent graft slots: G.light (fixture_light -> dalab), G.yard (yard_dress -> dalab). */
const SMMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 if(typeof KMH.PRESET_POLICIES==='undefined'&&typeof require==='function'){
  require('../../../core/modhouse/20-modhouse-donors.js');
 }
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const GIANT_DOOR=4.4;
 const GIANT_MIN_DOOR=4.2;
 const GIANT_VAULT=5.2;
 const GIANT_MIN_VAULT=5.0;
 const HUMAN_DOOR=2.25;
 const HUMAN_MAX_DOOR=3.0;
 const STAIR_MIN_W=2.4;

 const CASTES=['cadet','hearth','sword'];
 const PLACES=['highland','doriyan','south_dalab'];
 const WEALTH_TO_CASTE={poor:'cadet',middle:'hearth',rich:'sword',cadet:'cadet',hearth:'hearth',sword:'sword'};
 const CASTE_TO_WEALTH={cadet:'poor',hearth:'middle',sword:'rich'};

 const ALL=['cadet','hearth','sword'],HS=['hearth','sword'],SW=['sword'];

 function normPlace(p){
  if(p==null)return'highland';
  const s=String(p).toLowerCase();
  if(s==='doriyan'||s==='south_dalab'||s==='south-dalab')return s==='south-dalab'?'south_dalab':s;
  return'highland';
 }
 function isLowland(place){return place==='doriyan'||place==='south_dalab';}

 const PARTS={
  /* masonry modes */
  basalt_rubble:            {slot:'masonry',wealth:['cadet','hearth'],tris:180,name:'dark highland basalt rubble & lime mortar'},
  kars_quoins:              {slot:'masonry',wealth:ALL,tris:260,name:'dressed black basalt ashlar with pale travertine quoins'},
  ablaq_two:                {slot:'masonry',wealth:HS,tris:340,name:'two-tone basalt & highland travertine ablaq'},
  ablaq_crimson:            {slot:'masonry',wealth:SW,tris:420,kattu:true,name:'three-tone ablaq with crimson ironstone & Sumaru-kattu frieze'},

  /* roofs & parapets (locked slot F.roof) */
  lime_parapet:             {slot:'F.roof',wealth:['cadet'],tris:160,highland:true,name:'pargeted basalt snow-curb parapet'},
  blade_shurafat:           {slot:'F.roof',wealth:ALL,tris:520,highland:true,name:'flat snow-load roof with Mamluk blade-shurafat merlons'},
  doriyan_tile_eave:        {slot:'F.roof',wealth:ALL,tris:460,lowland:true,name:'overhanging timber-corbelled slate-and-tile lowland eaves'},

  /* domes (locked slot dome) */
  dome_none:                {slot:'dome',wealth:ALL,tris:0,domes:0,name:'flat / eave roof without dome'},
  qubba_spiral_pos:         {slot:'dome',wealth:HS,tris:1650,domes:1,style:'spiral',hand:1,name:'right-handed (+1) spiral-gadrooned Mamluk qubba'},
  qubba_spiral_neg:         {slot:'dome',wealth:HS,tris:1650,domes:1,style:'spiral',hand:-1,doriyanOnly:true,name:'mirror-handed (-1) Doriyan mourning spiral qubba'},
  qubba_carved:             {slot:'dome',wealth:HS,tris:1520,domes:1,style:'carved',hand:0,name:'star-and-lozenge carved relief Mamluk qubba'},
  twin_qubba_spiral_pos:    {slot:'dome',wealth:SW,tris:3100,domes:2,style:'spiral',hand:1,name:'paired right-handed (+1) spiral Mamluk qubbas'},
  twin_qubba_spiral_neg:    {slot:'dome',wealth:SW,tris:3100,domes:2,style:'spiral',hand:-1,doriyanOnly:true,name:'paired mirror-handed (-1) Doriyan spiral qubbas'},
  twin_qubba_carved:        {slot:'dome',wealth:SW,tris:2900,domes:2,style:'carved',hand:0,name:'paired star-carved Mamluk qubbas'},

  /* dome transition shoulders & drum lights */
  shoulder_none:            {slot:'shoulder',wealth:ALL,tris:0,name:'no dome transition'},
  turkish_tri:              {slot:'shoulder',wealth:HS,tris:480,shoulder:true,name:'stepped prismatic Turkish-triangle dome shoulders'},
  muqarnas_tier:            {slot:'shoulder',wealth:HS,tris:620,shoulder:true,name:'tiered stalactite muqarnas corbelled dome shoulders'},
  drum_none:                {slot:'drumLights',wealth:ALL,tris:0,name:'no drum clerestory'},
  qamariyya_1over2:         {slot:'drumLights',wealth:HS,tris:380,qamariyya:true,name:'1-over-2 qamariyya bullseye triplets over arched lancets'},

  /* entrance portals (locked slot portal) */
  basalt_lintel_door:       {slot:'portal',wealth:['cadet','hearth'],tris:180,giant:false,name:'dressed basalt & timber human lintel doorway'},
  ablaq_arch_door:          {slot:'portal',wealth:['cadet','hearth'],tris:280,giant:false,name:'joggled ablaq voussoir human doorway'},
  doriyan_arcade_door:      {slot:'portal',wealth:['cadet','hearth'],tris:310,giant:false,lowland:true,name:'travertine arched lowland doorway with timber hood'},
  gedu_basalt_portal:       {slot:'portal',wealth:['cadet'],tris:460,giant:true,name:'monumental basalt & ablaq Gedu-ko Giant initiate portal'},
  giant_pishtaq:            {slot:'portal',wealth:SW,tris:1280,giant:true,pishtaq:true,name:'soaring recessed Mamluk pishtaq portal (>= 4.4 m)'},
  kattu_pishtaq:            {slot:'portal',wealth:SW,tris:1420,giant:true,pishtaq:true,kattu:true,name:'soaring Mamluk pishtaq with Sumaru-kattu epigraphic frieze'},

  /* windows & winter galleries / lowland loggias */
  slit_lancet:              {slot:'window',wealth:ALL,tris:110,highland:true,name:'barred subarctic wind-slit lancet'},
  jali_arch_win:            {slot:'window',wealth:ALL,tris:210,name:'joggled ablaq window with pierced stone jali screen'},
  qamariyya_triplet:        {slot:'window',wealth:HS,tris:340,qamariyya:true,name:'triplet lancets crowned by 1-over-2 qamariyya oculi'},
  doriyan_wide_arch:        {slot:'window',wealth:ALL,tris:260,lowland:true,name:'wide travertine arched lowland window with cedar shutters'},

  gallery_none:             {slot:'gallery',wealth:ALL,tris:0,name:'flush masonry wall'},
  crimson_mashrabiya:       {slot:'gallery',wealth:HS,tris:640,highland:true,name:'cantilevered crimson-lacquered mashrabiya winter bay'},
  crimson_kuttab:           {slot:'gallery',wealth:HS,tris:720,highland:true,name:'open upper crimson-lacquered kuttab recitation loggia'},
  doriyan_travertine_loggia:{slot:'gallery',wealth:ALL,tris:680,lowland:true,name:'travertine & plaster arcaded lowland loggia'},

  /* thermal-mass chimneys, snowmelt fountains & culture-neutral sockets */
  oct_basalt_stack:         {slot:'chimney',wealth:ALL,tris:220,stove:true,name:'octagonal dark-basalt mass-stove chimney with shurafat cap'},
  twin_basalt_stack:        {slot:'chimney',wealth:HS,tris:420,stove:true,name:'paired octagonal basalt mass-stove chimneys'},

  fountain_none:            {slot:'fountain',wealth:ALL,tris:0,name:'no fountain niche'},
  corner_bronze_sabil:      {slot:'fountain',wealth:HS,tris:540,sabil:true,name:'chamfered street-corner cast-bronze sabil fountain'},
  court_snowmelt_basin:     {slot:'fountain',wealth:HS,tris:320,basin:true,name:'octagonal courtyard snowmelt cistern & fountain'},

  socket_none:              {slot:'socket',wealth:ALL,tris:0,name:'no exterior socket'},
  bronze_shield_pair:       {slot:'socket',wealth:ALL,tris:180,socketKind:'shield',name:'paired culture-neutral cast-bronze portal shield mounts'},
  regiment_banner_pair:     {slot:'socket',wealth:SW,tris:290,socketKind:'banner',name:'paired culture-neutral regimental banner sockets'}
 };

 const CASTE_MENU={
  cadet:{
   frame:[['basalt_cell',4],['ishigaki_split',4],['gedu_cadet_hall',3]],
   masonry:[['basalt_rubble',6],['kars_quoins',4]],
   window:[['slit_lancet',6],['jali_arch_win',3]],
   portal:[['basalt_lintel_door',6],['ablaq_arch_door',3]],
   socket:[['socket_none',6],['bronze_shield_pair',3]]
  },
  hearth:{
   frame:[['hearth_townhouse',4],['gorge_cantilever',3],['artisan_ell_court',3],['sabil_corner_house',3]],
   masonry:[['kars_quoins',5],['ablaq_two',5],['basalt_rubble',2]],
   window:[['jali_arch_win',5],['qamariyya_triplet',3],['slit_lancet',1]],
   portal:[['ablaq_arch_door',7],['basalt_lintel_door',2]],
   gallery:[['crimson_mashrabiya',6],['crimson_kuttab',2],['gallery_none',2]],
   shoulder:[['turkish_tri',6],['muqarnas_tier',3]],
   socket:[['socket_none',4],['bronze_shield_pair',5]]
  },
  sword:{
   frame:[['domed_qa_a_villa',4],['twin_qubba_compound',3],['mamluk_bayt_court',3],['kars_tower_house',3]],
   masonry:[['ablaq_crimson',5],['ablaq_two',4],['kars_quoins',2]],
   window:[['qamariyya_triplet',5],['jali_arch_win',4]],
   portal:[['kattu_pishtaq',6],['giant_pishtaq',4]],
   gallery:[['crimson_mashrabiya',6],['crimson_kuttab',3]],
   shoulder:[['muqarnas_tier',6],['turkish_tri',4]],
   socket:[['regiment_banner_pair',6],['bronze_shield_pair',4]]
  }
 };

 const CAP={cadet:65000,hearth:95000,sword:140000};
 const FRAME_TRIS={cadet:2600,hearth:4200,sword:6800};

 const LOCKED_SLOTS=['frame','caste','F.roof','dome','portal'];
 const GRAFT_SLOTS={
  'G.light':{
   category:'fixture_light',
   allowDonors:['dalab'],
   forbidTags:['imperial','futuristic','brutalist','colonial']
  },
  'G.yard':{
   category:'yard_dress',
   allowDonors:['dalab'],
   forbidTags:['imperial','futuristic','brutalist','salvage']
  }
 };

 function makeDomeSpec(seed,tag,cx,y,cz,span,place,preferStyle){
  const low=isLowland(place);
  const style=preferStyle||(u(seed,tag+':st',11)<.55?'spiral':'carved');
  const ratio=r2(rng(seed,tag+':rt',.76,.88));
  const h=r2(span*ratio);
  const hand=style==='spiral'?(low?-1:1):0;
  return{cx:r2(cx),y:r2(y),cz:r2(cz),span:r2(span),h,ratio,style,hand};
 }

 /* ---------------------------------------------------------------- procedural massing (frameOf) */
 function frameOf(seed,caste,kind0,o){
  const opt=o||{};
  const place=normPlace(opt.place);
  const low=isLowland(place);
  const allowed=CASTE_MENU[caste].frame.map(e=>e[0]);
  const forced=opt.frame!=null&&allowed.indexOf(String(opt.frame))>=0?String(opt.frame):null;
  const kind=forced||(allowed.indexOf(kind0)>=0?kind0:allowed[0]);
  const chir=u(seed,'chir',4)<.5?-1:1;

  /* ---- CADET (-ko) ---- */
  if(caste==='cadet'){
   if(kind==='gedu_cadet_hall'){
    const plinth=r2(rng(seed,'plinth',.72,.96));
    const mainW=r2(rng(seed,'mw',7.4,8.4)),mainD=r2(rng(seed,'md',8.0,9.0));
    const wallH=r2(rng(seed,'wh',5.35,5.75));
    const doorH=r2(rng(seed,'dh',4.42,4.58)),doorW=r2(rng(seed,'dw',2.35,2.50));
    const stairW=r2(rng(seed,'sw',2.55,2.85)),going=r2(rng(seed,'go',.32,.35));
    const cz=-0.65;
    const F={
     kind,caste,place,giant:true,chir,storeys:1,bays:3,
     plinth,batter:r2(Math.min(.40,plinth*.28)),
     main:{cx:0,cz,w:mainW,d:mainD,wallH,levels:[wallH]},
     wingL:null,wingR:null,court:null,turrets:false,sabil:null,
     doorH,doorW,vaultH:wallH,pishtaq:null,
     stair:{compound:true,w:stairW,going,humanRiser:r3(plinth/Math.max(4,Math.ceil(plinth/.19)*1))},
     domes:[]
    };
    return{lot:{w:r2(mainW+3.2),d:r2(mainD+3.8)},frame:F};
   }
   if(kind==='ishigaki_split'){
    const lowPlinth=r2(rng(seed,'lpl',.46,.62));
    const plinth=r2(rng(seed,'plinth',1.18,1.52));
    const mainW=r2(rng(seed,'mw',4.8,5.6)),mainD=r2(rng(seed,'md',5.8,6.6));
    const wallH=r2(rng(seed,'wh',3.05,3.30));
    const doorH=r2(rng(seed,'dh',2.12,2.24)),doorW=r2(rng(seed,'dw',1.20,1.28));
    const shedW=r2(rng(seed,'shw',2.8,3.3)),shedD=r2(rng(seed,'shd',3.0,3.6));
    const mainCx=r2(-chir*1.35),cz=-0.45;
    const F={
     kind,caste,place,giant:false,chir,storeys:1,bays:2,
     plinth,lowPlinth,batter:r2(Math.min(.42,plinth*.28)),
     main:{cx:mainCx,cz,w:mainW,d:mainD,wallH,levels:[wallH]},
     shed:{cx:r2(chir*1.85),cz:r2(cz-.85),w:shedW,d:shedD,y:lowPlinth,h:2.25},
     wingL:null,wingR:null,court:null,turrets:false,sabil:null,
     doorH,doorW,vaultH:wallH,pishtaq:null,
     stair:{compound:false,w:1.35,going:.30},
     domes:[]
    };
    return{lot:{w:r2(mainW+shedW+3.2),d:r2(mainD+3.6)},frame:F};
   }
   /* basalt_cell */
   const plinth=r2(rng(seed,'plinth',.42,.68));
   const mainW=r2(rng(seed,'mw',5.2,6.4)),mainD=r2(rng(seed,'md',5.8,6.8));
   const wallH=r2(rng(seed,'wh',3.00,3.28));
   const doorH=r2(rng(seed,'dh',2.12,2.24)),doorW=r2(rng(seed,'dw',1.22,1.30));
   const F={
    kind:'basalt_cell',caste,place,giant:false,chir,storeys:1,bays:irng(seed,'bays',2,3),
    plinth,batter:r2(Math.min(.36,plinth*.28)),
    main:{cx:0,cz:-0.45,w:mainW,d:mainD,wallH,levels:[wallH]},
    wingL:null,wingR:null,court:null,turrets:false,sabil:null,
    doorH,doorW,vaultH:wallH,pishtaq:null,
    stair:{compound:false,w:1.50,going:.30},
    domes:[]
   };
   return{lot:{w:r2(mainW+2.8),d:r2(mainD+3.2)},frame:F};
  }

  /* ---- HEARTH (-ra commons) ---- */
  if(caste==='hearth'){
   const doorH=r2(rng(seed,'dh',2.22,2.38)),doorW=r2(rng(seed,'dw',1.30,1.40));
   if(kind==='artisan_ell_court'){
    const plinth=r2(rng(seed,'plinth',.46,.68));
    const courtW=r2(rng(seed,'cw',10.8,12.0)),courtD=r2(rng(seed,'cd',10.8,12.0));
    const rearD=r2(rng(seed,'rd',5.6,6.2));
    const gH=r2(rng(seed,'gh',3.30,3.50)),uH=r2(rng(seed,'uh',3.02,3.20));
    const ellW=r2(rng(seed,'ew',4.4,5.0)),ellD=r2(rng(seed,'ed',4.6,5.2)),ellH=r2(rng(seed,'eh',3.10,3.30));
    const crafts=['copper_still','smith_forge','ash_cistern'];
    const craft=crafts[irng(seed,'craft',0,2)];
    const rearCz=r2(-courtD*.5+rearD*.5-.35);
    const ellCx=r2(chir*(courtW*.5-ellW*.5-.20)),ellCz=r2(rearCz+rearD*.5+ellD*.5+.15);
    const domes=[];
    if(low&&u(seed,'ellDome',19)<.55){
     const sp=r2(rng(seed,'edSp',3.2,3.7));
     domes.push(makeDomeSpec(seed,'d0',ellCx,plinth+ellH+1.85,ellCz,sp,place,'spiral'));
    }
    const F={
     kind,caste,place,giant:false,chir,storeys:2,bays:3,
     plinth,batter:r2(Math.min(.38,plinth*.28)),
     main:{cx:0,cz:rearCz,w:r2(courtW-.6),d:rearD,wallH:gH+uH,levels:[gH,uH]},
     wingL:chir<0?{cx:ellCx,cz:ellCz,w:ellW,d:ellD,wallH:ellH}:null,
     wingR:chir>0?{cx:ellCx,cz:ellCz,w:ellW,d:ellD,wallH:ellH}:null,
     court:{w:courtW,d:courtD,cz:-0.35,wallH:2.85,craft},
     turrets:false,sabil:null,
     doorH,doorW,vaultH:gH,pishtaq:null,
     stair:{compound:false,w:1.35,going:.30},
     domes
    };
    return{lot:{w:r2(courtW+2.2),d:r2(courtD+2.6)},frame:F};
   }

   if(kind==='sabil_corner_house'){
    const plinth=r2(rng(seed,'plinth',.54,.82));
    const mainW=r2(rng(seed,'mw',8.4,9.6)),mainD=r2(rng(seed,'md',8.4,9.4));
    const gH=r2(rng(seed,'gh',3.40,3.62)),uH=r2(rng(seed,'uh',3.10,3.30));
    const cz=-0.55;
    const domes=[];
    /* Doriyan sabil-kuttab corners often carry a mirror-handed (-1) mourning cupola; highland occasionally carries +1/carved */
    if(low||u(seed,'sabDome',17)<.55){
     const sp=r2(rng(seed,'sdSp',3.5,4.1));
     const dCx=r2(chir*(mainW*.5-sp*.5-.35)),dCz=r2(cz+mainD*.5-sp*.5-.35);
     const drumTop=r2(plinth+gH+uH+2.15);
     domes.push(makeDomeSpec(seed,'d0',dCx,drumTop,dCz,sp,place,low?'spiral':null));
    }
    const F={
     kind,caste,place,giant:false,chir,storeys:2,bays:3,
     plinth,batter:r2(Math.min(.40,plinth*.28)),
     main:{cx:0,cz,w:mainW,d:mainD,wallH:gH+uH,levels:[gH,uH]},
     wingL:null,wingR:null,court:null,turrets:false,
     sabil:{side:chir,w:2.05,h:2.38,kuttabH:uH},
     doorH,doorW,vaultH:gH,pishtaq:null,
     stair:{compound:false,w:1.65,going:.30},
     domes
    };
    return{lot:{w:r2(mainW+3.0),d:r2(mainD+3.4)},frame:F};
   }

   if(kind==='gorge_cantilever'){
    const storeys=u(seed,'st3',8)<.55?3:2;
    const plinth=r2(rng(seed,'plinth',1.05,1.40));
    const mainW=r2(rng(seed,'mw',6.8,7.8)),mainD=r2(rng(seed,'md',7.6,8.4));
    const gH=r2(rng(seed,'gh',3.20,3.40)),uH=r2(rng(seed,'uh',3.00,3.15));
    const levels=storeys===3?[gH,uH,r2(uH-.10)]:[gH,uH];
    const wallH=r2(levels.reduce((a,b)=>a+b,0));
    const F={
     kind,caste,place,giant:false,chir,storeys,bays:irng(seed,'bays',2,3),
     plinth,batter:r2(Math.min(.44,plinth*.30)),
     main:{cx:0,cz:-0.65,w:mainW,d:mainD,wallH,levels},
     cantilever:{span:r2(mainW*.76),proj:r2(rng(seed,'cproj',.92,1.12)),level:storeys-1},
     wingL:null,wingR:null,court:null,turrets:false,sabil:null,
     doorH,doorW,vaultH:gH,pishtaq:null,
     stair:{compound:false,w:1.80,going:.31},
     domes:[]
    };
    return{lot:{w:r2(mainW+2.8),d:r2(mainD+3.8)},frame:F};
   }

   /* hearth_townhouse: 2-3 storeys, 2-4 bays, variable aspect & bay width */
   const storeys=u(seed,'st3',9)<.38?3:2;
   const bays=irng(seed,'bays',2,4);
   const bayW=r2(rng(seed,'bayW',2.15,2.50));
   const mainW=r2(Math.max(6.8,Math.min(9.6,bays*bayW+1.2)));
   const mainD=r2(rng(seed,'md',7.4,8.6));
   const plinth=r2(rng(seed,'plinth',.52,.84));
   const gH=r2(rng(seed,'gh',3.35,3.58)),uH=r2(rng(seed,'uh',3.05,3.22));
   const levels=storeys===3?[gH,uH,r2(uH-.10)]:[gH,uH];
   const wallH=r2(levels.reduce((a,b)=>a+b,0));
   const domes=[];
   if(low&&u(seed,'thDome',23)<.45){
    const sp=r2(rng(seed,'thSp',3.4,4.0));
    domes.push(makeDomeSpec(seed,'d0',0,plinth+wallH+2.10,-0.55,sp,place,'spiral'));
   }
   const F={
    kind:'hearth_townhouse',caste,place,giant:false,chir,storeys,bays,bayW,
    plinth,batter:r2(Math.min(.38,plinth*.28)),
    main:{cx:0,cz:-0.55,w:mainW,d:mainD,wallH,levels},
    wingL:null,wingR:null,court:null,turrets:false,sabil:null,
    doorH,doorW,vaultH:gH,pishtaq:null,
    stair:{compound:false,w:1.65,going:.30},
    domes
   };
   return{lot:{w:r2(mainW+3.0),d:r2(mainD+3.4)},frame:F};
  }

  /* ---- SWORD (-su elite: STRICTLY GIANT-CLEARED across ALL seeds) ---- */
  const doorH=r2(rng(seed,'dh',GIANT_DOOR,4.62));
  const doorW=r2(rng(seed,'dw',2.42,2.60));
  const stairW=r2(rng(seed,'sw',2.70,3.15));
  const going=r2(rng(seed,'go',.33,.35));

  if(kind==='twin_qubba_compound'){
   const plinth=r2(rng(seed,'plinth',.92,1.15));
   const mainW=r2(rng(seed,'mw',14.4,15.8)),mainD=r2(rng(seed,'md',9.6,10.6));
   const wallH=r2(rng(seed,'wh',5.55,6.05));
   const cz=-0.85;
   const sp=r2(rng(seed,'dSp',4.2,4.8));
   const dOff=r2(mainW*.29);
   const drumTop=r2(plinth+wallH+2.65);
   const stMode=low?'spiral':(u(seed,'twSt',13)<.55?'spiral':'carved');
   const dL=makeDomeSpec(seed,'d0',-dOff,drumTop,cz,sp,place,stMode);
   const dR={cx:dOff,y:drumTop,cz,span:sp,h:dL.h,ratio:dL.ratio,style:dL.style,hand:dL.hand};
   const F={
    kind,caste,place,giant:true,chir,storeys:1,bays:5,
    plinth,batter:r2(Math.min(.42,plinth*.28)),
    main:{cx:0,cz,w:mainW,d:mainD,wallH,levels:[wallH]},
    wingL:null,wingR:null,court:null,turrets:false,sabil:null,
    doorH,doorW,vaultH:wallH,
    pishtaq:{w:r2(rng(seed,'pw',5.4,5.8)),h:r2(wallH+rng(seed,'ph',2.2,2.6)),d:1.25},
    stair:{compound:true,w:stairW,going,humanRiser:r3(plinth/Math.max(4,Math.ceil(plinth/.19)*1))},
    domes:[dL,dR]
   };
   return{lot:{w:r2(mainW+3.0),d:r2(mainD+5.4)},frame:F};
  }

  if(kind==='mamluk_bayt_court'){
   const plinth=r2(rng(seed,'plinth',.88,1.08));
   const courtW=r2(rng(seed,'cw',14.6,15.8)),courtD=r2(rng(seed,'cd',14.4,15.4));
   const wallH=r2(rng(seed,'wh',5.45,5.85));
   const rearD=r2(rng(seed,'rd',6.0,6.5));
   const cz=-0.65;
   const rearCz=r2(cz-courtD*.5+rearD*.5+.25);
   const sideW=r2(rng(seed,'swg',5.0,5.4)),sideD=r2(rng(seed,'sdg',6.2,6.8));
   const sideCx=r2(chir*(courtW*.5-sideW*.5-.25)),sideCz=r2(rearCz+rearD*.5+sideD*.5+.20);
   const sp=r2(rng(seed,'bSp',3.7,4.2));
   const drumTop=r2(plinth+wallH+2.45);
   const d0=makeDomeSpec(seed,'d0',sideCx,drumTop,sideCz,sp,place,low?'spiral':null);
   const F={
    kind,caste,place,giant:true,chir,storeys:1,bays:4,
    plinth,batter:r2(Math.min(.42,plinth*.28)),
    main:{cx:r2(-chir*1.4),cz:rearCz,w:r2(courtW-3.4),d:rearD,wallH,levels:[wallH]},
    wingL:chir<0?{cx:sideCx,cz:sideCz,w:sideW,d:sideD,wallH}:null,
    wingR:chir>0?{cx:sideCx,cz:sideCz,w:sideW,d:sideD,wallH}:null,
    court:{w:courtW,d:courtD,cz,wallH:4.85,craft:'blade_shrine'},
    turrets:false,sabil:null,
    doorH,doorW,vaultH:wallH,
    pishtaq:{w:5.6,h:r2(rng(seed,'ph',8.0,8.6)),d:1.22},
    stair:{compound:true,w:stairW,going,humanRiser:r3(plinth/Math.max(4,Math.ceil(plinth/.19)*1))},
    domes:[d0]
   };
   return{lot:{w:r2(courtW+2.8),d:r2(courtD+3.4)},frame:F};
  }

  if(kind==='kars_tower_house'){
   const storeys=u(seed,'kst',14)<.45?4:3;
   const plinth=r2(rng(seed,'plinth',.96,1.22));
   const mainW=r2(rng(seed,'mw',8.8,9.8)),mainD=r2(rng(seed,'md',8.8,9.8));
   const gH=r2(rng(seed,'gh',5.35,5.65));
   const u1=r2(rng(seed,'u1',2.80,2.95)),u2=r2(rng(seed,'u2',2.75,2.90));
   const levels=storeys===4?[gH,u1,u2,2.72]:[gH,u1,u2];
   const wallH=r2(levels.reduce((a,b)=>a+b,0));
   const cz=-0.85;
   const domes=[];
   if(low&&u(seed,'ktDome',21)<.6){
    const sp=r2(rng(seed,'ktSp',3.8,4.4));
    domes.push(makeDomeSpec(seed,'d0',0,plinth+wallH+2.20,cz,sp,place,'spiral'));
   }
   const F={
    kind,caste,place,giant:true,chir,storeys,bays:3,
    plinth,batter:r2(Math.min(.44,plinth*.30)),
    main:{cx:0,cz,w:mainW,d:mainD,wallH,levels},
    wingL:null,wingR:null,court:null,turrets:true,sabil:null,
    doorH,doorW,vaultH:gH,
    pishtaq:{w:5.2,h:r2(gH+2.15),d:1.18},
    stair:{compound:true,w:stairW,going,humanRiser:r3(plinth/Math.max(4,Math.ceil(plinth/.19)*1))},
    domes
   };
   return{lot:{w:r2(mainW+3.8),d:r2(mainD+5.4)},frame:F};
  }

  /* domed_qa_a_villa: central pointed qubba dome hall + unequal side wings */
  const plinth=r2(rng(seed,'plinth',.95,1.18));
  const mainW=r2(rng(seed,'mw',9.6,10.6)),mainD=r2(rng(seed,'md',9.4,10.4));
  const wallH=r2(rng(seed,'wh',5.50,5.95));
  const cz=-0.85;
  const bigW=r2(rng(seed,'bwg',2.6,3.2)),smallW=r2(rng(seed,'swg',1.8,2.3));
  const wL=chir>0?bigW:smallW,wR=chir>0?smallW:bigW;
  const hL=r2(wallH*(chir>0?.86:.74)),hR=r2(wallH*(chir>0?.74:.86));
  const sp=r2(rng(seed,'vSp',5.6,6.4));
  const drumTop=r2(plinth+wallH+3.15);
  const d0=makeDomeSpec(seed,'d0',0,drumTop,cz,sp,place,low?'spiral':null);
  const F={
   kind:'domed_qa_a_villa',caste,place,giant:true,chir,storeys:1,bays:3,
   plinth,batter:r2(Math.min(.42,plinth*.28)),
   main:{cx:0,cz,w:mainW,d:mainD,wallH,levels:[wallH]},
   wingL:{cx:r2(-(mainW*.5+wL*.5-.15)),cz:r2(cz-.35),w:wL,d:r2(mainD-1.6),wallH:hL},
   wingR:{cx:r2(mainW*.5+wR*.5-.15),cz:r2(cz+.25),w:wR,d:r2(mainD-2.2),wallH:hR},
   court:null,turrets:false,sabil:null,
   doorH,doorW,vaultH:wallH,
   pishtaq:{w:r2(rng(seed,'pw',5.4,5.8)),h:r2(wallH+rng(seed,'ph',2.2,2.6)),d:1.25},
   stair:{compound:true,w:stairW,going,humanRiser:r3(plinth/Math.max(4,Math.ceil(plinth/.19)*1))},
   domes:[d0]
  };
  return{lot:{w:r2(mainW+wL+wR+2.6),d:r2(mainD+5.4)},frame:F};
 }

 /* ---------------------------------------------------------------- style & slots */
 function styleOf(seed,caste,F,o){
  const opt=o||{};
  const M=CASTE_MENU[caste];
  const place=F.place;
  const low=isLowland(place);
  const S={};
  S.place=place;
  S.lowland=low;
  S.chirality=F.chir>0?'right':'left';
  if(F.kind==='kars_tower_house'){
   S.masonry=u(seed,'ktMas',2)<.65?'kars_quoins':'ablaq_crimson';
  }else if(low&&caste==='cadet'){
   S.masonry='kars_quoins';
  }else if(low&&caste==='hearth'){
   S.masonry=u(seed,'lowMas',2)<.7?'ablaq_two':'kars_quoins';
  }else{
   S.masonry=pickW(seed,'masonry',M.masonry);
  }
  S.kattuFrieze=caste==='sword'&&(S.masonry==='ablaq_crimson'||u(seed,'kattu',3)<.6);
  S.roof=low?'doriyan_tile_eave':(caste==='cadet'&&F.kind==='basalt_cell'&&u(seed,'limeP',5)<.55?'lime_parapet':'blade_shurafat');
  if(F.domes.length===0){
   S.dome='dome_none';
   S.domeHand=0;
   S.shoulder='shoulder_none';
   S.drumLights='drum_none';
  }else if(F.domes.length===2){
   const d=F.domes[0];
   S.dome=d.style==='carved'?'twin_qubba_carved':(d.hand<0?'twin_qubba_spiral_neg':'twin_qubba_spiral_pos');
   S.domeHand=d.hand;
   S.shoulder=pickW(seed,'shoulder',M.shoulder);
   S.drumLights='qamariyya_1over2';
  }else{
   const d=F.domes[0];
   S.dome=d.style==='carved'?'qubba_carved':(d.hand<0?'qubba_spiral_neg':'qubba_spiral_pos');
   S.domeHand=d.hand;
   S.shoulder=pickW(seed,'shoulder',M.shoulder||[['turkish_tri',1]]);
   S.drumLights='qamariyya_1over2';
  }
  if(F.giant){
   if(caste==='sword'){
    S.portal=S.kattuFrieze?'kattu_pishtaq':pickW(seed,'portal',M.portal);
   }else{
    S.portal='gedu_basalt_portal';
   }
  }else if(low){
   S.portal=u(seed,'lowDoor',6)<.75?'doriyan_arcade_door':'ablaq_arch_door';
  }else{
   S.portal=pickW(seed,'portal',M.portal);
  }
  if(low){
   S.window=caste==='cadet'?'doriyan_wide_arch':(u(seed,'lowWin',7)<.68?'doriyan_wide_arch':'qamariyya_triplet');
   S.gallery=caste==='cadet'?(u(seed,'lowGalC',8)<.5?'doriyan_travertine_loggia':'gallery_none'):'doriyan_travertine_loggia';
  }else{
   S.window=pickW(seed,'window',M.window);
   if(caste==='cadet')S.gallery='gallery_none';
   else if(F.kind==='sabil_corner_house')S.gallery='crimson_kuttab';
   else if(F.kind==='gorge_cantilever')S.gallery='crimson_mashrabiya';
   else S.gallery=pickW(seed,'gallery',M.gallery);
  }
  S.chimney=(caste==='sword'&&(F.kind==='twin_qubba_compound'||F.kind==='domed_qa_a_villa')&&u(seed,'twCh',9)<.5)?'twin_basalt_stack':'oct_basalt_stack';
  if(F.sabil)S.fountain='corner_bronze_sabil';
  else if(F.court)S.fountain='court_snowmelt_basin';
  else S.fountain='fountain_none';
  S.socket=pickW(seed,'socket',M.socket);
  return S;
 }

 function fill(seed,caste,F,S){
  void seed;void caste;void F;
  return{
   masonry:S.masonry,
   'F.roof':S.roof,
   dome:S.dome,
   shoulder:S.shoulder,
   drumLights:S.drumLights,
   portal:S.portal,
   window:S.window,
   gallery:S.gallery,
   chimney:S.chimney,
   fountain:S.fountain,
   socket:S.socket
  };
 }

 function needOf(H){
  const F=H.frame;
  const pProj=F.pishtaq?F.pishtaq.d:.35;
  const sRun=F.stair.compound?r2(Math.ceil(F.plinth/.19)*F.stair.going):.95;
  return{w:H.lot.w,d:H.lot.d,front:r2(pProj+sRun+.4)};
 }

 function extraTris(H){
  const F=H.frame;
  return F.domes.length*900+(F.wingL?650:0)+(F.wingR?650:0)+(F.court?850:0)+(F.turrets?1100:0)+(F.stair.compound?520:180);
 }

 /* ---------------------------------------------------------------- hollow kits/interiors set item (1-to-1 with smHollowAblaq shells) */
 function interior(H){
  const F=H.frame,caste=H.wealth;
  const wNum=caste==='cadet'?.22:(caste==='hearth'?.52:.88);
  const M=F.main;
  const bodies=[];
  const wallT=F.giant?.50:.46;

  if(F.kind==='ishigaki_split'){
   /* door sits on the inner (+chir) side wall facing the stepped fore-terrace */
   const dx=r3(M.cx+F.chir*(M.w*.5));
   const dz=r3(M.cz+1.10);
   bodies.push({
    id:'cot',
    poly:rect(M.w,M.d,M.cx,M.cz),
    y:F.plinth,
    levels:[{h:M.wallH}],
    wall:wallT,
    roof:'flat',
    doors:[{at:[dx,dz],w:1.18}],
    program:['cottage']
   });
  }else if(F.kind==='artisan_ell_court'){
   const lv=M.levels.map(h=>({h}));
   const rearDoorX=r3(M.cx-F.chir*1.75);
   bodies.push({
    id:'main_wing',
    poly:rect(M.w,M.d,M.cx,M.cz),
    y:F.plinth,
    levels:lv,
    wall:wallT,
    roof:'flat',
    doors:[{at:[rearDoorX,r3(M.cz+M.d*.5)],w:1.26}],
    program:[['living','kitchen'],['bedroom','bedroom']]
   });
   const E=F.wingL||F.wingR;
   if(E){
    const faceSign=F.wingL?1:-1;
    bodies.push({
     id:'craft_ell',
     poly:rect(E.w,E.d,E.cx,E.cz),
     y:F.plinth,
     levels:[{h:E.wallH}],
     wall:.44,
     roof:'flat',
     doors:[{at:[r3(E.cx+faceSign*(E.w*.5)),r3(E.cz)],w:1.16}],
     program:['workshop']
    });
   }
  }else if(F.kind==='mamluk_bayt_court'){
   bodies.push({
    id:'reception_hall',
    poly:rect(M.w,M.d,M.cx,M.cz),
    y:F.plinth,
    levels:[{h:M.wallH}],
    wall:wallT,
    roof:'flat',
    doors:[{at:[r3(M.cx),r3(M.cz+M.d*.5)],w:1.8,swing:'none'}],
    program:['living','bedroom']
   });
   const E=F.wingL||F.wingR;
   if(E){
    const faceSign=F.wingL?1:-1;
    bodies.push({
     id:'blade_shrine_wing',
     poly:rect(E.w,E.d,E.cx,E.cz),
     y:F.plinth,
     levels:[{h:E.wallH}],
     wall:.48,
     roof:'flat',
     doors:[{at:[r3(E.cx+faceSign*(E.w*.5)),r3(E.cz)],w:1.8,swing:'none'}],
     program:['shrine']
    });
   }
  }else{
   const lv=M.levels.map(h=>({h}));
   let prog;
   if(caste==='cadet'){
    prog=F.giant?[['living','bedroom']]:[['cottage']];
   }else if(caste==='hearth'){
    if(lv.length===3){
     prog=[['living','kitchen'],['bedroom'],['bedroom']];
    }else if(M.w*M.d>=54){
     prog=[['living','kitchen'],['bedroom','bedroom']];
    }else{
     prog=[['living'],['bedroom']];
    }
   }else{
    if(lv.length===4){
     prog=[['living','shrine'],['bedroom'],['study'],['bedroom']];
    }else if(lv.length===3){
     prog=[['living','shrine'],['bedroom'],['study']];
    }else{
     prog=[['living','bedroom','shrine']];
    }
   }
   const doorX=F.sabil?r3(-F.sabil.side*1.55):r3(M.cx);
   const doorZ=r3(M.cz+M.d*.5);
   const dSpec=F.giant?{at:[doorX,doorZ],w:1.8,swing:'none'}:{at:[doorX,doorZ],w:r3(Math.min(1.32,F.doorW))};
   bodies.push({
    id:'main',
    poly:rect(M.w,M.d,M.cx,M.cz),
    y:F.plinth,
    levels:lv,
    wall:wallT,
    roof:'flat',
    doors:[dSpec],
    program:lv.length===1?prog[0]:prog
   });
  }

  return{
   key:'sm-mod-'+caste+'@'+F.place+'.'+H.seed,
   name:'Modular Shumari '+caste+' house ('+F.kind+', '+F.place+')',
   set:'shumari',
   culture:'shumari',
   wealth:wNum,
   giant:F.giant,
   caste,
   types:F.storeys>=3||bodies.length>1?['multi-family dwelling']:['single-family dwelling'],
   residence:true,
   house:true,
   units:1,
   lot:[H.lot.w,H.lot.d],
   bodies,
   rooms:[]
  };
 }

 /* ---------------------------------------------------------------- canon rules */
 const RULES={
  'sword caste is Giant-cleared':H=>{
   if(H.wealth!=='sword'&&H.caste!=='sword')return[];
   const F=H.frame,P=PARTS[H.slots.portal],bad=[];
   if(!F.giant)bad.push('sword house must carry giant: true');
   if(!(F.doorH>=GIANT_DOOR))bad.push('sword doorH '+F.doorH+' < '+GIANT_DOOR+' m');
   if(!(F.vaultH>=GIANT_VAULT))bad.push('sword vaultH '+F.vaultH+' < '+GIANT_VAULT+' m');
   if(!F.stair||!F.stair.compound||!(F.stair.w>=STAIR_MIN_W))bad.push('sword stair must be compound dual-scale >= '+STAIR_MIN_W+' m');
   if(!P||!P.giant||!P.pishtaq)bad.push('sword portal must be soaring Giant pishtaq, got '+H.slots.portal);
   return bad;
  },
  'giant-vs-human-ergonomics':H=>{
   const F=H.frame,P=PARTS[H.slots.portal],bad=[];
   if(F.giant){
    if(!(F.doorH>=GIANT_DOOR))bad.push('giant doorH '+F.doorH+' < '+GIANT_DOOR);
    if(!(F.vaultH>=GIANT_VAULT))bad.push('giant vaultH '+F.vaultH+' < '+GIANT_VAULT);
    if(!F.stair||!F.stair.compound||!(F.stair.w>=STAIR_MIN_W))bad.push('giant building lacks compound stair >= '+STAIR_MIN_W+' m');
    if(!P||!P.giant)bad.push('giant building uses human portal '+H.slots.portal);
   }else{
    if(!(F.doorH>1.8&&F.doorH<HUMAN_MAX_DOOR))bad.push('human doorH '+F.doorH+' outside (1.8, 3.0)');
    if(!P||P.giant)bad.push('human building uses Giant portal '+H.slots.portal);
   }
   return bad;
  },
  'dome-profile-and-handedness':H=>{
   const F=H.frame,S=H.style,dp=PARTS[H.slots.dome],bad=[];
   if(!dp)return['unknown dome part '+H.slots.dome];
   const low=isLowland(S.place);
   if(dp.domes!==F.domes.length)bad.push('dome slot count '+dp.domes+' != frame domes '+F.domes.length);
   if(dp.doriyanOnly&&!low)bad.push('mirror-handed Doriyan dome '+H.slots.dome+' forbidden in highland Shumar');
   if(!low&&dp.style==='spiral'&&dp.hand!==1)bad.push('highland spiral dome must be right-handed (+1)');
   if(low&&dp.style==='spiral'&&dp.hand!==-1)bad.push('Doriyan/south_dalab spiral dome must be mirror-handed (-1)');
   for(let i=0;i<F.domes.length;i++){
    const d=F.domes[i],rt=d.h/d.span;
    if(rt<.72||rt>.92)bad.push('dome '+i+' h/span '+r2(rt)+' outside [0.72, 0.92]');
    if(d.style==='spiral'){
     const want=low?-1:1;
     if(d.hand!==want)bad.push('dome '+i+' hand '+d.hand+' != '+want+' on '+S.place);
    }
   }
   if(F.domes.length>0){
    const sh=PARTS[H.slots.shoulder];
    if(!sh||!sh.shoulder)bad.push('domed house lacks Turkish-triangle or muqarnas shoulder');
   }
   return bad;
  },
  'regional-climate-roof-and-loggia':H=>{
   const S=H.style,low=isLowland(S.place),bad=[];
   const rf=PARTS[H.slots['F.roof']],wn=PARTS[H.slots.window],gl=PARTS[H.slots.gallery];
   if(!rf)bad.push('unknown roof '+H.slots['F.roof']);
   else if(low&&!rf.lowland)bad.push('Doriyan/south_dalab must use overhanging timber-and-tile eaves, got '+H.slots['F.roof']);
   else if(!low&&rf.lowland)bad.push('highland Shumar forbids lowland tile eaves '+H.slots['F.roof']);
   if(low&&H.slots.window==='slit_lancet')bad.push('Doriyan/south_dalab replaces subarctic slit_lancet with wider arches');
   if(!low&&wn&&wn.lowland)bad.push('highland Shumar forbids lowland window '+H.slots.window);
   if(!low&&gl&&gl.lowland)bad.push('highland Shumar forbids lowland loggia '+H.slots.gallery);
   return bad;
  },
  'caste-masonry-and-epigraphy':H=>{
   const bad=[];
   for(const k in H.slots){
    const P=PARTS[H.slots[k]];
    if(!P)bad.push(k+': unknown part '+H.slots[k]);
    else if(P.wealth.indexOf(H.wealth)<0)bad.push(k+': '+H.slots[k]+' disallowed on '+H.wealth);
    else if(P.kattu&&H.wealth!=='sword')bad.push(k+': Sumaru-kattu epigraphic frieze restricted to sword caste');
   }
   const ch=PARTS[H.slots.chimney];
   if(!ch||!ch.stove)bad.push('missing octagonal basalt mass-stove chimney');
   return bad;
  },
  'triangle-cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' > cap '+CAP[H.wealth]]:[]
 };

 const BASE=KMH.create({
  name:'SMMOD',
  idPrefix:'smmod-',
  kitId:'shumari',
  defaultWealth:'hearth',
  lockedSlots:LOCKED_SLOTS,
  graftSlots:GRAFT_SLOTS,
  parts:PARTS,
  wealth:CASTE_MENU,
  cap:CAP,
  frameTris:FRAME_TRIS,
  frameOf,
  styleOf,
  fill,
  needOf,
  extraTris,
  interior:null,
  rules:RULES,
  signature:H=>{
   const F=H.frame,S=H.style;
   const sk=Object.keys(H.slots).sort().map(k=>k+'='+H.slots[k]).join(',');
   const gk=H.grafts?Object.keys(H.grafts).sort():[];
   const gStr=gk.length?'~'+gk.map(k=>k+'='+H.grafts[k]).join(','):'';
   return[H.caste,S.place,F.kind,F.storeys+'st',F.main.w+'x'+F.main.d,S.chirality,sk].join('|')+gStr;
  }
 });

 function enrich(H){
  H.caste=H.wealth;
  H.wealthTag=CASTE_TO_WEALTH[H.caste]||'middle';
  H.place=H.style.place;
  H.giant=H.frame.giant;
  H.interior=interior(H);
  return H;
 }

 const house0=BASE.house,edit0=BASE.edit;
 BASE.house=function(o){
  const opt=o||{};
  const raw=opt.caste!=null?opt.caste:(opt.wealth!=null?opt.wealth:'hearth');
  const mapped=WEALTH_TO_CASTE[raw];
  const wKey=mapped||String(raw);
  const H=house0.call(BASE,Object.assign({},opt,{wealth:wKey}));
  return enrich(H);
 };
 BASE.edit=function(H,d){
  const N=edit0.call(BASE,H,d);
  if(d&&d.style==='place'){
   N.frame.place=normPlace(d.value);
   N.style.lowland=isLowland(N.frame.place);
  }
  return enrich(N);
 };

 BASE.CASTES=CASTES;
 BASE.PLACES=PLACES;
 BASE.GIANT_DOOR=GIANT_DOOR;
 BASE.GIANT_VAULT=GIANT_VAULT;
 BASE.HUMAN_DOOR=HUMAN_DOOR;
 BASE.STAIR_MIN_W=STAIR_MIN_W;
 BASE.isLowland=isLowland;
 return BASE;
})();
if(typeof module!=='undefined')module.exports=SMMOD;
