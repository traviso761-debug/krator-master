/* prefix: vr */
// ================================================================= VRIVOLCI FREEDMEN SANCTUARY DWELLINGS (58% HUMAN-SCALE RUNAWAYS)
// Native single-pack ethnic runaway dwellings for Tallwalls' inner Freedmen's Courts (T2) and Veil Basin paddies (T0):
//   1. vr_nazari_freedman_bayt   — Escaped Nazarite ablaq courtyard bayt with cedar mashrabiya & breacan awning
//   2. vr_wingman_aerie_loft     — Escaped Wingman two-tier fine-smith & scarp-scout perched aerie house
//   3. vr_unchained_dalabi_cot   — Liberated Dalabi peasant battered ochre-and-cork cottage (chiselled-Eye spiral lintel, 0% teal)
//   4. vr_tungang_mason_cell     — Escaped Tungang tunnel-mason cyclopean basalt & turf-roofed terrace house

/* 1. vr_nazari_freedman_bayt: escaped Nazarite Shim-plantation runaway ablaq bayt */
defBuilding({
 key:'vr_nazari_freedman_bayt',
 name:'Escaped Nazarite ablaq and breacan bayt',
 seed:9635,
 variants:2,
 cls:'building',
 cut:true,
 giant:false,
 dualScale:false,
 vaultH:3.50,
 w:11.8,
 d:12.2,
 h:8.6,
 tags:{types:['dwelling-single'],wealth:'middle',style:VR_STYLES.shumariGaul,role:'dwelling',lit:true},
 build(o){
  const v=(o&&o.v)|0;
  vrBindRec(DEFS.vr_nazari_freedman_bayt);
  const py=.52,wh=3.50;
  W(0,0,-.45,0,()=>{
   vrIshigakiPlinth(9.6,9.2,py,{});
   vrHollowBox(9.2,8.8,py,wh,{
    t:.48,mode:'ablaq-murus',
    front:[
     {x:-.6,y:py,w:1.30,h:VR_HUMAN_DOOR,kind:'door'},
     {x:2.3,y:py+1.05,w:1.05,h:1.35,kind:'window',glassKind:'lit'}
    ],
    back:[{x:0,y:py+1.10,w:1.05,h:1.35,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+1.10,w:.95,h:1.30,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.10,w:.95,h:1.30,kind:'window',glassKind:'amber'}]
   });
   vrHumanDoor(-.6,py,4.28,0,1.30,VR_HUMAN_DOOR,{frontDoor:true,name:'nazari-bayt-door'});
   /* Projecting carved-cedar Nazari lattice bay + breacan shade cloth */
   svNoWalk(()=>{
    box('carvedWood',2.3,py+.92,4.54,1.38,1.58,.34,P('cedarPale'));
    box('tartan',-.6,py+VR_HUMAN_DOOR+.34,4.72,2.15,.12,.85,P(v?'woad':'tartan'));
    vrTorcBoss(-.6,py+VR_HUMAN_DOOR+.56,4.52,0,.22,{mk:'bronze'});
   });
   vrGaulGableRoof(9.4,9.0,py+wh,2.45,{mk:v?'slate':'thatch',col:P(v?'slate':'thatch')});
   vrChimney(-3.2,py+wh,-2.6,1.55);
   vrWarmLamp(0,py+2.2,0,false);
  });
  vrCompoundStair(-.6,4.85,0,py,PI,{w:2.2});
  vrWalkTarget('approach',-.6,0,5.65,{outside:true});
  vrWalkTarget('hearth',0,py,-.45,{});
 }
});

