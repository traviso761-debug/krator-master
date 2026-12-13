// prefix: pr
// ================================================================= RING SEA PIRATE ENCLAVE LANDMARKS (seeds 38011..38014)
// [draw]. Four hollow, walkable, furnished Ring Sea Pirate harbour & headland anchors:
//   1. pir-grog-tavern    (seed 38011, 18.0 x 15.6 x 9.8)  — The Careened Hulk Grog-House & Corsair Mess
//   2. pir-careening-slip (seed 38012, 19.6 x 16.4 x 10.6) — Careening Hulk Slipway & Shipbreaker Rig
//   3. pir-smuggler-vault (seed 38013, 16.8 x 14.8 x 10.2) — Porta Marr Smuggler Bodega & Prize-Assay Vault
//   4. pir-wrecker-beacon (seed 38014, 14.4 x 14.4 x 14.6) — Boiling Bay Sulfur Wrecker Beacon & Lantaka Battery

function prRectPoly(w,d,cx,cz){
 const x0=+(cx-w*.5).toFixed(3),x1=+(cx+w*.5).toFixed(3);
 const z0=+(cz-d*.5).toFixed(3),z1=+(cz+d*.5).toFixed(3);
 return[[x0,z0],[x1,z0],[x1,z1],[x0,z1]];
}

/* 1. Interior spec: Careened Hulk Grog-House & Corsair Mess */
function prGrogTavernIx(tag){
 const sfx=tag==null?'0':String(tag);
 return{
  key:'pir-grog-tavern@'+sfx,
  name:'Careened Hulk Grog-House and Corsair Mess',
  set:'noahs-regret',
  culture:'pirates',
  wealth:0.55,
  types:['tavern','inn'],
  residence:true,
  units:1,
  lot:[18.0,15.6],
  bodies:[],
  rooms:[
   {
    id:'taproom',kind:'mess',poly:prRectPoly(12.2,6.2,0,0.4),y:0.52,h:3.55,level:0,
    doors:[
     {at:[0,3.5],w:1.60,to:'street'},
     {at:[0,-2.7],w:1.35,to:'galley_berths'}
    ]
   },
   {
    id:'galley_berths',kind:'crew',poly:prRectPoly(12.2,3.6,0,-4.5),y:0.52,h:3.55,level:0,
    doors:[{at:[0,-2.7],w:1.35,to:'taproom'}]
   },
   {
    id:'poop_loft',kind:'pir_captain_cabin',poly:prRectPoly(7.6,5.2,0,-1.8),y:4.32,h:2.85,level:1,
    doors:[{at:[3.8,-1.8],w:1.20,to:'street'}]
   }
  ]
 };
}

/* 2. Interior spec: Careening Hulk Slipway & Shipbreaker Rig */
function prCareeningSlipIx(tag){
 const sfx=tag==null?'0':String(tag);
 return{
  key:'pir-careening-slip@'+sfx,
  name:'Careening Hulk Slipway and Shipbreaker Shed',
  set:'noahs-regret',
  culture:'pirates',
  wealth:0.45,
  types:['industry','shop'],
  residence:false,
  units:1,
  lot:[19.6,16.4],
  bodies:[],
  rooms:[
   {
    id:'wright_shop',kind:'workshop',poly:prRectPoly(7.2,8.8,-5.0,-1.2),y:0.48,h:3.40,level:0,
    doors:[
     {at:[-5.0,3.2],w:1.50,to:'street'},
     {at:[-1.4,-1.2],w:1.30,to:'cordage_store'}
    ]
   },
   {
    id:'cordage_store',kind:'store',poly:prRectPoly(3.4,5.4,0.3,-2.9),y:0.48,h:3.40,level:0,
    doors:[{at:[-1.4,-1.2],w:1.30,to:'wright_shop'}]
   }
  ]
 };
}

