/* prefix: vr */
// ================================================================= VRIVOLCI DEFENCE: TALLWALLS BASALT-MURUS RAMPARTS
// Da-Talwal twin-drum cyclopean & cedar-murus gatehouse, flood-basalt murus rampart wall, gorge boulder-thrower bastion,
// four-arm champion barracks, and Gate-Step gorge watch-fort.

/* 1. vr_tallwalls_gate: monumental Tallwalls (Da-Talwal) twin-drum cyclopean & cedar-murus gatehouse */
defBuilding({
 key:'vr_tallwalls_gate',
 name:'Tallwalls twin-drum basalt and murus gatehouse',
 seed:9561,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.65,
 w:24.8,
 d:16.4,
 h:16.2,
 tags:{types:['infrastructure','civic'],wealth:null,style:VR_STYLES.murusBasalt,role:'gate',landmark:true,lit:true},
 build(){
  vrBindRec(DEFS.vr_tallwalls_gate);
  const py=.68,wh=5.65;
  box('cobble',0,0,0,6.2,.18,14.8,P('cobble'));
  /* West hollow bastion (-X) with Giant & human guard portals */
  W(-7.4,0,-.45,0,()=>{
   vrIshigakiPlinth(8.2,11.2,py,{});
   vrHollowBox(7.8,10.8,py,wh,{
    t:.66,mode:'ablaq-murus',
    front:[
     {x:-1.0,y:py,w:2.45,h:VR_GIANT_DOOR,kind:'door'},
     {x:1.9,y:py,w:1.28,h:VR_HUMAN_DOOR,kind:'door'}
    ],
    back:[{x:0,y:py+2.25,w:.92,h:1.65,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.25,w:.92,h:1.65,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.25,w:.92,h:1.65,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.0,1.9,py,5.22,{giantName:'gate-giant-door',humanName:'gate-freedman-door'});
   vrGaulGableRoof(8.0,11.0,py+wh,3.85,{mk:'slate',col:P('slate')});
   FURNISH('vrivolci_trade_weapon_rack',-2.2,py+.02,-3.0,PI*.5);
   FURNISH('vrivolci_trade_armour_stand',2.2,py+.02,-3.0,-PI*.5);
   FURNISH('vrivolci_common_fire_brazier',0,py+.02,-1.8,0);
   FURNISH('vrivolci_poor_dual_bench',0,py+.02,1.2,PI);
   vrWarmLamp(0,py+2.6,0,true);
  });
  /* East cyclopean drum bastion (+X) + soaring 5.6 m clear Giant carriageway bridge crowned by defaced-Eye & Torc */
  svNoWalk(()=>{
   W(7.4,0,-.45,0,()=>{
    cyl('rubble',0,0,0,4.58,py,P('rubble'),16,4.42,false);
    for(let c=0;c<6;c++){
     const cy=py+c*(wh/6),ch=wh/6+.01;
     const r0=4.36-c*.05,r1=r0-.04;
     const mk=c===0||c===2?'rubble':(c===5?'cedar':'basalt');
     cyl(mk,0,cy,0,r0,ch,P(c===5?'cedarDark':(c===3?'basaltDark':mk)),16,r1,false);
     if(c>=3){
      for(let k=0;k<8;k++){
       const ka=k*(TAU/8);
       box('endgrain',Math.sin(ka)*(r0+.04),cy+ch*.28,Math.cos(ka)*(r0+.04),.22,.22,.22,P('cedarDark'),ka);
      }
     }
    }
    vrDefacedEyeBoss(0,py+3.15,4.28,0,1.65,.62,{});
    vrConicalGaulRoof(4.10,py+wh,4.25,{mk:'slate',col:P('slate'),porch:false,smoke:false});
   });
   W(0,0,-.45,0,()=>{
    box('cedar',0,5.75,0,7.4,.48,6.6,P('cedarDark'));
    box('daub',0,6.23,0,7.0,2.85,6.2,P('daub'));
    for(const sx of [-2.4,0,2.4])box('cedar',sx,6.23,3.12,.18,2.85,.12,P('cedarDark'));
    vrGaulGableRoof(7.2,6.4,9.08,2.45,{mk:'thatch',col:P('thatchFern')});
    vrDefacedEyeBoss(0,7.55,3.20,0,2.25,.76,{});
    for(const sx of [-2.4,2.4])vrBreacanBanner(sx,8.55,3.25,0,1.0,2.25,{});
   });
  });
  vrCompoundStair(-7.4,6.25,0,py,PI,{w:3.0});
  vrWalkTarget('approach',-7.4,0,7.25,{outside:true});
  vrWalkTarget('guardroom',-7.4,py,-.45,{});
 }
});

/* 2. vr_murus_ishigaki_wall: four-arm Giant hexagonal-basalt & tier-cedar murus gallicus terrace rampart */
defBuilding({
 key:'vr_murus_ishigaki_wall',
 name:'Tallwalls flood-basalt and cedar murus rampart',
 seed:9562,
 cls:'building',
 cut:false,
 giant:false,
 solidMarker:true,
 vaultH:0,
 w:18.6,
 d:8.2,
 h:9.2,
 tags:{types:['infrastructure'],wealth:null,style:VR_STYLES.murusBasalt,role:'wall',lit:false},
 build(){
  vrBindRec(DEFS.vr_murus_ishigaki_wall);
  svNoWalk(()=>{
   box('rubble',0,0,0,17.8,1.15,6.2,P('rubble'));
   W(0,0,0,0,()=>vrHybridWall(17.4,1.15,5.35,[],{t:4.4,mode:'ablaq-murus',noWalk:true}));
   box('paving',0,6.50,0,17.4,.22,4.4,P('paving'));
   for(let i=0;i<7;i++){
    const bx=-7.2+i*2.4;
    box('cedar',bx,6.72,1.95,1.72,1.75,.28,P('cedarDark'));
    if(i%2===1)vrSpiralBoss(bx,7.58,2.12,0,.26,{mk:'bronze'});
   }
  });
 }
});

/* 3. vr_gorge_catapult_bastion: Clodosriba gorge watchtower & four-arm torsion boulder-thrower bastion */
defBuilding({
 key:'vr_gorge_catapult_bastion',
 name:'Gorge watchtower and four-arm torsion bastion',
 seed:9563,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.50,
 w:15.8,
 d:16.4,
 h:16.8,
 tags:{types:['infrastructure','civic'],wealth:null,style:VR_STYLES.murusBasalt,role:'tower',lit:true},
 build(){
  vrBindRec(DEFS.vr_gorge_catapult_bastion);
  const py=.72,wh=5.50;
  W(0,0,-.65,0,()=>{
   vrIshigakiPlinth(11.8,11.8,py,{});
   vrHollowBox(11.4,11.4,py,wh,{
    t:.66,mode:'ablaq-murus',
    front:[
     {x:-1.2,y:py,w:2.45,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.2,y:py,w:1.28,h:VR_HUMAN_DOOR,kind:'door'}
    ],
    back:[{x:0,y:py+2.35,w:.92,h:1.65,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.35,w:.92,h:1.65,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.35,w:.92,h:1.65,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.2,2.2,py,5.52,{giantName:'bastion-giant-door',humanName:'bastion-freedman-door'});
   /* Upper cedar-and-basalt artillery deck with torsion onager arm & fire-beacon */
   svNoWalk(()=>{
    box('cedar',0,py+wh,0,12.0,.36,12.0,P('cedarDark'));
    box('basalt',0,py+wh+.36,0,10.2,3.45,10.2,P('basalt'));
    vrGaulGableRoof(10.4,10.4,py+wh+3.81,3.45,{mk:'slate',col:P('slate')});
    beam('iron',[5.1,py+wh+3.4,0],[6.6,py+wh+4.1,0],.05,P('iron'),true,6);
    cyl('iron',6.6,py+wh+3.72,0,.42,.45,P('iron'),8,.32,false);
    cone('glow',6.6,py+wh+4.17,0,.28,.52,P('flame'),8);
   });
   FURNISH('vrivolci_trade_weapon_rack',-3.4,py+.02,-3.2,PI*.5);
   FURNISH('vrivolci_poor_giant_bed',3.2,py+.02,-2.6,-PI*.5);
   FURNISH('vrivolci_common_fire_brazier',0,py+.02,-2.4,0);
   FURNISH('vrivolci_training_training_dummy',-2.4,py+.02,1.6,0);
   vrWarmLamp(6.6,py+wh+4.4,-.65,true);
   vrWarmLamp(0,py+2.6,0,false);
  });
  vrCompoundStair(0,6.55,0,py,PI,{w:3.1});
  vrWalkTarget('approach',0,0,7.55,{outside:true});
  vrWalkTarget('bastion-room',0,py,-.65,{});
 }
});

/* 4. vr_four_arm_barracks: Free Giant four-arm champion & freedman scout muster barracks */
defBuilding({
 key:'vr_four_arm_barracks',
 name:'Four-arm champion and freedman muster barracks',
 seed:9564,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.75,
 w:22.4,
 d:17.8,
 h:14.6,
 tags:{types:['civic','infrastructure'],wealth:null,style:VR_STYLES.dalabGaul,role:'barracks',lit:true},
 build(){
  vrBindRec(DEFS.vr_four_arm_barracks);
  const py=.72,wh=5.75;
  W(0,0,-.7,0,()=>{
   vrIshigakiPlinth(19.4,13.2,py,{});
   vrHollowBox(19.0,12.8,py,wh,{
    t:.60,mode:'dalab-gaul',
    front:[
     {x:-1.8,y:py,w:2.55,h:4.55,kind:'door'},
     {x:2.7,y:py,w:1.35,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-6.4,y:py+2.10,w:1.10,h:1.75,kind:'window',glassKind:'amber'},
     {x:6.4,y:py+2.10,w:1.10,h:1.75,kind:'window',glassKind:'amber'}
    ],
    back:[{x:-5.0,y:py+2.15,w:1.10,h:1.70,kind:'window',glassKind:'amber'},{x:5.0,y:py+2.15,w:1.10,h:1.70,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.15,w:1.10,h:1.70,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.15,w:1.10,h:1.70,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.8,2.7,py,6.22,{giantW:2.50,giantH:4.55,giantName:'barracks-giant-door',humanName:'barracks-freedman-door'});
   vrGaulGableRoof(19.2,13.0,py+wh,3.85,{mk:'slate',col:P('slate')});
   for(const sx of [-7.2,7.2])vrBreacanBanner(sx,py+wh-.35,6.55,0,1.0,2.25,{});
   FURNISH('vrivolci_poor_giant_bed',-6.8,py+.02,-2.8,PI*.5);
   FURNISH('vrivolci_poor_freedman_bunk',6.8,py+.02,-2.8,-PI*.5);
   FURNISH('vrivolci_trade_weapon_rack',-3.4,py+.02,-5.2,0);
   FURNISH('vrivolci_trade_armour_stand',3.4,py+.02,-5.2,0);
   FURNISH('vrivolci_training_training_dummy',0,py+.02,1.6,0);
   vrWarmLamp(0,py+2.8,0,true);
  });
  vrCompoundStair(0,7.35,0,py,PI,{w:3.4});
  vrWalkTarget('approach',0,0,8.35,{outside:true});
  vrWalkTarget('barracks',0,py,-.7,{});
 }
});

/* 5. vr_gatestep_toll_fort: Da-Geytstep lower-step escarpment capstan & truce-watch fort */
defBuilding({
 key:'vr_gatestep_toll_fort',
 name:'Gate-Step escarpment capstan watch-fort',
 seed:9565,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.45,
 w:18.4,
 d:16.2,
 h:13.6,
 tags:{types:['infrastructure','civic'],wealth:'middle',style:VR_STYLES.murusBasalt,role:'customs',job:'customs',lit:true},
 build(){
  vrBindRec(DEFS.vr_gatestep_toll_fort);
  const py=.66,wh=5.45;
  W(-2.2,0,-.6,0,()=>{
   vrIshigakiPlinth(12.2,11.6,py,{});
   vrHollowBox(11.8,11.2,py,wh,{
    t:.60,mode:'ablaq-murus',
    front:[
     {x:-1.2,y:py,w:2.45,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.3,y:py,w:1.30,h:VR_HUMAN_DOOR,kind:'door'}
    ],
    back:[{x:0,y:py+2.15,w:1.0,h:1.65,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.15,w:1.0,h:1.65,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.15,w:1.0,h:1.65,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.2,2.3,py,5.42,{giantName:'fort-giant-door',humanName:'fort-freedman-door'});
   vrGaulGableRoof(12.0,11.4,py+wh,3.55,{mk:'slate',col:P('slate')});
   FURNISH('vrivolci_works_weigh_scale',0,py+.02,-2.6,0);
   FURNISH('vrivolci_trade_weapon_rack',-4.2,py+.02,-2.2,PI*.5);
   FURNISH('vrivolci_common_chest',4.2,py+.02,-2.2,-PI*.5);
   FURNISH('vrivolci_poor_dual_bench',0,py+.02,1.6,PI);
   vrWarmLamp(0,py+2.6,0,true);
  });
  svNoWalk(()=>{
   box('basalt',6.0,0,-.6,4.0,py,9.2,P('basalt'));
   cyl('cedar',6.0,py,-.6,.65,2.40,P('cedar'),12,.65,false);   // the capstan's drum stands on the basalt block (top at py+2.40, as before)
   for(let k=0;k<4;k++){
    const a=k*PI*.5;
    pole('cedar',[6.0,py+1.65,-.6],[6.0+Math.cos(a)*1.65,py+1.65,-.6+Math.sin(a)*1.65],.06,P('cedarPale'),6);
   }
  });
  vrCompoundStair(-2.2,6.55,0,py,PI,{w:3.1});
  vrWalkTarget('approach',-2.2,0,7.55,{outside:true});
  vrWalkTarget('watch-hall',-2.2,py,-.6,{});
 }
});
