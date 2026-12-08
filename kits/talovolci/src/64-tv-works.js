/* prefix: tv */
// ================================================================= TALOVOLCI HIGHLAND EXTRACTIVE & HEAVY CRAFT WORKS
// Highland bloomery & bronze smithy, cloud-oak ship-timber sawmill, cliff-lung skin ropewalk, stream placer-tin sluice,
// Godstep Step-4 salt playa evaporator, granite/ashlar stonecutters yard, and timbered copper/silver mine adit.

/* 1. tv_bloomery_smithy: double-hearth highland iron bloomery & La Tene bronze-casting smithy */
defBuilding({
 key:'tv_bloomery_smithy',
 name:'Highland iron bloomery and bronze smithy',
 seed:9371,
 variants:2,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.25,
 w:16.8,
 d:15.4,
 h:11.6,
 tags:{types:['industry','shop'],wealth:'middle',style:TV_STYLES.gaulish,role:'smithy',job:'smithing',lit:true},
 build(o){
  const v=(o&&o.v)|0;
  tvBindRec(DEFS.tv_bloomery_smithy);
  const py=.46,wh=4.25;
  W(-1.8,0,-.45,0,()=>{
   tvPlinth(11.6,11.6,py,{});
   tvHollowBox(11.2,11.2,py,wh,{
    t:.50,mode:v?'murus':'basalt',
    front:[
     {x:0,y:py,w:2.05,h:3.35,kind:'door'},
     {x:-3.4,y:py+1.35,w:.95,h:1.40,kind:'window',glassKind:'amber'}
    ],
    back:[{x:0,y:py+1.40,w:1.0,h:1.40,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+1.40,w:.95,h:1.40,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.40,w:.95,h:1.40,kind:'window',glassKind:'amber'}]
   });
   tvPortal(0,py,5.42,0,2.0,3.35,{name:'smithy-door'});
   tvPitchedRoof(11.4,11.4,py+wh,3.05,{mk:'slate',col:P('slate')});
   tvChimney(-3.6,py+wh,-3.4,2.45,{});
   FURNISH('talovolci_trade_forge',-3.4,py+.02,-3.4,0);
   FURNISH('talovolci_trade_anvil',0,py+.02,-1.2,0);
   FURNISH('talovolci_trade_weapon_rack',3.8,py+.02,-2.2,-PI*.5);
   FURNISH('talovolci_trade_grindstone',3.6,py+.02,1.8,-PI*.5);
   tvLamp(-2.8,py+1.8,-2.8,true);
  });
  /* Outdoor conical clay-and-basalt bloomery shaft furnace on +X */
  svNoWalk(()=>{
   box('paving',5.4,0,-.45,3.8,.32,8.6,P('paving'));
   cyl('basalt',5.4,.32,-1.6,1.25,1.15,P('basalt'),12,1.15,false);
   cyl('daub',5.4,1.47,-1.6,1.12,2.15,P('daub'),12,.68,false);
   cone('glow',5.4,3.62,-1.6,.48,.45,P('flame'),10);
   if(typeof SMOKES!=='undefined'){
    const sp=new THREE.Vector3(5.4,4.1,-1.6).applyMatrix4(CM);
    SMOKES.push({x:sp.x,y:sp.y,z:sp.z,s:.85});
   }
  });
  tvStair(-1.8,6.05,0,py,PI,{w:2.5,run:.95});
  tvWalkTarget('approach',-1.8,0,6.85,{outside:true});
  tvWalkTarget('forge-floor',-1.8,py,-.45,{});
 }
});

