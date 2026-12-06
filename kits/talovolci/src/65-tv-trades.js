/* prefix: tv */
// ================================================================= TALOVOLCI TOWN TRADES & LAKE-PASS QUAY
// Gallo-Izani forum macellum market, weld/woad/madder plaid dyeworks, mead & barley brewhouse, roundhouse bakery,
// boar smokehouse & butcher, oak-bark tannery, and highland crater/pass boat jetty.

/* 1. tv_forum_macellum: Gallo-Izani arched market hall (magos / macellum) with central spiral kiosk */
defBuilding({
 key:'tv_forum_macellum',
 name:'Gallo-Izani magos market hall',
 seed:9381,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.65,
 w:21.2,
 d:17.6,
 h:12.6,
 tags:{types:['market','shop'],wealth:'middle',style:TV_STYLES.izani,role:'market',job:'trading',lit:true},
 build(){
  tvBindRec(DEFS.tv_forum_macellum);
  const py=.58,wh=4.65;
  W(0,0,-.6,0,()=>{
   tvPlinth(18.8,13.6,py,{style:'izani'});
   tvHollowBox(18.4,13.2,py,wh,{
    t:.48,mode:'izani',
    front:[
     {x:0,y:py,w:2.35,h:3.65,kind:'door'},
     {x:-5.6,y:py+1.25,w:1.35,h:1.75,kind:'window',glassKind:'lit'},
     {x:5.6,y:py+1.25,w:1.35,h:1.75,kind:'window',glassKind:'lit'}
    ],
    back:[{x:-4.8,y:py+1.35,w:1.20,h:1.65,kind:'window',glassKind:'lit'},{x:4.8,y:py+1.35,w:1.20,h:1.65,kind:'window',glassKind:'lit'}],
    left:[{x:0,y:py+1.35,w:1.25,h:1.65,kind:'window',glassKind:'lit'}],
    right:[{x:0,y:py+1.35,w:1.25,h:1.65,kind:'window',glassKind:'lit'}]
   });
   tvPortal(0,py,6.42,0,2.28,3.65,{style:'izani',name:'macellum-door'});
   tvPitchedRoof(18.6,13.4,py+wh,3.05,{mk:'pantile',col:P('pantile')});
   W(0,0,7.85,0,()=>{
    box('mosaic',0,0,-.5,18.4,py,2.2,P('mosaic'));
    tvIzaniArcade(17.8,py,3.95,5,{});
   });
   tvLeanToRoof(18.8,6.55,8.10,py+4.55,py+3.97,{mk:'pantile',col:P('pantile'),eave:.40});
   FURNISH('talovolci_trade_stall',-5.2,py+.02,-2.2,0);
   FURNISH('talovolci_trade_display',5.2,py+.02,-2.2,0);
   FURNISH('talovolci_works_weigh_scale',0,py+.02,-3.8,0);
   FURNISH('talovolci_trade_barrel',-6.8,py+.02,2.4,PI*.5);
   tvLamp(0,py+2.6,0,true);
  });
  tvStair(0,8.15,0,py,PI,{w:3.2,run:1.2,mk:'ashlar'});
  tvWalkTarget('approach',0,0,9.05,{outside:true});
  tvWalkTarget('market-floor',0,py,-.6,{});
 }
});

