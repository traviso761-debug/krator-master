/* prefix: tv */
// ================================================================= TALOVOLCI POOR DWELLINGS: CLOUD-FOREST & PARAMO ROUNDHOUSES
// Cloud-Giant (2.3-2.6 m) Gaulish rural roundhouses, forest stave cots, paramo herder bothies, and charcoal-burner huts.

/* 1. tv_paramo_roundhouse: classic Gaulish drystone-and-daub roundhouse with steep moss-thatch cone & smoke-hood */
defBuilding({
 key:'tv_paramo_roundhouse',
 name:'Paramo thatch roundhouse',
 seed:9311,
 variants:2,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:3.95,
 w:12.6,
 d:13.8,
 h:10.4,
 tags:{types:['dwelling-single'],wealth:'poor',style:TV_STYLES.gaulish,role:'dwelling',lit:true},
 build(o){
  const v=(o&&o.v)|0;
  tvBindRec(DEFS.tv_paramo_roundhouse);
  const py=.38,wh=3.95,R=4.75;
  W(0,0,-.5,0,()=>{
   tvRoundPlinth(R,py,{});
   tvHollowRound(R,py,wh,{mode:v?'basalt':'daub',doorW:1.86,doorH:TV_GIANT_DOOR,doorName:'paramo-door'});
   tvConicalRoof(R,py+wh,4.15,{mk:v?'turf':'thatch',col:v?P('turf'):P('thatchMoss'),plinthY:py});
   FURNISH('talovolci_common_cauldron',0,py+.02,0,0);
   FURNISH('talovolci_poor_bed',-2.2,py+.02,-1.6,PI*.5);
   FURNISH('talovolci_poor_hearth_bench',0,py+.02,-2.2,0);
   FURNISH('talovolci_poor_baskets',2.2,py+.02,-1.5,-PI*.5);
   tvLamp(0,py+1.5,0,true);
  });
  tvStair(0,R+1.65,0,py,PI,{w:2.3,run:.85});
  tvWalkTarget('approach',0,0,R+2.25,{outside:true});
  tvWalkTarget('hearth',0,py,-.5,{});
 }
});

/* 2. tv_forest_cot: timber-and-wicker cloud-forest woodcutter cot with gabled straw thatch & split-log stack */
defBuilding({
 key:'tv_forest_cot',
 name:'Cloud-forest woodcutter cot',
 seed:9312,
 variants:2,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:3.85,
 w:10.8,
 d:12.4,
 h:9.2,
 tags:{types:['dwelling-single'],wealth:'poor',style:TV_STYLES.gaulish,role:'dwelling',lit:true},
 build(o){
  const v=(o&&o.v)|0;
  tvBindRec(DEFS.tv_forest_cot);
  const py=.36,wh=3.85;
  W(0,0,-.45,0,()=>{
   tvPlinth(8.6,9.4,py,{});
   tvHollowBox(8.2,9.0,py,wh,{
    t:.42,mode:'daub',
    front:[
     {x:0,y:py,w:1.85,h:TV_GIANT_DOOR,kind:'door'},
     {x:v?-2.4:2.4,y:py+1.35,w:.82,h:1.30,kind:'window',glassKind:'amber'}
    ],
    back:[{x:0,y:py+1.40,w:.86,h:1.30,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+1.40,w:.84,h:1.30,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.40,w:.84,h:1.30,kind:'window',glassKind:'amber'}]
   });
   tvPortal(0,py,4.35,0,1.82,TV_GIANT_DOOR,{name:'forest-cot-door'});
   tvPitchedRoof(8.4,9.2,py+wh,3.10,{mk:'thatch',col:P('thatch')});
   tvChimney(-2.8,py+wh,-2.4,1.55,{});
   svNoWalk(()=>{
    for(let k=0;k<4;k++){
     pole('oak',[-3.8,.14+k*.18,4.9],[-2.4,.14+k*.18,4.9],.09,P('oakDark'),6);
    }
   });
   FURNISH('talovolci_poor_bed',-2.4,py+.02,-2.2,PI*.5);
   FURNISH('talovolci_common_firedogs',2.2,py+.02,-2.2,-PI*.5);
   FURNISH('talovolci_poor_stool',.8,py+.02,-.8,0);
   FURNISH('talovolci_poor_rack',2.6,py+.02,1.6,-PI*.5);
   tvLamp(0,py+2.0,-.4,true);
  });
  tvStair(0,5.05,0,py,PI,{w:2.2,run:.82});
  tvWalkTarget('approach',0,0,5.65,{outside:true});
  tvWalkTarget('cot',0,py,-.45,{});
 }
});

