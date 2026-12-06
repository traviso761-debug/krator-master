/* prefix: vr */
// ================================================================= VRIVOLCI RICH COMPOUNDS: TORC CAPTAINS & TRILITHON DUN-HALLS
// Monumental Dalab-cyclopean & Shumari-ablaq halls crowned with soaring Gaulish thatch/slate roofs, defaced-Eye clockwise
// spirals, Freedman's Torcs, checked breacan banners, and Giant + human dual-scale portals.

/* 1. vr_torc_captain_hall: Shumari-ablaq & cedar-murus Torc-captain bayt crowned with twin Gaulish gable-horn slate/thatch roofs */
defBuilding({
 key:'vr_torc_captain_hall',
 name:'Torc-captain ablaq and Gaulish gable hall',
 seed:9531,
 variants:2,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:6.15,
 w:22.8,
 d:20.8,
 h:15.8,
 tags:{types:['dwelling-multi'],wealth:'rich',style:VR_STYLES.shumariGaul,role:'dwelling',lit:true},
 build(o){
  const v=(o&&o.v)|0;
  vrBindRec(DEFS.vr_torc_captain_hall);
  const py=.88,wh=6.15;
  W(0,0,-.85,0,()=>{
   vrIshigakiPlinth(19.4,14.8,py,{});
   vrHollowBox(19.0,14.4,py,wh,{
    t:.62,mode:'ablaq-murus',
    front:[
     {x:-1.8,y:py,w:2.65,h:4.65,kind:'door'},
     {x:2.8,y:py,w:1.38,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-6.4,y:py+2.25,w:1.22,h:1.95,kind:'window',glassKind:'lit'},
     {x:6.6,y:py+1.45,w:1.10,h:1.65,kind:'window',glassKind:'lit'}
    ],
    back:[
     {x:-5.4,y:py+2.30,w:1.20,h:1.85,kind:'window',glassKind:'lit'},
     {x:0,y:py+2.45,w:1.35,h:1.95,kind:'window',glassKind:'lit'},
     {x:5.4,y:py+2.30,w:1.20,h:1.85,kind:'window',glassKind:'lit'}
    ],
    left:[{x:0,y:py+2.30,w:1.20,h:1.85,kind:'window',glassKind:'lit'}],
    right:[{x:0,y:py+2.30,w:1.20,h:1.85,kind:'window',glassKind:'lit'}]
   });
   vrDualPortal(-1.8,2.8,py,7.02,{giantW:2.58,giantH:4.65,giantName:'captain-giant-door',humanName:'captain-freedman-door'});
   vrGaulGableRoof(19.2,14.6,py+wh,4.25,{mk:v?'slate':'thatch',col:P(v?'slate':'thatchFern')});
   vrChimney(-6.8,py+wh,-4.2,2.25);
   vrTorcBoss(-1.8,py+5.65,7.35,0,.46,{mk:'gold'});
   for(const sx of [-7.2,7.2])vrBreacanBanner(sx,py+wh-.35,7.32,0,1.05,2.35,{});
   for(const sx of [-4.6,4.6])vrOghamFolkStele(sx,0,8.55,0,3.75,{w:.46,seed:9531+(sx>0?11:4)});
   FURNISH('vrivolci_hero_council_throne',-1.8,py+.02,-5.0,0);
   FURNISH('vrivolci_hero_defaced_lintel_shrine',4.8,py+.02,-6.3,0);
   FURNISH('vrivolci_common_feast_table',-1.8,py+.02,-.6,0);
   FURNISH('vrivolci_poor_giant_bed',6.6,py+.02,-1.8,-PI*.5);
   FURNISH('vrivolci_court_banner',-7.2,py+.02,-6.4,0);
   vrWarmLamp(0,py+3.2,0,true);
  });
  vrCompoundStair(0,8.35,0,py,PI,{w:3.6});
  vrWalkTarget('approach',0,0,9.45,{outside:true});
  vrWalkTarget('hall',0,py,-.85,{});
 }
});

/* 2. vr_chieftain_trilithon_dun: monumental 17 m Dalab-cyclopean drum crowned by soaring Gaulish conical fern-thatch & gold Torc */
defBuilding({
 key:'vr_chieftain_trilithon_dun',
 name:'Great Dalab-drum and Gaulish thatch chieftain dun',
 seed:9532,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:6.25,
 w:23.8,
 d:24.8,
 h:17.2,
 tags:{types:['dwelling-multi','civic'],wealth:'rich',style:VR_STYLES.dalabGaul,role:'dwelling',landmark:true,lit:true},
 build(){
  vrBindRec(DEFS.vr_chieftain_trilithon_dun);
  const py=.92,wh=6.25,R=8.65;
  W(0,0,-.85,0,()=>{
   vrDrumPlinth(R,py);
   vrHollowDrum(R,py,wh,{mode:'dalab-gaul',t:.68,dualScale:true,doorW:2.65,doorH:4.65,winFacets:[4,7,10,13],doorName:'trilithon-dun'});
   vrConicalGaulRoof(R,py+wh,6.95,{mk:'thatch',col:P('thatchFern'),plinthY:py,porchW:4.25,porchD:2.05});
   for(const sx of [-2.45,2.45])vrOghamFolkStele(sx,0,R+2.25,0,4.05,{w:.48,seed:9532+(sx>0?9:3)});
   for(const a of [-.48,.48,-1.25,1.25]){
    vrBreacanBanner(Math.sin(a)*(R+.20),py+wh-.35,Math.cos(a)*(R+.20),a,1.05,2.35,{});
   }
   FURNISH('vrivolci_hero_council_throne',0,py+.02,-5.6,0);
   FURNISH('vrivolci_common_ablaq_hearth',0,py+.02,.6,0);
   FURNISH('vrivolci_common_feast_table',-3.8,py+.02,-1.2,PI*.5);
   FURNISH('vrivolci_common_feast_table',3.8,py+.02,-1.2,-PI*.5);
   FURNISH('vrivolci_hero_defaced_lintel_shrine',0,py+.02,-7.6,0);
   vrWarmLamp(0,py+3.2,0,true);
  });
  vrCompoundStair(0,R+2.55,0,py,PI,{w:3.8});
  vrWalkTarget('approach',0,0,R+3.65,{outside:true});
  vrWalkTarget('dun-hall',0,py,-.85,{});
 }
});
