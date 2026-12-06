// prefix: et
/* ================================================================= ETERNIAN: modular architecture, the record (ETMOD)
   [G data]: plain records and pure functions on core/modhouse (KMODHOUSE.create); no three.js, no DOM, no || numeric defaults.
   Covers:
     1. Cyber / Gothic / Imperial-Chinese Bureaucratic Monumentality across 16 massing frames:
        - ~85% hexagonal & multi-hex compounds ('hex' | 'multi_hex') + ~15% rectilinear canal-frontage & spatial-infill ('canal_infill').
        - Poor ('poor'):     hex_silt_cell, elongated_hex_row, canal_infill_shophouse, knockdown_hex_crib, knockdown_canal_shed
        - Middle ('common'): hex_lantern_house, twin_hex_siheyuan, deco_buttress_hex, canal_arcade_infill, farport_qilou_hex, quarantine_bastion_hex
        - Rich ('ministry' | 'court'): double_eave_hex_palace, gothic_organ_hex_tower, tri_hex_mandarin_villa, ogee_scale_sanctuary, canal_guild_infill_hall
     2. Regional & Cultural Modes (o.region):
        - 'core':          Eternal State canals & ministries (white lime, Wright pattern-block, buff Gothic piers, glazed celadon flare, closed-eye masks/heads).
        - 'farport_upper': +212 m plateau permanent basalt/storm-slate/verdigris qilou & Dejima factor hexes + maritime donor accents.
        - 'farport_low':   <+50 m Ling-Ma tsunami-scour-zone 100% disposable pegged-oak pile-crib hexes & quay sheds (zero stone/brick/celadon).
        - 'yusar_border':  Veil/Tone quarantine frontier blind-base stone hex bastions + opt-in 'yusar' HV insulator & Faraday grafts.
        - 'exiles':        Unpainted Eternian Exiles (Battered Isle / Be-to-po & smuggler havens) — 0% closed-eye masks or Heir statuary,
                           0% gold/gilt, 0% cyan host strips, 0% State tubes/edicts/ancestor furniture; chiselled-blank (~75%), driftwood (~20%),
                           or open-eyed sea-prow figurehead (~5%) lintels, scoria/basalt plinths, storm-slate & olive-celadon roofs. */
const ETMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 if(typeof KMH.PRESET_POLICIES==='undefined'&&typeof require==='function'){
  require('../../../core/modhouse/20-modhouse-donors.js');
 }
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const HEX_AP=Math.cos(Math.PI/6);
 const WEALTHS=['poor','middle','rich'];
 const REGIONS=['core','farport_upper','farport_low','yusar_border','exiles'];
 const ALL=['poor','middle','rich'],PM=['poor','middle'],MR=['middle','rich'],RI=['rich'];

 const FORBIDDEN_EXILE_FURN=[
  'eternian_poor_mask_board',
  'eternian_common_mask_shelf',
  'eternian_court_ancestor_niche',
  'eternian_court_visor_case',
  'et_court_withdrawn_screen',
  'et_court_pneumatic_pedestal',
  'et_court_talking_head_niche'
 ];

 function normRegion(r){
  if(r==null)return'core';
  const s=String(r).toLowerCase().replace(/-/g,'_');
  if(s==='farport_mole'||s==='farport_low'||s==='mole_wood')return'farport_low';
  if(s==='farport_upper'||s==='farport')return'farport_upper';
  if(s==='yusar_border'||s==='frontier'||s==='veil_frontier')return'yusar_border';
  if(s==='exiles'||s==='eternian_exiles'||s==='battered_isle')return'exiles';
  return'core';
 }

 /* 6-sided regular hex polygon matching etHex(R) in src/46-et-civic-kit.js (+z flat face on edge 1->2, positive shoelace area) */
 function hexPoly(R,cx,cz){
  const ox=cx==null?0:cx,oz=cz==null?0:cz,out=[];
  for(let i=0;i<6;i++){
   const a=i*Math.PI/3;
   out.push([r3(ox+R*Math.cos(a)),r3(oz+R*Math.sin(a))]);
  }
  return out;
 }

 /* 6-sided stretched lozenge-hex polygon (+z flat face of width fw at oz+hd, -z flat face at oz-hd, chamfered prows at ox+-hw) */
 function lozengeHexPoly(hw,fw,hd,cx,cz){
  const ox=cx==null?0:cx,oz=cz==null?0:cz,hfw=fw*.5;
  return[
   [r3(ox+hw),r3(oz)],
   [r3(ox+hfw),r3(oz+hd)],
   [r3(ox-hfw),r3(oz+hd)],
   [r3(ox-hw),r3(oz)],
   [r3(ox-hfw),r3(oz-hd)],
   [r3(ox+hfw),r3(oz-hd)]
  ];
 }

 function isRedHex(hex){
  const n=hex>>>0;
  const r=((n>>16)&255)/255,g=((n>>8)&255)/255,b=(n&255)/255;
  return r>.52&&r>g*1.62&&r>b*1.62;
 }

 const PARTS={
  /* locked plan geometry */
  plan_hex:                {slot:'plan_geom',wealth:ALL,tris:0,geom:'hex',name:'regular or stretched hexagonal plan'},
  plan_multi_hex:          {slot:'plan_geom',wealth:MR,tris:0,geom:'multi_hex',name:'axial linked multi-hex siheyuan compound'},
  plan_canal_infill:       {slot:'plan_geom',wealth:ALL,tris:0,geom:'canal_infill',name:'narrow rectilinear canal-frontage spatial infill'},

  /* locked tier style */
  style_poor:              {slot:'tier_style',wealth:['poor'],tris:0,tier:'poor',name:'poor canal & foreshore tier'},
  style_common:            {slot:'tier_style',wealth:PM,tris:0,tier:'common',name:'common burgher & factor tier'},
  style_ministry:          {slot:'tier_style',wealth:RI,tris:0,tier:'ministry',name:'ministry & mandarin tier'},
  style_court:             {slot:'tier_style',wealth:RI,tris:0,tier:'court',courtOnly:true,name:'Heir & court water-pavilion tier'},

  /* locked region mode */
  reg_core:                {slot:'region_mode',wealth:ALL,tris:0,region:'core',name:'Eternal State core circuits'},
  reg_farport_upper:       {slot:'region_mode',wealth:ALL,tris:0,region:'farport_upper',name:'Upper Farport +212 m storm plateau'},
  reg_farport_low:         {slot:'region_mode',wealth:ALL,tris:0,region:'farport_low',timberOnly:true,name:'Lower Farport <+50 m tsunami pile-crib zone'},
  reg_yusar_border:        {slot:'region_mode',wealth:ALL,tris:0,region:'yusar_border',name:'Veil / Tone quarantine frontier'},
  reg_exiles:              {slot:'region_mode',wealth:ALL,tris:0,region:'exiles',exileOnly:true,name:'Unpainted Eternian Exiles'},

  /* locked roof family (F.roof) */
  reed_hex_hip:            {slot:'F.roof',wealth:['poor'],tris:220,masonry:true,name:'flared marsh-reed six-hipped roof'},
  grey_tile_hex_hip:       {slot:'F.roof',wealth:PM,tris:320,masonry:true,name:'swept grey-tile six-hipped roof'},
  celadon_flare_hex:       {slot:'F.roof',wealth:MR,tris:480,masonry:true,celadon:true,name:'single-eave glazed celadon six-hipped roof with upturned horns'},
  chongyan_double_celadon: {slot:'F.roof',wealth:RI,tris:860,masonry:true,celadon:true,doubleEave:true,name:'Forbidden-City chongyan double-eave flared celadon roof'},
  gilt_bronze_ogee:        {slot:'F.roof',wealth:RI,tris:1120,masonry:true,gold:true,ogee:true,name:'fish-scale Bruce Goff ogee dome with gilt finial'},
  canal_deco_parapet:      {slot:'F.roof',wealth:PM,tris:280,masonry:true,name:'flat canal roof behind stepped Art-Deco gable parapet'},
  canal_flared_hip:        {slot:'F.roof',wealth:MR,tris:460,masonry:true,name:'upturned canal-frontage hipped tile or celadon roof'},
  storm_slate_hex:         {slot:'F.roof',wealth:ALL,tris:420,masonry:true,storm:true,name:'heavy storm-slate & verdigris-ribbed flared roof'},
  olive_celadon_hex:       {slot:'F.roof',wealth:MR,tris:540,masonry:true,oliveCeladon:true,name:'salt-fired muted olive-celadon flared roof (zero gold)'},
  exile_observatory_ogee:  {slot:'F.roof',wealth:RI,tris:1040,masonry:true,ogee:true,name:'gunmetal & verdigris fish-scale observatory ogee dome (zero gold)'},
  knockdown_plank_hip:     {slot:'F.roof',wealth:ALL,tris:310,timberOnly:true,name:'pegged sawn-plank knockdown hip/gable roof'},

  /* wall envelope */
  silt_battered:           {slot:'wall',wealth:['poor'],tris:180,masonry:true,mk:'silt',name:'battered canal-silt brick drum'},
  wright_pattern_block:    {slot:'wall',wealth:ALL,tris:260,masonry:true,mk:'block',name:'cast Wright geometric textile-block masonry'},
  white_lime_canal:        {slot:'wall',wealth:PM,tris:240,masonry:true,mk:'lime',name:'white limewash over cast block'},
  pale_buff_brick:         {slot:'wall',wealth:RI,tris:340,masonry:true,mk:'brick',name:'State pale-buff brick with dark stone courses'},
  alabaster_onyx_court:    {slot:'wall',wealth:RI,tris:420,masonry:true,mk:'alabaster',name:'onyx dado & glowing alabaster behind bronze tracery'},
  basalt_storm_ashlar:     {slot:'wall',wealth:ALL,tris:300,masonry:true,mk:'stone',name:'wind-hunkered dark basalt plinth & storm-lime ashlar'},
  scoria_palagonite:       {slot:'wall',wealth:ALL,tris:310,masonry:true,mk:'stone',exileSafe:true,name:'vesicular scoria & columnar basalt with palagonite mortar'},
  pegged_oak_planks:       {slot:'wall',wealth:ALL,tris:240,timberOnly:true,mk:'planks',name:'pegged oak/cypress board-and-batten timber walls'},

  /* vertex buttresses & corner piers */
  buttress_none:           {slot:'buttress',wealth:ALL,tris:0,name:'flush masonry corners'},
  lime_stepped_quoins:     {slot:'buttress',wealth:PM,tris:180,masonry:true,name:'stepped Deco lime & block vertex pilasters'},
  grundtvig_organ_piers:   {slot:'buttress',wealth:MR,tris:540,masonry:true,name:'stepped Grundtvig Gothic organ-pipe corner pier bundles'},
  gunmetal_deco_fins:      {slot:'buttress',wealth:MR,tris:380,masonry:true,name:'fluted gunmetal & bronze Art-Deco vertical fins'},
  battered_bastion_quoins: {slot:'buttress',wealth:ALL,tris:340,masonry:true,name:'battered dark-basalt quarantine corner buttresses'},
  pegged_timber_braces:    {slot:'buttress',wealth:ALL,tris:210,timberOnly:true,name:'tarred timber corner posts & pegged knee braces'},

  /* fenestration */
  plank_dark_shutters:     {slot:'window',wealth:['poor'],tris:120,name:'unglazed openings behind plank shutters'},
  deco_stepped_shutters:   {slot:'window',wealth:PM,tris:220,name:'glazed windows under stepped Deco heads with louvred shutters'},
  gothic_lancet_triplets:  {slot:'window',wealth:MR,tris:420,name:'bundled 3-light pointed Gothic lancets with bronze tracery'},
  alabaster_tracery_wheel: {slot:'window',wealth:RI,tris:520,name:'alabaster/onyx bronze tracery & 12-spoke rose oculus'},
  farport_storm_shutters:  {slot:'window',wealth:ALL,tris:260,name:'gunmetal-banded maritime storm shutters'},
  frontier_barred_lancets: {slot:'window',wealth:ALL,tris:280,name:'upper bronze-barred quarantine lancets'},
  knockdown_louvre_band:   {slot:'window',wealth:ALL,tris:190,timberOnly:true,name:'pegged-timber celadon/slate louvred shutter band'},

  /* doorway ancestor / exile orthodoxy lintel */
  painted_chalk_face:      {slot:'ancestor',wealth:['poor'],tris:60,closedEye:true,stateIdeology:true,name:'ochre & chalk closed-eye face painted on lime panel'},
  terracotta_door_mask:    {slot:'ancestor',wealth:PM,tris:260,closedEye:true,stateIdeology:true,name:'corbelled closed-eye terracotta ancestor door-mask'},
  lead_door_mask:          {slot:'ancestor',wealth:ALL,tris:260,closedEye:true,stateIdeology:true,name:'closed-eye cast-lead ancestor door-mask'},
  gilt_corbel_head:        {slot:'ancestor',wealth:RI,tris:440,closedEye:true,gold:true,stateIdeology:true,name:'gilt/bronze faceted ancestor head on stone corbel'},
  exile_chiselled_blank:   {slot:'ancestor',wealth:ALL,tris:110,exileMode:'chiselled_blank',eyes:'none',name:'stepped basalt lintel with chiselled-blank Heir mask scar'},
  exile_driftwood_board:   {slot:'ancestor',wealth:ALL,tris:95,exileMode:'driftwood_board',eyes:'none',name:'pegged weathered driftwood transom plank with iron bolts'},
  exile_open_figurehead:   {slot:'ancestor',wealth:MR,tris:220,exileMode:'open_eyed_figurehead',eyes:'open',name:'carved sea-prow bust with defiant wide-open inlaid eyes'},

  /* Exile lintel mirror slot (explicitly inspected by Exile orthodoxy audits) */
  lintel_state_mask:       {slot:'exile_lintel',wealth:ALL,tris:0,stateOnly:true,name:'standard Eternal State closed-eye mask/head'},
  chiselled_blank:         {slot:'exile_lintel',wealth:ALL,tris:0,exileOnly:true,name:'chiselled-blank basalt lintel scar (~75%)'},
  driftwood_board:         {slot:'exile_lintel',wealth:ALL,tris:0,exileOnly:true,name:'pegged driftwood lintel board (~20%)'},
  open_eyed_figurehead:    {slot:'exile_lintel',wealth:MR,tris:0,exileOnly:true,name:'open-eyed ship figurehead bust (~5%)'},

  /* cybernetic / maritime / frontier / exile utility dress */
  cyber_none:              {slot:'cyber_state',wealth:ALL,tris:0,name:'no external mechanical rig'},
  pneumatic_standpipe:     {slot:'cyber_state',wealth:MR,tris:240,stateIdeology:true,name:'municipal bronze pneumatic dispatch standpipe & capsule hatch'},
  talking_head_console:    {slot:'cyber_state',wealth:RI,tris:310,stateIdeology:true,facesScreen:true,name:'recessed talking-head CRT ancestor terminal niche'},
  host_cyan_bus:           {slot:'cyber_state',wealth:RI,tris:220,stateIdeology:true,cyan:true,name:'calm cyan (0x39d6e8) Ancient relic-bus strip & alabaster lamp'},
  farport_cargo_davit:     {slot:'cyber_state',wealth:ALL,tris:240,name:'slewing brass & gunmetal cliff-quay cargo davit'},
  knockdown_tally_hoist:   {slot:'cyber_state',wealth:ALL,tris:190,timberOnly:true,name:'pegged timber cathead hoist beam & rope block'},
  frontier_decon_trough:   {slot:'cyber_state',wealth:ALL,tris:260,name:'cut-stone alkali decontamination trough & porcelain riser'},
  exile_smuggler_rig:      {slot:'cyber_state',wealth:ALL,tris:280,exileSafe:true,name:'cantilevered driftwood sea-gallery, iron cliff-hoist davit & coir bollard'},

  /* roofline crest */
  crest_plain:             {slot:'crest',wealth:ALL,tris:0,name:'unadorned ridge cap'},
  celadon_owl_horns:       {slot:'crest',wealth:MR,tris:160,masonry:true,name:'upturned celadon/slate chiwen ridge-end horns'},
  alabaster_hex_lantern:   {slot:'crest',wealth:MR,tris:340,masonry:true,name:'raised hexagonal bronze & alabaster clerestory lantern'},
  bronze_lotus_finial:     {slot:'crest',wealth:ALL,tris:180,masonry:true,name:'stepped bronze & verdigris spire finial (zero gold)'},
  gold_court_spire:        {slot:'crest',wealth:RI,tris:210,masonry:true,gold:true,stateIdeology:true,name:'stepped gilt court spire finial'},
  wood_ridge_monitor:      {slot:'crest',wealth:ALL,tris:220,timberOnly:true,name:'louvred pegged-plank harbour ridge monitor'},

  /* street & lintel signage */
  sign_none:               {slot:'signage',wealth:ALL,tris:0,name:'no street board'},
  cobalt_shop_banner:      {slot:'signage',wealth:ALL,tris:90,name:'secular cobalt resist-dyed cloth trade banner'},
  state_porcelain_plaque:  {slot:'signage',wealth:MR,tris:80,stateIdeology:true,name:'State porcelain office: register plaque'},
  censorate_warn_stele:    {slot:'signage',wealth:ALL,tris:110,stateIdeology:true,name:'Censorate quarantine warning stele'},
  exile_tarred_numeral:    {slot:'signage',wealth:ALL,tris:85,exileSafe:true,name:'unpainted carved basalt & tarred driftwood hull-tally board'}
 };

 /* Exact 85% hex/multi_hex + 15% canal_infill weights across every wealth & region */
 const REGION_FRAMES={
  core:{
   poor:  [['hex_silt_cell',45],['elongated_hex_row',40],['canal_infill_shophouse',15]],
   middle:[['hex_lantern_house',30],['twin_hex_siheyuan',28],['deco_buttress_hex',27],['canal_arcade_infill',15]],
   rich:  [['double_eave_hex_palace',28],['gothic_organ_hex_tower',22],['tri_hex_mandarin_villa',20],['ogee_scale_sanctuary',15],['canal_guild_infill_hall',15]]
  },
  farport_upper:{
   poor:  [['elongated_hex_row',50],['hex_silt_cell',35],['canal_infill_shophouse',15]],
   middle:[['farport_qilou_hex',50],['hex_lantern_house',20],['deco_buttress_hex',15],['canal_arcade_infill',15]],
   rich:  [['double_eave_hex_palace',35],['farport_qilou_hex',25],['tri_hex_mandarin_villa',25],['canal_guild_infill_hall',15]]
  },
  farport_low:{
   poor:  [['knockdown_hex_crib',85],['knockdown_canal_shed',15]],
   middle:[['knockdown_hex_crib',85],['knockdown_canal_shed',15]],
   rich:  [['knockdown_hex_crib',85],['knockdown_canal_shed',15]]
  },
  yusar_border:{
   poor:  [['hex_silt_cell',50],['elongated_hex_row',35],['canal_infill_shophouse',15]],
   middle:[['quarantine_bastion_hex',58],['deco_buttress_hex',27],['canal_arcade_infill',15]],
   rich:  [['quarantine_bastion_hex',35],['gothic_organ_hex_tower',25],['double_eave_hex_palace',25],['canal_guild_infill_hall',15]]
  },
  exiles:{
   poor:  [['hex_silt_cell',45],['elongated_hex_row',40],['canal_infill_shophouse',15]],
   middle:[['farport_qilou_hex',32],['hex_lantern_house',28],['twin_hex_siheyuan',25],['canal_arcade_infill',15]],
   rich:  [['double_eave_hex_palace',30],['tri_hex_mandarin_villa',25],['gothic_organ_hex_tower',18],['ogee_scale_sanctuary',12],['canal_guild_infill_hall',15]]
  }
 };

 const WEALTH_MENU={
  poor:  {frame:REGION_FRAMES.core.poor},
  middle:{frame:REGION_FRAMES.core.middle},
  rich:  {frame:REGION_FRAMES.core.rich}
 };

 const ALL_FRAME_KINDS=[
  'hex_silt_cell','elongated_hex_row','canal_infill_shophouse','knockdown_hex_crib','knockdown_canal_shed',
  'hex_lantern_house','twin_hex_siheyuan','deco_buttress_hex','canal_arcade_infill','farport_qilou_hex','quarantine_bastion_hex',
  'double_eave_hex_palace','gothic_organ_hex_tower','tri_hex_mandarin_villa','ogee_scale_sanctuary','canal_guild_infill_hall'
 ];

 const CAP={poor:55000,middle:95000,rich:145000};
 const FRAME_TRIS={poor:2200,middle:3800,rich:5600};

 const LOCKED_SLOTS=['frame','plan_geom','F.roof','tier_style','region_mode'];
 const GRAFT_SLOTS={
  'G.awning':{
   category:'awning',
   allowDonors:['yusar','iziz-vernacular','eternian-exiles','ringsea-pirates','islanders'],
   forbidTags:['sacred','brutalist','siege','dunmer','zeijani','dasri'],
   when:(w,F,S)=>S.region!=='farport_low'&&(S.region!=='exiles'||true)
  },
  'G.grill':{
   category:'window_grill',
   allowDonors:['yusar','marr','ringsea-pirates'],
   forbidTags:['imperial','sacred','brutalist','siege','dunmer'],
   when:(w,F,S)=>S.region!=='farport_low'
  },
  'G.parapet':{
   category:'parapet_accent',
   allowDonors:['yusar','marr','eternian-exiles','ringsea-pirates','islanders'],
   forbidTags:['imperial','sacred','brutalist','siege','weapon','dunmer'],
   when:(w,F,S)=>S.region!=='farport_low'
  },
  'G.light':{
   category:'fixture_light',
   allowDonors:['yusar','iziz-vernacular','marr'],
   forbidTags:['sacred','brutalist','fire','zeijani'],
   when:(w,F,S)=>S.region!=='farport_low'&&S.region!=='exiles'
  },
  'G.yard':{
   category:'yard_dress',
   allowDonors:['yusar','iziz-vernacular','eternian-exiles','ringsea-pirates','islanders'],
   forbidTags:['imperial','sacred','brutalist','siege','dunmer'],
   when:(w,F,S)=>S.region!=='farport_low'
  }
 };

 /* ---------------------------------------------------------------- procedural massing (frameOf) */
 function frameOf(seed,wealth,kind0,o){
  const opt=o||{};
  const region=normRegion(opt.region);
  const menu=REGION_FRAMES[region][wealth];
  const allowed=menu.map(e=>e[0]);
  let kind;
  if(opt.frame!=null&&ALL_FRAME_KINDS.indexOf(String(opt.frame))>=0){
   const req=String(opt.frame);
   if(region==='farport_low'&&(req!=='knockdown_hex_crib'&&req!=='knockdown_canal_shed')){
    kind=allowed[0];
   }else if(region!=='farport_low'&&(req==='knockdown_hex_crib'||req==='knockdown_canal_shed')){
    kind=allowed[0];
   }else{
    kind=req;
   }
  }else if(region==='core'&&allowed.indexOf(kind0)>=0){
   kind=kind0;
  }else{
   kind=pickW(seed,'rframe:'+region,menu);
  }
  const chir=u(seed,'chir',4)<.5?-1:1;

  /* ---- 1. knockdown_hex_crib (farport_low <+50 m pegged-oak hex on X-braced pile crib) ---- */
  if(kind==='knockdown_hex_crib'){
   const storeys=wealth==='poor'?(u(seed,'khSt',7)<.35?2:1):2;
   const R=r2(wealth==='poor'?rng(seed,'khR',3.75,4.15):rng(seed,'khR',4.10,4.45));
   const plinth=r2(rng(seed,'khG',.58,.74));
   const sh=r2(rng(seed,'khSh',2.75,2.92));
   const roofH=r2(rng(seed,'khRh',2.35,2.68));
   const cz=-0.35;
   const F={
    kind,planGeom:'hex',wealth,region,chir,storeys,
    plinth,sh,roofH,blindGround:false,qilou:false,doubleEave:false,
    flare:r2(rng(seed,'flr',.18,.26)),
    hex:{cx:0,cz,R,ap:r3(R*HEX_AP)},
    door:{x:0,z:r3(cz+R*HEX_AP),w:1.22,h:2.24}
   };
   return{lot:{w:11.6,d:12.2,h:10.6},frame:F};
  }

  /* ---- 2. knockdown_canal_shed (farport_low <+50 m narrow pile-crib quay loft) ---- */
  if(kind==='knockdown_canal_shed'){
   const storeys=wealth==='poor'?(u(seed,'kcSt',7)<.55?2:1):2;
   const W=r2(rng(seed,'kcW',5.50,6.05)),D=r2(rng(seed,'kcD',8.50,9.20));
   const plinth=r2(rng(seed,'kcG',.58,.72));
   const sh=r2(rng(seed,'kcSh',2.75,2.90));
   const roofH=r2(rng(seed,'kcRh',2.05,2.35));
   const cz=-0.35,doorX=r2(chir*1.15);
   const F={
    kind,planGeom:'canal_infill',wealth,region,chir,storeys,
    plinth,sh,roofH,blindGround:false,qilou:false,doubleEave:false,
    flare:.16,
    rect:{cx:0,cz,w:W,d:D},
    door:{x:doorX,z:r3(cz+D*.5),w:1.20,h:2.24}
   };
   return{lot:{w:11.6,d:12.2,h:10.6},frame:F};
  }

  /* ---- 3. hex_silt_cell (poor 1 st battered silt/block/scoria hex drum) ---- */
  if(kind==='hex_silt_cell'){
   const R=r2(rng(seed,'hsR',3.45,3.85));
   const plinth=r2(rng(seed,'hsG',.30,.44));
   const sh=r2(rng(seed,'hsSh',2.82,3.12));
   const roofH=r2(rng(seed,'hsRh',2.65,3.05));
   const cz=-0.25;
   const F={
    kind,planGeom:'hex',wealth,region,chir,storeys:1,
    plinth,sh,roofH,blindGround:false,qilou:false,doubleEave:false,
    flare:r2(rng(seed,'flr',.24,.32)),
    hex:{cx:0,cz,R,ap:r3(R*HEX_AP)},
    door:{x:0,z:r3(cz+R*HEX_AP),w:1.10,h:2.12}
   };
   return{lot:{w:10.4,d:10.8,h:8.2},frame:F};
  }

  /* ---- 4. elongated_hex_row (poor 1-2 st stretched 6-sided lozenge-hex cottage) ---- */
  if(kind==='elongated_hex_row'){
   const storeys=u(seed,'ehSt',8)<.45?2:1;
   const hw=r2(rng(seed,'ehHw',3.95,4.30)),fw=r2(rng(seed,'ehFw',4.30,4.75)),hd=r2(rng(seed,'ehHd',3.00,3.30));
   const plinth=r2(rng(seed,'ehG',.30,.44));
   const sh=r2(storeys===2?rng(seed,'ehSh',2.55,2.70):rng(seed,'ehSh',2.85,3.10));
   const roofH=r2(storeys===2?rng(seed,'ehRh',1.75,1.98):rng(seed,'ehRh',2.25,2.55));
   const cz=-0.25;
   const F={
    kind,planGeom:'hex',wealth,region,chir,storeys,
    plinth,sh,roofH,blindGround:false,qilou:false,doubleEave:false,
    flare:r2(rng(seed,'flr',.22,.30)),
    lozenge:{cx:0,cz,hw,fw,hd},
    door:{x:0,z:r3(cz+hd),w:1.12,h:2.14}
   };
   return{lot:{w:10.4,d:10.8,h:8.2},frame:F};
  }

  /* ---- 5. canal_infill_shophouse (poor ~15% narrow rectilinear canal-quay slot house) ---- */
  if(kind==='canal_infill_shophouse'){
   const storeys=u(seed,'ciSt',9)<.60?2:1;
   const W=r2(rng(seed,'ciW',5.15,5.60)),D=r2(rng(seed,'ciD',8.10,8.70));
   const plinth=r2(rng(seed,'ciG',.32,.45));
   const sh=r2(storeys===2?rng(seed,'ciSh',2.62,2.78):rng(seed,'ciSh',2.95,3.20));
   const roofH=r2(rng(seed,'ciRh',1.35,1.65));
   const cz=-0.20,doorX=r2(-chir*1.10);
   const F={
    kind,planGeom:'canal_infill',wealth,region,chir,storeys,
    plinth,sh,roofH,blindGround:false,qilou:false,doubleEave:false,
    flare:.22,
    rect:{cx:0,cz,w:W,d:D},
    door:{x:doorX,z:r3(cz+D*.5),w:1.10,h:2.15}
   };
   return{lot:{w:10.4,d:10.8,h:8.2},frame:F};
  }

  /* ---- 6. hex_lantern_house (middle 2 st hex drum + Grundtvig pilasters + alabaster hex lantern) ---- */
  if(kind==='hex_lantern_house'){
   const R=r2(rng(seed,'hlR',4.70,5.15));
   const plinth=r2(rng(seed,'hlG',.42,.58));
   const sh=r2(rng(seed,'hlSh',3.05,3.22));
   const roofH=r2(rng(seed,'hlRh',2.75,3.10));
   const cz=-0.35;
   const F={
    kind,planGeom:'hex',wealth,region,chir,storeys:2,
    plinth,sh,roofH,blindGround:false,qilou:false,doubleEave:false,lantern:true,
    flare:r2(rng(seed,'flr',.28,.38)),
    hex:{cx:0,cz,R,ap:r3(R*HEX_AP)},
    door:{x:0,z:r3(cz+R*HEX_AP),w:1.26,h:2.38}
   };
   return{lot:{w:14.2,d:15.6,h:13.4},frame:F};
  }

  /* ---- 7. twin_hex_siheyuan (middle linked front gate-hex + screen court + 2 st rear main hex) ---- */
  if(kind==='twin_hex_siheyuan'){
   const R=r2(rng(seed,'tsR',4.05,4.35));
   const gateR=r2(rng(seed,'tsGr',2.35,2.55));
   const plinth=r2(rng(seed,'tsG',.38,.52));
   const sh=r2(rng(seed,'tsSh',2.98,3.16));
   const roofH=r2(rng(seed,'tsRh',2.55,2.85));
   const rearCz=-2.55,gateCz=4.15;
   const F={
    kind,planGeom:'multi_hex',wealth,region,chir,storeys:2,
    plinth,sh,roofH,blindGround:false,qilou:false,doubleEave:false,
    flare:r2(rng(seed,'flr',.28,.36)),
    hex:{cx:0,cz:rearCz,R,ap:r3(R*HEX_AP)},
    gateHex:{cx:0,cz:gateCz,R:gateR,ap:r3(gateR*HEX_AP),h:3.10},
    court:{w:r2(rng(seed,'tsCw',11.8,12.6)),z0:rearCz,z1:gateCz},
    door:{x:0,z:r3(gateCz+gateR*HEX_AP),w:1.32,h:2.38},
    hallDoor:{x:0,z:r3(rearCz+R*HEX_AP),w:1.24,h:2.34}
   };
   return{lot:{w:14.2,d:15.6,h:13.4},frame:F};
  }

  /* ---- 8. deco_buttress_hex (middle 2 st urban hex + projecting fluted gunmetal Deco bay + lancets) ---- */
  if(kind==='deco_buttress_hex'){
   const R=r2(rng(seed,'dbR',4.65,5.05));
   const plinth=r2(rng(seed,'dbG',.44,.60));
   const sh=r2(rng(seed,'dbSh',3.08,3.25));
   const roofH=r2(rng(seed,'dbRh',2.85,3.20));
   const cz=-0.35;
   const F={
    kind,planGeom:'hex',wealth,region,chir,storeys:2,
    plinth,sh,roofH,blindGround:false,qilou:false,doubleEave:false,
    decoBay:{face:chir>0?0:2,w:2.30,proj:.85},
    flare:r2(rng(seed,'flr',.30,.38)),
    hex:{cx:0,cz,R,ap:r3(R*HEX_AP)},
    door:{x:0,z:r3(cz+R*HEX_AP),w:1.28,h:2.40}
   };
   return{lot:{w:14.2,d:15.6,h:13.4},frame:F};
  }

  /* ---- 9. canal_arcade_infill (middle ~15% narrow 2 st rectilinear canal-frontage qilou infill) ---- */
  if(kind==='canal_arcade_infill'){
   const W=r2(rng(seed,'caW',6.40,6.90)),D=r2(rng(seed,'caD',9.80,10.70));
   const plinth=r2(rng(seed,'caG',.42,.56));
   const sh=r2(rng(seed,'caSh',3.08,3.25));
   const roofH=r2(rng(seed,'caRh',2.55,2.95));
   const cz=-0.45;
   const F={
    kind,planGeom:'canal_infill',wealth,region,chir,storeys:2,
    plinth,sh,roofH,blindGround:false,qilou:true,doubleEave:false,
    flare:r2(rng(seed,'flr',.28,.36)),
    rect:{cx:0,cz,w:W,d:D},
    door:{x:0,z:r3(cz+D*.5),w:1.28,h:2.38}
   };
   return{lot:{w:14.2,d:15.6,h:13.4},frame:F};
  }

  /* ---- 10. farport_qilou_hex (farport_upper +212 m / exiles basalt-plinth sea-arcade hex) ---- */
  if(kind==='farport_qilou_hex'){
   const isRich=wealth==='rich';
   const R=r2(isRich?rng(seed,'fqR',5.70,6.15):rng(seed,'fqR',4.80,5.20));
   const plinth=r2(rng(seed,'fqG',.52,.72));
   const sh=r2(isRich?rng(seed,'fqSh',3.35,3.55):rng(seed,'fqSh',3.05,3.24));
   const roofH=r2(isRich?rng(seed,'fqRh',3.55,4.05):rng(seed,'fqRh',2.85,3.25));
   const cz=-0.40;
   const F={
    kind,planGeom:'hex',wealth,region,chir,storeys:2,
    plinth,sh,roofH,blindGround:false,qilou:true,doubleEave:isRich,
    flare:r2(rng(seed,'flr',.30,.40)),
    hex:{cx:0,cz,R,ap:r3(R*HEX_AP)},
    door:{x:0,z:r3(cz+R*HEX_AP),w:1.34,h:2.42}
   };
   return{lot:isRich?{w:22.4,d:19.6,h:19.2}:{w:14.2,d:15.6,h:13.4},frame:F};
  }

  /* ---- 11. quarantine_bastion_hex (yusar_border fortified blind-base stone hex tower) ---- */
  if(kind==='quarantine_bastion_hex'){
   const isRich=wealth==='rich';
   const storeys=isRich?3:2;
   const R=r2(isRich?rng(seed,'qbR',5.35,5.80):rng(seed,'qbR',4.75,5.15));
   const plinth=r2(rng(seed,'qbG',.56,.76));
   const sh=r2(isRich?rng(seed,'qbSh',3.22,3.40):rng(seed,'qbSh',3.08,3.26));
   const roofH=r2(isRich?rng(seed,'qbRh',3.30,3.75):rng(seed,'qbRh',2.75,3.15));
   const cz=-0.45;
   const F={
    kind,planGeom:'hex',wealth,region,chir,storeys,
    plinth,sh,roofH,blindGround:true,qilou:false,doubleEave:false,
    flare:r2(rng(seed,'flr',.24,.32)),
    hex:{cx:0,cz,R,ap:r3(R*HEX_AP)},
    door:{x:0,z:r3(cz+R*HEX_AP),w:1.30,h:2.38}
   };
   return{lot:isRich?{w:22.4,d:19.6,h:19.2}:{w:14.2,d:15.6,h:13.4},frame:F};
  }

  /* ---- 12. double_eave_hex_palace (rich Forbidden-City chongyan double-eave hex hall) ---- */
  if(kind==='double_eave_hex_palace'){
   const R=r2(rng(seed,'dpR',5.90,6.40));
   const plinth=r2(rng(seed,'dpG',.62,.82));
   const sh=r2(rng(seed,'dpSh',3.45,3.68));
   const roofH=r2(rng(seed,'dpRh',4.10,4.60));
   const cz=-0.65;
   const F={
    kind,planGeom:'hex',wealth,region,chir,storeys:2,
    plinth,sh,roofH,blindGround:false,qilou:false,doubleEave:true,
    flare:r2(rng(seed,'flr',.38,.46)),
    hex:{cx:0,cz,R,ap:r3(R*HEX_AP)},
    podium:{w:r2(rng(seed,'dpPw',19.2,20.6)),d:r2(rng(seed,'dpPd',16.8,17.8))},
    door:{x:0,z:r3(cz+R*HEX_AP),w:1.56,h:2.82}
   };
   return{lot:{w:22.4,d:19.6,h:19.2},frame:F};
  }

  /* ---- 13. gothic_organ_hex_tower (rich 3 st setback Grundtvig organ-pipe hex tower + wheel oculus) ---- */
  if(kind==='gothic_organ_hex_tower'){
   const R0=r2(rng(seed,'gtR',5.55,5.95)),R1=r2(R0-.52),R2=r2(R0-1.02);
   const plinth=r2(rng(seed,'gtG',.58,.76));
   const sh=r2(rng(seed,'gtSh',3.28,3.46));
   const roofH=r2(rng(seed,'gtRh',3.85,4.35));
   const cz=-0.55;
   const F={
    kind,planGeom:'hex',wealth,region,chir,storeys:3,
    plinth,sh,roofH,blindGround:region==='yusar_border',qilou:false,doubleEave:false,wheelOculus:true,
    flare:r2(rng(seed,'flr',.36,.44)),
    hex:{cx:0,cz,R:R0,R1,R2,ap:r3(R0*HEX_AP),coreR:R2},
    podium:{w:19.4,d:17.2},
    door:{x:0,z:r3(cz+R0*HEX_AP),w:1.52,h:2.78}
   };
   return{lot:{w:22.4,d:19.6,h:19.2},frame:F};
  }

  /* ---- 14. tri_hex_mandarin_villa (rich axial 3-hex Forbidden-Court compound + reflecting basin) ---- */
  if(kind==='tri_hex_mandarin_villa'){
   const R=r2(rng(seed,'tmR',4.55,4.85)),wingR=r2(rng(seed,'tmWr',2.95,3.15));
   const plinth=r2(rng(seed,'tmG',.55,.72));
   const sh=r2(rng(seed,'tmSh',3.35,3.55));
   const roofH=r2(rng(seed,'tmRh',3.55,3.95));
   const mainCz=-2.15,wingCx=r2(rng(seed,'tmWx',6.55,6.85)),wingCz=1.45;
   const F={
    kind,planGeom:'multi_hex',wealth,region,chir,storeys:2,
    plinth,sh,roofH,blindGround:false,qilou:false,doubleEave:true,
    flare:r2(rng(seed,'flr',.36,.45)),
    hex:{cx:0,cz:mainCz,R,ap:r3(R*HEX_AP)},
    wingL:{cx:-wingCx,cz:wingCz,R:wingR,ap:r3(wingR*HEX_AP),h:r2(sh*.94)},
    wingR:{cx:wingCx,cz:wingCz,R:wingR,ap:r3(wingR*HEX_AP),h:r2(sh*.94)},
    podium:{w:20.8,d:17.8},
    door:{x:0,z:r3(mainCz+R*HEX_AP),w:1.52,h:2.76}
   };
   return{lot:{w:22.4,d:19.6,h:19.2},frame:F};
  }

  /* ---- 15. ogee_scale_sanctuary (rich court / exile fish-scale Bruce Goff ogee dome in water basin) ---- */
  if(kind==='ogee_scale_sanctuary'){
   const R=r2(rng(seed,'osR',5.05,5.45));
   const plinth=r2(rng(seed,'osG',.92,1.14));
   const sh=r2(rng(seed,'osSh',4.65,5.10));
   const roofH=r2(rng(seed,'osRh',5.10,5.65));
   const cz=-0.45;
   const F={
    kind,planGeom:'hex',wealth,region,chir,storeys:1,
    plinth,sh,roofH,blindGround:false,qilou:false,doubleEave:false,ogee:true,
    flare:.28,
    hex:{cx:0,cz,R,ap:r3(R*HEX_AP)},
    pool:{w:19.4,d:17.4},
    door:{x:0,z:r3(cz+R*HEX_AP),w:1.58,h:2.88}
   };
   return{lot:{w:22.4,d:19.6,h:19.2},frame:F};
  }

  /* ---- 16. canal_guild_infill_hall (rich ~15% narrow 3 st monumental canal-frontage guild/factor hall) ---- */
  const storeys=u(seed,'cgSt',10)<.55?3:2;
  const W=r2(rng(seed,'cgW',8.10,8.65)),D=r2(rng(seed,'cgD',12.20,13.10));
  const plinth=r2(rng(seed,'cgG',.54,.70));
  const sh=r2(storeys===3?rng(seed,'cgSh',3.20,3.38):rng(seed,'cgSh',3.55,3.78));
  const roofH=r2(rng(seed,'cgRh',3.45,3.95));
  const cz=-0.50;
  const F={
   kind:'canal_guild_infill_hall',planGeom:'canal_infill',wealth,region,chir,storeys,
   plinth,sh,roofH,blindGround:false,qilou:true,doubleEave:true,
   flare:r2(rng(seed,'flr',.34,.44)),
   rect:{cx:0,cz,w:W,d:D},
   podium:{w:19.8,d:17.4},
   door:{x:0,z:r3(cz+D*.5),w:1.54,h:2.80}
  };
  return{lot:{w:22.4,d:19.6,h:19.2},frame:F};
 }

 /* ---------------------------------------------------------------- style & slots */
 function styleOf(seed,wealth,F,o){
  void o;
  const region=F.region;
  const S={};
  S.region=region;
  S.chirality=F.chir>0?'right':'left';
  S.planSlot=F.planGeom==='multi_hex'?'plan_multi_hex':(F.planGeom==='canal_infill'?'plan_canal_infill':'plan_hex');
  S.regionSlot='reg_'+region;

  if(wealth==='poor')S.tierStyle='poor';
  else if(wealth==='middle')S.tierStyle='common';
  else if(F.kind==='ogee_scale_sanctuary'&&region==='core')S.tierStyle='court';
  else S.tierStyle='ministry';
  S.tierSlot='style_'+S.tierStyle;

  /* 1. Lower Farport (<+50 m Ling-Ma tsunami zone): 100% disposable pegged timber */
  if(region==='farport_low'){
   S.wall='pegged_oak_planks';
   S.roof='knockdown_plank_hip';
   S.buttress='pegged_timber_braces';
   S.window='knockdown_louvre_band';
   S.ancestor='lead_door_mask';
   S.exileLintel='lintel_state_mask';
   S.lintelEyes='closed';
   S.cyber=u(seed,'flCy',21)<.75?'knockdown_tally_hoist':'cyber_none';
   S.crest=u(seed,'flCr',22)<.70?'wood_ridge_monitor':'crest_plain';
   S.signage=u(seed,'flSg',23)<.65?'cobalt_shop_banner':'sign_none';
   S.forbidGold=true;
   S.forbidCyan=true;
   S.forbidMasks=false;
   S.paletteHexes=[0x4a3426,0x6e5038,0x8fb8a0,0x6e7278,0x3a3632];
   S.fallbackFurn=wealth==='poor'
    ?['eternian_poor_reed_mat','generic_crate','generic_barrel','eternian_common_bench','generic_lamp_oil']
    :['eternian_common_register_desk','eternian_common_weighing_scale','generic_crate','generic_barrel','eternian_common_bench'];
   return S;
  }

  /* 2. Unpainted Eternian Exiles (Battered Isle / Be-to-po & Free Smuggler Havens) */
  if(region==='exiles'){
   S.wall=wealth==='poor'?'scoria_palagonite':(u(seed,'exWl',24)<.68?'scoria_palagonite':'wright_pattern_block');
   if(F.ogee){
    S.roof='exile_observatory_ogee';
   }else if(F.planGeom==='canal_infill'&&wealth==='poor'){
    S.roof='canal_deco_parapet';
   }else if(wealth==='poor'){
    S.roof='storm_slate_hex';
   }else{
    S.roof=u(seed,'exRf',25)<.58?'storm_slate_hex':'olive_celadon_hex';
   }
   S.buttress=wealth==='poor'
    ?(u(seed,'exBt',26)<.55?'battered_bastion_quoins':'buttress_none')
    :(wealth==='middle'
     ?pickW(seed,'exBtM',[['battered_bastion_quoins',4],['lime_stepped_quoins',3],['gunmetal_deco_fins',3]])
     :pickW(seed,'exBtR',[['grundtvig_organ_piers',5],['battered_bastion_quoins',3],['gunmetal_deco_fins',2]]));
   S.window=wealth==='poor'
    ?'farport_storm_shutters'
    :(wealth==='middle'
     ?pickW(seed,'exWnM',[['farport_storm_shutters',5],['gothic_lancet_triplets',3],['deco_stepped_shutters',2]])
     :pickW(seed,'exWnR',[['gothic_lancet_triplets',6],['alabaster_tracery_wheel',4]]));

   /* Canonical Battered Isle lintel law: ~75% chiselled_blank, ~20% driftwood_board, ~5% open_eyed_figurehead (MR only) */
   const lRoll=u(seed,'exLintel',27);
   if(wealth==='poor'){
    S.exileLintel=lRoll<.78?'chiselled_blank':'driftwood_board';
   }else{
    S.exileLintel=lRoll<.74?'chiselled_blank':(lRoll<.94?'driftwood_board':'open_eyed_figurehead');
   }
   S.ancestor=S.exileLintel==='open_eyed_figurehead'
    ?'exile_open_figurehead'
    :(S.exileLintel==='driftwood_board'?'exile_driftwood_board':'exile_chiselled_blank');
   S.lintelEyes=S.exileLintel==='open_eyed_figurehead'?'open':'none';
   S.seaGallery=wealth!=='poor'&&u(seed,'exGal',28)<.65;
   S.cyber=wealth==='poor'?(u(seed,'exCy',29)<.55?'exile_smuggler_rig':'cyber_none'):'exile_smuggler_rig';
   S.crest=wealth==='poor'
    ?'crest_plain'
    :(F.lantern?'alabaster_hex_lantern':pickW(seed,'exCr',[['bronze_lotus_finial',5],['celadon_owl_horns',4],['crest_plain',1]]));
   S.signage=u(seed,'exSg',30)<.65?'exile_tarred_numeral':(u(seed,'exSg2',31)<.5?'cobalt_shop_banner':'sign_none');
   S.forbidGold=true;
   S.forbidCyan=true;
   S.forbidMasks=true;
   /* Scoria, columnar basalt, storm-slate, salt-fired olive-celadon (0x687c70), bronze, cupronickel, driftwood */
   S.paletteHexes=[0x2e2c30,0x44444a,0x687c70,0x5e9c86,0x9c7a3c,0x6e5038];
   if(wealth==='poor'){
    S.fallbackFurn=['eternian_poor_reed_mat','bp_bare_lintel_hearth','eternian_poor_block_bench','generic_crate','generic_barrel'];
   }else if(wealth==='middle'){
    S.fallbackFurn=['eternian_common_bed','bp_bare_lintel_hearth','eternian_common_table','eternian_common_chest','bp_wash_face_lye_basin'];
   }else{
    S.fallbackFurn=['eternian_court_canopy_bed','bp_nine_hull_chart_table','eternian_court_alabaster_lamp','eternian_common_chest','bp_free_latin_block_press'];
   }
   return S;
  }

  /* 3. Upper Farport (+212 m storm plateau) */
  if(region==='farport_upper'){
   S.wall=wealth==='rich'
    ?pickW(seed,'fuWlR',[['basalt_storm_ashlar',6],['pale_buff_brick',4]])
    :'basalt_storm_ashlar';
   S.roof=F.planGeom==='canal_infill'&&wealth==='poor'
    ?'canal_deco_parapet'
    :pickW(seed,'fuRf',wealth==='poor'?[['storm_slate_hex',1]]:[['storm_slate_hex',6],['olive_celadon_hex',4]]);
   S.buttress=wealth==='poor'
    ?'battered_bastion_quoins'
    :pickW(seed,'fuBt',[['battered_bastion_quoins',5],['gunmetal_deco_fins',3],['grundtvig_organ_piers',2]]);
   S.window=wealth==='rich'
    ?pickW(seed,'fuWnR',[['farport_storm_shutters',5],['gothic_lancet_triplets',5]])
    :'farport_storm_shutters';
   S.ancestor=wealth==='rich'?'gilt_corbel_head':(u(seed,'fuAn',32)<.6?'lead_door_mask':'terracotta_door_mask');
   S.exileLintel='lintel_state_mask';
   S.lintelEyes='closed';
   S.cyber=wealth==='poor'?'cyber_none':'farport_cargo_davit';
   S.crest=F.lantern?'alabaster_hex_lantern':(wealth==='poor'?'crest_plain':'bronze_lotus_finial');
   S.signage=wealth==='poor'?'cobalt_shop_banner':pickW(seed,'fuSg',[['state_porcelain_plaque',5],['cobalt_shop_banner',5]]);
   S.forbidGold=false;
   S.forbidCyan=true;
   S.forbidMasks=false;
   S.paletteHexes=[0x4a4a50,0x62666a,0x5e9c86,0x687c70,0x9c7a3c,0xe8e2d4];
   S.fallbackFurn=wealth==='poor'
    ?['eternian_poor_reed_mat','eternian_poor_hearth','eternian_poor_mask_board','generic_crate','generic_barrel']
    :(wealth==='middle'
     ?['eternian_common_bed','eternian_common_stove','eternian_common_table','eternian_common_mask_shelf','eternian_common_weighing_scale']
     :['eternian_court_canopy_bed','eternian_court_ancestor_niche','eternian_court_alabaster_lamp','eternian_common_register_desk','eternian_common_chest']);
   return S;
  }

  /* 4. Yusar Quarantine Frontier (Veil / Tone borderlands) */
  if(region==='yusar_border'){
   S.wall=wealth==='poor'?'silt_battered':(wealth==='rich'&&F.kind!=='quarantine_bastion_hex'?'pale_buff_brick':'basalt_storm_ashlar');
   S.roof=F.planGeom==='canal_infill'&&wealth==='poor'
    ?'canal_deco_parapet'
    :(wealth==='rich'&&F.doubleEave?'celadon_flare_hex':'storm_slate_hex');
   S.buttress=F.blindGround||wealth==='poor'
    ?'battered_bastion_quoins'
    :pickW(seed,'ybBt',[['battered_bastion_quoins',6],['grundtvig_organ_piers',4]]);
   S.window=F.blindGround||wealth==='poor'?'frontier_barred_lancets':pickW(seed,'ybWn',[['frontier_barred_lancets',6],['gothic_lancet_triplets',4]]);
   S.ancestor=wealth==='rich'?'gilt_corbel_head':'lead_door_mask';
   S.exileLintel='lintel_state_mask';
   S.lintelEyes='closed';
   S.cyber=wealth==='poor'?'frontier_decon_trough':pickW(seed,'ybCy',[['frontier_decon_trough',7],['pneumatic_standpipe',3]]);
   S.crest=wealth==='poor'?'crest_plain':'bronze_lotus_finial';
   S.signage='censorate_warn_stele';
   S.forbidGold=false;
   S.forbidCyan=true;
   S.forbidMasks=false;
   S.paletteHexes=[0x44444a,0x6e7278,0x4a5058,0x8fb8a0,0x9c7a3c];
   S.fallbackFurn=wealth==='poor'
    ?['eternian_poor_reed_mat','eternian_poor_hearth','eternian_poor_mask_board','eternian_poor_block_bench','generic_storage_jar']
    :(wealth==='middle'
     ?['eternian_common_bunk','eternian_common_stove','eternian_common_register_desk','eternian_common_arms_rack','eternian_common_mask_shelf']
     :['eternian_court_canopy_bed','eternian_court_ancestor_niche','eternian_court_alabaster_lamp','eternian_common_archive_shelf','eternian_common_arms_rack']);
   return S;
  }

  /* 5. Standard Eternal State ('core') */
  if(wealth==='poor'){
   S.wall=F.kind==='hex_silt_cell'
    ?pickW(seed,'coWlP',[['silt_battered',6],['wright_pattern_block',4]])
    :pickW(seed,'coWlP2',[['wright_pattern_block',6],['white_lime_canal',4]]);
   S.roof=F.planGeom==='canal_infill'
    ?'canal_deco_parapet'
    :(F.kind==='hex_silt_cell'
     ?pickW(seed,'coRfP',[['reed_hex_hip',6],['grey_tile_hex_hip',4]])
     :'grey_tile_hex_hip');
   S.buttress=u(seed,'coBtP',33)<.5?'lime_stepped_quoins':'buttress_none';
   S.window=pickW(seed,'coWnP',[['plank_dark_shutters',7],['deco_stepped_shutters',3]]);
   S.ancestor=F.kind==='hex_silt_cell'
    ?pickW(seed,'coAnP',[['painted_chalk_face',6],['lead_door_mask',4]])
    :pickW(seed,'coAnP2',[['lead_door_mask',6],['terracotta_door_mask',4]]);
   S.cyber='cyber_none';
   S.crest=pickW(seed,'coCrP',[['crest_plain',7],['bronze_lotus_finial',3]]);
   S.signage=u(seed,'coSgP',34)<.35?'cobalt_shop_banner':'sign_none';
   S.fallbackFurn=['eternian_poor_reed_mat','eternian_poor_hearth','eternian_poor_mask_board','eternian_poor_block_bench','generic_storage_jar'];
  }else if(wealth==='middle'){
   S.wall=pickW(seed,'coWlM',[['white_lime_canal',6],['wright_pattern_block',4]]);
   S.roof=F.planGeom==='canal_infill'
    ?pickW(seed,'coRfMc',[['canal_flared_hip',6],['canal_deco_parapet',4]])
    :pickW(seed,'coRfM',[['grey_tile_hex_hip',5],['celadon_flare_hex',5]]);
   S.buttress=F.kind==='deco_buttress_hex'
    ?'gunmetal_deco_fins'
    :pickW(seed,'coBtM',[['lime_stepped_quoins',5],['grundtvig_organ_piers',3],['gunmetal_deco_fins',2]]);
   S.window=F.kind==='deco_buttress_hex'
    ?'gothic_lancet_triplets'
    :pickW(seed,'coWnM',[['deco_stepped_shutters',6],['gothic_lancet_triplets',4]]);
   S.ancestor=pickW(seed,'coAnM',[['terracotta_door_mask',7],['lead_door_mask',3]]);
   S.cyber=pickW(seed,'coCyM',[['pneumatic_standpipe',6],['cyber_none',4]]);
   S.crest=F.lantern
    ?'alabaster_hex_lantern'
    :pickW(seed,'coCrM',[['celadon_owl_horns',5],['bronze_lotus_finial',3],['crest_plain',2]]);
   S.signage=pickW(seed,'coSgM',[['cobalt_shop_banner',4],['state_porcelain_plaque',3],['sign_none',3]]);
   S.fallbackFurn=['eternian_common_bed','eternian_common_stove','eternian_common_table','eternian_common_mask_shelf','eternian_common_register_desk'];
  }else{
   /* rich ('ministry' | 'court') */
   S.wall=S.tierStyle==='court'?'alabaster_onyx_court':'pale_buff_brick';
   if(S.tierStyle==='court'){
    S.roof='gilt_bronze_ogee';
   }else if(F.planGeom==='canal_infill'){
    S.roof='canal_flared_hip';
   }else if(F.doubleEave){
    S.roof='chongyan_double_celadon';
   }else{
    S.roof='celadon_flare_hex';
   }
   S.buttress=S.tierStyle==='court'
    ?'gunmetal_deco_fins'
    :pickW(seed,'coBtR',[['grundtvig_organ_piers',7],['gunmetal_deco_fins',3]]);
   S.window=S.tierStyle==='court'||F.wheelOculus
    ?'alabaster_tracery_wheel'
    :pickW(seed,'coWnR',[['gothic_lancet_triplets',5],['alabaster_tracery_wheel',5]]);
   S.ancestor='gilt_corbel_head';
   S.cyber=S.tierStyle==='court'
    ?pickW(seed,'coCyCt',[['host_cyan_bus',6],['talking_head_console',4]])
    :pickW(seed,'coCyR',[['pneumatic_standpipe',5],['talking_head_console',5]]);
   S.crest=S.tierStyle==='court'
    ?'gold_court_spire'
    :pickW(seed,'coCrR',[['gold_court_spire',4],['celadon_owl_horns',4],['bronze_lotus_finial',2]]);
   S.signage=pickW(seed,'coSgR',[['state_porcelain_plaque',6],['sign_none',4]]);
   S.fallbackFurn=['eternian_court_canopy_bed','eternian_court_ancestor_niche','eternian_court_alabaster_lamp','eternian_court_gallery_bench','eternian_common_chest'];
  }

  S.exileLintel='lintel_state_mask';
  S.lintelEyes='closed';
  S.forbidGold=false;
  S.forbidCyan=S.tierStyle!=='court';
  S.forbidMasks=false;
  S.paletteHexes=[0xe8e2d4,0xd9cdb4,0x8fb8a0,0x9c7a3c,0xd8b24a,0x4a5058];
  if(S.tierStyle==='court')S.paletteHexes.push(0x39d6e8);
  return S;
 }

 function fill(seed,wealth,F,S){
  void seed;void wealth;void F;
  return{
   plan_geom:S.planSlot,
   tier_style:S.tierSlot,
   region_mode:S.regionSlot,
   'F.roof':S.roof,
   wall:S.wall,
   buttress:S.buttress,
   window:S.window,
   ancestor:S.ancestor,
   exile_lintel:S.exileLintel,
   cyber_state:S.cyber,
   crest:S.crest,
   signage:S.signage
  };
 }

 function needOf(H){
  return{w:H.lot.w,d:H.lot.d,h:H.lot.h,front:1.2};
 }

 function extraTris(H){
  const F=H.frame;
  return(F.planGeom==='multi_hex'?1800:0)+(F.doubleEave?750:0)+(F.podium?600:0)+(F.pool?500:0);
 }

 /* ---------------------------------------------------------------- 1-to-1 hollow kits/interiors set item */
 function interior(H){
  const F=H.frame,S=H.style;
  const wNum=H.wealth==='poor'?.22:(H.wealth==='middle'?.52:(S.tierStyle==='court'?.88:.82));
  /* Exiles use secular 'pirates' chain (['pirates','post-apoc','scrap','islander','generic']) so ZERO eternian_* mask/visor pieces ever spawn */
  const ixCulture=S.region==='exiles'?'pirates':'eternian';
  const bodies=[];
  const wallT=.30;

  if(F.lozenge){
   const Lz=F.lozenge;
   const lv=Array.from({length:F.storeys},()=>({h:F.sh}));
   const prog=F.storeys===1?['cottage']:[['living','kitchen'],['bedroom']];
   bodies.push({
    id:'lozenge_hex',
    poly:lozengeHexPoly(Lz.hw,Lz.fw,Lz.hd,Lz.cx,Lz.cz),
    y:F.plinth,
    levels:lv,
    wall:wallT,
    roof:'hip',
    doors:[{at:[r3(Lz.cx),r3(Lz.cz+Lz.hd)],w:F.door.w}],
    program:prog
   });
  }else if(F.planGeom==='canal_infill'){
   const Rc=F.rect;
   const lv=Array.from({length:F.storeys},()=>({h:F.sh}));
   let prog;
   if(F.storeys===1){
    prog=['cottage'];
   }else if(F.storeys===2){
    prog=H.wealth==='poor'?[['living','kitchen'],['bedroom']]:[['living','kitchen'],['bedroom','bedroom']];
   }else{
    prog=[['living','kitchen'],['study'],['bedroom','bedroom']];
   }
   bodies.push({
    id:'canal_infill',
    poly:rect(Rc.w,Rc.d,Rc.cx,Rc.cz),
    y:F.plinth,
    levels:lv,
    wall:wallT,
    roof:S.roof==='canal_deco_parapet'?'flat':'hip',
    doors:[{at:[r3(F.door.x),r3(Rc.cz+Rc.d*.5)],w:F.door.w}],
    program:prog
   });
  }else if(F.kind==='twin_hex_siheyuan'){
   const Hx=F.hex;
   bodies.push({
    id:'main_hex',
    poly:hexPoly(Hx.R,Hx.cx,Hx.cz),
    y:F.plinth,
    levels:[{h:F.sh},{h:F.sh}],
    wall:wallT,
    roof:'flat',
    doors:[{at:[r3(Hx.cx),r3(Hx.cz+Hx.R*HEX_AP)],w:F.hallDoor.w}],
    program:[['living','kitchen'],['bedroom','bedroom']]
   });
  }else if(F.kind==='tri_hex_mandarin_villa'){
   const Hx=F.hex,WL=F.wingL,WR=F.wingR;
   bodies.push({
    id:'central_hex',
    poly:hexPoly(Hx.R,Hx.cx,Hx.cz),
    y:F.plinth,
    levels:[{h:F.sh},{h:F.sh}],
    wall:wallT,
    roof:'flat',
    doors:[{at:[r3(Hx.cx),r3(Hx.cz+Hx.R*HEX_AP)],w:F.door.w}],
    program:[['living','kitchen'],['bedroom','bedroom']]
   });
   bodies.push({
    id:'west_hex',
    poly:hexPoly(WL.R,WL.cx,WL.cz),
    y:F.plinth,
    levels:[{h:WL.h}],
    wall:wallT,
    roof:'flat',
    doors:[{at:[r3(WL.cx),r3(WL.cz+WL.R*HEX_AP)],w:1.18}],
    program:['study']
   });
   bodies.push({
    id:'east_hex',
    poly:hexPoly(WR.R,WR.cx,WR.cz),
    y:F.plinth,
    levels:[{h:WR.h}],
    wall:wallT,
    roof:'flat',
    doors:[{at:[r3(WR.cx),r3(WR.cz+WR.R*HEX_AP)],w:1.18}],
    program:['hall']
   });
  }else{
   /* Regular hex & setback hex tower */
   const Hx=F.hex;
   const planR=Hx.coreR==null?Hx.R:Hx.coreR;
   const lv=Array.from({length:F.storeys},()=>({h:F.sh}));
   let prog;
   if(F.storeys===1){
    prog=H.wealth==='rich'?['living','kitchen','bedroom']:['cottage'];
   }else if(F.storeys===2){
    prog=H.wealth==='poor'?[['living','kitchen'],['bedroom']]:[['living','kitchen'],['bedroom','bedroom']];
   }else{
    prog=[['living','kitchen'],['study'],['bedroom','bedroom']];
   }
   bodies.push({
    id:'hex_hall',
    poly:hexPoly(planR,Hx.cx,Hx.cz),
    y:F.plinth,
    levels:lv,
    wall:wallT,
    roof:'flat',
    doors:[{at:[r3(Hx.cx),r3(Hx.cz+planR*HEX_AP)],w:Math.min(F.door.w,planR-.9)}],
    program:prog
   });
  }

  return{
   key:'et-mod-'+H.wealth+'@'+S.region+'.'+H.seed,
   name:'Modular Eternian '+H.wealth+' building ('+F.kind+', '+S.region+')',
   set:'eternian',
   culture:ixCulture,
   wealth:wNum,
   types:F.storeys>=3||bodies.length>1?['multi-family dwelling']:['single-family dwelling'],
   residence:true,
   house:true,
   units:1,
   lot:[H.lot.w,H.lot.d],
   bodies,
   rooms:[]
  };
 }

 /* ---------------------------------------------------------------- canon validation rules */
 const RULES={
  'plan-and-tier-vocabulary':H=>{
   const F=H.frame,S=H.style,bad=[];
   if(['hex','multi_hex','canal_infill'].indexOf(F.planGeom)<0)bad.push('invalid planGeom '+F.planGeom);
   if(['poor','common','ministry','court'].indexOf(S.tierStyle)<0)bad.push('invalid tierStyle '+S.tierStyle);
   if(REGIONS.indexOf(S.region)<0)bad.push('invalid region '+S.region);
   const pg=PARTS[H.slots.plan_geom];
   if(!pg||pg.geom!==F.planGeom)bad.push('plan_geom slot '+H.slots.plan_geom+' != '+F.planGeom);
   const ts=PARTS[H.slots.tier_style];
   if(!ts||ts.tier!==S.tierStyle)bad.push('tier_style slot '+H.slots.tier_style+' != '+S.tierStyle);
   const rg=PARTS[H.slots.region_mode];
   if(!rg||rg.region!==S.region)bad.push('region_mode slot '+H.slots.region_mode+' != '+S.region);
   return bad;
  },
  'zero-red-and-eye-canon':H=>{
   const S=H.style,bad=[];
   const hexes=S.paletteHexes||[];
   for(let i=0;i<hexes.length;i++){
    if(isRedHex(hexes[i]))bad.push('forbidden red/crimson hex 0x'+hexes[i].toString(16));
   }
   const anc=PARTS[H.slots.ancestor];
   if(S.region!=='exiles'){
    if(!anc||!anc.closedEye)bad.push('non-exile Eternian doorway must carry closed-eye mask/head, got '+H.slots.ancestor);
    if(S.lintelEyes!=='closed')bad.push('non-exile lintelEyes must be closed, got '+S.lintelEyes);
   }
   return bad;
  },
  'farport-low-knockdown-timber-law':H=>{
   const F=H.frame,S=H.style,bad=[];
   if(S.region==='farport_low'){
    if(F.kind!=='knockdown_hex_crib'&&F.kind!=='knockdown_canal_shed'){
     bad.push('farport_low requires knockdown timber frame, got '+F.kind);
    }
    for(const sl of ['wall','F.roof','buttress','window']){
     const p=PARTS[H.slots[sl]];
     if(!p||!p.timberOnly)bad.push('farport_low forbids non-timber '+sl+'='+H.slots[sl]);
    }
    const rf=PARTS[H.slots['F.roof']];
    if(rf&&(rf.celadon||rf.masonry))bad.push('farport_low forbids stone/brick/celadon roof '+H.slots['F.roof']);
    if(H.grafts&&Object.keys(H.grafts).length>0)bad.push('farport_low forbids permanent foreign grafts');
   }else{
    if(F.kind==='knockdown_hex_crib'||F.kind==='knockdown_canal_shed'){
     bad.push('knockdown pile-crib frame '+F.kind+' restricted to farport_low');
    }
   }
   return bad;
  },
  'exiles-unpainted-orthodoxy':H=>{
   const S=H.style,bad=[];
   if(S.region!=='exiles')return bad;
   const el=H.slots.exile_lintel;
   if(el!=='chiselled_blank'&&el!=='driftwood_board'&&el!=='open_eyed_figurehead'){
    bad.push('exiles require chiselled_blank, driftwood_board, or open_eyed_figurehead, got '+el);
   }
   if(el==='open_eyed_figurehead'&&H.wealth==='poor'){
    bad.push('open_eyed_figurehead restricted to middle/rich syndicate buildings');
   }
   const anc=PARTS[H.slots.ancestor];
   if(!anc||anc.closedEye||anc.stateIdeology){
    bad.push('exiles forbid closed-eye masks and State statuary: '+H.slots.ancestor);
   }
   if(anc&&anc.exileMode!==el){
    bad.push('exiles ancestor slot '+H.slots.ancestor+' mismatches exile_lintel '+el);
   }
   if(S.lintelEyes==='closed')bad.push('exiles forbid closed-eyed lintels');
   if(!S.forbidGold||!S.forbidCyan||!S.forbidMasks)bad.push('exiles must enforce forbidGold/forbidCyan/forbidMasks');
   for(const sl in H.slots){
    const p=PARTS[H.slots[sl]];
    if(!p)continue;
    if(p.gold)bad.push('exiles forbid Heirs gold/gilt on '+sl+'='+H.slots[sl]);
    if(p.cyan)bad.push('exiles forbid cyan host bus on '+sl+'='+H.slots[sl]);
    if(p.stateIdeology)bad.push('exiles forbid State ideology on '+sl+'='+H.slots[sl]);
    if(p.facesScreen)bad.push('exiles forbid talking-head CRT screen on '+sl+'='+H.slots[sl]);
   }
    for(const fk of (H.fallbackFurn||S.fallbackFurn||[])){
    if(FORBIDDEN_EXILE_FURN.indexOf(fk)>=0)bad.push('exiles forbid ancestor/State furniture '+fk);
   }
   if(H.interior&&(H.interior.culture==='eternian'||H.interior.culture==='battered_isle')){
    bad.push('exiles interior must not chain to State eternian ancestor shrines');
   }
   if(H.grafts){
    for(const gk of Object.keys(H.grafts)){
     const dp=KMH.donorPart(H.grafts[gk]);
     if(dp&&dp.tags&&dp.tags.indexOf('imperial')>=0)bad.push('exiles forbid imperial graft '+dp.id);
    }
   }
   return bad;
  },
  'yusar-frontier-bastion-law':H=>{
   const F=H.frame,bad=[];
   if(F.kind==='quarantine_bastion_hex'&&!F.blindGround){
    bad.push('quarantine_bastion_hex must enforce blindGround: true');
   }
   return bad;
  },
  'part-catalog-and-wealth':H=>{
   const bad=[];
   for(const k in H.slots){
    const P=PARTS[H.slots[k]];
    if(!P)bad.push(k+': unknown part '+H.slots[k]);
    else if(P.wealth.indexOf(H.wealth)<0)bad.push(k+': '+H.slots[k]+' disallowed on '+H.wealth);
   }
   return bad;
  },
  'triangle-cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' > cap '+CAP[H.wealth]]:[]
 };

 const BASE=KMH.create({
  name:'ETMOD',
  idPrefix:'etmod-',
  kitId:'eternian',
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
   const F=H.frame,S=H.style;
   const sk=Object.keys(H.slots).sort().map(k=>k+'='+H.slots[k]).join(',');
   const gk=H.grafts?Object.keys(H.grafts).sort():[];
   const gStr=gk.length?'~'+gk.map(k=>k+'='+H.grafts[k]).join(','):'';
   return[H.wealth,S.region,F.kind,F.planGeom,F.storeys+'st',F.plinth,F.flare,F.chir,sk].join('|')+gStr;
  }
 });

 function syncDerived(H){
  const anc=PARTS[H.slots.ancestor];
  if(anc){
   if(anc.closedEye)H.style.lintelEyes='closed';
   else if(anc.eyes)H.style.lintelEyes=anc.eyes;
  }
  H.style.forbidCyanStrip=!!H.style.forbidCyan;
  H.style.forbidClosedEyeMasks=!!H.style.forbidMasks;
  H.style.forbidStateIdeology=!!H.style.forbidMasks;
  H.fallbackFurn=H.fallbackFurn==null?H.style.fallbackFurn.slice():H.fallbackFurn;
  H.region=H.style.region;
  H.planGeom=H.frame.planGeom;
  H.tierStyle=H.style.tierStyle;
  H.isHex=H.frame.planGeom==='hex'||H.frame.planGeom==='multi_hex';
  H.interior=interior(H);
  return H;
 }

 const house0=BASE.house,edit0=BASE.edit;
 BASE.house=function(o){
  const opt=o||{};
  const wRaw=opt.wealth==null?'middle':String(opt.wealth);
  const wKey=WEALTHS.indexOf(wRaw)>=0?wRaw:'middle';
  const reg=normRegion(opt.region);
  const H=house0.call(BASE,Object.assign({},opt,{wealth:wKey,region:reg}));
  return syncDerived(H);
 };
 BASE.edit=function(H,d){
  const N=edit0.call(BASE,H,d);
  if(d&&d.slot==='exile_lintel'){
   if(d.part==='chiselled_blank')N.slots.ancestor='exile_chiselled_blank';
   else if(d.part==='driftwood_board')N.slots.ancestor='exile_driftwood_board';
   else if(d.part==='open_eyed_figurehead')N.slots.ancestor='exile_open_figurehead';
  }
  return syncDerived(N);
 };

 BASE.WEALTHS=WEALTHS;
 BASE.REGIONS=REGIONS;
 BASE.REGION_FRAMES=REGION_FRAMES;
 BASE.ALL_FRAME_KINDS=ALL_FRAME_KINDS;
 BASE.FORBIDDEN_EXILE_FURN=FORBIDDEN_EXILE_FURN;
 BASE.normRegion=normRegion;
 BASE.hexPoly=hexPoly;
 BASE.lozengeHexPoly=lozengeHexPoly;
 BASE.isRedHex=isRedHex;
 return BASE;
})();
if(typeof module!=='undefined')module.exports=ETMOD;
