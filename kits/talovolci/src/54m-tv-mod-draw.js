/* prefix: tv */
// ================================================================= TALOVOLCI MODULAR HOUSES: 3D DRAWER & DEFBUILDINGS
// Turns a `[G data]` TVMOD.house() record into hollow Cloud-Giant architecture with operable KDOOR portals, transparent
// KGLASS windows, dynamic SVIX interior planning (`CURREC.ix = H.interior`), and ?modseed reroll support.

function tvModModeOf(wallSlot){
 if(wallSlot==='wall-izani')return 'izani';
 if(wallSlot==='wall-murus')return 'murus';
 if(wallSlot==='wall-basalt')return 'basalt';
 return 'daub';
}

function tvModRoofMkOf(roofSlot){
 if(roofSlot==='pantile-izani')return 'pantile';
 if(roofSlot==='slate-highland')return 'slate';
 if(roofSlot==='turf-heather')return 'turf';
 return 'thatch';
}

function tvModDraw(H){
 const F=H.frame,slots=H.slots;
 if(CURREC)CURREC.ix=H.interior;
 const mode=tvModModeOf(slots['W0.wall']);
 const roofMk=tvModRoofMkOf(slots['R0.roof']);
 const roofCol=slots['R0.roof']==='thatch-moss'?P('thatchMoss'):P(roofMk);
 const iz=mode==='izani'||roofMk==='pantile';
 const py=F.plinthY,wh=F.wallH,dh=F.doorH;

 W(0,0,F.zOff,0,()=>{
  if(F.shape==='round'){
   tvRoundPlinth(F.R,py,{style:iz?'izani':'gaulish'});
   tvHollowRound(F.R,py,wh,{
    mode,doorW:1.88,doorH:dh,
    winFacets:[3,6,10,13],
    doorName:H.id+'-door'
   });
   tvConicalRoof(F.R,py+wh,F.roofH,{
    mk:roofMk,col:roofCol,plinthY:py,
    finialMk:slots['R0.finial']==='finial-triskele'?'gold':'bronze'
   });
   if(slots['F.porch']==='porch-ogham'){
    for(const sx of [-1.55,1.55]){
     tvOghamPillar(sx,0,F.R+1.45,0,3.35,{w:.32,mk:'granite',seed:H.seed+(sx>0?7:3)});
    }
   }
   if(slots['F.trim']==='trim-tartan'){
    for(const a of [-.55,.55]){
     tvTartanBanner(Math.sin(a)*(F.R+.12),py+wh-.25,Math.cos(a)*(F.R+.12),a,.78,1.65,{});
    }
   }
   /* Baseline furniture when ?interiors=0 */
   FURNISH('talovolci_common_cauldron',0,py+.02,0,0);
   FURNISH(H.wealth==='poor'?'talovolci_poor_bed':'talovolci_common_bed',-F.R*.48,py+.02,-F.R*.32,PI*.5);
   FURNISH('talovolci_poor_hearth_bench',0,py+.02,-F.R*.45,0);
   FURNISH('talovolci_common_chest',F.R*.48,py+.02,-F.R*.28,-PI*.5);
   tvLamp(0,py+1.45,0,true);
  }else{
   tvPlinth(F.w,F.d,py,{style:iz?'izani':'gaulish'});
   const frontOps=[
    {x:0,y:py,w:1.92,h:dh,kind:'door'},
    {x:-F.w*.30,y:py+1.35,w:.92,h:1.45,kind:'window',glassKind:'amber'},
    {x:F.w*.30,y:py+1.35,w:.92,h:1.45,kind:'window',glassKind:'amber'}
   ];
   const backOps=[
    {x:-F.w*.24,y:py+1.40,w:.88,h:1.38,kind:'window',glassKind:'amber'},
    {x:F.w*.24,y:py+1.40,w:.88,h:1.38,kind:'window',glassKind:'amber'}
   ];
   const sideOps=[{x:0,y:py+1.40,w:.90,h:1.40,kind:'window',glassKind:'amber'}];
   if(F.storeys===2){
    const y2=py+F.storeyH;
    frontOps.push({x:-F.w*.28,y:y2+1.05,w:.88,h:1.35,kind:'window',glassKind:'lit'});
    frontOps.push({x:0,y:y2+1.05,w:.96,h:1.42,kind:'window',glassKind:'lit'});
    frontOps.push({x:F.w*.28,y:y2+1.05,w:.88,h:1.35,kind:'window',glassKind:'lit'});
    backOps.push({x:0,y:y2+1.10,w:.88,h:1.30,kind:'window',glassKind:'amber'});
    /* Upper floor slab with stairwell opening on -X side */
    svWell('oak',F.w*.16,y2-.14,0,F.w*.62,.16,F.d-.96,P('oak'),null,{walk:true});
    svStair(-F.w*.32,-F.d*.22,py,y2,0,{w:1.45,run:2.85,style:'solid',mk:'oak',col:P('oakDark')});
   }
   tvHollowBox(F.w,F.d,py,wh,{t:.46,mode,front:frontOps,back:backOps,left:sideOps,right:sideOps});
   tvPortal(0,py,F.d*.5-.18,0,1.88,dh,{style:iz?'izani':'gaulish',name:H.id+'-door'});
   tvPitchedRoof(F.w,F.d,py+wh,F.roofH,{mk:roofMk,col:roofCol});
   tvChimney(-F.w*.34,py+wh,0,1.75,{style:iz?'izani':'gaulish'});

   /* Front porch / Gallo-Izani colonnade slot */
   if(slots['F.porch']==='porch-arcade'){
    W(0,0,F.d*.5+1.35,0,()=>{
     svNoWalk(()=>box('mosaic',0,0,0,F.w*.82,py,2.55,P('mosaic')));
     tvIzaniArcade(F.w*.78,py,3.65,3,{});
     svNoWalk(()=>{
      WX(0,py+3.88,-.15,.22,0,0,()=>box('pantile',0,0,0,F.w*.84,.16,2.85,P('pantile')));
     });
    });
   }else{
    for(const sx of [-1.45,1.45]){
     if(slots['F.porch']==='porch-ogham')tvOghamPillar(sx,0,F.d*.5+1.25,0,3.4,{w:.32,mk:'granite',seed:H.seed+(sx>0?11:5)});
     else svNoWalk(()=>cyl('carvedWood',sx,py,F.d*.5+1.15,.12,3.25,P('oakDark'),8,.11,false));
    }
    svNoWalk(()=>box(roofMk,0,py+3.30,F.d*.5+.65,3.45,.18,1.45,roofCol));
   }
   if(slots['F.trim']==='trim-tartan'||slots['F.trim']==='trim-lararium'){
    for(const sx of [-1,1]){
     tvTartanBanner(sx*(F.w*.40),py+wh-.35,F.d*.5+.08,0,.78,1.8,{});
    }
    if(slots['F.trim']==='trim-lararium'){
     tvTriskeleBoss(0,py+wh+.85,F.d*.5+.08,0,.32,{mk:'gold'});
    }
   }
   /* Yard dressing inside lot */
   if(slots['Y.yard']==='yard-stele'){
    tvOghamPillar(F.w*.42,0,F.d*.5+1.55,-.25,2.75,{w:.30,mk:'granite',seed:H.seed+19});
   }else if(slots['Y.yard']==='yard-loom'){
    svNoWalk(()=>{
     pole('oak',[-F.w*.42,0,F.d*.5+1.35],[-F.w*.42,2.15,F.d*.5+1.35],.06,P('oakDark'),6);
     pole('oak',[-F.w*.22,0,F.d*.5+1.35],[-F.w*.22,2.15,F.d*.5+1.35],.06,P('oakDark'),6);
     beam('oak',[-F.w*.44,2.08,F.d*.5+1.35],[-F.w*.20,2.08,F.d*.5+1.35],.045,P('oak'),true,6);
     withCloth(clothHang(1.25,.05),()=>box('tartan',-F.w*.32,.82,F.d*.5+1.35,F.w*.18,1.22,.02,P('tartan')));
    });
   }
   /* Baseline furniture when ?interiors=0 */
   FURNISH(H.wealth==='rich'?'talovolci_court_feasting_board':'talovolci_common_low_table',0,py+.02,-.4,0);
   FURNISH(H.wealth==='rich'?'talovolci_court_rix_seat':'talovolci_poor_stool',0,py+.02,-F.d*.28,0);
   FURNISH('talovolci_common_firedogs',F.w*.26,py+.02,-F.d*.24,-PI*.5);
   FURNISH('talovolci_common_bed',-F.w*.28,py+.02,-F.d*.20,PI*.5);
   tvLamp(0,py+2.2,0,true);
  }
 });

 const frontZ=F.zOff+(F.shape==='round'?F.R:F.d*.5)+(slots['F.porch']==='porch-arcade'?2.55:.12);
 tvStair(0,frontZ+.85,0,py,PI,{w:2.4,run:.95,mk:iz?'ashlar':'granite'});
 tvWalkTarget('approach',0,0,frontZ+1.45,{outside:true});
 tvWalkTarget('hall',0,py,F.zOff,{});
}

