/* prefix: vr */
// ================================================================= VRIVOLCI UNDERGATE CAVERN SMITHIES & GUANO NITRE WORKS
// Adapted for KCITY.cavern.lineHold + KCAVERN beneath Tallwalls' promontory (`tallwalls.undergate`):
//   1. vr_cavern_wheel_forge    — Low stone-hooded Four-Arm smithy with a 12.4 m subterranean waterfall wheel & mist flue
//   2. vr_guano_saltpeter_works — Da-Holwey veil-swift & millipede guano nitre leaching & crystallizing hall (189.8 t/yr #1 export)
//   3. vr_tube_wall_cell        — Rock-cut basalt trilithon & ablaq gallery cell recessed into a KCAVERN lava-tube wall

/* 1. vr_cavern_wheel_forge: Undergate 12.4 m waterfall waterwheel & four-arm trip-hammer forge bay */
defBuilding({
 key:'vr_cavern_wheel_forge',
 name:'Undergate waterfall wheel and four-arm trip-hammer forge',
 seed:9671,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:6.15,
 w:24.6,
 d:17.4,
 h:15.6,
 tags:{types:['industry','shop'],wealth:null,style:VR_STYLES.murusBasalt,role:'industry',job:'smithing',landmark:true,lit:true},
 build(){
  vrBindRec(DEFS.vr_cavern_wheel_forge);
  const py=.68,wh=6.15;
  W(-3.2,0,-.45,0,()=>{
   vrIshigakiPlinth(15.2,13.2,py,{});
   vrHollowBox(14.8,12.8,py,wh,{
    t:.66,mode:'ablaq-murus',
    front:[
     {x:-1.8,y:py,w:2.65,h:4.65,kind:'door'},
     {x:2.6,y:py,w:1.35,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-5.0,y:py+2.05,w:1.15,h:1.75,kind:'window',glassKind:'lit'}
    ],
    back:[{x:0,y:py+2.15,w:1.35,h:1.85,kind:'window',glassKind:'lit'}],
    left:[{x:0,y:py+2.15,w:1.15,h:1.75,kind:'window',glassKind:'amber'}],
    right:[]
   });
   vrDualPortal(-1.8,2.6,py,6.22,{giantW:2.65,giantH:4.65,giantName:'cavern-forge-giant',humanName:'cavern-forge-human'});
   /* Flat drip-shielded basalt & rille-slate cavern vault deck + horizontal smoke-flue duct toward the waterfall mist! */
   svNoWalk(()=>{
    box('slate',0,py+wh,0,15.4,.42,13.4,P('slate'));
    box('cedar',0,py+wh+.42,0,14.8,.22,12.8,P('cedarDark'));
    box('basalt',-2.4,py+wh+.64,-1.8,2.4,1.65,9.6,P('basaltDark'));
    box('iron',-2.4,py+wh+2.29,-6.2,2.6,.35,1.6,P('iron'));
    vrDefacedEyeBoss(-1.8,py+5.35,6.52,0,1.65,.54,{});
   });
   FURNISH('vrivolci_hero_four_arm_forge',-2.2,py+.02,-2.2,0);
   FURNISH('vrivolci_common_fire_brazier',3.4,py+.02,-2.6,0);
   FURNISH('vrivolci_trade_anvil',2.8,py+.02,1.6,PI*.5);
   FURNISH('vrivolci_trade_weapon_rack',-5.2,py+.02,2.2,PI*.5);
   vrWarmLamp(-1.5,py+3.2,-1.0,true);
   vrWarmLamp(2.8,py+2.8,1.2,true);
  });
  /* Colossal 12.4 m-diameter (r=5.8 m) spoked bronze-and-cedar subterranean waterfall wheel on +X */
  svNoWalk(()=>{
   box('basalt',7.6,0,-.45,5.2,1.65,14.6,P('basaltDark'));
   box('plain',7.6,1.65,-.45,4.2,.18,13.8,0x1d4d58);
   /* High subterranean cataract flume piers */
   for(const fz of [-5.8,-1.8]){
    box('basalt',8.4,1.65,fz,2.2,9.8,1.8,P('basalt'));
    box('cedar',8.4,7.4,fz,2.3,.32,1.9,P('cedarDark'));
   }
   box('cedar',8.4,11.45,-3.6,2.0,.62,6.2,P('cedarDark'));
   const wx=6.1,wy=7.25,wz=-.45,wr=5.45;
   WX(wx,wy,wz,0,0,PI*.5,()=>{
    cyl('bronzeCast',0,-.48,0,1.05,.96,P('bronze'),12,1.05,false);
    cyl('iron',0,-1.85,0,.34,2.8,P('iron'),10,.34,false);
    for(const sy of [-.38,.38]){
     for(let s=0;s<16;s++){
      const a0=s*(TAU/16),a1=(s+1)*(TAU/16),am=(a0+a1)*.5;
      const chord=2*wr*Math.sin(PI/16)+.10;
      W(Math.sin(am)*wr,sy,Math.cos(am)*wr,am,()=>box('cedar',0,0,0,chord,.26,.34,P('cedarDark')));
     }
    }
    for(let s=0;s<12;s++){
     const a=s*(TAU/12);
     W(0,0,0,a,()=>{
      box('timber',0,-.08,wr*.5,.22,.20,wr-.4,P('timber'));
      box('bronze',0,.14,wr+.12,.92,.88,.14,P('bronze'));
     });
    }
   });
  });
  vrCompoundStair(-3.2,6.75,0,py,PI,{w:3.4});
  vrWalkTarget('approach',-3.2,0,7.85,{outside:true});
  vrWalkTarget('wheel-forge',-3.2,py,-.45,{});
 }
});