/* 3. Interior spec: Porta Marr Smuggler Bodega & Prize-Assay Vault */
function prSmugglerVaultIx(tag){
 const sfx=tag==null?'0':String(tag);
 return{
  key:'pir-smuggler-vault@'+sfx,
  name:'Porta Marr Smuggler Bodega and Prize-Assay Vault',
  set:'noahs-regret',
  culture:'pirates',
  wealth:0.78,
  types:['market','shop','civic'],
  residence:false,
  units:1,
  lot:[16.8,14.8],
  bodies:[],
  rooms:[
   {
    id:'bodega_hall',kind:'pir_prize_vault',poly:prRectPoly(11.6,5.4,0,0.6),y:0.54,h:3.65,level:0,
    doors:[
     {at:[0,3.3],w:1.65,to:'street'},
     {at:[0,-2.1],w:1.30,to:'specie_strongroom'}
    ]
   },
   {
    id:'specie_strongroom',kind:'store',poly:prRectPoly(11.6,3.4,0,-3.8),y:0.54,h:3.65,level:0,
    doors:[{at:[0,-2.1],w:1.30,to:'bodega_hall'}]
   },
   {
    id:'factor_wardroom',kind:'pir_captain_cabin',poly:prRectPoly(8.4,5.4,-1.2,-1.2),y:4.42,h:2.95,level:1,
    doors:[{at:[3.0,-1.2],w:1.20,to:'street'}]
   }
  ]
 };
}

/* 4. Interior spec: Boiling Bay Sulfur Wrecker Beacon & Lantaka Battery */
function prWreckerBeaconIx(tag){
 const sfx=tag==null?'0':String(tag);
 return{
  key:'pir-wrecker-beacon@'+sfx,
  name:'Boiling Bay Sulfur Wrecker Beacon and Lantaka Battery',
  set:'noahs-regret',
  culture:'pirates',
  wealth:0.62,
  types:['military','infrastructure'],
  residence:false,
  units:1,
  lot:[14.4,14.4],
  bodies:[],
  rooms:[
   {
    id:'guard_casemate',kind:'guard',poly:prRectPoly(8.6,4.8,0,0.8),y:0.62,h:3.45,level:0,
    doors:[
     {at:[0,3.2],w:1.45,to:'street'},
     {at:[0,-1.6],w:1.25,to:'sulfur_magazine'}
    ]
   },
   {
    id:'sulfur_magazine',kind:'armoury',poly:prRectPoly(8.6,3.4,0,-3.3),y:0.62,h:3.45,level:0,
    doors:[{at:[0,-1.6],w:1.25,to:'guard_casemate'}]
   }
  ]
 };
}