function tvBuildMod(wealth,key,seedBase,o){
 const v=(o&&o.v)|0;
 const seed=(o&&o.seed!=null)?o.seed:(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.seedFor?KMODHOUSE.seedFor(seedBase,v,0):KRAND.hash(seedBase,v,0));
 const H=TVMOD.house({wealth,seed,id:key+'#'+v});
 tvBindRec(DEFS[key]);
 CURREC.vaultH=H.frame.storeyH||H.frame.wallH;
 tvModDraw(H);
}

defBuilding({
 key:'tv_mod_poor',
 name:'Modular Talovolci roundhouse cot (poor)',
 seed:9301,
 variants:3,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:3.95,
 w:TVMOD.BOXES['tv-poor'].w,
 d:TVMOD.BOXES['tv-poor'].d,
 h:TVMOD.BOXES['tv-poor'].h,
 budget:TVMOD.CAP.poor,
 tags:{types:['dwelling-single'],wealth:'poor',style:TV_STYLES.gaulish,role:'dwelling',lit:true},
 build(o){tvBuildMod('poor','tv_mod_poor',9301,o);}
});

defBuilding({
 key:'tv_mod_middle',
 name:'Modular Talovolci clan steading (middle)',
 seed:9302,
 variants:3,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.25,
 w:TVMOD.BOXES['tv-middle'].w,
 d:TVMOD.BOXES['tv-middle'].d,
 h:TVMOD.BOXES['tv-middle'].h,
 budget:TVMOD.CAP.middle,
 tags:{types:['dwelling-single'],wealth:'middle',style:TV_STYLES.gaulish,role:'dwelling',lit:true},
 build(o){tvBuildMod('middle','tv_mod_middle',9302,o);}
});

defBuilding({
 key:'tv_mod_rich',
 name:'Modular Gallo-Izani portico house (rich)',
 seed:9303,
 variants:3,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.55,
 w:TVMOD.BOXES['tv-rich'].w,
 d:TVMOD.BOXES['tv-rich'].d,
 h:TVMOD.BOXES['tv-rich'].h,
 budget:TVMOD.CAP.rich,
 tags:{types:['dwelling-single'],wealth:'rich',style:TV_STYLES.izani,role:'dwelling',lit:true},
 build(o){tvBuildMod('rich','tv_mod_rich',9303,o);}
});
