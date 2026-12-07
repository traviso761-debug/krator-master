/* prefix: tv */
// ================================================================= TALOVOLCI CIVIC & GALLO-IZANI URBAN ARCHITECTURE
// Forum clan-moot basilica, hypocaust thermae bathhouse, bardic Ogham college, hospitium coaching inn, apotheca infirmary,
// Imperial Emparos envoy mansio, and arched cloud-spring aqueduct fountain.

/* 1. tv_moot_basilica: Gallo-Izani clerestory basilica & clan moot hall with arched portico & Ogham law steles */
defBuilding({
 key:'tv_moot_basilica',
 name:'Gallo-Izani clan moot basilica',
 seed:9351,
 variants:2,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:5.65,
 w:24.4,
 d:18.6,
 h:14.8,
 tags:{types:['civic'],wealth:null,style:TV_STYLES.izani,role:'civic',job:'scribing',landmark:true,lit:true},
 build(o){
  const v=(o&&o.v)|0;
  tvBindRec(DEFS.tv_moot_basilica);
  const py=.74,wh=5.65;
  W(0,0,-.8,0,()=>{
   tvPlinth(21.8,13.6,py,{style:'izani'});
   tvHollowBox(21.4,13.2,py,wh,{
    t:.54,mode:'izani',
    front:[
     {x:0,y:py,w:2.55,h:3.95,kind:'door'},
     {x:-6.4,y:py+1.45,w:1.35,h:2.15,kind:'window',glassKind:'lit'},
     {x:6.4,y:py+1.45,w:1.35,h:2.15,kind:'window',glassKind:'lit'}
    ],
    back:[
     {x:-6.2,y:py+1.55,w:1.28,h:2.05,kind:'window',glassKind:'lit'},
     {x:0,y:py+1.75,w:1.55,h:2.25,kind:'window',glassKind:'lit'},
     {x:6.2,y:py+1.55,w:1.28,h:2.05,kind:'window',glassKind:'lit'}
    ],
    left:[{x:-2.4,y:py+1.55,w:1.25,h:1.95,kind:'window',glassKind:'lit'},{x:2.4,y:py+1.55,w:1.25,h:1.95,kind:'window',glassKind:'lit'}],
    right:[{x:-2.4,y:py+1.55,w:1.25,h:1.95,kind:'window',glassKind:'lit'},{x:2.4,y:py+1.55,w:1.25,h:1.95,kind:'window',glassKind:'lit'}]
   });
   tvPortal(0,py,6.42,0,2.45,3.95,{style:'izani',name:'basilica-door'});
   /* Raised central clerestory lantern & pantile roofs */
   svNoWalk(()=>{
    box('izani'==='izani'?'ashlar':'ashlar',0,py+wh,0,13.6,2.15,8.6,P('ashlar'));
    box('brickBand',0,py+wh+1.95,0,13.9,.22,8.9,P('brickBand'));
   });
   tvPitchedRoof(21.6,13.4,py+wh,2.45,{mk:v?'slate':'pantile',col:P(v?'slate':'pantile')});
   tvPitchedRoof(13.8,8.8,py+wh+2.15,2.25,{mk:'pantile',col:P('pantile')});
   /* Front 5-bay Gallo-Izani stone colonnade with continuous pantile lean-to roof from nave wall (z=6.6) */
   W(0,0,8.25,0,()=>{
    box('mosaic',0,0,-.7,21.4,py,2.6,P('mosaic'));
    tvIzaniArcade(20.6,py,4.25,5,{});
   });
   tvLeanToRoof(21.6,6.55,8.50,py+4.92,py+4.27,{mk:'pantile',col:P('pantile'),eave:.42});
   for(const sx of [-7.8,7.8])tvOghamPillar(sx,0,9.55,0,3.85,{w:.38,mk:'marble',seed:9351+(sx>0?4:1)});
   FURNISH('talovolci_court_rix_seat',0,py+.02,-4.8,0);
   FURNISH('talovolci_court_feasting_board',-4.4,py+.02,0,PI*.5);
   FURNISH('talovolci_court_feasting_board',4.4,py+.02,0,-PI*.5);
   FURNISH('talovolci_hero_ogham_stele',-8.2,py+.02,-4.2,0);
   FURNISH('talovolci_court_calendar',8.2,py+.02,-4.2,0);
   tvLamp(0,py+3.2,0,true);
  });
  tvStair(0,8.35,0,py,PI,{w:3.8,run:1.45,mk:'ashlar'});
  tvWalkTarget('approach',0,0,9.25,{outside:true});
  tvWalkTarget('nave',0,py,-.8,{});
 }
});

