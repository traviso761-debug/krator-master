/* prefix: vr */
// ================================================================= VRIVOLCI CITADEL MEGALITHS, CLAN ROUND-HALL & GORGE BRIDGES
// Adapted for settlements/tallwalls (Talodunon / Da-Talwal):
//   1. vr_citadel_trilithon_gate  — 7.2 m clear Giant & millipede battered Tiwanaku-style trilithon gate + human posterns
//   2. vr_great_clan_roundhall    — 24 m cyclopean & ablaq clan feast round-hall with shoulder-height freedman gallery
//   3. vr_rille_arch_bridge       — Columnar-basalt & ablaq gorge arch bridge (parametric o.span for Clodosriba / Da-Holwey)
//   4. vr_cataract_stair_flight   — Great Veil compound Giant + human stair run with grooved millipede sled-chute

/* 1. vr_citadel_trilithon_gate: monumental Tallwalls 7.2 m clear trilithon & hexagonal-basalt murus gatehouse */
defBuilding({
 key:'vr_citadel_trilithon_gate',
 name:'Tallwalls megalithic trilithon and murus citadel gate',
 seed:9666,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:6.85,
 w:28.4,
 d:17.8,
 h:19.4,
 tags:{types:['infrastructure','civic'],wealth:null,style:VR_STYLES.murusBasalt,role:'gate',landmark:true,lit:true},
 build(){
  vrBindRec(DEFS.vr_citadel_trilithon_gate);
  const py=.76,wh=6.85;
  box('cobble',0,0,0,7.2,.20,16.4,P('cobble'));
  /* West hollow four-arm guardhouse (-X) with Giant & human portals */
  W(-9.0,0,-.45,0,()=>{
   vrIshigakiPlinth(8.8,12.2,py,{});
   vrHollowBox(8.4,11.8,py,wh,{
    t:.72,mode:'ablaq-murus',
    front:[
     {x:-1.1,y:py,w:2.55,h:4.65,kind:'door'},
     {x:2.0,y:py,w:1.32,h:VR_HUMAN_DOOR,kind:'door'}
    ],
    back:[{x:0,y:py+2.65,w:1.05,h:1.75,kind:'window',glassKind:'lit'}],
    left:[{x:0,y:py+2.65,w:1.05,h:1.75,kind:'window',glassKind:'amber'}],
    right:[{x:0,y:py+2.65,w:1.05,h:1.75,kind:'window',glassKind:'amber'}]
   });
   vrDualPortal(-1.1,2.0,py,5.72,{giantW:2.55,giantH:4.65,giantName:'trilithon-guard-giant',humanName:'trilithon-guard-human'});
   vrGaulGableRoof(8.6,12.0,py+wh,4.15,{mk:'slate',col:P('slate')});
   FURNISH('vrivolci_trade_weapon_rack',-2.4,py+.02,-3.4,PI*.5);
   FURNISH('vrivolci_trade_armour_stand',2.4,py+.02,-3.4,-PI*.5);
   FURNISH('vrivolci_common_fire_brazier',0,py+.02,-1.8,0);
   vrWarmLamp(0,py+3.2,0,true);
  });
  /* East hexagonal-basalt murus gallicus bastion (+X) + 7.2 m clear monolithic trilithon bridge */
  svNoWalk(()=>{
   W(9.0,0,-.45,0,()=>{
    cyl('rubble',0,0,0,4.88,py,P('rubble'),16,4.70,false);
    for(let c=0;c<7;c++){
     const cy=py+c*(wh/7),ch=wh/7+.02;
     const r0=4.65-c*.055,r1=r0-.045;
     const mk=c===0||c===2?'rubble':(c>=5?'cedar':'basalt');
     cyl(mk,0,cy,0,r0,ch,P(c>=5?'cedarDark':(c===3?'basaltDark':mk)),16,r1,false);
     if(c>=3){
      for(let k=0;k<8;k++){
       const ka=k*(TAU/8);
       box('endgrain',Math.sin(ka)*(r0+.05),cy+ch*.32,Math.cos(ka)*(r0+.05),.26,.26,.26,P('cedarDark'),ka);
      }
     }
    }
    vrDefacedEyeBoss(0,py+3.65,4.56,0,1.85,.68,{});
    vrConicalGaulRoof(4.32,py+wh,4.65,{mk:'slate',col:P('slate'),porch:false,smoke:false});
   });
   /* Monolithic Tiwanaku-style battered trilithon jambs & colossal lintel spanning the 7.2 m Giant + millipede way */
   W(0,0,-.45,0,()=>{
    for(const sx of [-4.15,4.15]){
     box('basalt',sx,0,0,1.35,7.25,4.8,P('basaltDark'));
     box('tuff',sx,6.45,0,1.45,.82,4.95,P('tuff'));
    }
    box('basalt',0,7.25,0,10.2,1.65,5.4,P('basaltDark'));
    box('cedar',0,8.90,0,10.5,.45,5.6,P('cedarDark'));
    box('daub',0,9.35,0,9.6,2.65,5.0,P('daub'));
    for(const sx of [-3.2,0,3.2])box('cedar',sx,9.35,2.52,.22,2.65,.14,P('cedarDark'));
    vrGaulGableRoof(9.8,5.2,12.0,2.85,{mk:'thatch',col:P('thatchFern')});
    vrDefacedEyeBoss(0,8.10,2.78,0,2.85,.88,{});
    vrDefacedEyeBoss(0,8.10,-2.78,PI,2.85,.88,{});
    vrTorcBoss(0,10.75,2.64,0,.64,{mk:'gold'});
    for(const sx of [-3.2,3.2])vrBreacanBanner(sx,10.85,2.68,0,1.12,2.45,{});
   });
  });
  vrCompoundStair(-9.0,6.65,0,py,PI,{w:3.2});
  vrWalkTarget('approach',-9.0,0,7.75,{outside:true});
  vrWalkTarget('guardhall',-9.0,py,-.45,{});
 }
});

