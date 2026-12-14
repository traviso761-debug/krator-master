/* ================================================================= GLASS-EATERS: the houses and the fixed pieces (kits/yuni/PLAN-GLASS-EATERS.md G2)
   [draw]. Defs on the frontier page (family 'glass-eaters'): yu_ge_poor, yu_ge_middle, yu_ge_rich (a GEMOD record, 59i, drawn by
   59h's yfmodDraw with 59j's parts; a variant's seed from KMODHOUSE.seedFor, its frame by variant so a row shows every one), and
   the HQ's fixed pieces, one def each, the slots core/camp's KCAMP.outlawHQ fills with them (PLAN-OUTLAW-HQ.md):
     yu_ge_gatewall (gate: a wall across the slot), yu_ge_booth (fence: Oily Pell's booth), yu_ge_vault (vault: a cut door in the
     rock), yu_ge_cages (cages), yu_ge_retort (forge: the retort row), yu_ge_kiln (the kiln yard), yu_ge_magazine (store: the
     naphtha magazine), yu_ge_sulfur (the sulfur shed), yu_ge_tribute (tribute: the cairn).
   Solid pieces, every door a leaf and every window a pane or a shutter (no dark card). Never F.rnd(): a variation is a
   KMODHOUSE.u draw on the def's seed. */
