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

 /* store: the naphtha magazine, half sunk, a rock roof under earth, an iron door at the foot of a ramp, its jars in their straw */
 piece('yu_ge_magazine','the naphtha magazine',6.6,7.2,3,['store'],(F,s)=>{const W=5.4,D=4.8,H=1.6;
  F.box(0,0,-1,W,H,D,0,col('basalt',s),'basalt');F.box(0,H,-1,W+.4,.6,D+.4,0,col('turfDry',s),'turf');
  F.box(0,0,1.75,1.6,.9,.6,0,col('basalt',s+1),'basalt');   /* the parapet round the door's well */
  door(F,0,1.42+.02,0,1,1.0,1.5,col('timber',s));strap(F,0,1.48,1.0,1.5);
  for(let i=0;i<3;i++)F.box(0,0,2.3+i*.45,1.2,.12+i*-.03,.45,0,col('basalt',s+i),'basalt');
  for(let i=0;i<3;i++){F.box(-1.8+i*.7,0,2.6,.6,.12,.6,0,col('thatch',s+i),'thatch');jar(F,-1.8+i*.7,2.6,.12,s+i);}   /* the day's jars, out for the carts */
  mark(F,1.4,1.0,1.42);});

 /* the sulfur shed: an open shed, three yellow heaps in basalt bins, a sieve on its trestles */
 piece('yu_ge_sulfur','the sulfur shed',7.2,4.8,3.4,['store'],(F,s)=>{const L=6.6,D=4.2,H=2.4;
  for(const x of[-L/2,0,L/2])for(const z of[-D/2,D/2])F.box(x,0,z,.16,H,.16,0,col('timber',s),'timber');
  F.quad('turf',[-L/2-.2,H+.5,-D/2-.2],[L/2+.2,H+.5,-D/2-.2],[L/2+.2,H,D/2+.2],[-L/2-.2,H,D/2+.2],col('turfDry',s),[0,1,.2]);
  for(let i=0;i<3;i++){const x=-2.1+2.1*i;for(const sd of[-1,1])F.box(x+sd*.95,0,-.6,.2,.6,2.0,0,col('basalt',s+i),'basalt');
   F.cone(x,0,-.6,.8,.7-.1*i,0,SULFUR[i],'adobe');}
  for(const sd of[-1,1])F.box(sd*.6,0,1.4,.08,.8,.6,0,col('timber',s),'timber');F.box(0,.8,1.4,1.4,.05,.7,0,col('cloth',2),'cloth');});

 /* tribute: the cairn where the caravans leave the band's share, a pole with a cracked retort on it */
 piece('yu_ge_tribute','the tribute cairn',3,3,3.6,['shrine'],(F,s)=>{
  for(let i=0;i<5;i++){const r=1.1-.2*i;F.cyl(0,i*.32,0,r,.32,i*.6,col('basalt',s+i),'basalt');}
  F.box(0,1.6,0,.1,1.8,.1,0,col('timber',s),'timber');F.cone(0,3.2,0,.25,.35,0,CULLET[s&3],'glass');
  for(let i=0;i<6;i++){const a=i*1.05,r=.9;F.box(r*Math.sin(a),.1+.05*(i%2),r*Math.cos(a)+.3,.12,.04,.1,a,CULLET[(s+i)&3],'glass');}
  jar(F,.9,.9,0,s);});
})();