/* 2. vr_guano_saltpeter_works: Da-Holwey lava-tube guano leaching & nitre crystallizing works (189.8 t/yr export!) */
defBuilding({
 key:'vr_guano_saltpeter_works',
 name:'Da-Holwey lava-tube guano and saltpeter leaching works',
 seed:9672,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.45,
 w:21.6,
 d:16.4,
 h:10.8,
 tags:{types:['industry','shop'],wealth:'poor',style:VR_STYLES.murusBasalt,role:'industry',job:'alchemy',lit:true},
 build(){
  vrBindRec(DEFS.vr_guano_saltpeter_works);
  const py=.58,wh=5.45;
  W(-3.2,0,-.45,0,()=>{
   vrIshigakiPlinth(13.6,12.4,py,{});
   vrHollowBox(13.2,12.0,py,wh,{
    t:.60,mode:'ablaq-murus',
    front:[
     {x:-1.5,y:py,w:2.48,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.4,y:py,w:1.30,h:VR_HUMAN_DOOR,kind:'door'}
    ],
    back:[{x:0,y:py+2.05,w:1.10,h:1.60,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.05,w:1.05,h:1.60,kind:'window',glassKind:'amber'}],
    right:[]
   });
   vrDualPortal(-1.5,2.4,py,5.82,{giantName:'nitre-giant-door',humanName:'nitre-freedman-door'});
   /* Flat cavern-ready basalt & slate hood */
   svNoWalk(()=>{
    box('slate',0,py+wh,0,13.8,.38,12.6,P('slate'));
    box('cedar',0,py+wh+.38,0,13.2,.18,12.0,P('cedarDark'));
    vrTorcBoss(-1.5,py+4.95,6.12,0,.38,{mk:'bronze'});
   });
   FURNISH('vrivolci_common_fire_brazier',-2.4,py+.02,-2.4,0);
   FURNISH('vrivolci_trade_barrel',3.2,py+.02,-2.6,-PI*.5);
   vrWarmLamp(0,py+2.8,0,true);
  });
  /* Terraced basalt guano-percolator vats & pale travertine/nitre crystallizing pans on +X */
  svNoWalk(()=>{
   box('paving',6.6,0,-.45,6.6,.36,12.6,P('paving'));
   for(let r=0;r<3;r++){
    const pz=-4.2+r*3.8;
    box('basalt',6.6,.36,pz,5.4,.92,2.8,P('basalt'));
    box('travertine',6.6,1.28,pz,4.8,.14,2.2,P('travertine'));
    box('cedar',6.6,1.42,pz,1.8,.65,1.8,P('cedarDark'));
   }
  });
  vrCompoundStair(-3.2,6.35,0,py,PI,{w:3.2});
  vrWalkTarget('approach',-3.2,0,7.35,{outside:true});
  vrWalkTarget('nitre-hall',-3.2,py,-.45,{});
 }
});

