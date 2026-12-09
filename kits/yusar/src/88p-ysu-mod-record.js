/* prefix: ysu */
/* ================================================================= CYBERPUNK YUSAR ("SCRAP ETERNIAN"): modular record (88p)
   [G data]: plain records and pure functions on core/modhouse (KMODHOUSE.create); no three.js, no DOM, no || numeric defaults.
   Kit ID: 'yusar' (Carcosa, Henge & Stil-Wok quarantine cordon — 'the same forms gone black and grown over').
   Covers:
     1. STRICT NON-HEXAGONAL ORTHODOXY: 0% regular Eternian hexagons! Locked slots: ['frame', 'plan_geom', 'F.roof', 'faraday'].
     2. Nine Non-Hexagonal Cyberpunk Massings across 3 wealth tiers:
        - poor:   container_shack_stack, hydro_vat_lean_to, alley_kiosk_bunker
        - middle: shibuya_cantilever_tenement, chopped_gothic_splice, decon_airlock_row
        - rich:   henge_faraday_tower, carcosa_megablock_graft, relic_syndicate_compound
     3. Opt-In Cross-Kit Accent Grafts: G.awning, G.door_trim, G.window, G.light, G.yard supporting 'eternian', 'pylon',
        'iziz-ancient', and 'shell' donors (PRESET_POLICIES.stil_wok_cordon, carcosa_core, henge_core). */
const YSUMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 if(typeof KMH.PRESET_POLICIES==='undefined'&&typeof require==='function'){
  require('../../../core/modhouse/20-modhouse-donors.js');
 }
 const{u,pickW,rng,r2,r3,rect}=KMH;

 const DEFAULT_SALVAGE=0.72;
 const ENCLAVES=['carcosa','henge','stil_wok'];
 const NON_HEX_PLANS=['cantilever_stack','rect_rib','narrow_slot','l_airlock','u_skybridge','walled_compound'];
 const ALL=['poor','middle','rich'],MR=['middle','rich'],PM=['poor','middle'];

 const FRAMES_BY_WEALTH={
  poor:['container_shack_stack','hydro_vat_lean_to','alley_kiosk_bunker'],
  middle:['shibuya_cantilever_tenement','chopped_gothic_splice','decon_airlock_row'],
  rich:['henge_faraday_tower','carcosa_megablock_graft','relic_syndicate_compound']
 };

 const PLAN_FOR_FRAME={
  container_shack_stack:'cantilever_stack',
  hydro_vat_lean_to:'rect_rib',
  alley_kiosk_bunker:'narrow_slot',
  shibuya_cantilever_tenement:'cantilever_stack',
  chopped_gothic_splice:'cantilever_stack',
  decon_airlock_row:'l_airlock',
  henge_faraday_tower:'rect_rib',
  carcosa_megablock_graft:'u_skybridge',
  relic_syndicate_compound:'walled_compound'
 };

 const LOT_DIMS={
  poor:{w:11.4,d:12.6,h:7.4},
  middle:{w:15.2,d:15.8,h:10.8},
  rich:{w:20.6,d:21.4,h:14.4}
 };

 const CAP={poor:30000,middle:52000,rich:82000};
 const FRAME_TRIS={
  poor:3400,
  middle:6200,
  rich:9800
 };

 const PARTS={
  /* Non-hexagonal plan geometry lock (locked slot plan_geom — strictly 0% hex!) */
  cantilever_stack:      {slot:'plan_geom',wealth:PM,tris:0,nonHex:true,name:'asymmetric cantilevered container/tenement stack'},
  rect_rib:              {slot:'plan_geom',wealth:['poor','rich'],tris:0,nonHex:true,name:'orthogonal Metropolis ferroconcrete rib block'},
  narrow_slot:           {slot:'plan_geom',wealth:['poor'],tris:0,nonHex:true,name:'narrow deep Dark-Shibuya alley shophouse slot'},
  l_airlock:             {slot:'plan_geom',wealth:['middle'],tris:0,nonHex:true,name:'L-plan workshop with cylindrical pressurized decon vestibule'},
  u_skybridge:           {slot:'plan_geom',wealth:['rich'],tris:0,nonHex:true,name:'twin-wing U-court bridged by enclosed steel-and-glass skybridge'},
  walled_compound:       {slot:'plan_geom',wealth:['rich'],tris:0,nonHex:true,name:'orthogonal blast-walled compound & Deco-Gothic keep'},

  /* Faraday & acid-rain shielding tier (locked slot faraday) */
  grounding_braid:       {slot:'faraday',wealth:PM,tris:220,level:1,name:'copper grounding busbar & steatite drop-insulators'},
  partial_faraday_hood:  {slot:'faraday',wealth:ALL,tris:420,level:2,name:'upper-pod woven copper Faraday screen & arrestor lug'},
  decon_scrubber_seal:   {slot:'faraday',wealth:MR,tris:480,level:2,name:'pressurized alkali mist-seal & lead radiation flashing'},
  full_faraday_exocage:  {slot:'faraday',wealth:['rich'],tris:1280,level:3,fullCage:true,name:'full-building woven faradayCopper lightning-mesh exocage'},

  /* Primary roofs & crowns (locked slot F.roof) */
  stacked_container_deck:{slot:'F.roof',wealth:['poor'],tris:960,name:'corrugated stasis-container deck & caged iron service ladder'},
  corrugated_hydro_shed: {slot:'F.roof',wealth:['poor'],tris:1080,name:'mono-pitch corrugated & alkali-clerestory lean-to roof'},
  kiosk_insulator_deck:  {slot:'F.roof',wealth:['poor'],tris:980,name:'tarred bunker roof deck with steatite HV insulator cluster'},

  shibuya_scrubber_crown:{slot:'F.roof',wealth:['middle'],tris:1640,name:'stepped dark-alloy penthouse monitor & condenser cages'},
  arcology_pod_splice:   {slot:'F.roof',wealth:['middle'],tris:1780,name:'spliced petrol-slate arcology hull pod & Faraday hood'},
  airlock_scrubber_stack:{slot:'F.roof',wealth:['middle'],tris:1680,name:'titanium decon exhaust stack & mono-pitch workshop roof'},

  faraday_corona_crown:  {slot:'F.roof',wealth:['rich'],tris:2560,coronaCrown:true,name:'copper Faraday roof grid & veil-violet/ley-teal corona spire'},
  skybridge_celadon_crown:{slot:'F.roof',wealth:['rich'],tris:2740,name:'twin Metropolis rib crowns & double chopped celadon eave skirts'},
  hv_substation_crown:   {slot:'F.roof',wealth:['rich'],tris:2680,substation:true,name:'rooftop 44kV steatite substation rack & Deco-Gothic parapet'},

  /* Wall shell cladding */
  corrugated_pod:        {slot:'wall',wealth:PM,tris:260,mk:'cont',name:'corrugated titanium & gunmetal stasis-container ribs'},
  metro_concrete_rib:    {slot:'wall',wealth:ALL,tris:300,mk:'concrete',name:'gutted Metropolis board-formed ferroconcrete & steel ribs'},
  dark_alloy_plate:      {slot:'wall',wealth:ALL,tris:310,mk:'alloy',name:'anodized petrol-slate & vulcan-black arcology hull plates'},
  soot_gothic_brick:     {slot:'wall',wealth:MR,tris:360,mk:'sootBrick',name:'soot-blackened scavenged Eternian Grundtvig Gothic brick piers'},
  bunker_lead_clad:      {slot:'wall',wealth:MR,tris:350,mk:'bunker',name:'heavy bunker ferroconcrete & matte lead radiation plates'},

  /* Entrance portals */
  arcology_collar:       {slot:'portal',wealth:ALL,tris:320,name:'anodized steel arcology bulkhead collar & copper busbar lintel'},
  shutter_counter:       {slot:'portal',wealth:PM,tris:360,name:'roll-up corrugated iron shutter & street spore-broth counter'},
  salvaged_lancet_portal:{slot:'portal',wealth:MR,tris:440,name:'soot-blackened Eternian pointed lancet portal & optic mask'},
  decon_bulkhead:        {slot:'portal',wealth:MR,tris:460,name:'pressurized titanium decontamination bulkhead & alkali lamp'},
  blast_gate:            {slot:'portal',wealth:['rich'],tris:520,blastGate:true,name:'bunker-concrete & lead blast-gate stencilled ISNESLAY'},

  /* Cyberpunk & Scrap-Eternian fenestration */
  wired_bulkhead_slit:   {slot:'window',wealth:ALL,tris:210,winStyle:'slit',name:'armour-wired smoked glass slit in bolted gunmetal bezel'},
  alkali_hydro_window:   {slot:'window',wealth:ALL,tris:320,winStyle:'hydro_vat',name:'glowing alkali-green mushroom/carp hydroponic window-tank'},
  soot_lancet_arch:      {slot:'window',wealth:MR,tris:360,winStyle:'lancet',name:'salvaged pointed Gothic stone lancet backlit by lumen glass'},
  faraday_mesh_bay:      {slot:'window',wealth:MR,tris:340,winStyle:'faraday',name:'woven copper Faraday lightning-mesh window cage'},

  /* Doorway hoods & acid-rain canopies */
  chopped_celadon_slice: {slot:'canopy',wealth:ALL,tris:420,name:'sawed-off asymmetrical flared celadon eave slice on steel angles'},
  acid_rubber_apron:     {slot:'canopy',wealth:PM,tris:280,name:'vulcanized pH 2.5 acid-rain rubberized polymer shed apron'},
  steel_i_beam_hood:     {slot:'canopy',wealth:MR,tris:310,name:'cantilevered steel I-beam & copper drip-chain canopy'},

  /* Forbidden Latin stencils, Shibuya totems & sensor-rigged masks */
  latin_spek_fascia:     {slot:'signage',wealth:ALL,tris:290,phrase:'SPEK STAK',name:'anodized fascia stencilled SPEK STAK in glowing hvAmber'},
  latin_hv_fascia:       {slot:'signage',wealth:ALL,tris:310,phrase:'HV-BUS 44KV',name:'high-voltage busbar warning fascia (HV-BUS 44KV)'},
  latin_stilsta_fascia:  {slot:'signage',wealth:MR,tris:330,phrase:'ISNESLAY',name:'quarantine avoidance-speech fascia (ISNESLAY)'},
  shibuya_amber_totem:   {slot:'signage',wealth:ALL,tris:380,totem:'amber',name:'vertical Dark-Shibuya amber-and-teal cyberpunk light-box totem'},
  shibuya_violet_totem:  {slot:'signage',wealth:MR,tris:390,totem:'violet',name:'vertical Henge veil-violet & ley-teal carrier-wave light-box'},

  /* Salvaged masks & HV street/yard gear */
  alkali_sump_vat:       {slot:'yard',wealth:ALL,tris:360,name:'glowing alkali-green hydroponic tank & glass pH-scrubber sump'},
  steatite_transformer:  {slot:'yard',wealth:ALL,tris:380,name:'ribbed steatite HV transformer stack & coiled trunk-cable drum'},
  optic_mask_shrine:     {slot:'yard',wealth:MR,tris:340,name:'Faraday-veiled & camera-drilled ancestor terminal niche'},
  decon_lime_sluice:     {slot:'yard',wealth:MR,tris:350,name:'alkaline lime-wash boot sluice & Si-ho sealed Veil drum'}
 };

 const ROOF_FOR_FRAME={
  container_shack_stack:'stacked_container_deck',
  hydro_vat_lean_to:'corrugated_hydro_shed',
  alley_kiosk_bunker:'kiosk_insulator_deck',
  shibuya_cantilever_tenement:'shibuya_scrubber_crown',
  chopped_gothic_splice:'arcology_pod_splice',
  decon_airlock_row:'airlock_scrubber_stack',
  henge_faraday_tower:'faraday_corona_crown',
  carcosa_megablock_graft:'skybridge_celadon_crown',
  relic_syndicate_compound:'hv_substation_crown'
 };

 const FARADAY_FOR_FRAME={
  container_shack_stack:'grounding_braid',
  hydro_vat_lean_to:'grounding_braid',
  alley_kiosk_bunker:'partial_faraday_hood',
  shibuya_cantilever_tenement:'grounding_braid',
  chopped_gothic_splice:'partial_faraday_hood',
  decon_airlock_row:'decon_scrubber_seal',
  henge_faraday_tower:'full_faraday_exocage',
  carcosa_megablock_graft:'partial_faraday_hood',
  relic_syndicate_compound:'decon_scrubber_seal'
 };

 const WEALTH_MENU={
  poor:{
   frame:[['container_shack_stack',4],['hydro_vat_lean_to',4],['alley_kiosk_bunker',4]],
   wall:[['corrugated_pod',5],['metro_concrete_rib',4],['dark_alloy_plate',3]],
   portal:[['arcology_collar',5],['shutter_counter',5]],
   window:[['alkali_hydro_window',5],['wired_bulkhead_slit',5]],
   canopy:[['chopped_celadon_slice',6],['acid_rubber_apron',5]],
   signage:[['shibuya_amber_totem',4],['latin_spek_fascia',4],['latin_hv_fascia',3]],
   yard:[['alkali_sump_vat',5],['steatite_transformer',4]]
  },
  middle:{
   frame:[['shibuya_cantilever_tenement',4],['chopped_gothic_splice',4],['decon_airlock_row',4]],
   wall:[['dark_alloy_plate',4],['soot_gothic_brick',4],['metro_concrete_rib',3],['bunker_lead_clad',2],['corrugated_pod',2]],
   portal:[['arcology_collar',3],['salvaged_lancet_portal',4],['decon_bulkhead',4],['shutter_counter',2]],
   window:[['soot_lancet_arch',4],['faraday_mesh_bay',4],['alkali_hydro_window',3],['wired_bulkhead_slit',2]],
   canopy:[['chopped_celadon_slice',6],['steel_i_beam_hood',4],['acid_rubber_apron',3]],
   signage:[['shibuya_amber_totem',4],['latin_spek_fascia',3],['latin_stilsta_fascia',3],['shibuya_violet_totem',3],['latin_hv_fascia',2]],
   yard:[['steatite_transformer',4],['alkali_sump_vat',3],['optic_mask_shrine',3],['decon_lime_sluice',3]]
  },
  rich:{
   frame:[['henge_faraday_tower',4],['carcosa_megablock_graft',4],['relic_syndicate_compound',4]],
   wall:[['dark_alloy_plate',4],['metro_concrete_rib',4],['soot_gothic_brick',3],['bunker_lead_clad',3]],
   portal:[['salvaged_lancet_portal',4],['decon_bulkhead',3],['blast_gate',4],['arcology_collar',2]],
   window:[['soot_lancet_arch',5],['faraday_mesh_bay',4],['alkali_hydro_window',3],['wired_bulkhead_slit',2]],
   canopy:[['chopped_celadon_slice',7],['steel_i_beam_hood',4]],
   signage:[['shibuya_violet_totem',4],['shibuya_amber_totem',4],['latin_stilsta_fascia',4],['latin_hv_fascia',3]],
   yard:[['steatite_transformer',4],['optic_mask_shrine',4],['decon_lime_sluice',3],['alkali_sump_vat',3]]
  }
 };

 const LOCKED_SLOTS=['frame','plan_geom','F.roof','faraday'];
 const YSU_DONORS=['eternian','pylon','iziz-ancient','shell'];
 const GRAFT_SLOTS={
  'G.awning':   {category:'awning',       allowDonors:YSU_DONORS},
  'G.door_trim':{category:'door_trim',    allowDonors:YSU_DONORS},
  'G.window':   {category:'window_grill', allowDonors:YSU_DONORS},
  'G.light':    {category:'fixture_light',allowDonors:YSU_DONORS},
  'G.yard':     {category:'yard_dress',   allowDonors:YSU_DONORS}
 };

 function clampSalvage(v){
  if(v==null)return DEFAULT_SALVAGE;
  const n=+v;
  if(!isFinite(n))return DEFAULT_SALVAGE;
  return n<0?0:(n>1?1:n);
 }

 function normEnclave(e){
  if(e==='carcosa'||e==='henge'||e==='stil_wok')return e;
  return 'carcosa';
 }

 function frameOf(seed,wealth,kind0,o){
  const opt=o==null?{}:o;
  const allowed=FRAMES_BY_WEALTH[wealth];
  const forced=(opt.frame!=null&&allowed.indexOf(String(opt.frame))>=0)?String(opt.frame):null;
  const kind=forced?forced:(allowed.indexOf(kind0)>=0?kind0:allowed[0]);
  const planGeom=PLAN_FOR_FRAME[kind];
  const chir=u(seed,'chir')<.5?-1:1;
  const ld=LOT_DIMS[wealth];

  if(wealth==='poor'){
   const plinth=r2(rng(seed,'plinth',0.44,0.58));
   if(kind==='container_shack_stack'){
    const mw=r2(rng(seed,'mw',6.4,7.0)),md=r2(rng(seed,'md',6.0,6.6));
    const uw=r2(rng(seed,'uw',4.8,5.4)),ud=r2(rng(seed,'ud',5.0,5.6));
    const F={
     kind,planGeom,wealth,chir,plinth,storeys:2,doorW:1.26,doorH:2.12,
     lotW:ld.w,lotD:ld.d,targetH:ld.h,
     main:{cx:r2(-chir*0.35),cz:-0.55,w:mw,d:md,wallH:2.65,upperH:2.35},
     upper:{cx:r2(chir*0.65),cz:-0.45,w:uw,d:ud,wallH:2.35},
     outline:rect(mw,md,r2(-chir*0.35),-0.55),
     stair:{navigable:true,riser:0.18,going:0.28,side:-chir}
    };
    return{lot:{w:ld.w,d:ld.d},frame:F};
   }
   if(kind==='alley_kiosk_bunker'){
    const mw=r2(rng(seed,'mw',5.6,6.2)),md=r2(rng(seed,'md',8.0,8.6));
    const F={
     kind,planGeom,wealth,chir,plinth,storeys:1,doorW:1.36,doorH:2.18,
     lotW:ld.w,lotD:ld.d,targetH:ld.h,
     main:{cx:0,cz:-0.55,w:mw,d:md,wallH:3.45,upperH:0},
     outline:rect(mw,md,0,-0.55),
     stair:null
    };
    return{lot:{w:ld.w,d:ld.d},frame:F};
   }
   /* hydro_vat_lean_to */
   const mw=r2(rng(seed,'mw',6.6,7.2)),md=r2(rng(seed,'md',6.2,6.8));
   const F={
    kind,planGeom,wealth,chir,plinth,storeys:1,doorW:1.28,doorH:2.14,
    lotW:ld.w,lotD:ld.d,targetH:ld.h,
    main:{cx:r2(-chir*0.75),cz:-0.45,w:mw,d:md,wallH:3.35,upperH:0},
    lean:{cx:r2(-chir*0.75+chir*(mw*.5+1.05)),cz:-0.45,w:2.10,d:r2(md-0.80),wallH:2.55},
    outline:rect(mw,md,r2(-chir*0.75),-0.45),
    stair:null
   };
   return{lot:{w:ld.w,d:ld.d},frame:F};
  }

  if(wealth==='middle'){
   const plinth=r2(rng(seed,'plinth',0.48,0.64));
   if(kind==='decon_airlock_row'){
    const mw=r2(rng(seed,'mw',9.4,10.2)),md=r2(rng(seed,'md',6.8,7.4));
    const mainCz=-1.55;
    const wgW=4.4,wgD=3.6,wgCx=r2(chir*(mw*.5-wgW*.5)),wgCz=r2(mainCz+md*.5+wgD*.5);
    const alCx=r2(-chir*2.15),alCz=r2(mainCz+md*.5+1.15);
    const F={
     kind,planGeom,wealth,chir,plinth,storeys:1,doorW:1.36,doorH:2.20,
     lotW:ld.w,lotD:ld.d,targetH:ld.h,
     main:{cx:0,cz:mainCz,w:mw,d:md,wallH:3.75,upperH:0},
     wing:{cx:wgCx,cz:wgCz,w:wgW,d:wgD,wallH:3.35},
     airlock:{cx:alCx,cz:alCz,w:2.45,d:2.30,h:2.85},
     outline:rect(mw,md,0,mainCz),
     stair:null
    };
    return{lot:{w:ld.w,d:ld.d},frame:F};
   }
   /* shibuya_cantilever_tenement & chopped_gothic_splice (2 habitable storeys) */
   const isCant=(kind==='shibuya_cantilever_tenement');
   const mw=r2(rng(seed,'mw',8.8,9.6)),md=r2(rng(seed,'md',8.0,8.8));
   const uw=r2(isCant?mw+0.72:mw*0.76),ud=r2(isCant?md+0.48:md*0.82);
   const ucx=r2(chir*(isCant?0.42:0.68));
   const F={
    kind,planGeom,wealth,chir,plinth,storeys:2,doorW:1.44,doorH:2.26,
    lotW:ld.w,lotD:ld.d,targetH:ld.h,
    main:{cx:0,cz:-0.65,w:mw,d:md,wallH:3.35,upperH:2.85},
    upper:{cx:ucx,cz:-0.45,w:uw,d:ud,wallH:2.85},
    outline:rect(mw,md,0,-0.65),
    stair:{navigable:true,riser:0.18,going:0.28,side:-chir}
   };
   return{lot:{w:ld.w,d:ld.d},frame:F};
  }

  /* rich */
  const plinth=r2(rng(seed,'plinth',0.54,0.68));
  if(kind==='henge_faraday_tower'){
   const mw=r2(rng(seed,'mw',11.0,11.8)),md=r2(rng(seed,'md',9.6,10.2));
   const F={
    kind,planGeom,wealth,chir,plinth,storeys:3,doorW:1.58,doorH:2.38,
    lotW:ld.w,lotD:ld.d,targetH:ld.h,
    main:{cx:0,cz:-0.35,w:mw,d:md,wallH:3.45,upperH:3.05,topH:2.75},
    upper:{cx:0,cz:-0.35,w:r2(mw-1.6),d:r2(md-1.4),wallH:3.05},
    top:{cx:0,cz:-0.35,w:r2(mw-3.4),d:r2(md-2.8),wallH:2.75},
    outline:rect(mw,md,0,-0.35),
    stair:{navigable:true,riser:0.18,going:0.28,side:chir}
   };
   return{lot:{w:ld.w,d:ld.d},frame:F};
  }
  if(kind==='carcosa_megablock_graft'){
   const wingW=5.0,wingD=11.4,courtW=5.2;
   const totalW=r2(wingW*2+courtW);
   const F={
    kind,planGeom,wealth,chir,plinth,storeys:2,doorW:1.56,doorH:2.36,
    lotW:ld.w,lotD:ld.d,targetH:ld.h,
    main:{cx:0,cz:-3.80,w:totalW,d:4.20,wallH:3.65,upperH:2.85},
    leftWing:{cx:r2(-(courtW*.5+wingW*.5)),cz:-0.20,w:wingW,d:wingD,wallH:3.65},
    rightWing:{cx:r2(courtW*.5+wingW*.5),cz:-0.20,w:wingW,d:wingD,wallH:3.65},
    skybridge:{cx:0,cz:1.95,w:r2(courtW+3.6),d:4.20,wallH:2.85},
    outline:rect(totalW,wingD,0,-0.20),
    stair:{navigable:true,riser:0.18,going:0.28,side:chir}
   };
   return{lot:{w:ld.w,d:ld.d},frame:F};
  }
  /* relic_syndicate_compound */
  const mw=r2(rng(seed,'mw',12.0,12.8)),md=r2(rng(seed,'md',8.8,9.4));
  const F={
   kind,planGeom,wealth,chir,plinth,storeys:2,doorW:1.60,doorH:2.40,
   lotW:ld.w,lotD:ld.d,targetH:ld.h,
   main:{cx:0,cz:-2.15,w:mw,d:md,wallH:3.65,upperH:2.85},
   upper:{cx:r2(-chir*1.1),cz:-2.15,w:r2(mw*0.68),d:r2(md-0.80),wallH:2.85},
   compound:{w:18.0,d:18.2,wallH:2.55},
   outline:rect(mw,md,0,-2.15),
   stair:{navigable:true,riser:0.18,going:0.28,side:chir}
  };
  return{lot:{w:ld.w,d:ld.d},frame:F};
 }

 function styleOf(seed,wealth,F,o){
  const opt=o==null?{}:o;
  const salvage=clampSalvage(opt.salvage);
  const enclave=normEnclave(opt.enclave);
  const M=WEALTH_MENU[wealth];

  let wall=pickW(seed,'wall',M.wall);
  let portal=pickW(seed,'portal',M.portal);
  let window=pickW(seed,'window',M.window);
  const canopy=pickW(seed,'canopy',M.canopy);
  const signage=pickW(seed,'signage',M.signage);
  const yard=pickW(seed,'yard',M.yard);

  if(F.kind==='container_shack_stack'){
   wall='corrugated_pod';
  }else if(F.kind==='hydro_vat_lean_to'){
   wall='metro_concrete_rib';
   window='alkali_hydro_window';
  }else if(F.kind==='alley_kiosk_bunker'){
   portal='shutter_counter';
  }else if(F.kind==='chopped_gothic_splice'){
   wall='soot_gothic_brick';
   portal='salvaged_lancet_portal';
   window='soot_lancet_arch';
  }else if(F.kind==='decon_airlock_row'){
   portal='decon_bulkhead';
  }else if(F.kind==='henge_faraday_tower'){
   wall='dark_alloy_plate';
   window='soot_lancet_arch';
  }else if(F.kind==='carcosa_megablock_graft'){
   wall='metro_concrete_rib';
  }else if(F.kind==='relic_syndicate_compound'){
   wall='soot_gothic_brick';
   portal='blast_gate';
  }

  const lumen=enclave==='henge'
   ?(u(seed,'lum')<.55?'violet':'teal')
   :(F.kind==='hydro_vat_lean_to'||u(seed,'lum')<.34?'alkali':(u(seed,'lum2')<.55?'amber':'teal'));

  return{
   salvage,
   enclave,
   lit:wealth!=='poor'||F.kind==='alley_kiosk_bunker'||F.kind==='hydro_vat_lean_to',
   lumen,
   maskMode:u(seed,'mask')<.5?'optic':'faraday',
   planGeom:F.planGeom,
   faraday:FARADAY_FOR_FRAME[F.kind],
   roof:ROOF_FOR_FRAME[F.kind],
   wall,portal,window,canopy,signage,yard
  };
 }

 function fill(seed,wealth,F,S){
  return{
   plan_geom:S.planGeom,
   faraday:S.faraday,
   'F.roof':S.roof,
   wall:S.wall,
   portal:S.portal,
   window:S.window,
   canopy:S.canopy,
   signage:S.signage,
   yard:S.yard
  };
 }

 function needOf(H){
  return{w:H.frame.lotW,d:H.frame.lotD,h:H.frame.targetH,front:H.wealth==='rich'?1.8:(H.wealth==='middle'?1.4:1.1)};
 }

 function extraTris(H){
  return Math.round(420+(H.style.salvage>0?H.style.salvage:0)*480)+(H.frame.storeys-1)*1450;
 }

 /* ---------------------------------------------------------------- KratorInteriors ('yusar-wheel') non-hexagonal room records */
 function interior(H){
  const F=H.frame,M=F.main;
  const wNum=H.wealth==='poor'?0.28:(H.wealth==='middle'?0.56:0.86);
  const dw=F.doorW;
  const rooms=[];

  if(H.wealth==='poor'){
   const mw=r3(M.w-0.76),md=r3(M.d-0.76);
   rooms.push({
    id:'pod_ground',kind:'yw_spoke_bunk',poly:rect(mw,md,M.cx,M.cz),y:F.plinth,h:r3(M.wallH-0.16),level:0,
    doors:[{at:[r3(M.cx),r3(M.cz+md*.5)],w:dw,to:'street'}]
   });
   if(F.kind==='container_shack_stack'&&F.upper){
    const U=F.upper,uw=r3(U.w-0.68),ud=r3(U.d-0.68);
    const y1=r3(F.plinth+M.wallH+0.20);
    rooms.push({
     id:'pod_upper',kind:'bedroom',poly:rect(uw,ud,U.cx,U.cz),y:y1,h:r3(U.wallH-0.16),level:1,
     doors:[{at:[r3(U.cx+F.chir*uw*.5),r3(U.cz)],w:1.08,to:'street'}]
    });
   }
  }else if(H.wealth==='middle'){
   if(F.kind==='decon_airlock_row'){
    const mw=r3(M.w-0.76),md=r3(M.d-0.76);
    const halfW=r3(mw*.5),cxA=r3(-F.chir*halfW*.5),cxB=r3(F.chir*halfW*.5);
    const WG=F.wing,ww=r3(WG.w-0.72),wd=r3(WG.d-0.72);
    rooms.push({
     id:'decon_clinic',kind:'yw_cyber_clinic',poly:rect(halfW,md,cxA,M.cz),y:F.plinth,h:r3(M.wallH-0.18),level:0,
     doors:[
      {at:[r3(F.airlock.cx),r3(M.cz+md*.5)],w:dw,to:'street'},
      {at:[0,r3(M.cz)],w:1.24,to:'bunk_quarters'}
     ]
    });
    rooms.push({
     id:'bunk_quarters',kind:'yw_spoke_bunk',poly:rect(halfW,md,cxB,M.cz),y:F.plinth,h:r3(M.wallH-0.18),level:0,
     doors:[
      {at:[0,r3(M.cz)],w:1.24,to:'decon_clinic'},
      {at:[r3(WG.cx),r3(M.cz+md*.5)],w:1.18,to:'airlock_store'}
     ]
    });
    rooms.push({
     id:'airlock_store',kind:'workshop',poly:rect(ww,wd,WG.cx,WG.cz),y:F.plinth,h:r3(WG.wallH-0.18),level:0,
     doors:[{at:[r3(WG.cx),r3(WG.cz-wd*.5)],w:1.18,to:'bunk_quarters'}]
    });
   }else{
    /* shibuya_cantilever_tenement & chopped_gothic_splice */
    const mw=r3(M.w-0.78),md=r3(M.d-0.78);
    rooms.push({
     id:'tenement_ground',kind:'yw_spoke_bunk',poly:rect(mw,md,M.cx,M.cz),y:F.plinth,h:r3(M.wallH-0.18),level:0,
     doors:[{at:[r3(M.cx),r3(M.cz+md*.5)],w:dw,to:'street'}]
    });
    const U=F.upper,uw=r3(U.w-0.76),ud=r3(U.d-0.76);
    const y1=r3(F.plinth+M.wallH+0.20);
    rooms.push({
     id:'tenement_upper',kind:F.kind==='chopped_gothic_splice'?'yw_cyber_clinic':'bedroom',
     poly:rect(uw,ud,U.cx,U.cz),y:y1,h:r3(U.wallH-0.18),level:1,
     doors:[{at:[r3(U.cx-F.chir*uw*.5),r3(U.cz)],w:1.16,to:'street'}]
    });
   }
  }else{
   /* rich */
   if(F.kind==='henge_faraday_tower'){
    const mw=r3(M.w-0.84),md=r3(M.d-0.84);
    const halfD=r3(md*.5),czF=r3(M.cz+halfD*.5),czB=r3(M.cz-halfD*.5);
    rooms.push({
     id:'henge_sanctum',kind:'yw_hub_sanctum',poly:rect(mw,halfD,M.cx,czF),y:F.plinth,h:r3(M.wallH-0.20),level:0,
     doors:[
      {at:[r3(M.cx),r3(czF+halfD*.5)],w:dw,to:'street'},
      {at:[r3(M.cx),r3(czF-halfD*.5)],w:1.32,to:'henge_bunk_hall'}
     ]
    });
    rooms.push({
     id:'henge_bunk_hall',kind:'yw_spoke_bunk',poly:rect(mw,halfD,M.cx,czB),y:F.plinth,h:r3(M.wallH-0.20),level:0,
     doors:[{at:[r3(M.cx),r3(czB+halfD*.5)],w:1.32,to:'henge_sanctum'}]
    });
    const U=F.upper,uw=r3(U.w-0.80),ud=r3(U.d-0.80),y1=r3(F.plinth+M.wallH+0.20);
    rooms.push({
     id:'henge_clinic_deck',kind:'yw_cyber_clinic',poly:rect(uw,ud,U.cx,U.cz),y:y1,h:r3(U.wallH-0.18),level:1,
     doors:[{at:[r3(U.cx+F.chir*uw*.5),r3(U.cz)],w:1.18,to:'street'}]
    });
    const TP=F.top,tw=r3(TP.w-0.76),td=r3(TP.d-0.76),y2=r3(y1+U.wallH+0.20);
    rooms.push({
     id:'henge_telemetry_loft',kind:'study',poly:rect(tw,td,TP.cx,TP.cz),y:y2,h:r3(TP.wallH-0.18),level:2,
     doors:[{at:[r3(TP.cx-F.chir*tw*.5),r3(TP.cz)],w:1.14,to:'street'}]
    });
   }else if(F.kind==='carcosa_megablock_graft'){
    const WL=F.leftWing,WR=F.rightWing,SB=F.skybridge;
    const rearW=r3(5.20),rearD=r3(M.d-0.76);
    const lw=r3(WL.w-0.76),ld2=r3(WL.d-0.76);
    const rw=r3(WR.w-0.76),rd2=r3(WR.d-0.76);
    rooms.push({
     id:'megablock_concourse',kind:'yw_hub_sanctum',poly:rect(rearW,rearD,0,M.cz),y:F.plinth,h:r3(M.wallH-0.20),level:0,
     doors:[
      {at:[0,r3(M.cz+rearD*.5)],w:dw,to:'street'},
      {at:[r3(-rearW*.5),r3(M.cz)],w:1.28,to:'megablock_left_wing'},
      {at:[r3(rearW*.5),r3(M.cz)],w:1.28,to:'megablock_right_wing'}
     ]
    });
    rooms.push({
     id:'megablock_left_wing',kind:'yw_spoke_bunk',poly:rect(lw,ld2,WL.cx,WL.cz),y:F.plinth,h:r3(WL.wallH-0.20),level:0,
     doors:[{at:[r3(WL.cx+lw*.5),r3(M.cz)],w:1.28,to:'megablock_concourse'}]
    });
    rooms.push({
     id:'megablock_right_wing',kind:'yw_cyber_clinic',poly:rect(rw,rd2,WR.cx,WR.cz),y:F.plinth,h:r3(WR.wallH-0.20),level:0,
     doors:[{at:[r3(WR.cx-rw*.5),r3(M.cz)],w:1.28,to:'megablock_concourse'}]
    });
    const sbW=r3(SB.w-0.76),sbD=r3(SB.d-0.76),y1=r3(F.plinth+M.wallH+0.22);
    rooms.push({
     id:'skybridge_gallery',kind:'study',poly:rect(sbW,sbD,SB.cx,SB.cz),y:y1,h:r3(SB.wallH-0.18),level:1,
     doors:[{at:[r3(SB.cx+F.chir*sbW*.5),r3(SB.cz)],w:1.18,to:'street'}]
    });
   }else{
    /* relic_syndicate_compound */
    const mw=r3(M.w-0.84),md=r3(M.d-0.84);
    const halfD=r3(md*.5),czF=r3(M.cz+halfD*.5),czB=r3(M.cz-halfD*.5);
    rooms.push({
     id:'syndicate_hall',kind:'yw_hub_sanctum',poly:rect(mw,halfD,M.cx,czF),y:F.plinth,h:r3(M.wallH-0.20),level:0,
     doors:[
      {at:[r3(M.cx),r3(czF+halfD*.5)],w:dw,to:'street'},
      {at:[r3(M.cx),r3(czF-halfD*.5)],w:1.34,to:'syndicate_bunks'}
     ]
    });
    rooms.push({
     id:'syndicate_bunks',kind:'yw_spoke_bunk',poly:rect(mw,halfD,M.cx,czB),y:F.plinth,h:r3(M.wallH-0.20),level:0,
     doors:[{at:[r3(M.cx),r3(czB+halfD*.5)],w:1.34,to:'syndicate_hall'}]
    });
    const U=F.upper,uw=r3(U.w-0.78),ud=r3(U.d-0.78),y1=r3(F.plinth+M.wallH+0.22);
    rooms.push({
     id:'capacitor_reliquary',kind:'yw_cyber_clinic',poly:rect(uw,ud,U.cx,U.cz),y:y1,h:r3(U.wallH-0.18),level:1,
     doors:[{at:[r3(U.cx+F.chir*uw*.5),r3(U.cz)],w:1.18,to:'street'}]
    });
   }
  }

  return{
   key:'ysu-mod-'+H.wealth+'@'+F.kind+'.'+H.seed+'.'+H.id,
   name:'Modular Cyberpunk Yusar '+H.wealth+' building ('+F.kind+')',
   set:'yusar-wheel',
   culture:'yusar',
   wealth:wNum,
   types:H.wealth==='rich'?['dwelling-multi']:['dwelling-single'],
   residence:true,
   house:true,
   units:1,
   lot:[F.lotW,F.lotD],
   bodies:[],
   rooms
  };
 }

 /* ---------------------------------------------------------------- validation rules */
 const RULES={
  'non-hexagonal-orthodoxy':H=>{
   const bad=[];
   const pg=H.slots&&H.slots.plan_geom;
   const fpg=H.frame&&H.frame.planGeom;
   if(pg==='hex'||String(pg).indexOf('hex')>=0||NON_HEX_PLANS.indexOf(pg)<0){
    bad.push('plan_geom must be strictly non-hexagonal Yusar plan, got '+pg);
   }
   if(fpg==='hex'||String(fpg).indexOf('hex')>=0||NON_HEX_PLANS.indexOf(fpg)<0){
    bad.push('frame.planGeom must be strictly non-hexagonal, got '+fpg);
   }
   if(Array.isArray(H.frame&&H.frame.outline)&&H.frame.outline.length===6){
    bad.push('6-sided hexagonal outline forbidden in Yusar');
   }
   const rms=H.interior&&H.interior.rooms?H.interior.rooms:[];
   for(let i=0;i<rms.length;i++){
    const pl=rms[i]&&rms[i].poly;
    if(Array.isArray(pl)&&pl.length===6){
     bad.push('room '+rms[i].id+' uses 6-sided hexagonal polygon');
    }
   }
   return bad;
  },
  'wealth-menu':H=>{
   const bad=[];
   for(const k in H.slots){
    const P0=PARTS[H.slots[k]];
    if(!P0)bad.push(k+': unknown part '+H.slots[k]);
    else if(P0.wealth.indexOf(H.wealth)<0)bad.push(k+': '+H.slots[k]+' disallowed on '+H.wealth);
   }
   if(FRAMES_BY_WEALTH[H.wealth].indexOf(H.frame.kind)<0){
    bad.push('frame '+H.frame.kind+' disallowed on '+H.wealth);
   }
   return bad;
  },
  'salvage-and-enclave-bounds':H=>{
   const bad=[];
   const s=H.style.salvage;
   if(typeof s!=='number'||!isFinite(s)||s<0||s>1){
    bad.push('style.salvage must be finite in [0, 1], got '+s);
   }
   if(ENCLAVES.indexOf(H.style.enclave)<0){
    bad.push('style.enclave unknown: '+H.style.enclave);
   }
   return bad;
  },
  'acid-rain-plinth-clearance':H=>{
   const p=H.frame.plinth;
   if(typeof p!=='number'||p<0.40){
    return['plinth '+p+' < pH 2.5 acid-runoff splash floor 0.40 m'];
   }
   return[];
  },
  'upper-deck-navigable-stair':H=>{
   const F=H.frame;
   if(F.storeys>1){
    if(!F.stair||!F.stair.navigable)return[F.kind+' requires navigable exterior steel stair'];
    if(F.stair.riser>0.205||F.stair.going<0.255)return['stair geometry out of navigable bounds'];
   }
   return[];
  },
  'faraday-tier-lock':H=>{
   const bad=[];
   const fd=PARTS[H.slots.faraday],rf=PARTS[H.slots['F.roof']],pt=PARTS[H.slots.portal];
   if(H.wealth!=='rich'){
    if(fd&&fd.fullCage)bad.push('full exterior copper Faraday exocage restricted to rich Hierophant/broker tier');
    if(rf&&(rf.coronaCrown||rf.substation))bad.push('HV substation / corona tower crown restricted to rich tier');
    if(pt&&pt.blastGate)bad.push('compound blast-gate restricted to rich tier');
   }
   return bad;
  },
  'triangle-cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' > cap '+CAP[H.wealth]]:[]
 };

 const ENGINE=KMH.create({
  name:'YSUMOD',
  kitId:'yusar',
  idPrefix:'ysu-mod-',
  defaultWealth:'middle',
  parts:PARTS,
  wealth:WEALTH_MENU,
  cap:CAP,
  frameTris:FRAME_TRIS,
  lockedSlots:LOCKED_SLOTS,
  graftSlots:GRAFT_SLOTS,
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
   const gs=gk.length?'~'+gk.map(k=>k+'='+H.grafts[k]).join(','):'';
   return[H.wealth,F.kind,F.planGeom,S.enclave,F.chir,F.plinth,F.main.w+'x'+F.main.d,'s'+r2(S.salvage),sk].join('|')+gs;
  }
 });

 ENGINE.DEFAULT_SALVAGE=DEFAULT_SALVAGE;
 ENGINE.ENCLAVES=ENCLAVES;
 ENGINE.NON_HEX_PLANS=NON_HEX_PLANS;
 ENGINE.WEALTHS=['poor','middle','rich'];
 ENGINE.FRAMES_BY_WEALTH=FRAMES_BY_WEALTH;
 return ENGINE;
})();
if(typeof module!=='undefined')module.exports=YSUMOD;
