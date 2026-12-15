/* ================================================================= LAKE PIRATES: the fixed pieces (LPPIECE)
   [G data]: plain records in, plain primitives out (NBHULK.P); no three.js, no DOM. PLAN-LAKE-REAVERS.md step L2 and
   PLAN-BARGEWRECKERS.md step D2: every piece a cove's slot is filled with (core/camp/53, KCAMP.pirateCove), drawn in its
   own frame: the origin at its centre on the ground, +z toward the water, y up; the water's surface at LPPIECE.WL.
     LPPIECE.piece(key, o) -> {key, name, w, d, afloat, prims, beds?, captives?, hulls?, containers?, hazard?}
       o.seed, o.stage ('shattered' burns what burns), o.goods [{good, kg, density}] (the store: as many containers as the
       kilograms fill, godot/krator/CARGO.md: no box of infinite holding), o.captives (the cages: a grated berth each),
       o.hulls [{id, kind, len, beam}] (the berths: a boat in each, LPPLAN.boat), o.masked (a face's piece is its own key)
     LPPIECE.KEYS, LPPIECE.CONTAINERS {good: {cap_kg, cap_m3, what}} (the containers the stores draw), LPPIECE.WL
   Every opening is a door, a shutter, a grating with a lamp behind it or an open-sided frame: no black voids. */
