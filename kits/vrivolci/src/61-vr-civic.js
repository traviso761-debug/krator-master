/* prefix: vr */
// ================================================================= VRIVOLCI CIVIC HALLS: COUNCIL OF TORCS & RUNAWAY SANCTUARIES
// Council of Torcs dual-scale moot hall, runaway refuge inn, warm rille-plunge bathhouse, neutral caravan truce court,
// Ogham-and-folk-letter lore school, and Talovolci/Shumari envoy lodge.

/* 1. vr_council_of_torcs: Great Council of Torcs dual-scale speaker hall (uses bespoke vrivolci_hero_council_throne) */
defBuilding({
 key:'vr_council_of_torcs',
 name:'Council of Torcs dual-scale moot hall',
 seed:9551,
 variants:2,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:6.65,
 w:25.4,
 d:20.6,
 h:16.8,
 tags:{types:['civic'],wealth:null,style:VR_STYLES.shumariGaul,role:'civic',job:'scribing',landmark:true,lit:true},
 build(o){
  const v=(o&&o.v)|0;
  vrBindRec(DEFS.vr_council_of_torcs);
  const py=.90,wh=6.65;
  W(0,0,-.85,0,()=>{
   vrIshigakiPlinth(22.4,15.2,py,{});
   vrHollowBox(22.0,14.8,py,wh,{
    t:.64,mode:v?'dalab-gaul':'ablaq-murus',
    front:[
     {x:-2.0,y:py,w:2.70,h:4.70,kind:'door'},
     {x:3.0,y:py,w:1.40,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-7.4,y:py+2.30,w:1.25,h:2.0,kind:'window',glassKind:'lit'},
     {x:7.4,y:py+2.30,w:1.25,h:2.0,kind:'window',glassKind:'lit'}
    ],
    back:[
     {x:-6.2,y:py+2.65,w:1.25,h:1.95,kind:'window',glassKind:'lit'},
     {x:0,y:py+2.80,w:1.45,h:2.10,kind:'window',glassKind:'lit'},
     {x:6.2,y:py+2.65,w:1.25,h:1.95,kind:'window',glassKind:'lit'}
    ],
    left:[{x:0,y:py+2.65,w:1.25,h:1.90,kind:'window',glassKind:'lit'}],
    right:[{x:0,y:py+2.65,w:1.25,h:1.90,kind:'window',glassKind:'lit'}]
   });
   vrDualPortal(-2.0,3.0,py,7.22,{giantW:2.65,giantH:4.70,giantName:'council-giant-door',humanName:'council-freedman-door'});
   /* Shoulder-height (+2.35 m) freedman mezzanine gallery so human tribunes stand eye-to-eye with Vrivolci Giants */
   vrFreedmanGallery(20.6,13.4,py,2.35,{depth:1.85});
   vrGaulGableRoof(22.2,15.0,py+wh,4.45,{mk:'slate',col:P('slate')});
   vrTorcBoss(-2.0,py+5.80,7.58,0,.54,{mk:'gold'});
   for(const sx of [-8.4,8.4])vrBreacanBanner(sx,py+wh-.35,7.55,0,1.08,2.45,{});
   for(const sx of [-5.4,5.4])vrOghamFolkStele(sx,0,8.85,0,4.05,{w:.48,seed:9551+(sx>0?7:2)});
   FURNISH('vrivolci_hero_council_throne',0,py+.02,-4.3,0);
   FURNISH('vrivolci_hero_defaced_lintel_shrine',5.2,py+.02,-4.5,0);
   FURNISH('vrivolci_common_feast_table',-4.2,py+.02,.2,PI*.5);
   FURNISH('vrivolci_common_feast_table',4.2,py+.02,.2,-PI*.5);
   FURNISH('vrivolci_common_ablaq_hearth',0,py+.02,1.2,0);
   vrWarmLamp(0,py+3.5,0,true);
  });
  vrCompoundStair(0,8.55,0,py,PI,{w:4.0});
  vrWalkTarget('approach',0,0,9.75,{outside:true});
  vrWalkTarget('council-hall',0,py,-.85,{});
 }
});

