/* prefix: tv */
// ================================================================= TALOVOLCI MIDDLE DWELLINGS: CLAN STEADINGS & GODSTEP COURTS
// Broad Clan Giant roundhouses, Godstep (Godostepos) basalt courtyard houses, street shop-houses, and auxiliary rowhouses.

/* 1. tv_clan_roundhouse: large 13 m clan sept roundhouse with tartan banners, Ogham porch steles & central cauldron hearth */
defBuilding({
 key:'tv_clan_roundhouse',
 name:'Clan sept great roundhouse',
 seed:9321,
 variants:2,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.35,
 w:16.8,
 d:18.2,
 h:12.6,
 tags:{types:['dwelling-single'],wealth:'middle',style:TV_STYLES.gaulish,role:'dwelling',lit:true},
 build(o){
  const v=(o&&o.v)|0;
  tvBindRec(DEFS.tv_clan_roundhouse);
  const py=.52,wh=4.35,R=6.35;
  W(0,0,-.65,0,()=>{
   tvRoundPlinth(R,py,{});
   tvHollowRound(R,py,wh,{mode:v?'murus':'daub',doorW:2.05,doorH:3.35,doorName:'clan-round-door'});
   tvConicalRoof(R,py+wh,5.25,{mk:'thatch',col:v?P('thatch'):P('thatchMoss'),plinthY:py,porchW:3.25,porchD:1.65});
   for(const sx of [-1.75,1.75]){
    tvOghamPillar(sx,0,R+1.65,0,3.55,{w:.34,mk:'granite',seed:9321+(sx>0?9:2)});
   }
   for(const a of [-.52,.52]){
    tvTartanBanner(Math.sin(a)*(R+.12),py+wh-.25,Math.cos(a)*(R+.12),a,.86,1.85,{});
   }
   FURNISH('talovolci_common_cauldron',0,py+.02,0,0);
   FURNISH('talovolci_common_low_table',0,py+.02,2.1,0);
   FURNISH('talovolci_poor_hearth_bench',0,py+.02,-2.6,0);
   FURNISH('talovolci_common_bed',-3.6,py+.02,-1.6,PI*.5);
   FURNISH('talovolci_poor_loom',3.6,py+.02,-1.4,-PI*.5);
   FURNISH('talovolci_common_chest',3.4,py+.02,1.8,-PI*.5);
   tvLamp(0,py+1.8,0,true);
  });
  tvStair(0,R+1.95,0,py,PI,{w:2.6,run:1.05});
  tvWalkTarget('approach',0,0,R+2.65,{outside:true});
  tvWalkTarget('hall',0,py,-.65,{});
 }
});

/* 2. tv_godstep_courtyard: Godostepos vesicular-basalt & murus-gallicus L-wing steading around a flagged courtyard */
defBuilding({
 key:'tv_godstep_courtyard',
 name:'Godstep basalt courtyard steading',
 seed:9322,
 variants:2,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.20,
 w:18.4,
 d:18.8,
 h:10.8,
 tags:{types:['dwelling-multi'],wealth:'middle',style:TV_STYLES.murus,role:'dwelling',lit:true},
 build(o){
  const v=(o&&o.v)|0;
  tvBindRec(DEFS.tv_godstep_courtyard);
  const py=.48,wh=4.20;
  /* Paved courtyard apron */
  box('paving',0,0,0,16.4,py*.45,16.6,P('paving'));
  /* Rear main hall (-Z) */
  W(0,0,-3.6,0,()=>{
   tvPlinth(15.6,8.2,py,{mk:'basalt'});
   tvHollowBox(15.2,7.8,py,wh,{
    t:.52,mode:v?'murus':'basalt',
    front:[
     {x:0,y:py,w:2.0,h:3.30,kind:'door'},
     {x:-4.4,y:py+1.35,w:.96,h:1.42,kind:'window',glassKind:'amber'},
     {x:4.4,y:py+1.35,w:.96,h:1.42,kind:'window',glassKind:'amber'}
    ],
    back:[
     {x:-3.8,y:py+1.40,w:.92,h:1.36,kind:'window',glassKind:'amber'},
     {x:3.8,y:py+1.40,w:.92,h:1.36,kind:'window',glassKind:'amber'}
    ],
    left:[{x:0,y:py+1.40,w:.92,h:1.36,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.40,w:.92,h:1.36,kind:'window',glassKind:'amber'}]
   });
   tvPortal(0,py,3.72,0,1.95,3.30,{name:'godstep-hall-door'});
   tvPitchedRoof(15.4,8.0,py+wh,3.15,{mk:'slate',col:P('slate')});
   tvChimney(-5.2,py+wh,-1.8,1.80,{});
   FURNISH('talovolci_common_firedogs',0,py+.02,-2.2,0);
   FURNISH('talovolci_common_low_table',-3.4,py+.02,0,0);
   FURNISH('talovolci_common_bed',4.6,py+.02,-.8,-PI*.5);
   FURNISH('talovolci_common_shelf',-6.4,py+.02,0,PI*.5);
   tvLamp(0,py+2.1,0,true);
  });
  /* Front murus gallicus low enclosure wall with open Giant gateway */
  W(-5.2,0,7.4,0,()=>tvWall(5.2,0,2.35,[],{t:.58,mode:'murus'}));
  W(5.2,0,7.4,0,()=>tvWall(5.2,0,2.35,[],{t:.58,mode:'murus'}));
  for(const sx of [-2.4,2.4])tvOghamPillar(sx,0,7.4,0,3.25,{w:.36,mk:'granite',seed:9322+(sx>0?4:1)});
  tvFloorSpiral(0,py*.45+.01,3.2,1.85,{mk:'bronze'});
  tvStair(0,0.95,py*.45,py,PI,{w:2.5,run:.85});
  tvWalkTarget('approach',0,0,8.65,{outside:true});
  tvWalkTarget('hall',0,py,-3.6,{});
 }
});

