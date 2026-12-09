// prefix: ysu
// ================================================================= CYBERPUNK YUSAR ENCLAVE LANDMARKS (seeds 34511..34513)
// [draw]. Three hollow, walkable, furnished Yusar enclave landmarks (strictly non-hexagonal, 0% hex):
//   1. ysu-henge-pylon-shrine  (seed 34511, 19.6 x 18.4 x 15.6) — Henge Field-Tapping Substation & Faraday Pylon Shrine
//   2. ysu-carcosa-vat-hall    (seed 34512, 21.6 x 17.6 x 11.4) — Carcosa Hydroponic & Cyber-Graft Market Hall
//   3. ysu-stil-wok-decon-gate (seed 34513, 19.2 x 16.8 x 11.8) — Stil-Wok Quarantine Airlock & Customs Exchange Post

function ysuRectPoly(w,d,cx,cz){
 const x0=+(cx-w*.5).toFixed(3),x1=+(cx+w*.5).toFixed(3);
 const z0=+(cz-d*.5).toFixed(3),z1=+(cz+d*.5).toFixed(3);
 return[[x0,z0],[x1,z0],[x1,z1],[x0,z1]];
}

/* 1. Interior spec: Henge Field-Tapping Substation & Faraday Pylon Shrine */
function ysuHengeShrineIx(tag){
 const sfx=tag==null?'0':String(tag);
 return{
  key:'ysu-henge-pylon-shrine@'+sfx,
  name:'Henge Field-Tapping Substation and Faraday Shrine',
  set:'yusar-wheel',
  culture:'yusar',
  wealth:0.88,
  types:['religious','civic','infrastructure'],
  residence:false,
  units:1,
  lot:[19.6,18.4],
  bodies:[],
  rooms:[
   {
    id:'pylon_sanctum',kind:'yw_hub_sanctum',poly:ysuRectPoly(12.2,5.6,0,1.4),y:0.62,h:3.95,level:0,
    doors:[
     {at:[0,4.2],w:1.72,to:'street'},
     {at:[0,-1.4],w:1.40,to:'clean_bench_hall'}
    ]
   },
   {
    id:'clean_bench_hall',kind:'yw_cyber_clinic',poly:ysuRectPoly(12.2,4.4,0,-3.6),y:0.62,h:3.95,level:0,
    doors:[{at:[0,-1.4],w:1.40,to:'pylon_sanctum'}]
   }
  ]
 };
}

/* 2. Interior spec: Carcosa Hydroponic & Cyber-Graft Market Hall */
function ysuCarcosaVatHallIx(tag){
 const sfx=tag==null?'0':String(tag);
 return{
  key:'ysu-carcosa-vat-hall@'+sfx,
  name:'Carcosa Hydroponic and Cyber-Graft Market Hall',
  set:'yusar-wheel',
  culture:'yusar',
  wealth:0.72,
  types:['market','shop','industry'],
  residence:false,
  units:1,
  lot:[21.6,17.6],
  bodies:[],
  rooms:[
   {
    id:'vat_market_hall',kind:'shop',poly:ysuRectPoly(9.6,9.8,-2.8,-0.8),y:0.54,h:3.85,level:0,
    doors:[
     {at:[-2.8,4.1],w:1.75,to:'street'},
     {at:[2.0,-0.8],w:1.38,to:'cyber_graft_clinic'}
    ]
   },
   {
    id:'cyber_graft_clinic',kind:'yw_cyber_clinic',poly:ysuRectPoly(5.6,9.8,4.8,-0.8),y:0.54,h:3.85,level:0,
    doors:[{at:[2.0,-0.8],w:1.38,to:'vat_market_hall'}]
   },
   {
    id:'gantry_office',kind:'study',poly:ysuRectPoly(7.2,5.6,3.4,-1.2),y:4.64,h:2.85,level:1,
    doors:[{at:[7.0,-1.2],w:1.18,to:'street'}]
   }
  ]
 };
}