/* 2. tv_thermae_bath: Gallo-Izani hypocaust bathhouse with warm caldarium brazier, arched windows & outdoor plunge basin */
defBuilding({
 key:'tv_thermae_bath',
 name:'Gallo-Izani hypocaust thermae bathhouse',
 seed:9352,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.85,
 w:19.6,
 d:18.4,
 h:12.6,
 tags:{types:['civic','infrastructure'],wealth:null,style:TV_STYLES.izani,role:'bath',lit:true},
 build(){
  tvBindRec(DEFS.tv_thermae_bath);
  const py=.62,wh=4.85;
  W(-2.2,0,-.5,0,()=>{
   tvPlinth(13.6,14.2,py,{style:'izani'});
   tvHollowBox(13.2,13.8,py,wh,{
    t:.52,mode:'izani',
    front:[
     {x:0,y:py,w:2.20,h:3.55,kind:'door'},
     {x:-4.0,y:py+1.55,w:1.15,h:1.75,kind:'window',glassKind:'lit'},
     {x:4.0,y:py+1.55,w:1.15,h:1.75,kind:'window',glassKind:'lit'}
    ],
    back:[{x:0,y:py+1.65,w:1.35,h:1.85,kind:'window',glassKind:'lit'}],
    left:[{x:0,y:py+1.65,w:1.20,h:1.75,kind:'window',glassKind:'lit'}],
    right:[{x:0,y:py+1.65,w:1.20,h:1.75,kind:'window',glassKind:'lit'}]
   });
   tvPortal(0,py,6.72,0,2.15,3.55,{style:'izani',name:'thermae-door'});
   tvPitchedRoof(13.4,14.0,py+wh,3.05,{mk:'pantile',col:P('pantile')});
   tvChimney(-4.8,py+wh,-4.6,2.35,{style:'izani'});
   FURNISH('talovolci_hero_hypocaust_brazier',0,py+.02,0,0);
   FURNISH('talovolci_poor_hearth_bench',-3.8,py+.02,-2.2,PI*.5);
   FURNISH('talovolci_poor_hearth_bench',3.8,py+.02,-2.2,-PI*.5);
   FURNISH('talovolci_common_shelf',0,py+.02,-5.6,0);
   tvLamp(0,py+2.6,0,true);
  });
  /* Colonnaded outdoor warm-spring natatio plunge court on +X */
  svNoWalk(()=>{
   box('mosaic',6.4,0,-.5,4.8,py,12.4,P('mosaic'));
   box('marble',6.4,py,-.5,3.6,.48,9.4,P('marble'));
   box('plain',6.4,py+.38,-.5,3.0,.06,8.8,0x3a7c88);
  });
  W(8.6,0,-.5,PI*.5,()=>tvIzaniArcade(11.4,py,3.75,3,{}));
  tvStair(-2.2,7.35,0,py,PI,{w:2.8,run:1.15,mk:'ashlar'});
  tvWalkTarget('approach',-2.2,0,8.25,{outside:true});
  tvWalkTarget('caldarium',-2.2,py,-.5,{});
 }
});