/* 3. tv_artisan_shop_house: Gallo-Gaulish street shop-house with arched ground arcade, tartan awning & upper living hall */
defBuilding({
 key:'tv_artisan_shop_house',
 name:'Magos street artisan shop-house',
 seed:9323,
 variants:2,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.15,
 w:13.6,
 d:15.6,
 h:12.8,
 tags:{types:['shop','dwelling-single'],wealth:'middle',style:TV_STYLES.izani,role:'commerce',job:'trading',lit:true},
 build(o){
  const v=(o&&o.v)|0;
  tvBindRec(DEFS.tv_artisan_shop_house);
  const py=.48,wh1=4.15,wh2=3.65,totH=wh1+wh2;
  W(0,0,-.6,0,()=>{
   tvPlinth(11.6,12.2,py,{style:'izani'});
   tvHollowBox(11.2,11.8,py,totH,{
    t:.46,mode:v?'daub':'izani',
    front:[
     {x:0,y:py,w:2.05,h:3.30,kind:'door'},
     {x:-3.3,y:py+1.10,w:1.25,h:1.65,kind:'window',glassKind:'lit'},
     {x:3.3,y:py+1.10,w:1.25,h:1.65,kind:'window',glassKind:'lit'},
     {x:-3.1,y:py+wh1+1.0,w:.92,h:1.35,kind:'window',glassKind:'amber'},
     {x:0,y:py+wh1+1.0,w:.98,h:1.40,kind:'window',glassKind:'amber'},
     {x:3.1,y:py+wh1+1.0,w:.92,h:1.35,kind:'window',glassKind:'amber'}
    ],
    back:[
     {x:-2.6,y:py+1.35,w:.90,h:1.35,kind:'window',glassKind:'amber'},
     {x:2.6,y:py+wh1+1.05,w:.90,h:1.35,kind:'window',glassKind:'amber'}
    ],
    left:[{x:0,y:py+1.35,w:.90,h:1.35,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.35,w:.90,h:1.35,kind:'window',glassKind:'amber'}]
   });
   svWell('oak',1.5,py+wh1-.14,0,7.2,.16,10.6,P('oak'),null,{walk:true});
   svStair(-3.8,-2.2,py,py+wh1,0,{w:1.45,run:2.85,style:'solid',mk:'oak',col:P('oakDark')});
   tvPortal(0,py,5.72,0,1.98,3.30,{style:'izani',name:'shop-door'});
   tvPitchedRoof(11.4,12.0,py+totH,2.65,{mk:'pantile',col:P('pantile')});
   /* Sloped tartan street awning over shop windows (anchored flush to front wall z=5.90, sloping down to z=7.30) */
   tvLeanToRoof(10.6,5.86,7.25,py+3.82,py+3.28,{mk:'tartan',col:P('tartan'),th:.08,eave:.15});
   FURNISH('talovolci_trade_display',2.8,py+.02,2.2,PI);
   FURNISH('talovolci_common_shelf',4.6,py+.02,-1.5,-PI*.5);
   FURNISH('talovolci_common_ale_vat',-3.6,py+.02,-3.2,0);
   FURNISH('talovolci_common_bed',2.4,py+wh1+.02,-2.6,0);
   tvLamp(0,py+2.2,1.2,true);
  });
  tvStair(0,6.25,0,py,PI,{w:2.5,run:.95,mk:'ashlar'});
  tvWalkTarget('approach',0,0,7.05,{outside:true});
  tvWalkTarget('shop',0,py,-.6,{});
 }
});