/* ---------------------------------------------------------------- 1. CAREENED HULK GROG-HOUSE & CORSAIR MESS */
function prBuildGrogTavern(o){
 const v=(o&&o.v)|0;
 reseed(38011+v*31);
 const lotW=18.0,lotD=15.6,targetH=9.8,y0=0.52;
 prLotCurb(lotW,lotD,y0,38011+v,{frontGap:4.6});
 W(0,0,-0.8,0,()=>prPlinth(13.6,9.8,y0,{mk:'coral',topMk:'deck',barnacles:true}));

 /* Ground-floor coral-rag & ship-plank taproom + rear galley/berths */
 W(0,0,-0.8,0,()=>{
  prHollowBlock(13.2,9.4,y0,3.62,{
   t:.36,mk:'coral',motif:'marr',ceiling:true,
   front:[
    {kind:'door',x:0,y:y0,w:1.65,h:2.35},
    {kind:'window',x:-4.2,y:y0+.85,w:1.15,h:1.15,gunport:true},
    {kind:'window',x:4.2,y:y0+.85,w:1.15,h:1.15,gunport:true}
   ],
   back:[
    {kind:'window',x:-3.6,y:y0+.95,w:.95,h:.95,gunport:true},
    {kind:'window',x:3.6,y:y0+.95,w:.95,h:.95,gunport:true}
   ],
   left:[{kind:'window',x:0,y:y0+.90,w:1.05,h:1.05,gunport:true}],
   right:[{kind:'window',x:0,y:y0+.90,w:1.05,h:1.05,gunport:true}]
  });
  prStepbackSkirt(13.2,9.4,0,-1.0,8.4,5.8,y0+3.80,{motif:'marr',walkSide:1,hasGallery:true});
  /* Internal partition between taproom and rear galley/berths */
  W(0,0,-1.9,0,()=>prWallPanel(12.4,y0,3.60,[{kind:'door',x:0,y:y0,w:1.40,h:2.20}],{t:.24,mk:'planks'}));
  prDoorPortal(0,y0,4.70,0,1.65,2.35,'ship_bulkhead',{open:.35});
  prMarrArcadeFront(13.2,y0,3.62,4.72,0,1.65,2.35);
 });
 prNavStair(0,0,5.25,0,y0,3.92,2.10,{rail:false});

 /* Patched tanja sail front drinking-porch + Marr wrought-iron upper gallery */
 prPatchedSailAwning(0,y0+3.35,3.90,0,10.8,2.85,{motif:'marr',patches:3,seed:v+1});
 prMarrIronGallery(0,y0+3.80,3.90,0,9.2,1.55);

 /* Upper captain's wardroom under an upturned clinker ship hull roof! */
 const y1=y0+3.80;
 W(0,0,-1.8,0,()=>{
  prHollowBlock(8.4,5.8,y1,2.65,{
   t:.30,mk:'hull',col:P('mahogany'),
   front:[
    {kind:'window',x:-2.2,y:y1+.68,w:.88,h:1.05,glassKind:'amber'},
    {kind:'window',x:2.2,y:y1+.68,w:.88,h:1.05,glassKind:'amber'}
   ],
   back:[{kind:'window',x:0,y:y1+.72,w:1.10,h:1.00,glassKind:'amber'}],
   left:[{kind:'window',x:0,y:y1+.75,w:.85,h:.85,gunport:true}],
   right:[{kind:'door',x:0,y:y1,w:1.20,h:2.05}]
  });
  prDoorPortal(4.20,y1,0,PI*.5,1.20,2.05,'ship_bulkhead',{open:.25});
  prShipsWheelOculus(0,y1+1.55,2.94,0,.64,{lit:true});
  prInvertedHullRoof(8.4,5.8,y1+2.65,2.45,{alongX:true,antifoul:true,motif:'marr'});
 });
 /* Walkable exterior side landing + clear outside companionway stair up to the roof terrace & poop loft */
 box('deck',6.45,y1-.12,-1.8,3.10,.12,2.80,P('deckPlank'));
 prNavStair(7.35,0,3.65,7.35,y1,-0.44,1.32,{rail:true});

 /* Projecting raked bowsprit boom with glowing lantern + Hooked-Sun tavern sign + yard casks */
 prBowspritBoom(0,y1+2.35,1.15,0,2.85,{lit:true,sulfur:false});
 prHookedSunJack(0,y0+2.95,4.12,0,1.05);
 prCapstanRig(-6.4,0.04,4.8);
 prKedgeAnchor(6.3,0.04,5.0,-.45,1.05);
 prPeakPennantMast(0,y1+4.95,-1.8,targetH,{hyk:false});

 prWalkTarget('outside',0,0,6.6,{outside:true});
 prWalkTarget('taproom',0,y0,0.4);
 prWalkTarget('galley_berths',0,y0,-4.5);
 prWalkTarget('poop_loft',0,y1,-1.8);

 if(CURREC)CURREC.ix=prGrogTavernIx(v);
 const svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;
 if(!svixOn){
  FURNISH('pirates_grog_puncheon_tavern_counter',-2.6,y0+.02,-0.8,0);
  FURNISH('pirates_hooked_sun_sea_chest_table',2.4,y0+.02,0.5,0);
  FURNISH('pirates_ships_wheel_chandelier_table',-2.4,y0+.02,1.6,0);
  FURNISH('pirates_rope_coil_bollard_seat',2.4,y0+.02,1.5,PI);
  FURNISH('pirates_canvas_hammock_berth_rack',-3.2,y0+.02,-4.5,0);
  FURNISH('pirates_ruephus_catamaran_throne',0,y1+.02,-2.8,0);
 }
}

