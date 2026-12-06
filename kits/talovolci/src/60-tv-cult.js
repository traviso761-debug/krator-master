/* prefix: tv */
// ================================================================= TALOVOLCI SACRED ARCHITECTURE & OGHAM MONUMENTS
// Concentric Gallo-Izani fanum ambulatory temple, sacred nemeton grove-shrine, Levtonemetos mirror-spiral omen marker (-1),
// Ogham stave law menhir, and turf-capped chieftain barrow tholos.

/* 1. tv_fanum_temple: concentric Gallo-Roman / Izani fanum — tall square sandstone cella tower inside a pantile colonnade ambulatory */
defBuilding({
 key:'tv_fanum_temple',
 name:'Gallo-Izani concentric fanum temple',
 seed:9341,
 variants:2,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:6.20,
 w:19.6,
 d:21.2,
 h:15.6,
 tags:{types:['religious'],wealth:null,style:TV_STYLES.izani,role:'temple',job:'worship',landmark:true,lit:true},
 build(o){
  const v=(o&&o.v)|0;
  tvBindRec(DEFS.tv_fanum_temple);
  const py=.88,cellaW=9.6,cellaH=6.4,ambW=16.6,ambH=3.95;
  W(0,0,-.65,0,()=>{
   /* Raised mosaic & sandstone temple podium */
   tvPlinth(ambW+.6,ambW+.6,py,{style:'izani'});
   /* Outer concentric peripteral Gallo-Izani round-arched ambulatory colonnade on all 4 sides */
   W(0,0,ambW*.5-.25,0,()=>tvIzaniArcade(ambW-.5,py,ambH,4,{}));
   W(0,0,-ambW*.5+.25,PI,()=>tvIzaniArcade(ambW-.5,py,ambH,4,{}));
   W(-ambW*.5+.25,0,0,-PI*.5,()=>tvIzaniArcade(ambW-.5,py,ambH,4,{}));
   W(ambW*.5-.25,0,0,PI*.5,()=>tvIzaniArcade(ambW-.5,py,ambH,4,{}));
   /* Lean-to terracotta pantile ambulatory roofs sloping outward from the cella tower */
   svNoWalk(()=>{
    const span=(ambW-cellaW)*.5+.55;
    WX(0,py+ambH+.38,cellaW*.5+span*.46,.26,0,0,()=>box('pantile',0,0,0,ambW+.6,.16,span+.4,P('pantile')));
    WX(0,py+ambH+.38,-(cellaW*.5+span*.46),-.26,0,0,()=>box('pantile',0,0,0,ambW+.6,.16,span+.4,P('pantile')));
    WX(-(cellaW*.5+span*.46),py+ambH+.38,0,0,0,.26,()=>box('pantile',0,0,0,span+.4,.16,ambW+.6,P('pantile')));
    WX(cellaW*.5+span*.46,py+ambH+.38,0,0,0,-.26,()=>box('pantile',0,0,0,span+.4,.16,ambW+.6,P('pantile')));
   });
   /* Tall central cella tower rising through the ambulatory roof */
   tvHollowBox(cellaW,cellaW,py,cellaH,{
    t:.54,mode:'izani',
    front:[{x:0,y:py,w:2.35,h:3.85,kind:'door'}],
    back:[{x:0,y:py+4.45,w:1.35,h:1.45,kind:'window',glassKind:'lit'}],
    left:[{x:0,y:py+4.45,w:1.35,h:1.45,kind:'window',glassKind:'lit'}],
    right:[{x:0,y:py+4.45,w:1.35,h:1.45,kind:'window',glassKind:'lit'}]
   });
   tvPortal(0,py,cellaW*.5-.20,0,2.28,3.85,{style:'izani',name:'fanum-cella-door'});
   /* Pyramidal pantile/slate cella roof crowned by gilt La Tene triskele */
   svNoWalk(()=>{
    cone(v?'slate':'pantile',0,py+cellaH,0,cellaW*.76,3.45,P(v?'slate':'pantile'),4,PI*.25);
    pole('gold',[0,py+cellaH+3.40,0],[0,py+cellaH+4.25,0],.042,P('gold'),8);
    tvTriskeleBoss(0,py+cellaH+4.42,0,0,.38,{mk:'gold'});
   });
   for(const sx of [-2.4,2.4])tvOghamPillar(sx,py,ambW*.5+.15,0,3.45,{w:.34,mk:'marble',seed:9341+(sx>0?5:2)});
   FURNISH('talovolci_hero_fanum_altar',0,py+.02,0,0);
   FURNISH('talovolci_court_figure',0,py+.02,-2.8,0);
   FURNISH('talovolci_court_calendar',2.8,py+.02,-2.2,-PI*.5);
   FURNISH('talovolci_common_light_stand',-2.8,py+.02,2.2,0);
   tvLamp(0,py+3.2,0,true);
  });
  tvStair(0,ambW*.5+.85,0,py,PI,{w:3.6,run:1.55,mk:'ashlar'});
  tvWalkTarget('approach',0,0,ambW*.5+1.85,{outside:true});
  tvWalkTarget('cella',0,py,-.65,{});
 }
});