/* 3. Interior spec: Stil-Wok Quarantine Airlock & Customs Exchange Post */
function ysuStilWokGateIx(tag){
 const sfx=tag==null?'0':String(tag);
 return{
  key:'ysu-stil-wok-decon-gate@'+sfx,
  name:'Stil-Wok Quarantine Airlock and Customs Exchange Post',
  set:'yusar-wheel',
  culture:'yusar',
  wealth:0.65,
  types:['civic','military','infrastructure'],
  residence:false,
  units:1,
  lot:[19.2,16.8],
  bodies:[],
  rooms:[
   {
    id:'siho_decon_ward',kind:'yw_cyber_clinic',poly:ysuRectPoly(7.2,8.4,-3.4,-1.0),y:0.58,h:3.75,level:0,
    doors:[
     {at:[-3.4,3.2],w:1.52,to:'street'},
     {at:[0.2,-1.0],w:1.32,to:'dosimeter_customs'}
    ]
   },
   {
    id:'dosimeter_customs',kind:'guard',poly:ysuRectPoly(6.8,8.4,3.6,-1.0),y:0.58,h:3.75,level:0,
    doors:[{at:[0.2,-1.0],w:1.32,to:'siho_decon_ward'}]
   }
  ]
 };
}

/* ---------------------------------------------------------------- 1. HENGE FIELD-TAPPING SUBSTATION & FARADAY PYLON SHRINE */
function ysuBuildHengeShrine(o){
 const v=(o&&o.v)|0;
 reseed(34511+v*37);
 const lotW=19.6,lotD=18.4,targetH=15.6,y0=0.62;
 ysuLotCurb(lotW,lotD,y0,34511+v,{frontGap:4.8});

 /* Substation plinth + 2-room Faraday shrine hall */
 W(0,0,-0.6,0,()=>{
  ysuPlinth(13.8,11.6,y0,{mk:'bunker',topMk:'pave',enclave:'henge'});
  ysuHollowBlock(13.2,10.8,y0,4.05,{
   t:.36,mk:'alloy',enclave:'henge',gothicPiers:true,ceiling:true,
   front:[
    {kind:'door',x:0,y:y0,w:1.72,h:2.48},
    {kind:'window',x:-4.1,y:y0+.88,w:1.35,h:1.65,winStyle:'lancet',lumen:'violet',lit:true},
    {kind:'window',x:4.1,y:y0+.88,w:1.35,h:1.65,winStyle:'lancet',lumen:'violet',lit:true}
   ],
   back:[
    {kind:'window',x:-3.8,y:y0+.95,w:1.25,h:1.45,winStyle:'lancet',lumen:'teal',lit:true},
    {kind:'window',x:3.8,y:y0+.95,w:1.25,h:1.45,winStyle:'lancet',lumen:'teal',lit:true}
   ],
   left:[
    {kind:'window',x:-2.2,y:y0+.95,w:1.25,h:1.45,winStyle:'faraday',lit:true},
    {kind:'window',x:2.2,y:y0+.95,w:1.25,h:1.45,winStyle:'faraday',lit:true}
   ],
   right:[
    {kind:'window',x:-2.2,y:y0+.95,w:1.25,h:1.45,winStyle:'faraday',lit:true},
    {kind:'window',x:2.2,y:y0+.95,w:1.25,h:1.45,winStyle:'faraday',lit:true}
   ]
  });
  /* Internal partition between Pylon Sanctum and Clean-Bench Hall */
  W(0,0,-0.8,0,()=>ysuWallPanel(12.4,y0,4.02,[{kind:'door',x:0,y:y0,w:1.42,h:2.25}],{t:.28,mk:'titanium'}));
  ysuDoorPortal(0,y0,5.40,0,1.72,2.48,'salvaged_lancet_portal',{open:.30});
  ysuFlatTechRoof(13.2,10.8,y0+4.05,{mk:'alloy',parapetH:.48});
  /* Full exterior woven faradayCopper lightning-mesh exocage around the sanctuary */
  ysuFaradayExocage(13.2,10.8,y0,4.05,{pad:.26,doorGapW:2.55,doorGapH:3.05,doorX:0,roofGrid:true});
 });
 ysuNavStair(0,0,6.05,0,y0,4.95,2.05,{rail:false});

 /* Fractured monolithic Ancient capacitor pylon collar rising through the rooftop + copper induction rings & violet/teal corona! */
 const yRoof=y0+4.22;
 svNoWalk(()=>{
  W(0,yRoof,-1.2,0,()=>{
   /* Stepped onyx & arcology-titanium pylon pedestal */
   box('onyx',0,0,0,5.6,1.15,5.6,P('onyxRelic'));
   box('titanium',0,1.15,0,4.2,5.25,4.2,P('arcologyTitanium'));
   /* Sheared asymmetric pre-Cataclysm pylon fracture crown */
   box('titanium',-.75,6.40,-.45,2.4,1.85,2.8,P('arcologyTitanium'));
   box('onyx',.85,6.40,.55,1.8,1.15,2.1,P('onyxRelic'));
   /* Four corner copper field-tap bus-columns + three concentric violet/ley-teal corona discharge toroids! */
   for(const sx of[-1,1])for(const sz of[-1,1]){
    box('copper',sx*2.32,0,sz*2.32,.14,7.65,.14,P('faradayCopper'));
    ysuSteatiteInsulator(sx*2.55,.20,sz*2.55,.95,{r:.13});
   }
   for(const [ry2,rad,colK] of[[2.35,2.95,'violet'],[4.45,2.82,'teal'],[6.65,2.60,'violet']]){
    ring('copper',0,ry2,0,rad,.065,P('copperBusbar'),0,0,0,20);
    ring('glow',0,ry2+.08,0,rad-.16,.038,ysuLumenPal(colK),0,0,0,20);
   }
   haloAt(0,4.5,0,0x9c62e8,true);
  });
  /* Twin lateral 44kV steatite transformer yards & catenary bus-drops */
  ysuSteatiteHVRack(-5.2,yRoof,-1.2,PI*.5,4,{span:2.6,h:1.15,corona:'violet'});
  ysuSteatiteHVRack(5.2,yRoof,-1.2,PI*.5,4,{span:2.6,h:1.15,corona:'teal'});
  ysuCatenaryCables([-5.2,yRoof+1.30,-1.2],[-2.4,yRoof+4.45,-1.2],.32,3);
  ysuCatenaryCables([5.2,yRoof+1.30,-1.2],[2.4,yRoof+4.45,-1.2],.32,3);
 });
 ysuChoppedCeladonHood(0,y0+3.72,4.84,0,3.85,1.25,{chir:1});
 ysuLatinFascia(0,y0+4.18,4.90,0,4.6,.42,'HV-BUS 44KV','violet');
 ysuShibuyaTotem(-6.95,y0+1.2,3.4,-PI*.5,2.85,'violet');
 YSUMOD_DRAW.steatite_transformer({x:-7.4,y:.04,z:5.6});
 YSUMOD_DRAW.optic_mask_shrine({x:7.4,y:.04,z:5.6});
 ysuCoronaSpire(-.75,yRoof+8.25,-1.65,targetH-.06,{lumen:'violet'});

 ysuWalkTarget('outside',0,0,7.8,{outside:true});
 ysuWalkTarget('pylon_sanctum',0,y0,1.4);
 ysuWalkTarget('clean_bench_hall',0,y0,-3.6);

 if(CURREC)CURREC.ix=ysuHengeShrineIx(v);
 const svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;
 if(!svixOn){
  FURNISH('yw_phylactery_plinth',0,y0+.02,0.8,0);
  FURNISH('yw_neural_busbar_console',-3.2,y0+.02,1.6,0);
  FURNISH('yw_faraday_shrine_rack',3.4,y0+.02,1.6,-PI*.5);
  FURNISH('yw_cyber_surgical_chair',-2.8,y0+.02,-3.6,0);
  FURNISH('yw_porcelain_chassis_rack',3.2,y0+.02,-3.8,-PI*.5);
 }
}

