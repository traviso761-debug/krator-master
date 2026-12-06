/* prefix: vr */
// ================================================================= VRIVOLCI RILLE-FORGES & EXTRACTIVE WORKS
// Hollow-Way four-arm waterwheel rille-forge (uses vrivolci_hero_four_arm_forge), madder-weld-woad basalt dyeworks,
// sprawl-oak cork & cedar sawmill, columnar flood-basalt quarry, lava-tube iron/copper mine, and Step-seep salt pans.

/* 1. vr_rille_water_forge: signature Clodosriba & Hollow-Way waterwheel rille-forge for four-armed Giant smiths */
defBuilding({
 key:'vr_rille_water_forge',
 name:'Hollow-Way four-arm waterwheel rille-forge',
 seed:9571,
 variants:2,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.65,
 w:21.4,
 d:16.8,
 h:14.6,
 tags:{types:['industry','shop'],wealth:'middle',style:VR_STYLES.shumariGaul,role:'smithy',job:'smithing',landmark:true,lit:true},
 build(o){
  const v=(o&&o.v)|0;
  vrBindRec(DEFS.vr_rille_water_forge);
  const py=.68,wh=5.65;
  W(-2.2,0,-.6,0,()=>{
   vrIshigakiPlinth(14.6,12.2,py,{});
   vrHollowBox(14.2,11.8,py,wh,{
    t:.60,mode:v?'dalab-gaul':'ablaq-murus',
    front:[
     {x:-1.4,y:py,w:2.52,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.5,y:py,w:1.32,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-4.8,y:py+2.05,w:1.05,h:1.65,kind:'window',glassKind:'lit'}
    ],
    back:[{x:0,y:py+2.15,w:1.15,h:1.70,kind:'window',glassKind:'lit'}],
    left:[{x:0,y:py+2.15,w:1.05,h:1.65,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.15,w:1.05,h:1.65,kind:'window',glassKind:'lit'}]
   });
   vrDualPortal(-1.4,2.5,py,5.72,{giantName:'forge-giant-door',humanName:'forge-freedman-door'});
   vrGaulGableRoof(14.4,12.0,py+wh,3.85,{mk:'slate',col:P('slate')});
   vrChimney(-4.6,py+wh,-3.6,2.85);
   FURNISH('vrivolci_hero_four_arm_forge',0,py+.02,-.8,0);
   FURNISH('vrivolci_trade_forge',-4.4,py+.02,-3.6,0);
   FURNISH('vrivolci_trade_weapon_rack',4.8,py+.02,-2.6,-PI*.5);
   FURNISH('vrivolci_trade_grindstone',4.4,py+.02,1.8,-PI*.5);
   vrWarmLamp(-3.8,py+2.4,-3.0,true);
  });
  /* Massive 4.6 m spoked overshot basalt-flume rille waterwheel driving trip-hammers on +X */
  svNoWalk(()=>{
   box('basalt',7.2,0,-.6,3.4,1.05,11.4,P('basaltDark'));
   WX(5.8,3.05,-.6,0,0,PI*.5,()=>{
    ring('cedar',0,0,0,2.18,.16,P('cedarDark'),PI*.5,0,0,16);
    cyl('iron',0,-.42,0,.26,.84,P('iron'),10,.26,false);
    for(let s=0;s<8;s++){
     const a=s*(TAU/8);
     pole('cedar',[0,0,0],[Math.cos(a)*2.12,0,Math.sin(a)*2.12],.065,P('cedar'),6);
    }
    for(let p=0;p<12;p++){
     const a=p*(TAU/12);
     box('cedar',Math.cos(a)*2.22,0,Math.sin(a)*2.22,.36,.54,.08,P('cedarPale'),-a);
    }
   });
   for(const fz of [-5.8,-1.2]){
    box('basalt',7.4,1.05,fz,1.28,3.80,1.05,P('basalt'));
    box('travertine',7.4,2.85,fz,1.32,.26,1.10,P('travertine'));
   }
   box('cedar',7.4,4.85,-3.5,1.5,.38,6.2,P('cedar'));
  });
  vrCompoundStair(-2.2,6.85,0,py,PI,{w:3.2});
  vrWalkTarget('approach',-2.2,0,7.85,{outside:true});
  vrWalkTarget('forge-floor',-2.2,py,-.6,{});
 }
});