defBuilding({
 key:'pir-grog-tavern',
 name:'Careened Hulk Grog-House and Corsair Mess',
 seed:38011,
 cls:'building',
 kind:'tavern',
 w:18.0,d:15.6,h:9.8,
 cut:true,
 variants:2,
 budget:120000,
 tags:{culture:'post-apoc',style:'ringsea-pirates',state:'salvage',wealth:'middle',types:['tavern','inn'],job:'brewing',lit:true},
 build:prBuildGrogTavern
});

/* ---------------------------------------------------------------- 2. CAREENING HULK SLIPWAY & SHIPBREAKER RIG */
function prBuildCareeningSlip(o){
 const v=(o&&o.v)|0;
 reseed(38012+v*31);
 const lotW=19.6,lotD=16.4,targetH=10.6,y0=0.48;
 prLotCurb(lotW,lotD,y0,38012+v,{frontGap:5.4});

 /* Left side (-X): Shipwright coral-and-plank shed + cordage loft under Islander horned thatch */
 W(-5.0,0,-1.2,0,()=>{
  prPlinth(8.0,9.6,y0,{mk:'coral',topMk:'deck'});
  prHollowBlock(7.8,9.4,y0,3.45,{
   t:.32,mk:'planks',motif:'islander',
   front:[
    {kind:'door',x:0,y:y0,w:1.55,h:2.28},
    {kind:'window',x:2.2,y:y0+.90,w:.95,h:.95,gunport:true}
   ],
   back:[{kind:'window',x:0,y:y0+.95,w:1.05,h:.95}],
   left:[{kind:'window',x:0,y:y0+.95,w:1.05,h:.95}],
   right:[{kind:'door',x:0,y:y0,w:1.35,h:2.15}]
  });
  prDoorPortal(0,y0,4.70,0,1.55,2.28,'islander_ancestor_posts',{open:.35});
  prIslanderGonjongRoof(7.8,9.4,y0+3.42,2.75,{alongX:false,tinPatch:false});
 });
 prNavStair(-5.0,0,4.45,-5.0,y0,3.55,1.85,{rail:false});

 /* Adjoining cordage & oakum store cell tucked flush beside the shipwright shed under matching palm-thatch lean-to roof */
 W(0.5,0,-2.9,0,()=>{
  prPlinth(3.4,6.0,y0,{mk:'coral',topMk:'deck'});
  prHollowBlock(3.4,5.8,y0,3.05,{
   t:.28,mk:'planks',motif:'islander',
   front:[{kind:'window',x:0,y:y0+.95,w:.85,h:.85,gunport:true}],
   back:[{kind:'window',x:0,y:y0+.95,w:.85,h:.85}],
   left:[{kind:'door',x:1.7,y:y0,w:1.30,h:2.10}],
   right:[{kind:'window',x:0,y:y0+.95,w:.85,h:.85,gunport:true}]
  });
  svNoWalk(()=>{
   const yHi=y0+3.38,yLo=y0+2.98;
   /* (+X,-Y,0) x (0,0,+Z) = (-Y,+X,0)? Wait: (dx,-dy,0) x (0,0,dz) = (-dy*dz, -dx*dz, 0) -> -Y! So flip:true gives +Y! */
   psurf('palm',(u,vv)=>[lerp(-1.62,1.94,u),lerp(yHi,yLo,u),(vv-.5)*6.18],4,4,P('thatchGold'),{flip:true});
   psurf('bamboo',(u,vv)=>[lerp(-1.60,1.92,u),lerp(yHi,yLo,u)-.04,(vv-.5)*6.12],4,4,P('bamboo'));
   for(const sz of[-3.04,3.04]){
    beam('bamboo',[-1.60,yHi-.02,sz],[1.92,yLo-.02,sz],.075,P('bamboo'));
   }
   box('bamboo',1.92,yLo-.06,0,.09,.11,6.18,P('bamboo'));
  });
 });

 /* Right side (+X): Timber careening gridiron stocks, half-ribbed boat hull under repair & tall sheer-legs mast crane! */
 svNoWalk(()=>{
  W(5.2,0,0.2,0,()=>{
   /* Slipway longitudinal ways & transverse keel blocks */
   for(const sx of[-1.6,1.6])box('tarred',sx,.04,0,.28,.22,12.6,P('tarTimber'));
   for(let k=-5;k<=5;k++){
    box('wood',0,.24,k*1.12,4.2,.20,.26,P('shipTeak'));
   }
   /* Upright careened salvaged hull on the stocks: keel, raked stem/stern & exposed bent ribs + partial strakes */
   beam('tarred',[0,.52,-5.2],[0,.68,5.2],.18,P('tarTimber'));
   beam('hull',[0,.66,5.0],[0,2.65,6.2],.15,P('mahogany'));
   beam('hull',[0,.50,-5.0],[0,2.45,-6.0],.15,P('mahogany'));
   for(let r=-4;r<=4;r++){
    const z=r*1.12,bm=2.15*(1-.38*Math.pow(Math.abs(r)/4.5,1.8));
    for(const side of[-1,1]){
     beam('wood',[0,.58,z],[side*bm*.75,1.25,z],.08,P('shipTeak'));
     beam('wood',[side*bm*.75,1.25,z],[side*bm,2.35,z],.075,P('shipTeak'));
     /* Timber shores propping the hull upright */
     if(Math.abs(r)%2===0){
      beam('tarred',[side*(bm+1.05),.05,z],[side*bm*.92,1.85,z],.085,P('tarTimber'));
     }
    }
   }
   /* Partial lower hull strakes showing shipbreakers' cut-line */
   for(const side of[-1,1]){
    psurf('hull',(u,vv)=>{
     const z=lerp(-4.8,4.8,u),bm=2.12*(1-.38*Math.pow(Math.abs(u-.5)*2,1.8));
     return[side*bm*lerp(.15,.88,vv),lerp(.60,1.75,vv),z];
    },10,3,P(v%2?'hullTeal':'antifoulRed'),side>0?{flip:true}:undefined);
   }
   /* Towering A-frame sheer-legs mast crane reaching targetH = 10.6 m */
   const apex=[0,targetH-.16,1.2];
   beam('tarred',[-2.8,.05,-1.2],apex,.16,P('tarTimber'),true,8,.10);
   beam('tarred',[2.8,.05,-1.2],apex,.16,P('tarTimber'),true,8,.10);
   beam('tarred',[0,.05,-4.8],apex,.14,P('shipTeak'),true,8,.09);
   sph('rope',0,targetH-.16,1.2,.14,P('ropeHemp'),1,8);
   /* Hoist tackle & suspended rudder/spar load */
   beam('rope',[0,targetH-.28,1.2],[0,4.2,1.2],.032,P('ropeTar'));
   box('iron',0,4.05,1.2,.26,.30,.18,P('iron'));
   beam('hull',[-1.8,3.6,1.2],[1.8,3.8,1.2],.14,P('mahogany'));
  });
  /* Pitch-caulking iron cauldron over glowing embers + capstan */
  cyl('stone',1.2,.04,4.8,.58,.28,P('basalt'),10);
  cyl('iron',1.2,.28,4.8,.48,.46,P('iron'),12);
  sph('glow',1.2,.22,4.8,.22,P('ember'),1,8);
 });
 prCapstanRig(1.6,.04,2.2);
 prKedgeAnchor(7.8,.04,5.8,.6,1.1);

 prWalkTarget('outside',-5.0,0,6.2,{outside:true});
 prWalkTarget('wright_shop',-5.0,y0,-1.2);
 prWalkTarget('cordage_store',0.3,y0,-2.9);

 if(CURREC)CURREC.ix=prCareeningSlipIx(v);
 const svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;
 if(!svixOn){
  FURNISH('pirates_lantaka_cutlass_armory_rack',-5.0,y0+.02,-5.2,0);
  FURNISH('pirates_prize_bullion_steelyard_table',-6.2,y0+.02,-1.2,PI*.5);
  FURNISH('pirates_rope_coil_bollard_seat',-4.2,y0+.02,0.4,0);
  FURNISH('pirates_hooked_sun_sea_chest_table',0.3,y0+.02,-3.6,0);
 }
}

