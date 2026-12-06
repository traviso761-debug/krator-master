// prefix: ds
/* ================================================================= DASRI: modular houses, the record (extra/88p-ds-mod-record.js)
   [G data]: plain records and pure functions on core/modhouse (KMODHOUSE.create); no three.js, no DOM, zero || numeric defaults.
   Two Coordinated Yemeni Registers (12 procedural massing archetypes):
     1. Urban Jabal Register (register: 'urban', style: 'jabal', 4-7 storeys, 12.0-25.0 m):
        - wall_tradition: sanaa_brick | shibam_qadad | haraz_stone
        - frames: narrow_artisan_tower, souq_arcade_tower, burgher_mafraj_tower,
                  corner_oriel_tower, bridged_twin_shaft, dar_al_hajar_stepped
     2. Dasri Village, Wadi-Ledge & Oasis Register (register: 'village', style: 'village', 1-3 storeys, <= 12.8 m):
        - wall_tradition: zabur_earth | wadi_rubble_banco | oasis_lime_banco
        - frames: zabur_oven_cottage, granary_croft, wadi_stepped_house,
                  camel_court_homestead, oasis_factor_house, mini_oasis_qasr (<= 12.6 m)
   Dual Placement Contract: every frame carries rear-high stepped/aligned massing (rearFlushZ = -bodyD/2) so it works
   both standalone in the round (!o.cliff) and locked flush against a sandstone cliff or rock pinnacle (o.cliff: true).
   Locked architectural slots: ['frame', 'register', 'F.roof', 'wall_tradition'].
   Opt-in cross-kit accent graftSlots: G.awning, G.door_trim, G.light, G.yard -> zeijani & shumari. */
const DSMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 if(typeof KMH.PRESET_POLICIES==='undefined'&&typeof require==='function'){
  require('../../../core/modhouse/20-modhouse-donors.js');
 }
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const REGISTERS=['urban','village'];
 const WEALTHS=['poor','middle','rich'];
 const ALL=['poor','middle','rich'],MR=['middle','rich'],PM=['poor','middle'];

 const URBAN_FRAMES=[
  'narrow_artisan_tower',
  'souq_arcade_tower',
  'burgher_mafraj_tower',
  'corner_oriel_tower',
  'bridged_twin_shaft',
  'dar_al_hajar_stepped'
 ];
 const VILLAGE_FRAMES=[
  'zabur_oven_cottage',
  'granary_croft',
  'wadi_stepped_house',
  'camel_court_homestead',
  'oasis_factor_house',
  'mini_oasis_qasr'
 ];
 const URBAN_TRADITIONS=['sanaa_brick','shibam_qadad','haraz_stone'];
 const VILLAGE_TRADITIONS=['zabur_earth','wadi_rubble_banco','oasis_lime_banco'];

 const URB_MIN_H=12.0;
 const URB_MAX_H=25.0;
 const VIL_MIN_H=4.2;
 const VIL_MAX_H=12.8;
 const QASR_MAX_H=12.6;

 function normRegister(raw,forcedFrame){
  if(raw!=null){
   const s=String(raw).toLowerCase();
   if(s==='village'||s==='oasis'||s==='wadi')return'village';
   if(s==='urban'||s==='jabal')return'urban';
  }
  if(forcedFrame!=null&&VILLAGE_FRAMES.indexOf(String(forcedFrame))>=0)return'village';
  return'urban';
 }

 const PARTS={
  /* register identity (locked slot 'register') */
  reg_urban:               {slot:'register',wealth:ALL,tris:0,reg:'urban',name:'Jabal urban register (4-7 storeys)'},
  reg_village:             {slot:'register',wealth:ALL,tris:0,reg:'village',name:'Dasri village & oasis register (1-3 storeys)'},

  /* masonry & finish traditions (locked slot 'wall_tradition') */
  sanaa_brick:             {slot:'wall_tradition',wealth:ALL,tris:260,reg:'urban',shibam:false,name:'Sanaa fired brick shaft over basalt/ashlar base with white juss relief'},
  shibam_qadad:            {slot:'wall_tradition',wealth:ALL,tris:220,reg:'urban',shibam:true,name:'Shibam Hadramawt battered mudbrick lower tiers & dazzling white qadad upper crown'},
  haraz_stone:             {slot:'wall_tradition',wealth:ALL,tris:310,reg:'urban',shibam:false,haraz:true,name:'Al-Hajjarah highland coursed sandstone ashlar & dark basalt bands with juss hoods'},

  zabur_earth:             {slot:'wall_tradition',wealth:ALL,tris:150,reg:'village',name:'battered zabur coursed earth with madamik ridges over rubble socle'},
  wadi_rubble_banco:       {slot:'wall_tradition',wealth:ALL,tris:190,reg:'village',name:'high coursed desert rubble ground storey under battered banco upper walls'},
  oasis_lime_banco:        {slot:'wall_tradition',wealth:ALL,tris:175,reg:'village',name:'Solta/Arfwai oasis mudbrick with warm qadad limewash portal & coping aprons'},

  /* roof & crown forms (locked slot 'F.roof') */
  shurfat_pierced_parapet: {slot:'F.roof',wealth:ALL,tris:420,reg:'urban',name:'pierced brick-and-gypsum roof screen with horned shurfat pinnacles'},
  qadad_horned_parapet:    {slot:'F.roof',wealth:ALL,tris:340,reg:'urban',name:'waterproofed white qadad parapet with stepped ibex-horn finials'},
  mafraj_belvedere_crown:  {slot:'F.roof',wealth:MR,tris:920,reg:'urban',mafraj:true,name:'rear-high mafraj belvedere reception pavilion behind walled qadad terrace'},

  pole_earth_parapet:      {slot:'F.roof',wealth:ALL,tris:180,reg:'village',name:'packed-earth roof on juniper/tamarisk pole-ends with limewash coping & horn-nibs'},
  crenel_mud_parapet:      {slot:'F.roof',wealth:MR,tris:280,reg:'village',name:'battered mudbrick parapet with whitewashed triangular desert crenellations'},
  oasis_dome_and_parapet:  {slot:'F.roof',wealth:['rich'],tris:540,reg:'village',dome:true,name:'crenelated qasr parapet paired with whitewashed courtyard cistern dome'},

  /* street / compound portals */
  ashlar_qamariya_arch:    {slot:'portal',wealth:ALL,tris:260,reg:'urban',qamariya:true,name:'dressed ashlar semicircular portal with stained-glass qamariya fanlight'},
  ablaq_voussoir_arch:     {slot:'portal',wealth:MR,tris:320,reg:'urban',qamariya:true,ablaq:true,name:'alternating basalt-and-ashlar ablaq portal with radial juss fanlight'},
  souq_shutter_arcade:     {slot:'portal',wealth:PM,tris:440,reg:'urban',qamariya:true,souq:true,name:'arched sandstone ground shopfront bay & house portal with cedar shutters'},

  timber_eyebrow_door:     {slot:'portal',wealth:ALL,tris:140,reg:'village',name:'juniper-lintel plank doorway with whitewashed qadad eyebrow band'},
  lime_arch_eyebrow_door:  {slot:'portal',wealth:ALL,tris:175,reg:'village',name:'rubble-jamb cedar doorway with segmented whitewash arch eyebrow'},
  studded_qasr_gate:       {slot:'portal',wealth:['rich'],tris:340,reg:'village',name:'machicolated mudbrick barbican & studded double cedar fortress gate'},

  /* window families */
  qamariya_round_arch:     {slot:'window',wealth:ALL,tris:240,reg:'urban',qamariya:true,name:'shuttered cedar casement under jewel-toned stained-glass qamariya lunette'},
  qamariya_flanked_lancet: {slot:'window',wealth:MR,tris:310,reg:'urban',qamariya:true,flank:true,name:'central qamariya arch flanked by paired stained-glass juss lancets'},
  haraz_juss_hood_win:     {slot:'window',wealth:ALL,tris:250,reg:'urban',qamariya:true,name:'highland stone-sill casement with deep white juss teardrop arch hood'},

  vil_shutter_eyebrow:     {slot:'window',wealth:ALL,tris:110,reg:'village',qamariya:false,name:'small timber-shuttered window with simple whitewash lintel eyebrow'},
  vil_deep_reveal_win:     {slot:'window',wealth:ALL,tris:120,reg:'village',qamariya:false,name:'deep mudbrick-reveal vent & casement window with limewash sill'},

  /* projecting cooling boxes / vernacular shade */
  oriel_none:              {slot:'oriel',wealth:ALL,tris:0,name:'flush facade without projecting timber box'},
  mashrabiya_single:       {slot:'oriel',wealth:ALL,tris:320,reg:'urban',mashrabiya:true,name:'single corbelled cedar latticework mashrabiya & shurbah jar box'},
  mashrabiya_pair:         {slot:'oriel',wealth:MR,tris:620,reg:'urban',mashrabiya:true,name:'paired asymmetrical cedar mashrabiya cooling boxes'},
  corner_two_storey_oriel: {slot:'oriel',wealth:MR,tris:740,reg:'urban',mashrabiya:true,corner:true,name:'two-storey street-corner carved cedar mashrabiya oriel'},
  juniper_shade_pergola:   {slot:'oriel',wealth:MR,tris:210,reg:'village',mashrabiya:false,name:'juniper-pole & reed roof-terrace shade pergola'},

  /* horizontal / vertical belt friezes */
  juss_chevron:            {slot:'frieze',wealth:ALL,tris:210,reg:'urban',juss:true,urbanOnly:true,kind:'chevron',name:'projecting 3D white juss zigzag chevron belt courses'},
  juss_diamond:            {slot:'frieze',wealth:ALL,tris:250,reg:'urban',juss:true,urbanOnly:true,kind:'diamond',name:'interlocking white juss lozenge-diamond friezes & bay pilasters'},
  juss_interlocking:       {slot:'frieze',wealth:ALL,tris:260,reg:'urban',juss:true,urbanOnly:true,kind:'interlocking',name:'alternating chevron & sawtooth dentil juss relief bands'},

  madamik_courses:         {slot:'frieze',wealth:ALL,tris:120,reg:'village',juss:false,urbanOnly:false,name:'subtle horizontal madamik mudbrick lift-course bands'},
  qadad_lintel_wash:       {slot:'frieze',wealth:ALL,tris:95,reg:'village',juss:false,urbanOnly:false,name:'sparse warm whitewash stone-to-mudbrick belt line'},

  /* roof runoff & spouts */
  qadad_mizab_chute:       {slot:'drainage',wealth:ALL,tris:110,reg:'urban',name:'vertical white qadad lime-plastered rain chute & stone mizab spout'},
  twin_mizab_chutes:       {slot:'drainage',wealth:MR,tris:210,reg:'urban',name:'paired flank & terrace qadad lime rain chutes'},
  timber_mizab_spout:      {slot:'drainage',wealth:ALL,tris:55,reg:'village',name:'projecting hollowed juniper/tamarisk rain spout'},

  /* ground / roof / court vernacular works */
  yard_none:               {slot:'yard_work',wealth:ALL,tris:0,name:'clean residential threshold'},
  souq_awning_counter:     {slot:'yard_work',wealth:PM,tris:260,reg:'urban',name:'striped camel-wool souq shade awning & merchant display counter'},
  tabun_roof_oven:         {slot:'yard_work',wealth:['poor'],tris:220,reg:'village',name:'exterior solid-stone roof stair, smoking clay tabun oven & brushwood'},
  beehive_silos:           {slot:'yard_work',wealth:['poor'],tris:420,reg:'village',name:'battered mudbrick beehive granary silos with whitewashed qadad rain caps'},
  sablah_beast_trough:     {slot:'yard_work',wealth:['middle'],tris:310,reg:'village',name:'juniper-post caravan beast shade sablah & stone watering trough'},
  halite_factor_store:     {slot:'yard_work',wealth:['rich'],tris:340,reg:'village',name:'shaded forecourt halite salt-block pallet store & tally tubs'},
  burj_and_well:           {slot:'yard_work',wealth:['rich'],tris:680,reg:'village',name:'battered cylindrical corner burj drum tower & inner oasis well'}
 };

 const REG_FRAMES={
  urban:{
   poor:[['narrow_artisan_tower',6],['souq_arcade_tower',4]],
   middle:[['burgher_mafraj_tower',5],['souq_arcade_tower',3],['corner_oriel_tower',3]],
   rich:[['dar_al_hajar_stepped',4],['bridged_twin_shaft',4],['corner_oriel_tower',3]]
  },
  village:{
   poor:[['zabur_oven_cottage',6],['granary_croft',5]],
   middle:[['wadi_stepped_house',6],['camel_court_homestead',5]],
   rich:[['oasis_factor_house',6],['mini_oasis_qasr',5]]
  }
 };

 const WEALTH_MENU={
  poor:{
   frame:REG_FRAMES.urban.poor,
   urbTradition:[['sanaa_brick',5],['shibam_qadad',3],['haraz_stone',2]],
   vilTradition:[['zabur_earth',6],['wadi_rubble_banco',2],['oasis_lime_banco',2]],
   urbWindow:[['qamariya_round_arch',6],['haraz_juss_hood_win',4]],
   vilWindow:[['vil_shutter_eyebrow',6],['vil_deep_reveal_win',4]],
   urbFrieze:[['juss_chevron',6],['juss_interlocking',4]],
   vilFrieze:[['madamik_courses',7],['qadad_lintel_wash',3]]
  },
  middle:{
   frame:REG_FRAMES.urban.middle,
   urbTradition:[['sanaa_brick',5],['shibam_qadad',3],['haraz_stone',3]],
   vilTradition:[['zabur_earth',4],['wadi_rubble_banco',4],['oasis_lime_banco',3]],
   urbWindow:[['qamariya_round_arch',5],['qamariya_flanked_lancet',3],['haraz_juss_hood_win',3]],
   vilWindow:[['vil_shutter_eyebrow',6],['vil_deep_reveal_win',4]],
   urbFrieze:[['juss_chevron',4],['juss_diamond',4],['juss_interlocking',3]],
   vilFrieze:[['madamik_courses',6],['qadad_lintel_wash',4]]
  },
  rich:{
   frame:REG_FRAMES.urban.rich,
   urbTradition:[['sanaa_brick',5],['shibam_qadad',3],['haraz_stone',3]],
   vilTradition:[['wadi_rubble_banco',4],['oasis_lime_banco',4],['zabur_earth',3]],
   urbWindow:[['qamariya_flanked_lancet',5],['qamariya_round_arch',4],['haraz_juss_hood_win',2]],
   vilWindow:[['vil_shutter_eyebrow',5],['vil_deep_reveal_win',5]],
   urbFrieze:[['juss_diamond',5],['juss_interlocking',4],['juss_chevron',2]],
   vilFrieze:[['madamik_courses',5],['qadad_lintel_wash',5]]
  }
 };

 const CAP={poor:52000,middle:78000,rich:120000};
 const FRAME_TRIS={poor:1800,middle:2600,rich:3600};

 const LOCKED_SLOTS=['frame','register','F.roof','wall_tradition'];
 const GRAFT_SLOTS={
  'G.awning':{
   category:'awning',
   allowDonors:['zeijani','shumari'],
   forbidTags:['imperial','futuristic','brutalist','colonial','siege']
  },
  'G.door_trim':{
   category:'door_trim',
   allowDonors:['zeijani','shumari'],
   forbidTags:['imperial','futuristic','brutalist','colonial','salvage']
  },
  'G.light':{
   category:'fixture_light',
   allowDonors:['zeijani','shumari'],
   forbidTags:['imperial','futuristic','brutalist','colonial']
  },
  'G.yard':{
   category:'yard_dress',
   allowDonors:['zeijani','shumari'],
   forbidTags:['imperial','futuristic','brutalist','salvage']
  }
 };

 /* Declared bounding boxes for the 7 defBuilding keys (also merged into DS_BOX when in scope) */
 const MOD_BOX={
  ds_mod_jabal_poor:  {w:8.2, d:8.4, h:14.6, register:'urban',   floors:4, stepped:false, role:'house',    types:['dwelling-single']},
  ds_mod_jabal_mid:   {w:9.8, d:9.8, h:18.6, register:'urban',   floors:5, stepped:true,  role:'house',    types:['dwelling-single']},
  ds_mod_jabal_rich:  {w:14.6,d:15.2,h:24.6, register:'urban',   floors:6, stepped:true,  role:'house',    types:['dwelling-multi']},
  ds_mod_vil_poor:    {w:8.8, d:7.6, h:5.9,  register:'village', floors:1, stepped:false, role:'house',    types:['dwelling-single']},
  ds_mod_vil_mid:     {w:12.6,d:12.4,h:8.1,  register:'village', floors:2, stepped:true,  role:'house',    types:['dwelling-single']},
  ds_mod_vil_rich:    {w:14.6,d:14.2,h:12.4, register:'village', floors:3, stepped:true,  role:'house',    types:['dwelling-multi']},
  ds_mod_caravan_mix: {w:14.6,d:15.2,h:24.6, register:'urban',   floors:5, stepped:true,  role:'house',    types:['dwelling-single','market']}
 };

 /* ---------------------------------------------------------------- procedural massing (frameOf) */
 function frameOf(seed,wealth,kind0,o){
  const opt=o==null?{}:o;
  const reg=normRegister(opt.register,opt.frame);
  const allowed=REG_FRAMES[reg][wealth].map(e=>e[0]);
  const forced=opt.frame!=null&&(URBAN_FRAMES.indexOf(String(opt.frame))>=0||VILLAGE_FRAMES.indexOf(String(opt.frame))>=0)?String(opt.frame):null;
  let kind;
  if(forced!=null){
   kind=forced;
  }else if(reg==='urban'&&allowed.indexOf(kind0)>=0){
   kind=kind0;
  }else{
   kind=pickW(seed,'vilFrame',REG_FRAMES.village[wealth]);
  }
  const chir=u(seed,'chir',4)<.5?-1:1;

  /* ==================== REGISTER 1: URBAN JABAL (4-7 storeys, 12.0-25.0 m) ==================== */
  if(reg==='urban'){
   if(kind==='narrow_artisan_tower'){
    const bodyW=r2(rng(seed,'bw',5.4,6.2));
    const bodyD=r2(rng(seed,'bd',6.0,6.8));
    const gh=r2(rng(seed,'gh',3.20,3.35));
    const fh=r2(rng(seed,'fh',2.84,2.98));
    const levels=[gh,fh,fh,r2(fh-.04)];
    const paraH=r2(rng(seed,'ph',.80,.88));
    const crownH=.48;
    const totalH=r2(gh+fh+fh+(fh-.04)+.22+paraH+crownH);
    const mashFloor=irng(seed,'mf',1,2);
    const frm={
     kind,register:'urban',style:'jabal',chir,storeys:4,bays:2,
     bodyW,bodyD,rearFlushZ:r2(-bodyD*.5),steppedRearHigh:false,
     groundH:gh,levels,paraH,totalH,
     doorX:r2(chir*rng(seed,'dx',0,.35)),doorW:1.16,doorH:2.08,
     mashFloor,whiteFrom:2,mafraj:null,bridge:null,tiers:null
    };
    return{lot:{w:r2(bodyW+1.8),d:r2(bodyD+1.8)},frame:frm};
   }

   if(kind==='souq_arcade_tower'){
    const isMid=wealth!=='poor';
    const storeys=isMid?(u(seed,'st5',7)<.65?5:4):4;
    const nUpper=storeys-1;
    const bodyW=r2(rng(seed,'bw',isMid?7.6:6.8,isMid?8.8:7.6));
    const bodyD=r2(rng(seed,'bd',isMid?6.8:6.4,isMid?7.6:7.0));
    const gh=r2(rng(seed,'gh',3.48,3.62));
    const fh=r2(rng(seed,'fh',2.86,2.98));
    const levels=[gh];
    for(let i=0;i<nUpper;i++)levels.push(i===nUpper-1?r2(fh-.04):fh);
    const sumL=levels.reduce((a,b)=>a+b,0);
    const paraH=.84,crownH=.50;
    const totalH=r2(sumL+.22+paraH+crownH);
    const corbel=r2(rng(seed,'cb',.24,.36));
    const shopArches=bodyW>=8.0?3:2;
    const doorX=r2(-chir*(bodyW*.28));
    const frm={
     kind,register:'urban',style:'jabal',chir,storeys,bays:shopArches===3?3:2,
     bodyW,bodyD,rearFlushZ:r2(-bodyD*.5),steppedRearHigh:false,
     groundH:gh,levels,paraH,totalH,corbel,shopArches,
     doorX,doorW:1.22,doorH:2.12,
     mashFloor:irng(seed,'mf',1,nUpper-1),whiteFrom:Math.max(1,nUpper-2),
     mafraj:null,bridge:null,tiers:null
    };
    return{lot:{w:r2(bodyW+1.8),d:r2(bodyD+2.2)},frame:frm};
   }

   if(kind==='burgher_mafraj_tower'){
    const bodyW=r2(rng(seed,'bw',7.4,8.4));
    const bodyD=r2(rng(seed,'bd',7.8,8.8));
    const gh=r2(rng(seed,'gh',3.40,3.55));
    const fh=r2(rng(seed,'fh',2.94,3.06));
    const mafH=r2(rng(seed,'mh',3.28,3.44));
    const levels=[gh,fh,fh,fh,mafH];
    const paraH=.76,crownH=.50;
    const totalH=r2(gh+3*fh+.22+mafH+.22+paraH+crownH);
    const mafDepthFrac=r2(rng(seed,'mdf',.54,.62));
    const frm={
     kind,register:'urban',style:'jabal',chir,storeys:5,bays:3,
     bodyW,bodyD,rearFlushZ:r2(-bodyD*.5),steppedRearHigh:true,
     groundH:gh,levels,paraH,totalH,
     doorX:r2(chir*rng(seed,'dx',0,.45)),doorW:1.32,doorH:2.20,
     mashFloor:irng(seed,'mf',1,2),whiteFrom:2,
     mafraj:{h:mafH,depthFrac:mafDepthFrac,wFrac:.92},bridge:null,tiers:null
    };
    return{lot:{w:r2(bodyW+1.8),d:r2(bodyD+1.8)},frame:frm};
   }

   if(kind==='corner_oriel_tower'){
    const isRich=wealth==='rich';
    const storeys=isRich?6:5;
    const nShaft=storeys-1;
    const bodyW=r2(rng(seed,'bw',isRich?8.4:7.8,isRich?9.2:8.6));
    const bodyD=r2(rng(seed,'bd',isRich?8.4:7.8,isRich?9.2:8.6));
    const gh=r2(rng(seed,'gh',3.45,3.58));
    const fh=r2(rng(seed,'fh',2.92,3.04));
    const mafH=r2(rng(seed,'mh',3.25,3.40));
    const levels=[gh];
    for(let i=1;i<nShaft;i++)levels.push(fh);
    levels.push(mafH);
    const shaftH=gh+(nShaft-1)*fh;
    const paraH=.78,crownH=.50;
    const totalH=r2(shaftH+.22+mafH+.22+paraH+crownH);
    const frm={
     kind,register:'urban',style:'jabal',chir,storeys,bays:3,
     bodyW,bodyD,rearFlushZ:r2(-bodyD*.5),steppedRearHigh:true,
     groundH:gh,levels,paraH,totalH,
     doorX:r2(-chir*(bodyW*.16)),doorW:1.34,doorH:2.22,
     orielCorner:chir,orielStartFloor:nShaft>=4?2:1,
     mashFloor:1,whiteFrom:nShaft-2,
     mafraj:{h:mafH,depthFrac:.62,wFrac:.68,cornerSide:-chir},bridge:null,tiers:null
    };
    return{lot:{w:r2(bodyW+2.0),d:r2(bodyD+2.0)},frame:frm};
   }

   if(kind==='bridged_twin_shaft'){
    const wA=r2(rng(seed,'wa',5.0,5.5));
    const wB=r2(rng(seed,'wb',4.3,4.8));
    const gap=r2(rng(seed,'gp',2.5,2.9));
    const bodyW=r2(wA+gap+wB);
    const bodyD=r2(rng(seed,'bd',9.2,10.2));
    const gh=r2(rng(seed,'gh',3.45,3.60));
    const fh=r2(rng(seed,'fh',2.92,3.04));
    const mafH=r2(rng(seed,'mh',3.30,3.45));
    /* Primary shaft A: 5 shaft floors + crowning 6th-storey mafraj; Secondary shaft B: 5 storeys */
    const levels=[gh,fh,fh,fh,fh,mafH];
    const paraH=.78,crownH=.52;
    const totalH=r2(gh+4*fh+.22+mafH+.22+paraH+crownH);
    const bridgeFloor=u(seed,'bf',9)<.5?3:4; /* 4th or 5th storey skybridge */
    const bridgeY=r2(gh+(bridgeFloor-1)*fh);
    const frm={
     kind,register:'urban',style:'jabal',chir,storeys:6,bays:4,
     bodyW,bodyD,rearFlushZ:r2(-bodyD*.5),steppedRearHigh:true,
     groundH:gh,levels,paraH,totalH,
     doorX:r2(chir===1?(wA-wB)*.5:-(wA-wB)*.5),doorW:1.58,doorH:2.35,
     mashFloor:2,whiteFrom:3,
     twin:{wA,wB,gap,tallSide:-chir,secStoreys:5},
     bridge:{floor:bridgeFloor,y0:bridgeY,h:r2(fh-.12),d:r2(Math.min(3.4,bodyD*.38))},
     mafraj:{h:mafH,depthFrac:.64,wFrac:.88},tiers:null
    };
    return{lot:{w:r2(bodyW+1.6),d:r2(bodyD+1.8)},frame:frm};
   }

   /* dar_al_hajar_stepped (rich, 3 -> 5 -> 7 stepped rear-high cascading salt-merchant mansion) */
   const bodyW=r2(rng(seed,'bw',12.2,13.4));
   const bodyD=r2(rng(seed,'bd',13.0,14.2));
   const t0H=r2(rng(seed,'t0h',6.15,6.40)); /* 2 lower stone/brick storeys across full depth */
   const t1H=r2(rng(seed,'t1h',5.85,6.10)); /* 2 middle brick storeys stepping back */
   const t2H=r2(rng(seed,'t2h',5.80,6.05)); /* 2 upper rear-spine tower storeys */
   const mafH=r2(rng(seed,'mh',3.30,3.50)); /* 7th-storey crowning mafraj belvedere */
   const paraH=.76,crownH=.52;
   const totalH=r2(t0H+.22+t1H+.22+t2H+.22+mafH+.22+paraH+crownH);
   const tiers=[
    {index:0,frontFrac:1.00,wFrac:1.00,xOff:0,h:t0H,storeys:2},
    {index:1,frontFrac:.68,wFrac:.86,xOff:r2(chir*.35),h:t1H,storeys:2},
    {index:2,frontFrac:.44,wFrac:.66,xOff:r2(-chir*.40),h:t2H,storeys:2}
   ];
   const frm={
    kind:'dar_al_hajar_stepped',register:'urban',style:'jabal',chir,storeys:7,bays:5,
    bodyW,bodyD,rearFlushZ:r2(-bodyD*.5),steppedRearHigh:true,
    groundH:3.35,levels:[3.35,r2(t0H-3.35),r2(t1H*.5),r2(t1H*.5),r2(t2H*.5),r2(t2H*.5),mafH],
    paraH,totalH,
    doorX:r2(-chir*(bodyW*.16)),doorW:1.58,doorH:2.35,
    mashFloor:2,whiteFrom:4,
    mafraj:{h:mafH,depthFrac:.78,wFrac:.84},bridge:null,tiers
   };
   return{lot:{w:r2(bodyW+1.6),d:r2(bodyD+1.6)},frame:frm};
  }

  /* ==================== REGISTER 2: DASRI VILLAGE & OASIS (1-3 storeys, <= 12.8 m) ==================== */
  if(kind==='zabur_oven_cottage'){
   const bodyW=r2(rng(seed,'bw',5.0,5.8));
   const bodyD=r2(rng(seed,'bd',5.4,6.2));
   const gh=r2(rng(seed,'gh',3.12,3.30));
   const paraH=.60,nibH=.28;
   const ovenTop=r2(gh+.22+.80);
   const paraTop=r2(gh+.22+paraH+nibH);
   const totalH=r2(Math.max(ovenTop,paraTop));
   const stairSide=chir; /* exterior solid-stone stair on +x or -x flank */
   const spanW=r2(bodyW+.92);
   const frm={
    kind,register:'village',style:'village',chir,storeys:1,bays:2,
    bodyW:spanW,roomW:bodyW,bodyD,rearFlushZ:r2(-bodyD*.5),steppedRearHigh:false,
    groundH:gh,levels:[gh],paraH,totalH,
    doorX:r2(-chir*.65),doorW:1.04,doorH:1.95,
    stairSide,silos:0,court:null,burj:null,dome:null
   };
   return{lot:{w:r2(spanW+1.4),d:r2(bodyD+1.4)},frame:frm};
  }

  if(kind==='granary_croft'){
   const cotW=r2(rng(seed,'cw',4.3,4.9));
   const nSilos=irng(seed,'ns',1,2);
   const padW=r2(nSilos===2?3.35:2.45);
   const bodyW=r2(cotW+padW+.35);
   const bodyD=r2(rng(seed,'bd',6.0,6.8));
   const gh=r2(rng(seed,'gh',3.08,3.24));
   const siloH=r2(rng(seed,'sh',3.85,4.35));
   const siloApex=r2(.68+siloH+.24);
   const cotApex=r2(gh+.22+.58+.28);
   const totalH=r2(Math.max(siloApex,cotApex));
   const cotCx=r2(-chir*(padW*.5+.15));
   const siloCx=r2(chir*(cotW*.5+.15));
   const frm={
    kind,register:'village',style:'village',chir,storeys:1,bays:2,
    bodyW,cotW,padW,cotCx,siloCx,bodyD,rearFlushZ:r2(-bodyD*.5),steppedRearHigh:false,
    groundH:gh,levels:[gh],paraH:.58,totalH,
    doorX:r2(cotCx-chir*.35),doorW:1.04,doorH:1.95,
    silos:nSilos,siloH,court:null,burj:null,dome:null
   };
   return{lot:{w:r2(bodyW+1.2),d:r2(bodyD+1.2)},frame:frm};
  }

  if(kind==='wadi_stepped_house'){
   const bodyW=r2(rng(seed,'bw',7.0,8.0));
   const bodyD=r2(rng(seed,'bd',7.6,8.6));
   const gh=r2(rng(seed,'gh',3.10,3.24));
   const uh=r2(rng(seed,'uh',2.88,3.04));
   const paraH=.62,nibH=.28;
   const totalH=r2(gh+.22+uh+.22+paraH+nibH);
   const stepFrac=r2(rng(seed,'sf',.52,.60));
   const frm={
    kind,register:'village',style:'village',chir,storeys:2,bays:3,
    bodyW,bodyD,rearFlushZ:r2(-bodyD*.5),steppedRearHigh:true,
    groundH:gh,levels:[gh,uh],stepFrac,paraH,totalH,
    doorX:r2(-chir*(bodyW*.22)),doorW:1.10,doorH:1.95,
    silos:0,court:null,burj:null,dome:null
   };
   return{lot:{w:r2(bodyW+1.4),d:r2(bodyD+1.4)},frame:frm};
  }

  if(kind==='camel_court_homestead'){
   const storeys=u(seed,'st2',12)<.72?2:1;
   const bodyW=r2(rng(seed,'bw',10.6,11.8));
   const bodyD=r2(rng(seed,'bd',10.4,11.4));
   const houseD=r2(rng(seed,'hd',4.6,5.2));
   const gh=r2(rng(seed,'gh',3.18,3.32));
   const uh=storeys===2?r2(rng(seed,'uh',2.84,2.98)):0;
   const levels=storeys===2?[gh,uh]:[gh];
   const paraH=.60,nibH=.28;
   const totalH=r2(gh+.22+(storeys===2?uh+.22:0)+paraH+nibH);
   const wallShape=u(seed,'uShape',15)<.6?'U':'L';
   const frm={
    kind,register:'village',style:'village',chir,storeys,bays:3,
    bodyW,bodyD,houseD,rearFlushZ:r2(-bodyD*.5),steppedRearHigh:true,
    groundH:gh,levels,paraH,totalH,
    doorX:r2(-chir*(bodyW*.22)),doorW:2.05,doorH:2.05,
    silos:0,court:{wallShape,wallH:2.22,sablahSide:chir},burj:null,dome:null
   };
   return{lot:{w:r2(bodyW+1.2),d:r2(bodyD+1.2)},frame:frm};
  }

  if(kind==='oasis_factor_house'){
   const storeys=u(seed,'st3',16)<.75?3:2;
   const bodyW=r2(rng(seed,'bw',9.6,10.8));
   const bodyD=r2(rng(seed,'bd',10.0,11.0));
   const gh=r2(rng(seed,'gh',3.20,3.34));
   const u1=r2(rng(seed,'u1',2.88,3.00));
   const u2=storeys===3?r2(rng(seed,'u2',2.78,2.92)):0;
   const levels=storeys===3?[gh,u1,u2]:[gh,u1];
   const paraH=.66,nibH=.28;
   const totalH=r2(gh+.22+u1+.22+(storeys===3?u2+.22:0)+paraH+nibH);
   const frm={
    kind,register:'village',style:'village',chir,storeys,bays:3,
    bodyW,bodyD,rearFlushZ:r2(-bodyD*.5),steppedRearHigh:true,
    groundH:gh,levels,paraH,totalH,
    doorX:r2(-chir*(bodyW*.18)),doorW:1.42,doorH:2.08,
    silos:0,court:{foreD:3.4,storeSide:chir},burj:null,dome:null
   };
   return{lot:{w:r2(bodyW+1.4),d:r2(bodyD+1.4)},frame:frm};
  }

  /* mini_oasis_qasr (rich, 3 storeys, strictly <= 12.6 m: curtain walls, cylindrical corner burj, cedar gate & court dome) */
  const bodyW=r2(rng(seed,'bw',12.4,13.6));
  const bodyD=r2(rng(seed,'bd',12.0,13.0));
  const keepD=r2(rng(seed,'kd',4.8,5.4));
  const curtainH=r2(rng(seed,'ch',4.35,4.65));
  const gh=r2(rng(seed,'gh',3.18,3.30));
  const u1=r2(rng(seed,'u1',2.84,2.96));
  const u2=r2(rng(seed,'u2',2.74,2.86));
  const keepTop=r2(gh+.22+u1+.22+u2+.22+.66+.30);
  const burjH=r2(rng(seed,'bh',9.55,10.25));
  const burjApex=r2(burjH+.78);
  const domeR=r2(rng(seed,'dr',1.55,1.78));
  const domeH=r2(rng(seed,'dh2',1.65,1.90));
  const totalH=r2(Math.max(keepTop,burjApex));
  const frm={
   kind:'mini_oasis_qasr',register:'village',style:'village',chir,storeys:3,bays:4,
   bodyW,bodyD,keepD,curtainH,rearFlushZ:r2(-bodyD*.5),steppedRearHigh:true,
   groundH:gh,levels:[gh,u1,u2],paraH:.66,totalH,
   doorX:0,doorW:2.15,doorH:2.35,
   silos:0,
   court:{wallH:curtainH,wellSide:-chir},
   burj:{side:chir,rBase:2.05,rTop:1.62,h:burjH},
   dome:{side:-chir,r:domeR,h:domeH}
  };
  return{lot:{w:r2(bodyW+1.4),d:r2(bodyD+1.4)},frame:frm};
 }

 /* ---------------------------------------------------------------- style & slots */
 function styleOf(seed,wealth,frm,o){
  const opt=o==null?{}:o;
  const menu=WEALTH_MENU[wealth];
  const reg=frm.register;
  const S={};
  S.register=reg;
  S.style=reg==='urban'?'jabal':'village';
  S.chirality=frm.chir>0?'right':'left';

  if(reg==='urban'){
   const forcedTrad=opt.wall_tradition!=null&&URBAN_TRADITIONS.indexOf(String(opt.wall_tradition))>=0?String(opt.wall_tradition):null;
   S.wall_tradition=forcedTrad!=null?forcedTrad:pickW(seed,'wall_tradition',menu.urbTradition);
   S.shibam=S.wall_tradition==='shibam_qadad';
   S.haraz=S.wall_tradition==='haraz_stone';
   if(frm.mafraj){
    S.roof='mafraj_belvedere_crown';
   }else if(S.shibam){
    S.roof='qadad_horned_parapet';
   }else{
    S.roof=u(seed,'urf',5)<.72?'shurfat_pierced_parapet':'qadad_horned_parapet';
   }
   if(frm.kind==='souq_arcade_tower'){
    S.portal='souq_shutter_arcade';
   }else if(wealth==='poor'){
    S.portal='ashlar_qamariya_arch';
   }else{
    S.portal=u(seed,'uport',6)<.62?'ablaq_voussoir_arch':'ashlar_qamariya_arch';
   }
   S.window=S.haraz?'haraz_juss_hood_win':pickW(seed,'window',menu.urbWindow);
   if(frm.kind==='corner_oriel_tower'){
    S.oriel='corner_two_storey_oriel';
   }else if(wealth==='rich'&&(frm.kind==='dar_al_hajar_stepped'||frm.kind==='bridged_twin_shaft')){
    S.oriel='mashrabiya_pair';
   }else{
    S.oriel='mashrabiya_single';
   }
   S.frieze=pickW(seed,'frieze',menu.urbFrieze);
   S.drainage=wealth==='poor'?'qadad_mizab_chute':(u(seed,'udrn',8)<.55?'twin_mizab_chutes':'qadad_mizab_chute');
   S.yard_work=frm.kind==='souq_arcade_tower'?'souq_awning_counter':'yard_none';
  }else{
   const forcedTrad=opt.wall_tradition!=null&&VILLAGE_TRADITIONS.indexOf(String(opt.wall_tradition))>=0?String(opt.wall_tradition):null;
   S.wall_tradition=forcedTrad!=null?forcedTrad:pickW(seed,'wall_tradition',menu.vilTradition);
   S.shibam=false;
   S.haraz=false;
   if(frm.kind==='mini_oasis_qasr'){
    S.roof='oasis_dome_and_parapet';
   }else if(wealth==='poor'){
    S.roof='pole_earth_parapet';
   }else{
    S.roof=u(seed,'vrf',5)<.55?'pole_earth_parapet':'crenel_mud_parapet';
   }
   if(frm.kind==='mini_oasis_qasr'){
    S.portal='studded_qasr_gate';
   }else if(wealth==='poor'){
    S.portal=u(seed,'vport',6)<.65?'timber_eyebrow_door':'lime_arch_eyebrow_door';
   }else{
    S.portal='lime_arch_eyebrow_door';
   }
   S.window=pickW(seed,'window',menu.vilWindow);
   S.oriel=(frm.kind==='wadi_stepped_house'||frm.kind==='oasis_factor_house')?'juniper_shade_pergola':'oriel_none';
   S.frieze=pickW(seed,'frieze',menu.vilFrieze);
   S.drainage='timber_mizab_spout';
   if(frm.kind==='zabur_oven_cottage')S.yard_work='tabun_roof_oven';
   else if(frm.kind==='granary_croft')S.yard_work='beehive_silos';
   else if(frm.kind==='camel_court_homestead')S.yard_work='sablah_beast_trough';
   else if(frm.kind==='oasis_factor_house')S.yard_work='halite_factor_store';
   else if(frm.kind==='mini_oasis_qasr')S.yard_work='burj_and_well';
   else S.yard_work='yard_none';
  }
  return S;
 }

 function fill(seed,wealth,frm,S){
  void seed;void wealth;void frm;
  return{
   register:S.register==='urban'?'reg_urban':'reg_village',
   wall_tradition:S.wall_tradition,
   'F.roof':S.roof,
   portal:S.portal,
   window:S.window,
   oriel:S.oriel,
   frieze:S.frieze,
   drainage:S.drainage,
   yard_work:S.yard_work
  };
 }

 function needOf(H){
  const frm=H.frame;
  const frontClear=frm.register==='urban'?(frm.kind==='souq_arcade_tower'?1.35:.85):.95;
  return{w:H.lot.w,d:H.lot.d,h:frm.totalH,front:frontClear};
 }

 function extraTris(H){
  const frm=H.frame;
  if(frm.kind==='bridged_twin_shaft')return 2400;
  if(frm.kind==='dar_al_hajar_stepped')return 2800;
  if(frm.kind==='mini_oasis_qasr')return 2200;
  if(frm.kind==='granary_croft')return 900;
  return 650;
 }

 /* ---------------------------------------------------------------- architectural rules */
 const RULES={
  'register-height-and-storeys':H=>{
   const frm=H.frame,reg=H.style.register,bad=[];
   if(reg==='urban'){
    if(frm.storeys<4||frm.storeys>7)bad.push('urban storeys '+frm.storeys+' outside [4, 7]');
    if(!(frm.totalH>=URB_MIN_H&&frm.totalH<=URB_MAX_H))bad.push('urban totalH '+frm.totalH+' outside ['+URB_MIN_H+', '+URB_MAX_H+']');
   }else if(reg==='village'){
    if(frm.storeys<1||frm.storeys>3)bad.push('village storeys '+frm.storeys+' outside [1, 3]');
    if(!(frm.totalH>=VIL_MIN_H&&frm.totalH<=VIL_MAX_H))bad.push('village totalH '+frm.totalH+' outside ['+VIL_MIN_H+', '+VIL_MAX_H+']');
    if(frm.kind==='mini_oasis_qasr'&&!(frm.totalH<=QASR_MAX_H))bad.push('mini_oasis_qasr totalH '+frm.totalH+' > '+QASR_MAX_H);
   }else{
    bad.push('unknown register '+reg);
   }
   return bad;
  },
  'register-frame-and-tradition-coherence':H=>{
   const frm=H.frame,reg=H.style.register,bad=[];
   const regPart=PARTS[H.slots.register];
   const tradPart=PARTS[H.slots.wall_tradition];
   const roofPart=PARTS[H.slots['F.roof']];
   if(!regPart||regPart.reg!==reg)bad.push('register slot '+H.slots.register+' mismatches '+reg);
   if(reg==='urban'){
    if(URBAN_FRAMES.indexOf(frm.kind)<0)bad.push('urban house uses non-urban frame '+frm.kind);
    if(URBAN_TRADITIONS.indexOf(H.slots.wall_tradition)<0)bad.push('urban house uses invalid wall_tradition '+H.slots.wall_tradition);
   }else{
    if(VILLAGE_FRAMES.indexOf(frm.kind)<0)bad.push('village house uses non-village frame '+frm.kind);
    if(VILLAGE_TRADITIONS.indexOf(H.slots.wall_tradition)<0)bad.push('village house uses invalid wall_tradition '+H.slots.wall_tradition);
   }
   if(!tradPart||tradPart.reg!==reg)bad.push('wall_tradition '+H.slots.wall_tradition+' wrong register');
   if(!roofPart||roofPart.reg!==reg)bad.push('F.roof '+H.slots['F.roof']+' wrong register');
   return bad;
  },
  'register-ornament-restraint':H=>{
   const reg=H.style.register,bad=[];
   const wn=PARTS[H.slots.window],or=PARTS[H.slots.oriel],fr=PARTS[H.slots.frieze],pt=PARTS[H.slots.portal];
   if(reg==='village'){
    if(wn&&wn.qamariya)bad.push('village register forbids stained-glass qamariya window '+H.slots.window);
    if(pt&&pt.qamariya)bad.push('village register forbids urban qamariya portal '+H.slots.portal);
    if(or&&or.mashrabiya)bad.push('village register forbids urban mashrabiya oriel '+H.slots.oriel);
    if(fr&&fr.urbanOnly)bad.push('village register forbids urban juss geometric lacework '+H.slots.frieze);
   }else{
    if(!wn||!wn.qamariya)bad.push('urban Jabal house requires qamariya fanlight windows, got '+H.slots.window);
    if(!fr||!fr.juss)bad.push('urban Jabal house requires white juss relief frieze, got '+H.slots.frieze);
   }
   return bad;
  },
  'wealth-and-slot-vocabulary':H=>{
   const bad=[];
   for(const sl in H.slots){
    const pid=H.slots[sl],P=PARTS[pid];
    if(!P){bad.push(sl+': unknown part '+pid);continue;}
    if(P.slot!==sl)bad.push(sl+': part '+pid+' belongs to slot '+P.slot);
    if(P.wealth.indexOf(H.wealth)<0)bad.push(sl+': part '+pid+' disallowed on wealth '+H.wealth);
    if(P.reg&&P.reg!==H.style.register)bad.push(sl+': part '+pid+' restricted to register '+P.reg);
   }
   return bad;
  },
  'cliff-contract-geometry':H=>{
   const frm=H.frame,bad=[];
   if(Math.abs(frm.rearFlushZ+r2(frm.bodyD*.5))>.02)bad.push('rearFlushZ '+frm.rearFlushZ+' != -bodyD/2');
   if(!(frm.bodyW<=H.lot.w&&frm.bodyD<=H.lot.d))bad.push('body '+frm.bodyW+'x'+frm.bodyD+' exceeds lot '+H.lot.w+'x'+H.lot.d);
   return bad;
  },
  'triangle-cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' > cap '+CAP[H.wealth]]:[]
 };

 const BASE=KMH.create({
  name:'DSMOD',
  idPrefix:'dsmod-',
  kitId:'dasri',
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
  interior:null,
  rules:RULES,
  signature:H=>{
   const frm=H.frame,S=H.style;
   const sk=Object.keys(H.slots).sort().map(k=>k+'='+H.slots[k]).join(',');
   const gk=H.grafts?Object.keys(H.grafts).sort():[];
   const gStr=gk.length?'~'+gk.map(k=>k+'='+H.grafts[k]).join(','):'';
   return[S.register,H.wealth,frm.kind,frm.storeys+'st',S.wall_tradition,frm.bodyW+'x'+frm.bodyD,S.chirality,sk].join('|')+gStr;
  }
 });

 function enrich(H){
  H.register=H.style.register;
  return H;
 }

 const house0=BASE.house,edit0=BASE.edit;
 BASE.house=function(o){
  const opt=o==null?{}:o;
  const wRaw=opt.wealth==null?'middle':String(opt.wealth);
  const wKey=wRaw==='mid'?'middle':wRaw;
  const H=house0.call(BASE,Object.assign({},opt,{wealth:wKey}));
  return enrich(H);
 };
 BASE.edit=function(H,d){
  const N=edit0.call(BASE,H,d);
  const st=N['style'];
  if(d&&d.style==='register'){
   st.style=st.register==='urban'?'jabal':'village';
  }
  if(d&&d.slot==='wall_tradition'){
   st.wall_tradition=d.part;
   st.shibam=d.part==='shibam_qadad';
   st.haraz=d.part==='haraz_stone';
  }
  return enrich(N);
 };

 BASE.REGISTERS=REGISTERS;
 BASE.WEALTHS=WEALTHS;
 BASE.URBAN_FRAMES=URBAN_FRAMES;
 BASE.VILLAGE_FRAMES=VILLAGE_FRAMES;
 BASE.URBAN_TRADITIONS=URBAN_TRADITIONS;
 BASE.VILLAGE_TRADITIONS=VILLAGE_TRADITIONS;
 BASE.MOD_BOX=MOD_BOX;

 if(typeof DS_BOX!=='undefined'&&DS_BOX){
  Object.assign(DS_BOX,MOD_BOX);
 }

 return BASE;
})();
if(typeof module!=='undefined')module.exports=DSMOD;