/* 2. tv_ship_timber_mill: Spirladunon cloud-oak ship-timber sawmill & log-flume yard (PROPOSAL-GUARI-TALOVOLCI.md) */
defBuilding({
 key:'tv_ship_timber_mill',
 name:'Cloud-oak ship-timber water sawmill',
 seed:9372,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.35,
 w:19.6,
 d:15.8,
 h:11.8,
 tags:{types:['industry'],wealth:'middle',style:TV_STYLES.gaulish,role:'mill',job:'carpentry',lit:true},
 build(){
  tvBindRec(DEFS.tv_ship_timber_mill);
  const py=.52,wh=4.35;
  W(-1.8,0,-.45,0,()=>{
   tvPlinth(13.8,11.6,py,{});
   tvHollowBox(13.4,11.2,py,wh,{
    t:.44,mode:'daub',
    front:[
     {x:0,y:py,w:2.15,h:3.40,kind:'door'},
     {x:-4.2,y:py+1.35,w:1.05,h:1.45,kind:'window',glassKind:'amber'},
     {x:4.2,y:py+1.35,w:1.05,h:1.45,kind:'window',glassKind:'amber'}
    ],
    back:[{x:0,y:py+1.40,w:1.10,h:1.45,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+1.40,w:1.0,h:1.40,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.40,w:1.0,h:1.40,kind:'window',glassKind:'amber'}]
   });
   tvPortal(0,py,5.42,0,2.10,3.40,{name:'sawmill-door'});
   tvPitchedRoof(13.6,11.4,py+wh,3.15,{mk:'thatch',col:P('thatch')});
   FURNISH('talovolci_trade_lathe',-3.4,py+.02,-2.4,0);
   FURNISH('talovolci_works_hull_stocks',2.2,py+.02,-.6,0);
   FURNISH('talovolci_common_chest',-4.8,py+.02,2.2,PI*.5);
   FURNISH('talovolci_poor_stool',-1.2,py+.02,1.6,0);
   tvLamp(0,py+2.2,0,true);
  });
  /* Spoked overshot timber millwheel, grounded stone flume piers & stacked ship-keel logs on +X */
  svNoWalk(()=>{
   box('granite',6.4,0,-.45,3.2,.85,10.8,P('granite'));
   WX(5.3,2.45,-.45,0,0,PI*.5,()=>{
    ring('oak',0,0,0,1.88,.14,P('oakDark'),PI*.5,0,0,16);
    cyl('iron',0,-.36,0,.22,.72,P('iron'),10,.22,false);
    for(let s=0;s<8;s++){
     const a=s*(TAU/8);
     pole('oak',[0,0,0],[Math.cos(a)*1.82,0,Math.sin(a)*1.82],.055,P('oak'),6);
    }
    for(let p=0;p<12;p++){
     const a=p*(TAU/12);
     box('oak',Math.cos(a)*1.90,0,Math.sin(a)*1.90,.32,.46,.07,P('oakPale'),-a);
    }
   });
   for(const fz of [-5.4,-1.0])box('granite',6.6,.85,fz,1.15,3.10,.95,P('granite'));
   box('oak',6.6,3.95,-3.2,1.4,.32,5.6,P('oak'));
   for(let k=0;k<3;k++){
    pole('oak',[6.8,.95+k*.36,1.2],[6.8,.95+k*.36,4.8],.18,P('oak'),8);
   }
  });
  tvStair(-1.8,6.05,0,py,PI,{w:2.5,run:1.0});
  tvWalkTarget('approach',-1.8,0,6.85,{outside:true});
  tvWalkTarget('saw-hall',-1.8,py,-.45,{});
 }
});

