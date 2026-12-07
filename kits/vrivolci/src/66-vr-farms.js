/* prefix: vr */
// ================================================================= VRIVOLCI GREENSTEP FARMS, PADDY GRANARIES & MILLIPEDE BARNS
// Loamstep paddy-terrace watermill & granary, lava-tube giant-millipede pack-barn (uses vrivolci_hero_millipede_tack),
// mare-step orchard & cork-oil press, spiral-fern boar/goat dairy fold, and lava-tube mushroom vault.

/* 1. vr_paddy_watermill_granary: Loamstep flood-basalt paddy watermill & raised ablaq granary */
defBuilding({
 key:'vr_paddy_watermill_granary',
 name:'Loamstep paddy watermill and ablaq granary',
 seed:9591,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.45,
 w:19.8,
 d:16.2,
 h:13.8,
 tags:{types:['industry','farm'],wealth:'middle',style:VR_STYLES.shumariGaul,role:'mill',job:'milling',lit:true},
 build(){
  vrBindRec(DEFS.vr_paddy_watermill_granary);
  const py=.68,wh=5.45;
  W(-2.0,0,-.55,0,()=>{
   vrIshigakiPlinth(13.6,11.6,py,{});
   vrHollowBox(13.2,11.2,py,wh,{
    t:.58,mode:'ablaq-murus',
    front:[
     {x:-1.3,y:py,w:2.45,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.4,y:py,w:1.30,h:VR_HUMAN_DOOR,kind:'door'}
    ],
    back:[{x:0,y:py+2.10,w:1.05,h:1.65,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.10,w:1.0,h:1.65,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.10,w:1.0,h:1.65,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.3,2.4,py,5.42,{giantName:'mill-giant-door',humanName:'mill-freedman-door'});
   vrGaulGableRoof(13.4,11.4,py+wh,3.65,{mk:'slate',col:P('slate')});
   FURNISH('vrivolci_trade_grindstone',0,py+.02,-1.6,0);
   FURNISH('vrivolci_trade_bin',-4.4,py+.02,-2.8,PI*.5);
   FURNISH('vrivolci_trade_bin',4.4,py+.02,-2.8,-PI*.5);
   FURNISH('vrivolci_works_weigh_scale',3.2,py+.02,1.8,-PI*.5);
   vrWarmLamp(0,py+2.6,0,true);
  });
  svNoWalk(()=>{
   box('basalt',6.6,0,-.55,3.2,.95,10.6,P('basaltDark'));
   WX(5.3,2.75,-.55,0,0,PI*.5,()=>{
    ring('cedar',0,0,0,1.98,.15,P('cedarDark'),PI*.5,0,0,16);
    cyl('iron',0,-.38,0,.24,.76,P('iron'),10,.24,false);
    for(let s=0;s<8;s++){
     const a=s*(TAU/8);
     pole('cedar',[0,0,0],[Math.cos(a)*1.92,0,Math.sin(a)*1.92],.06,P('cedar'),6);
    }
    for(let p=0;p<12;p++){
     const a=p*(TAU/12);
     box('cedar',Math.cos(a)*2.02,0,Math.sin(a)*2.02,.34,.48,.075,P('cedarPale'),-a);
    }
   });
   for(const fz of [-5.2,-1.0])box('basalt',6.8,.95,fz,1.18,3.60,.98,P('basalt'));
   box('cedar',6.8,4.55,-3.1,1.38,.34,5.4,P('cedar'));
  });
  vrCompoundStair(-2.0,6.55,0,py,PI,{w:3.1});
  vrWalkTarget('approach',-2.0,0,7.55,{outside:true});
  vrWalkTarget('granary',-2.0,py,-.55,{});
 }
});

/* 2. vr_tube_millipede_barn: lava-tube giant-millipede pack-beast barn & tack hall (biomes/greenstep/PLAN.md) */
defBuilding({
 key:'vr_tube_millipede_barn',
 name:'Lava-tube giant-millipede stable and tack barn',
 seed:9592,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.55,
 w:21.2,
 d:16.8,
 h:13.8,
 tags:{types:['farm','infrastructure'],wealth:'middle',style:VR_STYLES.dalabGaul,role:'stable',job:'herding',lit:true},
 build(){
  vrBindRec(DEFS.vr_tube_millipede_barn);
  const py=.62,wh=5.55;
  W(0,0,-.6,0,()=>{
   vrIshigakiPlinth(18.2,12.2,py,{});
   vrHollowBox(17.8,11.8,py,wh,{
    t:.60,mode:'dalab-gaul',
    front:[
     {x:-1.8,y:py,w:2.65,h:4.60,kind:'door'},
     {x:2.8,y:py,w:1.35,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-6.0,y:py+2.10,w:1.05,h:1.65,kind:'window',glassKind:'amber'},
     {x:6.0,y:py+2.10,w:1.05,h:1.65,kind:'window',glassKind:'amber'}
    ],
    back:[{x:-4.4,y:py+2.15,w:1.05,h:1.60,kind:'window',glassKind:'amber'},{x:4.4,y:py+2.15,w:1.05,h:1.60,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.15,w:1.05,h:1.60,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.15,w:1.05,h:1.60,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.8,2.8,py,5.72,{giantW:2.58,giantH:4.60,giantName:'barn-giant-door',humanName:'barn-freedman-door'});
   vrGaulGableRoof(18.0,12.0,py+wh,3.75,{mk:'thatch',col:P('thatchFern')});
   /* Chitin-plate emblem over the stable lintel */
   svNoWalk(()=>cyl('chitin',-1.8,py+5.15,6.05,.52,.14,P('chitin'),10,.48,true));
   FURNISH('vrivolci_hero_millipede_tack',0,py+.02,-4.9,0);
   FURNISH('vrivolci_trade_trough',-5.4,py+.02,-2.2,PI*.5);
   FURNISH('vrivolci_trade_hayrack',5.6,py+.02,-2.2,-PI*.5);
   FURNISH('vrivolci_trade_barrel',5.4,py+.02,2.2,-PI*.5);
   vrWarmLamp(0,py+2.8,0,true);
  });
  vrCompoundStair(0,6.85,0,py,PI,{w:3.4});
  vrWalkTarget('approach',0,0,7.85,{outside:true});
  vrWalkTarget('barn',0,py,-.6,{});
 }
});

/* 3. vr_terrace_orchard_press: mare-terrace orchard, paddy-sheaf & sprawl-oak oil press-house */
defBuilding({
 key:'vr_terrace_orchard_press',
 name:'Mare-terrace orchard and paddy farmstead',
 seed:9593,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.35,
 w:17.8,
 d:16.4,
 h:13.4,
 tags:{types:['farm','industry'],wealth:'middle',style:VR_STYLES.shumariGaul,role:'farm',job:'farming',lit:true},
 build(){
  vrBindRec(DEFS.vr_terrace_orchard_press);
  const py=.60,wh=5.35;
  W(0,0,-.55,0,()=>{
   vrIshigakiPlinth(14.6,11.6,py,{});
   vrHollowBox(14.2,11.2,py,wh,{
    t:.56,mode:'ablaq-murus',
    front:[
     {x:-1.4,y:py,w:2.45,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.5,y:py,w:1.30,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-4.8,y:py+2.05,w:1.0,h:1.60,kind:'window',glassKind:'amber'}
    ],
    back:[{x:0,y:py+2.10,w:1.05,h:1.60,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.10,w:1.0,h:1.60,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.10,w:1.0,h:1.60,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.4,2.5,py,5.42,{giantName:'orchard-giant-door',humanName:'orchard-freedman-door'});
   vrGaulGableRoof(14.4,11.4,py+wh,3.55,{mk:'thatch',col:P('thatch')});
   FURNISH('vrivolci_trade_press',-3.4,py+.02,-2.2,0);
   FURNISH('vrivolci_trade_vat',3.2,py+.02,-2.4,0);
   FURNISH('vrivolci_trade_bin',4.6,py+.02,1.8,-PI*.5);
   FURNISH('vrivolci_poor_dual_bench',0,py+.02,1.6,PI);
   vrWarmLamp(0,py+2.5,0,true);
  });
  vrCompoundStair(0,6.55,0,py,PI,{w:3.1});
  vrWalkTarget('approach',0,0,7.55,{outside:true});
  vrWalkTarget('press-hall',0,py,-.55,{});
 }
});

/* 4. vr_boar_fern_fold: Greenstep dairy, goat-cheese & fern-fed boar fold */
defBuilding({
 key:'vr_boar_fern_fold',
 name:'Greenstep dairy and fern-boar drum byre',
 seed:9594,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.30,
 w:20.4,
 d:17.8,
 h:13.6,
 tags:{types:['farm'],wealth:'middle',style:VR_STYLES.dalabGaul,role:'dairy',job:'dairy',lit:true},
 build(){
  vrBindRec(DEFS.vr_boar_fern_fold);
  const py=.60,wh=5.30,R=5.85;
  W(-2.8,0,-.55,0,()=>{
   vrDrumPlinth(R,py);
   vrHollowDrum(R,py,wh,{mode:'dalab-gaul',dualScale:true,doorW:2.45,doorH:VR_GIANT_DOOR,doorName:'dairy-drum'});
   vrConicalGaulRoof(R,py+wh,4.65,{mk:'thatch',col:P('thatchFern'),plinthY:py});
   FURNISH('vrivolci_works_churn',-2.4,py+.02,-1.8,PI*.5);
   FURNISH('vrivolci_works_cheese_press',2.4,py+.02,-1.8,-PI*.5);
   FURNISH('vrivolci_common_ablaq_hearth',0,py+.02,0,0);
   FURNISH('vrivolci_trade_barrel',0,py+.02,-3.6,0);
   vrWarmLamp(0,py+2.4,0,true);
  });
  svNoWalk(()=>{
   box('earth',6.2,0,-.55,5.6,.14,11.2,P('earth'));
   box('basalt',6.2,.14,-5.95,5.6,1.45,.52,P('basalt'));
   box('basalt',8.8,.14,-.55,.52,1.45,11.2,P('basalt'));
   box('basalt',6.2,.14,4.85,5.6,1.45,.52,P('basalt'));
  });
  FURNISH('vrivolci_trade_trough',6.4,.14,-2.4,0);
  vrCompoundStair(-2.8,R+2.15,0,py,PI,{w:3.0});
  vrWalkTarget('approach',-2.8,0,R+3.05,{outside:true});
  vrWalkTarget('byre',-2.8,py,-.55,{});
 }
});

/* 5. vr_lava_mushroom_vault: half-buried flood-basalt lava-tube mushroom & root vault */
defBuilding({
 key:'vr_lava_mushroom_vault',
 name:'Flood-basalt lava-tube fungus vault',
 seed:9595,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.25,
 w:15.8,
 d:16.2,
 h:12.2,
 tags:{types:['farm'],wealth:'poor',style:VR_STYLES.dalabGaul,role:'farm',job:'fungiculture',lit:true},
 build(){
  vrBindRec(DEFS.vr_lava_mushroom_vault);
  const py=.56,wh=5.25;
  W(0,0,-.5,0,()=>{
   vrIshigakiPlinth(12.6,11.4,py,{});
   vrHollowBox(12.2,11.0,py,wh,{
    t:.64,mode:'dalab-gaul',
    front:[
     {x:-1.2,y:py,w:2.45,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.3,y:py,w:1.28,h:VR_HUMAN_DOOR,kind:'door'}
    ],
    back:[{x:0,y:py+2.65,w:.82,h:1.20,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.65,w:.82,h:1.20,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.65,w:.82,h:1.20,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.2,2.3,py,5.32,{giantName:'vault-giant-door',humanName:'vault-freedman-door'});
   vrGaulGableRoof(12.4,11.2,py+wh,2.95,{mk:'turf',col:P('turf')});
   FURNISH('vrivolci_trade_barrel',-3.8,py+.02,-2.6,PI*.5);
   FURNISH('vrivolci_trade_bin',3.8,py+.02,-2.6,-PI*.5);
   FURNISH('vrivolci_common_fire_brazier',0,py+.02,-2.2,0);
   FURNISH('vrivolci_poor_dual_bench',0,py+.02,1.6,PI);
   vrWarmLamp(0,py+2.3,0,true);
  });
  vrCompoundStair(0,6.45,0,py,PI,{w:3.0});
  vrWalkTarget('approach',0,0,7.45,{outside:true});
  vrWalkTarget('vault',0,py,-.5,{});
 }
});