/* ---------------------------------------------------------------- 2. CARCOSA HYDROPONIC & CYBER-GRAFT MARKET HALL */
function ysuBuildCarcosaVatHall(o){
 const v=(o&&o.v)|0;
 reseed(34512+v*41);
 const lotW=21.6,lotD=17.6,targetH=11.4,y0=0.54;
 ysuLotCurb(lotW,lotD,y0,34512+v,{frontGap:5.4});

 /* Gutted Metropolis ferroconcrete-rib market & cyber-clinic hall */
 W(0.6,0,-0.8,0,()=>{
  ysuPlinth(16.8,11.2,y0,{mk:'concrete',topMk:'pave',enclave:'carcosa'});
  ysuHollowBlock(16.2,10.6,y0,4.02,{
   t:.36,mk:'concrete',metroRibs:true,enclave:'carcosa',ceiling:true,
   front:[
    {kind:'door',x:-3.4,y:y0,w:1.75,h:2.42},
    {kind:'window',x:-6.2,y:y0+.76,w:2.10,h:1.55,winStyle:'hydro_vat',lumen:'alkali',lit:true},
    {kind:'window',x:0.2,y:y0+.76,w:2.20,h:1.55,winStyle:'hydro_vat',lumen:'alkali',lit:true},
    {kind:'window',x:4.8,y:y0+.76,w:2.20,h:1.55,winStyle:'hydro_vat',lumen:'alkali',lit:true}
   ],
   back:[
    {kind:'window',x:-4.2,y:y0+.90,w:1.65,h:1.35,winStyle:'hydro_vat',lumen:'alkali',lit:true},
    {kind:'window',x:0,y:y0+.90,w:1.45,h:1.35,winStyle:'lancet',lumen:'teal',lit:true},
    {kind:'window',x:4.2,y:y0+.90,w:1.65,h:1.35,winStyle:'hydro_vat',lumen:'alkali',lit:true}
   ],
   left:[
    {kind:'window',x:-2.2,y:y0+.88,w:1.55,h:1.35,winStyle:'hydro_vat',lumen:'alkali',lit:true},
    {kind:'window',x:2.2,y:y0+.88,w:1.55,h:1.35,winStyle:'hydro_vat',lumen:'alkali',lit:true}
   ],
   right:[
    {kind:'window',x:-2.2,y:y0+.92,w:1.25,h:1.25,winStyle:'faraday',lit:true},
    {kind:'window',x:2.2,y:y0+.92,w:1.25,h:1.25,winStyle:'faraday',lit:true}
   ]
  });
  /* Internal partition separating Hydroponic Market Concourse from Surgical Cyber-Graft Bay */
  W(1.4,0,0,PI*.5,()=>ysuWallPanel(9.8,y0,3.98,[{kind:'door',x:0,y:y0,w:1.40,h:2.22}],{t:.28,mk:'alloy'}));
  ysuDoorPortal(-3.4,y0,5.30,0,1.75,2.42,'shutter_counter',{open:.30});
  ysuFlatTechRoof(16.2,10.6,y0+4.02,{mk:'concrete',parapetH:.44});
 });
 ysuNavStair(-2.8,0,5.85,-2.8,y0,4.68,2.05,{rail:false});

 /* Three staggered sawed-off celadon eave canopies bolted across the hydroponic market bays! */
 ysuChoppedCeladonHood(-2.8,y0+3.65,4.54,0,4.2,1.38,{chir:1});
 ysuChoppedCeladonHood(2.2,y0+3.42,4.54,0,3.8,1.22,{chir:-1});
 ysuChoppedCeladonHood(6.2,y0+3.68,4.54,0,3.4,1.18,{chir:1});

 /* Upper Gantry Telemetry Office + overhead steel conduit & crawler-hoist gantry spanning the market forecourt! */
 const y1=y0+4.10;
 W(3.4,0,-1.2,0,()=>{
  ysuHollowBlock(8.0,6.4,y1,2.92,{
   t:.30,mk:'alloy',enclave:'carcosa',ceiling:true,
   front:[
    {kind:'window',x:-2.0,y:y1+.68,w:1.35,h:1.25,winStyle:'faraday',lit:true},
    {kind:'window',x:2.0,y:y1+.68,w:1.35,h:1.25,winStyle:'lancet',lumen:'teal',lit:true}
   ],
   back:[{kind:'window',x:0,y:y1+.72,w:1.55,h:1.15,winStyle:'faraday',lit:true}],
   left:[{kind:'window',x:0,y:y1+.72,w:1.25,h:1.15,winStyle:'hydro_vat',lumen:'alkali',lit:true}],
   right:[{kind:'door',x:0,y:y1,w:1.20,h:2.05}]
  });
  ysuDoorPortal(4.0,y1,0,PI*.5,1.18,2.05,'arcology_collar',{open:.25});
  ysuMonoPitchRoof(8.0,6.4,y1+2.92,1.15,{mk:'titanium',highFront:true,clerestory:true,lumenHex:0x58e88c});
 });
 /* Navigable exterior steel stair up to Gantry Office */
 box('steel',8.35,y1-.12,-1.2,1.85,.12,2.80,P('anodizedGunmetal'));
 ysuNavStair(9.45,0,4.85,9.45,y1,0.15,1.24,{rail:true});
 box('steel',8.90,y1-.12,-0.5,2.20,.12,1.60,P('anodizedGunmetal'));

 /* Overhead steel conduit & hoist gantry arch across the forecourt */
 svNoWalk(()=>{
  for(const sx of[-7.8,5.8]){
   box('steel',sx,0,6.4,.32,5.6,.32,P('anodizedGunmetal'));
  }
  box('steel',-1.0,5.35,6.4,14.0,.36,.44,P('petrolSlate'));
  ysuLatinFascia(-1.0,5.72,6.65,0,5.2,.44,'SPEK STAK','alkali');
  ysuCatenaryCables([-7.8,5.4,6.4],[-6.8,y0+3.9,4.5],.28,3);
  ysuCatenaryCables([5.8,5.4,6.4],[6.4,y0+3.9,4.5],.28,3);
  ysuHydroVatUnit(-6.2,0.04,5.65,0,2.2,1.52,{d:.62,lit:true});
  ysuShibuyaTotem(-7.52,y0+1.1,3.2,-PI*.5,2.95,'amber');
  ysuScrubberStack(-4.6,y1+.05,-1.8,2.45,{lumen:'alkali'});
 });
 ysuCoronaSpire(3.4,y1+4.05,-1.2,targetH-.06,{lumen:'alkali'});

 ysuWalkTarget('outside',-2.8,0,7.4,{outside:true});
 ysuWalkTarget('vat_market_hall',-2.8,y0,-0.8);
 ysuWalkTarget('cyber_graft_clinic',4.8,y0,-0.8);
 ysuWalkTarget('gantry_office',3.4,y1,-1.2);

 if(CURREC)CURREC.ix=ysuCarcosaVatHallIx(v);
 const svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;
 if(!svixOn){
  FURNISH('yw_alkali_cell_rebuilder',-5.2,y0+.02,-2.2,PI*.5);
  FURNISH('yw_carcosa_drone_cradle',-2.4,y0+.02,0.6,0);
  FURNISH('yw_cyber_surgical_chair',4.8,y0+.02,-1.2,0);
  FURNISH('yw_biogel_mutagen_vat',5.6,y0+.02,1.8,-PI*.5);
  FURNISH('yw_neural_busbar_console',3.4,y1+.02,-1.2,0);
 }
}

