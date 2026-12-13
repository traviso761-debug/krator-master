/* ================================================================= ARCHMEN: modular houses, the record (PLAN.md, step A0)
   [G data]: plain records and pure functions on core/modhouse (KMODHOUSE.create); no three.js, no DOM.
   The Archmen (Ba-Aatzi in Ki-Aatzi; the owner, 2026-12-13) are the heirs of Arcoforte's first land-dwellers, living in the
   peninsula's inland rainforest, river and lake country, out of the tsunamis' reach. One people, three grounds, one mark:
     strand    (river mouths and lake shores)  the cone house: a round wall under a tall cone of thatch, the centre post running
               up through the peak into a carved spire post (Kanak great houses);
     laterite  (the red plateaus, the drier lee) the red compound: round rooms of laterite block and mud joined by a curving wall
               round a court, ribbed shell domes, a tower house for the rich (Musgum, Tiebele, Batammaliba);
     lake      (the rift lakes and graben flats) the platform house: oval-ended pole-and-thatch houses on a rubble platform
               faced with travertine round a patio, above the floods and the night CO2 (the Maya na);
     beehive   the poorest house and the gatherers' camp hut on any ground.
   The spire is every ground's mark (a carved post through a cone, a post through a clay pot on a cap, posts at a ridge's ends).
   Owner's answers (2026-12-13): style by ground; stone and greenstone tools with a little traded iron and paktong; trade with
   the Shore-Kin, the Arc Head Republic and the over-sea traders; a palisade on about one village in four (a village's, not a
   house's: core/hamlet/ext/28); herds where the land supports them (here: the laterite plateaus only); no black voids (every
   doorway a leaf: mat, plank or carved panel; every vent a shutter, mat or louvre).
   Standing: 'commoner', 'lineage', 'chief' (mapped to poor / middle / rich for the shared hooks). State: 'thriving',
   'struggling', 'abandoned' (a fallen roof, core/ruins watches it on the page).
     AMMOD.house({standing, seed, ground, state, work, id}) -> H; AMMOD.validate(H); AMMOD.edit(H, d); AMMOD.signature(H)
   Test: node kits/archmen/tests/test-modular.js. */
const AMMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const STANDINGS=['commoner','lineage','chief'];
 const TO_STANDING={poor:'commoner',middle:'lineage',rich:'chief',commoner:'commoner',lineage:'lineage',chief:'chief'};
 const TO_WEALTH={commoner:'poor',lineage:'middle',chief:'rich'};
 const GROUNDS=['strand','laterite','lake'];
 const STATES=['thriving','struggling','abandoned'];
 const WORKS=['gardener','gatherer','fisher','carver','potter','canoe','herder'];
 /* the frames each ground builds (beehive anywhere, for the poor and the camps) */
 const GROUND_FRAMES={strand:['cone','beehive'],laterite:['compound','tower','dome','beehive'],lake:['apse','beehive']};
 const ROOF_OF={cone:'coneThatch',beehive:'beehiveThatch',compound:'capThatch',tower:'capThatch',dome:'shellDome',apse:'hipThatch'};
 const MIN_PITCH=.84;        /* tan 40 degrees: a thatch sheds the Arch's 1,800 mm only above it */
 const LAKE_PLATFORM=.8;     /* the platform lifts the sleepers above the night CO2 and the floods */
 const DOOR_H_MIN=1.7,DOOR_W_MIN=.85,WALL_T=.22;

 const ALL=['commoner','lineage','chief'],LC=['lineage','chief'],CH=['chief'];
 const PARTS={
  /* doorways: every one a leaf (no black voids) */
  matDoor:     {slot:'door',wealth:ALL,tris:40,leaf:'mat',name:'woven pandanus mat hung on a rod'},
  plankDoor:   {slot:'door',wealth:ALL,tris:60,leaf:'plank',name:'kauri plank leaf on pin hinges'},
  carvedDoor:  {slot:'door',wealth:LC,tris:180,leaf:'carved',name:'carved kauri panel door'},
  keyholeDoor: {slot:'door',wealth:ALL,tris:90,leaf:'mat',keyhole:true,ground:['laterite'],name:'keyhole doorway with a hung mat'},
  openDoor:    {slot:'door',wealth:[],tris:0,leaf:null,forbidden:'black void',name:'an open hole (refused: no black voids)'},
  /* jambs */
  plainJamb:   {slot:'jamb',wealth:ALL,tris:24,name:'plain post jambs'},
  carvedJambs: {slot:'jamb',wealth:LC,tris:320,carved:true,name:'carved ancestor door jambs'},
  /* roofs (one a house, by frame) */
  coneThatch:  {slot:'roof',wealth:ALL,tris:420,thatch:true,frames:['cone'],name:'tall cone of sedge thatch'},
  beehiveThatch:{slot:'roof',wealth:ALL,tris:360,thatch:true,frames:['beehive'],name:'grass beehive dome to the ground'},
  capThatch:   {slot:'roof',wealth:ALL,tris:300,thatch:true,frames:['compound','tower'],name:'conical thatch caps on the round rooms'},
  shellDome:   {slot:'roof',wealth:ALL,tris:520,frames:['dome'],name:'ribbed laterite shell dome'},
  hipThatch:   {slot:'roof',wealth:ALL,tris:380,thatch:true,frames:['apse'],name:'steep hipped palm-and-sedge thatch'},
  /* the spire, every ground's mark */
  topNone:     {slot:'top',wealth:ALL,tris:0,name:'no spire (a ruin only)'},
  spirePost:   {slot:'top',wealth:ALL,tris:260,spire:true,frames:['cone','beehive'],name:'carved spire post through the peak'},
  spireGreen:  {slot:'top',wealth:LC,tris:420,spire:true,green:true,frames:['cone'],name:'carved spire post, greenstone tip and strung shells'},
  potSpire:    {slot:'top',wealth:ALL,tris:180,spire:true,frames:['compound','tower','dome','beehive'],name:'spire post through a clay pot cap'},
  potGreen:    {slot:'top',wealth:LC,tris:300,spire:true,green:true,frames:['compound','tower','dome'],name:'spire through a clay pot, greenstone tip'},
  ridgeSpire:  {slot:'top',wealth:ALL,tris:220,spire:true,frames:['apse','beehive'],name:'spire posts at the ridge ends'},
  ridgeGreen:  {slot:'top',wealth:LC,tris:360,spire:true,green:true,frames:['apse'],name:'ridge spires with greenstone and shells'},
  /* paint: the black-and-white pair with red earth between (the Arch's curtains), the rift zig-zag, spring terraces */
  paintNone:   {slot:'paint',wealth:ALL,tris:0,name:'bare mud or wattle'},
  paintBands:  {slot:'paint',wealth:ALL,tris:80,name:'black and white bands with red between'},
  paintFull:   {slot:'paint',wealth:LC,tris:220,name:'the pair, the rift zig-zag and the spring terraces'},
  /* the ground under the house */
  earthPad:    {slot:'plinth',wealth:ALL,tris:40,h:[.12,.22],name:'beaten earth pad'},
  stonePad:    {slot:'plinth',wealth:ALL,tris:90,h:[.2,.35],ground:['strand','laterite'],name:'laterite block pad'},
  rubblePlatform:{slot:'plinth',wealth:ALL,tris:260,h:[.8,1.15],platform:true,ground:['lake'],name:'serpentinite and basalt rubble platform faced with travertine'},
  highPlatform:{slot:'plinth',wealth:LC,tris:340,h:[1.2,1.6],platform:true,ground:['lake'],name:'high stepped platform faced with travertine'},
  /* vents: every one covered */
  shutterVent: {slot:'vent',wealth:ALL,tris:30,cover:'shutter',name:'plank shutter'},
  matVent:     {slot:'vent',wealth:ALL,tris:24,cover:'mat',name:'rolled mat screen'},
  louvreVent:  {slot:'vent',wealth:LC,tris:70,cover:'louvre',name:'kauri louvre'},
  glassVent:   {slot:'vent',wealth:[],tris:40,glass:true,forbidden:'glass',name:'a glazed window (refused: no glass on the Arch)'},
  /* the yard, by work */
  yardNone:    {slot:'yard',wealth:ALL,tris:0,name:'swept yard'},
  yamMounds:   {slot:'yard',wealth:ALL,tris:160,work:['gardener'],name:'yam and taro mounds'},
  ashClamp:    {slot:'yard',wealth:ALL,tris:120,work:['gatherer'],name:'nickel-leaf ash clamp and sieves'},
  fishRack:    {slot:'yard',wealth:ALL,tris:140,work:['fisher'],ground:['strand','lake'],name:'fish-drying rack and net poles'},
  carverBench: {slot:'yard',wealth:ALL,tris:180,work:['carver'],name:'greenstone grinding bench and water trough'},
  potKiln:     {slot:'yard',wealth:ALL,tris:150,work:['potter'],name:'open pit kiln and drying shelf'},
  canoeRest:   {slot:'yard',wealth:ALL,tris:200,work:['canoe'],ground:['strand','lake'],name:'dugout on trestles under a shade'},
  herdKraal:   {slot:'yard',wealth:LC,tris:220,work:['herder'],ground:['laterite'],herd:true,name:'thorn kraal for the herd'},
  pigPen:      {slot:'pen',wealth:ALL,tris:90,name:'pig pen of split posts'},
  fowlCoop:    {slot:'pen',wealth:ALL,tris:70,name:'raised fowl coop'},
  penNone:     {slot:'pen',wealth:ALL,tris:0,name:'no pen'},
  /* granaries */
  granaryNone: {slot:'granary',wealth:ALL,tris:0,name:'no granary'},
  shellGranary:{slot:'granary',wealth:ALL,tris:240,ground:['laterite'],name:'ribbed shell-dome granary'},
  postGranary: {slot:'granary',wealth:ALL,tris:180,ground:['strand','lake'],name:'granary on posts with rat guards'},
  /* metal: a little traded iron and paktong (owner's answer 4) */
  metalNone:   {slot:'metal',wealth:ALL,tris:0,name:'stone and greenstone only'},
  ironFittings:{slot:'metal',wealth:LC,tris:20,metal:'iron',name:'a traded iron hinge pin and blade'},
  paktongBoss: {slot:'metal',wealth:CH,tris:30,metal:'paktong',name:'a paktong boss on the spire'}
 };

 const MENU={
  commoner:{
   frame:[['cone',1]],   /* the engine's pick; frameOf re-picks from the ground's list (GROUND_FRAMES) */
   gframe:{strand:[['cone',5],['beehive',2]],laterite:[['compound',4],['dome',3],['beehive',2]],lake:[['apse',5],['beehive',2]]},
   door:[['matDoor',5],['plankDoor',2]],jamb:[['plainJamb',1]],paint:[['paintNone',5],['paintBands',2]],
   vent:[['matVent',4],['shutterVent',3]],pen:[['pigPen',3],['fowlCoop',4],['penNone',2]],granary:[['granaryNone',3],['g',2]],
   metal:[['metalNone',1]],state:[['thriving',6],['struggling',3]]
  },
  lineage:{
   frame:[['cone',1]],
   gframe:{strand:[['cone',1]],laterite:[['compound',5],['tower',2],['dome',2]],lake:[['apse',1]]},
   door:[['plankDoor',4],['carvedDoor',3],['matDoor',2]],jamb:[['carvedJambs',3],['plainJamb',3]],paint:[['paintBands',4],['paintFull',3]],
   vent:[['shutterVent',4],['louvreVent',2],['matVent',2]],pen:[['pigPen',4],['fowlCoop',3]],granary:[['g',3],['granaryNone',1]],
   metal:[['ironFittings',2],['metalNone',3]],state:[['thriving',8],['struggling',2]]
  },
  chief:{
   frame:[['cone',1]],
   gframe:{strand:[['cone',1]],laterite:[['tower',3],['compound',3]],lake:[['apse',1]]},
   door:[['carvedDoor',1]],jamb:[['carvedJambs',1]],paint:[['paintFull',1]],
   vent:[['louvreVent',3],['shutterVent',2]],pen:[['pigPen',3],['fowlCoop',2]],granary:[['g',1]],
   metal:[['paktongBoss',2],['ironFittings',3]],state:[['thriving',1]]
  }
 };
 const CAP={commoner:30000,lineage:48000,chief:70000};
 const FRAME_TRIS={commoner:900,lineage:1400,chief:2000};

 const pickOf=(seed,name,list)=>pickW(seed,name,list);
 function ringPoint(cx,cz,R,a){return[r3(cx+Math.sin(a)*R),r3(cz+Math.cos(a)*R)];}

 /* ---------------------------------------------------------------- the frame */
 function frameOf(seed,standing,kind0,o){
  o=o||{};
  const ground=GROUNDS.indexOf(o.ground)>=0?o.ground:GROUNDS[irng(seed,'ground',0,2)];
  const M=MENU[standing];
  let kind=o.frame&&GROUND_FRAMES[ground].indexOf(o.frame)>=0&&(o.frame!=='beehive'||standing==='commoner')?o.frame:pickOf(seed,'gframe',M.gframe[ground]);
  const state=STATES.indexOf(o.state)>=0?o.state:pickOf(seed,'state',M.state);
  const big=standing==='chief'?1.45:standing==='lineage'?1.18:1;
  const F={kind,ground,state,storeys:1,rooms:[],huts:[],nas:[],court:null,wall:null,platform:null,big};
  F.doorH=r2(Math.max(DOOR_H_MIN,rng(seed,'doorH',1.7,1.9)*(standing==='chief'?1.08:1)));
  F.doorW=r2(Math.max(DOOR_W_MIN,rng(seed,'doorW',.86,1.02)*(standing==='chief'?1.15:1)));

  if(kind==='cone'||kind==='beehive'||kind==='dome'){
   /* one round room: cone (low wall + tall thatch cone), beehive (thatch to the ground), dome (a laterite shell) */
   const R=kind==='beehive'?r2(rng(seed,'R',1.85,2.3)):kind==='dome'?r2(rng(seed,'R',2.3,3.0)*Math.min(big,1.2)):r2(rng(seed,'R',2.5,3.1)*big);
   const wallH=kind==='cone'?r2(rng(seed,'wallH',1.75,2.15)*(standing==='chief'?1.1:1)):kind==='dome'?r2(R*rng(seed,'dH',1.55,1.85)):r2(R*rng(seed,'bH',1.22,1.36));
   const roofH=kind==='cone'?r2(R*rng(seed,'pitch',1.35,1.95)):0;
   F.huts.push({id:'main',cx:0,cz:-.2,R,wallH,roofH,a:0,lived:true});
   F.clearH=kind==='cone'?r2(wallH+roofH*.45):r2(wallH*.62);
   const reach=R+(kind==='cone'?.65:.3);
   return{lot:{w:r2(2*reach+6.4),d:r2(2*reach+7.2)},frame:F};
  }

  if(kind==='compound'||kind==='tower'){
   /* round rooms on a ring round a court, joined by a curving wall; the gate gap at the front (+z) */
   const n=standing==='chief'?5:standing==='lineage'?4:3;
   const Rc=r2(rng(seed,'Rc',3.6,4.4)+n*.45);
   const spread=Math.PI*2*(n<4?.62:.74);
   for(let i=0;i<n;i++){
    const t=n===1?0:i/(n-1),a=Math.PI+(t-.5)*spread;   /* round the back, the gate open toward +z */
    const tower=kind==='tower'&&i===Math.floor(n/2);
    const R=r2(Math.max(tower?2.35:0,rng(seed,'hr'+i,1.75,2.25)*(i===0?1.12:1)));
    const p=ringPoint(0,0,Rc,a);
    const wallH=tower?r2(rng(seed,'tH',4.4,5.0)):r2(rng(seed,'hw'+i,1.95,2.3));
    F.huts.push({id:'h'+i,cx:p[0],cz:p[1],R,wallH,roofH:r2(R*rng(seed,'hp'+i,1.15,1.45)),a,
     lived:true,tower,loftY:tower?r2(wallH*.5):null});
   }
   F.court={cx:0,cz:0,R:r2(Rc-1.2)};
   F.wall={R:Rc,h:r2(rng(seed,'cwH',1.55,1.85)),gate:r2(rng(seed,'gate',1.4,1.8))};
   F.storeys=kind==='tower'?2:1;
   F.clearH=Math.min.apply(null,F.huts.map(h=>h.tower?h.loftY:h.wallH));
   const ext=Rc+2.6;
   return{lot:{w:r2(2*ext+5.6),d:r2(2*ext+6.4)},frame:F};
  }

  /* apse: one to three oval-ended na on a platform round a patio */
  const n=standing==='chief'?3:standing==='lineage'?2:1;
  const L0=r2(rng(seed,'naL',6.2,7.6)*big),W0=r2(rng(seed,'naW',3.4,3.9)*Math.min(big,1.2));
  const wallH=r2(rng(seed,'naWall',1.75,2.05));
  const ridge=r2(Math.max(W0/2*MIN_PITCH*1.35,rng(seed,'naRidge',2.8,3.6)*Math.min(big,1.15)));
  const patio=r2(rng(seed,'patio',3.4,4.4));
  /* the main na across the back, the others along the sides facing the patio */
  F.nas.push({id:'na0',cx:0,cz:r2(-(patio/2+W0/2)),L:L0,W:W0,yaw:0,wallH,ridge,face:1});
  if(n>=2){const L1=r2(L0*rng(seed,'naL1',.7,.82));
   F.nas.push({id:'na1',cx:r2(-(L0/2-W0/2+.2)-W0/2-.6),cz:r2(-patio/2+.35+L1/2),L:L1,W:r2(W0*.9),yaw:Math.PI/2,wallH:r2(wallH*.95),ridge:r2(ridge*.92),face:1});}
  if(n>=3){const L2=r2(L0*rng(seed,'naL2',.7,.82));
   F.nas.push({id:'na2',cx:r2((L0/2-W0/2+.2)+W0/2+.6),cz:r2(-patio/2+.35+L2/2),L:L2,W:r2(W0*.9),yaw:-Math.PI/2,wallH:r2(wallH*.95),ridge:r2(ridge*.92),face:1});}
  let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;
  for(const N of F.nas){const along=Math.abs(Math.sin(N.yaw))>.5,hx=(along?N.W:N.L)/2+.6,hz=(along?N.L:N.W)/2+.6;
   x0=Math.min(x0,N.cx-hx);x1=Math.max(x1,N.cx+hx);z0=Math.min(z0,N.cz-hz);z1=Math.max(z1,N.cz+hz);}
  z1=Math.max(z1,patio/2+1.2);
  /* centre the platform and its front steps (a run of at most 1.6 m) on the lot */
  const ox=-(x0+x1)/2,oz=-(z0+z1+1.6)/2;
  for(const N of F.nas){N.cx=r2(N.cx+ox);N.cz=r2(N.cz+oz);}
  F.platform={x0:r2(x0+ox),x1:r2(x1+ox),z0:r2(z0+oz),z1:r2(z1+oz),h:0,steps:null};
  F.patio={cx:r2(ox),cz:r2(oz),w:r2(Math.max(2.4,L0-1)),d:patio};
  F.clearH=r2(wallH);
  return{lot:{w:r2(x1-x0+5.6),d:r2(z1-z0+1.6+5.6)},frame:F};
 }

 /* ---------------------------------------------------------------- style and slots */
 function legalFor(id,F,standing,work){
  const P=PARTS[id];if(!P||P.forbidden)return false;
  if(P.wealth.indexOf(standing)<0)return false;
  if(P.ground&&P.ground.indexOf(F.ground)<0)return false;
  if(P.frames&&P.frames.indexOf(F.kind)<0)return false;
  if(P.work&&P.work.indexOf(work)<0)return false;
  return true;
 }
 function pickLegal(seed,name,list,F,standing,work,fallback){
  const L=list.filter(e=>legalFor(e[0],F,standing,work));return L.length?pickW(seed,name,L):fallback;
 }
 function styleOf(seed,standing,F,o){
  o=o||{};const M=MENU[standing];
  const S={ground:F.ground,state:F.state};
  let work=WORKS.indexOf(o.work)>=0?o.work:null;
  if(!work){const W=F.ground==='laterite'?[['gardener',4],['gatherer',3],['potter',2],['carver',1],['herder',standing==='commoner'?0:3]]:
   [['gardener',4],['fisher',4],['carver',2],['canoe',2],['gatherer',2],['potter',1]];work=pickW(seed,'work',W);}
  if(work==='herder'&&(F.ground!=='laterite'||standing==='commoner'))work='gardener';
  if((work==='fisher'||work==='canoe')&&F.ground==='laterite')work='gatherer';
  S.work=work;
  S.door=pickLegal(seed,'door',F.ground==='laterite'?M.door.concat([['keyholeDoor',2]]):M.door,F,standing,work,'matDoor');
  S.jamb=pickW(seed,'jamb',M.jamb);
  S.paint=pickW(seed,'paint',M.paint);
  S.vent=pickW(seed,'vent',M.vent);
  S.pen=pickW(seed,'pen',M.pen);
  S.granary=pickW(seed,'granary',M.granary)==='g'?(F.ground==='laterite'?'shellGranary':'postGranary'):'granaryNone';
  S.metal=pickW(seed,'metal',M.metal);
  S.plinth=F.ground==='lake'?(standing==='commoner'?'rubblePlatform':pickW(seed,'platform',[['rubblePlatform',2],['highPlatform',standing==='chief'?4:2]])):
   pickW(seed,'pad',standing==='commoner'?[['earthPad',3],['stonePad',1]]:[['stonePad',3],['earthPad',1]]);
  if(F.ground==='laterite'&&S.plinth==='stonePad'&&F.kind==='dome')S.plinth='earthPad';
  const green=standing!=='commoner'&&(standing==='chief'||u(seed,'green',1)<.45);
  const tops=F.kind==='cone'?(green?'spireGreen':'spirePost'):F.kind==='apse'?(green?'ridgeGreen':'ridgeSpire'):
   F.kind==='beehive'?(F.ground==='lake'?'ridgeSpire':F.ground==='strand'?'spirePost':'potSpire'):(green?'potGreen':'potSpire');
  S.top=F.state==='abandoned'?'topNone':tops;
  S.green=!!PARTS[S.top].green;
  /* colours: the plateau's red laterite, the lake's white travertine, the strand's grey thatch and black posts */
  S.mud=F.ground==='laterite'?pickW(seed,'mud',[['lateriteRed',5],['lateriteOchre',3]]):F.ground==='lake'?pickW(seed,'mud',[['daubWhite',4],['daubGrey',3]]):pickW(seed,'mud',[['daubGrey',4],['barkBrown',3]]);
  S.thatch=pickW(seed,'thatch',F.ground==='lake'?[['palm',4],['sedge',3]]:[['sedge',5],['pandanus',2]]);
  S.chirality=u(seed,'chir',2)<.5?-1:1;
  /* the platform's height comes from its plinth part */
  const ph=PARTS[S.plinth].h;S.plinthH=r2(rng(seed,'plinthH',ph[0],ph[1]));
  return S;
 }
 /* the yard's part for the work (legal or none) */
 function yardFor(S,F,standing){
  const by={gardener:'yamMounds',gatherer:'ashClamp',fisher:'fishRack',carver:'carverBench',potter:'potKiln',canoe:'canoeRest',herder:'herdKraal'};
  const id=by[S.work];return id&&legalFor(id,F,standing,S.work)?id:'yardNone';
 }
 function fill(seed,standing,F,S){
  const slots={};
  const doorsOf=F.kind==='apse'?F.nas.map(N=>N.id):F.huts.map(h=>h.id);
  for(const id of doorsOf)slots['door.'+id]=S.door;
  if(F.wall)slots['door.gate']=S.door==='keyholeDoor'?'plankDoor':S.door;
  slots.jamb=S.jamb;
  slots.roof=ROOF_OF[F.kind];
  slots.top=S.top;
  slots.paint=S.paint;
  slots.plinth=S.plinth;
  /* one vent at the back of each lived room (above head height on a cone, in the wall elsewhere) */
  for(const id of doorsOf)slots['vent.'+id]=S.vent;
  slots.yard=yardFor(S,F,standing);
  slots.pen=S.pen;
  slots.granary=S.granary;
  slots.metal=S.metal;
  return slots;
 }
 function needOf(H){return{front:r2(H.frame.kind==='apse'?2.4:1.6)};}
 function extraTris(H){const F=H.frame;return F.huts.length*600+F.nas.length*700+(F.wall?400:0)+(F.platform?300:0);}

 /* ---------------------------------------------------------------- the platform and the interior */
 function circlePoly(r,n,cx,cz){const out=[];for(let i=0;i<n;i++){const a=i/n*Math.PI*2;out.push([r3(cx+Math.sin(a)*r),r3(cz+Math.cos(a)*r)]);}return out;}
 /* the point on circlePoly(r, n, cx, cz) along bearing a (+z is a = 0) */
 function onRingAt(r,n,cx,cz,a){const step=Math.PI*2/n,da=(((a%step)+step)%step)-step/2,rad=r*Math.cos(step/2)/Math.cos(da);return[r3(cx+Math.sin(a)*rad),r3(cz+Math.cos(a)*rad)];}
 /* an oval-ended outline (a stadium) of length L along local x, width W, turned by yaw about (cx, cz) */
 function stadium(L,W,cx,cz,yaw,seg){seg=seg==null?5:seg;const r=W/2,hx=Math.max(0,L/2-r),pts=[];
  for(let i=0;i<=seg;i++){const a=-Math.PI/2+Math.PI*i/seg;pts.push([hx+Math.cos(a)*r,Math.sin(a)*r]);}
  for(let i=0;i<=seg;i++){const a=Math.PI/2+Math.PI*i/seg;pts.push([-hx+Math.cos(a)*r,Math.sin(a)*r]);}
  const c=Math.cos(yaw),s=Math.sin(yaw);
  return pts.map(p=>[r3(cx+p[0]*c+p[1]*s),r3(cz-p[0]*s+p[1]*c)]);}
 /* a na's door point on its patio side (local +z of the na, turned by yaw) */
 function naDoorAt(N,inset){const dz=N.W/2-(inset||0),c=Math.cos(N.yaw),s=Math.sin(N.yaw);return[r3(N.cx+dz*s),r3(N.cz+dz*c)];}
 /* the beehive's and the shell dome's outlines (radius, height over the floor) as the drawer lathes them, and their linings' thickness;
    a round room under one stops where the lining comes within 0.3 m of the room's outline (the dome closes in over it) */
 const DOME_LINE={beehive:{t:.18,p:[[1,0],[1.02,.3],[.86,.64],[.5,.9],[.025,1]]},dome:{t:.3,p:[[1,0],[1.03,.24],[.9,.55],[.58,.8],[.22,.95],[.025,1]]}};
 function domeProf(kind,R,y0,Hh){return DOME_LINE[kind].p.map(q=>[q[0]===.025?.05:R*q[0],y0+Hh*q[1]]);}
 function domeRoomH(kind,R,Hh){const L=DOME_LINE[kind],want=R-WALL_T-.32;let top=.6;
  for(let i=1;i<L.p.length;i++){const a=L.p[i-1],b=L.p[i],ra=R*a[0]-L.t,rb=R*b[0]-L.t;
   if(rb>=want){top=b[1]*Hh;continue;}if(ra>=want)top=(a[1]+(b[1]-a[1])*(ra-want)/((ra-rb)||1))*Hh;break;}
  return Math.max(1.6,top+.12);}
 function placePlatform(H){
  const F=H.frame;if(!F.platform)return;
  F.platform.h=H.style.plinthH;
  const rise=F.platform.h,n=Math.max(4,Math.ceil(rise/.19));
  F.platform.steps={n,riser:r3(rise/n),tread:.3,w:r2(Math.min(2.4,Math.max(1.6,F.patio.w*.4))),z:F.platform.z1};
 }
 function roomKinds(H){
  const F=H.frame,S=H.style,work=S.work,rooms=F.kind==='apse'?F.nas:F.huts;
  const crafts=work==='carver'||work==='potter'||work==='canoe';
  return rooms.map((r,i)=>{
   if(i===0)return'cottage';
   if(F.kind==='apse')return i===1?'kitchen':(crafts?'workshop':'store');
   if(r.tower)return'cottage';
   if(i===1)return'kitchen';
   if(i===2&&crafts)return'workshop';
   return i%2?'bedroom':'store';
  });
 }
 function interior(H){
  const F=H.frame,S=H.style,standing=H.wealth;
  const wNum=standing==='commoner'?.28:standing==='lineage'?.54:.84;
  const baseY=S.plinthH;
  const kinds=roomKinds(H),rooms=[];
  if(F.kind==='apse'){
   F.nas.forEach((N,i)=>{const inner=stadium(N.L-2*WALL_T,N.W-2*WALL_T,N.cx,N.cz,N.yaw,5);
    rooms.push({id:N.id,kind:kinds[i],poly:inner,y:baseY,h:r3(Math.min(3.2,N.wallH+.4)),level:0,
     doors:[{at:naDoorAt(N,WALL_T),w:r3(Math.min(F.doorW,N.L*.3)),swing:'none',to:'street'}]});});
  }else{
   F.huts.forEach((Hh,i)=>{const rIn=r3(Hh.R-WALL_T);const a=F.kind==='compound'||F.kind==='tower'?Math.atan2(-Hh.cx,-Hh.cz):0;
    rooms.push({id:Hh.id,kind:kinds[i],poly:circlePoly(rIn,12,Hh.cx,Hh.cz),y:baseY,h:r3(DOME_LINE[F.kind]?domeRoomH(F.kind,Hh.R,Hh.wallH):Math.min(3.4,Hh.tower?Hh.loftY:Math.max(2.2,Hh.wallH))),level:0,
     doors:[{at:onRingAt(rIn,12,Hh.cx,Hh.cz,a),w:r3(Math.min(F.doorW,rIn*.9)),swing:'none',to:'street'}]});});
  }
  const ab=F.state==='abandoned';
  return{
   key:'am-mod-'+F.kind+'@'+standing+'.'+F.ground+'.'+F.state+'.'+H.seed,
   name:'Archmen '+F.kind+' house ('+standing+', '+F.ground+(ab?', abandoned':'')+')',
   set:'archmen',culture:'archmen',wealth:wNum,
   types:ab?['ruin']:['dwelling-single'],residence:!ab,house:true,units:1,
   lot:[H.lot.w,H.lot.d],bodies:[],rooms,
   skip:ab?'abandoned: a ruin, no rooms planned':undefined
  };
 }

 /* ---------------------------------------------------------------- the rules */
 const RULES={
  'standing-menu':H=>{const o=[];for(const k in H.slots){const P=PARTS[H.slots[k]];
   if(!P)o.push(k+': unknown '+H.slots[k]);else if(P.forbidden)o.push(k+': '+H.slots[k]+' refused ('+P.forbidden+')');
   else if(P.wealth.indexOf(H.wealth)<0)o.push(k+': '+H.slots[k]+' not for '+H.wealth);}return o;},
  'no-black-voids':H=>{const o=[];for(const k in H.slots){const P=PARTS[H.slots[k]];if(!P)continue;
   if(k.indexOf('door.')===0&&!P.leaf)o.push(k+' has no leaf');if(k.indexOf('vent.')===0&&!P.cover)o.push(k+' is uncovered');}return o;},
  'no-glass':H=>Object.keys(H.slots).filter(k=>PARTS[H.slots[k]]&&PARTS[H.slots[k]].glass).map(k=>k+' is glazed'),
  'style-by-ground':H=>{const F=H.frame,o=[];if(GROUND_FRAMES[F.ground].indexOf(F.kind)<0)o.push(F.kind+' is not built on '+F.ground);
   for(const k in H.slots){const P=PARTS[H.slots[k]];if(!P)continue;if(P.ground&&P.ground.indexOf(F.ground)<0)o.push(k+': '+H.slots[k]+' is not of the '+F.ground);
    if(P.frames&&P.frames.indexOf(F.kind)<0)o.push(k+': '+H.slots[k]+' does not fit a '+F.kind);}
   if(H.slots.roof!==ROOF_OF[F.kind])o.push('roof '+H.slots.roof+' on a '+F.kind);
   if(F.kind==='beehive'&&H.wealth!=='commoner')o.push('a beehive hut is a commoner\'s or a camp\'s');return o;},
  'the-spire-mark':H=>{const P=PARTS[H.slots.top];if(H.frame.state==='abandoned')return[];return P&&P.spire?[]:['a lived house carries no spire'];},
  'chief-seat':H=>{if(H.wealth!=='chief')return[];const o=[];if(H.slots.jamb!=='carvedJambs')o.push('a chief\'s door has carved jambs');
   if(!PARTS[H.slots.top].green&&H.frame.state!=='abandoned')o.push('a chief\'s spire carries greenstone');if(H.slots.paint==='paintNone')o.push('a chief\'s house is painted');return o;},
  'lake-platform':H=>{const F=H.frame;if(F.ground!=='lake')return[];const P=PARTS[H.slots.plinth];
   return P&&P.platform&&H.style.plinthH>=LAKE_PLATFORM-.001?[]:['a lake house stands '+H.style.plinthH+' m up, under the '+LAKE_PLATFORM+' m the CO2 and floods need'];},
  'thatch-pitch':H=>{const F=H.frame,o=[];const R=PARTS[H.slots.roof];if(!R||!R.thatch)return o;
   if(F.kind==='cone'){const h=F.huts[0];if(h.roofH/(h.R+.6)<MIN_PITCH-.001)o.push('cone pitch '+r2(h.roofH/(h.R+.6))+' under '+MIN_PITCH);}
   if(F.kind==='apse')for(const N of F.nas)if(N.ridge/(N.W/2+.5)<MIN_PITCH-.001)o.push(N.id+' hip pitch '+r2(N.ridge/(N.W/2+.5))+' under '+MIN_PITCH);
   if(F.kind==='compound'||F.kind==='tower')for(const h of F.huts)if(h.roofH/(h.R+.35)<MIN_PITCH-.001)o.push(h.id+' cap pitch under '+MIN_PITCH);
   return o;},
  'doors-a-body-passes':H=>H.frame.doorH<DOOR_H_MIN-.001||H.frame.doorW<DOOR_W_MIN-.001?['door '+H.frame.doorW+' x '+H.frame.doorH+' under '+DOOR_W_MIN+' x '+DOOR_H_MIN]:[],
  'herds-where-the-land-bears-them':H=>{const P=PARTS[H.slots.yard];return P&&P.herd&&H.frame.ground!=='laterite'?['a herd kraal off the plateau']:[];},
  'metal-is-traded-and-scarce':H=>{const P=PARTS[H.slots.metal];if(!P||!P.metal)return[];return H.wealth==='commoner'?['a commoner holds no metal']:[];},
  'rooms-hold-a-household':H=>{const I=H.interior;if(!I||!I.residence)return[];const k=I.rooms.map(r=>r.kind);
   return k.indexOf('cottage')>=0?[]:['no cottage room (bed, hearth, food and chest)'];},
  'triangle-cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' > cap '+CAP[H.wealth]]:[]
 };

 const BASE=KMH.create({
  name:'AMMOD',kitId:'archmen',idPrefix:'ammod-',defaultWealth:'lineage',
  parts:PARTS,wealth:MENU,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,interior:null,rules:RULES,
  signature:H=>{const F=H.frame,S=H.style;const sk=Object.keys(H.slots).sort().map(k=>k+':'+H.slots[k]).join(',');
   const dim=F.kind==='apse'?F.nas.map(N=>N.L+'x'+N.W).join('+'):F.huts.map(h=>h.R+'/'+h.wallH).join('+');
   return[H.wealth,F.ground,F.kind,F.state,dim,S.mud,S.thatch,S.work,sk].join('|');}
 });
 function enrich(H){placePlatform(H);H.standing=H.wealth;H.wealthTag=TO_WEALTH[H.wealth];H.ground=H.frame.ground;H.state=H.frame.state;
  H.kinds=roomKinds(H);H.interior=interior(H);return H;}
 const house0=BASE.house,edit0=BASE.edit;
 BASE.house=function(o){o=o||{};const st=TO_STANDING[o.standing||o.wealth||'lineage']||'lineage';
  return enrich(house0.call(BASE,Object.assign({},o,{wealth:st})));};
 BASE.edit=function(H,d){const N=edit0.call(BASE,H,d);if(d.style==='plinthH'){const S=N.style;S['plinthH']=d.value;};return enrich(N);};
 Object.assign(BASE,{STANDINGS,GROUNDS,STATES,WORKS,GROUND_FRAMES,ROOF_OF,MIN_PITCH,LAKE_PLATFORM,DOOR_H_MIN,DOOR_W_MIN,WALL_T,
  TO_WEALTH,TO_STANDING,circlePoly,onRingAt,stadium,naDoorAt,DOME_LINE,domeProf,domeRoomH});
 return BASE;
})();
if(typeof module!=='undefined')module.exports=AMMOD;
