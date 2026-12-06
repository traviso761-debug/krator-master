/* prefix: vr */
// ================================================================= VRIVOLCI TOWN TRADES & RILLE-QUAY
// Caravan-truce market hall, grain-spirit & ale brewhouse, basalt-oven bakehouse, rille-smoke butcher, cork-bark tannery,
// and Clodosriba rille-barge quay & fish-trap shed.

/* 1. vr_truce_bazaar_hall: Da-Talwal dual-scale market hall with breacan awnings & ablaq piers */
defBuilding({
 key:'vr_truce_bazaar_hall',
 name:'Tallwalls dual-scale market and breacan bazaar',
 seed:9581,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.75,
 w:22.4,
 d:18.4,
 h:14.8,
 tags:{types:['market','shop'],wealth:'middle',style:VR_STYLES.shumariGaul,role:'market',job:'trading',lit:true},
 build(){
  vrBindRec(DEFS.vr_truce_bazaar_hall);
  const py=.72,wh=5.75;
  W(0,0,-.7,0,()=>{
   vrIshigakiPlinth(19.4,13.6,py,{});
   vrHollowBox(19.0,13.2,py,wh,{
    t:.58,mode:'ablaq-murus',
    front:[
     {x:-1.8,y:py,w:2.58,h:4.55,kind:'door'},
     {x:2.7,y:py,w:1.35,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-6.4,y:py+1.85,w:1.30,h:1.85,kind:'window',glassKind:'lit'},
     {x:6.4,y:py+1.85,w:1.30,h:1.85,kind:'window',glassKind:'lit'}
    ],
    back:[{x:-5.0,y:py+2.10,w:1.15,h:1.70,kind:'window',glassKind:'lit'},{x:5.0,y:py+2.10,w:1.15,h:1.70,kind:'window',glassKind:'lit'}],
    left:[{x:0,y:py+2.10,w:1.15,h:1.70,kind:'window',glassKind:'lit'}],
    right:[{x:0,y:py+2.10,w:1.15,h:1.70,kind:'window',glassKind:'lit'}]
   });
   vrDualPortal(-1.8,2.7,py,6.42,{giantW:2.52,giantH:4.55,giantName:'bazaar-giant-door',humanName:'bazaar-freedman-door'});
   vrGaulGableRoof(19.2,13.4,py+wh,3.95,{mk:'thatch',col:P('thatchFern')});
   vrLeanToRoof(18.2,6.52,8.35,py+5.12,py+4.48,{mk:'tartan',col:P('tartan'),th:.10,eave:.18});
   FURNISH('vrivolci_trade_stall',-5.6,py+.02,-2.4,0);
   FURNISH('vrivolci_trade_display',5.6,py+.02,-2.4,0);
   FURNISH('vrivolci_works_weigh_scale',0,py+.02,-3.8,0);
   FURNISH('vrivolci_trade_barrel',-7.0,py+.02,2.4,PI*.5);
   vrWarmLamp(0,py+2.8,0,true);
  });
  vrCompoundStair(0,7.55,0,py,PI,{w:3.4});
  vrWalkTarget('approach',0,0,8.55,{outside:true});
  vrWalkTarget('bazaar',0,py,-.7,{});
 }
});

/* 2. vr_brewhouse_still: terrace millet/rice ale & copper-still brewhouse drum */
defBuilding({
 key:'vr_brewhouse_still',
 name:'Terrace ale and copper-still brewhouse drum',
 seed:9582,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.45,
 w:18.2,
 d:19.2,
 h:14.4,
 tags:{types:['industry','tavern'],wealth:'middle',style:VR_STYLES.dalabGaul,role:'brewery',job:'brewing',lit:true},
 build(){
  vrBindRec(DEFS.vr_brewhouse_still);
  const py=.66,wh=5.45,R=6.35;
  W(0,0,-.65,0,()=>{
   vrDrumPlinth(R,py);
   vrHollowDrum(R,py,wh,{mode:'ablaq-murus',dualScale:true,doorW:2.45,doorH:VR_GIANT_DOOR,doorName:'brewhouse'});
   vrConicalGaulRoof(R,py+wh,5.05,{mk:'thatch',col:P('thatch'),plinthY:py});
   FURNISH('vrivolci_trade_still',-2.8,py+.02,-1.8,0);
   FURNISH('vrivolci_trade_vat',2.8,py+.02,-1.8,0);
   FURNISH('vrivolci_common_ablaq_hearth',0,py+.02,0,0);
   FURNISH('vrivolci_trade_barrel',0,py+.02,-4.0,0);
   vrWarmLamp(0,py+2.6,0,true);
  });
  vrCompoundStair(0,R+2.20,0,py,PI,{w:3.1});
  vrWalkTarget('approach',0,0,R+3.10,{outside:true});
  vrWalkTarget('brewhouse',0,py,-.65,{});
 }
});

