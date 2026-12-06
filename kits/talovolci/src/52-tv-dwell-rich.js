/* prefix: tv */
// ================================================================= TALOVOLCI RICH DWELLINGS: GALLO-IZANI VILLAS & RIX HALLS
// Legion-veteran peristyle villa, urban Gallo-Izani rix townhouse, and murus-ringed chieftain dun-hall.

/* 1. tv_veteran_villa: Gallo-Izani Legion-veteran peristyle villa with arched front colonnade, mosaic court & pantile wings */
defBuilding({
 key:'tv_veteran_villa',
 name:'Legion-veteran Gallo-Izani villa',
 seed:9331,
 variants:2,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.75,
 w:22.4,
 d:21.6,
 h:12.4,
 tags:{types:['dwelling-single'],wealth:'rich',style:TV_STYLES.izani,role:'dwelling',lit:true},
 build(o){
  const v=(o&&o.v)|0;
  tvBindRec(DEFS.tv_veteran_villa);
  const py=.68,wh=4.75;
  /* Mosaic-paved front peristyle terrace */
  box('mosaic',0,0,4.8,19.6,py,6.6,P('mosaic'));
  tvFloorSpiral(0,py+.01,5.2,1.95,{mk:'gold'});
  /* Main tablinum / triclinium stone hall (-Z) */
  W(0,0,-2.8,0,()=>{
   tvPlinth(19.6,12.2,py,{style:'izani'});
   tvHollowBox(19.2,11.8,py,wh,{
    t:.52,mode:'izani',
    front:[
     {x:0,y:py,w:2.35,h:3.65,kind:'door'},
     {x:-5.6,y:py+1.35,w:1.22,h:1.78,kind:'window',glassKind:'lit'},
     {x:5.6,y:py+1.35,w:1.22,h:1.78,kind:'window',glassKind:'lit'}
    ],
    back:[
     {x:-4.8,y:py+1.45,w:1.15,h:1.68,kind:'window',glassKind:'lit'},
     {x:0,y:py+1.55,w:1.35,h:1.80,kind:'window',glassKind:'lit'},
     {x:4.8,y:py+1.45,w:1.15,h:1.68,kind:'window',glassKind:'lit'}
    ],
    left:[{x:0,y:py+1.45,w:1.18,h:1.68,kind:'window',glassKind:'lit'}],
    right:[{x:0,y:py+1.45,w:1.18,h:1.68,kind:'window',glassKind:'lit'}]
   });
   tvPortal(0,py,5.72,0,2.28,3.65,{style:'izani',name:'villa-tablinum-door'});
   tvPitchedRoof(19.4,12.0,py+wh,3.25,{mk:v?'slate':'pantile',col:P(v?'slate':'pantile')});
   tvChimney(-6.8,py+wh,-3.2,1.85,{style:'izani'});
   FURNISH('talovolci_hero_legion_lararium',0,py+.02,-5.1,0);
   FURNISH('talovolci_court_feasting_board',0,py+.02,-.2,0);
   FURNISH('talovolci_court_rix_seat',-4.2,py+.02,-3.2,0);
   FURNISH('talovolci_common_bed',6.4,py+.02,-2.2,-PI*.5);
   FURNISH('talovolci_court_hanging',-6.4,py+.02,-5.3,0);
   tvLamp(0,py+2.6,0,true);
  });
  /* Five-bay Gallo-Izani arched front portico along z = +7.8 with continuous pantile lean-to roof from main hall wall (z=3.1) */
  W(0,0,7.8,0,()=>{
   tvIzaniArcade(18.8,py,4.15,5,{});
   for(const sx of [-5.6,5.6])tvTartanBanner(sx,py+3.85,.32,0,.88,2.05,{});
  });
  tvLeanToRoof(19.8,3.05,8.06,py+4.70,py+4.17,{mk:'pantile',col:P('pantile'),eave:.42});
  tvStair(0,9.15,0,py,PI,{w:3.2,run:1.35,mk:'ashlar'});
  tvWalkTarget('approach',0,0,10.05,{outside:true});
  tvWalkTarget('tablinum',0,py,-2.8,{});
 }
});

