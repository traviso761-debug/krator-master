/* ================================================================= TALIA: Modular Houses — The Record (TALMOD)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND) & KMODHOUSE,
   strictly order-free.
   Architectural grammar (kits/talia/PLAN.md & VASSAL-KITS.md):
     - Byzantine, Classical & Indo-Baroque synthesis in lime-white wash, terracotta tile, burnt orange & Iziz orange.
     - Locked architectural slots: ['frame', 'F.roof', 'arch_family', 'orders'].
     - Every door and window opening is an arch ('round', 'point', 'cusp', or classical 'flat' lintel with fanlight).
     - Marble (taMarble), cobalt stained oculi (taCobalt) and gilt (taGilt) are strictly locked to 'rich' only.
     - Zero electric light on 'poor' and 'middle' ('rich' only).
     - Hollow interiors (vnBody + vnHollowFlush + vnIxStructure) keyed 'tal_mod_' + H.wealth + '@' + H.seed. */
const TALMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const R=typeof KRAND!=='undefined'?KRAND:require('../../../core/rand/08-core-rand.js');
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const ALL=['poor','middle','rich'],MR=['middle','rich'],PM=['poor','middle'],RICH=['rich'];

 /* ---- Catalogue of modular parts (metadata + invariant tags) ---- */
 const PARTS={
  /* Windows — every window is an arched opening (round, point, cusp, or flat architrave) */
  win_arch_round:    {slot:'window',storeys:'any',arch:'round',minBay:1.5,proj:.16,wealth:ALL,tris:95,name:'round-arched window in orange band'},
  win_arch_point:    {slot:'window',storeys:'any',arch:'point',minBay:1.6,proj:.16,wealth:MR,tris:105,name:'pointed-arch Byzantine window'},
  win_arch_cusp:     {slot:'window',storeys:'any',arch:'cusp',minBay:1.7,proj:.18,wealth:MR,tris:130,name:'cusped arch window'},
  win_arch_shutter:  {slot:'window',storeys:'any',arch:'round',minBay:1.6,proj:.24,wealth:PM,tris:115,name:'round-arched shuttered tenement window'},
  win_flat_pediment: {slot:'window',storeys:'any',arch:'flat',minBay:2.0,proj:.26,wealth:RICH,marble:true,lit:true,tris:175,name:'classical flat-headed lit window with pediment'},
  win_lit_cusp_gilt: {slot:'window',storeys:'any',arch:'cusp',minBay:1.9,proj:.22,wealth:RICH,gilt:true,lit:true,tris:165,name:'gilt-banded cusped lit window'},
  win_lit_round:     {slot:'window',storeys:'any',arch:'round',minBay:1.8,proj:.20,wealth:RICH,marble:true,lit:true,tris:140,name:'round-arched lit palazzo window'},
  win_cobalt_oculus: {slot:'window',storeys:'upper',arch:'round',minBay:1.6,proj:.18,wealth:RICH,cobalt:true,gilt:true,lit:true,tris:150,name:'cobalt stained-glass oculus in gilt ring'},
  win_jharokha:      {slot:'window',storeys:'upper',arch:'cusp',minBay:2.4,proj:1.15,bay:true,wealth:RICH,gilt:true,lit:true,tris:620,name:'overhanging cusped jharokha oriel'},
  win_balcony_arch:  {slot:'window',storeys:'upper',arch:'round',minBay:2.2,proj:.95,bay:true,wealth:MR,tris:310,name:'arched balcony window with rail'},

  /* Doors — every door is an arch or classical flat lintel with glazed fanlight */
  door_arch_round:   {slot:'door',arch:'round',fanlight:true,minBay:1.6,proj:.55,wealth:ALL,tris:150,name:'round-arched walnut door with fanlight'},
  door_arch_point:   {slot:'door',arch:'point',fanlight:true,minBay:1.8,proj:.60,wealth:MR,tris:165,name:'pointed-arch door with glazed head'},
  door_flat_fanlight:{slot:'door',arch:'flat',fanlight:true,minBay:1.8,proj:.65,wealth:MR,tris:175,name:'classical flat lintel door with glazed fanlight'},
  door_shop_arch:    {slot:'door',arch:'round',fanlight:true,shop:true,minBay:2.3,proj:1.1,wealth:MR,tris:260,name:'arched stoa/tenement shopfront & street door'},
  door_palazzo_gilt: {slot:'door',arch:'round',fanlight:true,minBay:2.4,proj:.85,wealth:RICH,marble:true,gilt:true,lit:true,tris:290,name:'marble & gilt arched portal with lit fanlight'},
  door_cusp_portal:  {slot:'door',arch:'cusp',fanlight:true,minBay:2.4,proj:.85,wealth:RICH,marble:true,gilt:true,lit:true,tris:310,name:'cusped gilt Indo-Baroque portal'},

  /* Locked Roofs (F.roof) */
  roof_terrace_parapet:{slot:'roof',walk:true,wealth:PM,tris:190,name:'whitewashed parapet terrace'},
  roof_plaster_bal:    {slot:'roof',walk:true,wealth:['middle'],tris:320,name:'plain plaster balustrade terrace'},
  roof_byz_dome:       {slot:'roof',walk:false,wealth:['middle'],tris:560,name:'pendentive drum & terracotta Byzantine dome'},
  roof_orange_hip:     {slot:'roof',walk:false,wealth:['middle'],tris:280,name:'terracotta hipped tile roof'},
  roof_marble_bal:     {slot:'roof',walk:true,wealth:RICH,marble:true,gilt:true,tris:640,name:'marble balustrade with gilt finials & entablature'},
  roof_stepped_crown:  {slot:'roof',walk:true,wealth:RICH,marble:true,gilt:true,tris:720,name:'stepped Indo-Baroque parapet & gilt egg-dome crown'},

  /* Rooftop / Crown Accents (top.*) */
  top_pots_vine:       {slot:'top',wealth:PM,tris:110,name:'terracotta pots & trailing bougainvillea'},
  top_plain_kiosk:     {slot:'top',wealth:['middle'],tris:360,name:'plain plaster 6-column roof chhatri'},
  top_corner_turret:   {slot:'top',wealth:['middle'],tris:310,name:'corbelled tile-cone corner turret'},
  top_scroll_gable:    {slot:'top',wealth:RICH,marble:true,gilt:true,tris:420,name:'baroque scroll gable with gilt orb'},
  top_drum_dome_gilt:  {slot:'top',wealth:RICH,marble:true,gilt:true,lit:true,tris:780,name:'lit drum-dome with gilt ribs & lantern'},
  top_chhatri_pair:    {slot:'top',wealth:RICH,marble:true,gilt:true,tris:680,name:'paired marble chhatri kiosks with gilt melon ribs'},
  top_cobalt_lantern:  {slot:'top',wealth:RICH,marble:true,cobalt:true,gilt:true,lit:true,tris:520,name:'cupola drum pierced with cobalt stained oculi'}
 };

 const WEALTH={
  poor:{
   lot:[13,13],front:2.4,back:.8,side:.8,
   frame:[['cycladic_cubes',5],['hill_terrace_stack',4],['lane_row',4]],
   arch_family:[['round',7],['flat',2]],
   orders:[['none',1]],
   wall:[['white',7],['cream',3]],
   gwin:[['win_arch_round',6],['win_arch_shutter',4]],
   uwin:[['win_arch_round',7],['win_arch_shutter',3]],
   door:[['door_arch_round',1]],
   roof:[['roof_terrace_parapet',1]],
   top:[['top_pots_vine',1]],
   ntop:[1,1]
  },
  middle:{
   lot:[15,15],front:2.8,back:1.0,side:.9,
   frame:[['groin_loggia_house',4],['byzantine_dome_house',4],['orange_quarter_tenement',3],['stoa_shopfront',3]],
   arch_family:[['round',6],['point',3],['cusp',2],['flat',2]],
   orders:[['doric',6],['none',3]],
   wall:[['white',6],['burnt',3],['ochre',2]],
   gwin:[['win_arch_round',5],['win_arch_point',2],['win_arch_shutter',2]],
   uwin:[['win_arch_round',4],['win_arch_point',2],['win_arch_cusp',2],['win_balcony_arch',2]],
   door:[['door_arch_round',4],['door_flat_fanlight',3],['door_arch_point',2],['door_shop_arch',3]],
   roof:[['roof_plaster_bal',4],['roof_terrace_parapet',3],['roof_byz_dome',3],['roof_orange_hip',3]],
   top:[['top_pots_vine',4],['top_plain_kiosk',3],['top_corner_turret',2]],
   ntop:[1,2]
  },
  rich:{
   lot:[24,22],front:4.8,back:1.2,side:1.2,
   frame:[['baroque_palazzo',4],['jharokha_chhatri_villa',4],['peristyle_courtyard',4]],
   arch_family:[['round',4],['cusp',4],['flat',3],['point',2]],
   orders:[['corinthian',5],['ionic',4],['doric',2]],
   wall:[['marble',5],['orange',3],['white',3]],
   gwin:[['win_lit_round',5],['win_lit_cusp_gilt',4]],
   uwin:[['win_flat_pediment',4],['win_jharokha',4],['win_lit_cusp_gilt',3],['win_cobalt_oculus',3]],
   door:[['door_palazzo_gilt',5],['door_cusp_portal',4]],
   roof:[['roof_marble_bal',5],['roof_stepped_crown',4]],
   top:[['top_scroll_gable',4],['top_drum_dome_gilt',4],['top_chhatri_pair',4],['top_cobalt_lantern',3]],
   ntop:[2,3]
  }
 };

 const CAP={poor:6500,middle:14000,rich:32000};
 const FRAME_TRIS={poor:520,middle:950,rich:1650};

 const LOCKED=['frame','F.roof','arch_family','orders'];
 const GRAFT_SLOTS={
  'G.awning':{category:'awning',allowDonors:['iziz-vernacular','pylon','dilihan'],forbidTags:['brutalist','siege']},
  'G.window_grill':{category:'window_grill',allowDonors:['pylon','marr','dilihan'],forbidTags:['brutalist','siege']},
  'G.door_trim':{category:'door_trim',allowDonors:['iziz-vernacular','marr','iziz-ancient'],forbidTags:['brutalist','siege']},
  'G.light':{category:'fixture_light',allowDonors:['iziz-vernacular','pylon','marr'],forbidTags:['brutalist','siege','fire'],when:w=>w==='rich'},
  'G.parapet':{category:'parapet_accent',allowDonors:['marr','iziz-ancient'],forbidTags:['brutalist','siege']},
  'G.yard':{category:'yard_dress',allowDonors:['iziz-vernacular','pylon','dilihan'],forbidTags:['brutalist','siege']}
 };

 /* ---- Frame geometry by kind ---- */
 function frameOf(seed,wealth,kind){
  const M=WEALTH[wealth];
  let lw=M.lot[0],ld=M.lot[1];
  if(kind==='lane_row'){lw=14;ld=12;}
  else if(kind==='hill_terrace_stack'){lw=13;ld=14;}
  else if(kind==='stoa_shopfront'){lw=16;ld=15;}
  else if(kind==='peristyle_courtyard'){lw=26;ld=24;}
  const lot={w:lw,d:ld};

  if(kind==='cycladic_cubes'){
   const W=r2(rng(seed,'W',6.6,8.0)),D=r2(rng(seed,'D',6.0,6.8)),h0=r2(rng(seed,'h0',3.0,3.25)),h1=r2(rng(seed,'h1',2.75,3.0));
   const uw=r2(Math.min(W-1.8,rng(seed,'uw',4.4,5.4))),ud=r2(Math.min(D-1.2,rng(seed,'ud',4.4,5.0)));
   const stairSide=u(seed,'stSide',1)<.5?1:-1;
   const cx=r2(-stairSide*.55),cz=r2(ld/2-M.front-D/2);
   const ucx=r2(cx-stairSide*(W-uw)/2+stairSide*.15),ucz=r2(cz-(D-ud)/2+.15);
   return{lot,frame:{kind,bays:2,bayW:r2(W/2),W,D,cx,cz,plinth:.18,hs:[h0,h1],storeys:2,party:false,
    stairSide,upper:{W:uw,D:ud,cx:ucx,cz:ucz,h:h1}}};
  }
  if(kind==='hill_terrace_stack'){
   const W=r2(rng(seed,'W',7.4,8.6)),D=r2(rng(seed,'D',5.4,6.0)),h0=3.05,h1=2.95;
   const stairSide=u(seed,'stSide',1)<.5?1:-1;
   const cx=r2(-stairSide*.55),cz0=r2(ld/2-M.front-D/2),sb=r2(rng(seed,'sb',2.6,3.2));
   const uw=r2(W-.6),ud=r2(D-.4),ucz=r2(cz0-sb);
   return{lot,frame:{kind,bays:2,bayW:r2(W/2),W,D,cx,cz:cz0,plinth:.2,hs:[h0,h1],storeys:2,party:false,
    stairSide,stepBack:sb,upper:{W:uw,D:ud,cx,cz:ucz,h:h1}}};
  }
  if(kind==='lane_row'){
   const bays=irng(seed,'bays',2,3),bayW=r2(rng(seed,'bayW',3.4,4.0)),W=r2(bays*bayW),D=r2(rng(seed,'D',6.2,7.0));
   const h0=2.95,h1=2.8,cz=r2(ld/2-3.0-D/2);
   return{lot,frame:{kind,bays,bayW,W,D,cx:0,cz,plinth:.18,hs:[h0,h1],storeys:2,party:true,rill:true}};
  }
  if(kind==='groin_loggia_house'){
   const storeys=pickW(seed,'storeys',[[2,5],[3,4]]),bays=irng(seed,'bays',3,4),bayW=r2(rng(seed,'bayW',2.6,3.0));
   const W=r2(bays*bayW),loggiaD=1.45,D=r2(rng(seed,'D',6.8,8.0)),h=3.15;
   const hs=[];for(let i=0;i<storeys;i++)hs.push(h);
   const cz=r2(ld/2-M.front-loggiaD-D/2);
   return{lot,frame:{kind,bays,bayW,W,D,cx:0,cz,plinth:.4,hs,storeys,party:false,loggiaD}};
  }
  if(kind==='byzantine_dome_house'){
   const bays=irng(seed,'bays',3,4),bayW=r2(rng(seed,'bayW',2.7,3.1)),W=r2(bays*bayW),D=r2(rng(seed,'D',7.4,8.6));
   const hs=[3.25,3.15],cz=r2(ld/2-M.front-1.4-D/2),turretSide=u(seed,'tSide',1)<.5?1:-1;
   return{lot,frame:{kind,bays,bayW,W,D,cx:0,cz,plinth:.45,hs,storeys:2,party:false,porchD:1.4,turretSide}};
  }
  if(kind==='orange_quarter_tenement'){
   const storeys=pickW(seed,'storeys',[[3,6],[4,3]]),bays=irng(seed,'bays',3,4),bayW=r2(rng(seed,'bayW',2.6,3.0));
   const W=r2(bays*bayW),D=r2(rng(seed,'D',7.6,8.8)),hs=[];
   for(let i=0;i<storeys;i++)hs.push(3.0);
   const cz=r2(ld/2-M.front-D/2);
   return{lot,frame:{kind,bays,bayW,W,D,cx:0,cz,plinth:.3,hs,storeys,party:false}};
  }
  if(kind==='stoa_shopfront'){
   const storeys=pickW(seed,'storeys',[[2,5],[3,4]]),bays=irng(seed,'bays',3,4),bayW=r2(rng(seed,'bayW',2.8,3.2));
   const W=r2(bays*bayW),stoaD=1.65,D=r2(rng(seed,'D',7.0,8.0)),hs=[3.5];
   for(let i=1;i<storeys;i++)hs.push(3.0);
   const cz=r2(ld/2-M.front-stoaD-D/2);
   return{lot,frame:{kind,bays,bayW,W,D,cx:0,cz,plinth:.28,hs,storeys,party:false,stoaD}};
  }
  if(kind==='baroque_palazzo'){
   const storeys=pickW(seed,'storeys',[[2,6],[3,3]]),bays=pickW(seed,'bays',[[3,3],[5,6]]),bayW=r2(rng(seed,'bayW',3.0,3.3));
   const W=r2(bays*bayW),D=r2(rng(seed,'D',9.6,11.2)),plinth=r2(rng(seed,'plinth',1.15,1.4));
   const hs=[4.2,3.5];if(storeys>2)hs.push(3.2);
   const stairOut=r2((plinth/2/.17*.32)*2+1.5);
   const cz=r2(ld/2-Math.max(M.front,stairOut+1.4)-D/2);
   return{lot,frame:{kind,bays,bayW,W,D,cx:0,cz,plinth,hs,storeys,party:false,stairOut}};
  }
  if(kind==='jharokha_chhatri_villa'){
   const storeys=3,bays=pickW(seed,'bays',[[3,5],[5,4]]),bayW=r2(rng(seed,'bayW',2.9,3.2));
   const W=r2(bays*bayW),D=r2(rng(seed,'D',9.2,10.8)),plinth=.65,hs=[3.5,3.3,3.2];
   const cz=r2(ld/2-3.4-D/2);
   return{lot,frame:{kind,bays,bayW,W,D,cx:0,cz,plinth,hs,storeys,party:false}};
  }
  /* peristyle_courtyard */
  const bays=5,bayW=r2(rng(seed,'bayW',3.0,3.3)),W=r2(bays*bayW),D=r2(rng(seed,'D',7.6,8.4));
  const courtD=r2(rng(seed,'courtD',9.6,11.0)),plinth=.55,hs=[4.0,3.4];
  const cz=r2(-ld/2+M.back+D/2);
  return{lot,frame:{kind:'peristyle_courtyard',bays,bayW,W,D,cx:0,cz,plinth,hs,storeys:2,party:false,courtD,courtW:r2(W+3.2)}};
 }

 /* ---- Style choices (locked architectural grammar + tier rules) ---- */
 function styleOf(seed,wealth,F){
  const M=WEALTH[wealth],S={};
  S.arch_family=pickW(seed,'arch_family',M.arch_family);
  S.orders=pickW(seed,'orders',M.orders);
  if(F.kind==='groin_loggia_house'||F.kind==='stoa_shopfront')S.orders='doric';
  if(F.kind==='peristyle_courtyard'&&S.orders==='doric')S.orders='ionic';

  S.wall=F.kind==='orange_quarter_tenement'?'burnt':pickW(seed,'wall',M.wall);
  S.lit=wealth==='rich';
  S.gilt=wealth==='rich';
  S.marble=wealth==='rich';
  S.cobalt=wealth==='rich'&&(F.kind==='peristyle_courtyard'||u(seed,'cobalt',2)<.65);

  if(F.kind==='byzantine_dome_house')S.roof='roof_byz_dome';
  else if(F.kind==='orange_quarter_tenement')S.roof='roof_orange_hip';
  else if(F.kind==='jharokha_chhatri_villa')S.roof='roof_stepped_crown';
  else if(F.kind==='baroque_palazzo'||F.kind==='peristyle_courtyard')S.roof='roof_marble_bal';
  else S.roof=pickW(seed,'roof',M.roof.filter(e=>e[0]!=='roof_byz_dome'&&e[0]!=='roof_orange_hip'));

  S.door=F.kind==='stoa_shopfront'||F.kind==='orange_quarter_tenement'?'door_shop_arch':
   F.kind==='jharokha_chhatri_villa'?'door_cusp_portal':
   pickW(seed,'door',M.door.filter(e=>PARTS[e[0]].minBay<=F.bayW+.4&&e[0]!=='door_shop_arch'));

  S.gwin=pickW(seed,'gwin',M.gwin);
  S.uwin=F.kind==='jharokha_chhatri_villa'?'win_jharokha':pickW(seed,'uwin',M.uwin.filter(e=>PARTS[e[0]].minBay<=F.bayW+.4));

  const nt=irng(seed,'ntop',M.ntop[0],M.ntop[1]),tops=[];
  const allowTop=M.top.filter(e=>{
   if(e[0]==='top_corner_turret')return F.kind==='orange_quarter_tenement';
   if(e[0]==='top_plain_kiosk')return PARTS[S.roof].walk;
   if(e[0]==='top_cobalt_lantern'&&!S.cobalt)return false;
   return true;
  });
  for(let i=0;i<nt&&allowTop.length;i++){
   const rem=allowTop.filter(e=>tops.indexOf(e[0])<0);
   if(!rem.length)break;
   tops.push(pickW(seed,'top.'+i,rem));
  }
  if(F.kind==='peristyle_courtyard'&&tops.indexOf('top_cobalt_lantern')<0){tops[0]='top_cobalt_lantern';S.cobalt=true;}
  if(F.kind==='jharokha_chhatri_villa'&&tops.indexOf('top_chhatri_pair')<0)tops[0]='top_chhatri_pair';
  if(F.kind==='baroque_palazzo'&&tops.indexOf('top_scroll_gable')<0)tops[0]='top_scroll_gable';
  S.top=tops;

  const n=F.bays;
  S.doorBay=n%2?(n-1)/2:(u(seed,'doorSide',4)<.5?n/2-1:n/2);
  return S;
 }

 /* ---- Slot assignment ---- */
 function fill(seed,wealth,F,S){
  const slots={},n=F.bays;
  for(let b=0;b<n;b++)slots['F.0.'+b]=b===S.doorBay?S.door:S.gwin;
  for(let s=1;s<F.storeys;s++){
   const ub=(F.upper&&s===1)?2:n;
   for(let b=0;b<ub;b++){
    let w=S.uwin;
    if(wealth==='rich'&&S.cobalt&&s===F.storeys-1&&b===0&&F.kind==='peristyle_courtyard')w='win_cobalt_oculus';
    if(w==='win_jharokha'&&F.bayW<2.4)w='win_lit_cusp_gilt';
    slots['F.'+s+'.'+b]=w;
   }
  }
  if(!F.party){
   const sb=F.D>=8.2?2:1;
   for(const side of['E','W']){
    for(let s=0;s<F.storeys;s++){
     if(F.upper&&s>0)continue;
     for(let b=0;b<sb;b++){
      const sw=wealth==='rich'?(S.cobalt&&s===1&&b===0?'win_cobalt_oculus':'win_lit_round'):S.gwin;
      slots[side+'.'+s+'.'+b]=sw;
     }
    }
   }
  }
  slots['F.roof']=S.roof;
  S.top.forEach((t,i)=>{slots['top.'+i]=t;});
  return slots;
 }

 /* ---- Lot clearance & triangle budget ---- */
 function needOf(H){
  const F=H.frame;
  let front=.6,extraW=0,extraD=0;
  for(const k in H.slots){
   const p=PARTS[H.slots[k]];
   if(p&&k.startsWith('F.')&&p.proj!=null)front=Math.max(front,p.proj);
  }
  if(F.stairSide)extraW=1.15;
  if(F.loggiaD)front=Math.max(front,F.loggiaD+.6);
  if(F.porchD)front=Math.max(front,F.porchD+.8);
  if(F.stoaD)front=Math.max(front,F.stoaD+.6);
  if(F.stairOut)front=Math.max(front,F.stairOut+.6);
  if(F.courtD)front=Math.max(front,F.courtD+.8);
  if(F.stepBack)extraD=F.stepBack;
  const w=r2(Math.max(F.W+extraW,F.courtW||0));
  const d=r2(F.D+extraD+(F.loggiaD||0)+(F.stoaD||0)+(F.courtD||0));
  return{front:r2(front),w,d};
 }

 function extraTris(H){
  const F=H.frame;
  let t=160;
  if(F.loggiaD)t+=420*F.storeys;
  if(F.porchD)t+=280;
  if(F.stoaD)t+=360;
  if(F.stairOut)t+=540;
  if(F.courtD)t+=920;
  if(F.stairSide)t+=190;
  return t;
 }

 /* ---- Hollow interior item (KratorInteriors set item) ---- */
 const WALL_T={poor:.30,middle:.30,rich:.35},SLAB=.25,IXW={poor:.2,middle:.5,rich:.8};
 function bayX(cx,W,n,b){const bw=W/n;return cx-W/2+bw*(b+.5);}
 function lvStack(hs){return hs.map((h,i)=>({h:r2(i<hs.length-1?h-SLAB:h)}));}

 function interior(H,E){
  const F=H.frame,S=H.style,t=WALL_T[H.wealth],key='tal_mod_'+H.wealth+'@'+H.seed;
  const dx0=r2(bayX(F.cx,F.W,F.bays,S.doorBay));
  const clampDoor=(cx,W,x,dw)=>r2(Math.max(cx-W/2+t+dw/2+.18,Math.min(cx+W/2-t-dw/2-.18,x)));
  const bodies=[];

  if(F.kind==='cycladic_cubes'||F.kind==='hill_terrace_stack'){
   const dw=.95,dx=clampDoor(F.cx,F.W,dx0,dw),zf=r3(F.cz+F.D/2);
   bodies.push({id:'ground',poly:rect(F.W,F.D,F.cx,F.cz),y:F.plinth,levels:[{h:F.hs[0]}],wall:t,slab:SLAB,roof:'flat',
    doors:[{at:[dx,zf],w:dw}],program:[F.W*F.D>=44?['cottage','store']:['cottage']]});
   const U=F.upper,uzf=r3(U.cz+U.D/2),udx=clampDoor(U.cx,U.W,U.cx,0.9);
   bodies.push({id:'upper',poly:rect(U.W,U.D,U.cx,U.cz),y:r2(F.plinth+F.hs[0]),levels:[{h:U.h}],wall:t,slab:SLAB,roof:'flat',
    doors:[{at:[udx,uzf],w:.9}],program:[['bedroom']]});
  }else{
   const dw=H.wealth==='rich'?1.4:1.05,dx=clampDoor(F.cx,F.W,dx0,dw),zf=r3(F.cz+F.D/2);
   const shop=S.door==='door_shop_arch';
   const progCandidates=[];
   if(H.wealth==='poor'){
    progCandidates.push([['living','kitchen'],['bedroom','bedroom']],[['living'],['bedroom']]);
   }else if(H.wealth==='middle'){
    if(F.storeys===2){
     progCandidates.push(shop?[['shop','kitchen'],['living','bedroom']]:[['living','kitchen'],['bedroom','bedroom']],
      shop?[['shop'],['cottage','bedroom']]:[['living','kitchen'],['bedroom']]);
    }else if(F.storeys===3){
     progCandidates.push(shop?[['shop','kitchen'],['living','bedroom'],['bedroom','bedroom']]:[['living','kitchen'],['bedroom','bedroom'],['bedroom','study']],
      shop?[['shop'],['living','bedroom'],['bedroom']]:[['living','kitchen'],['bedroom'],['study']]);
    }else{
     progCandidates.push([['shop','kitchen'],['living','bedroom'],['bedroom','bedroom'],['bedroom','study']],
      [['shop'],['living','bedroom'],['bedroom'],['bedroom']]);
    }
   }else{
    if(F.storeys===2){
     progCandidates.push([['living','kitchen','hall'],['bedroom','bedroom','study']],[['living','kitchen'],['bedroom','bedroom']]);
    }else{
     progCandidates.push([['living','kitchen','hall'],['bedroom','bedroom'],['bedroom','study']],[['living','kitchen'],['bedroom'],['bedroom']]);
    }
   }
   const roofKind=S.roof==='roof_orange_hip'?'hip':'flat';
   const baseItem=prog=>({
    key,set:'talia-mod',name:'Talia modular house, '+H.wealth+' ('+F.kind+')',culture:'talia',wealth:IXW[H.wealth],
    types:shop?['single-family dwelling','market/shop']:['single-family dwelling'],
    lot:[H.lot.w,H.lot.d],bodies:[{id:'house',poly:rect(F.W,F.D,F.cx,F.cz),y:F.plinth,levels:lvStack(F.hs),wall:t,slab:SLAB,roof:roofKind,
     doors:[{at:[dx,zf],w:dw}],program:prog}],rooms:[],units:1,residence:true,house:H.id
   });
   for(const prog of progCandidates){
    const cand=baseItem(prog);
    if(E.fits(cand))return cand;
   }
   return baseItem(progCandidates[progCandidates.length-1]);
  }

  return{
   key,set:'talia-mod',name:'Talia modular house, '+H.wealth+' ('+F.kind+')',culture:'talia',wealth:IXW[H.wealth],
   types:['single-family dwelling'],lot:[H.lot.w,H.lot.d],bodies,rooms:[],units:1,residence:true,house:H.id
  };
 }

 /* ---- Architectural & tier invariant rules ---- */
 const VALID_ARCH=['round','point','cusp','flat'];
 const VALID_ORD=['none','doric','ionic','corinthian'];
 const RULES={
  'known part':H=>Object.keys(H.slots).filter(k=>!PARTS[H.slots[k]]).map(k=>k+' '+H.slots[k]),
  'part in its slot':H=>Object.keys(H.slots).filter(k=>{
   const p=PARTS[H.slots[k]];if(!p)return false;
   if(k==='F.roof')return p.slot!=='roof';
   if(k.startsWith('top.'))return p.slot!=='top';
   const a=k.split('.'),st=+a[1];
   if(p.slot==='door')return!(a[0]==='F'&&st===0);
   if(p.slot!=='window')return true;
   if(p.storeys==='upper'&&st<1)return true;
   return false;
  }),
  'wealth':H=>Object.keys(H.slots).filter(k=>{const p=PARTS[H.slots[k]];return p&&p.wealth.indexOf(H.wealth)<0;}),
  'every opening is an arch':H=>{
   const bad=[];
   if(VALID_ARCH.indexOf(H.style.arch_family)<0)bad.push('arch_family '+H.style.arch_family);
   for(const k in H.slots){
    const p=PARTS[H.slots[k]];if(!p||(p.slot!=='window'&&p.slot!=='door'))continue;
    if(!p.arch||VALID_ARCH.indexOf(p.arch)<0)bad.push(k+': non-arch '+H.slots[k]);
    if(p.slot==='door'&&p.arch==='flat'&&!p.fanlight)bad.push(k+': flat door without fanlight');
   }
   return bad;
  },
  'orders valid & tier-locked':H=>{
   const bad=[];
   if(VALID_ORD.indexOf(H.style.orders)<0)bad.push('unknown order '+H.style.orders);
   if((H.style.orders==='ionic'||H.style.orders==='corinthian')&&H.wealth!=='rich')bad.push('order '+H.style.orders+' on '+H.wealth);
   if(H.wealth==='poor'&&H.style.orders!=='none')bad.push('classical order on poor: '+H.style.orders);
   return bad;
  },
  'marble, cobalt & gilt on rich only':H=>{
   if(H.wealth==='rich')return[];
   const bad=[];
   if(H.style.marble||H.style.wall==='marble')bad.push('marble on '+H.wealth);
   if(H.style.gilt)bad.push('gilt on '+H.wealth);
   if(H.style.cobalt)bad.push('cobalt on '+H.wealth);
   for(const k in H.slots){
    const p=PARTS[H.slots[k]];if(!p)continue;
    if(p.marble)bad.push(k+' marble ('+H.slots[k]+') on '+H.wealth);
    if(p.gilt)bad.push(k+' gilt ('+H.slots[k]+') on '+H.wealth);
    if(p.cobalt)bad.push(k+' cobalt ('+H.slots[k]+') on '+H.wealth);
   }
   return bad;
  },
  'electric light on rich only':H=>{
   if(H.wealth==='rich')return[];
   const bad=[];
   if(H.style.lit)bad.push('style.lit on '+H.wealth);
   for(const k in H.slots){const p=PARTS[H.slots[k]];if(p&&p.lit)bad.push(k+' lit ('+H.slots[k]+') on '+H.wealth);}
   if(H.grafts&&H.grafts['G.light'])bad.push('G.light graft on '+H.wealth);
   return bad;
  },
  'one front door':H=>{
   const d=Object.keys(H.slots).filter(k=>k.startsWith('F.0.')&&PARTS[H.slots[k]]&&PARTS[H.slots[k]].slot==='door');
   return d.length===1?[]:['front doors: '+d.length];
  },
  'on its lot':H=>{
   const n=H.need,F=H.frame,M=WEALTH[H.wealth],bad=[];
   if(n.w>H.lot.w-(F.party?0:2*M.side)+1e-9)bad.push('width '+n.w+' > lot '+H.lot.w);
   if(n.d>H.lot.d-M.back+.6+1e-9)bad.push('depth '+n.d+' > lot '+H.lot.d);
   const zFront=F.cz+F.D/2;
   if(zFront+n.front>H.lot.d/2+.4+1e-9)bad.push('front reach '+r2(zFront+n.front)+' past lot +z '+r2(H.lot.d/2));
   return bad;
  },
  'under its cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' > '+CAP[H.wealth]]:[]
 };

 function signature(H){
  const F=H.frame,S=H.style,ks=Object.keys(H.slots).sort();
  const gk=H.grafts?Object.keys(H.grafts).sort():[];
  const gStr=gk.length?'~'+gk.map(k=>k+'='+H.grafts[k]).join(','):'';
  return[H.wealth,F.kind,F.bays,F.storeys,S.arch_family,S.orders,S.wall].join('/')+'|'+ks.map(k=>k+'='+H.slots[k]).join(',')+gStr;
 }

 const E=KMH.create({
  name:'TALMOD',idPrefix:'talmod-',kitId:'talia',defaultWealth:'middle',
  lockedSlots:LOCKED,graftSlots:GRAFT_SLOTS,
  parts:PARTS,wealth:WEALTH,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,interior,rules:RULES,signature
 });
 return Object.assign(E,{interior,LOCKED,GRAFT_SLOTS});
})();
if(typeof module!=='undefined')module.exports=TALMOD;