/* 3. tv_lung_ropewalk: Clivobredos cliff-lung skin ropewalk & twisting hall */
defBuilding({
 key:'tv_lung_ropewalk',
 name:'Cliff-lung skin ropewalk hall',
 seed:9373,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.05,
 w:22.4,
 d:11.6,
 h:10.2,
 tags:{types:['industry'],wealth:'middle',style:TV_STYLES.gaulish,role:'workshop',job:'ropemaking',lit:true},
 build(){
  tvBindRec(DEFS.tv_lung_ropewalk);
  const py=.44,wh=4.05;
  W(0,0,-.35,0,()=>{
   tvPlinth(20.2,8.4,py,{});
   tvHollowBox(19.8,8.0,py,wh,{
    t:.44,mode:'daub',
    front:[
     {x:0,y:py,w:1.95,h:3.28,kind:'door'},
     {x:-6.2,y:py+1.30,w:1.15,h:1.40,kind:'window',glassKind:'amber'},
     {x:6.2,y:py+1.30,w:1.15,h:1.40,kind:'window',glassKind:'amber'}
    ],
    back:[
     {x:-5.6,y:py+1.35,w:1.10,h:1.38,kind:'window',glassKind:'amber'},
     {x:5.6,y:py+1.35,w:1.10,h:1.38,kind:'window',glassKind:'amber'}
    ],
    left:[{x:0,y:py+1.35,w:.95,h:1.38,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.35,w:.95,h:1.38,kind:'window',glassKind:'amber'}]
   });
   tvPortal(0,py,3.82,0,1.90,3.28,{name:'ropewalk-door'});
   tvPitchedRoof(20.0,8.2,py+wh,2.75,{mk:'thatch',col:P('thatchMoss')});
   /* Stretched lung-skin cable strands along the interior ceiling */
   svNoWalk(()=>{
    for(const dz of [-1.4,1.4]){
     pole('wicker',[-9.5,py+2.85,dz],[9.5,py+2.85,dz],.035,P('wicker'),6);   // wall to wall: the walls' inner faces are at +-9.46
    }
   });
   FURNISH('talovolci_trade_lathe',-7.2,py+.02,0,PI*.5);
   FURNISH('talovolci_trade_press',7.2,py+.02,0,-PI*.5);
   FURNISH('talovolci_common_low_table',-2.6,py+.02,-1.8,0);
   FURNISH('talovolci_trade_barrel',3.2,py+.02,-2.2,0);
   tvLamp(0,py+2.2,0,true);
  });
  tvStair(0,4.55,0,py,PI,{w:2.4,run:.9});
  tvWalkTarget('approach',0,0,5.35,{outside:true});
  tvWalkTarget('ropewalk',0,py,-.35,{});
 }
});

/* 4. tv_placer_tin_sluice: Daridel highland stream placer-tin & gold sluice assay house */
defBuilding({
 key:'tv_placer_tin_sluice',
 name:'Daridel placer-tin sluice and assay house',
 seed:9374,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:3.95,
 w:16.4,
 d:13.8,
 h:9.8,
 tags:{types:['industry'],wealth:'poor',style:TV_STYLES.gaulish,role:'mine',job:'mining',lit:true},
 build(){
  tvBindRec(DEFS.tv_placer_tin_sluice);
  const py=.42,wh=3.95;
  W(-2.2,0,-.35,0,()=>{
   tvPlinth(10.2,10.2,py,{});
   tvHollowBox(9.8,9.8,py,wh,{
    t:.46,mode:'basalt',
    front:[
     {x:0,y:py,w:1.88,h:3.25,kind:'door'},
     {x:-2.8,y:py+1.35,w:.88,h:1.35,kind:'window',glassKind:'amber'}
    ],
    back:[{x:0,y:py+1.35,w:.92,h:1.35,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+1.35,w:.88,h:1.35,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.35,w:.88,h:1.35,kind:'window',glassKind:'amber'}]
   });
   tvPortal(0,py,4.72,0,1.85,3.25,{name:'assay-door'});
   tvPitchedRoof(10.0,10.0,py+wh,2.85,{mk:'slate',col:P('slate')});
   FURNISH('talovolci_works_weigh_scale',0,py+.02,-2.6,0);
   FURNISH('talovolci_trade_forge',-2.8,py+.02,-2.8,0);
   FURNISH('talovolci_common_chest',2.8,py+.02,-2.2,-PI*.5);
   FURNISH('talovolci_poor_stool',0,py+.02,.6,PI);
   tvLamp(0,py+2.0,0,true);
  });
  /* Sloped timber riffle sluice trough & fleece gold-catching mats on +X (pitched along Z via rx = +0.14) */
  svNoWalk(()=>{
   box('granite',5.0,0,-.35,4.2,.32,10.8,P('granite'));
   WX(5.0,1.25,-.35,0,.14,0,()=>{
    box('oak',0,0,0,1.35,.28,9.6,P('oakDark'));
    for(let r=0;r<8;r++)box('oak',0,.26,-3.8+r*1.05,1.18,.08,.12,P('oakPale'));
   });
   for(const [sz,ph] of [[-3.95,1.76],[-.35,1.26],[3.25,.76]]){
    pole('oak',[4.35,.32,sz],[4.35,ph,sz],.08,P('oakDark'),6);
    pole('oak',[5.65,.32,sz],[5.65,ph,sz],.08,P('oakDark'),6);
   }
  });
  tvStair(-2.2,5.35,0,py,PI,{w:2.3,run:.88});
  tvWalkTarget('approach',-2.2,0,6.15,{outside:true});
  tvWalkTarget('assay-room',-2.2,py,-.35,{});
 }
});

