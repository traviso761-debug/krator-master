/* prefix: tv */
// ================================================================= TALOVOLCI DEFENCE: MURUS GALLICUS & AUXILIARY GARRISONS
// Timber-laced murus gallicus twin-bastion gatehouse, rampart curtain wall, highland beacon watchtower, Izani auxiliary
// cohort muster hall, and Clivobredos cliff-lung stair toll-guardhouse.

/* 1. tv_murus_gate: twin-drum murus gallicus fortified gatehouse with Giant guard chamber & timber gallery */
defBuilding({
 key:'tv_murus_gate',
 name:'Dunon murus gallicus twin-bastion gatehouse',
 seed:9361,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.45,
 w:21.6,
 d:14.2,
 h:13.8,
 tags:{types:['infrastructure','civic'],wealth:null,style:TV_STYLES.murus,role:'gate',landmark:true,lit:true},
 build(){
  tvBindRec(DEFS.tv_murus_gate);
  const py=.46,wh=4.45;
  /* Paved Giant gate road through the centre + flanking hollow bastion guardhouse on -X & solid bastion on +X */
  box('cobble',0,0,0,5.4,.14,12.8,P('cobble'));
  W(-6.4,0,-.3,0,()=>{
   tvPlinth(6.8,9.8,py,{});
   tvHollowBox(6.4,9.4,py,wh,{
    t:.64,mode:'murus',
    front:[{x:0,y:py,w:1.85,h:3.25,kind:'door'}],
    back:[{x:0,y:py+1.65,w:.82,h:1.35,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+1.65,w:.82,h:1.35,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.65,w:.82,h:1.35,kind:'window',glassKind:'amber'}]
   });
   tvPortal(0,py,4.52,0,1.82,3.25,{name:'gate-bastion-door'});
   tvPitchedRoof(6.6,9.6,py+wh,3.15,{mk:'slate',col:P('slate')});
   FURNISH('talovolci_trade_weapon_rack',-1.8,py+.02,-2.2,PI*.5);
   FURNISH('talovolci_trade_armour_stand',1.8,py+.02,-2.2,-PI*.5);
   FURNISH('talovolci_common_firedogs',0,py+.02,-3.0,0);
   FURNISH('talovolci_poor_stool',0,py+.02,-.6,0);
   tvLamp(0,py+2.2,0,true);
  });
  /* Right bastion tower (+X) + overhead timber-and-murus bridge gallery spanning the 4.8 m Giant gate passage */
  svNoWalk(()=>{
   W(6.4,0,-.3,0,()=>{
    box('granite',0,0,0,6.8,py,9.8,P('granite'));
    tvHollowBox(6.4,9.4,py,wh,{t:.64,mode:'murus',noWalk:true,
     front:[{x:0,y:py+1.65,w:.82,h:1.35,kind:'window',glassKind:'amber'}],
     back:[{x:0,y:py+1.65,w:.82,h:1.35,kind:'window',glassKind:'amber'}]});
    tvPitchedRoof(6.6,9.6,py+wh,3.15,{mk:'slate',col:P('slate')});
   });
   /* Overhead gatehouse gallery clearing y = 4.6 m above the carriageway */
   W(0,0,-.3,0,()=>{
    box('oak',0,4.65,0,6.6,.38,5.8,P('oakDark'));
    box('daub',0,5.03,0,6.4,2.45,5.4,P('daub'));
    tvPitchedRoof(6.6,5.6,7.48,2.15,{mk:'thatch',col:P('thatch')});
    tvTriskeleBoss(0,6.25,2.75,0,.42,{mk:'gold'});
    for(const sx of [-2.2,2.2])tvTartanBanner(sx,6.85,2.82,0,.85,1.95,{});
   });
  });
  tvStair(-6.4,5.15,0,py,PI,{w:2.3,run:.9});
  tvWalkTarget('approach',-6.4,0,5.95,{outside:true});
  tvWalkTarget('guardroom',-6.4,py,-.3,{});
 }
});

/* 2. tv_murus_wall: murus gallicus timber-laced stone rampart segment with oak fighting breastwork */
defBuilding({
 key:'tv_murus_wall',
 name:'Murus gallicus timber-laced rampart wall',
 seed:9362,
 cls:'building',
 cut:false,
 giant:false,
 solidMarker:true,
 vaultH:0,
 w:16.8,
 d:7.2,
 h:7.6,
 tags:{types:['infrastructure'],wealth:null,style:TV_STYLES.murus,role:'wall',lit:false},
 build(){
  tvBindRec(DEFS.tv_murus_wall);
  svNoWalk(()=>{
   box('rubble',0,0,0,16.0,.48,5.2,P('rubble'));
   W(0,0,0,0,()=>tvWall(15.8,.48,4.65,[],{t:3.6,mode:'murus',noWalk:true}));
   box('paving',0,5.13,0,15.8,.18,3.6,P('paving'));
   /* Slotted oak fighting breastwork & shields along front (+Z) */
   for(let i=0;i<7;i++){
    const bx=-6.6+i*2.2;
    box('oak',bx,5.31,1.65,1.55,1.45,.24,P('oakDark'));
    if(i%2===1)tvSpiralBoss(bx,6.02,1.80,0,.22,{mk:'bronze'});
   }
  });
 }
});