/* 2. tv_plaid_dyeworks: weld-yellow, woad-blue & madder-red checked wool weaving & dye hall */
defBuilding({
 key:'tv_plaid_dyeworks',
 name:'Checked plaid loom and woad-madder dyeworks',
 seed:9382,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.15,
 w:17.2,
 d:14.8,
 h:10.6,
 tags:{types:['industry','shop'],wealth:'middle',style:TV_STYLES.gaulish,role:'workshop',job:'weaving',lit:true},
 build(){
  tvBindRec(DEFS.tv_plaid_dyeworks);
  const py=.46,wh=4.15;
  W(-2.2,0,-.45,0,()=>{
   tvPlinth(11.6,11.2,py,{});
   tvHollowBox(11.2,10.8,py,wh,{
    t:.44,mode:'daub',
    front:[{x:0,y:py,w:1.95,h:3.30,kind:'door'},{x:-3.4,y:py+1.30,w:1.05,h:1.45,kind:'window',glassKind:'lit'}],
    back:[{x:0,y:py+1.35,w:1.10,h:1.45,kind:'window',glassKind:'lit'}],
    left:[{x:0,y:py+1.35,w:1.0,h:1.40,kind:'window',glassKind:'lit'}],
    right:[{x:0,y:py+1.35,w:1.0,h:1.40,kind:'window',glassKind:'lit'}]
   });
   tvPortal(0,py,5.22,0,1.90,3.30,{name:'dyeworks-door'});
   tvPitchedRoof(11.4,11.0,py+wh,3.05,{mk:'thatch',col:P('thatch')});
   FURNISH('talovolci_poor_loom',-3.6,py+.02,-2.4,PI*.5);
   FURNISH('talovolci_trade_vat',2.8,py+.02,-2.6,0);
   FURNISH('talovolci_court_hanging',0,py+.02,-4.8,0);
   FURNISH('talovolci_common_shelf',3.8,py+.02,1.6,-PI*.5);
   tvLamp(0,py+2.1,0,true);
  });
  /* Outdoor stone dye-vats (weld, woad, madder) & stretched tartan cloth drying frames on +X */
  svNoWalk(()=>{
   box('paving',5.4,0,-.45,4.2,.28,9.8,P('paving'));
   const cols=[0xd8b636,0x325088,0xa6382a];
   for(let k=0;k<3;k++){
    const vz=-3.2+k*2.6;
    cyl('granite',5.2,.28,vz,.82,.72,P('granite'),12,.78,false);
    cyl('plain',5.2,.96,vz,.68,.06,cols[k],12,.68,false);
   }
   pole('oak',[6.8,.28,-3.6],[6.8,2.65,-3.6],.07,P('oakDark'),6);
   pole('oak',[6.8,.28,3.2],[6.8,2.65,3.2],.07,P('oakDark'),6);
   beam('oak',[6.8,2.55,-3.6],[6.8,2.55,3.2],.05,P('oak'),true,6);
   withCloth(clothHang(1.65,.06),()=>box('tartan',6.8,.85,-.2,.02,1.65,5.8,P('tartan')));
  });
  tvStair(-2.2,5.85,0,py,PI,{w:2.4,run:.95});
  tvWalkTarget('approach',-2.2,0,6.65,{outside:true});
  tvWalkTarget('loom-hall',-2.2,py,-.45,{});
 }
});

/* 3. tv_mead_brewhouse: honey-mead & highland barley-ale roundhouse brewhouse */
defBuilding({
 key:'tv_mead_brewhouse',
 name:'Honey-mead and barley-ale brewhouse',
 seed:9383,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.20,
 w:15.4,
 d:16.4,
 h:11.6,
 tags:{types:['industry','tavern'],wealth:'middle',style:TV_STYLES.gaulish,role:'brewery',job:'brewing',lit:true},
 build(){
  tvBindRec(DEFS.tv_mead_brewhouse);
  const py=.46,wh=4.20,R=5.65;
  W(0,0,-.5,0,()=>{
   tvRoundPlinth(R,py,{});
   tvHollowRound(R,py,wh,{mode:'daub',doorW:1.95,doorH:3.30,doorName:'brewhouse-door'});
   tvConicalRoof(R,py+wh,4.65,{mk:'thatch',col:P('thatch'),plinthY:py});
   FURNISH('talovolci_common_ale_vat',-2.4,py+.02,-1.8,0);
   FURNISH('talovolci_trade_still',2.4,py+.02,-1.8,0);
   FURNISH('talovolci_common_cauldron',0,py+.02,0,0);
   FURNISH('talovolci_trade_barrel',0,py+.02,-3.4,0);
   tvLamp(0,py+1.9,0,true);
  });
  tvStair(0,R+1.75,0,py,PI,{w:2.5,run:.95});
  tvWalkTarget('approach',0,0,R+2.55,{outside:true});
  tvWalkTarget('brewhouse',0,py,-.5,{});
 }
});

