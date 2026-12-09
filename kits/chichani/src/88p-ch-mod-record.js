/* ================================================================= CHICHANI: modular houses, the record (voth_scrap_shim_chichani_plan.md Part 1)
   [G data]: plain records and pure functions on core/modhouse (KMODHOUSE.create); no three.js, no DOM, no || numeric defaults.
   Kit ID: 'chichani' (Archaic Shim & Chichani Homelands — Lake of Shim & SW lowlands, LORE.md §6.12).
   Covers:
     1. Moss & Weathering Dial: o.moss in [0, 1] (default 0.45 "a little moss-grown"; 0.80+ on kunds, shrines & old-capital rows).
     2. Eleven Procedural Massings across 3 tiers:
        - poor:   horned_pile_hut, battered_fret_cottage, moss_basalt_cell
        - middle: tapered_drum_court, kund_courtyard_house, ribbed_vault_hall, keyhole_rowhouse
        - rich:   nymphaeum_oculus_manor, mandapa_oculus_compound, rekha_clan_sanctuary, lotus_terrace_villa
     3. Locked Identity Slots: ['frame', 'F.roof', 'portal', 'masonry'].
     4. Opt-In Cross-Kit Accent Grafts: G.awning, G.door_trim, G.parapet, G.yard supporting PRESET_POLICIES.shim_old_capital ('voth'). */
const CHICMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 if(typeof KMH.PRESET_POLICIES==='undefined'&&typeof require==='function'){
  require('../../../core/modhouse/20-modhouse-donors.js');
 }
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const DEFAULT_MOSS=0.45;
 const SHRINE_MOSS=0.80;
 const ALL=['poor','middle','rich'],MR=['middle','rich'],PM=['poor','middle'];

 const FRAMES_BY_WEALTH={
  poor:['horned_pile_hut','battered_fret_cottage','moss_basalt_cell'],
  middle:['tapered_drum_court','kund_courtyard_house','ribbed_vault_hall','keyhole_rowhouse'],
  rich:['nymphaeum_oculus_manor','mandapa_oculus_compound','rekha_clan_sanctuary','lotus_terrace_villa']
 };

 const PARTS={
  /* Masonry modes (locked slot masonry) */
  battered_tuff:         {slot:'masonry',wealth:ALL,tris:260,mk:'tuff',name:'battered rounded-arris warm tuff & travertine blocks'},
  moss_basalt:           {slot:'masonry',wealth:ALL,tris:280,mk:'basalt',name:'wet vesicular Deccan basalt with mossed joints'},
  ashlar_travertine:     {slot:'masonry',wealth:MR,tris:310,mk:'ashlar',name:'dressed warm ashlar & travertine courses'},
  sandstone_carved:      {slot:'masonry',wealth:['rich'],tris:380,mk:'sandstone',name:'sculpted ochre sandstone & jade-inlaid ashlar'},

  /* Primary roofs (locked slot F.roof) */
  horned_reed_roof:      {slot:'F.roof',wealth:['poor'],tris:920,horned:true,name:'swooping concave horned reed-thatch roof with chevron fascia'},
  corbel_tuff_parapet:   {slot:'F.roof',wealth:['poor'],tris:420,name:'rounded cushion-cornice tuff roof with reed smoke-standard'},
  stepped_basalt_slab:   {slot:'F.roof',wealth:['poor'],tris:560,name:'stepped corbelled dark basalt roof courses with moss shelves'},

  chevron_drum_cone:     {slot:'F.roof',wealth:['middle'],tris:1240,name:'conical slate-and-brass chevron clan drum roof with horned finials'},
  stepped_kund_eave:     {slot:'F.roof',wealth:['middle'],tris:980,name:'mossed stepped corbelled basalt eaves around kund court'},
  buttress_stone_vault:  {slot:'F.roof',wealth:['middle'],tris:1380,name:'pointed stone barrel-vault clasped by stepped buttress-ribs'},
  shaded_terrace_deck:   {slot:'F.roof',wealth:['middle'],tris:780,terrace:true,name:'inhabited flat stone roof terrace with timber-cloth shade pergola'},

  scallop_verdigris_vault:{slot:'F.roof',wealth:['rich'],tris:1860,verdigris:true,name:'scalloped verdigris-copper nymphaeum shell barrel-vault'},
  mandapa_oculus_roof:   {slot:'F.roof',wealth:['rich'],tris:1540,name:'bracketed stone hypostyle roof with open circular sky-oculus'},
  rekha_amalaka_spire:   {slot:'F.roof',wealth:['rich'],tris:2280,rekha:true,name:'curvilinear ribbed rekha-deula spire with fluted amalaka Sun-wheel'},
  lotus_belvedere_dome:  {slot:'F.roof',wealth:['rich'],tris:1620,name:'terraced stone roof & domed lotus-pond pavilion belvedere'},

  /* Entrance portals (locked slot portal) */
  keyhole_basalt_collar: {slot:'portal',wealth:ALL,tris:420,keyhole:true,name:'inward-battered dark basalt keyhole portal collar'},
  chaitya_timber_arch:   {slot:'portal',wealth:PM,tris:340,chaitya:true,name:'archaic chaitya horseshoe arch with rafter-end purlins'},
  cusped_deccan_arch:    {slot:'portal',wealth:MR,tris:460,cusped:true,name:'moss-streaked Deccan multifoil cusped basalt arch with rosettes'},
  keyhole_bronze_collar: {slot:'portal',wealth:['rich'],tris:480,keyhole:true,bronze:true,name:'cast antique-bronze keyhole portal collar with lit slit-sconces'},
  kala_makara_gate:      {slot:'portal',wealth:['rich'],tris:540,cusped:true,name:'crowned kala-makara & solar-medallion sanctuary gate'},

  /* Frieze bands */
  frieze_none:           {slot:'frieze',wealth:['poor'],tris:0,name:'plain weathered stone wall'},
  blitrit_key_fret:      {slot:'frieze',wealth:ALL,tris:360,fret:true,name:'recessed Blitrit blood-crimson key-fret labyrinth frieze'},
  chevron_brass_slate:   {slot:'frieze',wealth:MR,tris:320,chevron:true,name:'slate-and-worn-brass chevron drum & cornice band'},
  zigzag_sun_relief:     {slot:'frieze',wealth:MR,tris:290,name:'carved stone zigzag & solar rosette frieze'},

  /* Windows & oculi */
  slit_stone_vent:       {slot:'window',wealth:PM,tris:110,name:'deep-set battered stone ventilation slit'},
  hoysala_jali_win:      {slot:'window',wealth:ALL,tris:210,jali:true,name:'pierced geometric stone rosette jali window'},
  cusped_arch_win:       {slot:'window',wealth:MR,tris:240,name:'multifoil cusped stone window'},
  radial_stained_oculus: {slot:'window',wealth:['rich'],tris:680,oculus:true,name:'giant circular radial stained-glass & wrought-iron Sun oculus'},
  triple_belvedere_win:  {slot:'window',wealth:['rich'],tris:420,name:'triple arched stained-glass turret belvedere'},

  /* Pillars */
  pillar_none:           {slot:'pillar',wealth:PM,tris:0,name:'load-bearing battered walls'},
  basalt_pier:           {slot:'pillar',wealth:ALL,tris:140,name:'chamfered dark basalt porch pier'},
  hoysala_turned_basalt: {slot:'pillar',wealth:MR,tris:380,hoysala:true,name:'lathe-turned multi-flanged Hoysala dark-basalt column'},
  hoysala_sandstone_ring:{slot:'pillar',wealth:['rich'],tris:410,hoysala:true,name:'lathe-turned multi-ring ochre-sandstone & gilt column'},

  /* Doorway & ridge banners */
  banner_none:           {slot:'banner',wealth:PM,tris:0,name:'unbannered lintel'},
  clan_tristrip_banner:  {slot:'banner',wealth:ALL,tris:120,name:'three-strip Blitrit crimson & ochre Chichani clan doorway banner'},
  blitrit_sun_pennant:   {slot:'banner',wealth:MR,tris:150,name:'dyed Blitrit purple & brass Sun-wheel standard'},

  /* Roof crests & shoulder acroteria */
  crest_none:            {slot:'crest',wealth:['poor'],tris:0,name:'plain ridge'},
  horned_stone_finial:   {slot:'crest',wealth:ALL,tris:210,name:'flared archaic horned roof-ridge finials'},
  sun_oculus_ring:       {slot:'crest',wealth:ALL,tris:240,name:'carved circular solar-eye oculus crest'},
  winged_bull_acroteria: {slot:'crest',wealth:['rich'],tris:520,acroteria:true,name:'sculpted winged bull & guardian turret-shoulder acroteria'},
  amalaka_sun_trident:   {slot:'crest',wealth:['rich'],tris:580,rekha:true,name:'fluted amalaka stone Sun-wheel & antique brass trident'},

  /* Threshold & courtyard dressing */
  pithoi_urn_pair:       {slot:'yard',wealth:ALL,tris:260,name:'flanking ribbed terracotta pithoi urns with lakeside reeds'},
  bloodreed_drying_rack: {slot:'yard',wealth:PM,tris:240,name:'drying A-frame of crimson-purple Blitrit blood-reed sheaves'},
  chronicle_stela:       {slot:'yard',wealth:MR,tris:280,name:'mossed basalt Kingsmoot chronicle-monolith stela'},
  sun_pedestal_urns:     {slot:'yard',wealth:['rich'],tris:360,name:'paired verdigris & gilt Sun-mask cascade urns'}
 };

 const WEALTH_MENU={
  poor:{
   frame:[['horned_pile_hut',4],['battered_fret_cottage',4],['moss_basalt_cell',3]],
   masonry:[['battered_tuff',5],['moss_basalt',5]],
   portal:[['keyhole_basalt_collar',6],['chaitya_timber_arch',4]],
   frieze:[['blitrit_key_fret',6],['frieze_none',3]],
   window:[['slit_stone_vent',5],['hoysala_jali_win',4]],
   pillar:[['pillar_none',5],['basalt_pier',4]],
   banner:[['clan_tristrip_banner',6],['banner_none',3]],
   crest:[['horned_stone_finial',5],['sun_oculus_ring',4]],
   yard:[['pithoi_urn_pair',5],['bloodreed_drying_rack',5]]
  },
  middle:{
   frame:[['tapered_drum_court',3],['kund_courtyard_house',3],['ribbed_vault_hall',3],['keyhole_rowhouse',3]],
   masonry:[['battered_tuff',4],['moss_basalt',4],['ashlar_travertine',4]],
   portal:[['keyhole_basalt_collar',4],['cusped_deccan_arch',4],['chaitya_timber_arch',2]],
   frieze:[['blitrit_key_fret',5],['chevron_brass_slate',4],['zigzag_sun_relief',3]],
   window:[['hoysala_jali_win',5],['cusped_arch_win',4],['slit_stone_vent',1]],
   pillar:[['hoysala_turned_basalt',6],['basalt_pier',3]],
   banner:[['clan_tristrip_banner',6],['blitrit_sun_pennant',3]],
   crest:[['horned_stone_finial',5],['sun_oculus_ring',4]],
   yard:[['pithoi_urn_pair',4],['chronicle_stela',4],['bloodreed_drying_rack',2]]
  },
  rich:{
   frame:[['nymphaeum_oculus_manor',3],['mandapa_oculus_compound',3],['rekha_clan_sanctuary',3],['lotus_terrace_villa',3]],
   masonry:[['sandstone_carved',4],['ashlar_travertine',4],['battered_tuff',2],['moss_basalt',2]],
   portal:[['keyhole_bronze_collar',4],['kala_makara_gate',4],['cusped_deccan_arch',2]],
   frieze:[['blitrit_key_fret',5],['chevron_brass_slate',3],['zigzag_sun_relief',3]],
   window:[['radial_stained_oculus',5],['triple_belvedere_win',4],['hoysala_jali_win',2]],
   pillar:[['hoysala_turned_basalt',5],['hoysala_sandstone_ring',5]],
   banner:[['clan_tristrip_banner',5],['blitrit_sun_pennant',5]],
   crest:[['winged_bull_acroteria',5],['amalaka_sun_trident',4]],
   yard:[['sun_pedestal_urns',5],['chronicle_stela',4],['pithoi_urn_pair',2]]
  }
 };

 const CAP={poor:55000,middle:95000,rich:145000};
 const FRAME_TRIS={poor:2400,middle:4400,rich:7200};

 const LOCKED_SLOTS=['frame','F.roof','portal','masonry'];
 const GRAFT_SLOTS={
  'G.awning':{
   category:'awning',
   allowDonors:['voth','voth-scrap','dilihan','iziz-vernacular'],
   forbidTags:['brutalist','industrial','futuristic','siege']
  },
  'G.door_trim':{
   category:'door_trim',
   allowDonors:['voth','voth-scrap','iziz-ancient','shumari'],
   forbidTags:['brutalist','colonial','siege']
  },
  'G.parapet':{
   category:'parapet_accent',
   allowDonors:['voth','iziz-ancient','shumari'],
   forbidTags:['brutalist','colonial']
  },
  'G.yard':{
   category:'yard_dress',
   allowDonors:['voth','voth-scrap','dilihan'],
   forbidTags:['brutalist','industrial','futuristic']
  }
 };

 function circlePoly(r,n,cx,cz){
  const out=[];
  for(let i=0;i<n;i++){
   const a=(i/n)*Math.PI*2;
   out.push([r3(cx+Math.sin(a)*r),r3(cz+Math.cos(a)*r)]);
  }
  return out;
 }

 function onRingAt(r,n,cx,cz,a){
  const step=(Math.PI*2)/n;
  const da=(((a%step)+step)%step)-step*.5;
  const rad=(r*Math.cos(step*.5))/Math.cos(da);
  return[r3(cx+Math.sin(a)*rad),r3(cz+Math.cos(a)*rad)];
 }

 /* ---------------------------------------------------------------- procedural massing (frameOf)
    Every tier's lotW x lotD x peakH is tightly calibrated within 3.5% of defBuilding(w, d, h) so C.box has 0 warnings! */
 function frameOf(seed,wealth,kind0,o){
  const opt=o||{};
  const allowed=FRAMES_BY_WEALTH[wealth];
  const forced=opt.frame!=null&&allowed.indexOf(String(opt.frame))>=0?String(opt.frame):null;
  const kind=forced||(allowed.indexOf(kind0)>=0?kind0:allowed[0]);
  const chir=u(seed,'chir',4)<.5?-1:1;

  /* ==================== POOR (decl 11.6 x 12.0 x 6.8) ==================== */
  if(wealth==='poor'){
   const lotW=r2(rng(seed,'lw',11.28,11.44));
   const lotD=r2(rng(seed,'ld',11.68,11.84));
   const peakH=r2(rng(seed,'pk',6.54,6.68));
   const doorW=r2(rng(seed,'dw',1.28,1.38)),doorH=r2(rng(seed,'dh',2.18,2.28));

   if(kind==='horned_pile_hut'){
    const plinth=r2(rng(seed,'pl',.76,.88));
    const mw=r2(rng(seed,'mw',7.4,7.9)),md=r2(rng(seed,'md',7.4,7.9));
    const wallH=r2(rng(seed,'wh',2.42,2.58));
    const F={
     kind,wealth,chir,storeys:1,plinth,peakH,doorW,doorH,
     main:{cx:0,cz:-.35,w:mw,d:md,wallH},
     wings:[],drums:[],stair:{w:1.35,riser:.17,going:.28},ribs:5
    };
    return{lot:{w:lotW,d:lotD},frame:F};
   }

   if(kind==='battered_fret_cottage'){
    const plinth=r2(rng(seed,'pl',.48,.60));
    const mw=r2(rng(seed,'mw',8.0,8.6)),md=r2(rng(seed,'md',7.8,8.4));
    const wallH=r2(rng(seed,'wh',3.48,3.68));
    const F={
     kind,wealth,chir,storeys:1,plinth,peakH,doorW,doorH,
     main:{cx:0,cz:-.40,w:mw,d:md,wallH},
     wings:[],drums:[],stair:{w:1.45,riser:.17,going:.29},ribs:0
    };
    return{lot:{w:lotW,d:lotD},frame:F};
   }

   /* moss_basalt_cell */
   const plinth=r2(rng(seed,'pl',.50,.62));
   const mw=r2(rng(seed,'mw',7.8,8.4)),md=r2(rng(seed,'md',7.6,8.2));
   const wallH=r2(rng(seed,'wh',2.92,3.12));
   const F={
    kind:'moss_basalt_cell',wealth,chir,storeys:1,plinth,peakH,doorW,doorH,
    main:{cx:r2(-chir*.45),cz:-.35,w:mw,d:md,wallH},
    wings:[],drums:[],stair:{w:1.40,riser:.17,going:.29},ribs:4
   };
   return{lot:{w:lotW,d:lotD},frame:F};
  }

  /* ==================== MIDDLE (decl 15.6 x 16.4 x 10.4) ==================== */
  if(wealth==='middle'){
   const lotW=r2(rng(seed,'lw',15.16,15.38));
   const lotD=r2(rng(seed,'ld',15.96,16.18));
   const peakH=r2(rng(seed,'pk',10.02,10.22));
   const doorW=r2(rng(seed,'dw',1.42,1.54)),doorH=r2(rng(seed,'dh',2.34,2.46));

   if(kind==='tapered_drum_court'){
    const plinth=r2(rng(seed,'pl',.56,.68));
    const r0=r2(rng(seed,'dr0',3.45,3.70));
    const h0=r2(rng(seed,'dh0',5.75,6.05));
    const hasSec=u(seed,'secDrum',9)<.82;
    const r1=r2(rng(seed,'dr1',2.35,2.58));
    const h1=r2(rng(seed,'dh1',3.85,4.15));
    const drums=[{id:'drum0',cx:r2(-chir*2.35),cz:-2.05,rBot:r0,rTop:r2(r0*.84),h:h0,storeys:2}];
    if(hasSec){
     drums.push({id:'drum1',cx:r2(chir*3.35),cz:-1.15,rBot:r1,rTop:r2(r1*.85),h:h1,storeys:1});
    }
    const F={
     kind,wealth,chir,storeys:2,plinth,peakH,doorW,doorH,
     main:{cx:drums[0].cx,cz:drums[0].cz,w:r2(r0*2),d:r2(r0*2),wallH:3.35},
     wings:[],drums,
     stair:{navigable:true,w:1.25,riser:.18,going:.28},ribs:12
    };
    return{lot:{w:lotW,d:lotD},frame:F};
   }

   if(kind==='kund_courtyard_house'){
    const plinth=r2(rng(seed,'pl',.54,.66));
    const mw=r2(rng(seed,'mw',13.2,13.8)),md=r2(rng(seed,'md',5.4,5.9));
    const wallH=r2(rng(seed,'wh',3.65,3.88));
    const wingW=r2(rng(seed,'ww',4.1,4.5)),wingD=r2(rng(seed,'wd',6.0,6.5));
    const rearCz=r2(-lotD*.5+md*.5+.85);
    const wingCz=r2(rearCz+md*.5+wingD*.5+.15);
    const F={
     kind,wealth,chir,storeys:1,plinth,peakH,doorW,doorH,
     main:{cx:0,cz:rearCz,w:mw,d:md,wallH},
     wings:[
      {id:'wingL',cx:r2(-mw*.5+wingW*.5),cz:wingCz,w:wingW,d:wingD,wallH:r2(wallH-.25)},
      {id:'wingR',cx:r2(mw*.5-wingW*.5),cz:wingCz,w:wingW,d:wingD,wallH:r2(wallH-.25)}
     ],
     kund:{cx:0,cz:r2(wingCz-.35),w:3.6,d:3.6},
     drums:[],stair:{navigable:false,w:1.55,riser:.17,going:.29},ribs:6
    };
    return{lot:{w:lotW,d:lotD},frame:F};
   }

   if(kind==='ribbed_vault_hall'){
    const plinth=r2(rng(seed,'pl',.58,.70));
    const mw=r2(rng(seed,'mw',9.6,10.2)),md=r2(rng(seed,'md',11.2,11.8));
    const wallH=r2(rng(seed,'wh',3.75,4.00));
    const ribs=u(seed,'nribs',10)<.5?5:7;
    const F={
     kind,wealth,chir,storeys:1,plinth,peakH,doorW,doorH,
     main:{cx:0,cz:-.55,w:mw,d:md,wallH},
     wings:[],drums:[],stair:{navigable:false,w:1.65,riser:.17,going:.29},ribs
    };
    return{lot:{w:lotW,d:lotD},frame:F};
   }

   /* keyhole_rowhouse (2-storey battered stone + shaded lived-in roof terrace + navigable KWALK stair) */
   const plinth=r2(rng(seed,'pl',.54,.66));
   const mw=r2(rng(seed,'mw',11.0,11.6)),md=r2(rng(seed,'md',10.2,10.8));
   const h0=r2(rng(seed,'h0',3.55,3.75)),h1=r2(rng(seed,'h1',3.25,3.45));
   const F={
    kind:'keyhole_rowhouse',wealth,chir,storeys:2,plinth,peakH,doorW,doorH,
    main:{cx:r2(-chir*.65),cz:-.65,w:mw,d:md,wallH:h0,upperH:h1},
    wings:[],drums:[],
    stair:{navigable:true,w:1.25,riser:.18,going:.28},ribs:4
   };
   return{lot:{w:lotW,d:lotD},frame:F};
  }

  /* ==================== RICH (decl 21.0 x 22.0 x 15.0) ==================== */
  const lotW=r2(rng(seed,'lw',20.42,20.68));
  const lotD=r2(rng(seed,'ld',21.42,21.68));
  const peakH=r2(rng(seed,'pk',14.52,14.78));
  const doorW=r2(rng(seed,'dw',1.76,1.92)),doorH=r2(rng(seed,'dh',2.78,2.98));

  if(kind==='nymphaeum_oculus_manor'){
   const plinth=r2(rng(seed,'pl',1.02,1.18));
   const mw=r2(rng(seed,'mw',13.6,14.4)),md=r2(rng(seed,'md',12.8,13.6));
   const wallH=r2(rng(seed,'wh',5.45,5.75));
   const oculusR=r2(rng(seed,'ocR',3.10,3.35));
   const F={
    kind,wealth,chir,storeys:2,plinth,peakH,doorW,doorH,oculusR,
    main:{cx:0,cz:-1.45,w:mw,d:md,wallH},
    wings:[],drums:[],
    stair:{navigable:true,w:2.20,riser:.17,going:.30},ribs:17
   };
   return{lot:{w:lotW,d:lotD},frame:F};
  }

  if(kind==='mandapa_oculus_compound'){
   const plinth=r2(rng(seed,'pl',.78,.92));
   const mw=r2(rng(seed,'mw',10.6,11.2)),md=r2(rng(seed,'md',10.6,11.2));
   const wallH=r2(rng(seed,'wh',4.65,4.95));
   const wingW=r2(rng(seed,'ww',4.1,4.4)),wingD=r2(rng(seed,'wd',11.6,12.4));
   const F={
    kind,wealth,chir,storeys:1,plinth,peakH,doorW,doorH,oculusR:2.15,
    main:{cx:0,cz:-1.10,w:mw,d:md,wallH},
    wings:[
     {id:'wingL',cx:r2(-lotW*.5+wingW*.5+.65),cz:-.65,w:wingW,d:wingD,wallH:3.85},
     {id:'wingR',cx:r2(lotW*.5-wingW*.5-.65),cz:-.65,w:wingW,d:wingD,wallH:3.85}
    ],
    drums:[],stair:{navigable:false,w:2.0,riser:.17,going:.30},ribs:12
   };
   return{lot:{w:lotW,d:lotD},frame:F};
  }

  if(kind==='rekha_clan_sanctuary'){
   const plinth=r2(rng(seed,'pl',.82,.96));
   const spireW=r2(rng(seed,'spW',6.8,7.3));
   const mw=r2(rng(seed,'mw',11.4,12.2)),md=r2(rng(seed,'md',6.8,7.4));
   const wallH=r2(rng(seed,'wh',4.35,4.65));
   const F={
    kind,wealth,chir,storeys:1,plinth,peakH,doorW,doorH,spireW,
    main:{cx:r2(chir*2.85),cz:-3.85,w:mw,d:md,wallH},
    spire:{cx:r2(-chir*4.65),cz:-3.65,w:spireW,d:spireW,wallH:4.65},
    wings:[
     {id:'retainer',cx:r2(chir*5.95),cz:3.45,w:5.2,d:6.8,wallH:3.65}
    ],
    drums:[],stair:{navigable:false,w:2.10,riser:.17,going:.30},ribs:9
   };
   return{lot:{w:lotW,d:lotD},frame:F};
  }

  /* lotus_terrace_villa (2-storey terraced stone villa + domed lotus-pond pavilion & arched stone bridge) */
  const plinth=r2(rng(seed,'pl',.76,.90));
  const mw=r2(rng(seed,'mw',14.8,15.6)),md=r2(rng(seed,'md',8.2,8.8));
  const h0=r2(rng(seed,'h0',4.05,4.28)),h1=r2(rng(seed,'h1',3.55,3.78));
  const F={
   kind:'lotus_terrace_villa',wealth,chir,storeys:2,plinth,peakH,doorW,doorH,
   main:{cx:0,cz:-4.45,w:mw,d:md,wallH:h0,upperH:h1},
   pavilion:{cx:r2(-chir*4.25),cz:4.45,r:2.65,h:3.65},
   wings:[],drums:[],
   stair:{navigable:true,w:1.45,riser:.18,going:.28},ribs:8
  };
  return{lot:{w:lotW,d:lotD},frame:F};
 }

 function roofForFrame(kind){
  if(kind==='horned_pile_hut')return'horned_reed_roof';
  if(kind==='battered_fret_cottage')return'corbel_tuff_parapet';
  if(kind==='moss_basalt_cell')return'stepped_basalt_slab';
  if(kind==='tapered_drum_court')return'chevron_drum_cone';
  if(kind==='kund_courtyard_house')return'stepped_kund_eave';
  if(kind==='ribbed_vault_hall')return'buttress_stone_vault';
  if(kind==='keyhole_rowhouse')return'shaded_terrace_deck';
  if(kind==='nymphaeum_oculus_manor')return'scallop_verdigris_vault';
  if(kind==='mandapa_oculus_compound')return'mandapa_oculus_roof';
  if(kind==='rekha_clan_sanctuary')return'rekha_amalaka_spire';
  return'lotus_belvedere_dome';
 }

 function styleOf(seed,wealth,F,o){
  const opt=o||{};
  const M=WEALTH_MENU[wealth];
  const S={};
  S.moss=opt.moss==null?DEFAULT_MOSS:(isFinite(+opt.moss)?Math.max(0,Math.min(1,+opt.moss)):DEFAULT_MOSS);
  S.lit=wealth==='rich';
  S.masonry=F.kind==='moss_basalt_cell'||F.kind==='kund_courtyard_house'?'moss_basalt'
   :F.kind==='rekha_clan_sanctuary'?'sandstone_carved'
   :pickW(seed,'masonry',M.masonry);
  S.roof=roofForFrame(F.kind);
  S.portal=F.kind==='battered_fret_cottage'||F.kind==='keyhole_rowhouse'?'keyhole_basalt_collar'
   :F.kind==='kund_courtyard_house'?'cusped_deccan_arch'
   :F.kind==='nymphaeum_oculus_manor'?'keyhole_bronze_collar'
   :F.kind==='rekha_clan_sanctuary'?'kala_makara_gate'
   :pickW(seed,'portal',M.portal);
  S.frieze=F.kind==='battered_fret_cottage'||F.kind==='keyhole_rowhouse'?'blitrit_key_fret'
   :F.kind==='tapered_drum_court'?'chevron_brass_slate'
   :pickW(seed,'frieze',M.frieze);
  S.window=F.kind==='nymphaeum_oculus_manor'?'radial_stained_oculus'
   :pickW(seed,'window',M.window);
  S.pillar=F.kind==='kund_courtyard_house'||F.kind==='mandapa_oculus_compound'?'hoysala_turned_basalt'
   :pickW(seed,'pillar',M.pillar);
  S.banner=pickW(seed,'banner',M.banner);
  S.crest=F.kind==='rekha_clan_sanctuary'?'amalaka_sun_trident'
   :wealth==='rich'?'winged_bull_acroteria'
   :pickW(seed,'crest',M.crest);
  S.yard=F.kind==='battered_fret_cottage'?'pithoi_urn_pair'
   :F.kind==='moss_basalt_cell'?'bloodreed_drying_rack'
   :F.kind==='nymphaeum_oculus_manor'?'sun_pedestal_urns'
   :pickW(seed,'yard',M.yard);
  return S;
 }

 function fill(seed,wealth,F,S){
  return{
   masonry:S.masonry,
   'F.roof':S.roof,
   portal:S.portal,
   frieze:S.frieze,
   window:S.window,
   pillar:S.pillar,
   banner:S.banner,
   crest:S.crest,
   yard:S.yard
  };
 }

 function needOf(H){
  return{front:H.wealth==='rich'?1.8:(H.wealth==='middle'?1.4:1.1)};
 }

 function extraTris(H){
  const F=H.frame;
  const mossExtra=Math.round((H.style.moss>0?H.style.moss:0)*650);
  return mossExtra+F.wings.length*1100+F.drums.length*1250+(F.storeys>1?1400:0);
 }

 /* ---------------------------------------------------------------- hollow KratorInteriors ('voth') rooms, 1-to-1 with physical shells */
 function interior(H){
  const F=H.frame,wNum=H.wealth==='poor'?.24:(H.wealth==='middle'?.56:.88);
  const rooms=[];
  const dw=r3(Math.min(1.65,F.doorW));

  if(F.kind==='tapered_drum_court'){
   const D0=F.drums[0],rIn0=r3(D0.rBot-.48),rInTop=r3(D0.rTop-.46);
   const p0=circlePoly(rIn0,12,D0.cx,D0.cz);
   rooms.push({
    id:'drum0_ground',kind:'living',poly:p0,y:F.plinth,h:2.95,level:0,
    doors:[{at:onRingAt(rIn0,12,D0.cx,D0.cz,0),w:1.35,to:'street'}]
   });
   const p0u=circlePoly(rInTop,12,D0.cx,D0.cz);
   rooms.push({
    id:'drum0_upper',kind:'bedroom',poly:p0u,y:r3(F.plinth+3.15),h:2.65,level:1,
    doors:[{at:onRingAt(rInTop,12,D0.cx,D0.cz,F.chir>0?Math.PI*.5:-Math.PI*.5),w:1.10,to:'street'}]
   });
   if(F.drums[1]){
    const D1=F.drums[1],rIn1=r3(D1.rBot-.45),p1=circlePoly(rIn1,12,D1.cx,D1.cz);
    rooms.push({
     id:'drum1_kitchen',kind:'voth_kitchen',poly:p1,y:F.plinth,h:3.10,level:0,
     doors:[{at:onRingAt(rIn1,12,D1.cx,D1.cz,0),w:1.15,to:'street'}]
    });
   }
  }else if(F.kind==='rekha_clan_sanctuary'){
   const M=F.main,mw=r3(M.w-.92),md=r3(M.d-.92);
   rooms.push({
    id:'clan_hall',kind:'voth_throne_hall',poly:rect(mw,md,M.cx,M.cz),y:F.plinth,h:3.90,level:0,
    doors:[{at:[r3(M.cx),r3(M.cz+md*.5)],w:dw,to:'street'}]
   });
   const SP=F.spire,sw=r3(SP.w-1.15),sd=r3(SP.d-1.15);
   rooms.push({
    id:'rekha_cella',kind:'shrine',poly:rect(sw,sd,SP.cx,SP.cz),y:F.plinth,h:4.10,level:0,
    doors:[{at:[r3(SP.cx),r3(SP.cz+sd*.5)],w:1.45,to:'street'}]
   });
   const W0=F.wings[0],ww=r3(W0.w-.88),wd=r3(W0.d-.88);
   rooms.push({
    id:'chief_chamber',kind:'bedroom',poly:rect(ww,wd,W0.cx,W0.cz),y:F.plinth,h:3.30,level:0,
    doors:[{at:[r3(W0.cx-F.chir*ww*.5),r3(W0.cz)],w:1.25,to:'street'}]
   });
  }else if(F.kind==='mandapa_oculus_compound'){
   const W0=F.wings[0],lw=r3(W0.w-.86),ld=r3(W0.d-.86);
   rooms.push({
    id:'wing_living',kind:'living',poly:rect(lw,ld,W0.cx,W0.cz),y:F.plinth,h:3.45,level:0,
    doors:[{at:[r3(W0.cx+lw*.5),r3(W0.cz)],w:1.35,to:'street'}]
   });
   const W1=F.wings[1],rw=r3(W1.w-.86),rd=r3(W1.d-.86);
   rooms.push({
    id:'wing_bedroom',kind:'bedroom',poly:rect(rw,rd,W1.cx,W1.cz),y:F.plinth,h:3.45,level:0,
    doors:[{at:[r3(W1.cx-rw*.5),r3(W1.cz)],w:1.35,to:'street'}]
   });
  }else{
   const M=F.main,mw=r3(M.w-.92),md=r3(M.d-.92);
   if(H.wealth==='poor'){
    rooms.push({
     id:'cottage_room',kind:'cottage',poly:rect(mw,md,M.cx,M.cz),y:F.plinth,h:r3(Math.min(3.4,M.wallH-.15)),level:0,
     doors:[{at:[r3(M.cx),r3(M.cz+md*.5)],w:dw,to:'street'}]
    });
   }else if(F.kind==='kund_courtyard_house'){
    rooms.push({
     id:'rear_hall',kind:'living',poly:rect(mw,md,M.cx,M.cz),y:F.plinth,h:3.35,level:0,
     doors:[{at:[r3(M.cx),r3(M.cz+md*.5)],w:dw,to:'street'}]
    });
    const WL=F.wings[0],lw=r3(WL.w-.84),ld=r3(WL.d-.84);
    rooms.push({
     id:'kund_bedroom',kind:'bedroom',poly:rect(lw,ld,WL.cx,WL.cz),y:F.plinth,h:3.10,level:0,
     doors:[{at:[r3(WL.cx+lw*.5),r3(WL.cz)],w:1.20,to:'street'}]
    });
    const WR=F.wings[1],rw=r3(WR.w-.84),rd=r3(WR.d-.84);
    rooms.push({
     id:'kund_kitchen',kind:'voth_kitchen',poly:rect(rw,rd,WR.cx,WR.cz),y:F.plinth,h:3.10,level:0,
     doors:[{at:[r3(WR.cx-rw*.5),r3(WR.cz)],w:1.20,to:'street'}]
    });
   }else if(F.kind==='ribbed_vault_hall'){
    const halfD=r3(md*.5-.16),czF=r3(M.cz+md*.25),czB=r3(M.cz-md*.25);
    rooms.push({
     id:'vault_front',kind:'living',poly:rect(mw,halfD,M.cx,czF),y:F.plinth,h:3.55,level:0,
     doors:[
      {at:[r3(M.cx),r3(czF+halfD*.5)],w:dw,to:'street'},
      {at:[r3(M.cx),r3(czF-halfD*.5)],w:1.30,to:'vault_back'}
     ]
    });
    rooms.push({
     id:'vault_back',kind:'bedroom',poly:rect(mw,halfD,M.cx,czB),y:F.plinth,h:3.55,level:0,
     doors:[{at:[r3(M.cx),r3(czB+halfD*.5)],w:1.30,to:'vault_front'}]
    });
   }else if(F.kind==='keyhole_rowhouse'){
    rooms.push({
     id:'row_ground',kind:'living',poly:rect(mw,md,M.cx,M.cz),y:F.plinth,h:r3(M.wallH-.22),level:0,
     doors:[{at:[r3(M.cx),r3(M.cz+md*.5)],w:dw,to:'street'}]
    });
    const uw=r3(mw*.68),ud=r3(md-.40),ucx=r3(M.cx-F.chir*(mw-uw)*.5);
    rooms.push({
     id:'row_upper',kind:'bedroom',poly:rect(uw,ud,ucx,M.cz),y:r3(F.plinth+M.wallH+.22),h:r3(M.upperH-.20),level:1,
     doors:[{at:[r3(ucx+F.chir*uw*.5),r3(M.cz)],w:1.20,to:'street'}]
    });
   }else if(F.kind==='nymphaeum_oculus_manor'){
    const halfD=r3(md*.5-.18),czF=r3(M.cz+md*.25),czB=r3(M.cz-md*.25);
    rooms.push({
     id:'nymphaeum_hall',kind:'voth_throne_hall',poly:rect(mw,halfD,M.cx,czF),y:F.plinth,h:4.40,level:0,
     doors:[
      {at:[r3(M.cx),r3(czF+halfD*.5)],w:1.65,to:'street'},
      {at:[r3(M.cx),r3(czF-halfD*.5)],w:1.45,to:'nymphaeum_suite'}
     ]
    });
    rooms.push({
     id:'nymphaeum_suite',kind:'bedroom',poly:rect(mw,halfD,M.cx,czB),y:F.plinth,h:4.40,level:0,
     doors:[{at:[r3(M.cx),r3(czB+halfD*.5)],w:1.45,to:'nymphaeum_hall'}]
    });
   }else{
    /* lotus_terrace_villa */
    rooms.push({
     id:'villa_ground',kind:'voth_throne_hall',poly:rect(mw,md,M.cx,M.cz),y:F.plinth,h:r3(M.wallH-.22),level:0,
     doors:[{at:[r3(M.cx),r3(M.cz+md*.5)],w:dw,to:'street'}]
    });
    const uw=r3(mw*.66),ud=r3(md-.40),ucx=r3(M.cx+F.chir*(mw-uw)*.5);
    rooms.push({
     id:'villa_upper',kind:'bedroom',poly:rect(uw,ud,ucx,M.cz),y:r3(F.plinth+M.wallH+.22),h:r3(M.upperH-.20),level:1,
     doors:[{at:[r3(ucx-F.chir*uw*.5),r3(M.cz)],w:1.25,to:'street'}]
    });
   }
  }

  return{
   key:'chic-mod-'+H.wealth+'@'+F.kind+'.'+H.seed+'.'+H.id,
   name:'Modular Archaic Chichani '+H.wealth+' house ('+F.kind+')',
   set:'voth',
   culture:'voth',
   wealth:wNum,
   types:H.wealth==='rich'?['dwelling-multi']:['dwelling-single'],
   residence:true,
   house:true,
   units:1,
   lot:[H.lot.w,H.lot.d],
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
  'moss-bounds':H=>{
   const m=H.style.moss;
   if(typeof m!=='number'||!isFinite(m)||m<0||m>1){
    return['style.moss must be finite in [0, 1], got '+m];
   }
   return[];
  },
  'poor-and-middle-unlit':H=>{
   if(H.wealth!=='rich'&&H.style.lit){
    return['architectural lamp glow restricted to rich/civic in Shim ('+H.wealth+' has lit=true)'];
   }
   return[];
  },
  'plinth-flood-clearance':H=>{
   const p=H.frame.plinth;
   const minP=H.frame.kind==='horned_pile_hut'?.70:.45;
   if(typeof p!=='number'||p<minP){
    return['plinth '+p+' < SW Lake Shim flood floor '+minP];
   }
   return[];
  },
  'terrace-navigable-stair':H=>{
   const F=H.frame;
   if((F.kind==='keyhole_rowhouse'||F.kind==='tapered_drum_court'||F.kind==='lotus_terrace_villa')&&F.storeys>1){
    if(!F.stair||!F.stair.navigable)return[F.kind+' requires navigable exterior KWALK stair'];
    if(F.stair.riser>.205||F.stair.going<.255)return['stair geometry out of navigable bounds'];
   }
   return[];
  },
  'verdigris-and-rekha-tier-lock':H=>{
   const bad=[];
   const rf=PARTS[H.slots['F.roof']],wn=PARTS[H.slots.window],cr=PARTS[H.slots.crest];
   if(H.wealth!=='rich'){
    if(rf&&(rf.verdigris||rf.rekha))bad.push('verdigris/rekha roof on non-rich house');
    if(wn&&wn.oculus)bad.push('giant radial stained-glass oculus on non-rich house');
    if(cr&&(cr.acroteria||cr.rekha))bad.push('guardian acroteria / amalaka trident on non-rich house');
   }
   return bad;
  },
  'triangle-cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' > cap '+CAP[H.wealth]]:[]
 };

 const ENGINE=KMH.create({
  name:'CHICMOD',
  kitId:'chichani',
  idPrefix:'chic-mod-',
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
   return[H.wealth,F.kind,F.chir,F.plinth,F.main.w+'x'+F.main.d,'m'+r2(S.moss),sk].join('|')+gs;
  }
 });

 ENGINE.DEFAULT_MOSS=DEFAULT_MOSS;
 ENGINE.SHRINE_MOSS=SHRINE_MOSS;
 ENGINE.WEALTHS=['poor','middle','rich'];
 ENGINE.FRAMES_BY_WEALTH=FRAMES_BY_WEALTH;
 return ENGINE;
})();
if(typeof module!=='undefined')module.exports=CHICMOD;