/* 2. vr_madder_weld_dyeworks: Greenstep madder, weld & woad breacan weaving and basalt-vat dyeworks */
defBuilding({
 key:'vr_madder_weld_dyeworks',
 name:'Breacan warp-loom and basalt-vat dyeworks',
 seed:9572,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.45,
 w:19.6,
 d:16.2,
 h:13.6,
 tags:{types:['industry','shop'],wealth:'middle',style:VR_STYLES.shumariGaul,role:'workshop',job:'weaving',lit:true},
 build(){
  vrBindRec(DEFS.vr_madder_weld_dyeworks);
  const py=.62,wh=5.45;
  W(-2.4,0,-.55,0,()=>{
   vrIshigakiPlinth(13.2,11.8,py,{});
   vrHollowBox(12.8,11.4,py,wh,{
    t:.56,mode:'ablaq-murus',
    front:[
     {x:-1.3,y:py,w:2.45,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.4,y:py,w:1.30,h:VR_HUMAN_DOOR,kind:'door'}
    ],
    back:[{x:0,y:py+2.10,w:1.10,h:1.65,kind:'window',glassKind:'lit'}],
    left:[{x:0,y:py+2.10,w:1.05,h:1.65,kind:'window',glassKind:'lit'}],
    right:[{x:0,y:py+2.10,w:1.05,h:1.65,kind:'window',glassKind:'lit'}]
   });
   vrDualPortal(-1.3,2.4,py,5.52,{giantName:'dye-giant-door',humanName:'dye-freedman-door'});
   vrGaulGableRoof(13.0,11.6,py+wh,3.65,{mk:'thatch',col:P('thatchFern')});
   FURNISH('talovolci_poor_loom',-4.2,py+.02,-2.6,PI*.5);
   FURNISH('vrivolci_trade_vat',3.2,py+.02,-2.8,0);
   FURNISH('vrivolci_court_banner',0,py+.02,-5.0,0);
   FURNISH('vrivolci_common_chest',4.2,py+.02,1.8,-PI*.5);
   vrWarmLamp(0,py+2.6,0,true);
  });
  svNoWalk(()=>{
   box('paving',6.2,0,-.55,4.6,.34,10.6,P('paving'));
   const cols=[0xa63628,0xd8b634,0x314e86];
   for(let k=0;k<3;k++){
    const vz=-3.4+k*2.8;
    cyl('basalt',6.0,.34,vz,.92,.82,P('basalt'),12,.86,false);
    cyl('plain',6.0,1.10,vz,.76,.06,cols[k],12,.76,false);
   }
   pole('cedar',[7.8,.34,-3.8],[7.8,3.15,-3.8],.08,P('cedarDark'),6);
   pole('cedar',[7.8,.34,3.4],[7.8,3.15,3.4],.08,P('cedarDark'),6);
   beam('cedar',[7.8,3.05,-3.8],[7.8,3.05,3.4],.055,P('cedar'),true,6);
   withCloth(clothHang(2.05,.07),()=>box('tartan',7.8,.95,-.2,.02,2.05,6.2,P('tartan')));
  });
  vrCompoundStair(-2.4,6.65,0,py,PI,{w:3.1});
  vrWalkTarget('approach',-2.4,0,7.65,{outside:true});
  vrWalkTarget('loom-hall',-2.4,py,-.55,{});
 }
});