/* 4. tv_bakery: domed clay-and-granite oat & barley bread-oven bakehouse */
defBuilding({
 key:'tv_bakery',
 name:'Highland oat-and-barley bakehouse',
 seed:9384,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.05,
 w:13.8,
 d:14.2,
 h:10.4,
 tags:{types:['shop','industry'],wealth:'middle',style:TV_STYLES.gaulish,role:'bakery',job:'baking',lit:true},
 build(){
  tvBindRec(DEFS.tv_bakery);
  const py=.44,wh=4.05;
  W(0,0,-.45,0,()=>{
   tvPlinth(11.4,11.0,py,{});
   tvHollowBox(11.0,10.6,py,wh,{
    t:.46,mode:'daub',
    front:[{x:0,y:py,w:1.92,h:3.28,kind:'door'},{x:3.2,y:py+1.25,w:1.05,h:1.45,kind:'window',glassKind:'lit'}],
    back:[{x:0,y:py+1.35,w:.95,h:1.38,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+1.35,w:.92,h:1.38,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.35,w:.92,h:1.38,kind:'window',glassKind:'amber'}]
   });
   tvPortal(0,py,5.12,0,1.88,3.28,{name:'bakery-door'});
   tvPitchedRoof(11.2,10.8,py+wh,2.95,{mk:'slate',col:P('slate')});
   tvChimney(-3.4,py+wh,-3.2,2.25,{});
   FURNISH('talovolci_works_bread_oven',-3.0,py+.02,-3.0,0);
   FURNISH('talovolci_common_low_table',1.8,py+.02,-.6,0);
   FURNISH('talovolci_trade_bin',3.6,py+.02,-2.8,-PI*.5);
   FURNISH('talovolci_common_shelf',-3.8,py+.02,1.6,PI*.5);
   tvLamp(0,py+2.0,0,true);
  });
  tvStair(0,5.65,0,py,PI,{w:2.4,run:.92});
  tvWalkTarget('approach',0,0,6.45,{outside:true});
  tvWalkTarget('bakehouse',0,py,-.45,{});
 }
});

/* 5. tv_butcher_smokehouse: boar-carving hall & conical peat-smoke curing house */
defBuilding({
 key:'tv_butcher_smokehouse',
 name:'Boar butcher and peat-smoke curing hall',
 seed:9385,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.05,
 w:15.8,
 d:13.8,
 h:10.4,
 tags:{types:['shop','industry'],wealth:'middle',style:TV_STYLES.gaulish,role:'butcher',job:'butchery',lit:true},
 build(){
  tvBindRec(DEFS.tv_butcher_smokehouse);
  const py=.44,wh=4.05;
  W(-2.0,0,-.4,0,()=>{
   tvPlinth(10.6,10.4,py,{});
   tvHollowBox(10.2,10.0,py,wh,{
    t:.46,mode:'daub',
    front:[{x:0,y:py,w:1.92,h:3.28,kind:'door'},{x:-3.0,y:py+1.30,w:.95,h:1.40,kind:'window',glassKind:'amber'}],
    back:[{x:0,y:py+1.35,w:.95,h:1.38,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+1.35,w:.92,h:1.38,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.35,w:.92,h:1.38,kind:'window',glassKind:'amber'}]
   });
   tvPortal(0,py,4.82,0,1.88,3.28,{name:'butcher-door'});
   tvPitchedRoof(10.4,10.2,py+wh,2.85,{mk:'thatch',col:P('thatch')});
   FURNISH('talovolci_works_butcher_block',0,py+.02,-1.2,0);
   FURNISH('talovolci_works_meat_rack',-3.4,py+.02,-2.2,PI*.5);
   FURNISH('talovolci_trade_larder',3.4,py+.02,-2.2,-PI*.5);
   FURNISH('talovolci_trade_barrel',3.2,py+.02,1.8,-PI*.5);
   tvLamp(0,py+2.0,0,true);
  });
  /* Conical stone-and-turf smokehouse tower on +X */
  svNoWalk(()=>{
   cyl('granite',5.2,0,-.4,2.05,3.25,P('granite'),12,1.95,false);
   cone('slate',5.2,3.25,-.4,2.25,2.35,P('slate'),12);
   if(typeof SMOKES!=='undefined'){
    const sp=new THREE.Vector3(5.2,5.65,-.4).applyMatrix4(CM);
    SMOKES.push({x:sp.x,y:sp.y,z:sp.z,s:.6});
   }
  });
  tvStair(-2.0,5.45,0,py,PI,{w:2.4,run:.9});
  tvWalkTarget('approach',-2.0,0,6.25,{outside:true});
  tvWalkTarget('butcher-floor',-2.0,py,-.4,{});
 }
});

