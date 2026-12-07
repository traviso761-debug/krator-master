/* prefix: vr */
// ================================================================= VRIVOLCI POOR DWELLINGS: GIANT DRUMS & FREEDMAN RUNAWAY COTS
// Includes both 3.5 m Free Giant battered-drum roundhouses (`giant: true`) AND 1.7 m escaped human freedman cottages (`giant: false`)!

/* 1. vr_giant_drum_roundhouse: battered Dalab cyclopean/rammed-earth drum crowned with steep Gaulish spiral-fern thatch cone */
defBuilding({
 key:'vr_giant_drum_roundhouse',
 name:'Battered-drum Giant fern-thatch roundhouse',
 seed:9511,
 variants:2,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:5.40,
 w:16.2,
 d:17.8,
 h:13.8,
 tags:{types:['dwelling-single'],wealth:'poor',style:VR_STYLES.dalabGaul,role:'dwelling',lit:true},
 build(o){
  const v=(o&&o.v)|0;
  vrBindRec(DEFS.vr_giant_drum_roundhouse);
  const py=.62,wh=5.40,R=5.85;
  W(0,0,-.75,0,()=>{
   vrDrumPlinth(R,py);
   vrHollowDrum(R,py,wh,{mode:v?'ablaq-murus':'dalab-gaul',doorW:2.45,doorH:VR_GIANT_DOOR,doorName:'giant-drum'});
   vrConicalGaulRoof(R,py+wh,4.65,{mk:'thatch',col:v?P('thatch'):P('thatchFern'),plinthY:py});
   FURNISH('vrivolci_common_ablaq_hearth',0,py+.02,0,0);
   FURNISH('vrivolci_poor_giant_bed',-2.8,py+.02,-1.8,PI*.5);
   FURNISH('vrivolci_poor_dual_bench',0,py+.02,-2.8,0);
   FURNISH('vrivolci_common_chest',2.8,py+.02,-1.6,-PI*.5);
   vrWarmLamp(0,py+2.4,0,true);
  });
  vrCompoundStair(0,R+2.15,0,py,PI,{w:2.9});
  vrWalkTarget('approach',0,0,R+2.95,{outside:true});
  vrWalkTarget('hearth',0,py,-.75,{});
 }
});

/* 2. vr_runaway_freedman_cot: human-scale (2.20 m door, 3.45 m vault, giant:false) escaped Vothic/Dalabi freedman terrace cottage */
defBuilding({
 key:'vr_runaway_freedman_cot',
 name:'Runaway freedman ishigaki and breacan cottage',
 seed:9512,
 variants:2,
 cls:'building',
 cut:true,
 giant:false,
 vaultH:3.45,
 w:10.6,
 d:11.8,
 h:8.6,
 tags:{types:['dwelling-single'],wealth:'poor',style:VR_STYLES.freedman,role:'dwelling',lit:true},
 build(o){
  const v=(o&&o.v)|0;
  vrBindRec(DEFS.vr_runaway_freedman_cot);
  const py=.48,wh=3.45;
  W(0,0,-.45,0,()=>{
   vrIshigakiPlinth(8.4,8.8,py,{});
   vrHollowBox(8.0,8.4,py,wh,{
    t:.48,mode:v?'ablaq-murus':'basalt-cork',
    front:[
     {x:0,y:py,w:1.34,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-2.3,y:py+1.05,w:.82,h:1.25,kind:'window',glassKind:'amber'},
     {x:2.3,y:py+1.05,w:.82,h:1.25,kind:'window',glassKind:'amber'}
    ],
    back:[{x:0,y:py+1.10,w:.86,h:1.25,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+1.10,w:.84,h:1.25,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.10,w:.84,h:1.25,kind:'window',glassKind:'amber'}]
   });
   vrHumanDoor(0,py,4.02,0,1.28,VR_HUMAN_DOOR,{frontDoor:true,name:'freedman-cot-door'});
   vrGaulGableRoof(8.2,8.6,py+wh,2.75,{mk:'thatch',col:P('thatchFern')});
   vrChimney(-2.6,py+wh,-2.2,1.65);
   FURNISH('vrivolci_poor_freedman_bunk',-2.4,py+.02,-2.2,PI*.5);
   FURNISH('vrivolci_common_fire_brazier',2.2,py+.02,-2.2,0);
   FURNISH('vrivolci_poor_dual_bench',0,py+.02,-2.6,0);
   FURNISH('vrivolci_common_chest',2.4,py+.02,1.4,-PI*.5);
   vrWarmLamp(0,py+1.9,0,true);
  });
  svStair(0,4.85,0,py,PI,{w:1.85,run:.95,style:'solid',mk:'travertine',col:P('travertine')});
  vrWalkTarget('approach',0,0,5.55,{outside:true});
  vrWalkTarget('cot',0,py,-.45,{});
 }
});