const LPPIECE=(function(){
 'use strict';
 const NB=typeof NBHULK!=='undefined'?NBHULK:require('../../north-basin/src/40-nb-hulk-record.js');
 const LP=typeof LPPLAN!=='undefined'?LPPLAN:require('./88q-hl-lp-plan.js');
 const P=NB.P,PI=Math.PI,WL=.06,CHAR='#2e2824';
 const u=(seed,name,salt)=>NB.u(seed>>>0,name,salt||0);
 /* the containers (cap_kg, cap_m3; a cask of 200 l, a sack, a crate of ingots, a tar barrel) */
 const CONTAINERS={
  water:{cap_kg:200,cap_m3:.2,what:'cask',dia:.62,h:.9},grain:{cap_kg:50,cap_m3:.08,what:'sack',w:.5,h:.35,d:.8},
  bronze:{cap_kg:250,cap_m3:.06,what:'ingot crate',w:.7,h:.35,d:.5},tar:{cap_kg:150,cap_m3:.16,what:'tar barrel',dia:.55,h:.8},
  fish:{cap_kg:60,cap_m3:.1,what:'salt-fish tub',dia:.6,h:.55},salt:{cap_kg:50,cap_m3:.04,what:'salt sack',w:.45,h:.3,d:.7}
 };
 /* lay n containers of a good in a block from (x0, z0), cols across x, tiers high; returns the prims and the count */
 function lay(out,good,n,x0,z0,cols,tiers){const C=CONTAINERS[good],sx=(C.dia||C.w)+.08,sz=(C.dia||C.d)+.08;
  for(let i=0;i<n;i++){const t=Math.floor(i/(cols*2)),r=i%(cols*2),x=x0+(r%cols)*sx,z=z0+Math.floor(r/cols)*sz,y=(t%tiers)*C.h,zz=z+Math.floor(t/tiers)*sz*2.1;
   if(C.dia)out.push(P.cyl(good==='tar'?'tar':good==='fish'?'hl:wood':'hl:wood',x,y,zz,C.dia,C.h,0,{c:good==='water'?'#6a5038':good==='tar'?'#2a2420':'#7a6248'}));
   else out.push(P.box(good==='bronze'?'hl:wood':'felt',x,y,zz,C.w,C.h,C.d,0,{c:good==='bronze'?'#5a4632':'#c8b890'}));}
 }
 const need=(goods,g)=>{const e=(goods||[]).find(q=>q.good===g);if(!e)return 0;const C=CONTAINERS[g];
  const cap=Math.min(C.cap_kg,e.density?C.cap_m3*e.density:Infinity);return Math.ceil(e.kg/cap-1e-9);};
 /* walls of dry-stone (the gap owed: a dry-stone set, PROMPTS-NEEDED; basalt rubble stands in) */
 const dry=(x,y,z,w,h,d,ry)=>P.box('basalt',x,y,z,w,h,d,ry||0,{c:'#8c877e'});
 const water=(out,w,d,x,z)=>out.push(P.box('water',x||0,0,z||0,w,WL,d,0));

 const PIECES={
  /* ---- the Lake Reavers */
  lr_naust:{name:'Naust: a boat-shed up the strand, dry-stone walls, turf roof, the boat below and a sleeping loft',w:7,d:20,beds:6,
   draw(o,out,R){const hull=(o.hulls||[])[0];
    for(const s of[-1,1])out.push(dry(s*3.1,0,0,.8,2.4,18));
    out.push(dry(0,0,-8.6,7,2.4,.8));
    for(const s of[-1,1])out.push(P.box('turf',s*1.85,2.2,0,4.2,.3,19,0,{rx:0,c:o.burned?CHAR:null}));
    if(!o.burned){for(const s of[-1,1])out.push(P.box('turf',s*1.6,2.3,0,3.6,.3,19.2,PI/2,{rx:s*.42}));
     out.push(P.box('hl:wood',0,2.4,-4,6,.12,9,0,{c:'#6a5038'}));   /* the loft floor over the back half */
     for(const s of[-1,1])out.push(P.box('hl:wood',s*1.4,0,8.95,1.6,2.1,.08,s*.9,{c:'#5a4632'}));}   /* two plank doors, swung open */
    if(hull)out.push(...LP.boat(hull.kind,{x:0,y:.5,z:1,ry:PI/2},{burned:o.burned}));
    for(const s of[-1,1])for(const z of[-5,0,5])out.push(P.box('hl:wood',s*.9,0,z+1,.3,.5,1.0,0,{c:'#5a4632'}));   /* the boat's trestles */
    R.hulls=hull?[hull.id]:[];}},
  lr_tenthshed:{name:'The oar-tenth shed: a naust of goods in their own containers',w:9,d:12,
   draw(o,out,R){for(const s of[-1,1])out.push(dry(s*4.1,0,0,.8,2.6,11));out.push(dry(0,0,-5.6,9,2.6,.8));
    if(!o.burned){out.push(P.box('turf',0,2.6,0,9.4,.35,11.6,0),P.box('hl:wood',-1.6,0,5.45,2.0,2.2,.08,0,{c:'#5a4632'}),P.box('hl:wood',1.6,0,5.45,2.0,2.2,.08,0,{c:'#5a4632'}),
     P.box('bronze',0,0,5.5,4.2,.06,.3,0));}
    R.containers=[];let x0=-3.4,z0=-4.6;
    for(const g of(o.goods||[]).map(q=>q.good)){const n=need(o.goods,g);if(!n||!CONTAINERS[g])continue;const C=CONTAINERS[g];
     const cols=6,tiers=2;lay(out,g,n,x0,z0,cols,tiers);R.containers.push({good:g,cap_kg:C.cap_kg,cap_m3:C.cap_m3,n});
     z0+=((C.dia||C.d)+.08)*Math.ceil(n/(cols*tiers))*1.05+.3;if(z0>4){z0=-4.6;x0+=0;}}}},
  lr_hostagehulk:{name:'The hostage hulk: an old barge hull moored off, a grated berth for each captive, a lamp behind every grating',w:8,d:26,afloat:true,
   draw(o,out,R){water(out,14,32);const n=Math.max(2,o.captives||2);
    out.push(P.vault('salvage',0,WL+1.2,0,20,2.4,6.4,PI/2,{rx:PI,c:'#5e5a54'}),P.box('salvage',0,WL+1.15,0,6.2,.12,21,0,{c:'#4a4640'}));
    for(const s of[-1,1])out.push(P.hip('salvage',0,WL-1.0,s*10.3,6,2.2,2.6,0,{rx:s*PI/2,c:'#5e5a54'}));
    const per=Math.ceil(n/2);for(let i=0;i<per;i++)for(const s of[-1,1]){if(i*2+(s>0)>=n)continue;const z=-8+i*(16/Math.max(1,per-1||1)),x=s*1.6;
     out.push(P.box('hl:wood',x,WL+1.27,z,2.4,1.3,1.6,0,{c:'#4a3a2c'}),P.box('salvage',x,WL+2.57,z,2.5,.06,1.7,0,{c:'#2e2e30'}));
     for(let k=0;k<4;k++)out.push(P.box('salvage',x+s*1.22,WL+1.35+k*.3,z,.04,.04,1.4,0,{c:'#2a2a2c'}));
     out.push(P.box('orange',x+s*1.0,WL+1.5,z,.12,.2,.12,0,{c:'#f0b040'}));}   /* the lamp behind each grating */
    for(const z of[-12,12])out.push(P.cyl('poplar',0,0,z,.3,WL+2.4,0),P.box('rope',0,WL+1.9,z*.95,.06,.06,1.2,0));
    R.captives=n;}},
  lr_wardbooth:{name:'The ward booth: where barges show their ward-disc or pay the oar-tenth',w:5,d:4,
   draw(o,out){out.push(dry(0,0,-1.6,4.4,1.1,.6));for(const [x,z] of[[-2,-1.6],[2,-1.6],[-2,1.5],[2,1.5]])out.push(P.box('poplar',x,0,z,.16,2.5,.16,0));
    out.push(P.box('reed',0,2.5,0,4.8,.18,3.8,0,{rx:.08}),P.box('hl:wood',0,0,1.1,3.6,1.0,.6,0,{c:'#6a5038'}),P.box('bronze',0,1.0,1.1,3.6,.04,.62,0));
    for(let i=0;i<4;i++)out.push(P.cyl('bronze',-1.2+i*.8,1.9,1.55,.22,.03,0,{rx:PI/2}));
    out.push(P.box('poplar',0,2.0,1.55,4.1,.05,.05,0));}},   /* the bar the discs hang from, post to front post */
  lr_discfoundry:{name:'The disc foundry: casting the season\'s ward-discs in bronze (hazard: bronze fume)',w:8,d:7,hazard:{kind:'fume',gap:25},
   draw(o,out){for(const [x,z] of[[-3.6,-3],[3.6,-3],[-3.6,3],[3.6,3]])out.push(P.box('poplar',x,0,z,.2,3.0,.2,0,{c:o.burned?CHAR:null}));
    if(!o.burned)out.push(P.box('turf',0,3.0,0,8,.3,7,0,{rx:.06}));
    out.push(dry(-1.5,0,-1.5,2.2,1.6,2.2),P.box('basalt',-1.5,1.6,-1.5,.7,2.6,.7,0,{c:'#5a5650'}),P.box('orange',-1.5,1.0,-.38,.6,.4,.05,0,{c:'#ff8a30'}));
    out.push(P.box('felt',.6,0,-1.6,1.6,.7,.9,0,{c:'#5a4632'}),P.box('hl:wood',1.9,.7,-1.6,1.2,.1,.2,0));   /* the bellows */
    for(let i=0;i<6;i++)out.push(P.box('soda',-2+i*.8,0,1.8,.6,.25,.6,0,{c:'#c8bfa8'}),P.cyl('bronze',-2+i*.8,.25,1.8,.36,.03,0));}},
  lr_mastlook:{name:'The mast lookout: the lighter\'s old mast on a stone footing, a crow\'s nest',w:4,d:4,
   draw(o,out){out.push(dry(0,0,0,3,1,3),P.cyl('poplar',0,1,0,.4,13,0),...NB.part('crowsNest',{at:{x:0,y:12,z:0,ry:0}}).filter(p=>p.k!=='hullCut'&&p.k!=='hullCap'&&p.k!=='jali'&&p.k!=='windCatcher'),
    P.box('rope',.25,1,0,.06,11,.06,0),P.box('oilskin',.8,13.2,0,1.4,.8,.03,0,{c:'#9c9c92'}));}},
  lr_landing:{name:'The landing: a dry-stone stair down into the water and the slipway beside it',w:10,d:12,
   draw(o,out){water(out,10,4,0,4);for(let i=0;i<6;i++)out.push(dry(-2.5,0,-4+i*1.4,4,Math.max(.2,1.4-i*.25),1.4));
    for(let i=0;i<10;i++)out.push(P.box('hl:wood',2.6,0,-5+i*1.1,3.2,.14,.2,0,{c:'#6a5038'}));
    out.push(P.box('basalt',2.6,0,0,3.6,.1,10.4,0,{c:'#8a857c'}));
    for(const z of[3,5])out.push(P.cyl('poplar',-4.8,0,z,.3,1.6,0));}},
  lr_wardpost:{name:'A ward-post on its skerry: the season\'s discs, and a skin of fresh water for any castaway',w:8,d:8,afloat:true,
   draw(o,out){water(out,12,12);out.push(P.hip('basalt',0,WL-.2,0,7,1.6,6,.4,{c:'#6c6862'}),P.cyl('poplar',0,1.2,0,.3,4.2,0));
    for(let i=0;i<5;i++)out.push(P.cyl('bronze',.18,2.2+i*.42,0,.26,.03,PI/2,{rx:PI/2}));
    out.push(P.box('felt',-.3,2.2,0,.35,.5,.25,0,{c:'#8a6a48'}),P.box('rope',-.3,2.7,0,.04,.4,.04,0));}},
  lr_seasonstone:{name:'The season stone: each youth\'s seasons cut on the lake face',w:3,d:3,
   draw(o,out){out.push(P.box('basalt',0,0,0,1.0,2.6,.7,.2,{c:'#7a766e'}));for(let i=0;i<9;i++)out.push(P.box('soda',-.3+(i%3)*.3,.6+Math.floor(i/3)*.5,.37,.18,.05,.03,.2,{c:'#e6e0d0'}));}},
  lr_steelyard:{name:'The steelyard: the bronze beam the oar-tenth is weighed on',w:5,d:4,
   draw(o,out){for(const s of[-1,1])out.push(P.box('poplar',s*1.2,0,0,.2,3.4,.2,0,{rx:s*.15}));out.push(P.box('poplar',0,3.2,0,2.8,.2,.2,0),
    P.box('bronze',.4,2.6,0,3.6,.1,.1,0),P.box('rope',-1.2,1.7,0,.04,.9,.04,0),P.box('hl:wood',-1.2,1.3,0,.9,.4,.9,0,{c:'#6a5038'}),P.cyl('bronze',1.9,2.2,0,.3,.35,0));}},
  lr_drowningstone:{name:'The drowning stone: a ring-stone at the water\'s edge, an oath-breaker\'s end',w:3,d:3,
   draw(o,out){out.push(P.box('basalt',0,0,0,1.2,.8,1.2,.3,{c:'#5a5650'}),P.cyl('bronze',0,.8,0,.5,.06,0),P.box('rope',.4,.4,.6,.08,.08,1.4,0));}},
  lr_sodapans:{name:'The soda pans: lake water dried to soda, sold by the sack (hazard: lye)',w:12,d:9,hazard:{kind:'lye',gap:12},
   draw(o,out){for(let i=0;i<3;i++)for(let j=0;j<2;j++){const x=-4+i*4,z=-2+j*4;out.push(dry(x,0,z-1.6,3.6,.3,.3),dry(x,0,z+1.6,3.6,.3,.3),dry(x-1.65,0,z,.3,.3,3),dry(x+1.65,0,z,.3,.3,3),
    P.box('soda',x,0,z,3.1,.12,2.9,0,{c:'#ece8dc'}));}}},
  lr_mooring:{name:'The lighter\'s mooring: stone piles and a gangway',w:10,d:28,afloat:true,
   draw(o,out,R){water(out,12,30);const hull=(o.hulls||[])[0];for(const z of[-11,-4,4,11])out.push(P.cyl('basalt',4.5,0,z,.8,WL+1.4,0,{c:'#6c6862'}));
    if(hull)out.push(...LP.boat(hull.kind,{x:0,y:WL,z:0,ry:PI/2},{burned:o.burned}));R.hulls=hull?[hull.id]:[];}},

  /* ---- the Bargewreckers */
  bw_jetty:{name:'The jetty: plank on posts, the fishing hamlet\'s landing',w:4,d:16,
   draw(o,out){water(out,6,10,0,4);for(let i=0;i<6;i++)for(const s of[-1,1])out.push(P.cyl('poplar',s*1.3,0,-6+i*2.6,.2,1.1,0));
    out.push(P.box('hl:wood',0,1.0,0,3,.1,15.6,0,{c:'#7a6248'}));}},
  bw_reedberth:{name:'The reed berths: the uškas sunk in the reeds by day, a pole marking each',w:14,d:12,
   draw(o,out,R){water(out,14,12);const hs=o.hulls||[];R.hulls=[];
    for(let i=0;i<8;i++)out.push(P.box('reed',-6+i*1.7,0,-4.5+(i%2)*.6,1.6,1.8,.5,0,{c:'#b8a070'}));
    hs.forEach((h,i)=>{const x=-4.5+i*3.2;out.push(...LP.boat(h.kind,{x,y:WL,z:1,ry:PI/2},{sunk:!o.unmasked&&h.kind==='bw_uska',burned:o.burned}),P.cyl('poplar',x,0,6.5,.12,1.6,0));R.hulls.push(h.id);});}},
  bw_sinkpen:{name:'The sink-pen: a wicker pen in the shallows, a stilt hut over it with a barred door and a lamp',w:8,d:8,afloat:true,
   draw(o,out,R){water(out,10,10);pen(out,true);R.captives=o.captives||2;}},
  bw_fishpen:{name:'A fish pen: a wicker pen in the shallows, keep-nets and a stilt hut',w:8,d:8,afloat:true,
   draw(o,out){water(out,10,10);pen(out,false);}},
  bw_breakyard:{name:'The breaking yard: where wrecked barges are broken for plank and iron, a capstan',w:14,d:10,
   draw(o,out){for(let i=0;i<4;i++)out.push(P.box('hl:wood',-4,i*.3,-2,6,.28,1.4,0,{c:'#6a5038'}));
    out.push(P.box('salvage',3,0,-2,3,.6,1.6,.2,{c:'#6a6660'}),P.cyl('hl:wood',2,0,2.5,1.0,1.0,0,{c:'#5a4632'}),P.box('hl:wood',2,.9,2.5,4,.12,.12,.4,{c:'#5a4632'}),
     P.box('rope',-1,.1,3,4,.06,.06,0));
    for(const [x,z] of[[-6.8,-4.8],[6.8,-4.8],[-6.8,4.8],[6.8,4.8]])out.push(P.box('poplar',x,0,z,.2,1.6,.2,0));
    for(const s of[-1,1])out.push(P.box('wattle',s*6.8,0,0,.1,1.1,9.4,0),P.box('wattle',0,0,s*4.8,13.4,1.1,.1,0));}},
  bw_smokehouse:{name:'A fish smokehouse: plank walls, a turf roof, racks of fish inside',w:5,d:4,
   draw(o,out){smoke(out,o,false);}},
  bw_smokeforge:{name:'The smokehouse forge: under the fish racks, a forge for hooks, grapnels and boarding axes (hazard: fire)',w:5,d:4,hazard:{kind:'fire',gap:18},
   draw(o,out){smoke(out,o,true);}},
  bw_cellar_face:{name:'A root cellar mound',w:3.4,d:3.4,draw(o,out){LP.HID.bw_cellarmound({x:0,z:-1.3,ry:0},null,out);}},
  bw_cellarvault:{name:'The strong cellar: a root-cellar mound with an iron-bound door; barge silver under the turnips',w:3.4,d:3.4,
   draw(o,out){LP.HID.bw_cellarvault({x:0,z:-1.3,ry:0},null,out);}},
  bw_chapelbell:{name:'A chapel bell on its post',w:2,d:2,draw(o,out){LP.HID.bw_chapelbell({x:0,z:0,ry:0},null,out);}},
  bw_belfry:{name:'The watch belfry: a bell that calls the boats out, a platform to see the barges from',w:2.4,d:2.4,draw(o,out){LP.HID.bw_belfry({x:0,z:-.3,ry:0},null,out);}},
  bw_tells:{name:'The tells: rag-tied poles in the reeds that tell a barge\'s pilot the wrong channel',w:10,d:6,afloat:true,
   draw(o,out){water(out,12,8);for(let i=0;i<5;i++){const x=-4+i*2,z=(i%2)*1.4-.7;out.push(P.cyl('poplar',x,0,z,.14,3.2,0),P.box('felt',x+.2,2.7,z,.35,.25,.03,0,{c:i%2?'#c84a2a':'#e8e0c8'}));}}},
  bw_thingring:{name:'The Drowned Thing\'s ring: nine posts on a sandbar where the Lake-Speaker sits',w:12,d:12,
   draw(o,out){out.push(P.cyl('soda',0,0,0,11,.2,0,{c:'#c8bc98'}));for(let i=0;i<9;i++){const a=i*2*PI/9;out.push(P.cyl('poplar',Math.cos(a)*4.4,.2,Math.sin(a)*4.4,.3,1.8,0,{c:'#5a4a3a'}));}
    out.push(P.box('basalt',0,.2,-3.4,1.6,.6,.8,0,{c:'#6c6862'}));}},
  bw_saltshed:{name:'The salt-fish shed: the hamlet\'s store in its own tubs, casks and sacks',w:9,d:10,
   draw(o,out,R){for(const s of[-1,1])out.push(P.box('hl:wood',s*4.1,0,0,.2,2.4,9.4,0,{c:'#6a5038'}));out.push(P.box('hl:wood',0,0,-4.6,8.4,2.4,.2,0,{c:'#6a5038'}));
    if(!o.burned)out.push(P.hip('reed',0,2.4,0,9.4,1.8,10.4,0),P.box('hl:wood',0,0,4.75,2.0,2.1,.08,0,{c:'#5a4632'}));
    for(const s of[-1,1])out.push(P.box('hl:wood',s*2.6,0,4.75,3.0,2.4,.2,0,{c:'#6a5038'}));
    R.containers=[];let z0=-4.0;
    for(const g of(o.goods||[]).map(q=>q.good)){const n=need(o.goods,g);if(!n||!CONTAINERS[g])continue;const C=CONTAINERS[g];lay(out,g,n,-3.5,z0,7,2);
     R.containers.push({good:g,cap_kg:C.cap_kg,cap_m3:C.cap_m3,n});z0+=((C.dia||C.d)+.08)*Math.ceil(n/14)*2.1+.2;}}},
  bw_armsloft:{name:'The arms loft: boarding axes, grapnels and crossbows',w:4,d:3,draw(o,out){LP.HID.bw_armsloft({x:0,z:0,ry:0},null,out);}},
  bw_netloft:{name:'A net loft',w:4,d:3,draw(o,out){LP.HID.bw_netloft({x:0,z:0,ry:0},null,out);}},

  /* ---- the skiff posts (LPCOVE.post on core/camp's KCAMP.outlawCamp): a band of 8-16 behind a shingle spit */
  lr_posttent:{name:'The post-steersman\'s tent: a Free Clan felt tent, ward-discs strung over its plank door',w:5.6,d:5.6,
   draw(o,out){felt(out,o,5.2,1.7,true);}},
  lr_felttent:{name:'A Free Clan felt tent: felt over a lattice, a plank door, a crown ring for the smoke',w:3.6,d:3.6,
   draw(o,out){felt(out,o,3.4,1.5,false);}},
  lr_postcache:{name:'The post\'s cache: water, grain and tar under an oilskin, in their own casks and sacks',w:3,d:3,
   draw(o,out,R){cache(o,out,R,'#8c8670');}},
  lr_skiffberth:{name:'The post\'s skiff: a lye-boat drawn up on the shingle by its mooring post',w:6,d:18,afloat:true,
   draw(o,out,R){water(out,8,20,0,1);const hull=(o.hulls||[])[0];
    for(const z of[-8,8])out.push(P.cyl('poplar',-3.2,0,z,.3,1.6,0),P.box('rope',-2.2,1.2,z,2,.05,.05,0));   /* the mooring line made fast to its post */
    if(hull)out.push(...LP.boat(hull.kind,{x:0,y:WL,z:0,ry:PI/2},{burned:o.burned}));R.hulls=hull?[hull.id]:[];}},
  lr_postlook:{name:'A spit lookout: a dry-stone seat on the shingle, an oilskin screen toward the lake',w:3,d:3,
   draw(o,out){out.push(dry(0,0,0,2.2,.7,1.6),P.cyl('poplar',-.9,0,.7,.14,2.2,0),P.cyl('poplar',.9,0,.7,.14,2.2,0),
    P.box('oilskin',0,.7,.72,1.9,1.2,.04,0,{c:'#9a947c'}));}},
  bw_posthut:{name:'The post-holder\'s reed hut: a fisher\'s hut to the shore, a net rack before its woven door',w:5,d:6,
   draw(o,out){reedhut(out,o,4.4,5.2,2.8);for(const x of[-1.8,1.8])out.push(P.cyl('poplar',x,0,3.6,.12,1.8,0));
    out.push(P.box('net',0,.3,3.6,3.4,1.4,.04,0,{c:'#a8a08a'}));}},
  bw_reedhut:{name:'A reed hut: a reed-cutter\'s A-frame, wattle gables, a woven reed door',w:3.6,d:4,
   draw(o,out){reedhut(out,o,3.2,3.6,2.3);}},
  bw_postcache:{name:'The post\'s cache: water, grain and salt fish under bundled reed, in their own casks, sacks and tubs',w:3,d:3,
   draw(o,out,R){cache(o,out,R,'#b8a070');}},
  bw_postlook:{name:'A fowler\'s blind on the spit: a reed screen on poles, a stool behind it',w:3,d:3,
   draw(o,out){for(const x of[-1.1,1.1])out.push(P.cyl('poplar',x,0,.6,.12,1.8,0));
    out.push(P.box('reed',0,0,.6,2.4,1.5,.12,0,{c:'#b8a070'}),P.box('hl:wood',0,0,-.4,.5,.45,.5,0,{c:'#6a5038'}));}}
 };
 /* a felt tent: a felt drum on a lattice, a felt dome, a crown ring; a plank door in a frame (painted, shut: no void) */
 function felt(out,o,dia,wall,chief){const r=dia/2;
  out.push(P.cyl('felt',0,0,0,dia,wall,0,{c:o.burned?CHAR:'#f0e8d6'}));
  if(!o.burned)out.push(P.dome('felt',0,wall,0,dia+.1,dia*.3,{c:'#e4dcc8'}),P.cyl('hl:wood',0,wall+dia*.3-.06,0,.7,.12,0,{c:'#6a5038'}));
  out.push(P.box('hl:wood',0,0,r-.02,.9,1.5,.1,0,{c:'#8a5a3a'}),P.box('hl:wood',0,1.5,r,1.1,.12,.14,0,{c:'#5a4632'}));
  for(const s of[-1,1])out.push(P.box('hl:wood',s*.5,0,r,.1,1.5,.14,0,{c:'#5a4632'}));
  out.push(P.cyl('rope',0,wall*.55,0,dia+.04,.08,0,{c:'#8a7a5a'}));   /* the girth band */
  if(chief)for(let i=0;i<5;i++)out.push(P.cyl('bronze',-.6+i*.3,1.75,r+.1,.18,.025,0,{rx:PI/2}));}
 /* an A-frame reed hut: two reed slopes, wattle gables, a woven reed door in the front gable (shut: no void) */
 function reedhut(out,o,w,d,h){const half=w/2,ang=Math.atan2(h,half),len=Math.hypot(h,half);
  if(!o.burned)for(const s of[-1,1])out.push(P.box('reed',s*half/2,h/2,0,d+.3,.22,len+.2,PI/2,{rx:s*ang,c:'#ecdcae'}));   /* a slope: its length across x, tilted down outward */
  for(const s of[-1,1])out.push(P.hip('wattle',0,0,s*(d/2-.05),w-.2,h-.1,.1,0,{c:o.burned?CHAR:'#8a7a58'}));
  out.push(P.box('reed',0,0,d/2+.02,.9,1.5,.1,0,{c:'#9a8458'}),P.box('poplar',0,1.5,d/2+.04,1.1,.1,.1,0));}
 /* a cache: the goods in their own containers (as many as the kilograms fill), a cover over them */
 function cache(o,out,R,c){R.containers=[];let x0=-1.1,z0=-1.0;
  for(const g of(o.goods||[]).map(q=>q.good)){const n=need(o.goods,g);if(!n||!CONTAINERS[g])continue;const C=CONTAINERS[g];
   lay(out,g,n,x0,z0,3,2);R.containers.push({good:g,cap_kg:C.cap_kg,cap_m3:C.cap_m3,n});z0+=((C.dia||C.d)+.08)*Math.ceil(n/6)*2.1+.1;}
  if(!o.burned)out.push(P.hip('oilskin',0,1.9,-.1,2.9,.5,2.9,0,{c}));
  for(const [x,z] of[[-1.4,-1.4],[1.4,-1.4],[-1.4,1.3],[1.4,1.3]])out.push(P.cyl('poplar',x,0,z,.1,1.9,0));}
 function pen(out,bars){for(let i=0;i<12;i++){const a=i*2*PI/12;out.push(P.box('wattle',Math.cos(a)*3,0,Math.sin(a)*3,1.6,1.3,.1,-a+PI/2));}
  for(const [x,z] of[[-1,-1],[1,-1],[-1,1],[1,1]])out.push(P.cyl('poplar',x+2,0,z-2.4,.18,3.2,0));
  out.push(P.box('hl:wood',2,2.0,-2.4,2.6,.1,2.6,0,{c:'#6a5038'}),P.box('hl:wood',2,2.1,-2.4,2.4,1.6,2.4,0,{c:'#6a5038'}),P.hip('reed',2,3.7,-2.4,3,.9,3,0),
   P.box('hl:wood',2,2.1,-1.18,.8,1.4,.06,0,{c:'#5a4632',leaf:0}));
  if(bars){for(let k=0;k<3;k++)out.push(P.box('salvage',1.75+k*.25,2.15,-1.13,.04,1.3,.04,0,{c:'#2a2a2c'}));out.push(P.box('orange',2.6,2.6,-1.17,.12,.2,.05,0,{c:'#f0b040'}));}
  else for(let k=0;k<3;k++)out.push(P.box('net',-1+k*1.2,0,1,1.0,1.0,1.0,0,{c:'#a8a08a'}));}
 function smoke(out,o,forge){out.push(P.box('hl:wood',0,0,0,4.4,2.2,3.4,0,{c:o.burned?CHAR:'#5a4632'}));
  if(!o.burned)out.push(P.box('turf',0,2.2,0,4.8,.3,3.8,0,{rx:.08}));
  out.push(P.box('hl:wood',0,0,1.73,.9,1.9,.06,0,{c:'#4a3a2c'}),P.box('basalt',1.6,0,-1.2,.7,3.4,.7,0,{c:'#5a5650'}));
  for(let i=0;i<3;i++)out.push(P.box('hl:wood',-1.5+i*.8,.8,1.78,.5,.12,.05,0,{c:'#c8a060'}));   /* fish on the rack outside */
  if(forge){out.push(P.box('basalt',-1.2,0,-1.4,1.0,.9,.8,0,{c:'#4a4640'}),P.box('orange',-1.2,.9,-1.4,.5,.06,.4,0,{c:'#ff8a30'}),P.box('salvage',.4,0,1.95,.5,.7,.3,0,{c:'#3a3a3c'}));}}

 function piece(key,o){
  o=o||{};const D=PIECES[key];if(!D)throw new Error('LPPIECE: no piece '+key);
  const out=[],R={key,name:D.name,w:D.w,d:D.d,afloat:!!D.afloat,beds:D.beds||0,hazard:D.hazard||null};
  D.draw(Object.assign({burned:o.stage==='shattered'},o),out,R);
  for(const p of out){p.x=Math.round(p.x*1000)/1000;p.z=Math.round(p.z*1000)/1000;}
  /* the footprint: the def's, grown to what was drawn (each primitive's turned box) */
  let x0=-D.w/2,x1=D.w/2,z0=-D.d/2,z1=D.d/2;
  for(const p of out){const c=Math.abs(Math.cos(p.ry||0)),sn=Math.abs(Math.sin(p.ry||0)),hx=(c*p.w+sn*p.d)/2,hz=(sn*p.w+c*p.d)/2;
   x0=Math.min(x0,p.x-hx);x1=Math.max(x1,p.x+hx);z0=Math.min(z0,p.z-hz);z1=Math.max(z1,p.z+hz);}
  R.foot={x0,x1,z0,z1};R.w=Math.round((x1-x0)*100)/100;R.d=Math.round((z1-z0)*100)/100;
  R.prims=out;R.tris=NB.tris(out);R.leaves=out.filter(p=>p.leaf);
  return R;
 }
 return{piece,KEYS:Object.keys(PIECES),PIECES,CONTAINERS,WL,need};
})();
if(typeof module!=='undefined')module.exports=LPPIECE;