/* 2. tv_rix_townhouse: two-storey urban Gallo-Izani rix domus with pedimented triskele portico & slate/pantile roof */
defBuilding({
 key:'tv_rix_townhouse',
 name:'Urban Gallo-Izani rix townhouse',
 seed:9332,
 variants:2,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.45,
 w:18.2,
 d:17.8,
 h:14.6,
 tags:{types:['dwelling-single'],wealth:'rich',style:TV_STYLES.izani,role:'dwelling',lit:true},
 build(o){
  const v=(o&&o.v)|0;
  tvBindRec(DEFS.tv_rix_townhouse);
  const py=.64,wh1=4.45,wh2=3.85,totH=wh1+wh2;
  W(0,0,-.6,0,()=>{
   tvPlinth(15.8,13.6,py,{style:'izani'});
   tvHollowBox(15.4,13.2,py,totH,{
    t:.50,mode:'izani',
    front:[
     {x:0,y:py,w:2.25,h:3.55,kind:'door'},
     {x:-4.6,y:py+1.35,w:1.12,h:1.65,kind:'window',glassKind:'lit'},
     {x:4.6,y:py+1.35,w:1.12,h:1.65,kind:'window',glassKind:'lit'},
     {x:-4.6,y:py+wh1+1.05,w:1.05,h:1.50,kind:'window',glassKind:'lit'},
     {x:0,y:py+wh1+1.05,w:1.20,h:1.58,kind:'window',glassKind:'lit'},
     {x:4.6,y:py+wh1+1.05,w:1.05,h:1.50,kind:'window',glassKind:'lit'}
    ],
    back:[
     {x:-3.8,y:py+1.40,w:1.05,h:1.55,kind:'window',glassKind:'lit'},
     {x:3.8,y:py+wh1+1.05,w:1.05,h:1.45,kind:'window',glassKind:'lit'}
    ],
    left:[{x:0,y:py+1.40,w:1.05,h:1.55,kind:'window',glassKind:'lit'}],
    right:[{x:0,y:py+1.40,w:1.05,h:1.55,kind:'window',glassKind:'lit'}]
   });
   svWell('oak',1.8,py+wh1-.16,0,10.6,.18,11.8,P('oak'),null,{walk:true});
   svStair(-5.2,-2.6,py,py+wh1,0,{w:1.55,run:3.1,style:'solid',mk:'ashlar',col:P('ashlar')});
   tvPortal(0,py,6.42,0,2.18,3.55,{style:'izani',name:'rix-domus-door'});
   tvPitchedRoof(15.6,13.4,py+totH,2.95,{mk:v?'slate':'pantile',col:P(v?'slate':'pantile')});
   tvChimney(-5.6,py+totH,-3.4,1.75,{style:'izani'});
   /* Projecting marble-columned triskele pediment porch */
   W(0,0,7.55,0,()=>{
    svNoWalk(()=>box('mosaic',0,0,-.4,5.4,py,2.2,P('mosaic')));
    for(const sx of [-2.1,2.1]){
     svNoWalk(()=>{
      box('ashlar',sx,py,0,.48,.32,.48,P('ashlarShade'));
      cyl('marble',sx,py+.32,0,.22,3.45,P('marble'),14,.19,false);
      box('chiselled',sx,py+3.77,0,.52,.26,.52,P('marble'));
     });
    }
    tvPitchedRoof(5.0,2.4,py+4.03,1.25,{mk:'pantile',col:P('pantile')});
   });
   FURNISH('talovolci_court_rix_seat',0,py+.02,-4.6,0);
   FURNISH('talovolci_court_feasting_board',0,py+.02,-.6,0);
   FURNISH('talovolci_hero_legion_lararium',5.4,py+.02,-5.6,0);
   FURNISH('talovolci_common_bed',3.4,py+wh1+.02,-3.2,0);
   tvLamp(0,py+2.6,0,true);
  });
  tvStair(0,8.05,0,py,PI,{w:2.8,run:1.2,mk:'ashlar'});
  tvWalkTarget('approach',0,0,8.85,{outside:true});
  tvWalkTarget('atrium',0,py,-.6,{});
 }
});

/* 3. tv_chieftain_dun_hall: monumental 16 m murus-gallicus & oak chieftain round-hall crowned by gold triskele */
defBuilding({
 key:'tv_chieftain_dun_hall',
 name:'Highland chieftain murus round-hall',
 seed:9333,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.85,
 w:21.6,
 d:22.8,
 h:14.8,
 tags:{types:['dwelling-single','civic'],wealth:'rich',style:TV_STYLES.murus,role:'dwelling',lit:true},
 build(){
  tvBindRec(DEFS.tv_chieftain_dun_hall);
  const py=.72,wh=4.85,R=8.15;
  W(0,0,-.65,0,()=>{
   tvRoundPlinth(R,py,{});
   tvHollowRound(R,py,wh,{mode:'murus',t:.64,doorW:2.45,doorH:3.75,winFacets:[2,5,8,11,14],doorName:'dun-hall-door'});
   tvConicalRoof(R,py+wh,6.85,{mk:'thatch',col:P('thatch'),plinthY:py,porchW:3.85,porchD:1.95,finialMk:'gold'});
   for(const sx of [-2.15,2.15]){
    tvOghamPillar(sx,0,R+2.05,0,3.95,{w:.40,mk:'granite',seed:9333+(sx>0?13:6)});
   }
   for(const a of [-.48,.48,-1.25,1.25]){
    tvTartanBanner(Math.sin(a)*(R+.16),py+wh-.25,Math.cos(a)*(R+.16),a,.95,2.15,{});
   }
   FURNISH('talovolci_court_rix_seat',0,py+.02,-5.4,0);
   FURNISH('talovolci_court_feasting_board',0,py+.02,-1.2,0);
   FURNISH('talovolci_common_cauldron',0,py+.02,2.4,0);
   FURNISH('talovolci_court_figure',-5.2,py+.02,-2.2,PI*.4);
   FURNISH('talovolci_court_calendar',5.2,py+.02,-2.2,-PI*.4);
   FURNISH('talovolci_court_shields',0,py+.02,-7.2,0);
   tvLamp(0,py+2.6,0,true);
  });
  tvStair(0,R+2.35,0,py,PI,{w:3.2,run:1.35});
  tvWalkTarget('approach',0,0,R+3.15,{outside:true});
  tvWalkTarget('dun-hall',0,py,-.65,{});
 }
});