/* 3. vr_charcoal_terrace_hut: sprawl-oak charcoal-burners Giant hut & smoking basalt clamp */
defBuilding({
 key:'vr_charcoal_terrace_hut',
 name:'Sprawl-oak colliers Giant hut and basalt clamp',
 seed:9513,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:5.25,
 w:16.8,
 d:15.2,
 h:12.4,
 tags:{types:['dwelling-single','industry'],wealth:'poor',style:VR_STYLES.dalabGaul,role:'industry',job:'smithing',lit:true},
 build(){
  vrBindRec(DEFS.vr_charcoal_terrace_hut);
  const py=.56,wh=5.25;
  W(-2.2,0,-.5,0,()=>{
   vrIshigakiPlinth(10.6,10.6,py,{});
   vrHollowBox(10.2,10.2,py,wh,{
    t:.56,mode:'dalab-gaul',
    front:[{x:0,y:py,w:2.45,h:VR_GIANT_DOOR,kind:'door'},{x:-3.2,y:py+2.05,w:.92,h:1.55,kind:'window',glassKind:'amber'}],
    back:[{x:0,y:py+2.10,w:.95,h:1.55,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.10,w:.92,h:1.55,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.10,w:.92,h:1.55,kind:'window',glassKind:'amber'}]
   });
   vrGiantPortal(0,py,4.92,0,2.40,VR_GIANT_DOOR,{name:'collier-giant-door'});
   vrGaulGableRoof(10.4,10.4,py+wh,3.35,{mk:'thatch',col:P('thatch')});
   FURNISH('vrivolci_poor_giant_bed',-3.0,py+.02,-2.2,PI*.5);
   FURNISH('vrivolci_common_ablaq_hearth',1.8,py+.02,-2.2,0);
   FURNISH('vrivolci_common_chest',3.2,py+.02,1.8,-PI*.5);
   FURNISH('vrivolci_poor_dual_bench',0,py+.02,1.6,PI);
   vrWarmLamp(0,py+2.4,0,true);
  });
  svNoWalk(()=>{
   cyl('basalt',5.4,0,-.5,2.35,.68,P('basalt'),14,2.15,false);
   cone('turf',5.4,.68,-.5,2.15,2.25,P('turf'),14);
   if(typeof SMOKES!=='undefined'){
    const sp=new THREE.Vector3(5.4,3.05,-.5).applyMatrix4(CM);
    SMOKES.push({x:sp.x,y:sp.y,z:sp.z,s:.85});
   }
  });
  vrCompoundStair(-2.2,6.05,0,py,PI,{w:2.9});
  vrWalkTarget('approach',-2.2,0,6.85,{outside:true});
  vrWalkTarget('hut',-2.2,py,-.5,{});
 }
});

/* 4. vr_herder_ishigaki_cot: dual-scale upland goat/boar herder ishigaki cot & walled kraal */
defBuilding({
 key:'vr_herder_ishigaki_cot',
 name:'Mare-terrace herder ishigaki cot and fold',
 seed:9514,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.30,
 w:18.6,
 d:15.8,
 h:12.6,
 tags:{types:['dwelling-single','farm'],wealth:'poor',style:VR_STYLES.shumariGaul,role:'dwelling',job:'herding',lit:true},
 build(){
  vrBindRec(DEFS.vr_herder_ishigaki_cot);
  const py=.58,wh=5.30;
  W(-2.6,0,-.55,0,()=>{
   vrIshigakiPlinth(11.6,11.0,py,{});
   vrHollowBox(11.2,10.6,py,wh,{
    t:.56,mode:'ablaq-murus',
    front:[
     {x:-1.3,y:py,w:2.45,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.5,y:py,w:1.32,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-4.0,y:py+2.05,w:.92,h:1.55,kind:'window',glassKind:'amber'}
    ],
    back:[{x:0,y:py+2.10,w:.98,h:1.55,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.10,w:.95,h:1.55,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.10,w:.95,h:1.55,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.3,2.5,py,5.12,{giantName:'herder-giant-door',humanName:'herder-human-door'});
   vrGaulGableRoof(11.4,10.8,py+wh,3.35,{mk:'turf',col:P('turf')});
   FURNISH('vrivolci_poor_giant_bed',-3.4,py+.02,-2.2,PI*.5);
   FURNISH('vrivolci_poor_freedman_bunk',3.6,py+.02,-2.2,-PI*.5);
   FURNISH('vrivolci_common_ablaq_hearth',0,py+.02,-2.2,0);
   FURNISH('vrivolci_works_churn',0,py+.02,1.8,PI);
   vrWarmLamp(0,py+2.4,0,true);
  });
  svNoWalk(()=>{
   box('earth',5.8,0,-.55,4.8,.14,9.8,P('earth'));
   box('basalt',5.8,.14,-5.25,4.8,1.45,.52,P('basalt'));
   box('basalt',8.0,.14,-.55,.52,1.45,9.8,P('basalt'));
   box('basalt',5.8,.14,4.15,4.8,1.45,.52,P('basalt'));
  });
  FURNISH('vrivolci_trade_hayrack',7.2,.14,-.55,-PI*.5);
  vrCompoundStair(-2.6,6.35,0,py,PI,{w:3.0});
  vrWalkTarget('approach',-2.6,0,7.25,{outside:true});
  vrWalkTarget('cot',-2.6,py,-.55,{});
 }
});
