/* ================================================================= ANCIENT IZIZ: Modular Houses & Towers — The Record (IZANC_MOD)
   [G data]: plain records and pure functions; no three.js, no DOM, no || on numeric defaults.
   Draws only through core/rand (KRAND) & KMODHOUSE, strictly order-free.
   Procedural Ancient Iziz scale tiers (kits/iziz-ancient/README.md):
     - anc_mod_low     (wealth: 'poor' | 'low',     2-3 storeys, 8-14 m,  14-24 m lot):
         fluted_drum, parabolic_vault, piloti_bridge, undulant_villa, saffron_pod_shell
     - anc_mod_midrise (wealth: 'middle' | 'midrise', 4-8 storeys, 16-32 m, 18-28 m lot):
         lobed_shaft, sharkfin_arc, brut_frustum, stepped_trays
     - anc_mod_sky_sm  (wealth: 'rich' | 'sky_sm',  9-18 storeys, 34-68 m, 22-36 m lot):
         telescoping_setback, ribbed_canopy_spire, undulant_flatiron (10-16 st), room_column_cluster, mini_tripod_tower
   Lifecycle modes (o.mode, default 'rehab'):
     - 'rehab':     weathered ceramic-white/sand/saffron shell, rust/moss streaks, plank/corrugate hole patches,
                    pole-mounted Iziz-orange tarps/awnings, rooftop planters, operable lobby door & hollow lower rooms
                    (plus mini-tripodMarket of Iziz-orange awnings & stalls at the foot of mini_tripod_tower)
     - 'reclaimed': squatter lean-tos, hanging laundry/tarps, night braziers (vEmber), rooftop crops & hollow lower rooms
                    (plus mini-tripodMarket at the foot of mini_tripod_tower)
     - 'intact':    pristine seamless Ancient white/sand/saffron shell, clean dark mullioned glazing, cyan/amber strips
     - 'ruined':    jagged broken upper storeys, exposed floor slabs/ribs, hanging wall vines, rubble talus at the foot */
