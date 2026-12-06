/* prefix: vr */
// ================================================================= VRIVOLCI MODULAR HOUSES: 3D DRAWER & DEFBUILDINGS
// Turns a `[G data]` VRMOD.house() record into Gaulish-over-Dalab/Shumari hybrid architecture with paired Giant (4.45 m)
// & freedman (2.20 m) portals, compound dual-tread stairs, warm hearth lighting, and dynamic `CURREC.ix = H.interior`.

function vrModWallMode(subSlot){
 if(subSlot==='sub-dalab')return 'dalab-gaul';
 if(subSlot==='sub-cork')return 'basalt-cork';
 return 'ablaq-murus';
}

function vrModRoofMk(roofSlot){
 if(roofSlot==='slate-rille')return 'slate';
 if(roofSlot==='turf-basalt')return 'turf';
 return 'thatch';
}

function vrModDraw(H){
 const F=H.frame,slots=H.slots;
 const dual=slots['F.entry']==='entry-dual';
 if(CURREC){
  CURREC.ix=H.interior;
  CURREC.dualScale=dual;
  CURREC.vaultH=F.wallH;
 }
 const mode=vrModWallMode(slots['W0.substrate']);
 const roofMk=vrModRoofMk(slots['R0.roof']);
 const roofCol=slots['R0.roof']==='thatch-fern'?P('thatchFern'):P(roofMk);
 const py=F.plinthY,wh=F.wallH;

 W(0,0,F.zOff,0,()=>{
  if(F.shape==='drum'){
   vrDrumPlinth(F.R,py);
   vrHollowDrum(F.R,py,wh,{
    mode,dualScale:dual,
    doorW:2.45,doorH:F.giantDoorH,
    doorName:H.id
   });
   vrConicalGaulRoof(F.R,py+wh,F.roofH,{mk:roofMk,col:roofCol,plinthY:py});
   if(slots['F.banner']==='banner-breacan'){
    for(const a of [-.52,.52]){
     vrBreacanBanner(Math.sin(a)*(F.R+.18),py+wh-.35,Math.cos(a)*(F.R+.18),a,.96,2.15,{});
    }
   }
   FURNISH('vrivolci_common_ablaq_hearth',0,py+.02,0,0);
   FURNISH('vrivolci_poor_giant_bed',-F.R*.48,py+.02,-F.R*.28,PI*.5);
   FURNISH('vrivolci_poor_freedman_bunk',F.R*.48,py+.02,-F.R*.28,-PI*.5);
   FURNISH('vrivolci_poor_dual_bench',0,py+.02,-F.R*.46,0);
   vrWarmLamp(0,py+2.4,0,true);
  }else{
   vrIshigakiPlinth(F.w,F.d,py,{});
   const gX=dual?-1.35:0,hX=dual?2.55:0;
   const frontOps=[{x:gX,y:py,w:2.55,h:F.giantDoorH,kind:'door'}];
   if(dual)frontOps.push({x:hX,y:py,w:1.35,h:F.humanDoorH,kind:'door'});
   frontOps.push({x:-F.w*.34,y:py+2.05,w:.98,h:1.65,kind:'window',glassKind:'amber'});
   frontOps.push({x:F.w*.36,y:py+2.05,w:.98,h:1.65,kind:'window',glassKind:'amber'});

   vrHollowBox(F.w,F.d,py,wh,{
    t:.58,mode,
    front:frontOps,
    back:[
     {x:-F.w*.25,y:py+2.10,w:.98,h:1.65,kind:'window',glassKind:'amber'},
     {x:F.w*.25,y:py+2.10,w:.98,h:1.65,kind:'window',glassKind:'amber'}
    ],
    left:[{x:0,y:py+2.10,w:.98,h:1.65,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.10,w:.98,h:1.65,kind:'window',glassKind:'amber'}]
   });
   if(dual){
    vrDualPortal(gX,hX,py,F.d*.5-.22,{giantName:H.id+'-giant',humanName:H.id+'-freedman'});
   }else{
    vrGiantPortal(0,py,F.d*.5-.22,0,2.45,F.giantDoorH,{name:H.id+'-giant'});
   }
   vrGaulGableRoof(F.w,F.d,py+wh,F.roofH,{mk:roofMk,col:roofCol});
   vrChimney(-F.w*.36,py+wh,-F.d*.26,2.05);
   if(slots['F.emblem']==='emblem-torc'){
    vrTorcBoss(gX,py+F.giantDoorH+.95,F.d*.5+.10,0,.38,{mk:'gold'});
   }
   if(slots['F.banner']==='banner-breacan'){
    for(const sx of [-1,1]){
     vrBreacanBanner(sx*(F.w*.40),py+wh-.35,F.d*.5+.12,0,.96,2.15,{});
    }
   }
   if(slots['Y.yard']==='yard-stele'){
    vrOghamFolkStele(F.w*.40,0,F.d*.5+1.65,-.2,3.15,{w:.40,seed:H.seed+17});
   }
   FURNISH('vrivolci_common_feast_table',0,py+.02,-.4,0);
   FURNISH('vrivolci_common_ablaq_hearth',-F.w*.26,py+.02,-F.d*.26,0);
   FURNISH('vrivolci_poor_giant_bed',F.w*.28,py+.02,-F.d*.22,-PI*.5);
   FURNISH('vrivolci_poor_dual_bench',0,py+.02,1.6,PI);
   vrWarmLamp(0,py+2.8,0,true);
  }
 });

 const frontZ=F.zOff+(F.shape==='drum'?F.R+1.65:F.d*.5+.25);
 vrCompoundStair(0,frontZ+1.35,0,py,PI,{w:3.1});
 vrWalkTarget('approach',0,0,frontZ+2.15,{outside:true});
 vrWalkTarget('hall',0,py,F.zOff,{});
}

