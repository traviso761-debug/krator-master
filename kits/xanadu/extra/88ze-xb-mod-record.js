/* ================================================================= THE BLACK NINTH: the camp kit's houses, the record (XBMOD; PLAN-BANDITS.md)
   [G data]: plain records and pure functions on core/modhouse (KMODHOUSE.create); no three.js, no DOM.
   BF-11, the Black Ninth (Travis, 2026-12-14): Xanadui ronin and ninja in the Dry Hollow south of the SE Twin, led by the
   Shadow Abbot. Their houses are Xanadu's battered massing made poor and local: frost-shattered basalt laid dry, earth roofs
   on juniper poles, dung cakes stacked on the parapets, black yak-hair tents, and caravan loot worked into doors and shutters.
     standing (the engine's wealth axis)  raider | sworn | ninth (the Shadow Abbot)
     frame    windbreak  a black tent in a dry-stone ring wall (the raiders; the Abbot's great tent at a foothold)
              hut        one room, dry stone, flat earth-and-turf roof on juniper poles
              house      two storeys battered, byre and store below, hall above (the sworn)
              caves      sky-cave cells in a cliff, 1-3 tiers, each closed by a masonry front (guard, stores, captives)
              hold       the Shadow Abbot's black monastery: a small keep of 3-4 storeys, vault sunk in its base
     stage    foothold | established | surge | shattered (core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md section 1); o.stage
   o.frame forces a frame (the HQ asks for the kind each slot needs). Every opening has a closer (Travis, 2026-12-10: no black
   void doors or windows): each opening part names its closer, and the rule 'no-void-openings' fails a record without one.
   Front faces +z; a house's local origin is its lot's centre; heights are metres above the plinth. */
const XBMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const{u,pickW,rng,irng,r2,r3,rect}=KMH;

 const ALL=['raider','sworn','ninth'],SN=['sworn','ninth'];
 const STAGES=['foothold','established','surge','shattered'];
 const CLOSERS={door:['leaf','hanging','flap'],window:['shutter','gut','horn','glass','lacquer'],front:['leaf','hanging']};
 const PARTS={
  /* doors: a core/door leaf, or a drawn hanging or flap (never an open hole) */
  hurdle_door:   {slot:'door',w:.9,h:1.75,wealth:['raider'],tris:90,closer:'leaf',name:'juniper plank hurdle on rope hinges'},
  felt_hanging:  {slot:'door',w:.95,h:1.8,wealth:ALL,tris:40,closer:'hanging',name:'boiled-felt door hanging'},
  plank_door:    {slot:'door',w:1.0,h:1.9,wealth:SN,tris:140,closer:'leaf',name:'plank door on leather hinges'},
  brocade_hanging:{slot:'door',w:1.0,h:1.9,wealth:SN,tris:60,closer:'hanging',name:'stolen brocade hanging over a felt'},
  studded_door:  {slot:'door',w:1.2,h:2.1,wealth:['ninth'],tris:220,closer:'leaf',name:'studded juniper door, the inverted black wheel'},
  lacquer_door:  {slot:'door',w:1.1,h:2.0,wealth:['ninth'],tris:200,closer:'leaf',name:'crimson lacquer leaf from a caravan chest'},
  hidden_door:   {slot:'door',w:.9,h:1.7,wealth:SN,tris:120,closer:'leaf',hidden:true,name:'door set flush and dressed as stone'},
  /* tent flaps (the windbreak's door) */
  flap_yak:      {slot:'door',w:1.2,h:1.6,wealth:ALL,tris:30,closer:'flap',tent:true,name:'yak-hair flap, shut or tied back on a lit room'},
  flap_felt:     {slot:'door',w:1.2,h:1.6,wealth:ALL,tris:30,closer:'flap',tent:true,name:'felt-lined flap'},
  flap_brocade:  {slot:'door',w:1.3,h:1.7,wealth:SN,tris:40,closer:'flap',tent:true,name:'stolen brocade flap'},
  /* windows: shutters, gut or horn panes; one stolen glass pane in the hold */
  slit_shutter:  {slot:'window',w:.35,h:.8,wealth:ALL,tris:40,closer:'shutter',name:'slit with a plank shutter'},
  gut_pane:      {slot:'window',w:.6,h:.7,wealth:ALL,tris:50,closer:'gut',name:'small window, gut pane'},
  tib_shutter:   {slot:'window',w:.9,h:1.0,wealth:SN,tris:160,closer:'shutter',name:'Tibetan trapezoid window, plank shutters'},
  horn_pane:     {slot:'window',w:.8,h:.9,wealth:SN,tris:140,closer:'horn',name:'Tibetan window, horn panes'},
  lacquer_shutter:{slot:'window',w:1.0,h:1.1,wealth:['ninth'],tris:180,closer:'lacquer',name:'Tibetan window, crimson lacquer shutters'},
  glass_pane:    {slot:'window',w:.8,h:.9,wealth:['ninth'],tris:150,closer:'glass',glass:true,name:'one stolen glass pane'},
  /* cave fronts: a masonry front with a door and a shuttered slit, or a hanging over the cell's mouth */
  front_door:    {slot:'front',w:3.2,h:2.4,wealth:ALL,tris:260,closer:'leaf',name:'masonry front, plank door, shuttered slit'},
  front_hanging: {slot:'front',w:3.2,h:2.4,wealth:ALL,tris:180,closer:'hanging',name:'masonry front, yak-hair hanging'},
  front_hidden:  {slot:'front',w:3.2,h:2.4,wealth:SN,tris:240,closer:'leaf',hidden:true,name:'front dressed as rock, a flush door'},
  front_grate:   {slot:'front',w:3.2,h:2.4,wealth:ALL,tris:300,closer:'leaf',cage:true,name:'masonry front, juniper grating door, a lamp behind'},
  /* roof edges */
  turf_lip:      {slot:'roof',wealth:['raider'],tris:60,name:'turf lip over the earth roof'},
  dung_parapet:  {slot:'roof',wealth:ALL,tris:120,name:'dung cakes stacked on the parapet'},
  flag_parapet:  {slot:'roof',wealth:SN,tris:160,name:'parapet with black corner flags'},
  band_parapet:  {slot:'roof',wealth:['ninth'],tris:220,name:'parapet with the black band'},
  /* ring walls (the windbreak) */
  ring_plain:    {slot:'ring',wealth:ALL,tris:80,name:'dry-stone ring'},
  ring_dung:     {slot:'ring',wealth:ALL,tris:120,name:'dry-stone ring topped with dung cakes'},
  /* tent cloth */
  tent_black:    {slot:'tent',wealth:ALL,tris:160,name:'black yak-hair cloth'},
  tent_patched:  {slot:'tent',wealth:['raider'],tris:180,name:'black cloth patched with felt'},
  tent_silk:     {slot:'tent',wealth:SN,tris:180,name:'black cloth, a stolen silk panel sewn in'},
  tent_torn:     {slot:'tent',wealth:ALL,tris:150,ruin:true,name:'torn and half struck'},
  /* roof tops */
  top_none:      {slot:'top',wealth:ALL,tris:0,name:'bare roof'},
  flag_line:     {slot:'top',wealth:ALL,tris:60,name:'a line of black prayer flags'},
  banner_mast:   {slot:'top',wealth:SN,tris:120,name:'the black ninth banner on a mast'},
  wheel_gallery: {slot:'top',wealth:['ninth'],tris:420,name:'roof gallery of black prayer wheels turned widdershins'},
  /* extras beside a house */
  x_none:        {slot:'extra',wealth:ALL,tris:0,name:'nothing'},
  x_dung:        {slot:'extra',wealth:ALL,tris:90,name:'dung-cake stack'},
  x_leanto:      {slot:'extra',wealth:['raider','sworn'],tris:140,name:'lean-to pen for a mule'},
  x_teabricks:   {slot:'extra',wealth:SN,tris:150,name:'a wall of stolen tea bricks under a felt'},
  x_crates:      {slot:'extra',wealth:SN,tris:180,name:'a balcony of caravan crates'},
  x_ladder:      {slot:'extra',wealth:SN,tris:70,name:'notched-log ladder to the roof'},
  /* cave galleries */
  gal_timber:    {slot:'gallery',wealth:ALL,tris:200,name:'juniper gallery on beams set in the rock'},
  gal_rope:      {slot:'gallery',wealth:ALL,tris:120,name:'rope gallery and hanging ladder, drawn up at night'},
  /* the hold's vault */
  vault_hatch:   {slot:'vault',wealth:['ninth'],tris:140,closer:'leaf',name:'iron-banded hatch to the sunken vault'}
 };

 const WEALTH={
  raider:{
   frame:[['windbreak',6],['hut',4],['caves',2]],
   door:[['hurdle_door',4],['felt_hanging',5]],flap:[['flap_yak',5],['flap_felt',4]],
   win:[['slit_shutter',5],['gut_pane',3]],roof:[['turf_lip',5],['dung_parapet',4]],ring:[['ring_plain',4],['ring_dung',5]],
   tent:[['tent_black',5],['tent_patched',4]],top:[['top_none',5],['flag_line',3]],
   extra:[['x_none',3],['x_dung',4],['x_leanto',3]],front:[['front_hanging',5],['front_door',4],['front_grate',2]],
   gallery:[['gal_rope',5],['gal_timber',3]]
  },
  sworn:{
   frame:[['house',6],['hut',2],['caves',2]],
   door:[['plank_door',5],['brocade_hanging',3],['hidden_door',1]],flap:[['flap_brocade',4],['flap_felt',3]],
   win:[['tib_shutter',5],['horn_pane',3],['gut_pane',2]],roof:[['dung_parapet',4],['flag_parapet',5]],ring:[['ring_dung',4],['ring_plain',3]],
   tent:[['tent_black',4],['tent_silk',4]],top:[['flag_line',4],['banner_mast',3],['top_none',2]],
   extra:[['x_dung',3],['x_teabricks',3],['x_crates',3],['x_ladder',3],['x_leanto',2]],
   front:[['front_door',5],['front_hidden',2],['front_grate',3]],gallery:[['gal_timber',5],['gal_rope',3]]
  },
  ninth:{
   frame:[['hold',1]],
   door:[['studded_door',5],['lacquer_door',3]],flap:[['flap_brocade',1]],
   win:[['lacquer_shutter',5],['tib_shutter',3],['horn_pane',2]],roof:[['band_parapet',1]],ring:[['ring_dung',1]],
   tent:[['tent_silk',3],['tent_black',2]],top:[['wheel_gallery',1]],
   extra:[['x_teabricks',2],['x_crates',2],['x_ladder',2]],
   front:[['front_door',4],['front_hidden',3]],gallery:[['gal_timber',1]]
  }
 };
 const CAP={raider:4200,sworn:7500,ninth:14000};
 const FRAME_TRIS={raider:260,sworn:520,ninth:900};
 const WALL_T=.45,SLAB=.25,LADDER={w:.7,riser:.3,tread:.22},TENT_CLEAR=1.85;

 /* ---------------------------------------------------------------- the frame */
 function frameOf(seed,wealth,kind0,o){
  o=o||{};const stage=o.stage||'established';
  let kind=o.frame||kind0;
  if(wealth==='ninth'&&stage==='foothold'&&!o.frame)kind='windbreak';   /* the Abbot's great tent: no hold yet */
  const F={kind,storeys:1,hs:[],plinth:r2(rng(seed,'plinth',.15,.35))};
  if(kind==='windbreak'){
   const great=wealth!=='raider';
   F.tentW=r2(great?rng(seed,'tw',9.5,11.5):rng(seed,'tw',6.2,7.6));F.tentD=r2(great?rng(seed,'td',5.0,6.0):rng(seed,'td',4.0,4.8));
   F.ph=r2(great?2.5:2.3);F.ringH=r2(rng(seed,'rh',1.0,1.4));F.ringGap=1.4;
   F.W=r2(F.tentW+1.4);F.D=r2(F.tentD+1.4);F.hs=[F.ph];F.bays=1;
   return{lot:{w:r2(F.W+3),d:r2(F.D+3)},frame:F};
  }
  if(kind==='hut'){
   F.W=r2(rng(seed,'w',4.0,6.0));F.D=r2(rng(seed,'d',3.6,4.8));F.hs=[r2(rng(seed,'h',2.1,2.4))];
   F.bays=F.W>5?2:1;F.sideWin=u(seed,'sideWin',1)<.5;
   return{lot:{w:r2(F.W+3),d:r2(F.D+3)},frame:F};
  }
  if(kind==='house'){
   F.W=r2(rng(seed,'w',7.0,10.0));F.D=r2(rng(seed,'d',6.0,8.0));F.storeys=2;
   F.hs=[r2(rng(seed,'h0',2.4,2.7)),r2(rng(seed,'h1',2.6,2.9))];F.bays=F.W>8.6?3:2;F.batter=r2(rng(seed,'bat',.25,.45));
   return{lot:{w:r2(F.W+4),d:r2(F.D+4)},frame:F};
  }
  if(kind==='caves'){
   F.tiers=irng(seed,'tiers',1,3);F.cellW=r2(rng(seed,'cw',3.2,4.0));F.cellD=r2(rng(seed,'cd',4.0,6.0));F.cellH=2.4;F.tierH=3.2;
   F.cells=[];for(let t=0;t<F.tiers;t++)F.cells.push(irng(seed,'cells'+t,1,t===0?3:2));
   F.W=r2(Math.max.apply(null,F.cells)*F.cellW+1.2);F.D=r2(F.cellD+1.0);F.storeys=F.tiers;F.hs=F.cells.map(()=>F.tierH);F.bays=F.cells[0];
   return{lot:{w:r2(F.W+3),d:r2(F.D+4)},frame:F};
  }
  /* hold */
  F.kind='hold';F.W=r2(rng(seed,'w',9.0,12.0));F.D=r2(rng(seed,'d',9.0,10.0));F.storeys=irng(seed,'storeys',3,4);
  F.hs=[];for(let s=0;s<F.storeys;s++)F.hs.push(r2(rng(seed,'h'+s,2.7,3.1)));F.bays=3;F.batter=r2(rng(seed,'bat',.5,.8));F.vaultD=2.2;
  return{lot:{w:r2(F.W+6),d:r2(F.D+6)},frame:F};
 }

 /* ---------------------------------------------------------------- the style */
 function styleOf(seed,wealth,F,o){
  o=o||{};const M=WEALTH[wealth],S={};
  S.stage=STAGES.indexOf(o.stage)>=0?o.stage:'established';
  S.burnt=S.stage==='shattered';
  S.wash=wealth==='ninth'?'lime_band':wealth==='sworn'&&u(seed,'wash',1)<.4?'part_lime':'dry';
  S.door=pickW(seed,'door',M.door);S.flap=pickW(seed,'flap',M.flap);S.win=pickW(seed,'win',M.win);
  S.roof=pickW(seed,'roof',M.roof);S.ring=pickW(seed,'ring',M.ring);S.tent=S.burnt?'tent_torn':pickW(seed,'tent',M.tent);
  S.top=pickW(seed,'top',M.top);S.extra=pickW(seed,'extra',M.extra);S.front=pickW(seed,'front',M.front);S.gallery=pickW(seed,'gallery',M.gallery);
  S.doorBay=F.bays>1?irng(seed,'doorBay',0,F.bays-1):0;
  S.flaps=S.stage==='shattered'?'torn':u(seed,'flapOpen',2)<.35?'tied':'shut';   /* a tied flap shows a lit, furnished room */
  return S;
 }

 /* ---------------------------------------------------------------- the slots */
 function fill(seed,wealth,F,S){
  const slots={};
  if(F.kind==='windbreak'){
   slots['D.0']=S.flap;slots['T.0']=S.tent;slots['R.0']=S.ring;slots['X.0']=S.extra;slots['P.0']=S.top==='wheel_gallery'?'flag_line':S.top;
   return slots;
  }
  if(F.kind==='caves'){
   for(let t=0;t<F.tiers;t++){
    for(let i=0;i<F.cells[t];i++){
     /* the lowest tier keeps the captives: its first cell is a grated cell */
     slots['C.'+t+'.'+i]=t===0&&i===0?'front_grate':(S.front==='front_grate'?'front_door':pickW(KRAND.child(seed,'C.'+t+'.'+i),'front',WEALTH[wealth].front.filter(e=>e[0]!=='front_grate')));
    }
    if(t>0)slots['G.'+t]=S.gallery;
   }
   return slots;
  }
  for(let b=0;b<F.bays;b++)slots['F.0.'+b]=b===S.doorBay?S.door:(F.kind==='hut'?S.win:'slit_shutter');
  if(F.kind==='hut'&&F.sideWin)slots['E.0.0']=S.win;
  for(let s=1;s<F.storeys;s++)for(let b=0;b<F.bays;b++)slots['F.'+s+'.'+b]=S.win;
  if(F.kind!=='hut'){slots['B.'+(F.storeys-1)+'.0']=S.win;}
  if(F.kind==='hold'){
   /* the one stolen glass pane, on the Abbot's own storey, the middle bay */
   if(u(seed,'glass',4)<.5)slots['F.'+(F.storeys-1)+'.1']='glass_pane';
   slots['V.0']='vault_hatch';
   slots['D.1']=u(seed,'backDoor',5)<.6?'hidden_door':'plank_door';   /* the back way out, onto the cliff path */
  }
  slots['R.0']=S.roof;slots['P.0']=F.kind==='hut'&&S.top==='banner_mast'?'flag_line':S.top;slots['X.0']=F.kind==='hold'?'x_ladder':S.extra;
  return slots;
 }

 /* ---------------------------------------------------------------- what a house holds and needs */
 function needOf(H){
  const F=H.frame,need={front:1.2,beds:0,captives:0,store_m2:0,mounts:0};
  if(F.kind==='windbreak')need.beds=F.tentW>9?10:6;
  else if(F.kind==='hut')need.beds=Math.max(2,Math.floor(F.W*F.D/7));
  else if(F.kind==='house'){need.beds=Math.floor(F.W*F.D/9);need.store_m2=r2(F.W*F.D*.4);need.mounts=2;}
  else if(F.kind==='caves'){for(let t=0;t<F.tiers;t++)for(let i=0;i<F.cells[t];i++){const p=PARTS[H.slots['C.'+t+'.'+i]];
   if(p&&p.cage)need.captives+=3;else if(t===0)need.store_m2=r2(need.store_m2+F.cellW*F.cellD*.8);else need.beds+=2;}}
  else{need.beds=4;need.store_m2=r2(F.W*F.D*.5);}
  for(const k in H.slots){const p=PARTS[H.slots[k]];if(p&&k[0]==='X'&&p.slot==='extra'&&p.tris)need.front=Math.max(need.front,2.2);}
  return need;
 }
 function extraTris(H){const F=H.frame;return F.kind==='caves'?F.tiers*300:F.kind==='hold'?F.storeys*260:F.kind==='windbreak'?220:120;}

 /* ---------------------------------------------------------------- the kits/interiors item
    The rooms, in the house's own frame, as the drawer (88zg) draws them hollow (the interiors on: targets/bandits/89z-rows.js):
      windbreak  the tent's floor inside its cover, a cottage, its flap the door
      caves      a room a cell behind its front (the rock cut round it): the first that is no cage the keeper's cottage, a cage
                 or another ground cell a store, an upper cell a dormitory;
                 its door onto the yard (the ground tier) or the gallery
      built      one body, a storey a level: each level's outline is the storey's footprint at its HEAD (a battered wall leans in, so
                 furniture against it stands clear of it all the way up), the doors where the front's door slots stand (an upper
                 storey's as exits), the hold's back door to the yard; the programme by frame. The kinds are kits/interiors' own
                 (IX.PROGRAMS), furnished from the xanadu culture's chain.
    A shattered house (the roof fallen in, sooted) is drawn solid and not furnished; its item is still made. The storeys narrow as
    xbStack draws them: each by xnBatterK's step (kits/xanadu/src/72-xa-helpers.js), repeated here as a pure function. */
 const batterK=(w,h,d)=>{const want=1-2*h*.088/Math.min(w,d);return want>.94?.96:want>.89?.92:want>.83?.86:.8;};
 function storeysOf(F){const S=[];let y=F.plinth,w=F.W,d=F.D;
  for(let i=0;i<F.hs.length;i++){const h=F.hs[i],k=batterK(w,h,d);S.push({y:r3(y),h,w:r3(w),d:r3(d),k,wt:r3(w*k),dt:r3(d*k)});y+=h;w*=k;d*=k;}return S;}
 /* a level's plan outline: the storey's head, its back edge on the TOP storey's back line and its west edge on the top storey's west
    line, so that every level shares the back and west walls (kits/interiors' planner runs a stair, else a ladder, only along a wall
    both storeys share: API.md, "The planner's door and stair rules"; with the back alone a three-storey hold found no room for its
    second ladder); the strips behind and west of a lower storey's outline are wall-side space no room claims */
 function levelPoly(ST,i){const st=ST[i],T=ST[ST.length-1],zb=-T.dt/2,zf=st.dt/2,xw=-T.wt/2,xe=st.wt/2;return[[xw,zb],[xe,zb],[xe,zf],[xw,zf]].map(p=>p.map(r3));}
 function interior(H){
  const F=H.frame,wNum=H.wealth==='raider'?.2:H.wealth==='sworn'?.45:.7,bodies=[],rooms=[];
  if(F.kind==='windbreak'){
   /* the floor where the cloth stands at least TENT_CLEAR over it (the profile 88zg's cover is drawn on: the walls 0.62 of the
      ridge's height, the roof bending at 0.26 of the depth from the middle to 0.9 of it), that high; the three poles fixtures */
   const ph=F.ph,yc=Math.min(TENT_CLEAR,ph*.85),a=yc<=ph*.62?.5:yc<=ph*.9?.5-.24*(yc-ph*.62)/(ph*.28):.26-.26*(yc-ph*.9)/(ph*.1),dz=r3(Math.max(1.6,2*a*F.tentD-.2));
   rooms.push({id:'tent',kind:'cottage',poly:rect(r3(F.tentW-.8),dz,0,0),y:r3(F.plinth+.03),h:r3(yc-.03),doors:[{at:[0,r3(dz/2)],w:1.1,to:'street'}],
    fixtures:[-1,0,1].map(s=>({id:'pole'+(s+1),kind:'post',x:r3(s*(F.tentW/2-.4)),z:0,w:.2,d:.2,reach:false}))});
  }else if(F.kind==='caves'){
   const fz=r3(F.D/2-.7);let home=false;
   for(let t=0;t<F.tiers;t++)for(let i=0;i<F.cells[t];i++){
    const p=PARTS[H.slots['C.'+t+'.'+i]],x=r3(-F.W/2+.6+F.cellW*(i+.5)),cd=r3(F.cellD-.4),cage=!!(p&&p.cage);
    /* the first cell that is no cage is the keeper's (a cottage: bed, hearth, food, chest), the other ground cells stores, the upper dormitories */
    const kind=!cage&&!home?(home=true,'cottage'):cage||t===0?'store':'dormitory';
    rooms.push({id:'cell_'+t+'_'+i,kind,poly:rect(r3(F.cellW-.6),cd,x,r3(fz-cd/2)),
     y:r3(F.plinth+t*F.tierH),h:F.cellH,level:t,doors:[{at:[r3(x-(F.cellW-.3)/2+.9),fz],w:.9,to:'street'}]});
   }
  }else{
   const ST=storeysOf(F),t=WALL_T,bw=F.W/F.bays;
   const doorsOn=s=>{const st=ST[s],D=[];for(let b=0;b<F.bays;b++){const p=PARTS[H.slots['F.'+s+'.'+b]];if(!p||p.slot!=='door')continue;
     D.push({at:[r3(-st.w/2+st.w/F.bays*(b+.5)),r3(ST[0].dt/2)],w:p.w});}return D;};
   const doors=doorsOn(0);
   if(H.slots['D.1']){const p=PARTS[H.slots['D.1']];if(p)doors.push({at:[r3(-ST[0].w*.25),r3(-ST[ST.length-1].dt/2)],w:p.w,to:'street',id:H.id+'.back'});}
   const exits=[];for(let s=1;s<ST.length;s++)for(const d of doorsOn(s))exits.push({level:s,at:[d.at[0],r3(ST[s].dt/2)],w:d.w,id:H.id+'.door.'+s});
   let prog;
   if(F.kind==='hut')prog=['cottage'];
   else if(F.kind==='house')prog=[['store','kitchen'],['living','dormitory']];
   else{prog=[['store','barracks']];for(let s=1;s<F.storeys-1;s++)prog.push(['dormitory','store']);prog.push(['hall']);}
   bodies.push({id:'main',poly:levelPoly(ST,0),y:F.plinth,levels:ST.map((st,i)=>({h:r3(i===ST.length-1?st.h-.05:st.h-SLAB),poly:levelPoly(ST,i)})),
    wall:t,slab:SLAB,roof:'flat',stair:LADDER,doors,exits,program:prog});
  }
  return{key:'xb_mod_'+H.wealth+'_'+F.kind+'_'+H.style.stage+'@'+H.seed,name:'Black Ninth '+F.kind+' ('+H.wealth+', '+H.style.stage+')',set:'xbandit',
   culture:'xanadu',wealth:wNum,types:['single-family dwelling','outlaw camp'],residence:true,units:1,lot:[H.lot.w,H.lot.d],bodies,rooms,house:H.id};
 }

 /* ---------------------------------------------------------------- the rules */
 const OPENING={door:1,window:1,front:1};
 const RULES={
  'standing-menu':H=>{const o=[];for(const k in H.slots){const P=PARTS[H.slots[k]];
   if(!P)o.push(k+': unknown part '+H.slots[k]);else if(P.wealth.indexOf(H.wealth)<0)o.push(k+': '+H.slots[k]+' not for a '+H.wealth);}return o;},
  'no-void-openings':H=>{const o=[];for(const k in H.slots){const P=PARTS[H.slots[k]];
   if(!P){if(/^[DFEBC]\./.test(k))o.push(k+': an opening with no part (a void)');continue;}
   if(OPENING[P.slot]&&(CLOSERS[P.slot]||[]).indexOf(P.closer)<0)o.push(k+': '+H.slots[k]+' has no closer');}return o;},
  'one-front-door':H=>{const F=H.frame;if(F.kind==='caves')return[];
   let n=0;for(const k in H.slots){const P=PARTS[H.slots[k]];if(P&&P.slot==='door'&&/^(F\.0\.|D\.0)/.test(k))n++;}
   return n===1?[]:['front doors '+n+' (one)'];},
  'tent-flap-on-tent':H=>{const o=[];for(const k in H.slots){const P=PARTS[H.slots[k]];if(!P||P.slot!=='door')continue;
   if(!!P.tent!==(H.frame.kind==='windbreak'))o.push(k+': '+H.slots[k]+(P.tent?' on a built house':' on a tent'));}return o;},
  'hold-not-at-foothold':H=>H.frame.kind==='hold'&&H.style.stage==='foothold'?['a hold at a foothold (the Abbot is still in his tent)']:[],
  'glass-on-the-abbots-storey':H=>{const o=[];for(const k in H.slots){const P=PARTS[H.slots[k]];
   if(P&&P.glass&&!(H.frame.kind==='hold'&&k==='F.'+(H.frame.storeys-1)+'.1'))o.push(k+': glass outside the Abbot\'s storey');}return o;},
  'one-glass-pane':H=>{let n=0;for(const k in H.slots){const P=PARTS[H.slots[k]];if(P&&P.glass)n++;}return n>1?['glass panes '+n+' (at most one)']:[];},
  'captives-on-the-ground':H=>{const o=[];for(const k in H.slots){const P=PARTS[H.slots[k]];if(P&&P.cage&&!/^C\.0\./.test(k))o.push(k+': a cage above the ground tier');}return o;},
  'shattered-is-ruined':H=>{const S=H.style,o=[];
   if(S.stage==='shattered'&&!S.burnt)o.push('shattered but not burnt');if(S.stage!=='shattered'&&S.burnt)o.push(S.stage+' but burnt');
   if(H.frame.kind==='windbreak'&&(H.slots['T.0']==='tent_torn')!==(S.stage==='shattered'))o.push('tent cloth '+H.slots['T.0']+' at '+S.stage);return o;},
  'triangle-cap':H=>H.tris>CAP[H.wealth]?['tris '+H.tris+' > cap '+CAP[H.wealth]]:[]
 };

 const E=KMH.create({
  name:'XBMOD',idPrefix:'xbmod-',defaultWealth:'raider',kitId:'xbandit',
  parts:PARTS,wealth:WEALTH,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,interior,rules:RULES,
  signature:H=>{const F=H.frame,S=H.style;
   return[H.wealth,F.kind,F.storeys,F.W+'x'+F.D,F.tiers||0,S.stage,S.wash,S.flaps,Object.keys(H.slots).sort().map(k=>k+':'+H.slots[k]).join(',')].join('|');}
 });
 E.STAGES=STAGES;E.CLOSERS=CLOSERS;E.WALL_T=WALL_T;E.SLAB=SLAB;E.storeysOf=storeysOf;E.batterK=batterK;E.levelPoly=levelPoly;
 /* the HQ's helper: the house that fills a slot kind (core/camp 52's fills), keyed by the slot id so it never moves */
 E.forSlot=function(kind,o){o=o||{};const seed=KRAND.hash(o.seed>>>0,KRAND.child(0,kind));
  const T={boss:['ninth','hold'],beds:['raider','windbreak'],cages:['raider','caves'],store:['sworn','house'],vault:['ninth','hold']}[kind]||['raider','hut'];
  const frame=T[1]==='hold'&&o.stage==='foothold'?'windbreak':T[1]||undefined;   /* at a foothold the Abbot keeps his great tent */
  return E.house({id:o.id,world:o.world,wealth:T[0],seed,stage:o.stage,frame});};
 return E;
})();
if(typeof module!=='undefined')module.exports=XBMOD;
