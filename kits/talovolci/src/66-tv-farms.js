/* prefix: tv */
// ================================================================= TALOVOLCI HIGHLAND FARMS, MILLS & HUSBANDRY
// Rotary stream watermill & granary, cliff-lung combocacos press-house, circular murus cattle/dairy ring-byre,
// cloud-oak pannage swine & poultry stead, and Godostepos lava-tube mushroom cellar.

/* 1. tv_watermill_granary: highland stream watermill & raised stone granary */
defBuilding({
 key:'tv_watermill_granary',
 name:'Highland rotary watermill and clan granary',
 seed:9391,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.25,
 w:17.8,
 d:14.8,
 h:11.4,
 tags:{types:['industry','farm'],wealth:'middle',style:TV_STYLES.murus,role:'mill',job:'milling',lit:true},
 build(){
  tvBindRec(DEFS.tv_watermill_granary);
  const py=.54,wh=4.25;
  W(-1.8,0,-.45,0,()=>{
   tvPlinth(12.2,11.0,py,{});
   tvHollowBox(11.8,10.6,py,wh,{
    t:.52,mode:'murus',
    front:[{x:0,y:py,w:1.98,h:3.32,kind:'door'},{x:-3.6,y:py+1.35,w:.95,h:1.42,kind:'window',glassKind:'amber'}],
    back:[{x:0,y:py+1.40,w:1.0,h:1.42,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+1.40,w:.95,h:1.40,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.40,w:.95,h:1.40,kind:'window',glassKind:'amber'}]
   });
   tvPortal(0,py,5.12,0,1.94,3.32,{name:'watermill-door'});
   tvPitchedRoof(12.0,10.8,py+wh,3.05,{mk:'slate',col:P('slate')});
   FURNISH('talovolci_trade_grindstone',0,py+.02,-1.6,0);
   FURNISH('talovolci_trade_bin',-3.8,py+.02,-2.6,PI*.5);
   FURNISH('talovolci_trade_bin',3.8,py+.02,-2.6,-PI*.5);
   FURNISH('talovolci_works_weigh_scale',2.8,py+.02,1.8,-PI*.5);
   tvLamp(0,py+2.1,0,true);
  });
  svNoWalk(()=>{
   box('granite',5.6,0,-.45,2.8,.82,9.8,P('granite'));
   WX(4.5,2.35,-.45,0,0,PI*.5,()=>{
    ring('oak',0,0,0,1.78,.13,P('oakDark'),PI*.5,0,0,16);
    cyl('iron',0,-.34,0,.20,.68,P('iron'),10,.20,false);
    for(let s=0;s<8;s++){
     const a=s*(TAU/8);
     pole('oak',[0,0,0],[Math.cos(a)*1.72,0,Math.sin(a)*1.72],.05,P('oak'),6);
    }
    for(let p=0;p<12;p++){
     const a=p*(TAU/12);
     box('oak',Math.cos(a)*1.80,0,Math.sin(a)*1.80,.30,.42,.065,P('oakPale'),-a);
    }
   });
   for(const fz of [-4.6,-.8])box('granite',5.6,.82,fz,1.05,3.05,.88,P('granite'));
   box('oak',5.6,3.87,-2.7,1.25,.28,4.8,P('oak'));
  });
  tvStair(-1.8,5.65,0,py,PI,{w:2.5,run:1.0});
  tvWalkTarget('approach',-1.8,0,6.45,{outside:true});
  tvWalkTarget('mill-floor',-1.8,py,-.45,{});
 }
});