/* 2. vr_wingman_aerie_loft: escaped Wingman fine-smith & high-scarp lookout aerie house */
defBuilding({
 key:'vr_wingman_aerie_loft',
 name:'Wingman freedman fine-smith and scarp aerie loft',
 seed:9636,
 cls:'building',
 cut:true,
 giant:false,
 dualScale:false,
 vaultH:3.55,
 w:10.8,
 d:11.6,
 h:12.6,
 tags:{types:['dwelling-single','shop'],wealth:'middle',style:VR_STYLES.shumariGaul,role:'dwelling',job:'smithing',lit:true},
 build(){
  vrBindRec(DEFS.vr_wingman_aerie_loft);
  const py=.56,wh=3.55,uh=2.95;
  W(0,0,-.45,0,()=>{
   vrIshigakiPlinth(8.4,8.8,py,{});
   vrHollowBox(8.0,8.4,py,wh,{
    t:.48,mode:'ablaq-murus',
    front:[
     {x:0,y:py,w:1.30,h:VR_HUMAN_DOOR,kind:'door'},
     {x:2.3,y:py+1.05,w:.92,h:1.30,kind:'window',glassKind:'lit'}
    ],
    back:[{x:0,y:py+1.15,w:.95,h:1.30,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+1.15,w:.92,h:1.30,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.15,w:.92,h:1.30,kind:'window',glassKind:'amber'}]
   });
   vrHumanDoor(0,py,4.08,0,1.30,VR_HUMAN_DOOR,{frontDoor:true,name:'wingman-ground-door'});
   /* Upper cantilevered cedar & cork Wingman roosting aerie + landing perch rail */
   svNoWalk(()=>{
    box('cedar',0,py+wh,0,8.6,.24,9.4,P('cedarDark'));
    vrHollowBox(7.6,7.6,py+wh+.24,uh,{
     t:.42,mode:'basalt-cork',noWalk:true,
     front:[{x:0,y:py+wh+.85,w:1.35,h:1.65,kind:'window',glassKind:'lit'}],
     back:[{x:0,y:py+wh+.95,w:1.10,h:1.45,kind:'window',glassKind:'amber'}],
     left:[{x:0,y:py+wh+.95,w:1.05,h:1.45,kind:'window',glassKind:'amber'}],
     right:[{x:0,y:py+wh+.95,w:1.05,h:1.45,kind:'window',glassKind:'amber'}]
    });
    /* Projecting cedar flight-landing perch bar on +Z */
    box('timber',0,py+wh+.18,4.55,5.4,.18,1.15,P('timber'));
    pole('carvedWood',[-2.8,py+wh+.96,5.08],[2.8,py+wh+.96,5.08],.065,P('cedarPale'),8);
    for(const sx of [-2.4,0,2.4])box('cedar',sx,py+wh+.36,5.05,.12,.62,.12,P('cedar'));
    vrBreacanBanner(-2.5,py+wh+2.35,3.92,0,.78,1.65,{});
    vrBreacanBanner(2.5,py+wh+2.35,3.92,0,.78,1.65,{});
   });
   vrGaulGableRoof(7.8,7.8,py+wh+.24+uh,2.65,{mk:'slate',col:P('slate')});
   vrChimney(-2.8,py+wh+.24+uh,-2.4,1.55);
   vrWarmLamp(0,py+2.2,0,false);
   vrWarmLamp(0,py+wh+1.6,0,false);
  });
  vrCompoundStair(0,4.65,0,py,PI,{w:2.2});
  vrWalkTarget('approach',0,0,5.45,{outside:true});
  vrWalkTarget('smithy',0,py,-.45,{});
 }
});