/* 3. tv_dunon_watchtower: three-stage highland murus & timber fire-beacon tower */
defBuilding({
 key:'tv_dunon_watchtower',
 name:'Highland murus beacon watchtower',
 seed:9363,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.35,
 w:11.8,
 d:12.8,
 h:15.6,
 tags:{types:['infrastructure','civic'],wealth:null,style:TV_STYLES.murus,role:'tower',lit:true},
 build(){
  tvBindRec(DEFS.tv_dunon_watchtower);
  const py=.56,wh=4.35;
  W(0,0,-.45,0,()=>{
   tvPlinth(8.8,8.8,py,{});
   tvHollowBox(8.4,8.4,py,wh,{
    t:.62,mode:'murus',
    front:[{x:0,y:py,w:1.86,h:3.25,kind:'door'}],
    back:[{x:0,y:py+1.75,w:.76,h:1.35,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+1.75,w:.76,h:1.35,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.75,w:.76,h:1.35,kind:'window',glassKind:'amber'}]
   });
   tvPortal(0,py,4.02,0,1.82,3.25,{name:'watchtower-door'});
   /* Upper timber watch-gallery & conical slate roof + iron beacon fire-basket */
   svNoWalk(()=>{
    box('oak',0,py+wh,0,9.0,.32,9.0,P('oakDark'));
    box('daub',0,py+wh+.32,0,7.6,3.45,7.6,P('daub'));
    for(const sx of [-2.2,0,2.2])for(const sz of [-1,1]){
     box('oak',sx,py+wh+1.65,sz*3.84,.88,1.15,.12,P('oakDark'));
    }
    W(0,py+wh+3.72,0,PI*.25,()=>cone('slate',0,0,0,8.55*Math.SQRT1_2,3.65,P('slate'),4));
    /* Beacon brazier arm projecting on +X */
    beam('iron',[3.8,py+wh+3.2,0],[5.1,py+wh+3.8,0],.045,P('iron'),true,6);
    cyl('iron',5.1,py+wh+3.45,0,.38,.42,P('iron'),8,.28,false);
    cone('glow',5.1,py+wh+3.87,0,.26,.48,P('flame'),8);
   });
   FURNISH('talovolci_trade_weapon_rack',-2.6,py+.02,-2.2,PI*.5);
   FURNISH('talovolci_trade_bunk',2.4,py+.02,-1.8,-PI*.5);
   FURNISH('talovolci_common_firedogs',0,py+.02,-2.6,0);
   FURNISH('talovolci_poor_stool',-.8,py+.02,.6,0);
   tvLamp(5.1,py+wh+4.1,-.45,true);
   tvLamp(0,py+2.2,0,false);
  });
  tvStair(0,4.65,0,py,PI,{w:2.3,run:.95});
  tvWalkTarget('approach',0,0,5.45,{outside:true});
  tvWalkTarget('watch-room',0,py,-.45,{});
 }
});