/* 2. tv_comb_press_house: cliff-lung combocacos & orchard press-house (uses bespoke talovolci_hero_combocacos_press) */
defBuilding({
 key:'tv_comb_press_house',
 name:'Cliff-lung combocacos and orchard press-house',
 seed:9392,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.15,
 w:15.4,
 d:14.6,
 h:10.8,
 tags:{types:['farm','industry'],wealth:'middle',style:TV_STYLES.gaulish,role:'farm',job:'farming',lit:true},
 build(){
  tvBindRec(DEFS.tv_comb_press_house);
  const py=.46,wh=4.15;
  W(0,0,-.45,0,()=>{
   tvPlinth(12.8,11.2,py,{});
   tvHollowBox(12.4,10.8,py,wh,{
    t:.46,mode:'daub',
    front:[
     {x:0,y:py,w:2.0,h:3.32,kind:'door'},
     {x:-3.8,y:py+1.35,w:.98,h:1.42,kind:'window',glassKind:'amber'},
     {x:3.8,y:py+1.35,w:.98,h:1.42,kind:'window',glassKind:'amber'}
    ],
    back:[{x:0,y:py+1.40,w:1.05,h:1.42,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+1.40,w:.95,h:1.40,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.40,w:.95,h:1.40,kind:'window',glassKind:'amber'}]
   });
   tvPortal(0,py,5.22,0,1.95,3.32,{name:'comb-press-door'});
   tvPitchedRoof(12.6,11.0,py+wh,3.05,{mk:'thatch',col:P('thatch')});
   FURNISH('talovolci_hero_combocacos_press',0,py+.02,-1.6,0);
   FURNISH('talovolci_common_ale_vat',-4.0,py+.02,-2.6,PI*.5);
   FURNISH('talovolci_common_shelf',4.2,py+.02,-2.4,-PI*.5);
   FURNISH('talovolci_poor_baskets',3.8,py+.02,2.0,-PI*.5);
   tvLamp(0,py+2.1,0,true);
  });
  tvStair(0,5.75,0,py,PI,{w:2.5,run:.95});
  tvWalkTarget('approach',0,0,6.55,{outside:true});
  tvWalkTarget('press-room',0,py,-.45,{});
 }
});

/* 3. tv_cattle_ring_byre: highland cattle & wheel-cheese dairy roundhouse with walled kraal */
defBuilding({
 key:'tv_cattle_ring_byre',
 name:'Highland cattle dairy roundhouse and kraal',
 seed:9393,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.05,
 w:18.2,
 d:16.2,
 h:11.2,
 tags:{types:['farm'],wealth:'middle',style:TV_STYLES.gaulish,role:'dairy',job:'dairy',lit:true},
 build(){
  tvBindRec(DEFS.tv_cattle_ring_byre);
  const py=.44,wh=4.05,R=5.25;
  W(-2.4,0,-.45,0,()=>{
   tvRoundPlinth(R,py,{});
   tvHollowRound(R,py,wh,{mode:'basalt',doorW:1.95,doorH:3.30,doorName:'dairy-door'});
   tvConicalRoof(R,py+wh,4.45,{mk:'thatch',col:P('thatchMoss'),plinthY:py});
   FURNISH('talovolci_works_churn',-2.2,py+.02,-1.6,PI*.5);
   FURNISH('talovolci_works_cheese_press',2.2,py+.02,-1.6,-PI*.5);
   FURNISH('talovolci_common_shelf',0,py+.02,-3.2,0);
   FURNISH('talovolci_common_cauldron',0,py+.02,.2,0);
   tvLamp(0,py+1.8,0,true);
  });
  /* Drystone granite cattle kraal on +X */
  svNoWalk(()=>{
   box('earth',5.4,0,-.45,5.2,.12,10.4,P('earth'));
   box('granite',5.4,.12,-5.45,5.2,1.35,.48,P('granite'));
   box('granite',7.8,.12,-.45,.48,1.35,10.4,P('granite'));
   box('granite',5.4,.12,4.55,5.2,1.35,.48,P('granite'));
  });
  FURNISH('talovolci_trade_trough',5.6,.12,-2.2,0);
  FURNISH('talovolci_trade_hayrack',7.1,.12,1.6,-PI*.5);
  tvStair(-2.4,R+1.65,0,py,PI,{w:2.4,run:.9});
  tvWalkTarget('approach',-2.4,0,R+2.45,{outside:true});
  tvWalkTarget('dairy',-2.4,py,-.45,{});
 }
});