/* 6. tv_tannery: oak-bark hide tannery & shield-leather currier shed */
defBuilding({
 key:'tv_tannery',
 name:'Oak-bark hide and shield-leather tannery',
 seed:9386,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:3.95,
 w:16.4,
 d:13.8,
 h:9.8,
 tags:{types:['industry'],wealth:'poor',style:TV_STYLES.gaulish,role:'tannery',job:'tanning',lit:true},
 build(){
  tvBindRec(DEFS.tv_tannery);
  const py=.42,wh=3.95;
  W(-2.2,0,-.4,0,()=>{
   tvPlinth(10.4,10.2,py,{});
   tvHollowBox(10.0,9.8,py,wh,{
    t:.44,mode:'daub',
    front:[{x:0,y:py,w:1.88,h:3.25,kind:'door'},{x:-2.8,y:py+1.35,w:.90,h:1.35,kind:'window',glassKind:'amber'}],
    back:[{x:0,y:py+1.35,w:.92,h:1.35,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+1.35,w:.88,h:1.35,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.35,w:.88,h:1.35,kind:'window',glassKind:'amber'}]
   });
   tvPortal(0,py,4.72,0,1.85,3.25,{name:'tannery-door'});
   tvPitchedRoof(10.2,10.0,py+wh,2.75,{mk:'thatch',col:P('thatchMoss')});
   FURNISH('talovolci_trade_vat',-2.8,py+.02,-2.2,0);
   FURNISH('talovolci_trade_press',2.8,py+.02,-2.2,0);
   FURNISH('talovolci_poor_rack',3.4,py+.02,1.6,-PI*.5);
   FURNISH('talovolci_poor_stool',0,py+.02,.6,0);
   tvLamp(0,py+2.0,0,true);
  });
  /* Sunken stone oak-bark tanning pits on +X */
  svNoWalk(()=>{
   box('paving',5.2,0,-.4,4.2,.26,9.4,P('paving'));
   for(const sz of [-2.6,1.8]){
    box('granite',5.2,.26,sz,3.2,.56,3.4,P('granite'));
    box('tarred',5.2,.76,sz,2.6,.06,2.8,P('oakDark'));
   }
  });
  tvStair(-2.2,5.35,0,py,PI,{w:2.3,run:.88});
  tvWalkTarget('approach',-2.2,0,6.15,{outside:true});
  tvWalkTarget('tannery',-2.2,py,-.4,{});
 }
});

/* 7. tv_lake_pass_jetty: highland lake-pass timber quay, boat-shed & fish-smoking rack */
defBuilding({
 key:'tv_lake_pass_jetty',
 name:'Highland lake-pass curragh quay and fish-shed',
 seed:9387,
 cls:'building',
 cut:true,
 giant:true,
 shore:true,
 vaultH:3.95,
 w:16.8,
 d:16.4,
 h:9.8,
 tags:{types:['infrastructure','industry'],wealth:'poor',style:TV_STYLES.gaulish,role:'quay',job:'fishing',lit:true},
 build(){
  tvBindRec(DEFS.tv_lake_pass_jetty);
  const py=.48,wh=3.95;
  W(0,0,1.4,0,()=>{
   tvPlinth(11.6,9.8,py,{});
   tvHollowBox(11.2,9.4,py,wh,{
    t:.44,mode:'daub',
    front:[{x:0,y:py,w:1.95,h:3.28,kind:'door'},{x:-3.2,y:py+1.30,w:.92,h:1.38,kind:'window',glassKind:'amber'}],
    back:[{x:0,y:py,w:1.90,h:3.25,kind:'door'}],
    left:[{x:0,y:py+1.35,w:.90,h:1.35,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.35,w:.90,h:1.35,kind:'window',glassKind:'amber'}]
   });
   tvPortal(0,py,4.52,0,1.90,3.28,{name:'jetty-front-door'});
   tvPortal(0,py,-4.52,PI,1.86,3.25,{name:'jetty-quay-door'});
   tvPitchedRoof(11.4,9.6,py+wh,2.85,{mk:'thatch',col:P('thatch')});
   FURNISH('talovolci_works_hull_stocks',-2.6,py+.02,0,PI*.5);
   FURNISH('talovolci_works_meat_rack',3.2,py+.02,-1.8,-PI*.5);
   FURNISH('talovolci_trade_barrel',3.4,py+.02,1.8,-PI*.5);
   FURNISH('talovolci_poor_baskets',-3.4,py+.02,2.2,PI*.5);
   tvLamp(0,py+2.0,0,true);
  });
  /* Timber pile pier extending north (-Z) over the lake edge */
  box('oak',0,0,-5.4,4.8,py,4.2,P('oak'));
  svNoWalk(()=>{
   for(const sx of [-2.0,2.0])for(const sz of [-4.2,-7.0]){
    cyl('tarred',sx,0,sz,.18,py+.65,P('tarred'),8,.18,false);
   }
  });
  tvStair(0,6.65,0,py,PI,{w:2.4,run:.95});
  tvWalkTarget('approach',0,0,7.45,{outside:true});
  tvWalkTarget('boathouse',0,py,1.4,{});
 }
});