/* 3. tv_bardic_college: Scola Vateoi bardic & druidic Ogham lore hall */
defBuilding({
 key:'tv_bardic_college',
 name:'Bardic and Ogham lore hall',
 seed:9353,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.45,
 w:17.2,
 d:16.4,
 h:12.2,
 tags:{types:['civic'],wealth:'rich',style:TV_STYLES.gaulish,role:'school',job:'scribing',lit:true},
 build(){
  tvBindRec(DEFS.tv_bardic_college);
  const py=.56,wh=4.45,R=6.25;
  W(0,0,-.5,0,()=>{
   tvRoundPlinth(R,py,{style:'izani'});
   tvHollowRound(R,py,wh,{mode:'izani',doorW:2.10,doorH:3.45,winFacets:[2,5,8,11,14],doorName:'college-door'});
   tvConicalRoof(R,py+wh,5.05,{mk:'slate',col:P('slate'),plinthY:py,finialMk:'gold'});
   for(const sx of [-1.85,1.85])tvOghamPillar(sx,0,R+1.65,0,3.65,{w:.36,mk:'marble',seed:9353+(sx>0?7:2)});
   FURNISH('talovolci_court_calendar',0,py+.02,-3.4,0);
   FURNISH('talovolci_works_scribe_desk',-2.8,py+.02,-.6,PI*.5);
   FURNISH('talovolci_works_scribe_desk',2.8,py+.02,-.6,-PI*.5);
   FURNISH('talovolci_hero_ogham_stele',0,py+.02,2.2,PI);
   tvLamp(0,py+2.2,0,true);
  });
  tvStair(0,R+1.95,0,py,PI,{w:2.6,run:1.1,mk:'ashlar'});
  tvWalkTarget('approach',0,0,R+2.75,{outside:true});
  tvWalkTarget('hall',0,py,-.5,{});
 }
});

/* 4. tv_hospitium_inn: Highland pass hospitium coaching inn, tavern & pack-horse court */
defBuilding({
 key:'tv_hospitium_inn',
 name:'Highland pass hospitium inn and tavern',
 seed:9354,
 variants:2,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.25,
 w:19.2,
 d:17.2,
 h:13.4,
 tags:{types:['inn','tavern'],wealth:'middle',style:TV_STYLES.gaulish,role:'inn',job:'brewing',lit:true},
 build(o){
  const v=(o&&o.v)|0;
  tvBindRec(DEFS.tv_hospitium_inn);
  const py=.50,wh1=4.25,wh2=3.65,totH=wh1+wh2;
  W(0,0,-.55,0,()=>{
   tvPlinth(16.8,13.4,py,{});
   tvHollowBox(16.4,13.0,py,totH,{
    t:.48,mode:v?'izani':'daub',
    front:[
     {x:0,y:py,w:2.15,h:3.35,kind:'door'},
     {x:-4.8,y:py+1.25,w:1.15,h:1.55,kind:'window',glassKind:'lit'},
     {x:4.8,y:py+1.25,w:1.15,h:1.55,kind:'window',glassKind:'lit'},
     {x:-4.8,y:py+wh1+1.0,w:.95,h:1.35,kind:'window',glassKind:'amber'},
     {x:0,y:py+wh1+1.0,w:1.05,h:1.40,kind:'window',glassKind:'amber'},
     {x:4.8,y:py+wh1+1.0,w:.95,h:1.35,kind:'window',glassKind:'amber'}
    ],
    back:[
     {x:-3.8,y:py+1.35,w:.95,h:1.40,kind:'window',glassKind:'amber'},
     {x:3.8,y:py+wh1+1.05,w:.95,h:1.35,kind:'window',glassKind:'amber'}
    ],
    left:[{x:0,y:py+1.35,w:.95,h:1.40,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.35,w:.95,h:1.40,kind:'window',glassKind:'amber'}]
   });
   svWell('oak',2.0,py+wh1-.15,0,11.2,.16,11.6,P('oak'),null,{walk:true});
   svStair(-5.6,-2.8,py,py+wh1,0,{w:1.5,run:2.95,style:'solid',mk:'oak',col:P('oakDark')});
   tvPortal(0,py,6.32,0,2.10,3.35,{style:v?'izani':'gaulish',name:'inn-door'});
   tvPitchedRoof(16.6,13.2,py+totH,3.15,{mk:v?'pantile':'thatch',col:P(v?'pantile':'thatch')});
   tvChimney(-5.8,py+totH,-3.6,1.85,{});
   /* Hanging bronze cauldron tavern sign */
   svNoWalk(()=>{
    beam('iron',[2.1,py+3.75,6.55],[3.3,py+3.75,6.55],.03,P('iron'),true,6);
    sph('bronze',3.1,py+3.35,6.55,.22,P('bronze'),1,10);
   });
   FURNISH('talovolci_court_feasting_board',-2.8,py+.02,0,0);
   FURNISH('talovolci_common_ale_vat',5.2,py+.02,-3.8,0);
   FURNISH('talovolci_common_firedogs',0,py+.02,-4.6,0);
   FURNISH('talovolci_common_bed',3.8,py+wh1+.02,-3.4,0);
   tvLamp(0,py+2.3,0,true);
  });
  tvStair(0,6.85,0,py,PI,{w:2.8,run:1.05});
  tvWalkTarget('approach',0,0,7.75,{outside:true});
  tvWalkTarget('taproom',0,py,-.55,{});
 }
});