/* 2. tv_nemeton_grove: sacred circular oak-and-stone nemeton sanctuary with horned-torc idol & votive cauldron */
defBuilding({
 key:'tv_nemeton_grove',
 name:'Sacred nemeton oak-ring sanctuary',
 seed:9342,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.35,
 w:18.6,
 d:19.4,
 h:12.4,
 tags:{types:['religious'],wealth:null,style:TV_STYLES.sacred,role:'shrine',job:'worship',lit:true},
 build(){
  tvBindRec(DEFS.tv_nemeton_grove);
  const py=.48,wh=4.35,R=5.45;
  /* Outer ring of 8 Ogham-notched megalithic granite orthostats */
  for(let k=0;k<8;k++){
   const a=(k+.5)*(TAU/8);
   if(Math.abs(Math.sin(a))<.35&&Math.cos(a)>.8)continue;
   tvOghamPillar(Math.sin(a)*8.1,0,Math.cos(a)*8.1-.4,a,3.45,{w:.40,mk:'granite',seed:9342+k});
  }
  W(0,0,-.4,0,()=>{
   tvRoundPlinth(R,py,{});
   tvHollowRound(R,py,wh,{mode:'murus',doorW:2.15,doorH:3.45,winFacets:[3,6,10,13],doorName:'nemeton-door'});
   tvConicalRoof(R,py+wh,5.15,{mk:'thatch',col:P('thatchMoss'),plinthY:py,finialMk:'gold'});
   FURNISH('talovolci_court_figure',0,py+.02,-2.6,0);
   FURNISH('talovolci_common_cauldron',0,py+.02,.4,0);
   FURNISH('talovolci_hero_ogham_stele',-2.8,py+.02,-1.2,PI*.35);
   FURNISH('talovolci_court_calendar',2.8,py+.02,-1.2,-PI*.35);
   tvLamp(0,py+2.0,0,true);
  });
  tvStair(0,R+1.65,0,py,PI,{w:2.8,run:1.1});
  tvWalkTarget('approach',0,0,R+2.55,{outside:true});
  tvWalkTarget('sanctuary',0,py,-.4,{});
 }
});

/* 3. tv_mirror_omen_shrine: Levtonemetos taboo boundary stele carrying the ONLY mirror-handed (-1) spiral in the kit */
defBuilding({
 key:'tv_mirror_omen_shrine',
 name:'Levtonemetos mirror-spiral omen marker',
 seed:9343,
 cls:'building',
 cut:false,
 giant:false,
 solidMarker:true,
 vaultH:0,
 w:7.4,
 d:7.4,
 h:6.8,
 tags:{types:['religious'],wealth:null,style:TV_STYLES.sacred,role:'shrine',lit:true},
 build(){
  tvBindRec(DEFS.tv_mirror_omen_shrine);
  svNoWalk(()=>{
   cyl('basalt',0,0,0,2.85,.42,P('basalt'),12,2.55,false);
   cyl('rubble',0,.42,0,2.15,.36,P('rubble'),12,1.95,false);
   /* Dark basalt trilithon framing the taboo widdershins (-1) bronze spiral */
   for(const sx of [-1.05,1.05]){
    box('basalt',sx,.78,0,.52,3.85,.52,P('basalt'));
   }
   box('basalt',0,4.63,0,3.15,.56,.68,P('basalt'));
   box('basalt',0,.78,0,1.25,3.45,.34,P('basalt'));
  });
  /* Explicit hand: -1 (mirror/widdershins taboo omen per LORE.md 6.21 & tongues-of-krator.html) */
  tvSpiralBoss(0,2.65,.20,0,.58,{hand:-1,turns:2.5,mk:'bronze'});
  tvSpiralBoss(0,2.65,-.20,PI,.58,{hand:-1,turns:2.5,mk:'bronze'});
  tvLamp(0,1.35,.85,false);
 }
});