/* 3. vr_tube_wall_cell: rock-cut basalt trilithon & ablaq Undergate wall-cell for KCITY.cavern */
defBuilding({
 key:'vr_tube_wall_cell',
 name:'Undergate rock-cut basalt trilithon and ablaq gallery cell',
 seed:9673,
 variants:2,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.25,
 w:15.4,
 d:11.8,
 h:9.8,
 tags:{types:['dwelling-single','shop'],wealth:'middle',style:VR_STYLES.murusBasalt,role:'dwelling',lit:true},
 build(o){
  const v=(o&&o.v)|0;
  vrBindRec(DEFS.vr_tube_wall_cell);
  const py=.52,wh=5.25;
  W(0,0,-.35,0,()=>{
   vrIshigakiPlinth(13.4,9.4,py,{});
   vrHollowBox(13.0,9.0,py,wh,{
    t:.64,mode:v?'dalab-gaul':'ablaq-murus',
    front:[
     {x:-1.5,y:py,w:2.45,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.3,y:py,w:1.28,h:VR_HUMAN_DOOR,kind:'door'},
     {x:4.6,y:py+1.85,w:.95,h:1.45,kind:'window',glassKind:'lit'}
    ],
    back:[],left:[],right:[]
   });
   vrDualPortal(-1.5,2.3,py,4.32,{giantName:'wallcell-giant-door',humanName:'wallcell-freedman-door'});
   /* Stepped titanium-basalt rock brow & slate drip-cap so the cell nests cleanly against a KCAVERN basalt wall */
   svNoWalk(()=>{
    box('basalt',0,py+wh,-.4,14.2,1.15,9.8,P('basaltDark'));
    box('rubble',0,py+wh+1.15,-.8,13.4,.85,8.8,P('rubble'));
    vrDefacedEyeBoss(-1.5,py+4.85,4.68,0,1.45,.46,{});
    vrBreacanBanner(-4.6,py+4.35,4.62,0,.85,1.85,{});
   });
   vrWarmLamp(0,py+2.8,0,true);
  });
  vrCompoundStair(0,4.85,0,py,PI,{w:3.0});
  vrWalkTarget('approach',0,0,5.75,{outside:true});
  vrWalkTarget('cell',0,py,-.35,{});
 }
});

