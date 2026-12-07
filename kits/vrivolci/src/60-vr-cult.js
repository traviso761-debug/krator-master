/* prefix: vr */
// ================================================================= VRIVOLCI SACRED SANCTUARIES & OATH MONUMENTS
// Hall of the Unchained (Da-Frimenhaus / Vrinemeton: Freedman's Torc collar-melting hearth + subdermal-marker excision ward),
// Spiral-over-Trilithon shrine, Defaced-Eye broken-shackle monument, and Unchained ancestor barrow cairn.

/* 1. vr_unchained_hall: Hall of the Unchained (Da-Frimenhaus / Vrinemeton) — sacred sanctuary of Tallwalls */
defBuilding({
 key:'vr_unchained_hall',
 name:'Hall of the Unchained sanctuary and torc-forge',
 seed:9541,
 variants:2,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:6.45,
 w:24.6,
 d:22.4,
 h:16.8,
 tags:{types:['religious','civic'],wealth:null,style:VR_STYLES.dalabGaul,role:'temple',job:'worship',landmark:true,lit:true},
 build(o){
  const v=(o&&o.v)|0;
  vrBindRec(DEFS.vr_unchained_hall);
  const py=.96,wh=6.45;
  W(0,0,-.85,0,()=>{
   vrIshigakiPlinth(21.4,16.2,py,{});
   vrHollowBox(21.0,15.8,py,wh,{
    t:.66,mode:v?'ablaq-murus':'dalab-gaul',
    front:[
     {x:-2.0,y:py,w:2.75,h:4.75,kind:'door'},
     {x:3.0,y:py,w:1.40,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-7.2,y:py+2.35,w:1.25,h:2.05,kind:'window',glassKind:'lit'},
     {x:7.2,y:py+2.35,w:1.25,h:2.05,kind:'window',glassKind:'lit'}
    ],
    back:[
     {x:-6.0,y:py+2.45,w:1.25,h:1.95,kind:'window',glassKind:'lit'},
     {x:0,y:py+2.65,w:1.50,h:2.15,kind:'window',glassKind:'lit'},
     {x:6.0,y:py+2.45,w:1.25,h:1.95,kind:'window',glassKind:'lit'}
    ],
    left:[{x:-2.6,y:py+2.40,w:1.20,h:1.90,kind:'window',glassKind:'lit'},{x:2.6,y:py+2.40,w:1.20,h:1.90,kind:'window',glassKind:'lit'}],
    right:[{x:-2.6,y:py+2.40,w:1.20,h:1.90,kind:'window',glassKind:'lit'},{x:2.6,y:py+2.40,w:1.20,h:1.90,kind:'window',glassKind:'lit'}]
   });
   vrDualPortal(-2.0,3.0,py,7.72,{giantW:2.68,giantH:4.75,giantName:'unchained-giant-door',humanName:'unchained-freedman-door'});
   vrGaulGableRoof(21.2,16.0,py+wh,4.65,{mk:'thatch',col:P('thatchFern')});
   vrChimney(-7.4,py+wh,-4.8,2.55);
   /* Crowned over the great portal by a 1.2 m gleaming gold Freedman's Torc & defaced Dalab Eye */
   vrTorcBoss(-2.0,py+5.85,8.08,0,.58,{mk:'gold'});
   for(const sx of [-8.0,8.0])vrBreacanBanner(sx,py+wh-.35,8.05,0,1.12,2.55,{});
   for(const sx of [-5.2,5.2])vrOghamFolkStele(sx,0,9.35,0,4.15,{w:.50,seed:9541+(sx>0?12:5)});
   /* Bespoke Hall of the Unchained hero stations: collar-melting Torc hearth + subdermal-marker excision surgery + defaced-Eye shrine! */
   FURNISH('vrivolci_hero_torc_hearth',-4.8,py+.02,-3.6,0);
   FURNISH('vrivolci_hero_excision_table',4.6,py+.02,-2.4,0);
   FURNISH('vrivolci_hero_defaced_lintel_shrine',0,py+.02,-6.9,0);
   FURNISH('vrivolci_poor_dual_bench',0,py+.02,2.2,PI);
   FURNISH('vrivolci_court_banner',-7.8,py+.02,-7.1,0);
   vrWarmLamp(-4.8,py+3.0,-3.6,true);
   vrWarmLamp(4.6,py+2.8,-2.4,true);
  });
  vrCompoundStair(0,9.15,0,py,PI,{w:4.0});
  vrWalkTarget('approach',0,0,10.35,{outside:true});
  vrWalkTarget('sanctuary',0,py,-.85,{});
 }
});