/* ---------------------------------------------------------------- 3. STIL-WOK QUARANTINE AIRLOCK & CUSTOMS EXCHANGE POST */
function ysuBuildStilWokGate(o){
 const v=(o&&o.v)|0;
 reseed(34513+v*43);
 const lotW=19.2,lotD=16.8,targetH=11.8,y0=0.58;
 ysuLotCurb(lotW,lotD,y0,34513+v,{frontGap:4.8});

 /* Hybrid Cordon Architecture: Left half = Yusar titanium/alloy decon scrubbers; Right half = soot-blackened Eternian cut-stone piers! */
 W(-3.4,0,-1.0,0,()=>{
  ysuPlinth(8.0,9.4,y0,{mk:'bunker',topMk:'pave',enclave:'stil_wok'});
  ysuHollowBlock(7.6,9.0,y0,3.88,{
   t:.34,mk:'titanium',enclave:'stil_wok',ceiling:true,
   front:[
    {kind:'door',x:0,y:y0,w:1.52,h:2.30},
    {kind:'window',x:-2.3,y:y0+.85,w:1.35,h:1.25,winStyle:'hydro_vat',lumen:'alkali',lit:true}
   ],
   back:[{kind:'window',x:0,y:y0+.92,w:1.45,h:1.20,winStyle:'faraday',lit:true}],
   left:[
    {kind:'window',x:-1.8,y:y0+.92,w:1.25,h:1.20,winStyle:'hydro_vat',lumen:'alkali',lit:true},
    {kind:'window',x:1.8,y:y0+.92,w:1.25,h:1.20,winStyle:'faraday',lit:true}
   ],
   right:[{kind:'door',x:0,y:y0,w:1.35,h:2.20}]
  });
  ysuFlatTechRoof(7.6,9.0,y0+3.88,{mk:'titanium',parapetH:.42});
  ysuFaradayExocage(7.6,9.0,y0,3.88,{pad:.22,doorGapW:3.2,doorGapH:3.2,doorX:0,roofGrid:true});
 });

 W(3.6,0,-1.0,0,()=>{
  ysuPlinth(7.8,9.4,y0,{mk:'cutStone',topMk:'pave',enclave:'stil_wok'});
  ysuHollowBlock(7.4,9.0,y0,4.25,{
   t:.36,mk:'sootBrick',gothicPiers:true,enclave:'stil_wok',ceiling:true,
   front:[
    {kind:'window',x:-1.6,y:y0+.88,w:1.18,h:1.52,winStyle:'lancet',lumen:'amber',lit:true},
    {kind:'window',x:1.6,y:y0+.88,w:1.18,h:1.52,winStyle:'lancet',lumen:'amber',lit:true}
   ],
   back:[{kind:'window',x:0,y:y0+.92,w:1.45,h:1.42,winStyle:'lancet',lumen:'teal',lit:true}],
   left:[{kind:'door',x:0,y:y0,w:1.35,h:2.20}],
   right:[
    {kind:'window',x:-1.8,y:y0+.92,w:1.15,h:1.38,winStyle:'lancet',lumen:'amber',lit:true},
    {kind:'window',x:1.8,y:y0+.92,w:1.15,h:1.38,winStyle:'lancet',lumen:'amber',lit:true}
   ]
  });
  ysuMonoPitchRoof(7.4,9.0,y0+4.25,1.35,{mk:'celadon',col:P('chippedCeladon'),highFront:false});
  ysuSensorMask(0,y0+3.35,4.56,0,.58,'faraday');
 });

 /* Projecting pressurized cylindrical steel Decon Airlock directly aligned on the approach stair at x = -3.4! */
 ysuDeconAirlock(-3.4,y0,4.65,0,2.85,2.45,3.05,{doorW:1.52,doorH:2.30});
 ysuNavStair(-3.4,0,7.05,-3.4,y0,5.95,1.85,{rail:false});

 /* Twin rooftop alkali mist-scrubber stacks, HV insulator rack, lime-wash sluice & SI-HO VEIL fascia */
 svNoWalk(()=>{
  ysuScrubberStack(-5.0,y0+4.00,-1.8,3.45,{lumen:'alkali'});
  ysuScrubberStack(-1.8,y0+4.00,-1.8,2.95,{lumen:'teal'});
  ysuSteatiteHVRack(3.6,y0+5.62,-2.2,0,4,{span:2.2,h:.98,corona:'amber'});
  ysuChoppedCeladonHood(3.6,y0+3.88,3.54,0,4.8,1.25,{chir:1});
  ysuLatinFascia(3.6,y0+4.22,3.62,0,4.4,.40,'SI-HO VEIL','amber');
  YSUMOD_DRAW.decon_lime_sluice({x:1.2,y:.04,z:5.4});
  YSUMOD_DRAW.steatite_transformer({x:6.2,y:.04,z:5.2});
  ysuShibuyaTotem(-7.22,y0+1.2,2.4,-PI*.5,2.65,'teal');
 });
 ysuCoronaSpire(3.6,y0+5.62,-0.2,targetH-.06,{lumen:'amber'});

 ysuWalkTarget('outside',-3.4,0,7.5,{outside:true});
 ysuWalkTarget('siho_decon_ward',-3.4,y0,-1.0);
 ysuWalkTarget('dosimeter_customs',3.6,y0,-1.0);

 if(CURREC)CURREC.ix=ysuStilWokGateIx(v);
 const svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;
 if(!svixOn){
  FURNISH('yw_decon_shower_stall',-5.2,y0+.02,-2.4,0);
  FURNISH('yw_radiation_lead_baffle',-2.2,y0+.02,0.8,0);
  FURNISH('yw_dosimeter_tally_stand',2.2,y0+.02,-4.6,0);
  FURNISH('yw_siho_sealed_veil_cage',5.0,y0+.02,-2.2,-PI*.5);
  FURNISH('yw_spek_stak_warning_board',3.6,y0+.02,1.6,PI);
 }
}