/* 4. tv_swine_oak_pen: Gaulish cloud-oak pannage swineherds cot & mast-pen (famous Gaulish salted boar/pork!) */
defBuilding({
 key:'tv_swine_oak_pen',
 name:'Gaulish cloud-oak pannage swineherd stead',
 seed:9394,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:3.85,
 w:15.8,
 d:13.8,
 h:9.4,
 tags:{types:['farm'],wealth:'poor',style:TV_STYLES.gaulish,role:'farm',job:'herding',lit:true},
 build(){
  tvBindRec(DEFS.tv_swine_oak_pen);
  const py=.38,wh=3.85,R=4.35;
  W(-2.2,0,-.35,0,()=>{
   tvRoundPlinth(R,py,{});
   tvHollowRound(R,py,wh,{mode:'daub',doorW:1.85,doorH:TV_GIANT_DOOR,doorName:'swineherd-door'});
   tvConicalRoof(R,py+wh,3.85,{mk:'thatch',col:P('thatch'),plinthY:py});
   FURNISH('talovolci_poor_bed',-1.9,py+.02,-1.5,PI*.5);
   FURNISH('talovolci_common_cauldron',0,py+.02,0,0);
   FURNISH('talovolci_trade_barrel',1.9,py+.02,-1.4,-PI*.5);
   FURNISH('talovolci_poor_stool',.4,py+.02,1.2,PI);
   tvLamp(0,py+1.5,0,true);
  });
  svNoWalk(()=>{
   box('earth',4.6,0,-.35,4.8,.10,8.8,P('earth'));
   box('wicker',4.6,.10,-4.65,4.8,1.20,.16,P('wicker'));
   box('wicker',6.9,.10,-.35,.16,1.20,8.8,P('wicker'));
   box('wicker',4.6,.10,3.95,4.8,1.20,.16,P('wicker'));
  });
  FURNISH('talovolci_trade_trough',4.8,.10,-1.8,0);
  tvStair(-2.2,R+1.65,0,py,PI,{w:2.2,run:.85});
  tvWalkTarget('approach',-2.2,0,R+2.35,{outside:true});
  tvWalkTarget('cot',-2.2,py,-.35,{});
 }
});

/* 5. tv_fungus_lava_cellar: Godostepos turf-banked vesicular-basalt mushroom & root cellar */
defBuilding({
 key:'tv_fungus_lava_cellar',
 name:'Godstep vesicular-basalt fungus cellar',
 seed:9395,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:3.85,
 w:13.4,
 d:13.8,
 h:8.8,
 tags:{types:['farm'],wealth:'poor',style:TV_STYLES.murus,role:'farm',job:'fungiculture',lit:true},
 build(){
  tvBindRec(DEFS.tv_fungus_lava_cellar);
  const py=.36,wh=3.85;
  W(0,0,-.4,0,()=>{
   tvPlinth(10.6,10.6,py,{mk:'basalt'});
   tvHollowBox(10.2,10.2,py,wh,{
    t:.58,mode:'basalt',
    front:[{x:0,y:py,w:1.86,h:3.25,kind:'door'}],
    back:[{x:0,y:py+2.05,w:.72,h:.95,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.05,w:.72,h:.95,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.05,w:.72,h:.95,kind:'window',glassKind:'amber'}]
   });
   tvPortal(0,py,4.92,0,1.84,3.25,{name:'cellar-door'});
   tvPitchedRoof(10.6,10.4,py+wh,2.45,{mk:'turf',col:P('turf')});
   FURNISH('talovolci_common_shelf',-3.4,py+.02,-2.2,PI*.5);
   FURNISH('talovolci_trade_barrel',3.4,py+.02,-2.2,-PI*.5);
   FURNISH('talovolci_poor_baskets',0,py+.02,-3.2,0);
   FURNISH('talovolci_common_light_stand',-2.2,py+.02,1.6,0);
   tvLamp(0,py+1.8,0,true);
  });
  tvStair(0,5.45,0,py,PI,{w:2.3,run:.85});
  tvWalkTarget('approach',0,0,6.25,{outside:true});
  tvWalkTarget('cellar',0,py,-.4,{});
 }
});
