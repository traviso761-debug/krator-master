/* prefix: vr */
// ================================================================= TALLWALLS TERRACE & HOLLOW-WAY RILLE STREET VIGNETTE
// Showcases Da-Talwal / Talodunon on the flood-basalt mare steps (biomes/greenstep/PLAN.md): a stepped columnar-basalt
// rille channel bridged by a compound dual-tread arch, flanked by a Giant drum-watchhouse, a runaway freedman shop-cot,
// defaced-Eye spiral lintels, and checked breacan banners hung across the Hollow Way.

defBuilding({
 key:'vr_tallwalls_terrace_street',
 name:'Tallwalls flood-basalt terrace and rille street',
 seed:9539,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.55,
 w:32.0,
 d:24.8,
 h:15.4,
 budget:140000,
 tags:{types:['dwelling-multi','infrastructure'],wealth:'middle',style:VR_STYLES.shumariGaul,role:'street',landmark:true,lit:true},
 build(){
  vrBindRec(DEFS.vr_tallwalls_terrace_street);
  const py=.78,wh=5.55;
  /* Stepped basalt terrace apron + central Clodosriba rille water channel bridged by a walkable stone slab */
  svNoWalk(()=>{
   box('cobble',0,0,0,30.2,.26,22.4,P('cobble'));
   box('basalt',0,.26,0,4.6,.42,22.0,P('basaltDark'));
   box('plain',0,.62,0,3.4,.06,21.8,0x366e78);
  });
  /* Walkable basalt-and-travertine bridge spanning the rille */
  box('paving',0,.26,2.2,6.4,.56,5.8,P('paving'));

  /* West side (-X): hollow Giant + freedman dual-scale rille-artisan hall */
  W(-8.8,0,-.6,0,()=>{
   vrIshigakiPlinth(11.6,13.2,py,{});
   vrHollowBox(11.2,12.8,py,wh,{
    t:.58,mode:'ablaq-murus',
    front:[
     {x:-1.2,y:py,w:2.45,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.3,y:py,w:1.30,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-3.8,y:py+2.05,w:1.0,h:1.65,kind:'window',glassKind:'lit'}
    ],
    back:[{x:0,y:py+2.10,w:1.05,h:1.65,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.10,w:1.0,h:1.65,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.10,w:1.0,h:1.65,kind:'window',glassKind:'lit'}]
   });
   vrDualPortal(-1.2,2.3,py,6.22,{giantName:'street-west-giant',humanName:'street-west-freedman'});
   vrGaulGableRoof(11.4,13.0,py+wh,3.65,{mk:'thatch',col:P('thatchFern')});
   FURNISH('vrivolci_common_feast_table',0,py+.02,-.6,0);
   FURNISH('vrivolci_common_ablaq_hearth',-3.2,py+.02,-3.6,0);
   FURNISH('vrivolci_poor_giant_bed',3.4,py+.02,-2.6,-PI*.5);
   FURNISH('vrivolci_poor_dual_bench',0,py+.02,1.8,PI);
   vrWarmLamp(0,py+2.6,0,true);
  });

  /* East side (+X): scenic battered Dalab-drum roundhouse & overhead street breacan banner */
  svNoWalk(()=>{
   W(9.2,.26,-1.2,0,()=>{
    cyl('basalt',0,0,0,5.2,.68,P('basalt'),16,5.0,false);
    cyl('rammed',0,.68,0,4.95,4.35,P('rammed'),16,4.72,false);
    cyl('cedar',0,5.03,0,4.85,.65,P('cedarDark'),16,4.85,false);
    vrConicalGaulRoof(4.85,5.68,4.15,{mk:'thatch',col:P('thatch'),porch:false,smoke:true});
    vrDefacedEyeBoss(0,3.65,4.90,0,1.45,.56,{});
   });
   /* Overhead timber cross-beam & checked breacan banners spanning the rille bridge */
   beam('cedar',[-3.2,5.85,2.2],[4.2,5.85,2.2],.10,P('cedarDark'),true,8);
   vrBreacanBanner(-1.4,5.80,2.2,0,.92,2.05,{});
   vrBreacanBanner(1.4,5.80,2.2,0,.92,2.05,{});
  });

  vrOghamFolkStele(-3.2,.26,7.8,0,3.55,{w:.44,seed:9539});
  vrCompoundStair(-8.8,7.45,0,py,PI,{w:3.1});
  vrWalkTarget('approach',-8.8,0,8.55,{outside:true});
  vrWalkTarget('west-hall',-8.8,py,-.6,{});
 }
});
