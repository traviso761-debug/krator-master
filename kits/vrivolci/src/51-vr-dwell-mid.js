/* prefix: vr */
// ================================================================= VRIVOLCI MIDDLE DWELLINGS: DUAL-SCALE STEADINGS & SHOP-HOUSES
// Dual-scale Giant + freedman ablaq terrace houses, Hollow-Way shop-houses, and shared runaway sanctuary courts.

/* 1. vr_dual_terrace_house: Shumari-ablaq & Gaulish murus-cribbed household with paired Giant & freedman portals */
defBuilding({
 key:'vr_dual_terrace_house',
 name:'Dual-scale ablaq and thatch terrace house',
 seed:9521,
 variants:2,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.65,
 w:19.6,
 d:18.6,
 h:14.4,
 tags:{types:['dwelling-multi'],wealth:'middle',style:VR_STYLES.shumariGaul,role:'dwelling',lit:true},
 build(o){
  const v=(o&&o.v)|0;
  vrBindRec(DEFS.vr_dual_terrace_house);
  const py=.74,wh=5.65;
  W(0,0,-.75,0,()=>{
   vrIshigakiPlinth(16.2,13.6,py,{});
   vrHollowBox(15.8,13.2,py,wh,{
    t:.58,mode:v?'dalab-gaul':'ablaq-murus',
    front:[
     {x:-1.6,y:py,w:2.50,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.6,y:py,w:1.34,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-5.4,y:py+2.10,w:1.05,h:1.70,kind:'window',glassKind:'amber'},
     {x:5.6,y:py+1.35,w:.95,h:1.45,kind:'window',glassKind:'amber'}
    ],
    back:[
     {x:-4.2,y:py+2.15,w:1.05,h:1.68,kind:'window',glassKind:'amber'},
     {x:4.2,y:py+2.15,w:1.05,h:1.68,kind:'window',glassKind:'amber'}
    ],
    left:[{x:0,y:py+2.15,w:1.05,h:1.68,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.15,w:1.05,h:1.68,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.6,2.6,py,6.42,{giantName:'terrace-giant-door',humanName:'terrace-freedman-door'});
   vrGaulGableRoof(16.0,13.4,py+wh,3.85,{mk:'thatch',col:v?P('thatchFern'):P('thatch')});
   vrChimney(-5.8,py+wh,-3.6,2.15);
   for(const sx of [-6.2,6.2])vrBreacanBanner(sx,py+wh-.35,6.72,0,.95,2.15,{});
   FURNISH('vrivolci_common_feast_table',0,py+.02,-.6,0);
   FURNISH('vrivolci_common_ablaq_hearth',-4.4,py+.02,-3.8,0);
   FURNISH('vrivolci_poor_giant_bed',-5.4,py+.02,1.2,PI*.5);
   FURNISH('vrivolci_poor_freedman_bunk',5.6,py+.02,-3.2,-PI*.5);
   FURNISH('vrivolci_poor_dual_bench',0,py+.02,1.6,PI);
   vrWarmLamp(0,py+2.8,0,true);
  });
  vrCompoundStair(0,7.55,0,py,PI,{w:3.2});
  vrWalkTarget('approach',0,0,8.55,{outside:true});
  vrWalkTarget('hall',0,py,-.75,{});
 }
});

/* 2. vr_hollow_way_shop_house: Da-Holwey artisan shop-house with breacan awning, dual portals & slate gable */
defBuilding({
 key:'vr_hollow_way_shop_house',
 name:'Hollow-Way dual-scale artisan shop-house',
 seed:9522,
 variants:2,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.55,
 w:17.8,
 d:17.6,
 h:14.2,
 tags:{types:['shop','dwelling-multi'],wealth:'middle',style:VR_STYLES.shumariGaul,role:'commerce',job:'trading',lit:true},
 build(o){
  const v=(o&&o.v)|0;
  vrBindRec(DEFS.vr_hollow_way_shop_house);
  const py=.68,wh=5.55;
  W(0,0,-.65,0,()=>{
   vrIshigakiPlinth(14.8,12.8,py,{});
   vrHollowBox(14.4,12.4,py,wh,{
    t:.56,mode:'ablaq-murus',
    front:[
     {x:-1.5,y:py,w:2.48,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.4,y:py,w:1.32,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-5.0,y:py+1.65,w:1.28,h:1.85,kind:'window',glassKind:'lit'},
     {x:5.1,y:py+1.30,w:1.15,h:1.65,kind:'window',glassKind:'lit'}
    ],
    back:[{x:-3.4,y:py+2.10,w:1.05,h:1.65,kind:'window',glassKind:'amber'},{x:3.4,y:py+2.10,w:1.05,h:1.65,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.10,w:1.05,h:1.65,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.10,w:1.05,h:1.65,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.5,2.4,py,6.02,{giantName:'shop-giant-door',humanName:'shop-freedman-door'});
   vrGaulGableRoof(14.6,12.6,py+wh,3.65,{mk:v?'thatch':'slate',col:P(v?'thatch':'slate')});
   svNoWalk(()=>{
    WX(0,py+4.85,7.05,.25,0,0,()=>box('tartan',0,0,0,13.6,.10,1.75,P('tartan')));
   });
   FURNISH('vrivolci_trade_display',3.2,py+.02,2.2,PI);
   FURNISH('vrivolci_common_feast_table',-2.8,py+.02,-1.2,0);
   FURNISH('vrivolci_poor_giant_bed',-4.6,py+.02,-3.0,PI*.5);
   FURNISH('vrivolci_poor_freedman_bunk',5.0,py+.02,-3.0,-PI*.5);
   vrWarmLamp(0,py+2.6,0,true);
  });
  vrCompoundStair(0,7.15,0,py,PI,{w:3.1});
  vrWalkTarget('approach',0,0,8.15,{outside:true});
  vrWalkTarget('shop',0,py,-.65,{});
 }
});

/* 3. vr_freedman_court: shared Giant & runaway freedman courtyard compound with central warm hearth-brazier */
defBuilding({
 key:'vr_freedman_court',
 name:'Shared Giant and freedman sanctuary court',
 seed:9523,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.50,
 w:21.4,
 d:20.6,
 h:13.8,
 tags:{types:['dwelling-multi'],wealth:'middle',style:VR_STYLES.dalabGaul,role:'dwelling',lit:true},
 build(){
  vrBindRec(DEFS.vr_freedman_court);
  const py=.66,wh=5.50;
  box('paving',0,0,0,18.8,py*.45,18.2,P('paving'));
  W(0,0,-3.4,0,()=>{
   vrIshigakiPlinth(18.0,10.2,py,{});
   vrHollowBox(17.6,9.8,py,wh,{
    t:.58,mode:'dalab-gaul',
    front:[
     {x:-1.8,y:py,w:2.50,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.6,y:py,w:1.34,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-6.0,y:py+2.05,w:1.05,h:1.65,kind:'window',glassKind:'amber'},
     {x:6.2,y:py+1.35,w:.95,h:1.45,kind:'window',glassKind:'amber'}
    ],
    back:[{x:-4.6,y:py+2.10,w:1.05,h:1.65,kind:'window',glassKind:'amber'},{x:4.6,y:py+2.10,w:1.05,h:1.65,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.10,w:1.0,h:1.60,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.10,w:1.0,h:1.60,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.8,2.6,py,4.72,{giantName:'court-giant-door',humanName:'court-freedman-door'});
   vrGaulGableRoof(17.8,10.0,py+wh,3.65,{mk:'thatch',col:P('thatchFern')});
   FURNISH('vrivolci_common_feast_table',-2.2,py+.02,0,0);
   FURNISH('vrivolci_poor_giant_bed',-6.2,py+.02,-1.6,PI*.5);
   FURNISH('vrivolci_poor_freedman_bunk',6.4,py+.02,-1.8,-PI*.5);
   FURNISH('vrivolci_common_ablaq_hearth',2.6,py+.02,-2.2,0);
   vrWarmLamp(0,py+2.6,0,true);
  });
  /* Low front murus-cribbed basalt court walls + warm courtyard tripod brazier */
  W(-6.2,0,8.2,0,()=>vrHybridWall(5.6,0,2.55,[],{t:.62,mode:'ablaq-murus'}));
  W(6.2,0,8.2,0,()=>vrHybridWall(5.6,0,2.55,[],{t:.62,mode:'ablaq-murus'}));
  for(const sx of [-2.8,2.8])vrOghamFolkStele(sx,0,8.2,0,3.45,{w:.42,seed:9523+(sx>0?6:2)});
  FURNISH('vrivolci_common_fire_brazier',0,py*.45+.02,4.4,0);
  vrWarmLamp(0,2.2,4.4,false);
  vrCompoundStair(0,2.65,py*.45,py,PI,{w:3.2});
  vrWalkTarget('approach',0,0,9.45,{outside:true});
  vrWalkTarget('hall',0,py,-3.4,{});
 }
});