function vrBuildMod(wealth,key,seedBase,o){
 const v=(o&&o.v)|0;
 const seed=(o&&o.seed!=null)?o.seed:(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.seedFor?KMODHOUSE.seedFor(seedBase,v,0):KRAND.hash(seedBase,v,0));
 const H=VRMOD.house({wealth,seed,id:key+'#'+v});
 vrBindRec(DEFS[key],o);
 vrModDraw(H);
}

defBuilding({
 key:'vr_mod_poor',
 name:'Modular Vrivolci drum-and-thatch house (poor)',
 seed:9501,
 variants:3,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:5.35,
 w:VRMOD.BOXES['vr-poor'].w,
 d:VRMOD.BOXES['vr-poor'].d,
 h:VRMOD.BOXES['vr-poor'].h,
 budget:VRMOD.CAP.poor,
 tags:{types:['dwelling-single'],wealth:'poor',style:VR_STYLES.dalabGaul,role:'dwelling',lit:true},
 build(o){vrBuildMod('poor','vr_mod_poor',9501,o);}
});

defBuilding({
 key:'vr_mod_middle',
 name:'Modular Vrivolci dual-scale terrace house (middle)',
 seed:9502,
 variants:3,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.65,
 w:VRMOD.BOXES['vr-middle'].w,
 d:VRMOD.BOXES['vr-middle'].d,
 h:VRMOD.BOXES['vr-middle'].h,
 budget:VRMOD.CAP.middle,
 tags:{types:['dwelling-multi'],wealth:'middle',style:VR_STYLES.shumariGaul,role:'dwelling',lit:true},
 build(o){vrBuildMod('middle','vr_mod_middle',9502,o);}
});

defBuilding({
 key:'vr_mod_rich',
 name:'Modular Vrivolci Torc-council compound (rich)',
 seed:9503,
 variants:3,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:6.05,
 w:VRMOD.BOXES['vr-rich'].w,
 d:VRMOD.BOXES['vr-rich'].d,
 h:VRMOD.BOXES['vr-rich'].h,
 budget:VRMOD.CAP.rich,
 tags:{types:['dwelling-multi'],wealth:'rich',style:VR_STYLES.shumariGaul,role:'dwelling',lit:true},
 build(o){vrBuildMod('rich','vr_mod_rich',9503,o);}
});