/* 4. tv_legion_muster_hall: Gallo-Izani auxiliary cohort muster barracks & armoury */
defBuilding({
 key:'tv_legion_muster_hall',
 name:'Auxiliary comandaros muster barracks',
 seed:9364,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.45,
 w:20.6,
 d:15.8,
 h:11.8,
 tags:{types:['civic','infrastructure'],wealth:null,style:TV_STYLES.izani,role:'barracks',lit:true},
 build(){
  tvBindRec(DEFS.tv_legion_muster_hall);
  const py=.56,wh=4.45;
  W(0,0,-.55,0,()=>{
   tvPlinth(18.4,12.2,py,{style:'izani'});
   tvHollowBox(18.0,11.8,py,wh,{
    t:.50,mode:'izani',
    front:[
     {x:0,y:py,w:2.20,h:3.50,kind:'door'},
     {x:-5.4,y:py+1.40,w:1.05,h:1.55,kind:'window',glassKind:'lit'},
     {x:5.4,y:py+1.40,w:1.05,h:1.55,kind:'window',glassKind:'lit'}
    ],
    back:[
     {x:-4.8,y:py+1.45,w:1.05,h:1.50,kind:'window',glassKind:'amber'},
     {x:4.8,y:py+1.45,w:1.05,h:1.50,kind:'window',glassKind:'amber'}
    ],
    left:[{x:0,y:py+1.45,w:1.05,h:1.50,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.45,w:1.05,h:1.50,kind:'window',glassKind:'amber'}]
   });
   tvPortal(0,py,5.72,0,2.15,3.50,{style:'izani',name:'muster-door'});
   tvPitchedRoof(18.2,12.0,py+wh,2.95,{mk:'pantile',col:P('pantile')});
   for(const sx of [-6.8,6.8])tvTartanBanner(sx,py+wh-.30,6.05,0,.88,2.0,{});
   FURNISH('talovolci_trade_bunk',-6.4,py+.02,-2.8,PI*.5);
   FURNISH('talovolci_trade_bunk',6.4,py+.02,-2.8,-PI*.5);
   FURNISH('talovolci_trade_weapon_rack',-3.2,py+.02,-4.8,0);
   FURNISH('talovolci_trade_armour_stand',3.2,py+.02,-4.8,0);
   FURNISH('talovolci_court_shields',0,py+.02,-5.1,0);
   tvLamp(0,py+2.4,0,true);
  });
  tvStair(0,6.25,0,py,PI,{w:2.8,run:1.1,mk:'ashlar'});
  tvWalkTarget('approach',0,0,7.15,{outside:true});
  tvWalkTarget('barracks',0,py,-.55,{});
 }
});

/* 5. tv_lung_stair_guardhouse: Clivobredos bredoladra cliff-lung stair capstan & customs toll-house */
defBuilding({
 key:'tv_lung_stair_guardhouse',
 name:'Cliff-lung stair capstan toll-house',
 seed:9365,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.15,
 w:16.2,
 d:14.6,
 h:10.8,
 tags:{types:['infrastructure','civic'],wealth:'middle',style:TV_STYLES.murus,role:'customs',job:'customs',lit:true},
 build(){
  tvBindRec(DEFS.tv_lung_stair_guardhouse);
  const py=.48,wh=4.15;
  W(-2.0,0,-.45,0,()=>{
   tvPlinth(10.6,10.8,py,{});
   tvHollowBox(10.2,10.4,py,wh,{
    t:.56,mode:'murus',
    front:[
     {x:0,y:py,w:1.92,h:3.28,kind:'door'},
     {x:-3.1,y:py+1.35,w:.88,h:1.38,kind:'window',glassKind:'amber'}
    ],
    back:[{x:0,y:py+1.40,w:.92,h:1.38,kind:'window',glassKind:'amber'}],
    left:[{x:0,y:py+1.40,w:.88,h:1.38,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+1.40,w:.88,h:1.38,kind:'window',glassKind:'amber'}]
   });
   tvPortal(0,py,5.02,0,1.88,3.28,{name:'toll-door'});
   tvPitchedRoof(10.4,10.6,py+wh,2.95,{mk:'slate',col:P('slate')});
   FURNISH('talovolci_works_weigh_scale',0,py+.02,-2.2,0);
   FURNISH('talovolci_works_tally_board',-3.8,py+.02,-1.5,PI*.5);
   FURNISH('talovolci_common_chest',3.6,py+.02,-2.2,-PI*.5);
   FURNISH('talovolci_poor_stool',0,py+.02,.8,PI);
   tvLamp(0,py+2.1,0,true);
  });
  /* Covered lung-skin rope windlass & freight hoist rig on +X */
  svNoWalk(()=>{
   box('granite',5.4,0,-.45,3.8,py,8.4,P('granite'));
   for(const sx of [3.9,6.9])for(const sz of [-3.8,2.9]){
    pole('oak',[sx,py,sz],[sx,py+3.55,sz],.12,P('oakDark'),8);
   }
   W(5.4,0,-.45,0,()=>{
    box('oak',0,py+3.42,0,3.3,.16,7.2,P('oakDark'));
    tvPitchedRoof(3.5,7.4,py+3.55,1.35,{mk:'thatch',col:P('thatch'),overhang:.35});
   });
   cyl('oak',5.4,py,-.45,.52,2.10,P('oak'),12,.52,false);   // the capstan's drum stands on the granite block (top at py+2.10, as before)
   for(let k=0;k<4;k++){
    const a=k*PI*.5;
    pole('oak',[5.4,py+1.45,-.45],[5.4+Math.cos(a)*1.35,py+1.45,-.45+Math.sin(a)*1.35],.05,P('oakPale'),6);
   }
  });
  tvStair(-2.0,5.65,0,py,PI,{w:2.4,run:.92});
  tvWalkTarget('approach',-2.0,0,6.45,{outside:true});
  tvWalkTarget('customs-hall',-2.0,py,-.45,{});
 }
});