/* Helper: raided Dalab ribbed stoneware biogel hormone tun with chiselled-Eye spiral collar, glowing biogel sight-slits & beaten-bronze alembic hood */
function vrCapturedBiogelTun(x,y,z,r,h,o){
 const opt=o||{};
 W(x,y,z,0,()=>{
  svNoWalk(()=>{
   cyl('basalt',0,0,0,r*1.12,.26,P('basaltDark'),14,r*1.06,false);
   /* Ribbed stoneware fermentation barrel bound with forged iron hoops */
   cyl('tuff',0,.24,0,r,h,P('tuff'),14,r*.95,false);
   for(const hf of [.18,.52,.84]){
    cyl('iron',0,.24+h*hf,0,r*1.02,.07,P('iron'),14,r*1.02,false);
   }
   /* Salvaged Dalab fret band with chiselled-out Eye scar & clockwise Unchained Spiral nailed over the seal */
   cyl('dalabFret',0,.24+h*.62,0,r*1.015,h*.16,P('dalabFret'),14,r*1.015,false);
   vrSpiralBoss(0,.24+h*.70,r*1.03,0,.15,{mk:'gold',backing:false});
   /* Glowing golden-green biogel hormone core & vertical sight-glass slits */
   cyl('glow',0,.24+h*.88,0,r*.78,.10,0xbce858,12,r*.78,false);
   for(const sa of [0,PI*.5,-PI*.5,PI]){
    W(Math.sin(sa)*(r*1.01),.24+h*.26,Math.cos(sa)*(r*1.01),sa,()=>{
     box('glow',0,0,0,.13,h*.34,.04,0xbce858);
    });
   }
   /* Conical beaten-bronze Genepriest alembic hood & overhead vapour stack */
   if(opt.hood!==false){
    const hy=.24+h+.52;
    for(let k=0;k<3;k++){
     const ka=k*(TAU/3)+.4;
     pole('bronze',[Math.sin(ka)*r*.84,.24+h-.06,Math.cos(ka)*r*.84],[Math.sin(ka)*r*.84,hy+.04,Math.cos(ka)*r*.84],.042,P('bronze'),6);
    }
    cone('bronze',0,hy,0,r*1.10,r*.82,P('bronze'),14);
    cyl('bronze',0,hy+r*.76,0,r*.16,opt.flueH==null?1.45:opt.flueH,P('bronze'),10,r*.14,false);
   }
  });
 });
}