/* 3. vr_bakery: battered basalt-and-clay dual-scale communal bakehouse */
defBuilding({
 key:'vr_bakery',
 name:'Battered-basalt communal terrace bakehouse',
 seed:9583,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.35,
 w:16.4,
 d:16.6,
 h:13.4,
 tags:{types:['shop','industry'],wealth:'middle',style:VR_STYLES.shumariGaul,role:'bakery',job:'baking',lit:true},
 build(){
  vrBindRec(DEFS.vr_bakery);
  const py=.60,wh=5.35;
  W(0,0,-.55,0,()=>{
   vrIshigakiPlinth(13.2,11.8,py,{});
   vrHollowBox(12.8,11.4,py,wh,{
    t:.56,mode:'ablaq-murus',
    front:[
     {x:-1.3,y:py,w:2.45,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.4,y:py,w:1.30,h:VR_HUMAN_DOOR,kind:'door'}
    ],
    back:[{x:0,y:py+2.10,w:1.05,h:1.60,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.10,w:1.0,h:1.60,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.10,w:1.0,h:1.60,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.3,2.4,py,5.52,{giantName:'bakery-giant-door',humanName:'bakery-freedman-door'});
   vrGaulGableRoof(13.0,11.6,py+wh,3.45,{mk:'slate',col:P('slate')});
   vrChimney(-4.0,py+wh,-3.4,2.45);
   FURNISH('vrivolci_works_bread_oven',-3.6,py+.02,-3.2,0);
   FURNISH('vrivolci_common_feast_table',1.8,py+.02,-.6,0);
   FURNISH('vrivolci_trade_bin',4.2,py+.02,-3.0,-PI*.5);
   FURNISH('vrivolci_poor_dual_bench',0,py+.02,1.8,PI);
   vrWarmLamp(0,py+2.5,0,true);
  });
  vrCompoundStair(0,6.65,0,py,PI,{w:3.1});
  vrWalkTarget('approach',0,0,7.65,{outside:true});
  vrWalkTarget('bakery',0,py,-.55,{});
 }
});

/* 4. vr_butcher_smokehouse: Giant cedar butcher hall & basalt smoke-curing cone */
defBuilding({
 key:'vr_butcher_smokehouse',
 name:'Giant butcher hall and basalt smokehouse',
 seed:9584,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.35,
 w:18.4,
 d:15.8,
 h:13.2,
 tags:{types:['shop','industry'],wealth:'middle',style:VR_STYLES.dalabGaul,role:'butcher',job:'butchery',lit:true},
 build(){
  vrBindRec(DEFS.vr_butcher_smokehouse);
  const py=.60,wh=5.35;
  W(-2.2,0,-.5,0,()=>{
   vrIshigakiPlinth(12.2,11.2,py,{});
   vrHollowBox(11.8,10.8,py,wh,{
    t:.56,mode:'dalab-gaul',
    front:[
     {x:-1.2,y:py,w:2.45,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.3,y:py,w:1.30,h:VR_HUMAN_DOOR,kind:'door'}
    ],
    back:[{x:0,y:py+2.10,w:1.0,h:1.60,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.10,w:1.0,h:1.60,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.10,w:1.0,h:1.60,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.2,2.3,py,5.22,{giantName:'butcher-giant-door',humanName:'butcher-freedman-door'});
   vrGaulGableRoof(12.0,11.0,py+wh,3.45,{mk:'thatch',col:P('thatch')});
   FURNISH('vrivolci_works_butcher_block',0,py+.02,-1.2,0);
   FURNISH('vrivolci_works_meat_rack',-3.8,py+.02,-2.4,PI*.5);
   FURNISH('vrivolci_trade_larder',3.8,py+.02,-2.4,-PI*.5);
   FURNISH('vrivolci_trade_barrel',3.6,py+.02,1.8,-PI*.5);
   vrWarmLamp(0,py+2.5,0,true);
  });
  svNoWalk(()=>{
   cyl('basalt',6.0,0,-.5,2.25,3.65,P('basalt'),12,2.10,false);
   cone('slate',6.0,3.65,-.5,2.45,2.55,P('slate'),12);
   if(typeof SMOKES!=='undefined'){
    const sp=new THREE.Vector3(6.0,6.25,-.5).applyMatrix4(CM);
    SMOKES.push({x:sp.x,y:sp.y,z:sp.z,s:.68});
   }
  });
  vrCompoundStair(-2.2,6.35,0,py,PI,{w:3.0});
  vrWalkTarget('approach',-2.2,0,7.35,{outside:true});
  vrWalkTarget('butcher',-2.2,py,-.5,{});
 }
});

/* 5. vr_tannery: sprawl-oak bark & millipede-chitin harness tannery */
defBuilding({
 key:'vr_tannery',
 name:'Sprawl-oak bark and chitin-harness tannery',
 seed:9585,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.30,
 w:18.6,
 d:15.4,
 h:13.0,
 tags:{types:['industry'],wealth:'poor',style:VR_STYLES.dalabGaul,role:'tannery',job:'tanning',lit:true},
 build(){
  vrBindRec(DEFS.vr_tannery);
  const py=.58,wh=5.30;
  W(-2.4,0,-.5,0,()=>{
   vrIshigakiPlinth(11.8,11.0,py,{});
   vrHollowBox(11.4,10.6,py,wh,{
    t:.56,mode:'basalt-cork',
    front:[
     {x:-1.2,y:py,w:2.45,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.2,y:py,w:1.28,h:VR_HUMAN_DOOR,kind:'door'}
    ],
    back:[{x:0,y:py+2.05,w:1.0,h:1.55,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.05,w:.98,h:1.55,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.05,w:.98,h:1.55,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.2,2.2,py,5.12,{giantName:'tannery-giant-door',humanName:'tannery-freedman-door'});
   vrGaulGableRoof(11.6,10.8,py+wh,3.35,{mk:'thatch',col:P('thatchFern')});
   FURNISH('vrivolci_trade_vat',-3.2,py+.02,-2.2,0);
   FURNISH('vrivolci_trade_press',3.0,py+.02,-2.2,0);
   FURNISH('vrivolci_hero_millipede_tack',0,py+.02,-4.4,0);
   FURNISH('vrivolci_poor_dual_bench',0,py+.02,1.6,PI);
   vrWarmLamp(0,py+2.4,0,true);
  });
  svNoWalk(()=>{
   box('paving',5.8,0,-.5,4.4,.28,9.8,P('paving'));
   for(const sz of [-2.8,2.0]){
    box('basalt',5.8,.28,sz,3.4,.62,3.6,P('basalt'));
    box('cork',5.8,.84,sz,2.8,.06,3.0,P('cork'));
   }
  });
  vrCompoundStair(-2.4,6.25,0,py,PI,{w:3.0});
  vrWalkTarget('approach',-2.4,0,7.25,{outside:true});
  vrWalkTarget('tannery',-2.4,py,-.5,{});
 }
});

/* 6. vr_rille_barge_quay: Clodosriba wide-rille barge slipway, eel-weir & fish-shed */
defBuilding({
 key:'vr_rille_barge_quay',
 name:'Clodosriba rille-barge quay and eel-fishery shed',
 seed:9586,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 shore:true,
 vaultH:5.30,
 w:18.2,
 d:18.6,
 h:13.2,
 tags:{types:['infrastructure','industry'],wealth:'poor',style:VR_STYLES.shumariGaul,role:'quay',job:'fishing',lit:true},
 build(){
  vrBindRec(DEFS.vr_rille_barge_quay);
  const py=.62,wh=5.30;
  W(0,0,1.6,0,()=>{
   vrIshigakiPlinth(13.2,10.8,py,{});
   vrHollowBox(12.8,10.4,py,wh,{
    t:.56,mode:'ablaq-murus',
    front:[
     {x:-1.3,y:py,w:2.45,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.4,y:py,w:1.30,h:VR_HUMAN_DOOR,kind:'door'}
    ],
    back:[{x:0,y:py,w:2.40,h:VR_GIANT_DOOR,kind:'door'}],
    left:[{x:0,y:py+2.05,w:1.0,h:1.55,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.05,w:1.0,h:1.55,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.3,2.4,py,5.02,{giantName:'quay-giant-door',humanName:'quay-freedman-door'});
   vrGiantPortal(0,py,-5.02,PI,2.35,VR_GIANT_DOOR,{name:'quay-water-door'});
   vrGaulGableRoof(13.0,10.6,py+wh,3.35,{mk:'thatch',col:P('thatch')});
   FURNISH('vrivolci_works_hull_stocks',-3.0,py+.02,0,PI*.5);
   FURNISH('vrivolci_works_meat_rack',3.6,py+.02,-2.0,-PI*.5);
   FURNISH('vrivolci_trade_barrel',3.6,py+.02,2.0,-PI*.5);
   FURNISH('vrivolci_common_chest',-3.8,py+.02,2.2,PI*.5);
   vrWarmLamp(0,py+2.4,0,true);
  });
  box('cedar',0,0,-6.2,5.6,py,4.6,P('cedar'));
  svNoWalk(()=>{
   for(const sx of [-2.4,2.4])for(const sz of [-4.8,-8.0]){
    cyl('tarred',sx,0,sz,.24,py+.65,P('tarred'),8,.24,false);
   }
  });
  vrCompoundStair(0,7.75,0,py,PI,{w:3.1});
  vrWalkTarget('approach',0,0,8.75,{outside:true});
  vrWalkTarget('quay-shed',0,py,1.6,{});
 }
});