/* 5. tv_godstep_salt_pans: Step-4 Godostepos salt-playa boiling house & brine pans */
defBuilding({
 key:'tv_godstep_salt_pans',
 name:'Godstep brine-pan salt works',
 seed:9375,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:3.95,
 w:17.8,
 d:14.6,
 h:9.8,
 tags:{types:['industry'],wealth:'middle',style:TV_STYLES.murus,role:'saltworks',job:'salt',lit:true},
 build(){
  tvBindRec(DEFS.tv_godstep_salt_pans);
  const py=.42,wh=3.95;
  W(-3.0,0,-.4,0,()=>{
   tvPlinth(10.4,10.6,py,{mk:'basalt'});
   tvHollowBox(10.0,10.2,py,wh,{
    t:.48,mode:'basalt',
    front:[{x:0,y:py,w:1.90,h:3.25,kind:'door'},{x:-3.0,y:py+1.35,w:.88,h:1.35,kind:'window',glassKind:'amber'}],
    back:[{x:0,y:py+1.35,w:.92,h:1.35,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+1.35,w:.88,h:1.35,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.35,w:.88,h:1.35,kind:'window',glassKind:'amber'}]
   });
   tvPortal(0,py,4.92,0,1.86,3.25,{name:'salt-house-door'});
   tvPitchedRoof(10.2,10.4,py+wh,2.85,{mk:'slate',col:P('slate')});
   tvChimney(-3.2,py+wh,-3.0,2.15,{});
   FURNISH('talovolci_common_cauldron',0,py+.02,-1.6,0);
   FURNISH('talovolci_trade_bin',3.2,py+.02,-2.6,-PI*.5);
   FURNISH('talovolci_poor_baskets',-3.2,py+.02,1.6,PI*.5);
   FURNISH('talovolci_poor_stool',.8,py+.02,1.2,0);
   tvLamp(0,py+2.0,0,true);
  });
  /* Two shallow basalt-kerbed solar salt evaporation pans on +X */
  svNoWalk(()=>{
   for(const sz of [-2.8,2.2]){
    box('basalt',5.4,0,sz,5.2,.34,4.4,P('basalt'));
    box('marble',5.4,.32,sz,4.6,.06,3.8,P('marble'));
   }
  });
  tvStair(-3.0,5.55,0,py,PI,{w:2.3,run:.9});
  tvWalkTarget('approach',-3.0,0,6.35,{outside:true});
  tvWalkTarget('boiling-room',-3.0,py,-.4,{});
 }
});