/* 2. vr_runaway_sanctuary_inn: Hollow-Way sanctuary inn, tavern & newly-freed refuge hall */
defBuilding({
 key:'vr_runaway_sanctuary_inn',
 name:'Runaway sanctuary inn and breacan tavern',
 seed:9552,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.65,
 w:21.2,
 d:18.6,
 h:14.8,
 tags:{types:['inn','tavern'],wealth:'middle',style:VR_STYLES.shumariGaul,role:'inn',job:'brewing',lit:true},
 build(){
  vrBindRec(DEFS.vr_runaway_sanctuary_inn);
  const py=.72,wh=5.65;
  W(0,0,-.75,0,()=>{
   vrIshigakiPlinth(18.2,13.8,py,{});
   vrHollowBox(17.8,13.4,py,wh,{
    t:.58,mode:'ablaq-murus',
    front:[
     {x:-1.8,y:py,w:2.52,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.6,y:py,w:1.35,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-6.0,y:py+1.85,w:1.25,h:1.80,kind:'window',glassKind:'lit'},
     {x:6.2,y:py+1.35,w:1.10,h:1.55,kind:'window',glassKind:'lit'}
    ],
    back:[{x:-4.4,y:py+2.10,w:1.05,h:1.65,kind:'window',glassKind:'amber'},{x:4.4,y:py+2.10,w:1.05,h:1.65,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.10,w:1.05,h:1.65,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.10,w:1.05,h:1.65,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.8,2.6,py,6.52,{giantName:'inn-giant-door',humanName:'inn-freedman-door'});
   vrGaulGableRoof(18.0,13.6,py+wh,4.05,{mk:'thatch',col:P('thatch')});
   vrChimney(-6.4,py+wh,-3.8,2.25);
   FURNISH('vrivolci_common_feast_table',-2.8,py+.02,-.2,0);
   FURNISH('vrivolci_common_ablaq_hearth',0,py+.02,-4.2,0);
   FURNISH('vrivolci_poor_freedman_bunk',6.4,py+.02,-3.2,-PI*.5);
   FURNISH('vrivolci_poor_giant_bed',-6.4,py+.02,1.8,PI*.5);
   FURNISH('vrivolci_trade_barrel',5.8,py+.02,2.4,-PI*.5);
   vrWarmLamp(0,py+2.8,0,true);
  });
  vrCompoundStair(0,7.65,0,py,PI,{w:3.4});
  vrWalkTarget('approach',0,0,8.65,{outside:true});
  vrWalkTarget('taproom',0,py,-.75,{});
 }
});

/* 3. vr_rille_plunge_bath: warm volcanic headvent & rille-fed ablaq bathhouse + healing ward */
defBuilding({
 key:'vr_rille_plunge_bath',
 name:'Warm rille-fed ablaq bathhouse and infirmary',
 seed:9553,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.55,
 w:20.6,
 d:18.4,
 h:14.2,
 tags:{types:['civic','infrastructure'],wealth:null,style:VR_STYLES.shumariGaul,role:'bath',job:'healing',lit:true},
 build(){
  vrBindRec(DEFS.vr_rille_plunge_bath);
  const py=.68,wh=5.55;
  W(-2.2,0,-.65,0,()=>{
   vrIshigakiPlinth(14.2,13.6,py,{});
   vrHollowBox(13.8,13.2,py,wh,{
    t:.58,mode:'ablaq-murus',
    front:[
     {x:-1.4,y:py,w:2.48,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.4,y:py,w:1.32,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-4.6,y:py+2.05,w:1.10,h:1.75,kind:'window',glassKind:'lit'}
    ],
    back:[{x:0,y:py+2.15,w:1.25,h:1.80,kind:'window',glassKind:'lit'}],
    left:[{x:0,y:py+2.15,w:1.15,h:1.75,kind:'window',glassKind:'lit'}],
    right:[{x:0,y:py+2.15,w:1.15,h:1.75,kind:'window',glassKind:'lit'}]
   });
   vrDualPortal(-1.4,2.4,py,6.42,{giantName:'bath-giant-door',humanName:'bath-freedman-door'});
   vrGaulGableRoof(14.0,13.4,py+wh,3.65,{mk:'slate',col:P('slate')});
   vrChimney(-4.8,py+wh,-4.4,2.45);
   FURNISH('vrivolci_works_herb_bench',0,py+.02,-4.8,0);
   FURNISH('vrivolci_works_sickbed',-4.4,py+.02,-1.8,PI*.5);
   FURNISH('vrivolci_poor_dual_bench',4.2,py+.02,-1.8,-PI*.5);
   FURNISH('vrivolci_common_fire_brazier',0,py+.02,.6,0);
   vrWarmLamp(0,py+2.6,0,true);
  });
  /* Outdoor steaming flood-basalt plunge basin on +X */
  svNoWalk(()=>{
   box('paving',6.8,0,-.65,4.8,py,12.2,P('paving'));
   box('basalt',6.8,py,-.65,3.8,.58,9.6,P('basalt'));
   box('travertine',6.8,py+.52,-.65,3.9,.08,9.7,P('travertine'));
   box('plain',6.8,py+.48,-.65,3.1,.06,8.9,0x3c7b84);
  });
  vrCompoundStair(-2.2,7.55,0,py,PI,{w:3.2});
  vrWalkTarget('approach',-2.2,0,8.55,{outside:true});
  vrWalkTarget('bath-hall',-2.2,py,-.65,{});
 }
});

/* 4. vr_caravan_truce_court: Da-Geytstep neutral caravan truce caravanserai & customs weigh-house */
defBuilding({
 key:'vr_caravan_truce_court',
 name:'Gate-Step caravan truce court and customs house',
 seed:9554,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.60,
 w:22.4,
 d:19.4,
 h:14.4,
 tags:{types:['civic','market'],wealth:'middle',style:VR_STYLES.shumariGaul,role:'customs',job:'customs',lit:true},
 build(){
  vrBindRec(DEFS.vr_caravan_truce_court);
  const py=.70,wh=5.60;
  W(0,0,-.75,0,()=>{
   vrIshigakiPlinth(19.2,14.2,py,{});
   vrHollowBox(18.8,13.8,py,wh,{
    t:.60,mode:'ablaq-murus',
    front:[
     {x:-1.8,y:py,w:2.55,h:VR_GIANT_DOOR,kind:'door'},
     {x:2.7,y:py,w:1.35,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-6.2,y:py+2.05,w:1.15,h:1.75,kind:'window',glassKind:'lit'},
     {x:6.2,y:py+2.05,w:1.15,h:1.75,kind:'window',glassKind:'lit'}
    ],
    back:[{x:-4.6,y:py+2.10,w:1.10,h:1.70,kind:'window',glassKind:'amber'},{x:4.6,y:py+2.10,w:1.10,h:1.70,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+2.10,w:1.10,h:1.70,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.10,w:1.10,h:1.70,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.8,2.7,py,6.72,{giantName:'truce-giant-door',humanName:'truce-freedman-door'});
   vrGaulGableRoof(19.0,14.0,py+wh,3.85,{mk:'slate',col:P('slate')});
   for(const sx of [-7.0,7.0])vrBreacanBanner(sx,py+wh-.35,7.05,0,1.0,2.2,{});
   FURNISH('vrivolci_works_weigh_scale',-2.4,py+.02,-2.6,0);
   FURNISH('vrivolci_works_tally_board',-7.4,py+.02,-2.2,PI*.5);
   FURNISH('vrivolci_works_scribe_desk',3.6,py+.02,-2.8,0);
   FURNISH('vrivolci_common_chest',6.8,py+.02,1.8,-PI*.5);
   vrWarmLamp(0,py+2.8,0,true);
  });
  vrCompoundStair(0,7.85,0,py,PI,{w:3.4});
  vrWalkTarget('approach',0,0,8.85,{outside:true});
  vrWalkTarget('truce-hall',0,py,-.75,{});
 }
});

/* 5. vr_lore_stave_school: dual-tongue Talovolci Ogham & runaway freedman literacy hall */
defBuilding({
 key:'vr_lore_stave_school',
 name:'Ogham-stave and freedman literacy hall',
 seed:9555,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.45,
 w:18.2,
 d:18.8,
 h:14.4,
 tags:{types:['civic'],wealth:'middle',style:VR_STYLES.dalabGaul,role:'school',job:'scribing',lit:true},
 build(){
  vrBindRec(DEFS.vr_lore_stave_school);
  const py=.66,wh=5.45,R=6.35;
  W(0,0,-.65,0,()=>{
   vrDrumPlinth(R,py);
   vrHollowDrum(R,py,wh,{mode:'dalab-gaul',dualScale:true,doorW:2.45,doorH:VR_GIANT_DOOR,doorName:'school'});
   vrConicalGaulRoof(R,py+wh,5.15,{mk:'slate',col:P('slate'),plinthY:py});
   FURNISH('vrivolci_works_scribe_desk',-2.8,py+.02,-1.6,PI*.5);
   FURNISH('vrivolci_works_tally_board',0,py+.02,-4.4,0);
   FURNISH('vrivolci_poor_dual_bench',2.6,py+.02,-1.2,-PI*.5);
   FURNISH('vrivolci_common_fire_brazier',0,py+.02,1.2,0);
   vrWarmLamp(0,py+2.6,0,true);
  });
  vrCompoundStair(0,R+2.20,0,py,PI,{w:3.1});
  vrWalkTarget('approach',0,0,R+3.10,{outside:true});
  vrWalkTarget('school',0,py,-.65,{});
 }
});

/* 6. vr_envoy_truce_lodge: diplomatic lodge for Talovolci highland kin & Shumari/Voth truce envoys */
defBuilding({
 key:'vr_envoy_truce_lodge',
 name:'Talovolci-kin and truce envoy ablaq lodge',
 seed:9556,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:5.75,
 w:19.6,
 d:18.4,
 h:14.6,
 tags:{types:['civic','dwelling-multi'],wealth:'rich',style:VR_STYLES.shumariGaul,role:'embassy',lit:true},
 build(){
  vrBindRec(DEFS.vr_envoy_truce_lodge);
  const py=.76,wh=5.75;
  W(0,0,-.75,0,()=>{
   vrIshigakiPlinth(16.4,13.6,py,{});
   vrHollowBox(16.0,13.2,py,wh,{
    t:.58,mode:'ablaq-murus',
    front:[
     {x:-1.6,y:py,w:2.55,h:4.55,kind:'door'},
     {x:2.6,y:py,w:1.35,h:VR_HUMAN_DOOR,kind:'door'},
     {x:-5.4,y:py+2.15,w:1.15,h:1.80,kind:'window',glassKind:'lit'},
     {x:5.4,y:py+2.15,w:1.15,h:1.80,kind:'window',glassKind:'lit'}
    ],
    back:[{x:-4.0,y:py+2.20,w:1.15,h:1.75,kind:'window',glassKind:'lit'},{x:4.0,y:py+2.20,w:1.15,h:1.75,kind:'window',glassKind:'lit'}],
    left:[{x:0,y:py+2.20,w:1.15,h:1.75,kind:'window',glassKind:'lit'}],
    right:[{x:0,y:py+2.20,w:1.15,h:1.75,kind:'window',glassKind:'lit'}]
   });
   vrDualPortal(-1.6,2.6,py,6.42,{giantW:2.50,giantH:4.55,giantName:'envoy-giant-door',humanName:'envoy-freedman-door'});
   vrGaulGableRoof(16.2,13.4,py+wh,3.85,{mk:'thatch',col:P('thatchFern')});
   for(const sx of [-6.0,6.0])vrBreacanBanner(sx,py+wh-.35,6.72,0,1.0,2.25,{});
   FURNISH('vrivolci_hero_council_throne',-1.6,py+.02,-4.4,0);
   FURNISH('vrivolci_common_feast_table',0,py+.02,-.2,0);
   FURNISH('vrivolci_poor_giant_bed',5.4,py+.02,-2.2,-PI*.5);
   FURNISH('vrivolci_court_banner',-6.2,py+.02,-5.8,0);
   vrWarmLamp(0,py+2.8,0,true);
  });
  vrCompoundStair(0,7.55,0,py,PI,{w:3.3});
  vrWalkTarget('approach',0,0,8.55,{outside:true});
  vrWalkTarget('envoy-hall',0,py,-.75,{});
 }
});
