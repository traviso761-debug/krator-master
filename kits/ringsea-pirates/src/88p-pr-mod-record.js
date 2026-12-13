/* ================================================================= RING SEA PIRATES: modular houses, the record (88p)
   [G data]: plain records and pure functions on core/modhouse (KMODHOUSE.create); no three.js, no DOM, no || numeric defaults.
   Kit ID: 'ringsea-pirates' (Ring Sea Pirate Settlements — Noah's Regret beach, Boiling Bay, outlaw corsair coves).
   Covers:
     1. Salvage Dial o.salvage in [0, 1] (default 0.68) + Cultural Motif Bias o.motif ('balanced' | 'marr' | 'hykkousoi' | 'islander').
     2. Twelve Procedural Massings across 3 tiers:
        - poor:   upturned_skiff_hovel, outrigger_pile_shack, barnacle_shell_lean_to, barrel_tarp_berth
        - middle: sawn_stern_shophouse, marr_arcade_bodega, hyk_rib_conch_house, lanong_prow_longhouse
        - rich:   catamaran_prow_hall, galleon_poop_manor, tri_fleet_syndicate_villa, boiling_bay_wrecker_keep
     3. Locked Identity Slots: ['frame', 'F.roof', 'portal', 'wall'].
     4. Opt-In Cross-Kit Accent Grafts: G.awning, G.window, G.parapet, G.yard supporting Marr, Hykkousoi, Islanders,
        Ring Sea Pirates, Iziz Vernacular, and Shell donors (PRESET_POLICIES.noahs_regret_beach, corsair_cove_enclave, boiling_bay_wreckers). */
const PIRMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 if(typeof KMH.PRESET_POLICIES==='undefined'&&typeof require==='function'){
  require('../../../core/modhouse/20-modhouse-donors.js');
 }
 const{u,pickW,rng,r2,r3,rect}=KMH;

 const DEFAULT_SALVAGE=0.68;
 const MOTIFS=['balanced','marr','hykkousoi','islander'];
 const ALL_MOTIFS=['balanced','marr','hykkousoi','islander','hookfleet'];
 const ALL=['poor','middle','rich'],MR=['middle','rich'],PM=['poor','middle'];

 const FRAMES_BY_WEALTH={
  poor:['upturned_skiff_hovel','outrigger_pile_shack','barnacle_shell_lean_to','barrel_tarp_berth'],
  middle:['sawn_stern_shophouse','marr_arcade_bodega','hyk_rib_conch_house','lanong_prow_longhouse'],
  rich:['catamaran_prow_hall','galleon_poop_manor','tri_fleet_syndicate_villa','boiling_bay_wrecker_keep']
 };

 const LOT_DIMS={
  poor:{w:11.6,d:12.0,h:6.6},
  middle:{w:15.2,d:15.8,h:9.6},
  rich:{w:20.4,d:21.2,h:13.6}
 };

 const CAP={poor:28000,middle:46000,rich:72000};
 const FRAME_TRIS={
  upturned_skiff_hovel:3200,
  outrigger_pile_shack:3400,
  barnacle_shell_lean_to:3100,
  barrel_tarp_berth:2900,
  sawn_stern_shophouse:6400,
  marr_arcade_bodega:6200,
  hyk_rib_conch_house:6600,
  lanong_prow_longhouse:6100,
  catamaran_prow_hall:10800,
  galleon_poop_manor:11400,
  tri_fleet_syndicate_villa:11800,
  boiling_bay_wrecker_keep:10600
 };

 const PARTS={
  /* Wall & hull cladding modes (locked slot wall) */
  coral_rag:             {slot:'wall',wealth:ALL,tris:260,mk:'coral',name:'rough intertidal coral-rag limestone & tarred ship quoins'},
  salvage_hull_planks:   {slot:'wall',wealth:ALL,tris:280,mk:'hull',hookfleet:true,name:'stolen carvel/clinker ship-hull planking & antifouling strakes'},
  bamboo_pandanus:       {slot:'wall',wealth:PM,tris:240,mk:'patMat',islander:true,name:'split bamboo & plaited Islander pandanus diamond mats'},
  plaster_marr:          {slot:'wall',wealth:MR,tris:300,mk:'plaster',marr:true,name:'limewashed Porta Marr ochre/coral stucco & volcanic cantera quoins'},
  shell_barnacle:        {slot:'wall',wealth:ALL,tris:340,mk:'hkShell',hyk:true,name:'grown Hykkousoi mollusc-shell, coral & barnacle crust'},
  basalt_iron_clad:      {slot:'wall',wealth:['rich'],tris:380,mk:'stone',wrecker:true,hookfleet:true,name:'vesicular volcanic basalt hung with salvaged ship-iron plates'},

  /* Primary roofs & crowns (locked slot F.roof) */
  hull_clinker_skiff:    {slot:'F.roof',wealth:['poor'],tris:1280,hullRoof:true,hookfleet:true,name:'upturned clinker skiff hull roof with exposed interior ribs'},
  gonjong_tin_thatch:    {slot:'F.roof',wealth:['poor'],tris:1120,islander:true,name:'tin-patched Islander horned palm-thatch saddle roof'},
  chalk_shell_dome:      {slot:'F.roof',wealth:['poor'],tris:1180,hyk:true,name:'barnacled chalky Hykkousoi lens-set shell dome'},
  patched_tanja_roof:    {slot:'F.roof',wealth:['poor'],tris:960,name:'catenary shot-patched tanja sailcloth roof over mast spars'},

  sawn_galleon_poop:     {slot:'F.roof',wealth:['middle'],tris:1920,sternCastle:true,hookfleet:true,name:'sawn galleon stern-castle loft & upturned boat ridge'},
  inverted_longboat_tile:{slot:'F.roof',wealth:['middle'],tris:1680,marr:true,hullRoof:true,name:'Marr barrel-tile eaves crowned by an inverted ship longboat'},
  grown_conch_vault:     {slot:'F.roof',wealth:['middle'],tris:1840,hyk:true,name:'grown Hykkousoi conch-shell vault with sea-glass lenses'},
  gonjong_saddle_prow:   {slot:'F.roof',wealth:['middle'],tris:1740,islander:true,name:'soaring West Islander gonjong horned saddle-prow roof'},

  catamaran_twin_hull_roof:{slot:'F.roof',wealth:['rich'],tris:2860,hullRoof:true,catamaran:true,hookfleet:true,name:'great upturned war-hull roof spanning twin catamaran hulls'},
  hyk_galleon_aftcastle: {slot:'F.roof',wealth:['rich'],tris:3120,hyk:true,sternCastle:true,name:'captured three-tier blue-and-gold Hykkousoi galleon aftcastle'},
  tri_fleet_compound_crown:{slot:'F.roof',wealth:['rich'],tris:2940,hookfleet:true,name:'Marr tile wing, Hykkousoi nacre shell dome & Islander horned hall crown'},
  sulfur_beacon_crown:   {slot:'F.roof',wealth:['rich'],tris:2780,wrecker:true,name:'iron-plated lantaka parapet & Boiling Bay sulfur beacon turret'},

  /* Entrance portals (locked slot portal) */
  ship_bulkhead:         {slot:'portal',wealth:ALL,tris:340,hookfleet:true,name:'tarred ship-knee bulkhead doorway with brass ship bell'},
  islander_ancestor_posts:{slot:'portal',wealth:ALL,tris:390,islander:true,name:'red-black-white carved Islander ancestor jambs & white moon lintel'},
  marr_cantera_azulejo:  {slot:'portal',wealth:MR,tris:440,marr:true,name:'Spanish-Colonial volcanic cantera arch & looted azulejo splash'},
  hyk_nacre_lip:         {slot:'portal',wealth:MR,tris:460,hyk:true,nacre:true,name:'grown cream shell & iridescent mother-of-pearl lipped doorway'},
  iron_vault_hatch:      {slot:'portal',wealth:['rich'],tris:420,wrecker:true,hookfleet:true,name:'riveted hull-iron strongroom collar & heavy padlock'},

  /* Windows & portholes */
  gunport_shutter:       {slot:'window',wealth:ALL,tris:220,hookfleet:true,name:'propped red-lined ship gunport shutter'},
  bamboo_louvre_win:     {slot:'window',wealth:PM,tris:170,islander:true,name:'lashed split-bamboo & pandanus mat shuttered window'},
  hyk_shell_porthole:    {slot:'window',wealth:ALL,tris:230,hyk:true,name:'raised-lip mollusc-shell & abalone porthole'},
  marr_reja_window:      {slot:'window',wealth:MR,tris:260,marr:true,name:'charcoal wrought-iron Marr reja belly-grille window'},
  ships_wheel_rose:      {slot:'window',wealth:['rich'],tris:440,wheelOculus:true,hookfleet:true,name:'eight-spoke mahogany & brass ship-helm rose oculus'},

  /* Porches, galleries & bowsprit rigs */
  rig_bowsprit_boom:     {slot:'rig',wealth:ALL,tris:320,hookfleet:true,name:'projecting raked ship bowsprit with pulley & hooded storm-lantern'},
  rig_patched_tanja:     {slot:'rig',wealth:ALL,tris:360,name:'shot-patched tanja sailcloth porch awning on bamboo/teak spars'},
  marr_iron_gallery:     {slot:'rig',wealth:MR,tris:520,marr:true,name:'salvaged New Orleans wrought-iron lacework balcony'},
  hyk_bone_rib_porch:    {slot:'rig',wealth:MR,tris:490,hyk:true,name:'parabolic sea-beast bone-rib & stretched shell porch'},
  outrigger_veranda:     {slot:'rig',wealth:ALL,tris:380,islander:true,name:'lashed bamboo outrigger-boom & net-drying porch rail'},

  /* Emblems, flags & roof crests */
  hooked_sun_jack:       {slot:'crest',wealth:ALL,tris:260,hookfleet:true,name:'Gold-on-Black 8-grapnel Hooked-Sun pirate jack'},
  white_moon_shield:     {slot:'crest',wealth:ALL,tris:220,islander:true,name:'Islander White Moon roundel & captured shield trophies'},
  azulejo_parapet_urns:  {slot:'crest',wealth:MR,tris:290,marr:true,name:'looted Porta Marr glazed azulejo urns & iron hoist hook'},
  hyk_conch_nacre_spire: {slot:'crest',wealth:['rich'],tris:460,hyk:true,nacre:true,name:'twisted mother-of-pearl urchin spire & gilded galleon scroll'},
  lantaka_swivel_battery:{slot:'crest',wealth:['rich'],tris:520,lantaka:true,hookfleet:true,name:'twin rail-mounted bronze sea-dragon lantaka swivel guns'},

  /* Beach & wharfside yard salvage */
  grog_casks_and_rope:   {slot:'yard',wealth:ALL,tris:260,name:'coopered grog puncheons & coiled tarred hawser bollard'},
  outrigger_canoe_rack:  {slot:'yard',wealth:PM,tris:280,islander:true,name:'beached outrigger float rack & drying fish-nets'},
  amphora_and_barnacles: {slot:'yard',wealth:ALL,tris:270,hyk:true,name:'barnacled Tethyan wine amphorae & shell-lamp sconce'},
  capstan_and_anchor:    {slot:'yard',wealth:MR,tris:380,hookfleet:true,name:'salvaged ship capstan with bars & forged iron kedge anchor'}
 };

 const ROOF_FOR_FRAME={
  upturned_skiff_hovel:'hull_clinker_skiff',
  outrigger_pile_shack:'gonjong_tin_thatch',
  barnacle_shell_lean_to:'chalk_shell_dome',
  barrel_tarp_berth:'patched_tanja_roof',
  sawn_stern_shophouse:'sawn_galleon_poop',
  marr_arcade_bodega:'inverted_longboat_tile',
  hyk_rib_conch_house:'grown_conch_vault',
  lanong_prow_longhouse:'gonjong_saddle_prow',
  catamaran_prow_hall:'catamaran_twin_hull_roof',
  galleon_poop_manor:'hyk_galleon_aftcastle',
  tri_fleet_syndicate_villa:'tri_fleet_compound_crown',
  boiling_bay_wrecker_keep:'sulfur_beacon_crown'
 };

 const WEALTH_MENU={
  poor:{
   frame:[['upturned_skiff_hovel',4],['outrigger_pile_shack',3],['barnacle_shell_lean_to',3],['barrel_tarp_berth',3]],
   wall:[['coral_rag',4],['salvage_hull_planks',4],['bamboo_pandanus',3],['shell_barnacle',2]],
   portal:[['ship_bulkhead',6],['islander_ancestor_posts',4]],
   window:[['gunport_shutter',5],['bamboo_louvre_win',3],['hyk_shell_porthole',3]],
   rig:[['rig_bowsprit_boom',4],['rig_patched_tanja',4],['outrigger_veranda',3]],
   crest:[['hooked_sun_jack',6],['white_moon_shield',4]],
   yard:[['grog_casks_and_rope',5],['outrigger_canoe_rack',4],['amphora_and_barnacles',3]]
  },
  middle:{
   frame:[['sawn_stern_shophouse',4],['marr_arcade_bodega',3],['hyk_rib_conch_house',3],['lanong_prow_longhouse',3]],
   wall:[['coral_rag',3],['salvage_hull_planks',3],['plaster_marr',3],['shell_barnacle',3],['bamboo_pandanus',2]],
   portal:[['ship_bulkhead',4],['marr_cantera_azulejo',3],['hyk_nacre_lip',3],['islander_ancestor_posts',3]],
   window:[['gunport_shutter',4],['marr_reja_window',3],['hyk_shell_porthole',3],['bamboo_louvre_win',2]],
   rig:[['rig_bowsprit_boom',3],['rig_patched_tanja',3],['marr_iron_gallery',3],['hyk_bone_rib_porch',3],['outrigger_veranda',2]],
   crest:[['hooked_sun_jack',5],['white_moon_shield',3],['azulejo_parapet_urns',3]],
   yard:[['capstan_and_anchor',5],['grog_casks_and_rope',4],['amphora_and_barnacles',3],['outrigger_canoe_rack',2]]
  },
  rich:{
   frame:[['catamaran_prow_hall',4],['galleon_poop_manor',3],['tri_fleet_syndicate_villa',3],['boiling_bay_wrecker_keep',3]],
   wall:[['salvage_hull_planks',3],['plaster_marr',3],['shell_barnacle',3],['basalt_iron_clad',3],['coral_rag',2]],
   portal:[['marr_cantera_azulejo',3],['hyk_nacre_lip',3],['iron_vault_hatch',3],['islander_ancestor_posts',2],['ship_bulkhead',2]],
   window:[['ships_wheel_rose',5],['marr_reja_window',3],['hyk_shell_porthole',3],['gunport_shutter',3]],
   rig:[['marr_iron_gallery',4],['hyk_bone_rib_porch',3],['rig_bowsprit_boom',3],['rig_patched_tanja',2],['outrigger_veranda',2]],
   crest:[['lantaka_swivel_battery',5],['hyk_conch_nacre_spire',4],['hooked_sun_jack',4],['azulejo_parapet_urns',2]],
   yard:[['capstan_and_anchor',6],['grog_casks_and_rope',3],['amphora_and_barnacles',3]]
  }
 };

 const LOCKED_SLOTS=['frame','F.roof','portal','wall'];
 const PIR_DONORS=['marr','hykkousoi','islanders','iziz-vernacular','shell'];
 const GRAFT_SLOTS={
  'G.awning': {category:'awning',        allowDonors:PIR_DONORS},
  'G.window': {category:'window_grill',  allowDonors:PIR_DONORS},
  'G.parapet':{category:'parapet_accent',allowDonors:PIR_DONORS},
  'G.yard':   {category:'yard_dress',    allowDonors:PIR_DONORS}
 };

 function clampSalvage(v){
  if(v==null)return DEFAULT_SALVAGE;
  const n=+v;
  if(!isFinite(n))return DEFAULT_SALVAGE;
  return n<0?0:(n>1?1:n);
 }

 function normMotif(m){
  if(m==='marr'||m==='hykkousoi'||m==='islander'||m==='hookfleet'||m==='balanced')return m;
  return 'balanced';
 }

 function motifFrameMenu(wealth,motif){
  if(motif==='marr'){
   if(wealth==='poor')return[['upturned_skiff_hovel',5],['barrel_tarp_berth',4],['outrigger_pile_shack',1],['barnacle_shell_lean_to',1]];
   if(wealth==='middle')return[['marr_arcade_bodega',8],['sawn_stern_shophouse',3],['hyk_rib_conch_house',1],['lanong_prow_longhouse',1]];
   return[['galleon_poop_manor',5],['tri_fleet_syndicate_villa',5],['catamaran_prow_hall',2],['boiling_bay_wrecker_keep',2]];
  }
  if(motif==='hykkousoi'){
   if(wealth==='poor')return[['barnacle_shell_lean_to',7],['upturned_skiff_hovel',3],['barrel_tarp_berth',2],['outrigger_pile_shack',1]];
   if(wealth==='middle')return[['hyk_rib_conch_house',8],['sawn_stern_shophouse',3],['marr_arcade_bodega',1],['lanong_prow_longhouse',1]];
   return[['galleon_poop_manor',6],['tri_fleet_syndicate_villa',4],['boiling_bay_wrecker_keep',2],['catamaran_prow_hall',2]];
  }
  if(motif==='islander'){
   if(wealth==='poor')return[['outrigger_pile_shack',7],['upturned_skiff_hovel',3],['barrel_tarp_berth',2],['barnacle_shell_lean_to',1]];
   if(wealth==='middle')return[['lanong_prow_longhouse',8],['sawn_stern_shophouse',3],['marr_arcade_bodega',1],['hyk_rib_conch_house',1]];
   return[['catamaran_prow_hall',6],['tri_fleet_syndicate_villa',5],['galleon_poop_manor',1],['boiling_bay_wrecker_keep',2]];
  }
  if(motif==='hookfleet'){
   if(wealth==='poor')return[['upturned_skiff_hovel',7],['barrel_tarp_berth',3],['outrigger_pile_shack',2],['barnacle_shell_lean_to',1]];
   if(wealth==='middle')return[['sawn_stern_shophouse',8],['marr_arcade_bodega',3],['lanong_prow_longhouse',2],['hyk_rib_conch_house',1]];
   return[['catamaran_prow_hall',6],['tri_fleet_syndicate_villa',4],['boiling_bay_wrecker_keep',3],['galleon_poop_manor',2]];
  }
  return WEALTH_MENU[wealth].frame;
 }

 function biasMenu(menu,motif){
  if(motif==='balanced')return menu;
  return menu.map(pair=>{
   const pk=pair[0],w=pair[1],P0=PARTS[pk];
   if(!P0)return pair;
   if(motif==='marr'&&P0.marr)return[pk,w*3];
   if(motif==='hykkousoi'&&P0.hyk)return[pk,w*3];
   if(motif==='islander'&&P0.islander)return[pk,w*3];
   if(motif==='hookfleet'&&P0.hookfleet)return[pk,w*3];
   return pair;
  });
 }

 function frameOf(seed,wealth,kind0,o){
  const opt=o==null?{}:o;
  const motif=normMotif(opt.motif);
  const allowed=FRAMES_BY_WEALTH[wealth];
  const forced=(opt.frame!=null&&allowed.indexOf(String(opt.frame))>=0)?String(opt.frame):null;
  const kind=forced?forced:(motif!=='balanced'?pickW(seed,'mframe',motifFrameMenu(wealth,motif)):(allowed.indexOf(kind0)>=0?kind0:allowed[0]));
  const chir=u(seed,'chir')<.5?-1:1;
  const ld=LOT_DIMS[wealth];
  const isPile=(kind==='outrigger_pile_shack'||kind==='lanong_prow_longhouse');
  const plinth=r2(isPile?rng(seed,'plinth',0.80,0.98):rng(seed,'plinth',0.46,0.64));

  if(wealth==='poor'){
   const mw=r2(rng(seed,'mw',6.6,7.6)),md=r2(rng(seed,'md',6.2,7.2));
   const F={
    kind,wealth,chir,plinth,storeys:1,doorW:1.28,doorH:2.12,
    lotW:ld.w,lotD:ld.d,targetH:ld.h,
    main:{cx:r2(chir*0.25),cz:-0.45,w:mw,d:md,wallH:2.85},
    stair:null
   };
   return{lot:{w:ld.w,d:ld.d},frame:F};
  }

  if(wealth==='middle'){
   const twoSt=(kind==='sawn_stern_shophouse'||kind==='marr_arcade_bodega');
   const mw=r2(rng(seed,'mw',9.4,10.6)),md=r2(rng(seed,'md',8.2,9.2));
   const upperH=twoSt?2.55:0;
   const F={
    kind,wealth,chir,plinth,storeys:twoSt?2:1,doorW:1.45,doorH:2.28,
    lotW:ld.w,lotD:ld.d,targetH:ld.h,
    main:{cx:0,cz:-0.65,w:mw,d:md,wallH:3.35,upperH},
    stair:twoSt?{navigable:true,riser:0.18,going:0.28,side:chir}:null
   };
   return{lot:{w:ld.w,d:ld.d},frame:F};
  }

  /* rich */
  const twoSt=(kind==='galleon_poop_manor'||kind==='catamaran_prow_hall'||kind==='boiling_bay_wrecker_keep');
  const isVilla=(kind==='tri_fleet_syndicate_villa');
  const mw=r2(rng(seed,'mw',13.2,14.6));
  const md=r2(isVilla?rng(seed,'md',8.4,9.0):rng(seed,'md',10.4,11.6));
  const mainCz=isVilla?-2.75:-0.85;
  const wingW=5.6,wingD=5.5;
  const wingCx=r2(chir*(mw*.5-wingW*.5));
  const wingCz=r2(mainCz+md*.5+wingD*.5);
  const F={
   kind,wealth,chir,plinth,storeys:twoSt?2:1,doorW:1.62,doorH:2.42,
   lotW:ld.w,lotD:ld.d,targetH:ld.h,
   main:{cx:0,cz:mainCz,w:mw,d:md,wallH:3.75,upperH:twoSt?2.85:0},
   wing:isVilla?{cx:wingCx,cz:wingCz,w:wingW,d:wingD,wallH:3.75}:null,
   stair:twoSt?{navigable:true,riser:0.18,going:0.28,side:chir}:null
  };
  return{lot:{w:ld.w,d:ld.d},frame:F};
 }

 function styleOf(seed,wealth,F,o){
  const opt=o==null?{}:o;
  const salvage=clampSalvage(opt.salvage);
  const motif=normMotif(opt.motif);
  const M=WEALTH_MENU[wealth];
  const lit=(wealth==='rich'||F.kind==='sawn_stern_shophouse'||F.kind==='marr_arcade_bodega');

  let wall=pickW(seed,'wall',biasMenu(M.wall,motif));
  let portal=pickW(seed,'portal',biasMenu(M.portal,motif));
  const window=pickW(seed,'window',biasMenu(M.window,motif));
  let rig=pickW(seed,'rig',biasMenu(M.rig,motif));
  const crest=pickW(seed,'crest',biasMenu(M.crest,motif));
  const yard=pickW(seed,'yard',biasMenu(M.yard,motif));

  if(F.kind==='marr_arcade_bodega'&&wealth!=='poor'){
   wall='plaster_marr';
   portal='marr_cantera_azulejo';
   if(rig==='hyk_bone_rib_porch'||rig==='outrigger_veranda')rig='marr_iron_gallery';
  }else if(F.kind==='hyk_rib_conch_house'||F.kind==='barnacle_shell_lean_to'){
   wall='shell_barnacle';
   if(wealth!=='poor')portal='hyk_nacre_lip';
   if(rig==='outrigger_veranda'||rig==='marr_iron_gallery')rig=wealth==='poor'?'rig_patched_tanja':'hyk_bone_rib_porch';
  }else if(F.kind==='outrigger_pile_shack'){
   wall='bamboo_pandanus';
   portal='islander_ancestor_posts';
   if(rig==='hyk_bone_rib_porch'||rig==='marr_iron_gallery')rig='outrigger_veranda';
  }else if(F.kind==='lanong_prow_longhouse'){
   if(wall==='shell_barnacle'||wall==='plaster_marr')wall='salvage_hull_planks';
   portal='islander_ancestor_posts';
   if(rig==='hyk_bone_rib_porch'||rig==='marr_iron_gallery')rig='outrigger_veranda';
  }else if(F.kind==='sawn_stern_shophouse'||F.kind==='catamaran_prow_hall'){
   if(rig==='hyk_bone_rib_porch'||rig==='outrigger_veranda')rig='rig_bowsprit_boom';
  }else if(F.kind==='tri_fleet_syndicate_villa'){
   if(motif==='islander'){
    wall='salvage_hull_planks';portal='islander_ancestor_posts';
    if(rig==='hyk_bone_rib_porch'||rig==='marr_iron_gallery')rig='outrigger_veranda';
   }else if(motif==='hykkousoi'){
    wall='shell_barnacle';portal='hyk_nacre_lip';
    if(rig==='outrigger_veranda'||rig==='marr_iron_gallery')rig='hyk_bone_rib_porch';
   }else{
    wall=motif==='hookfleet'?'salvage_hull_planks':'plaster_marr';
    portal=motif==='hookfleet'?'ship_bulkhead':'marr_cantera_azulejo';
    if(rig==='hyk_bone_rib_porch'||rig==='outrigger_veranda')rig='rig_patched_tanja';
   }
  }else if(F.kind==='boiling_bay_wrecker_keep'){
   wall='basalt_iron_clad';
   portal='iron_vault_hatch';
   if(rig==='hyk_bone_rib_porch'||rig==='outrigger_veranda')rig='rig_bowsprit_boom';
  }

  return{
   salvage,
   motif,
   lit,
   antifoul:u(seed,'antifoul')<.52,
   sulfur:F.kind==='boiling_bay_wrecker_keep'||(wealth!=='poor'&&u(seed,'sulfur')<.24),
   roof:ROOF_FOR_FRAME[F.kind],
   wall,portal,window,rig,crest,yard
  };
 }

 function fill(seed,wealth,F,S){
  return{
   'F.roof':S.roof,
   wall:S.wall,
   portal:S.portal,
   window:S.window,
   rig:S.rig,
   crest:S.crest,
   yard:S.yard
  };
 }

 function needOf(H){
  return{w:H.frame.lotW,d:H.frame.lotD,h:H.frame.targetH,front:H.wealth==='rich'?1.8:(H.wealth==='middle'?1.4:1.1)};
 }

 function extraTris(H){
  return Math.round(320+(H.style.salvage>0?H.style.salvage:0)*420)+(H.frame.storeys>1?1200:0);
 }

 /* ---------------------------------------------------------------- KratorInteriors ('noahs-regret' / 'hookfleet') room records */
 function interior(H){
  const F=H.frame,M=F.main,S=H.style,isHf=S.motif==='hookfleet';
  const wNum=H.wealth==='poor'?0.24:(H.wealth==='middle'?0.52:0.84);
  const mw=r3(M.w-0.84),md=r3(M.d-0.84),dw=F.doorW;
  const rooms=[];

  if(H.wealth==='poor'){
   const kind=isHf
    ?((F.kind==='barrel_tarp_berth'||F.kind==='upturned_skiff_hovel')?'hf_salvage_barracks':'hf_factor_home')
    :((F.kind==='barrel_tarp_berth'||F.kind==='upturned_skiff_hovel')?'bunkroom':'cottage');
   rooms.push({
    id:'shanty_main',kind,poly:rect(mw,md,M.cx,M.cz),y:F.plinth,h:r3(M.wallH-0.16),level:0,
    doors:[{at:[r3(M.cx),r3(M.cz+md*.5)],w:dw,to:'street'}]
   });
  }else if(H.wealth==='middle'){
   if(F.storeys===2){
    rooms.push({
     id:'corsair_ground',kind:isHf?(F.kind==='marr_arcade_bodega'?'hf_ranjrum_taproom':'hf_chart_house'):(F.kind==='marr_arcade_bodega'?'mess':'living'),
     poly:rect(mw,md,M.cx,M.cz),y:F.plinth,h:r3(M.wallH-0.20),level:0,
     doors:[{at:[r3(M.cx),r3(M.cz+md*.5)],w:dw,to:'street'}]
    });
    const uw=r3(mw*0.66),ud=r3(md-0.44),ucx=r3(M.cx+F.chir*(mw-uw)*.5);
    rooms.push({
     id:'stern_loft',kind:isHf?'hf_factor_home':'bedroom',
     poly:rect(uw,ud,ucx,M.cz),y:r3(F.plinth+M.wallH+0.20),h:r3(M.upperH-0.18),level:1,
     doors:[{at:[r3(ucx+F.chir*uw*.5),r3(M.cz)],w:1.18,to:'street'}]
    });
   }else{
    const halfD=r3(md*.5),czF=r3(M.cz+halfD*.5),czB=r3(M.cz-halfD*.5);
    rooms.push({
     id:'hall_front',kind:isHf?'hf_chart_house':'living',poly:rect(mw,halfD,M.cx,czF),y:F.plinth,h:r3(M.wallH-0.18),level:0,
     doors:[
      {at:[r3(M.cx),r3(czF+halfD*.5)],w:dw,to:'street'},
      {at:[r3(M.cx),r3(czF-halfD*.5)],w:1.25,to:'berth_back'}
     ]
    });
    rooms.push({
     id:'berth_back',kind:'bedroom',poly:rect(mw,halfD,M.cx,czB),y:F.plinth,h:r3(M.wallH-0.18),level:0,
     doors:[{at:[r3(M.cx),r3(czB+halfD*.5)],w:1.25,to:'hall_front'}]
    });
   }
  }else{
   /* rich */
   if(F.kind==='catamaran_prow_hall'){
    const wingW=r3(mw*0.36),bridgeW=r3(mw-wingW*2);
    const cxL=r3(M.cx-(bridgeW*.5+wingW*.5)),cxR=r3(M.cx+(bridgeW*.5+wingW*.5));
    rooms.push({
     id:'cat_bridge_hall',kind:isHf?'hf_prize_court':'pir_captain_cabin',poly:rect(bridgeW,md,M.cx,M.cz),y:F.plinth,h:r3(M.wallH-0.20),level:0,
     doors:[
      {at:[r3(M.cx),r3(M.cz+md*.5)],w:dw,to:'street'},
      {at:[r3(M.cx-bridgeW*.5),r3(M.cz)],w:1.30,to:'cat_port_hull'},
      {at:[r3(M.cx+bridgeW*.5),r3(M.cz)],w:1.30,to:'cat_starboard_hull'}
     ]
    });
    rooms.push({
     id:'cat_port_hull',kind:isHf?'hf_salvage_barracks':'crew',poly:rect(wingW,md,cxL,M.cz),y:F.plinth,h:r3(M.wallH-0.20),level:0,
     doors:[{at:[r3(cxL+wingW*.5),r3(M.cz)],w:1.30,to:'cat_bridge_hall'}]
    });
    rooms.push({
     id:'cat_starboard_hull',kind:'bedroom',poly:rect(wingW,md,cxR,M.cz),y:F.plinth,h:r3(M.wallH-0.20),level:0,
     doors:[{at:[r3(cxR-wingW*.5),r3(M.cz)],w:1.30,to:'cat_bridge_hall'}]
    });
    const uw=r3(mw*0.58),ud=r3(md*0.64);
    rooms.push({
     id:'cat_command_deck',kind:isHf?'hf_chart_house':'pir_prize_vault',poly:rect(uw,ud,M.cx,M.cz),y:r3(F.plinth+M.wallH+0.22),h:r3(M.upperH-0.20),level:1,
     doors:[{at:[r3(M.cx+F.chir*uw*.5),r3(M.cz)],w:1.20,to:'street'}]
    });
   }else if(F.kind==='tri_fleet_syndicate_villa'){
    const halfW=r3(mw*.5),cxHall=r3(M.cx-F.chir*halfW*.5),cxQuar=r3(M.cx+F.chir*halfW*.5);
    rooms.push({
     id:'syndicate_hall',kind:isHf?'hf_prize_court':'pir_captain_cabin',poly:rect(halfW,md,cxHall,M.cz),y:F.plinth,h:r3(M.wallH-0.20),level:0,
     doors:[
      {at:[r3(cxHall),r3(M.cz+md*.5)],w:1.50,to:'street'},
      {at:[r3(cxHall+F.chir*halfW*.5),r3(M.cz)],w:1.35,to:'syndicate_quarters'}
     ]
    });
    rooms.push({
     id:'syndicate_quarters',kind:'bedroom',poly:rect(halfW,md,cxQuar,M.cz),y:F.plinth,h:r3(M.wallH-0.20),level:0,
     doors:[{at:[r3(cxQuar-F.chir*halfW*.5),r3(M.cz)],w:1.35,to:'syndicate_hall'}]
    });
    const WG=F.wing,ww=r3(WG.w-0.76),wd=r3(WG.d-0.76);
    rooms.push({
     id:'marr_wing_bodega',kind:isHf?'hf_chart_house':'pir_prize_vault',poly:rect(ww,wd,WG.cx,WG.cz),y:F.plinth,h:r3(WG.wallH-0.20),level:0,
     doors:[{at:[r3(WG.cx-F.chir*ww*.5),r3(WG.cz)],w:1.30,to:'street'}]
    });
   }else{
    /* galleon_poop_manor & boiling_bay_wrecker_keep */
    const halfW=r3(mw*.5),cxL=r3(M.cx-halfW*.5),cxR=r3(M.cx+halfW*.5);
    rooms.push({
     id:'manor_wardroom',kind:isHf?'hf_prize_court':'pir_captain_cabin',poly:rect(halfW,md,cxL,M.cz),y:F.plinth,h:r3(M.wallH-0.20),level:0,
     doors:[
      {at:[r3(cxL),r3(M.cz+md*.5)],w:dw,to:'street'},
      {at:[r3(cxL+halfW*.5),r3(M.cz)],w:1.35,to:'manor_berths'}
     ]
    });
    rooms.push({
     id:'manor_berths',kind:'bedroom',poly:rect(halfW,md,cxR,M.cz),y:F.plinth,h:r3(M.wallH-0.20),level:0,
     doors:[{at:[r3(cxR-halfW*.5),r3(M.cz)],w:1.35,to:'manor_wardroom'}]
    });
    const uw=r3(mw*0.64),ud=r3(md-0.44),ucx=r3(M.cx-F.chir*(mw-uw)*.5);
    rooms.push({
     id:'poop_cabin',kind:isHf?'hf_chart_house':'pir_prize_vault',poly:rect(uw,ud,ucx,M.cz),y:r3(F.plinth+M.wallH+0.22),h:r3(M.upperH-0.20),level:1,
     doors:[{at:[r3(ucx+F.chir*uw*.5),r3(M.cz)],w:1.22,to:'street'}]
    });
   }
  }

  return{
   key:'pir-mod-'+H.wealth+'@'+F.kind+'.'+H.seed+'.'+H.id,
   name:'Modular '+(isHf?'Hookfleet Truce':'Ring Sea Pirate')+' '+H.wealth+' dwelling ('+F.kind+')',
   set:isHf?'hookfleet':'noahs-regret',
   culture:isHf?'hookfleet':'pirates',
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
  'salvage-and-motif-bounds':H=>{
   const bad=[];
   const s=H.style.salvage;
   if(typeof s!=='number'||!isFinite(s)||s<0||s>1){
    bad.push('style.salvage must be finite in [0, 1], got '+s);
   }
   if(ALL_MOTIFS.indexOf(H.style.motif)<0){
    bad.push('style.motif unknown: '+H.style.motif);
   }
   return bad;
  },
  'poor-unlit':H=>{
   if(H.wealth==='poor'&&H.style.lit){
    return['poor beach wreck-shanties cannot carry permanent architectural lamp glow (lit=true)'];
   }
   return[];
  },
  'tidal-flood-clearance':H=>{
   const p=H.frame.plinth;
   const isPile=(H.frame.kind==='outrigger_pile_shack'||H.frame.kind==='lanong_prow_longhouse');
   const minP=isPile?0.78:0.44;
   if(typeof p!=='number'||p<minP){
    return['plinth '+p+' < Ring Sea storm-surge floor '+minP];
   }
   return[];
  },
  'upper-deck-navigable-stair':H=>{
   const F=H.frame;
   if(F.storeys>1){
    if(!F.stair||!F.stair.navigable)return[F.kind+' requires navigable exterior companionway stair'];
    if(F.stair.riser>0.205||F.stair.going<0.255)return['companionway stair geometry out of navigable bounds'];
   }
   return[];
  },
  'admiral-salvage-tier-lock':H=>{
   const bad=[];
   const rf=PARTS[H.slots['F.roof']],wn=PARTS[H.slots.window],cr=PARTS[H.slots.crest];
   if(H.wealth!=='rich'){
    if(rf&&rf.catamaran)bad.push('twin-hull catamaran command roof restricted to rich corsair captains');
    if(wn&&wn.wheelOculus)bad.push('mahogany ship-helm rose oculus restricted to rich tier');
    if(cr&&cr.lantaka)bad.push('twin bronze lantaka swivel battery restricted to rich tier');
   }
   return bad;
  },
  'triangle-cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' > cap '+CAP[H.wealth]]:[]
 };

 const ENGINE=KMH.create({
  name:'PIRMOD',
  kitId:'ringsea-pirates',
  idPrefix:'pir-mod-',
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
   return[H.wealth,F.kind,S.motif,F.chir,F.plinth,F.main.w+'x'+F.main.d,'s'+r2(S.salvage),sk].join('|')+gs;
  }
 });

 ENGINE.DEFAULT_SALVAGE=DEFAULT_SALVAGE;
 ENGINE.MOTIFS=MOTIFS;
 ENGINE.ALL_MOTIFS=ALL_MOTIFS;
 ENGINE.WEALTHS=['poor','middle','rich'];
 ENGINE.FRAMES_BY_WEALTH=FRAMES_BY_WEALTH;
 return ENGINE;
})();
if(typeof module!=='undefined')module.exports=PIRMOD;