/* 6. tv_quarry_yard: Gallo-Izani ashlar & Ogham-stele stonecutters lodge */
defBuilding({
 key:'tv_quarry_yard',
 name:'Highland stonecutters and Ogham-mason yard',
 seed:9376,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:3.95,
 w:16.8,
 d:14.2,
 h:9.8,
 tags:{types:['industry'],wealth:'middle',style:TV_STYLES.izani,role:'quarry',job:'quarrying',lit:true},
 build(){
  tvBindRec(DEFS.tv_quarry_yard);
  const py=.44,wh=3.95;
  W(-2.4,0,-.35,0,()=>{
   tvPlinth(10.4,10.2,py,{style:'izani'});
   tvHollowBox(10.0,9.8,py,wh,{
    t:.48,mode:'izani',
    front:[{x:0,y:py,w:1.92,h:3.28,kind:'door'},{x:-3.0,y:py+1.35,w:.92,h:1.38,kind:'window',glassKind:'amber'}],
    back:[{x:0,y:py+1.35,w:.92,h:1.38,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+1.35,w:.90,h:1.38,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.35,w:.90,h:1.38,kind:'window',glassKind:'amber'}]
   });
   tvPortal(0,py,4.72,0,1.88,3.28,{style:'izani',name:'mason-door'});
   tvPitchedRoof(10.2,10.0,py+wh,2.65,{mk:'pantile',col:P('pantile')});
   FURNISH('talovolci_works_quarry_block',0,py+.02,-1.8,0);
   FURNISH('talovolci_trade_grindstone',-3.2,py+.02,-2.2,PI*.5);
   FURNISH('talovolci_common_chest',3.2,py+.02,-2.2,-PI*.5);
   FURNISH('talovolci_poor_stool',1.2,py+.02,1.2,PI);
   tvLamp(0,py+2.0,0,true);
  });
  /* Timber shear-legs A-frame crane & rough granite/sandstone blocks on +X */
  svNoWalk(()=>{
   box('paving',5.2,0,-.35,4.4,.24,9.6,P('paving'));
   pole('oak',[3.8,.24,-2.2],[5.2,4.65,-.35],.11,P('oakDark'),8);
   pole('oak',[6.6,.24,-2.2],[5.2,4.65,-.35],.11,P('oakDark'),8);
   pole('oak',[5.2,.24,2.8],[5.2,4.65,-.35],.11,P('oakDark'),8);
   box('ashlar',5.2,.24,-.35,1.45,1.05,1.85,P('ashlar'));
   box('granite',5.4,.24,2.2,1.25,.85,1.35,P('granite'));
  });
  tvStair(-2.4,5.35,0,py,PI,{w:2.3,run:.9,mk:'ashlar'});
  tvWalkTarget('approach',-2.4,0,6.15,{outside:true});
  tvWalkTarget('mason-lodge',-2.4,py,-.35,{});
 }
});

/* 7. tv_mine_adit: timbered highland copper, silver & sulfur adit headhouse */
defBuilding({
 key:'tv_mine_adit',
 name:'Timbered highland copper and silver minehead',
 seed:9377,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.05,
 w:15.8,
 d:14.8,
 h:10.4,
 tags:{types:['industry'],wealth:'poor',style:TV_STYLES.murus,role:'mine',job:'mining',lit:true},
 build(){
  tvBindRec(DEFS.tv_mine_adit);
  const py=.44,wh=4.05;
  W(0,0,-.45,0,()=>{
   tvPlinth(12.8,11.0,py,{});
   tvHollowBox(12.4,10.6,py,wh,{
    t:.56,mode:'murus',
    front:[
     {x:0,y:py,w:2.10,h:3.35,kind:'door'},
     {x:-3.8,y:py+1.35,w:.88,h:1.35,kind:'window',glassKind:'amber'},
     {x:3.8,y:py+1.35,w:.88,h:1.35,kind:'window',glassKind:'amber'}
    ],
    back:[{x:0,y:py+1.40,w:.92,h:1.35,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+1.40,w:.88,h:1.35,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.40,w:.88,h:1.35,kind:'window',glassKind:'amber'}]
   });
   tvPortal(0,py,5.12,0,2.05,3.35,{name:'minehead-door'});
   tvPitchedRoof(12.6,10.8,py+wh,3.05,{mk:'slate',col:P('slate')});
   /* Heavy oak headframe collar & ore-skip bin */
   FURNISH('talovolci_trade_bin',-3.8,py+.02,-2.6,PI*.5);
   FURNISH('talovolci_works_weigh_scale',3.6,py+.02,-2.4,-PI*.5);
   FURNISH('talovolci_common_light_stand',0,py+.02,-3.2,0);
   FURNISH('talovolci_poor_stool',-1.4,py+.02,.8,0);
   tvLamp(0,py+2.1,0,true);
  });
  tvStair(0,5.65,0,py,PI,{w:2.5,run:.95});
  tvWalkTarget('approach',0,0,6.45,{outside:true});
  tvWalkTarget('adit-hall',0,py,-.45,{});
 }
});