/* 3. vr_cork_timber_mill: Greenstep sprawl-oak cork-stripping & tier-cedar watermill */
defBuilding({
 key:'vr_cork_timber_mill',
 name:'Sprawl-oak cork and tier-cedar timber mill',
 seed:9573,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.45,
 w:20.4,
 d:16.2,
 h:13.8,
 tags:{types:['industry'],wealth:'middle',style:VR_STYLES.dalabGaul,role:'mill',job:'carpentry',lit:true},
 build(){
  vrBindRec(DEFS.vr_cork_timber_mill);
  const py=.62,wh=5.45;
  W(-2.0,0,-.55,0,()=>{
   vrIshigakiPlinth(14.0,11.6,py,{});
   vrHollowBox(13.6,11.2,py,wh,{
    t:.56,mode:'basalt-cork',
    front:[
     {x:-1.3,y:py,w:2.45,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.4,y:py,w:1.30,h:VR_HUMAN_DOOR,kind:'door'}
    ],
    back:[{x:0,y:py+2.10,w:1.10,h:1.65,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.10,w:1.05,h:1.65,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.10,w:1.05,h:1.65,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.3,2.4,py,5.42,{giantName:'cork-giant-door',humanName:'cork-freedman-door'});
   vrGaulGableRoof(13.8,11.4,py+wh,3.65,{mk:'thatch',col:P('thatch')});
   FURNISH('vrivolci_trade_lathe',-3.6,py+.02,-2.4,0);
   FURNISH('vrivolci_trade_press',2.8,py+.02,-2.4,0);
   FURNISH('vrivolci_works_hull_stocks',0,py+.02,.8,0);
   FURNISH('vrivolci_common_chest',-4.6,py+.02,1.8,PI*.5);
   vrWarmLamp(0,py+2.6,0,true);
  });
  svNoWalk(()=>{
   box('basalt',6.8,0,-.55,3.2,.88,10.6,P('basalt'));
   for(let k=0;k<3;k++){
    cyl('cork',6.8,.88+k*.42,-2.2,.32,3.4,P('cork'),10,.32,true);
   }
  });
  vrCompoundStair(-2.0,6.55,0,py,PI,{w:3.1});
  vrWalkTarget('approach',-2.0,0,7.55,{outside:true});
  vrWalkTarget('mill-hall',-2.0,py,-.55,{});
 }
});

/* 4. vr_basalt_quarry_yard: columnar flood-basalt, travertine & defaced-lintel masons yard */
defBuilding({
 key:'vr_basalt_quarry_yard',
 name:'Columnar flood-basalt and spiral-mason yard',
 seed:9574,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.35,
 w:18.8,
 d:15.6,
 h:13.2,
 tags:{types:['industry'],wealth:'middle',style:VR_STYLES.shumariGaul,role:'quarry',job:'quarrying',lit:true},
 build(){
  vrBindRec(DEFS.vr_basalt_quarry_yard);
  const py=.60,wh=5.35;
  W(-2.4,0,-.5,0,()=>{
   vrIshigakiPlinth(12.2,11.2,py,{});
   vrHollowBox(11.8,10.8,py,wh,{
    t:.58,mode:'ablaq-murus',
    front:[
     {x:-1.2,y:py,w:2.45,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.3,y:py,w:1.30,h:VR_HUMAN_DOOR,kind:'door'}
    ],
    back:[{x:0,y:py+2.10,w:1.05,h:1.60,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.10,w:1.0,h:1.60,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.10,w:1.0,h:1.60,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.2,2.3,py,5.22,{giantName:'quarry-giant-door',humanName:'quarry-freedman-door'});
   vrGaulGableRoof(12.0,11.0,py+wh,3.45,{mk:'slate',col:P('slate')});
   FURNISH('vrivolci_works_quarry_block',0,py+.02,-2.0,0);
   FURNISH('vrivolci_trade_grindstone',-3.8,py+.02,-2.4,PI*.5);
   FURNISH('vrivolci_common_chest',3.8,py+.02,-2.4,-PI*.5);
   FURNISH('vrivolci_poor_dual_bench',0,py+.02,1.6,PI);
   vrWarmLamp(0,py+2.5,0,true);
  });
  svNoWalk(()=>{
   box('paving',5.8,0,-.5,4.4,.28,9.8,P('paving'));
   for(let k=0;k<5;k++){
    const a=k*1.2,r=1.1;
    cyl('basalt',5.8+Math.cos(a)*r,.28,-1.8+Math.sin(a)*r,.48,1.65+k*.28,P('basalt'),6,.48,false);
   }
  });
  vrCompoundStair(-2.4,6.35,0,py,PI,{w:3.0});
  vrWalkTarget('approach',-2.4,0,7.35,{outside:true});
  vrWalkTarget('mason-hall',-2.4,py,-.5,{});
 }
});

/* 5. vr_lava_tube_mine: Greenstep lava-tube iron, copper & sulfur adit headhouse */
defBuilding({
 key:'vr_lava_tube_mine',
 name:'Lava-tube iron and copper adit headhouse',
 seed:9575,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:5.35,
 w:16.8,
 d:15.8,
 h:13.2,
 tags:{types:['industry'],wealth:'poor',style:VR_STYLES.dalabGaul,role:'mine',job:'mining',lit:true},
 build(){
  vrBindRec(DEFS.vr_lava_tube_mine);
  const py=.58,wh=5.35;
  W(0,0,-.55,0,()=>{
   vrIshigakiPlinth(13.6,11.4,py,{});
   vrHollowBox(13.2,11.0,py,wh,{
    t:.62,mode:'dalab-gaul',
    front:[
     {x:0,y:py,w:2.50,h:VR_GIANT_DOOR,kind:'door'},
     {x:-4.2,y:py+2.05,w:.98,h:1.55,kind:'window',glassKind:'amber'},
     {x:4.2,y:py+2.05,w:.98,h:1.55,kind:'window',glassKind:'amber'}
    ],
    back:[{x:0,y:py+2.10,w:1.0,h:1.55,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.10,w:.98,h:1.55,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.10,w:.98,h:1.55,kind:'window',glassKind:'amber'}]
   });
   vrGiantPortal(0,py,5.32,0,2.45,VR_GIANT_DOOR,{name:'mine-giant-door'});
   vrGaulGableRoof(13.4,11.2,py+wh,3.45,{mk:'slate',col:P('slate')});
   FURNISH('vrivolci_trade_bin',-4.2,py+.02,-2.6,PI*.5);
   FURNISH('vrivolci_works_weigh_scale',4.0,py+.02,-2.4,-PI*.5);
   FURNISH('vrivolci_common_fire_brazier',0,py+.02,-3.2,0);
   FURNISH('vrivolci_poor_dual_bench',0,py+.02,1.6,PI);
   vrWarmLamp(0,py+2.5,0,true);
  });
  vrCompoundStair(0,6.45,0,py,PI,{w:3.0});
  vrWalkTarget('approach',0,0,7.45,{outside:true});
  vrWalkTarget('adit-hall',0,py,-.55,{});
 }
});

/* 6. vr_salt_seep_pans: Headvent mineral-brine boiling house & basalt salt pans */
defBuilding({
 key:'vr_salt_seep_pans',
 name:'Mineral-seep basalt brine pans and boiling hall',
 seed:9576,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.30,
 w:18.8,
 d:15.4,
 h:13.0,
 tags:{types:['industry'],wealth:'middle',style:VR_STYLES.shumariGaul,role:'saltworks',job:'salt',lit:true},
 build(){
  vrBindRec(DEFS.vr_salt_seep_pans);
  const py=.58,wh=5.30;
  W(-2.8,0,-.5,0,()=>{
   vrIshigakiPlinth(11.6,11.0,py,{});
   vrHollowBox(11.2,10.6,py,wh,{
    t:.56,mode:'ablaq-murus',
    front:[
     {x:-1.1,y:py,w:2.45,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.2,y:py,w:1.28,h:VR_HUMAN_DOOR,kind:'door'}
    ],
    back:[{x:0,y:py+2.05,w:1.0,h:1.55,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.05,w:.98,h:1.55,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.05,w:.98,h:1.55,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.1,2.2,py,5.12,{giantName:'salt-giant-door',humanName:'salt-freedman-door'});
   vrGaulGableRoof(11.4,10.8,py+wh,3.35,{mk:'slate',col:P('slate')});
   vrChimney(-3.6,py+wh,-3.2,2.25);
   FURNISH('vrivolci_common_ablaq_hearth',0,py+.02,-2.0,0);
   FURNISH('vrivolci_trade_bin',3.4,py+.02,-2.6,-PI*.5);
   FURNISH('vrivolci_common_chest',-3.6,py+.02,1.6,PI*.5);
   FURNISH('vrivolci_poor_dual_bench',0,py+.02,1.6,PI);
   vrWarmLamp(0,py+2.4,0,true);
  });
  svNoWalk(()=>{
   for(const sz of [-2.8,2.2]){
    box('basalt',5.8,0,sz,4.8,.38,4.2,P('basalt'));
    box('travertine',5.8,.36,sz,4.2,.06,3.6,P('travertine'));
   }
  });
  vrCompoundStair(-2.8,6.25,0,py,PI,{w:3.0});
  vrWalkTarget('approach',-2.8,0,7.25,{outside:true});
  vrWalkTarget('salt-hall',-2.8,py,-.5,{});
 }
});