/* 4. vr_captured_biogel_sanctuary: heavily guarded Vrivolci sanctuary housing captured Dalab biogel hormone vats & defector Genepriest */
defBuilding({
 key:'vr_captured_biogel_sanctuary',
 name:'Captured Dalab biogel vat and Genepriest hormone sanctuary',
 seed:9678,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.95,
 w:22.8,
 d:19.8,
 h:15.2,
 tags:{types:['civic','industry'],wealth:'rich',style:VR_STYLES.dalabGaul,role:'hospital',job:'alchemy',landmark:true,lit:true},
 build(o){
  vrBindRec(DEFS.vr_captured_biogel_sanctuary,o);
  const py=.82,wh=5.95;
  W(0,0,-1.65,0,()=>{
   vrIshigakiPlinth(20.0,13.6,py,{});
   vrHollowBox(19.6,13.2,py,wh,{
    t:.64,mode:'dalab-gaul',
    front:[
     {x:-1.8,y:py,w:2.55,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.6,y:py,w:1.32,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-6.6,y:py+1.95,w:1.08,h:1.68,kind:'window',glassKind:'lit'},
     {x:6.8,y:py+1.95,w:1.08,h:1.68,kind:'window',glassKind:'lit'}
    ],
    back:[
     {x:-4.8,y:py+2.05,w:1.05,h:1.65,kind:'window',glassKind:'amber'},
     {x:4.8,y:py+2.05,w:1.05,h:1.65,kind:'window',glassKind:'amber'}
    ],
    left:[{x:0,y:py+2.05,w:1.05,h:1.65,kind:'window',glassKind:'lit'}],
    right:[{x:0,y:py+2.05,w:1.05,h:1.65,kind:'window',glassKind:'lit'}]
   });
   vrDualPortal(-1.8,2.6,py,6.36,{giantName:'biogel-giant-door',humanName:'genepriest-sanctum-door'});
   /* Defaced Dalab Eye lintel + crooked iron-clamped salvaged Ancient Lab cryo/assay panels beside the Genepriest door */
   svNoWalk(()=>{
    vrDefacedEyeBoss(-1.8,py+5.12,6.72,0,2.15,.68,{});
    vrTorcBoss(2.6,py+2.85,6.68,0,.28,{mk:'gold'});
    WX(4.6,py+1.55,6.66,0,0,.04,()=>{
     box('tuff',0,0,0,1.35,1.85,.08,P('tuff'));
     box('iron',-.56,.75,.05,.16,.08,.06,P('iron'));
     box('iron',.56,-.75,.05,.16,.08,.06,P('iron'));
     box('glow',0,.15,.05,.82,.22,.03,0xbce858);
    });
    for(const sx of [-8.2,8.2])vrBreacanBanner(sx,py+wh-.35,6.72,0,.98,2.25,{});
   });
   vrGaulGableRoof(19.8,13.4,py+wh,3.85,{mk:'slate',col:P('slate')});
   /* Raised ridge vapour monitor with 4 bronze alembic exhaust stacks */
   svNoWalk(()=>{
    box('cedar',0,py+wh+2.75,0,12.4,1.15,3.2,P('cedarDark'));
    vrGaulGableRoof(12.8,3.5,py+wh+3.90,1.15,{mk:'slate',col:P('slate'),overhang:.38});
    for(const fx of [-4.2,-1.4,1.4,4.2]){
     cyl('bronze',fx,py+wh+4.55,0,.18,1.35,P('bronze'),10,.15,false);
     if(typeof SMOKES!=='undefined'){
      const sp=new THREE.Vector3(fx,py+wh+6.05,0).applyMatrix4(CM);
      SMOKES.push({x:sp.x,y:sp.y,z:sp.z,s:.48});
     }
    }
   });
   /* Interior master hormone distillation tuns, bronze manifold pipe & Sanctuary Genepriest assay/apothecary station */
   vrCapturedBiogelTun(-6.2,py+.02,-3.4,1.08,2.15,{flueH:2.2});
   vrCapturedBiogelTun(6.2,py+.02,-3.4,1.08,2.15,{flueH:2.2});
   svNoWalk(()=>{
    beam('bronze',[-6.2,py+3.85,-3.4],[6.2,py+3.85,-3.4],.065,P('bronze'),true,8);
   });
   FURNISH('talovolci_works_herb_bench',0,py+.02,-4.6,0);
   FURNISH('talovolci_works_scribe_desk',2.8,py+.02,-4.4,-.25);
   FURNISH('talovolci_works_weigh_scale',-2.8,py+.02,-4.4,.25);
   FURNISH('vrivolci_common_fire_brazier',0,py+.02,-1.2,0);
   FURNISH('talovolci_common_bed',6.4,py+.02,2.2,-PI*.5);
   vrWarmLamp(0,py+3.2,0,true);
  });
  /* Guarded front biogel vat colonnade (+Z) displaying 4 raided Dalab stoneware hormone tuns & overhead bronze manifold */
  svNoWalk(()=>{
   box('basalt',0,0,6.65,19.6,py,3.8,P('basaltDark'));
   box('paving',0,py-.06,6.65,19.2,.08,3.5,P('paving'));
   for(const cx of [-8.6,-4.2,4.2,8.6]){
    box('cedar',cx,py,8.25,.28,3.85,.28,P('cedarDark'));
   }
   vrLeanToRoof(19.8,4.95,8.45,py+4.55,py+3.88,{mk:'slate',col:P('slate'),eave:.36});
   for(const tx of [-7.0,-4.8,5.0,7.2]){
    vrCapturedBiogelTun(tx,py,6.65,.86,1.72,{flueH:.85});
   }
   beam('bronze',[-7.0,py+2.95,6.65],[-4.8,py+2.95,6.65],.05,P('bronze'),true,8);
   beam('bronze',[5.0,py+2.95,6.65],[7.2,py+2.95,6.65],.05,P('bronze'),true,8);
   vrOghamFolkStele(-9.4,0,8.75,0,3.45,{w:.44,seed:9678});
   vrOghamFolkStele(9.4,0,8.75,0,3.45,{w:.44,seed:9679});
  });
  vrCompoundStair(-.2,8.85,0,py,PI,{w:3.4});
  vrWalkTarget('approach',-.2,0,9.75,{outside:true});
  vrWalkTarget('vat-sanctum',0,py,-1.65,{});
 }
});