defBuilding({
 key:'pir-careening-slip',
 name:'Careening Hulk Slipway and Shipbreaker Rig',
 seed:38012,
 cls:'building',
 kind:'shipwright',
 w:19.6,d:16.4,h:10.6,
 cut:true,
 variants:2,
 budget:120000,
 tags:{culture:'post-apoc',style:'ringsea-pirates',state:'salvage',wealth:'middle',types:['industry','shop'],job:'shipwrighting',lit:false},
 build:prBuildCareeningSlip
});

/* ---------------------------------------------------------------- 3. PORTA MARR SMUGGLER BODEGA & PRIZE-ASSAY VAULT */
function prBuildSmugglerVault(o){
 const v=(o&&o.v)|0;
 reseed(38013+v*31);
 const lotW=16.8,lotD=14.8,targetH=10.2,y0=0.54;
 prLotCurb(lotW,lotD,y0,38013+v,{frontGap:4.4});

 W(0,0,-0.6,0,()=>{
  prPlinth(12.6,9.6,y0,{mk:'cantera',topMk:'coral',motif:'marr'});
  /* Ground-floor limewashed Spanish-Colonial smuggler bodega + rear specie strongroom */
  prHollowBlock(12.2,9.2,y0,3.68,{
   t:.38,mk:'plaster',motif:'marr',quoinMk:'cantera',ceiling:true,
   front:[
    {kind:'door',x:0,y:y0,w:1.68,h:2.40},
    {kind:'window',x:-3.8,y:y0+.85,w:1.15,h:1.30,reja:true},
    {kind:'window',x:3.8,y:y0+.85,w:1.15,h:1.30,reja:true}
   ],
   back:[
    {kind:'window',x:-3.4,y:y0+1.05,w:.90,h:.95,reja:true},
    {kind:'window',x:3.4,y:y0+1.05,w:.90,h:.95,reja:true}
   ],
   left:[{kind:'window',x:0,y:y0+.95,w:1.05,h:1.20,reja:true}],
   right:[{kind:'window',x:0,y:y0+.95,w:1.05,h:1.20,reja:true}]
  });
  prStepbackSkirt(12.2,9.2,-1.2,-0.6,9.0,6.0,y0+3.86,{motif:'marr',walkSide:1,hasGallery:true});
  W(0,0,-1.5,0,()=>prWallPanel(11.4,y0,3.65,[{kind:'door',x:0,y:y0,w:1.35,h:2.20}],{t:.28,mk:'cantera'}));
  prDoorPortal(0,y0,4.60,0,1.68,2.40,'marr_cantera_azulejo',{open:.30});
  prMarrArcadeFront(12.2,y0,3.68,4.62,0,1.68,2.40);
 });
 prNavStair(0,0,5.05,0,y0,4.05,2.05,{rail:false});

 /* Salvaged New Orleans wrought-iron gallery + coherent Marr/mahogany stern-castle factor cabin + barrel-tile & longboat roof! */
 const y1=y0+3.86;
 prMarrIronGallery(-1.2,y1,2.10,0,9.0,1.65);
 W(-1.2,0,-1.2,0,()=>{
  prSawnSternCastle(9.0,6.0,y1,2.45,{motif:'marr',lit:true,sideDoor:1,backDoor:false,hullCapped:true});
  prDoorPortal(4.50,y1,0,PI*.5,1.20,2.05,'marr_cantera_azulejo',{leaf:false});
  prHipSkirt('marrTile',9.48,6.48,y1+2.42,6.4,3.4,y1+3.25,P('marrTile'));
  prInvertedHullRoof(6.2,3.2,y1+3.22,1.15,{alongX:true,noBaseDeck:true,noSkirt:true,antifoul:false,motif:'marr'});
 });
 box('deck',4.45,y1-.12,-1.2,2.10,.12,3.4,P('deckPlank'));
 prNavStair(4.45,y0,3.25,4.45,y1,0.45,1.35,{rail:true});

 /* Bruges/salvage cargo hoist boom + Hooked-Sun escutcheon + signal mast to targetH */
 prBowspritBoom(-1.2,y1+2.35,1.85,0,2.55,{lit:true,sulfur:false});
 prHookedSunJack(-3.8,y0+2.95,4.08,0,.92);
 prCapstanRig(5.4,.04,4.5);
 prPeakPennantMast(-1.2,y1+4.25,-1.2,targetH,{hyk:false});

 prWalkTarget('outside',0,0,6.2,{outside:true});
 prWalkTarget('bodega_hall',0,y0,0.6);
 prWalkTarget('specie_strongroom',0,y0,-3.8);
 prWalkTarget('factor_wardroom',-1.2,y1,-1.2);

 if(CURREC)CURREC.ix=prSmugglerVaultIx(v);
 const svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;
 if(!svixOn){
  FURNISH('pirates_prize_bullion_steelyard_table',-2.6,y0+.02,0.6,0);
  FURNISH('pirates_smuggler_false_panel_cabinet',3.4,y0+.02,-1.2,PI);
  FURNISH('pirates_hooked_sun_sea_chest_table',2.2,y0+.02,1.2,0);
  FURNISH('pirates_smuggler_false_panel_cabinet',-2.8,y0+.02,-4.6,0);
  FURNISH('pirates_ships_wheel_chandelier_table',-1.2,y1+.02,-1.2,0);
 }
}