/* 2. vr_great_clan_roundhall: 24 m Vrivolci chieftain & freedman feast round-hall with shoulder-height arc gallery */
defBuilding({
 key:'vr_great_clan_roundhall',
 name:'Great Vrivolci and freedman feast round-hall',
 seed:9667,
 cls:'building',
 cut:true,
 giant:true,
 dualScale:true,
 vaultH:6.60,
 w:28.2,
 d:29.2,
 h:18.6,
 tags:{types:['civic','dwelling-single'],wealth:'rich',style:VR_STYLES.dalabGaul,role:'elite',landmark:true,lit:true},
 build(){
  vrBindRec(DEFS.vr_great_clan_roundhall);
  const py=.88,wh=6.60,R=11.2;
  W(0,0,-.65,0,()=>{
   vrDrumPlinth(R,py);
   vrHollowDrum(R,py,wh,{
    n:16,t:.68,mode:'ablaq-murus',
    frontDoor:{w:2.75,h:4.75},
    sideDoor:{seg:2,w:1.35,h:VR_HUMAN_DOOR,name:'roundhall-freedman-door'},
    winCols:[4,6,8,10,12,14],
    winW:1.22,winH:1.95
   });
   /* Interior U-shaped shoulder-height (+2.35 m) freedman council & feast gallery inscribed inside the 22.4 m drum */
   vrFreedmanGallery(14.8,13.6,py,2.35,{depth:1.75});
   vrConicalGaulRoof(R,py+wh,8.85,{mk:'thatch',col:P('thatchFern'),porch:true,porchW:4.2,porchD:2.0,porchY:py+4.85});
   const a2=2*(TAU/16),rOut=R*Math.cos(PI/16);
   vrHumanDoor(Math.sin(a2)*rOut,py,Math.cos(a2)*rOut,a2,1.35,VR_HUMAN_DOOR,{name:'roundhall-freedman-leaf'});
   FURNISH('vrivolci_hero_torc_hearth',0,py+.02,-.6,0);
   FURNISH('vrivolci_hero_council_throne',0,py+.02,-5.0,0);
   FURNISH('vrivolci_common_feast_table',-4.2,py+.02,.8,PI*.5);
   FURNISH('vrivolci_common_feast_table',4.2,py+.02,.8,-PI*.5);
   vrWarmLamp(0,py+3.8,0,true);
  });
  vrCompoundStair(0,R+.45,0,py,PI,{w:4.2});
  vrWalkTarget('approach',0,0,R+1.8,{outside:true});
  vrWalkTarget('great-hearth',0,py,-.65,{});
 }
});