/* 3. tv_herder_bothy: thick basalt-and-turf upland sheep/cattle herder bothy with attached wicker fold */
defBuilding({
 key:'tv_herder_bothy',
 name:'Upland turf herder bothy',
 seed:9313,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:3.85,
 w:13.8,
 d:12.8,
 h:9.4,
 tags:{types:['dwelling-single','farm'],wealth:'poor',style:TV_STYLES.gaulish,role:'dwelling',job:'herding',lit:true},
 build(){
  tvBindRec(DEFS.tv_herder_bothy);
  const py=.40,wh=3.85,R=4.4;
  W(-1.6,0,-.35,0,()=>{
   tvRoundPlinth(R,py,{});
   tvHollowRound(R,py,wh,{mode:'basalt',doorW:1.84,doorH:TV_GIANT_DOOR,doorName:'bothy-door'});
   tvConicalRoof(R,py+wh,3.80,{mk:'turf',col:P('turf'),plinthY:py});
   FURNISH('talovolci_poor_bed',-1.9,py+.02,-1.5,PI*.5);
   FURNISH('talovolci_common_cauldron',0,py+.02,0,0);
   FURNISH('talovolci_works_churn',1.8,py+.02,-1.4,-PI*.5);
   FURNISH('talovolci_poor_stool',.4,py+.02,1.2,PI);
   tvLamp(0,py+1.4,0,true);
  });
  /* Side wicker sheepfold pen on +X */
  svNoWalk(()=>{
   box('earth',3.9,0,-.35,4.2,.10,7.2,P('earth'));
   box('wicker',3.9,.10,-3.85,4.2,1.25,.14,P('wicker'));
   box('wicker',5.95,.10,-.35,.14,1.25,7.2,P('wicker'));
   box('wicker',3.9,.10,3.15,4.2,1.25,.14,P('wicker'));
  });
  FURNISH('talovolci_trade_hayrack',5.2,.10,-.35,-PI*.5);
  tvStair(-1.6,R+1.65,0,py,PI,{w:2.2,run:.85});
  tvWalkTarget('approach',-1.6,0,R+2.25,{outside:true});
  tvWalkTarget('bothy',-1.6,py,-.35,{});
 }
});

/* 4. tv_charcoal_hut: cloud-oak colliers roundhouse & smoking turf charcoal clamp */
defBuilding({
 key:'tv_charcoal_hut',
 name:'Cloud-oak colliers hut and clamp',
 seed:9314,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:3.80,
 w:13.6,
 d:12.6,
 h:9.2,
 tags:{types:['dwelling-single','industry'],wealth:'poor',style:TV_STYLES.gaulish,role:'industry',job:'smithing',lit:true},
 build(){
  tvBindRec(DEFS.tv_charcoal_hut);
  const py=.36,wh=3.80,R=4.25;
  W(-1.8,0,-.3,0,()=>{
   tvRoundPlinth(R,py,{});
   tvHollowRound(R,py,wh,{mode:'daub',doorW:1.82,doorH:TV_GIANT_DOOR,doorName:'collier-door'});
   tvConicalRoof(R,py+wh,3.65,{mk:'thatch',col:P('thatch'),plinthY:py});
   FURNISH('talovolci_poor_bed',-1.8,py+.02,-1.4,PI*.5);
   FURNISH('talovolci_common_firedogs',0,py+.02,-1.8,0);
   FURNISH('talovolci_poor_baskets',1.8,py+.02,-1.2,-PI*.5);
   FURNISH('talovolci_poor_stool',0,py+.02,.8,PI);
   tvLamp(0,py+1.4,0,true);
  });
  /* Earth-and-turf beehive charcoal clamp on +X */
  svNoWalk(()=>{
   cyl('rubble',4.1,0,-.4,2.1,.42,P('rubble'),14,1.95,false);
   cone('turf',4.1,.42,-.4,1.95,2.05,P('turf'),14);
   cyl('tarred',4.1,2.35,-.4,.38,.32,P('tarred'),10,.30,false);
   if(typeof SMOKES!=='undefined'){
    const sp=new THREE.Vector3(4.1,2.75,-.4).applyMatrix4(CM);
    SMOKES.push({x:sp.x,y:sp.y,z:sp.z,s:.75});
   }
  });
  tvStair(-1.8,R+1.65,0,py,PI,{w:2.2,run:.82});
  tvWalkTarget('approach',-1.8,0,R+2.25,{outside:true});
  tvWalkTarget('hut',-1.8,py,-.3,{});
 }
});