defBuilding({
 key:'pir-smuggler-vault',
 name:'Porta Marr Smuggler Bodega and Prize-Assay Vault',
 seed:38013,
 cls:'building',
 kind:'vault',
 w:16.8,d:14.8,h:10.2,
 cut:true,
 variants:2,
 budget:120000,
 tags:{culture:'post-apoc',style:'ringsea-pirates',state:'salvage',wealth:'rich',types:['market','shop','civic'],job:'customs',lit:true},
 build:prBuildSmugglerVault
});

/* ---------------------------------------------------------------- 4. BOILING BAY SULFUR WRECKER BEACON & LANTAKA BATTERY */
function prBuildWreckerBeacon(o){
 const v=(o&&o.v)|0;
 reseed(38014+v*31);
 const lotW=14.4,lotD=14.4,targetH=14.6,y0=0.62;
 prLotCurb(lotW,lotD,y0,38014+v,{frontGap:4.0});

 W(0,0,-0.4,0,()=>{
  prPlinth(10.2,9.6,y0,{mk:'stone',topMk:'coral',barnacles:true});
  /* Battered volcanic basalt & coral-rag casemate + sulfur powder magazine */
  prHollowBlock(9.4,8.8,y0,3.55,{
   t:.42,mk:'stone',ceiling:true,
   front:[
    {kind:'door',x:0,y:y0,w:1.50,h:2.28},
    {kind:'window',x:-2.8,y:y0+1.05,w:.88,h:.88,gunport:true,swivel:true},
    {kind:'window',x:2.8,y:y0+1.05,w:.88,h:.88,gunport:true,swivel:true}
   ],
   back:[{kind:'window',x:0,y:y0+1.15,w:.85,h:.85,gunport:true}],
   left:[{kind:'window',x:0,y:y0+1.10,w:.88,h:.88,gunport:true,swivel:true}],
   right:[{kind:'window',x:0,y:y0+1.10,w:.88,h:.88,gunport:true,swivel:true}]
  });
  W(0,0,-1.2,0,()=>prWallPanel(8.6,y0,3.52,[{kind:'door',x:0,y:y0,w:1.28,h:2.15}],{t:.28,mk:'coral'}));
  prDoorPortal(0,y0,4.40,0,1.50,2.28,'iron_vault_hatch',{open:.28});
 });
 prNavStair(0,0,5.00,0,y0,4.00,1.85,{rail:false});

 /* Battery roof deck with pitched basalt skirt, scrap-iron breastwork plates & four bronze sea-dragon lantaka swivels! */
 const yBat=y0+3.55;
 svNoWalk(()=>{
  W(0,yBat,-0.4,0,()=>{
   prHipSkirt('stone',9.76,9.16,0,5.0,5.0,.48,P('basalt'));
   for(const sx of[-1,1]){
    box('rust',sx*3.3,.16,4.28,2.4,.72,.08,P('rust'));
    box('rust',sx*4.58,.16,0,.08,.72,8.2,P('rust'));
    prLantakaSwivel(sx*3.2,.18,3.98,sx*.22);
    prLantakaSwivel(sx*4.18,.18,1.6,sx*PI*.45);
   }
   /* Towering salvaged ship-mast & coral watch-turret crowned by Boiling Bay yellow-sulfur decoy beacon! */
   prHollowBlock(4.4,4.4,.32,4.55,{
    t:.32,mk:'coral',ceiling:true,
    front:[{kind:'window',x:0,y:2.35,w:.95,h:1.15,glassKind:'amber'}],
    back:[{kind:'window',x:0,y:2.35,w:.85,h:.95,glassKind:'amber'}],
    left:[{kind:'window',x:0,y:2.35,w:.85,h:.95,glassKind:'amber'}],
    right:[{kind:'window',x:0,y:2.35,w:.85,h:.95,glassKind:'amber'}]
   });
   prShipsWheelOculus(0,3.82,2.24,0,.58,{lit:true});
   /* Iron signal lantern gallery + hooded yellow-sulfur cresset */
   const yLan=4.95;
   for(const sx of[-1.65,1.65])for(const sz of[-1.65,1.65]){
    box('iron',sx,yLan-.12,sz,.24,1.98,.24,P('iron'));
   }
   for(const sz of[-1.65,1.65])box('iron',0,yLan+1.82,sz,3.54,.14,.18,P('iron'));
   for(const sx of[-1.65,1.65])box('iron',sx,yLan+1.82,0,.18,.14,3.54,P('iron'));
   /* Directional iron blind-hood + blazing Boiling Bay sulfur flare */
   cyl('iron',0,yLan+.10,0,.62,.42,P('iron'),12);
   box('rust',0,yLan+.52,-.42,1.35,1.18,.14,P('rust'));
   sph('glow',0,yLan+.95,.08,.44,P('sulfurGlow'),1,10);
   haloAt(0,yLan+.98,.14,0xf4df42,true);
   /* Hipped iron roof hood seated solidly on lantern eave frame */
   prHipSkirt('iron',3.88,3.88,yLan+1.80,.38,.38,yLan+2.85,P('iron'));
   cone('iron',0,yLan+2.82,0,.34,.36,P('iron'),8);
   prHookedSunJack(0,1.65,2.25,0,.88);
   prWhiteMoonDisc(2.25,1.65,0,PI*.5,.44);
  });
 });
 prPeakPennantMast(0,yBat+8.10,-0.4,targetH,{hyk:false});

 prWalkTarget('outside',0,0,5.8,{outside:true});
 prWalkTarget('guard_casemate',0,y0,0.8);
 prWalkTarget('sulfur_magazine',0,y0,-3.3);

 if(CURREC)CURREC.ix=prWreckerBeaconIx(v);
 const svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;
 if(!svixOn){
  FURNISH('pirates_wreckers_sulfur_lantern_stand',-2.6,y0+.02,1.6,0);
  FURNISH('pirates_lantaka_cutlass_armory_rack',2.6,y0+.02,-0.8,PI);
  FURNISH('pirates_hooked_sun_sea_chest_table',0,y0+.02,0.8,0);
  FURNISH('pirates_canvas_hammock_berth_rack',-2.2,y0+.02,-3.3,0);
 }
}

defBuilding({
 key:'pir-wrecker-beacon',
 name:'Boiling Bay Sulfur Wrecker Beacon and Lantaka Battery',
 seed:38014,
 cls:'building',
 kind:'beacon',
 w:14.4,d:14.4,h:14.6,
 cut:true,
 variants:2,
 budget:120000,
 tags:{culture:'post-apoc',style:'ringsea-pirates',state:'salvage',wealth:'middle',types:['military','infrastructure'],job:'customs',lit:true},
 build:prBuildWreckerBeacon
});