/* 4. tv_ogham_menhir: freestanding Giant Ogham clan-charter standing stone & offering kerb */
defBuilding({
 key:'tv_ogham_menhir',
 name:'Ogham stave clan-charter menhir',
 seed:9344,
 cls:'building',
 cut:false,
 giant:false,
 solidMarker:true,
 vaultH:0,
 w:6.8,
 d:6.8,
 h:7.2,
 tags:{types:['religious','civic'],wealth:null,style:TV_STYLES.sacred,role:'monument',lit:true},
 build(){
  tvBindRec(DEFS.tv_ogham_menhir);
  svNoWalk(()=>{
   cyl('granite',0,0,0,2.55,.36,P('granite'),12,2.30,false);
   cyl('paving',0,.36,0,1.85,.22,P('paving'),12,1.72,false);
  });
  tvOghamPillar(0,.58,0,0,5.85,{w:.68,mk:'granite',seed:9344});
  tvFloorSpiral(0,.59,1.25,.52,{mk:'gold'});
  tvLamp(0,1.25,1.35,false);
 }
});

/* 5. tv_barrow_tholos: turf-capped megalithic ancestor barrow tholos with murus retaining kerb */
defBuilding({
 key:'tv_barrow_tholos',
 name:'Turf-capped chieftain barrow tholos',
 seed:9345,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.10,
 w:16.4,
 d:17.8,
 h:10.6,
 tags:{types:['funerary','religious'],wealth:null,style:TV_STYLES.murus,role:'tomb',lit:true},
 build(){
  tvBindRec(DEFS.tv_barrow_tholos);
  const py=.42,wh=4.10,R=5.85;
  W(0,0,-.55,0,()=>{
   tvRoundPlinth(R,py,{});
   tvHollowRound(R,py,wh,{mode:'murus',t:.68,doorW:1.95,doorH:3.25,winFacets:[4,12],doorName:'barrow-door'});
   /* Stepped green highland turf tumulus cap crowned by granite spiral capstone */
   svNoWalk(()=>{
    cyl('turf',0,py+wh-.10,0,R+.35,1.65,P('turf'),16,R*.72,false);
    cone('turf',0,py+wh+1.52,0,R*.74,2.35,P('turf'),16);
    cyl('granite',0,py+wh+3.82,0,.78,.36,P('granite'),12,.68,false);
   });
   tvFloorSpiral(0,py+wh+4.19,0,.58,{mk:'bronze'});
   /* Megalithic dromos entrance lintel */
   svNoWalk(()=>{
    for(const sx of [-1.35,1.35])box('granite',sx,0,R+1.05,.56,3.65,1.85,P('granite'));
    box('granite',0,3.65,R+1.05,3.45,.52,1.95,P('granite'));
   });
   tvSpiralBoss(0,3.91,R+2.05,0,.24,{mk:'gold'});
   FURNISH('talovolci_court_figure',0,py+.02,-3.2,0);
   FURNISH('talovolci_court_shields',-3.4,py+.02,-1.6,PI*.4);
   FURNISH('talovolci_common_chest',3.4,py+.02,-1.6,-PI*.4);
   FURNISH('talovolci_common_light_stand',0,py+.02,1.2,0);
   tvLamp(0,py+1.8,0,true);
  });
  tvStair(0,R+2.05,0,py,PI,{w:2.6,run:.95});
  tvWalkTarget('approach',0,0,R+2.85,{outside:true});
  tvWalkTarget('chamber',0,py,-.55,{});
 }
});