/* 5. tv_healer_apotheca: cloud-herb apotheca & surgery infirmary */
defBuilding({
 key:'tv_healer_apotheca',
 name:'Cloud-herb healer apotheca',
 seed:9355,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.15,
 w:14.6,
 d:14.2,
 h:10.4,
 tags:{types:['civic'],wealth:'middle',style:TV_STYLES.izani,role:'hospital',job:'healing',lit:true},
 build(){
  tvBindRec(DEFS.tv_healer_apotheca);
  const py=.48,wh=4.15;
  W(0,0,-.45,0,()=>{
   tvPlinth(12.4,11.4,py,{style:'izani'});
   tvHollowBox(12.0,11.0,py,wh,{
    t:.46,mode:'izani',
    front:[
     {x:0,y:py,w:1.95,h:3.30,kind:'door'},
     {x:-3.6,y:py+1.35,w:1.0,h:1.45,kind:'window',glassKind:'lit'},
     {x:3.6,y:py+1.35,w:1.0,h:1.45,kind:'window',glassKind:'lit'}
    ],
    back:[{x:0,y:py+1.40,w:1.05,h:1.45,kind:'window',glassKind:'lit'}],
    left:[{x:0,y:py+1.40,w:.98,h:1.42,kind:'window',glassKind:'lit'}],
    right:[{x:0,y:py+1.40,w:.98,h:1.42,kind:'window',glassKind:'lit'}]
   });
   tvPortal(0,py,5.32,0,1.92,3.30,{style:'izani',name:'apotheca-door'});
   tvPitchedRoof(12.2,11.2,py+wh,2.75,{mk:'slate',col:P('slate')});
   tvChimney(4.0,py+wh,-3.2,1.65,{style:'izani'});
   FURNISH('talovolci_works_herb_bench',0,py+.02,-3.8,0);
   FURNISH('talovolci_works_sickbed',-3.8,py+.02,-1.6,PI*.5);
   FURNISH('talovolci_works_sickbed',3.8,py+.02,-1.6,-PI*.5);
   FURNISH('talovolci_common_cauldron',0,py+.02,.6,0);
   tvLamp(0,py+2.2,0,true);
  });
  tvStair(0,5.85,0,py,PI,{w:2.5,run:.95,mk:'ashlar'});
  tvWalkTarget('approach',0,0,6.65,{outside:true});
  tvWalkTarget('ward',0,py,-.45,{});
 }
});