/* 3. vr_rille_arch_bridge: columnar-basalt & ablaq rille-gorge arch bridge (parametric o.span) */
defBuilding({
 key:'vr_rille_arch_bridge',
 name:'Clodosriba columnar-basalt and ablaq gorge bridge',
 seed:9668,
 cls:'building',
 cut:false,
 giant:false,
 solidMarker:true,
 vaultH:0,
 w:27.6,
 d:12.4,
 h:13.2,
 tags:{types:['infrastructure'],wealth:null,style:VR_STYLES.murusBasalt,role:'bridge',lit:true},
 build(o){
  vrBindRec(DEFS.vr_rille_arch_bridge);
  const span=o&&o.span>12?o.span:26.4;
  const bw=o&&o.bw>5?o.bw:9.2;
  const deckY=o&&o.deckY>4?o.deckY:7.6;
  svNoWalk(()=>{
   /* Twin battered flood-basalt & drystone gorge abutments + central cutwater pier */
   for(const sx of [-span*.42,0,span*.42]){
    const pw=sx===0?3.4:4.2;
    box('basalt',sx,0,0,pw,deckY*.68,bw+1.2,P('basaltDark'));
    box('rubble',sx,deckY*.68,0,pw-.2,deckY*.20,bw+1.0,P('rubble'));
    box('tuff',sx,deckY*.88,0,pw-.1,deckY*.12,bw+1.1,P('tuff'));
   }
   /* Stepped corbelled basalt-and-tuff twin arches */
   for(const ax of [-span*.21,span*.21]){
    const aw=span*.34;
    for(let k=0;k<5;k++){
     const u=k/5;
     box(k%2?'tuff':'basalt',ax,deckY*(.38+u*.56),0,aw*(1-u*.38),deckY*.13,bw+.4,P(k%2?'tuff':'basalt'));
    }
   }
   /* Flagstone Giant carriageway + tier-cedar murus parapets + bronze clockwise spirla bosses + warm braziers */
   box('cobble',0,deckY,0,span+.8,.42,bw,P('cobble'));
   for(const sz of [-1,1]){
    const pz=sz*(bw*.5-.26);
    box('basalt',0,deckY+.42,pz,span+.6,.92,.52,P('basalt'));
    box('cedar',0,deckY+1.34,pz,span+.7,.22,.58,P('cedarDark'));
    vrSpiralBoss(0,deckY+.92,pz+sz*.28,sz>0?0:PI,.34,{mk:'bronze'});
    for(const bx of [-span*.38,0,span*.38]){
     box('iron',bx,deckY+1.56,pz,.48,.42,.48,P('iron'));
     sph('gold',bx,deckY+2.02,pz,.16,P('gold'),1,8);
    }
   }
  });
  vrWarmLamp(0,deckY+2.4,0,true);
  if(svWalkOn()){
   KWALK.strip({a:svWP(-span*.5,deckY+.42,0),b:svWP(span*.5,deckY+.42,0),w:bw-1.1,name:'bridge-deck',tag:'bridge:'+CURKEY});
  }
 }
});

/* 4. vr_cataract_stair_flight: Great Veil compound Giant + human stair segment with grooved millipede sled-track */
defBuilding({
 key:'vr_cataract_stair_flight',
 name:'Great Veil compound Giant-and-freedman cataract stair',
 seed:9669,
 cls:'building',
 cut:false,
 giant:false,
 solidMarker:true,
 vaultH:0,
 w:8.6,
 d:17.6,
 h:9.4,
 tags:{types:['infrastructure'],wealth:null,style:VR_STYLES.murusBasalt,role:'stair',lit:true},
 build(o){
  vrBindRec(DEFS.vr_cataract_stair_flight);
  const rise=o&&o.rise>1?o.rise:4.8;
  const sw=o&&o.sw>3.5?o.sw:5.6;
  svNoWalk(()=>{
   box('basalt',0,0,-7.2,sw+1.2,.35,2.4,P('basaltDark'));
   box('basalt',0,0,6.8,sw+1.2,rise+.35,2.4,P('basaltDark'));
   box('paving',0,rise+.30,6.8,sw+1.0,.08,2.2,P('paving'));
   for(const sx of [-1,1]){
    box('travertine',sx*(sw*.5+.34),rise+.35,6.8,.58,1.15,.58,P('travertine'));
    box('iron',sx*(sw*.5+.34),rise+1.50,6.8,.42,.36,.42,P('iron'));
   }
  });
  vrCompoundStair(0,-6.0,.35,rise+.35,0,{w:sw});
  vrWarmLamp(0,rise+2.1,6.8,false);
 }
});