/* 3. vr_unchained_dalabi_cot: liberated Dalabi peasant battered-earth & fern-thatch cot (defaced Eye + warm hearth) */
defBuilding({
 key:'vr_unchained_dalabi_cot',
 name:'Unchained Dalabi runaway battered-earth and thatch cot',
 seed:9637,
 variants:2,
 cls:'building',
 cut:true,
 giant:false,
 dualScale:false,
 vaultH:3.35,
 w:11.4,
 d:11.8,
 h:8.6,
 tags:{types:['dwelling-single'],wealth:'poor',style:VR_STYLES.dalabGaul,role:'dwelling',lit:true},
 build(o){
  const v=(o&&o.v)|0;
  vrBindRec(DEFS.vr_unchained_dalabi_cot);
  const py=.48,wh=3.35;
  W(0,0,-.45,0,()=>{
   vrIshigakiPlinth(8.8,8.8,py,{});
   vrHollowBox(8.4,8.4,py,wh,{
    t:.52,mode:'dalab-gaul',
    front:[
     {x:0,y:py,w:1.28,h:VR_HUMAN_DOOR,kind:'door'},
     {x:2.2,y:py+1.05,w:.88,h:1.25,kind:'window',glassKind:'lit'}
    ],
    back:[{x:0,y:py+1.10,w:.90,h:1.25,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+1.10,w:.88,h:1.20,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.10,w:.88,h:1.20,kind:'window',glassKind:'amber'}]
   });
   vrHumanDoor(0,py,4.08,0,1.28,VR_HUMAN_DOOR,{frontDoor:true,name:'dalabi-cot-door'});
   svNoWalk(()=>vrDefacedEyeBoss(0,py+VR_HUMAN_DOOR+.46,4.34,0,1.05,.38,{}));
   vrGaulGableRoof(8.6,8.6,py+wh,2.55,{mk:'thatch',col:P(v?'thatchFern':'thatch')});
   vrChimney(2.8,py+wh,-2.5,1.45);
   vrWarmLamp(0,py+2.1,0,false);
  });
  vrCompoundStair(0,4.65,0,py,PI,{w:2.1});
  vrWalkTarget('approach',0,0,5.35,{outside:true});
  vrWalkTarget('cot',0,py,-.45,{});
 }
});

/* 4. vr_tungang_mason_cell: escaped Tungang tunnel-mason basalt & turf-sod terrace lodge */
defBuilding({
 key:'vr_tungang_mason_cell',
 name:'Tungang runaway tunnel-mason basalt and turf lodge',
 seed:9638,
 cls:'building',
 cut:true,
 giant:false,
 dualScale:false,
 vaultH:3.35,
 w:10.8,
 d:11.2,
 h:7.8,
 tags:{types:['dwelling-single','industry'],wealth:'poor',style:VR_STYLES.murusBasalt,role:'dwelling',job:'quarrying',lit:true},
 build(){
  vrBindRec(DEFS.vr_tungang_mason_cell);
  const py=.50,wh=3.35;
  W(0,0,-.40,0,()=>{
   vrIshigakiPlinth(8.6,8.4,py,{});
   vrHollowBox(8.2,8.0,py,wh,{
    t:.56,mode:'ablaq-murus',
    front:[
     {x:0,y:py,w:1.32,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-2.2,y:py+1.10,w:.88,h:1.20,kind:'window',glassKind:'amber'},
     {x:2.2,y:py+1.10,w:.88,h:1.20,kind:'window',glassKind:'amber'}
    ],
    back:[{x:0,y:py+1.15,w:.90,h:1.20,kind:'window',glassKind:'amber'}],
    left:[],
    right:[]
   });
   vrHumanDoor(0,py,3.88,0,1.32,VR_HUMAN_DOOR,{frontDoor:true,name:'tungang-cell-door'});
   svNoWalk(()=>{
    for(const sx of [-2.8,2.8])box('iron',sx,py+.02,4.06,.18,wh-.12,.14,P('iron'));
    vrSpiralBoss(0,py+VR_HUMAN_DOOR+.44,4.12,0,.22,{mk:'bronze'});
   });
   vrGaulGableRoof(8.4,8.2,py+wh,2.05,{mk:'turf',col:P('turf')});
   vrWarmLamp(0,py+2.1,0,false);
  });
  vrCompoundStair(0,4.45,0,py,PI,{w:2.1});
  vrWalkTarget('approach',0,0,5.20,{outside:true});
  vrWalkTarget('cell',0,py,-.40,{});
 }
});