defBuilding({
 key:'ysu-henge-pylon-shrine',
 name:'Henge Field-Tapping Substation and Faraday Pylon Shrine',
 seed:34511,
 cls:'building',kind:'shrine',
 w:19.6,d:18.4,h:15.6,
 cut:true,variants:2,budget:140000,
 tags:{culture:'yusar',style:'yusar-henge',state:'salvage',wealth:'rich',types:['religious','civic','infrastructure'],landmark:true,lit:true},
 build:ysuBuildHengeShrine
});

defBuilding({
 key:'ysu-carcosa-vat-hall',
 name:'Carcosa Subterranean-Edge Hydroponic and Cyber-Graft Hall',
 seed:34512,
 cls:'building',kind:'market',
 w:21.6,d:17.6,h:11.4,
 cut:true,variants:2,budget:140000,
 tags:{culture:'yusar',style:'yusar-carcosa',state:'salvage',wealth:'rich',types:['market','shop','industry'],landmark:true,lit:true},
 build:ysuBuildCarcosaVatHall
});

defBuilding({
 key:'ysu-stil-wok-decon-gate',
 name:'Stil-Wok Quarantine Airlock and Customs Exchange Post',
 seed:34513,
 cls:'building',kind:'customs',
 w:19.2,d:16.8,h:11.8,
 cut:true,variants:2,budget:130000,
 tags:{culture:'yusar',style:'yusar-stil-wok',state:'salvage',wealth:'middle',types:['civic','military','infrastructure'],landmark:true,lit:true},
 build:ysuBuildStilWokGate
});