/* 4. tv_veteran_rowhouse: twin-door auxiliary veteran double townhouse in opus-vittatum brick-band & slate */
defBuilding({
 key:'tv_veteran_rowhouse',
 name:'Auxiliary veteran twin rowhouse',
 seed:9324,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.15,
 w:17.6,
 d:13.8,
 h:10.6,
 tags:{types:['dwelling-multi'],wealth:'middle',style:TV_STYLES.izani,role:'dwelling',lit:true},
 build(){
  tvBindRec(DEFS.tv_veteran_rowhouse);
  const py=.50,wh=4.15;
  W(0,0,-.45,0,()=>{
   tvPlinth(15.8,11.0,py,{style:'izani'});
   tvHollowBox(15.4,10.6,py,wh,{
    t:.46,mode:'izani',
    front:[
     {x:-3.8,y:py,w:1.86,h:3.25,kind:'door'},
     {x:3.8,y:py,w:1.86,h:3.25,kind:'door'},
     {x:-6.1,y:py+1.35,w:.88,h:1.40,kind:'window',glassKind:'amber'},
     {x:0,y:py+1.35,w:1.05,h:1.45,kind:'window',glassKind:'lit'},
     {x:6.1,y:py+1.35,w:.88,h:1.40,kind:'window',glassKind:'amber'}
    ],
    back:[
     {x:-3.8,y:py+1.35,w:.92,h:1.38,kind:'window',glassKind:'amber'},
     {x:3.8,y:py+1.35,w:.92,h:1.38,kind:'window',glassKind:'amber'}
    ],
    left:[{x:0,y:py+1.35,w:.90,h:1.38,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.35,w:.90,h:1.38,kind:'window',glassKind:'amber'}]
   });
   /* Party wall with internal arched pass-through */
   W(0,0,0,PI*.5,()=>tvWall(9.6,py,wh,[{x:0,y:py,w:1.75,h:3.15,kind:'door'}],{t:.36,mode:'izani'}));
   tvPortal(-3.8,py,5.12,0,1.84,3.25,{style:'izani',name:'row-west-door'});
   tvPortal(3.8,py,5.12,0,1.84,3.25,{style:'izani',name:'row-east-door'});
   tvPitchedRoof(15.6,10.8,py+wh,2.85,{mk:'slate',col:P('slate')});
   tvChimney(-4.2,py+wh,-2.2,1.65,{style:'izani'});
   tvChimney(4.2,py+wh,-2.2,1.65,{style:'izani'});
   FURNISH('talovolci_common_bed',-5.6,py+.02,-2.2,PI*.5);
   FURNISH('talovolci_common_low_table',-3.4,py+.02,1.0,0);
   FURNISH('talovolci_common_bed',5.6,py+.02,-2.2,-PI*.5);
   FURNISH('talovolci_court_shields',3.8,py+.02,-4.7,0);
   tvLamp(-3.8,py+2.1,0,true);
   tvLamp(3.8,py+2.1,0,true);
  });
  tvStair(-3.8,5.65,0,py,PI,{w:2.3,run:.92,mk:'ashlar'});
  tvStair(3.8,5.65,0,py,PI,{w:2.3,run:.92,mk:'ashlar'});
  tvWalkTarget('approach',-3.8,0,6.35,{outside:true});
  tvWalkTarget('west-unit',-3.8,py,-.45,{});
  tvWalkTarget('east-unit',3.8,py,-.45,{});
 }
});