/* 2. vr_spiral_trilithon_shrine: Tiwanaku/Dalab cyclopean trilithon ring crowned with Gaulish thatch & clockwise gold spirla */
defBuilding({
 key:'vr_spiral_trilithon_shrine',
 name:'Spiral-recarved trilithon drum shrine',
 seed:9542,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.55,
 w:18.8,
 d:19.8,
 h:14.8,
 tags:{types:['religious'],wealth:null,style:VR_STYLES.dalabGaul,role:'shrine',job:'worship',lit:true},
 build(){
  vrBindRec(DEFS.vr_spiral_trilithon_shrine);
  const py=.72,wh=5.55,R=6.45;
  W(0,0,-.65,0,()=>{
   vrDrumPlinth(R,py);
   vrHollowDrum(R,py,wh,{mode:'dalab-gaul',dualScale:true,doorW:2.48,doorH:VR_GIANT_DOOR,doorName:'trilithon-shrine'});
   vrConicalGaulRoof(R,py+wh,5.35,{mk:'thatch',col:P('thatch'),plinthY:py});
   FURNISH('vrivolci_hero_defaced_lintel_shrine',0,py+.02,-4.6,0);
   FURNISH('vrivolci_common_ablaq_hearth',0,py+.02,0,0);
   FURNISH('vrivolci_poor_dual_bench',-3.2,py+.02,-1.2,PI*.5);
   FURNISH('vrivolci_common_fire_brazier',3.2,py+.02,1.2,0);
   vrWarmLamp(0,py+2.6,0,true);
  });
  vrCompoundStair(0,R+2.25,0,py,PI,{w:3.2});
  vrWalkTarget('approach',0,0,R+3.15,{outside:true});
  vrWalkTarget('shrine',0,py,-.65,{});
 }
});

/* 3. vr_defaced_eye_monument: freestanding Gate-Step oath monolith ("Wi Vrivolci, no Labgedoi!") */
defBuilding({
 key:'vr_defaced_eye_monument',
 name:'Chiselled-Eye and Freedmans Torc oath monolith',
 seed:9543,
 cls:'building',
 cut:false,
 giant:false,
 solidMarker:true,
 vaultH:0,
 w:8.2,
 d:8.2,
 h:8.6,
 tags:{types:['religious','civic'],wealth:null,style:VR_STYLES.dalabGaul,role:'monument',lit:true},
 build(){
  vrBindRec(DEFS.vr_defaced_eye_monument);
  svNoWalk(()=>{
   cyl('basalt',0,0,0,3.15,.52,P('basaltDark'),12,2.85,false);
   cyl('travertine',0,.52,0,2.45,.28,P('travertine'),12,2.30,false);
   /* Massive salvaged Tiwanaku/Dalab gateway monolith recarved with spiral & gold Torc */
   for(const sx of [-1.25,1.25])box('basalt',sx,.80,0,.68,4.65,.68,P('basalt'));
   box('tuff',0,5.45,0,3.85,.82,.84,P('tuff'));
   vrDefacedEyeBoss(0,5.86,.44,0,2.15,.68,{});
   vrDefacedEyeBoss(0,5.86,-.44,PI,2.15,.68,{});
   vrTorcBoss(0,6.85,0,0,.52,{mk:'gold'});
  });
  vrWarmLamp(0,1.65,1.45,false);
 }
});

/* 4. vr_barrow_cairn: turf-and-basalt Unchained ancestor barrow tholos */
defBuilding({
 key:'vr_barrow_cairn',
 name:'Unchained ancestor basalt and turf barrow',
 seed:9544,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.35,
 w:18.2,
 d:19.4,
 h:13.2,
 tags:{types:['funerary','religious'],wealth:null,style:VR_STYLES.dalabGaul,role:'tomb',lit:true},
 build(){
  vrBindRec(DEFS.vr_barrow_cairn);
  const py=.62,wh=5.35,R=6.25;
  W(0,0,-.65,0,()=>{
   vrDrumPlinth(R,py);
   vrHollowDrum(R,py,wh,{mode:'ablaq-murus',dualScale:true,doorW:2.45,doorH:VR_GIANT_DOOR,winFacets:[5,11],doorName:'barrow'});
   svNoWalk(()=>{
    cyl('turf',0,py+wh-.12,0,R+.38,1.85,P('turf'),16,R*.72,false);
    cone('turf',0,py+wh+1.70,0,R*.74,2.65,P('turf'),16);
    cyl('basalt',0,py+wh+4.32,0,.92,.38,P('basaltDark'),12,.82,false);
   });
   vrTorcBoss(0,py+wh+5.05,0,0,.38,{mk:'gold'});
   vrSpiralBoss(0,py+wh+5.05,.04,0,.24,{mk:'bronze',backing:false});
   FURNISH('vrivolci_hero_defaced_lintel_shrine',0,py+.02,-4.4,0);
   FURNISH('vrivolci_common_fire_brazier',-2.6,py+.02,0,0);
   FURNISH('vrivolci_common_fire_brazier',2.6,py+.02,0,0);
   FURNISH('vrivolci_common_chest',0,py+.02,1.8,PI);
   vrWarmLamp(0,py+2.4,0,true);
  });
  vrCompoundStair(0,R+2.15,0,py,PI,{w:3.1});
  vrWalkTarget('approach',0,0,R+3.05,{outside:true});
  vrWalkTarget('chamber',0,py,-.65,{});
 }
});