(function(){
 'use strict';
 if(typeof ASSET!=='function'||typeof GEMOD==='undefined')return;
 const P=k=>typeof PAL!=='undefined'&&PAL[k]?PAL[k]:[0x8a7a62];
 const col=(k,i)=>{const a=P(k);return a[Math.abs(i|0)%a.length];};
 const CULLET=[0x5f7a52,0x6e8a60,0x8a7a4a,0x4e6a5a],SULFUR=[0xd4bc44,0xc8b040,0xb8a032],IRON=0x3a3633,SOOT=0x2e2a26;

 /* ---------------------------------------------------------------- the houses */
 const VAR=8,KIND={poor:['ledge','cave','claim'],middle:['ledge','towerhouse'],rich:['towerhouse']};
 const NAME={poor:'a raider\'s house',middle:'an apprentice\'s or a lieutenant\'s house',rich:'Cracked Davo\'s tower'};
 function regHouse(wealth,seedBase){const L=GEMOD.LOT[wealth];
  ASSET({key:'yu_ge_'+wealth,name:'Glass-Eaters: '+NAME[wealth],family:'glass-eaters',types:['dwelling-single'],districts:[],
   wealth:wealth==='poor'?[0,.3]:wealth==='rich'?[.6,1]:[.25,.65],w:L[0],d:L[1],h:wealth==='poor'?5:wealth==='middle'?8:9,variants:VAR,
   build:function(F){const v=F.variant|0,seed=KMODHOUSE.seedFor(seedBase,v,0),K=KIND[wealth];
    const H=GEMOD.house({wealth,seed,kind:K[v%K.length],id:'yu_ge_'+wealth+'#'+v}),ix=typeof YFF!=='undefined'&&YFF&&YFF.useInteriors;
    if(ix)F.hollow=true;yfmodDraw(F,H);if(ix)YFF.house(F,H);}});}
 regHouse('poor',592101);regHouse('middle',592201);regHouse('rich',592301);

 /* ---------------------------------------------------------------- helpers */
 const door=(F,x,z,nx,nz,w,h,c)=>F.door(x,z,nx,nz,w,h,c==null?col('timber',1):c,0,{});
 const strap=(F,x,z,w,h)=>{for(const f of[.2,.55,.85])F.box(x,h*f,z,w-.08,.08,.03,0,IRON,'iron');};
 const jar=(F,x,z,y,i)=>F.cyl(x,y||0,z,.22,.6,0,col('clay',i),'clay');
 /* the cracked-retort mark on a south face at (x, y, z) */
 const mark=(F,x,y,z)=>{F.box(x,y,z,.4,.4,.03,0,col('paintBlack',0),'paintbw');F.box(x+.3,y+.28,z,.3,.08,.03,.5,col('paintBlack',0),'paintbw');
  F.box(x,y+.05,z+.02,.04,.3,.02,.3,0xe8e0cc,'plaster');};
 function piece(key,name,w,d,h,types,build){ASSET({key,name:'Glass-Eaters: '+name,family:'glass-eaters',types,districts:[],wealth:[0,1],w,d,h,variants:1,
  build:function(F){build(F,592901+key.length*31);}});}

 /* gate: a basalt wall across a 14 m slot, a two-leaf gate under a plank walk, glass on the crest */
 piece('yu_ge_gatewall','the gate wall across the slot',14.4,3.6,5,['defence'],(F,s)=>{const H=3.6,gw=3.0,t=1.2;
  for(const sd of[-1,1])F.box(sd*(gw/2+(14.4-gw)/4),0,0,(14.4-gw)/2,H,t,0,col('basalt',s+sd),'basalt');
  F.box(0,2.7,0,gw,H-2.7,t,0,col('basalt',s),'basalt');
  for(const sd of[-1,1])door(F,sd*gw/4,t/2+.02,0,1,gw/2-.04,2.7,col('timber',s));strap(F,-gw/4,t/2+.06,gw/2,2.7);strap(F,gw/4,t/2+.06,gw/2,2.7);
  F.box(0,H,-.2,14.4,.12,1.6,0,col('plank',s),'plank');   /* the walk behind the crest */
  for(let x=-7;x<=7;x+=.45)F.box(x,H+.12,.45,.05,.18+.1*((x*10|0)%3===0),.12,x,CULLET[(x*10|0)&3],'glass');
  for(const sd of[-1,1]){F.box(sd*5.5,0,-1.4,.9,H,.9,0,col('basalt',s+2),'basalt');}   /* the stair piers the walk rests on */
  mark(F,-gw/2-1,1.6,t/2+.02);});

 /* fence: a small rubble booth by the gate, a counter under a felt awning, a pair of scales and the goods on a shelf */
 piece('yu_ge_booth','the fence\'s booth',4.8,5.4,3.6,['shop'],(F,s)=>{const W=3.6,D=3.0,H=2.6,z0=-.6;
  F.box(0,0,z0,W,H,D,0,col('basalt',s),'basalt');F.box(0,H,z0,W+.2,.25,D+.2,0,col('lane',s),'adobe');
  F.window(.6,1.35,z0+D/2+.02,0,1,1.6,.9,{});F.box(.6,.9,z0+D/2+.35,2.0,.08,.6,0,col('plank',s),'plank');   /* the counter under the hatch */
  F.box(.6,2.2,z0+D/2+.9,2.4,.05,1.8,0,col('felt',s),'felt');for(const sd of[-1,1])F.box(.6+sd*1.1,0,z0+D/2+1.7,.08,2.2,.08,0,col('timber',s),'timber');
  door(F,-1.2,z0+D/2+.02,0,1,.9,1.8,col('timber',s+1));strap(F,-1.2,z0+D/2+.05,.9,1.8);
  F.box(.6,.98,z0+D/2+.35,.04,.5,.04,0,IRON,'iron');F.box(.6,1.46,z0+D/2+.35,.6,.03,.03,0,IRON,'iron');   /* the scales */
  for(const sd of[-1,1])F.cyl(.6+sd*.3,1.12,z0+D/2+.35,.1,.02,0,col('metal',0),'metal');
  mark(F,-.2,1.9,z0+D/2+.02);});

 /* vault: an iron-strapped door cut into a basalt face, the face dressed round it, bars across a slot over it */
 piece('yu_ge_vault','the vault door in the rock',6,3.6,5,['store'],(F,s)=>{
  F.box(0,0,-.9,6,4.6,1.8,0,col('basalt',s),'basalt');F.box(0,0,.1,2.2,3.0,.2,0,col('basalt',s+1),'basalt');
  door(F,0,.22,0,1,1.1,2.1,col('timber',s));strap(F,0,.26,1.1,2.1);F.box(0,2.1,.25,1.5,.3,.12,0,IRON,'iron');
  F.window(0,2.65,.22,0,1,.6,.25,{});for(let i=-2;i<=2;i++)F.box(i*.12,2.5,.28,.03,.32,.03,0,IRON,'iron');
  mark(F,1.4,1.4,.22);});

 /* cages: four iron-barred cages on a basalt plinth under a plank roof, the shut doors chained */
 piece('yu_ge_cages','the captives\' cages',9.6,3.6,3.2,['prison'],(F,s)=>{const n=4,cw=2.1,cd=2.4,H=2.1,x0=-n*cw/2;
  F.box(0,0,0,n*cw+.4,.3,cd+.4,0,col('basalt',s),'basalt');
  for(let i=0;i<n;i++){const cx=x0+cw*(i+.5);
   for(let b=0;b<=8;b++){const x=cx-cw/2+.05+(cw-.1)*b/8;F.box(x,.3,cd/2,.04,H,.04,0,IRON,'iron');F.box(x,.3,-cd/2,.04,H,.04,0,IRON,'iron');}
   for(let b=0;b<=6;b++){const z=-cd/2+cd*b/6;F.box(cx-cw/2,.3,z,.04,H,.04,0,IRON,'iron');}
   F.box(cx,.3+H*.5,cd/2+.03,.5,.05,.05,0,IRON,'iron');F.box(cx,.3,0,cw-.2,.06,cd-.2,0,col('thatch',s+i),'thatch');}   /* the chain; straw on the floor */
  F.box(x0+n*cw+.05,.3,0,.04,H,cd,0,IRON,'iron');
  F.box(0,.3+H,0,n*cw+.6,.1,cd+.6,0,col('plank',s),'plank');});

 /* forge: the retort row, an open shed of posts and stolen tin over four furnaces, a glass retort on each, the flues through the roof */
 piece('yu_ge_retort','the retort row',12,5.4,5.2,['workshop'],(F,s)=>{const n=4,L=10.8,D=4.2,H=3.0;
  for(let i=0;i<=n;i++)for(const z of[-D/2,D/2])F.box(-L/2+L*i/n,0,z,.18,H,.18,0,col('timber',s+i),'timber');
  F.quad('rust',[-L/2-.3,H+.6,-D/2-.3],[L/2+.3,H+.6,-D/2-.3],[L/2+.3,H,D/2+.3],[-L/2-.3,H,D/2+.3],col('rust',s),[0,1,.2]);
  F.box(0,0,-D/2+.3,L,1.1,.5,0,col('basalt',s),'basalt');   /* the back wall the furnaces stand on */
  for(let i=0;i<n;i++){const x=-L/2+L*(i+.5)/n;
   F.lathe('adobe',x,-.6,[[.75,0],[.75,.8],[.55,1.15],[.22,1.3]],col('adobeDark',s+i),{seg:10,cap:true,capCol:col('adobeDark',s+i)});
   F.box(x,.15,.13,.46,.4,.05,0,col('rust',s+i),'rust');F.box(x,.58,.14,.62,.14,.05,0,SOOT,'adobe');   /* the fire-mouth's shut iron door, soot over it (no dark card) */
   F.cone(x,1.3,-.6,.32,.5,0,CULLET[i&3],'glass');F.beam(x,1.7,-.6,x+.9,1.3,.2,.06,.06,CULLET[(i+1)&3],'glass');   /* bulb and neck */
   F.cyl(x+.95,0,.25,.22,1.0,0,col('clay',s+i),'clay');   /* the receiver jar */
   F.cyl(x,1.3,-.6,.12,H+1.6-1.3,0,IRON,'iron');}});

 /* the kiln yard: two beehive kilns, a cullet heap, a dung stack, inside a low wall open on the front */
 piece('yu_ge_kiln','the kiln yard',9.6,7.2,4.2,['workshop'],(F,s)=>{
  for(const sd of[-1,1]){const x=sd*2.2;F.lathe('adobe',x,-.8,[[1.5,0],[1.45,1.2],[1.1,2.3],[.5,2.9],[.2,3.05]],col('adobeDark',s+sd),{seg:12,cap:true,capCol:col('adobeDark',s)});
   door(F,x,.68,0,1,.7,.9,col('plank',s+sd));F.box(x,.95,.72,.9,.12,.08,0,SOOT,'adobe');}
  F.cone(0,0,2.0,1.0,.6,0,CULLET[s&3],'glass');for(let i=0;i<4;i++)F.box(-.6+.4*i,.02,2.8,.14,.03,.1,i,CULLET[(s+i)&3],'glass');
  for(let y=0;y<4;y++)F.box(3.6,y*.22,2.2,.9-y*.12,.22,.6,0,col('dung',s+y),'adobe');
  const wt=.45,wh=1.0;F.box(0,0,-3.3,9.2,wh,wt,0,col('basalt',s),'basalt');for(const sd of[-1,1])F.box(sd*4.4,0,0,wt,wh,6.6,0,col('basalt',s+1),'basalt');});

 /* store: the naphtha magazine, a half-sunk bunker (hollow: its door opens into it) under a rock slab and earth, every container
    the store counts drawn inside at its true size (59i GEMOD.MAGAZINE.layout), and the cistern cut beside it under a plank lid */
 piece('yu_ge_magazine','the naphtha magazine and its cistern',14.4,9.6,3.4,['store'],(F,s)=>{const M=GEMOD.MAGAZINE,B=M.bunker,t=B.t,H=B.h,dr=B.door;
  const bas=col('basalt',s),cx=(B.x0+B.x1)/2,cz=(B.z0+B.z1)/2,W=B.x1-B.x0,D=B.z1-B.z0;
  F.box(cx,0,B.z0+t/2,W,H,t,0,bas,'basalt');F.box(B.x0+t/2,0,cz,t,H,D-2*t,0,bas,'basalt');F.box(B.x1-t/2,0,cz,t,H,D-2*t,0,bas,'basalt');
  const fl=dr.x-dr.w/2-B.x0,fr=B.x1-(dr.x+dr.w/2);   /* the front wall, split round the door */
  F.box(B.x0+fl/2,0,B.z1-t/2,fl,H,t,0,bas,'basalt');F.box(B.x1-fr/2,0,B.z1-t/2,fr,H,t,0,bas,'basalt');F.box(dr.x,dr.h,B.z1-t/2,dr.w,H-dr.h,t,0,bas,'basalt');
  F.box(cx,H,cz,W,.3,D,0,col('basalt',s+1),'basalt');F.box(cx,H+.3,cz-.2,W+.4,.5,D,0,col('turfDry',s),'turf');   /* the slab and the earth on it */
  F.box(cx,-.02,cz,W-2*t,.04,D-2*t,0,col('plank',s+2),'plank');   /* the floor boards */
  door(F,dr.x,B.z1+.02,0,1,dr.w,dr.h,col('timber',s));strap(F,dr.x,B.z1+.05,dr.w,dr.h);
  for(let i=0;i<3;i++)F.box(dr.x,0,B.z1+.35+i*.45,1.4,.12,.45,0,col('basalt',s+i),'basalt');
  F.box(-3.25,.72,-3.1,6.0,.05,1.0,0,col('plank',s+3),'plank');   /* the jar shelf (the upper tier stands on it) */
  for(const x of[-6.2,-.3])F.box(x,0,-3.1,.08,.72,.9,0,col('timber',s),'timber');
  for(const it of M.layout()){
   if(it.kind==='jar'){F.box(it.x,it.y-.1,it.z,.46,.1,.46,0,col('thatch',s),'thatch');   /* its straw */
   F.cyl(it.x,it.y,it.z,it.w/2,it.h,0,it.good==='kerosene'?col('adobeDark',s):col('clay',s),'clay');}
   else if(it.kind==='sack')F.box(it.x,it.y,it.z,it.w,it.h,it.d,0,it.good==='sulfur'?SULFUR[(it.y*10|0)%3]:col('cloth',1),'cloth');
   else if(it.kind==='cistern'){const C=M.cistern,ccx=(C.x0+C.x1)/2,ccz=(C.z0+C.z1)/2,CW=C.x1-C.x0,CD=C.z1-C.z0;
    for(const sd of[-1,1]){F.box(ccx,0,ccz+sd*(CD/2-.15),CW,C.curb,.3,0,bas,'basalt');F.box(ccx+sd*(CW/2-.15),0,ccz,.3,C.curb,CD-.6,0,bas,'basalt');}
    F.box(ccx,C.curb,ccz,CW-.1,.08,CD-.1,0,col('plank',s+4),'plank');F.box(ccx+.8,C.curb+.08,ccz+1.6,.7,.06,.7,0,col('timber',s),'timber');   /* the lid and its hatch, shut */
    F.cyl(ccx-CW/2+.4,C.curb,ccz-CD/2+.4,.08,1.0,0,IRON,'iron');}}   /* the pump's pipe */
  mark(F,dr.x+1.0,1.0,B.z1+.02);});

 /* the sulfur shed: an open shed, three yellow heaps in basalt bins, a sieve on its trestles */
 piece('yu_ge_sulfur','the sulfur shed',7.2,4.8,3.4,['store'],(F,s)=>{const L=6.6,D=4.2,H=2.4;
  for(const x of[-L/2,0,L/2])for(const z of[-D/2,D/2])F.box(x,0,z,.16,H,.16,0,col('timber',s),'timber');
  F.quad('turf',[-L/2-.2,H+.5,-D/2-.2],[L/2+.2,H+.5,-D/2-.2],[L/2+.2,H,D/2+.2],[-L/2-.2,H,D/2+.2],col('turfDry',s),[0,1,.2]);
  for(let i=0;i<3;i++){const x=-2.1+2.1*i;for(const sd of[-1,1])F.box(x+sd*.95,0,-.6,.2,.6,2.0,0,col('basalt',s+i),'basalt');
   F.cone(x,0,-.6,.8,.7-.1*i,0,SULFUR[i],'adobe');}
  for(const sd of[-1,1])F.box(sd*.6,0,1.4,.08,.8,.6,0,col('timber',s),'timber');F.box(0,.8,1.4,1.4,.05,.7,0,col('cloth',2),'cloth');});

 /* ---------------------------------------------------------------- the sub-camp's pieces (core/camp/outlaws/53 KCAMP.CULTURES.glass_eaters:
    the row's pending boxes are these defs' footprints, KCAMP.glassEaters.PIECES maps each key to its def) */
 /* a ridge tent along x: two slopes and two closed end flaps (no dark mouth: the door flap is down) */
 const ridge=(F,w,d,h,c,fam,s)=>{const x0=-w/2,x1=w/2,z0=-d/2,z1=d/2;
  F.quad(fam,[x0,0,z1],[x1,0,z1],[x1,h,0],[x0,h,0],c,[0,1,1]);F.quad(fam,[x1,0,z0],[x0,0,z0],[x0,h,0],[x1,h,0],c,[0,1,-1]);
  F.tri(fam,[x0,0,z0],[x0,0,z1],[x0,h,0],c,[-1,0,0]);F.tri(fam,[x1,0,z1],[x1,0,z0],[x1,h,0],c,[1,0,0]);
  F.beam(x0-.15,h,0,x1+.15,h,0,.08,.08,col('timber',s),'timber');for(const x of[x0,x1])F.box(x,0,0,.08,h,.08,0,col('timber',s),'timber');
  F.box(x1+.01,.02,0,.04,h*.75,d*.28,0,col('hide',s),'felt');};   /* the door flap, down */
 piece('yu_ge_camp_chief','sub-camp: the lieutenant\'s tent',5,4.5,2.8,['dwelling-single'],(F,s)=>{ridge(F,4.4,4.0,2.5,col('felt',s),'felt',s);
  F.box(2.35,0,1.8,.08,2.6,.08,0,col('timber',s),'timber');F.box(2.35,2.3,1.8,.22,.3,.22,0,0x6b5a44,'glass');   /* the smoked-glass lamp on its pole */
  F.box(-.3,.01,2.2,1.4,.02,.25,0,col('cloth',3),'cloth');mark(F,-1.2,.9,1.02);});
 piece('yu_ge_camp_tent','sub-camp: a sleeping tent',3.5,3,2.2,['dwelling-single'],(F,s)=>{ridge(F,3.1,2.6,2.0,col('hide',s),'felt',s);});
 piece('yu_ge_camp_leanto','sub-camp: a lean-to over bedrolls',3.2,2.4,1.8,['dwelling-single'],(F,s)=>{
  F.quad('felt',[-1.5,1.7,-1.1],[1.5,1.7,-1.1],[1.5,.3,1.1],[-1.5,.3,1.1],col('felt',s+1),[0,1,1]);
  for(const x of[-1.45,1.45])F.box(x,0,-1.1,.08,1.7,.08,0,col('timber',s),'timber');
  for(let i=0;i<3;i++)F.box(-.9+.9*i,0,-.3,.6,.12,1.6,0,col('cloth',i),'cloth');});
 piece('yu_ge_camp_cache','sub-camp: the loot cache under hides',3,3,1.6,['store'],(F,s)=>{
  for(let i=0;i<4;i++)F.box(-.6+.8*(i%2),.6*(i>>1)*0,-.4+.8*(i>>1),.7,.6,.7,0,col('plank',s+i),'plank');
  F.box(0,.6,0,1.4,.6,1.4,.2,col('plank',s+5),'plank');jar(F,1.0,1.0,0,s);jar(F,-1.0,1.0,0,s+1);
  F.box(0,1.2,0,2.4,.08,2.4,.1,col('hide',s),'felt');});
 piece('yu_ge_camp_still','sub-camp: the still cart',2.4,4.5,2.6,['workshop'],(F,s)=>{
  F.box(0,.7,0,1.8,.12,3.6,0,col('plank',s),'plank');for(const z of[-1.0,1.0])for(const x of[-1.0,1.0])F.cyl(x,.62,z,.6,.12,[0,0,Math.PI/2],col('timber',s),'timber');
  F.beam(0,.76,1.8,0,.4,2.2,.1,.1,col('timber',s),'timber');   /* the shaft */
  F.box(0,.82,-.8,.8,.6,.8,0,col('basalt',s),'basalt');F.box(0,.92,-.39,.4,.3,.03,0,col('rust',s),'rust');   /* the firebox, its iron door shut */
  F.cyl(0,1.42,-.8,.38,.6,0,0xa8683c,'metal');F.cone(0,2.02,-.8,.38,.3,0,0xa8683c,'metal');   /* the copper pot */
  F.beam(0,2.3,-.8,0,1.3,.5,.05,.05,0xa8683c,'metal');F.cyl(0,.82,.6,.25,.7,0,col('clay',s),'clay');   /* the arm, the receiver */
  for(let i=0;i<3;i++)jar(F,-.55+.55*i,1.4,.82,s+i);});
 piece('yu_ge_camp_cairn','sub-camp: the toll cairn',2,2,2.4,['shrine'],(F,s)=>{
  for(let i=0;i<4;i++)F.cyl(0,i*.25,0,.8-.17*i,.25,i*.6,col('basalt',s+i),'basalt');
  F.box(0,1.0,0,.08,1.3,.08,0,col('timber',s),'timber');F.cone(0,2.1,0,.2,.28,0,CULLET[s&3],'glass');});
 piece('yu_ge_camp_mounts','sub-camp: the mount line',12,6,1.6,['stable'],(F,s)=>{
  for(let i=0;i<5;i++)F.box(-5.6+2.8*i,0,0,.12,1.3,.12,0,col('timber',s+i),'timber');F.rod(-5.6,1.2,0,5.6,1.2,0,.02,col('cloth',2),'cloth');
  F.box(-4.5,0,2.2,1.6,.7,1.0,0,col('thatch',s),'thatch');F.box(3.8,0,2.4,2.4,.4,.5,0,col('plank',s),'plank');   /* hay, the trough */
  F.box(3.8,.38,2.4,2.2,.03,.3,0,0x5a6a6e,'glass');});   /* water in it */

 /* tribute: the cairn where the caravans leave the band's share, a pole with a cracked retort on it */
 piece('yu_ge_tribute','the tribute cairn',3,3,3.6,['shrine'],(F,s)=>{
  for(let i=0;i<5;i++){const r=1.1-.2*i;F.cyl(0,i*.32,0,r,.32,i*.6,col('basalt',s+i),'basalt');}
  F.box(0,1.6,0,.1,1.8,.1,0,col('timber',s),'timber');F.cone(0,3.2,0,.25,.35,0,CULLET[s&3],'glass');
  for(let i=0;i<6;i++){const a=i*1.05,r=.9;F.box(r*Math.sin(a),.1+.05*(i%2),r*Math.cos(a)+.3,.12,.04,.1,a,CULLET[(s+i)&3],'glass');}
  jar(F,.9,.9,0,s);});
})();