/* 6. tv_envoy_mansio: Imperial Emparos & Voth treaty envoy mansio residence */
defBuilding({
 key:'tv_envoy_mansio',
 name:'Treaty envoy Gallo-Izani mansio',
 seed:9356,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.45,
 w:17.8,
 d:16.6,
 h:11.6,
 tags:{types:['civic','dwelling-single'],wealth:'rich',style:TV_STYLES.izani,role:'embassy',lit:true},
 build(){
  tvBindRec(DEFS.tv_envoy_mansio);
  const py=.58,wh=4.45;
  W(0,0,-.55,0,()=>{
   tvPlinth(15.4,12.6,py,{style:'izani'});
   tvHollowBox(15.0,12.2,py,wh,{
    t:.50,mode:'izani',
    front:[
     {x:0,y:py,w:2.15,h:3.50,kind:'door'},
     {x:-4.6,y:py+1.35,w:1.12,h:1.65,kind:'window',glassKind:'lit'},
     {x:4.6,y:py+1.35,w:1.12,h:1.65,kind:'window',glassKind:'lit'}
    ],
    back:[{x:-3.6,y:py+1.40,w:1.05,h:1.55,kind:'window',glassKind:'lit'},{x:3.6,y:py+1.40,w:1.05,h:1.55,kind:'window',glassKind:'lit'}],
    left:[{x:0,y:py+1.40,w:1.05,h:1.55,kind:'window',glassKind:'lit'}],
    right:[{x:0,y:py+1.40,w:1.05,h:1.55,kind:'window',glassKind:'lit'}]
   });
   tvPortal(0,py,5.92,0,2.10,3.50,{style:'izani',name:'mansio-door'});
   tvPitchedRoof(15.2,12.4,py+wh,2.95,{mk:'pantile',col:P('pantile')});
   W(0,0,7.25,0,()=>{
    box('mosaic',0,0,-.45,11.6,py,2.2,P('mosaic'));
    tvIzaniArcade(11.0,py,3.85,3,{});
   });
   tvLeanToRoof(12.0,6.05,7.50,py+4.35,py+3.87,{mk:'pantile',col:P('pantile'),eave:.38});
   FURNISH('talovolci_hero_legion_lararium',0,py+.02,-5.2,0);
   FURNISH('talovolci_court_feasting_board',0,py+.02,-.6,0);
   FURNISH('talovolci_court_rix_seat',-4.4,py+.02,-2.6,PI*.5);
   FURNISH('talovolci_common_bed',5.0,py+.02,-2.4,-PI*.5);
   tvLamp(0,py+2.4,0,true);
  });
  tvStair(0,7.55,0,py,PI,{w:2.8,run:1.15,mk:'ashlar'});
  tvWalkTarget('approach',0,0,8.45,{outside:true});
  tvWalkTarget('reception',0,py,-.55,{});
 }
});

/* 7. tv_aqueduct_fountain: Gallo-Izani 3-arch sandstone nymphaeum & cloud-spring fountain */
defBuilding({
 key:'tv_aqueduct_fountain',
 name:'Gallo-Izani aqueduct spring nymphaeum',
 seed:9357,
 cls:'building',
 cut:false,
 giant:false,
 solidMarker:true,
 vaultH:0,
 w:12.6,
 d:9.8,
 h:7.8,
 tags:{types:['infrastructure','civic'],wealth:null,style:TV_STYLES.izani,role:'fountain',lit:true},
 build(){
  tvBindRec(DEFS.tv_aqueduct_fountain);
  svNoWalk(()=>{
   box('mosaic',0,0,0,11.2,.32,8.4,P('mosaic'));
   /* Rear 3-arch aqueduct backdrop wall */
   W(0,0,-2.6,0,()=>{
    tvIzaniArcade(10.2,.32,5.25,3,{});
    box('ashlar',0,5.57,0,10.8,.68,.88,P('ashlar'));
    box('brickBand',0,6.25,0,11.0,.24,.96,P('brickBand'));
    tvTriskeleBoss(0,5.92,.48,0,.32,{mk:'gold'});
   });
   /* Octagonal marble fountain basin & central spiral spout column */
   cyl('marble',0,.32,.95,2.65,.78,P('marble'),8,2.55,false);
   cyl('ashlar',0,1.02,.95,2.25,.08,0x388492,8,2.25,false);
   cyl('bronze',0,1.02,.95,.28,1.55,P('bronze'),10,.22,false);
   sph('gold',0,2.62,.95,.18,P('gold'),1,10);
  });
  tvLamp(-3.4,3.6,-1.9,false);
  tvLamp(3.4,3.6,-1.9,false);
 }
});