const IZANC_MOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 if(typeof require==='function'&&(!KMH.PRESET_POLICIES||!Object.keys(KMH.donors()).length)){
  require('../../../core/modhouse/20-modhouse-donors.js');
 }
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const ALL=['poor','middle','rich'],MR=['middle','rich'],PM=['poor','middle'],RICH=['rich'];
 const WEALTH_ALIAS={poor:'poor',low:'poor',middle:'middle',midrise:'middle',rich:'rich',sky_sm:'rich'};
 const SCALE_TIER={poor:'low',middle:'midrise',rich:'sky_sm'};
 const MODE_ALIAS={rehab:'rehab',repaired:'rehab',rehabilitated:'rehab',reclaimed:'reclaimed',intact:'intact',ruined:'ruined',ruin:'ruined'};
 const VALID_MODES=['rehab','reclaimed','intact','ruined'];
 const VALID_PALETTES=['ceramic_white','warm_sand','saffron_panel','brut_sandstone','ochre_gold'];
 const VALID_FINS=['fluted_shell','parabolic_ribs','shark_fins','buttress_monolith','twisted_ribs','waving_lips'];

 const LOW_KINDS=['fluted_drum','parabolic_vault','piloti_bridge','undulant_villa','saffron_pod_shell'];
 const MID_KINDS=['lobed_shaft','sharkfin_arc','brut_frustum','stepped_trays'];
 const SKY_KINDS=['telescoping_setback','ribbed_canopy_spire','undulant_flatiron','room_column_cluster','mini_tripod_tower'];

 const PARTS={
  /* Locked Crowns (F.crown) */
  crown_petal:         {slot:'crown',wealth:ALL,tris:420,name:'Ancient fluted petal crown & lantern'},
  crown_lattice_dome:  {slot:'crown',wealth:ALL,tris:480,name:'geodesic fluted lattice dome'},
  crown_parabolic_rib: {slot:'crown',wealth:['poor'],tris:380,name:'ribbed parabolic vault ridge & skylight'},
  crown_flat_collar:   {slot:'crown',wealth:ALL,tris:260,name:'stepped Ancient ring collar & coping'},
  crown_cowls:         {slot:'crown',wealth:['poor','rich'],tris:520,name:'twisted fluted chimney cowls & stair domes'},
  crown_saffron_ring:  {slot:'crown',wealth:PM,tris:340,name:'saffron skylight bezel & finned rim'},
  crown_fin_tips:      {slot:'crown',wealth:MR,tris:540,name:'free-standing leaning shark-fin tips'},
  crown_needle_spire:  {slot:'crown',wealth:MR,tris:580,name:'twisted fluted Ancient needle spire & finial'},
  crown_canopy_saucers:{slot:'crown',wealth:RICH,tris:860,name:'planted off-axis canopy saucers & glass dome'},

  /* Glazing & Facade Fenestration (glaze.0) */
  glaze_mullion_dark:  {slot:'glaze',wealth:ALL,tris:320,name:'recessed dark mullioned Ancient glazing'},
  glaze_punched_cells: {slot:'glaze',wealth:ALL,tris:280,name:'deep-set punched Ancient cell openings'},
  glaze_porthole_band: {slot:'glaze',wealth:ALL,tris:300,name:'octagonal porthole & spandrel band'},
  glaze_ribbon_collar: {slot:'glaze',wealth:MR,tris:390,name:'continuous recessed mullion collar band'},

  /* Street Lobby Portals (door.0) */
  portal_rehab_timber: {slot:'door',modes:['rehab','reclaimed'],wealth:ALL,tris:220,name:'settler timber lobby door in Ancient arch mouth'},
  portal_rehab_corr:   {slot:'door',modes:['rehab','reclaimed'],wealth:ALL,tris:210,name:'corrugated-hooded settler doorway in Ancient shell'},
  portal_intact_arch:  {slot:'door',modes:['intact'],wealth:ALL,tris:240,name:'pristine Ancient parabolic arch portal'},
  portal_ruin_breach:  {slot:'door',modes:['ruined'],wealth:ALL,tris:160,name:'bitten open ruin threshold'},

  /* Lifecycle Dressings (dress.0) */
  dress_rehab_tarps:        {slot:'dress',modes:['rehab'],wealth:ALL,tris:460,name:'pole-mounted Iziz-orange rooftop tarp, plank patches & planters'},
  dress_rehab_awning_garden:{slot:'dress',modes:['rehab'],wealth:ALL,tris:490,name:'Iziz-orange street awning, corrugated hole patches & herb boxes'},
  dress_tripod_market:      {slot:'dress',modes:['rehab','reclaimed'],wealth:RICH,market:true,tris:1250,name:'mini tripodMarket of sagging Iziz-orange cloth awnings & shaded stalls'},
  dress_reclaim_camp:       {slot:'dress',modes:['reclaimed'],wealth:ALL,tris:620,name:'squatter shanties, laundry lines, night braziers & rooftop crops'},
  dress_reclaim_brazier:    {slot:'dress',modes:['reclaimed'],wealth:ALL,tris:580,name:'lean-to corrugated shacks, sagging tarps & vEmber firepits'},
  dress_intact_luminary:    {slot:'dress',modes:['intact'],wealth:ALL,luminary:true,tris:260,name:'pristine cyan & warm-amber Ancient luminary strips'},
  dress_ruin_talus_vines:   {slot:'dress',modes:['ruined'],wealth:ALL,ruin:true,tris:540,name:'jagged upper break, exposed slabs, hanging vines & rubble talus'}
 };

 const WEALTH={
  poor:{
   frame:[['fluted_drum',3],['parabolic_vault',3],['piloti_bridge',2],['undulant_villa',2],['saffron_pod_shell',2]],
   palette:[['ceramic_white',4],['warm_sand',4],['saffron_panel',3],['ochre_gold',2]],
   glaze:[['glaze_mullion_dark',4],['glaze_punched_cells',4],['glaze_porthole_band',3]],
   rehabDoor:[['portal_rehab_timber',5],['portal_rehab_corr',4]],
   rehabDress:[['dress_rehab_tarps',5],['dress_rehab_awning_garden',5]],
   reclaimDress:[['dress_reclaim_camp',5],['dress_reclaim_brazier',5]]
  },
  middle:{
   frame:[['lobed_shaft',3],['sharkfin_arc',3],['brut_frustum',2],['stepped_trays',3]],
   palette:[['warm_sand',4],['ceramic_white',4],['brut_sandstone',3],['saffron_panel',2],['ochre_gold',2]],
   glaze:[['glaze_mullion_dark',4],['glaze_ribbon_collar',4],['glaze_punched_cells',3],['glaze_porthole_band',2]],
   rehabDoor:[['portal_rehab_timber',6],['portal_rehab_corr',3]],
   rehabDress:[['dress_rehab_tarps',5],['dress_rehab_awning_garden',5]],
   reclaimDress:[['dress_reclaim_camp',5],['dress_reclaim_brazier',5]]
  },
  rich:{
   frame:[['telescoping_setback',3],['ribbed_canopy_spire',2],['undulant_flatiron',2],['room_column_cluster',2],['mini_tripod_tower',3]],
   palette:[['ceramic_white',4],['warm_sand',4],['ochre_gold',3],['saffron_panel',2],['brut_sandstone',2]],
   glaze:[['glaze_ribbon_collar',5],['glaze_mullion_dark',4],['glaze_punched_cells',3],['glaze_porthole_band',2]],
   rehabDoor:[['portal_rehab_timber',6],['portal_rehab_corr',2]],
   rehabDress:[['dress_rehab_tarps',5],['dress_rehab_awning_garden',5]],
   reclaimDress:[['dress_reclaim_camp',5],['dress_reclaim_brazier',5]]
  }
 };

 const CAP={poor:18000,middle:38000,rich:78000};
 const FRAME_TRIS={poor:1200,middle:1600,rich:1950};
 const LOCKED=['frame','F.crown','shell_palette','fin_system'];

 const inhabitedMode=(w,f,s)=>s.mode==='rehab'||s.mode==='reclaimed';
 const GRAFT_SLOTS={
  'G.awning':{category:'awning',allowDonors:['iziz-vernacular','pylon','dilihan'],forbidTags:['colonial','classical','thatch'],when:inhabitedMode},
  'G.window_grill':{category:'window_grill',allowDonors:['pylon','talia','dilihan'],forbidTags:['colonial','thatch'],when:inhabitedMode},
  'G.door_trim':{category:'door_trim',allowDonors:['iziz-vernacular','pylon','talia'],forbidTags:['colonial','thatch'],when:inhabitedMode},
  'G.light':{category:'fixture_light',allowDonors:['iziz-vernacular','pylon'],forbidTags:['colonial','thatch'],when:(w,f,s)=>inhabitedMode(w,f,s)&&w!=='poor'},
  'G.yard':{category:'yard_dress',allowDonors:['iziz-vernacular','pylon','dilihan'],forbidTags:['colonial','thatch'],when:inhabitedMode}
 };

 function clamp(v,a,b){return v<a?a:v>b?b:v;}

 function normMode(raw){
  if(raw==null)return'rehab';
  const s=String(raw);
  return MODE_ALIAS[s]?MODE_ALIAS[s]:s;
 }

 function frameOf(seed,wealth,kind){
  /* ---- TIER 1: LOW-RISE (2-3 st, 8-14 m height, 14-24 m lot) ---- */
  if(wealth==='poor'){
   const storeys=irng(seed,'st',2,3);
   if(kind==='fluted_drum'){
    const r=r2(rng(seed,'r',4.6,6.1)),flutes=pickW(seed,'fl',[[8,3],[10,4],[12,3]]),seN=r2(rng(seed,'se',3.0,4.2));
    const fh=r2(rng(seed,'fh',3.1,3.5)),shaftH=r2(storeys*fh),crownH=r2(clamp(rng(seed,'ch',2.0,3.1),8.2-shaftH,13.8-shaftH));
    const height=r2(shaftH+crownH),W=r2(r*2),D=r2(r*2);
    const lw=r2(clamp(W+rng(seed,'lmw',4.2,6.4),14,24)),ld=r2(clamp(D+rng(seed,'lmd',4.2,6.4),14,24));
    return{lot:{w:lw,d:ld},frame:{kind,storeys,fh,shaftH,crownH,height,W,D,r,flutes,seN,cx:0,cz:0,plinth:.24}};
   }
   if(kind==='parabolic_vault'){
    const W=r2(rng(seed,'W',9.2,12.2)),D=r2(rng(seed,'D',10.6,14.6));
    const fh=r2(rng(seed,'fh',3.2,3.7)),height=r2(clamp(storeys*fh+rng(seed,'vh',1.8,2.6),8.4,13.8));
    const ribs=irng(seed,'ribs',4,6);
    const lw=r2(clamp(W+rng(seed,'lmw',4.4,6.4),14,24)),ld=r2(clamp(D+rng(seed,'lmd',4.2,6.0),14,24));
    return{lot:{w:lw,d:ld},frame:{kind,storeys,fh,shaftH:height,crownH:0,height,W,D,ribs,cx:0,cz:0,plinth:.24}};
   }
   if(kind==='piloti_bridge'){
    const W=r2(rng(seed,'W',12.2,16.4)),D=r2(rng(seed,'D',7.4,9.2)),legH=r2(rng(seed,'lh',3.3,3.8));
    const tubeSt=storeys-1,fh=r2(rng(seed,'fh',3.1,3.5)),tubeH=r2(tubeSt*fh+1.6);
    const height=r2(clamp(legH+tubeH,8.6,13.8));
    const lw=r2(clamp(W+rng(seed,'lmw',4.0,5.8),16,24)),ld=r2(clamp(D+rng(seed,'lmd',5.2,7.2),14,24));
    return{lot:{w:lw,d:ld},frame:{kind,storeys,fh,legH,tubeH:r2(height-legH),shaftH:height,crownH:0,height,W,D,cx:0,cz:0,plinth:.22}};
   }
   if(kind==='undulant_villa'){
    const W=r2(rng(seed,'W',10.8,14.6)),D=r2(rng(seed,'D',9.6,12.8)),fh=r2(rng(seed,'fh',3.1,3.45));
    const shaftH=r2(storeys*fh),crownH=r2(clamp(rng(seed,'ch',2.1,3.0),8.4-shaftH,13.8-shaftH)),height=r2(shaftH+crownH);
    const cowls=irng(seed,'cw',3,5);
    const lw=r2(clamp(W+rng(seed,'lmw',4.2,6.2),15,24)),ld=r2(clamp(D+rng(seed,'lmd',4.4,6.4),15,24));
    return{lot:{w:lw,d:ld},frame:{kind,storeys,fh,shaftH,crownH,height,W,D,cowls,cx:0,cz:0,plinth:.26}};
   }
   /* saffron_pod_shell */
   const mainR=r2(rng(seed,'mr',4.4,5.4)),satR=r2(rng(seed,'sr',2.5,3.2)),fh=r2(rng(seed,'fh',3.2,3.6));
   const shaftH=r2(storeys*fh),crownH=r2(clamp(rng(seed,'ch',1.8,2.8),8.2-shaftH,13.6-shaftH)),height=r2(shaftH+crownH);
   const W=r2(mainR*2+satR*1.7+1.8),D=r2(mainR*2+2.0),fins=irng(seed,'fn',6,10);
   const lw=r2(clamp(W+rng(seed,'lmw',3.8,5.4),15,24)),ld=r2(clamp(D+rng(seed,'lmd',4.4,6.4),14,24));
   return{lot:{w:lw,d:ld},frame:{kind:'saffron_pod_shell',storeys,fh,shaftH,crownH,height,W,D,mainR,satR,fins,cx:0,cz:0,plinth:.24}};
  }

  /* ---- TIER 2: MID-RISE (4-8 st, 16-32 m height, 18-28 m lot) ---- */
  if(wealth==='middle'){
   const storeys=irng(seed,'st',4,8);
   const fh=r2(storeys===4?rng(seed,'fh',3.45,3.80):storeys>=7?rng(seed,'fh',3.20,3.45):rng(seed,'fh',3.25,3.60));
   const shaftH=r2(storeys*fh);
   if(kind==='lobed_shaft'){
    const lobes=pickW(seed,'lb',[[5,2],[6,3],[7,2],[8,3],[12,2]]),r0=r2(rng(seed,'r0',6.2,7.8)),taper=r2(rng(seed,'tp',.12,.24));
    const crownH=r2(clamp(rng(seed,'ch',2.6,4.2),16.4-shaftH,31.6-shaftH)),height=r2(shaftH+crownH);
    const W=r2(r0*2),D=r2(r0*2);
    const lw=r2(clamp(W+rng(seed,'lmw',5.2,7.8),18,28)),ld=r2(clamp(D+rng(seed,'lmd',5.2,7.8),18,28));
    return{lot:{w:lw,d:ld},frame:{kind,storeys,fh,shaftH,crownH,height,W,D,r0,lobes,taper,cx:0,cz:0,plinth:.32}};
   }
   if(kind==='sharkfin_arc'){
    const bays=irng(seed,'bays',4,6),W=r2(rng(seed,'W',13.6,19.2)),D=r2(rng(seed,'D',8.4,10.8)),arcSag=r2(rng(seed,'arc',0,1.6));
    const finTipH=r2(clamp(rng(seed,'ft',2.6,4.4),16.4-shaftH,31.6-shaftH)),height=r2(shaftH+finTipH);
    const lw=r2(clamp(W+rng(seed,'lmw',4.6,6.8),19,28)),ld=r2(clamp(D+arcSag+rng(seed,'lmd',6.4,8.6),18,28));
    return{lot:{w:lw,d:ld},frame:{kind,storeys,fh,shaftH,crownH:finTipH,height,W,D:r2(D+arcSag),slabD:D,bays,arcSag,cx:0,cz:0,plinth:.32}};
   }
   if(kind==='brut_frustum'){
    const sides=pickW(seed,'sd',[[5,3],[6,4],[8,3]]),r0=r2(rng(seed,'r0',6.6,8.4)),batter=r2(rng(seed,'bt',.16,.28));
    const crownH=r2(clamp(rng(seed,'ch',2.4,3.8),16.4-shaftH,31.6-shaftH)),height=r2(shaftH+crownH);
    const W=r2(r0*2),D=r2(r0*2);
    const lw=r2(clamp(W+rng(seed,'lmw',5.0,7.6),18,28)),ld=r2(clamp(D+rng(seed,'lmd',5.0,7.6),18,28));
    return{lot:{w:lw,d:ld},frame:{kind,storeys,fh,shaftH,crownH,height,W,D,r0,sides,batter,cx:0,cz:0,plinth:.36}};
   }
   /* stepped_trays */
   const trayCount=irng(seed,'tc',3,5),stemR=r2(rng(seed,'sr',4.6,5.6)),trayR=r2(stemR+rng(seed,'tr',2.0,3.0));
   const crownH=r2(clamp(rng(seed,'ch',2.6,4.0),16.4-shaftH,31.6-shaftH)),height=r2(shaftH+crownH);
   const W=r2(trayR*2),D=r2(trayR*2);
   const lw=r2(clamp(W+rng(seed,'lmw',4.8,7.2),18,28)),ld=r2(clamp(D+rng(seed,'lmd',4.8,7.2),18,28));
   return{lot:{w:lw,d:ld},frame:{kind:'stepped_trays',storeys,fh,shaftH,crownH,height,W,D,stemR,trayR,trayCount,cx:0,cz:0,plinth:.32}};
  }

  /* ---- TIER 3: SMALL SKYSCRAPER (9-18 st, 34-68 m height, 22-36 m lot) ---- */
  const storeys=kind==='undulant_flatiron'?irng(seed,'stFlat',10,16):irng(seed,'st',9,18);
  const fh=r2(storeys<=10?rng(seed,'fh',3.45,3.70):storeys>=16?rng(seed,'fh',3.20,3.40):rng(seed,'fh',3.25,3.55));
  const shaftH=r2(storeys*fh);

  if(kind==='telescoping_setback'){
   const tiers=irng(seed,'trs',2,3),r0=r2(rng(seed,'r0',7.6,9.8)),flutes=pickW(seed,'fl',[[10,3],[12,4],[14,3]]);
   const crownH=r2(clamp(rng(seed,'ch',4.2,6.6),34.5-shaftH,67.4-shaftH)),height=r2(shaftH+crownH);
   const W=r2(r0*2),D=r2(r0*2);
   const lw=r2(clamp(W+rng(seed,'lmw',6.4,9.6),22,36)),ld=r2(clamp(D+rng(seed,'lmd',6.4,9.6),22,36));
   return{lot:{w:lw,d:ld},frame:{kind,storeys,fh,shaftH,crownH,height,W,D,r0,tiers,flutes,cx:0,cz:0,plinth:.42}};
  }
  if(kind==='ribbed_canopy_spire'){
   const ribCount=irng(seed,'rc',4,6),coreR=r2(rng(seed,'cr',4.8,6.0)),ribR=r2(coreR+rng(seed,'rr',2.6,3.8));
   const saucerCount=irng(seed,'sc',2,3);
   const crownH=r2(clamp(rng(seed,'ch',4.4,6.8),34.5-shaftH,67.4-shaftH)),height=r2(shaftH+crownH);
   const W=r2(ribR*2+1.6),D=r2(ribR*2+1.6);
   const lw=r2(clamp(W+rng(seed,'lmw',5.8,8.8),24,36)),ld=r2(clamp(D+rng(seed,'lmd',5.8,8.8),24,36));
   return{lot:{w:lw,d:ld},frame:{kind,storeys,fh,shaftH,crownH,height,W,D,coreR,ribR,ribCount,saucerCount,cx:0,cz:0,plinth:.42}};
  }
  if(kind==='undulant_flatiron'){
   const W=r2(rng(seed,'W',16.8,22.4)),D=r2(rng(seed,'D',18.4,24.6));
   const crownH=r2(clamp(rng(seed,'ch',3.6,5.8),34.5-shaftH,67.4-shaftH)),height=r2(shaftH+crownH);
   const lw=r2(clamp(W+rng(seed,'lmw',6.2,8.8),24,36)),ld=r2(clamp(D+rng(seed,'lmd',6.2,8.8),25,36));
   return{lot:{w:lw,d:ld},frame:{kind,storeys,fh,shaftH,crownH,height,W,D,cx:0,cz:0,plinth:.40}};
  }
  if(kind==='room_column_cluster'){
   const drumCount=irng(seed,'dc',2,4),diam=r2(rng(seed,'dm',6.2,7.8)),spread=r2(diam*.72+rng(seed,'sp',1.8,2.8));
   const crownH=r2(clamp(rng(seed,'ch',3.4,5.6),34.5-shaftH,67.4-shaftH)),height=r2(shaftH+crownH);
   const W=r2(spread*2+diam),D=r2((drumCount>2?spread*1.85:spread*.9)+diam);
   const lw=r2(clamp(W+rng(seed,'lmw',5.8,8.4),24,36)),ld=r2(clamp(D+rng(seed,'lmd',5.8,8.4),22,36));
   return{lot:{w:lw,d:ld},frame:{kind,storeys,fh,shaftH,crownH,height,W,D,drumCount,diam,spread,cx:0,cz:0,plinth:.38}};
  }
  /* mini_tripod_tower */
  const legFootR=r2(rng(seed,'lfr',8.8,11.2)),shaftR=r2(rng(seed,'sr',5.4,6.8)),joinY=r2(rng(seed,'jy',10.8,14.2));
  const crownH=r2(clamp(rng(seed,'ch',3.8,6.2),34.5-shaftH,67.4-shaftH)),height=r2(shaftH+crownH);
  const W=r2(legFootR*2+3.6),D=r2(legFootR*2+3.6);
  const lw=r2(clamp(W+rng(seed,'lmw',5.6,8.4),26,36)),ld=r2(clamp(D+rng(seed,'lmd',5.6,8.4),26,36));
  return{lot:{w:lw,d:ld},frame:{kind:'mini_tripod_tower',storeys,fh,shaftH,crownH,height,W,D,legFootR,shaftR,joinY,cx:0,cz:0,plinth:.36}};
 }

 function styleOf(seed,wealth,F,o){
  const M=WEALTH[wealth],mode=normMode(o&&o.mode),S={mode};
  S.shell_palette=F.kind==='saffron_pod_shell'?'saffron_panel':
   F.kind==='brut_frustum'?(u(seed,'bp',1)<.65?'brut_sandstone':'warm_sand'):
   pickW(seed,'palette',M.palette);

  if(F.kind==='parabolic_vault')S.fin_system='parabolic_ribs';
  else if(F.kind==='sharkfin_arc'||F.kind==='saffron_pod_shell')S.fin_system='shark_fins';
  else if(F.kind==='brut_frustum')S.fin_system='buttress_monolith';
  else if(F.kind==='ribbed_canopy_spire')S.fin_system='twisted_ribs';
  else if(F.kind==='undulant_villa'||F.kind==='undulant_flatiron')S.fin_system='waving_lips';
  else S.fin_system='fluted_shell';

  if(F.kind==='parabolic_vault')S.crown='crown_parabolic_rib';
  else if(F.kind==='piloti_bridge')S.crown='crown_flat_collar';
  else if(F.kind==='undulant_villa'||F.kind==='undulant_flatiron')S.crown='crown_cowls';
  else if(F.kind==='saffron_pod_shell')S.crown='crown_saffron_ring';
  else if(F.kind==='sharkfin_arc')S.crown='crown_fin_tips';
  else if(F.kind==='ribbed_canopy_spire')S.crown='crown_canopy_saucers';
  else if(F.kind==='telescoping_setback'||F.kind==='mini_tripod_tower')S.crown=u(seed,'cr',2)<.6?'crown_needle_spire':'crown_petal';
  else S.crown=pickW(seed,'crown',[['crown_petal',4],['crown_lattice_dome',4],['crown_flat_collar',3]]);

  S.glaze=pickW(seed,'glaze',M.glaze);
  if(mode==='intact'){
   S.door='portal_intact_arch';
   S.dress='dress_intact_luminary';
  }else if(mode==='ruined'){
   S.door='portal_ruin_breach';
   S.dress='dress_ruin_talus_vines';
  }else if(mode==='reclaimed'){
   S.door=pickW(seed,'rdoor',M.rehabDoor);
   S.dress=F.kind==='mini_tripod_tower'?'dress_tripod_market':pickW(seed,'rcdress',M.reclaimDress);
  }else{
   S.door=pickW(seed,'rdoor',M.rehabDoor);
   S.dress=F.kind==='mini_tripod_tower'?'dress_tripod_market':pickW(seed,'rhdress',M.rehabDress);
  }
  S.cutFrac=mode==='ruined'?r2(rng(seed,'cutR',.50,.68)):mode==='reclaimed'?r2(rng(seed,'cutC',.74,.86)):1;
  return S;
 }

 function fill(seed,wealth,F,S){
  return{
   'F.crown':S.crown,
   'glaze.0':S.glaze,
   'door.0':S.door,
   'dress.0':S.dress
  };
 }

 function needOf(H){
  const F=H.frame;
  return{front:1.4,w:r2(F.W+1.2),d:r2(F.D+1.2)};
 }

 function extraTris(H){
  const F=H.frame;
  let t=450;
  if(F.kind==='ribbed_canopy_spire'||F.kind==='mini_tripod_tower')t+=1400;
  else if(F.kind==='undulant_flatiron'||F.kind==='sharkfin_arc')t+=950;
  return t;
 }

 /* ---- Hollow walkable lower-storey interior (KratorInteriors set item) ---- */
 const WALL_T=.30,SLAB=.25,IXW={poor:.3,middle:.55,rich:.8};

 function interiorFootprint(F){
  if(F.kind==='fluted_drum')return{w:r2(clamp(F.r*1.28,5.6,8.2)),d:r2(clamp(F.r*1.28,5.6,8.2)),cx:0,cz:0,st:2};
  if(F.kind==='parabolic_vault')return{w:r2(clamp(F.W*.76,6.2,9.2)),d:r2(clamp(F.D*.78,7.2,11.0)),cx:0,cz:0,st:1};
  if(F.kind==='piloti_bridge')return{w:6.2,d:5.8,cx:0,cz:0,st:1};
  if(F.kind==='undulant_villa')return{w:r2(clamp(F.W*.68,6.4,9.6)),d:r2(clamp(F.D*.68,6.0,8.8)),cx:0,cz:0,st:2};
  if(F.kind==='saffron_pod_shell')return{w:r2(clamp(F.mainR*1.32,5.6,7.4)),d:r2(clamp(F.mainR*1.32,5.6,7.4)),cx:r2(-F.satR*.45),cz:0,st:2};
  if(F.kind==='lobed_shaft'||F.kind==='brut_frustum')return{w:r2(clamp(F.r0*1.28,7.2,10.4)),d:r2(clamp(F.r0*1.28,7.2,10.4)),cx:0,cz:0,st:2};
  if(F.kind==='sharkfin_arc')return{w:r2(clamp(F.W*.78,9.6,14.2)),d:r2(clamp(F.slabD*.78,6.2,8.4)),cx:0,cz:0,st:2};
  if(F.kind==='stepped_trays')return{w:r2(clamp(F.stemR*1.36,6.0,7.6)),d:r2(clamp(F.stemR*1.36,6.0,7.6)),cx:0,cz:0,st:2};
  if(F.kind==='telescoping_setback')return{w:r2(clamp(F.r0*1.28,8.8,12.0)),d:r2(clamp(F.r0*1.28,8.8,12.0)),cx:0,cz:0,st:2};
  if(F.kind==='ribbed_canopy_spire')return{w:r2(clamp(F.coreR*1.38,6.4,8.2)),d:r2(clamp(F.coreR*1.38,6.4,8.2)),cx:0,cz:0,st:2};
  if(F.kind==='undulant_flatiron')return{w:r2(clamp(F.W*.56,8.4,11.6)),d:r2(clamp(F.D*.54,8.6,12.0)),cx:0,cz:r2(-F.D*.06),st:2};
  if(F.kind==='room_column_cluster')return{w:r2(clamp(F.diam*.86,5.4,6.6)),d:r2(clamp(F.diam*.86,5.4,6.6)),cx:0,cz:r2(F.spread*.45),st:2};
  /* mini_tripod_tower: central ground pavilion between the 3 splayed legs */
  return{w:6.8,d:6.8,cx:0,cz:0,st:2};
 }

 function interior(H,E){
  const st=H['style'];
  if(st.mode==='ruined')return null;
  const F=H.frame,tier=SCALE_TIER[H.wealth],fp=interiorFootprint(F);
  const key='anc_mod_'+tier+'@'+H.seed+(st.mode==='rehab'?'':'~'+st.mode);
  const dw=H.wealth==='rich'?1.4:1.1,zf=r3(fp.cz+fp.d/2);
  const levels=fp.st===1?[{h:3.1}]:[{h:r2(3.25-SLAB)},{h:2.85}];
  const cands=fp.st===1?
   [[['cottage','kitchen']],[['cottage']]]:
   H.wealth==='rich'?
    [[['living','kitchen','hall'],['bedroom','bedroom','study']],[['living','kitchen'],['bedroom','bedroom']],[['living','kitchen'],['bedroom']],[['cottage'],['bedroom']]]:
    [[['living','kitchen'],['bedroom','bedroom']],[['living','kitchen'],['bedroom']],[['cottage'],['bedroom']]];
  const mk=prog=>({
   key,set:'iziz-ancient-mod',name:'Ancient Iziz '+tier+' ('+F.kind+', '+st.mode+')',
   culture:'iziz',ancient:true,wealth:IXW[H.wealth],
   types:[H.wealth==='poor'?'single-family dwelling':'multi-family dwelling'],
   lot:[H.lot.w,H.lot.d],
   bodies:[{id:'lobby',poly:rect(fp.w,fp.d,fp.cx,fp.cz),y:F.plinth,levels,wall:WALL_T,slab:SLAB,roof:'flat',
    doors:[{at:[r3(fp.cx),zf],w:dw}],program:prog}],
   rooms:[],units:1,residence:true,house:H.id
  });
  for(const p of cands){const it=mk(p);if(E.fits(it))return it;}
  return mk(cands[cands.length-1]);
 }

 /* ---- Architectural, Scale-Band & Lifecycle Rules ---- */
 const RULES={
  'known part':H=>Object.keys(H.slots).filter(k=>!PARTS[H.slots[k]]).map(k=>k+' '+H.slots[k]),
  'part in its slot':H=>Object.keys(H.slots).filter(k=>{
   const p=PARTS[H.slots[k]];if(!p)return false;
   if(k==='F.crown')return p.slot!=='crown';
   if(k.startsWith('glaze.'))return p.slot!=='glaze';
   if(k.startsWith('door.'))return p.slot!=='door';
   if(k.startsWith('dress.'))return p.slot!=='dress';
   return true;
  }),
  'wealth':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&p.wealth.indexOf(H.wealth)<0;}),
  'scale-tier storey, height & lot bands':H=>{
   const F=H.frame,L=H.lot,bad=[];
   if(H.wealth==='poor'){
    if(LOW_KINDS.indexOf(F.kind)<0)bad.push('invalid low kind '+F.kind);
    if(F.storeys<2||F.storeys>3)bad.push('low storeys '+F.storeys+' outside 2..3');
    if(F.height<8||F.height>14)bad.push('low height '+F.height+' outside 8..14 m');
    if(L.w<14||L.w>24||L.d<14||L.d>24)bad.push('low lot '+L.w+'x'+L.d+' outside 14..24 m');
   }else if(H.wealth==='middle'){
    if(MID_KINDS.indexOf(F.kind)<0)bad.push('invalid midrise kind '+F.kind);
    if(F.storeys<4||F.storeys>8)bad.push('midrise storeys '+F.storeys+' outside 4..8');
    if(F.height<16||F.height>32)bad.push('midrise height '+F.height+' outside 16..32 m');
    if(L.w<18||L.w>28||L.d<18||L.d>28)bad.push('midrise lot '+L.w+'x'+L.d+' outside 18..28 m');
   }else{
    if(SKY_KINDS.indexOf(F.kind)<0)bad.push('invalid sky_sm kind '+F.kind);
    if(F.storeys<9||F.storeys>18)bad.push('sky_sm storeys '+F.storeys+' outside 9..18');
    if(F.kind==='undulant_flatiron'&&(F.storeys<10||F.storeys>16))bad.push('undulant_flatiron storeys '+F.storeys+' outside 10..16');
    if(F.height<34||F.height>68)bad.push('sky_sm height '+F.height+' outside 34..68 m');
    if(L.w<22||L.w>36||L.d<22||L.d>36)bad.push('sky_sm lot '+L.w+'x'+L.d+' outside 22..36 m');
   }
   return bad;
  },
  'valid lifecycle mode & mode-locked parts':H=>{
   const st=H['style'],m=st.mode,bad=[];
   if(VALID_MODES.indexOf(m)<0)bad.push('invalid mode '+m);
   if(VALID_PALETTES.indexOf(st.shell_palette)<0)bad.push('invalid shell_palette '+st.shell_palette);
   if(VALID_FINS.indexOf(st.fin_system)<0)bad.push('invalid fin_system '+st.fin_system);
   for(const k of Object.keys(H.slots)){
    const p=PARTS[H.slots[k]];
    if(p&&p.modes&&p.modes.indexOf(m)<0)bad.push(k+' ('+H.slots[k]+') disallowed in mode '+m);
   }
   if(H.frame.kind==='mini_tripod_tower'&&(m==='rehab'||m==='reclaimed')&&H.slots['dress.0']!=='dress_tripod_market'){
    bad.push('mini_tripod_tower in '+m+' must hang dress_tripod_market');
   }
   if((m==='intact'||m==='ruined')&&H.grafts&&Object.keys(H.grafts).length>0){
    bad.push('settler grafts disallowed in '+m+' mode');
   }
   if(m==='ruined'&&H.interior!==null)bad.push('ruined mode must have null interior');
   if(m!=='ruined'&&VALID_MODES.indexOf(m)>=0&&!H.interior)bad.push(m+' mode requires hollow lower-storey interior');
   return bad;
  },
  'on its lot':H=>{
   const n=H.need,bad=[];
   if(n.w>H.lot.w+1e-9)bad.push('width '+n.w+' > lot '+H.lot.w);
   if(n.d>H.lot.d+1e-9)bad.push('depth '+n.d+' > lot '+H.lot.d);
   return bad;
  },
  'under its cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' > '+CAP[H.wealth]]:[]
 };

 function signature(H){
  const F=H.frame,S=H.style,ks=Object.keys(H.slots).sort();
  const gk=H.grafts?Object.keys(H.grafts).sort():[];
  const gStr=gk.length?'~'+gk.map(k=>k+'='+H.grafts[k]).join(','):'';
  return[SCALE_TIER[H.wealth],F.kind,F.storeys,S.mode,S.shell_palette,S.fin_system].join('/')+'|'+ks.map(k=>k+'='+H.slots[k]).join(',')+gStr;
 }

 const E=KMH.create({
  name:'IZANC_MOD',idPrefix:'ancmod-',kitId:'iziz-ancient',defaultWealth:'middle',
  lockedSlots:LOCKED,graftSlots:GRAFT_SLOTS,
  parts:PARTS,wealth:WEALTH,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,interior,rules:RULES,signature
 });

 const rawHouse=E.house,rawEdit=E.edit;
 E.house=function(o){
  o=o||{};
  const rawW=o.wealth==null?'middle':String(o.wealth);
  const normW=WEALTH_ALIAS[rawW];
  if(!normW)throw new Error('IZANC_MOD.house: no wealth/scaleTier '+rawW);
  const H=rawHouse(Object.assign({},o,{wealth:normW}));
  H.scaleTier=SCALE_TIER[H.wealth];
  return H;
 };
 E.edit=function(H,d){
  const N=rawEdit(H,d);
  N.scaleTier=SCALE_TIER[N.wealth];
  return N;
 };

 return Object.assign(E,{
  interior,interiorFootprint,LOCKED,GRAFT_SLOTS,VALID_MODES,VALID_PALETTES,VALID_FINS,
  LOW_KINDS,MID_KINDS,SKY_KINDS,WEALTH_ALIAS,SCALE_TIER
 });
})();
if(typeof module!=='undefined')module.exports=IZANC_MOD;
