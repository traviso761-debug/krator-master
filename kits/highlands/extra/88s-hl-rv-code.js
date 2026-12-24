/* ================================================================= RED-CHALK REIVERS: the code's pieces and the camp (88s, RVCODE)
   [G data]: plain records in, plain primitives out (NBHULK.P, as 88q); no three.js, no DOM. kits/highlands/PLAN-REIVERS.md
   sections 6 and 8. The reiver code made into things, and the company's camp gear, each a piece laid out in its own frame
   (centred on the origin, +z toward the spine or road, y up), with its footprint:
     toll      the toll gate: a chain boom across the road between two dry-stone cairn-towers, a tally hut, a bronze steelyard
               on a gallows weighing a bale (the 10% is weighed, not grabbed)
     arrears   the arrears wall: a dressed face of the gorge's rock chalked with tallies in rows of ten, a ladder against it
               (o.tallies: the arrears count, the sim's ledger; washed clean when bought back)
     disc      the disc post: a pair of gateposts studded with every member's bronze disc, crest down (righted when bought back)
     duel      the duel ring: a cobbled ring in a kerb of set stones, a red-chalk line, the witnesses' bench
     yield     the yield cairn: a cairn with hooks for "one skein" and a rack for "one blade"
     foundry   the field foundry: a clay cupola, a casting pit with moulds, the bellows, an anvil under a lean-to
     gun       the gun emplacement: a dry-stone breastwork with an embrasure, the bronze gun on its carriage, the limber
     bell      the muster bell: a bronze bell hung in a tripod of poles
     booth     the fence's booth: an awning stall with a counter, bale scales and a strongbox (the Silkhead factor)
     barmkin   the barmkin: a dry-stone enclosure with a gate gap and a mule picket (o.w, o.d)
     tent      a company tent in the brokn dress (kits/tents' freeclans felt, valance stripped, the fir upside down, a red-chalk
               smear on the shut flap, silk loot patches); o.struck lays it folded on a mule's load
     lookout   a lookout cairn: chalk-marked, with a horn on a peg
     kitchen   the field kitchen: a fire ring, a tripod and pot, a bench
     picket    a picket line between two posts (o.len)
     store     the store: barrels, sacks, bales, crates and chests, each a container drawn full size, as many as the goods fill
               (o.goods [{good, kg}] and RVCODE.CONTAINERS: the CARGO rule, min(cap_kg, cap_m3 x density))
     vault     the rock-cut store: a cave mouth in a rock face, a plank door, the silver in strongboxes (o.kg)
   RVCODE.piece(kind, seed, o) -> {kind, prims, lot:{w, d}, tris, leaves, counts?}   RVCODE.KINDS, RVCODE.CONTAINERS,
   RVCODE.fill(goods, density) -> [{good, kg, container, n, cap}] (n containers of each good, full size) */
const RVCODE=(function(){
 'use strict';
 const NB=typeof NBHULK!=='undefined'?NBHULK:require('../../north-basin/src/40-nb-hulk-record.js');
 const P=NB.P,PI=Math.PI;
 const CHALK='#a83a2c',IRON='#2f2c29',TIMBER='#4a3a2a',STONE='#8c8780',FELT='#d8d0b8',GREEN='#3a5a3a',OX='#8a2a2a';
 const SILK=['#d8c27a','#8a2a3a','#e8e0c8','#3a5a7a','#6a3a6a'];
 const u=(seed,name,i)=>NB.u(seed,name,i==null?0:i);
 /* a cairn: stacked drums narrowing upward */
 function cairn(out,x,z,r,h,c){const n=Math.max(2,Math.round(h/.6));for(let i=0;i<n;i++){const f=1-i/n*.55;out.push(P.cyl('basalt',x,i*h/n,z,2*r*f,h/n,0,{c:c||STONE}));}}

 /* the containers: a full unit's limits (cap_kg, cap_m3) and its size; each good's container (godot/krator/CARGO.md) */
 const CONTAINERS={
  barrel:{cap_kg:180,cap_m3:.19,w:.62,h:.9,k:'cyl',m:'hl:wood',c:'#6a4a2e'},
  sack:{cap_kg:50,cap_m3:.07,w:.55,h:.35,d:.4,k:'box',m:'felt',c:'#b8a47a'},
  bale:{cap_kg:60,cap_m3:.24,w:.7,h:.55,d:.6,k:'box',m:'felt',c:null},
  crate:{cap_kg:80,cap_m3:.05,w:.5,h:.4,d:.4,k:'box',m:'hl:wood',c:'#7a5a3a'},
  chest:{cap_kg:40,cap_m3:.12,w:.8,h:.5,d:.45,k:'box',m:'hl:wood',c:'#5a3a24'},
  strongbox:{cap_kg:30,cap_m3:.02,w:.45,h:.3,d:.32,k:'box',m:'salvage',c:IRON}
 };
 const HOLDER={water:'barrel',grain:'sack',salt:'sack',silk:'bale',brocade:'chest',lodestone:'crate',silver:'strongbox'};
 const DENSITY={water:1000,grain:750,salt:1200,silk:250,brocade:400,lodestone:5000,silver:2600};
 function fill(goods,density){
  return goods.map(g=>{const k=HOLDER[g.good]||'crate',C=CONTAINERS[k],d=(density&&density[g.good])||g.density||DENSITY[g.good]||1000;
   const cap=Math.min(C.cap_kg,C.cap_m3*d),n=g.kg>0?Math.ceil(g.kg/cap-1e-9):0;return{good:g.good,kg:g.kg,container:k,n,cap};});
 }
 function unit(out,k,x,y,z,ry,good,i){const C=CONTAINERS[k],c=C.c||SILK[i%SILK.length];
  if(C.k==='cyl')out.push(P.cyl(C.m,x,y,z,C.w,C.h,ry,{c}));
  else out.push(P.box(C.m,x,y,z,C.w,C.h,C.d,ry,{c}));
  if(good==='silk')out.push(P.box('plaster',x,y+C.h,z,C.w+.02,.02,.12,ry,{c:CHALK}));   /* tolled: a chalk stripe */
 }

 const PIECES={
  toll(seed,o){const out=[],W=o.road==null?8:o.road;
   for(const s of[-1,1]){cairn(out,s*(W/2+1.3),0,1.2,4.2);out.push(P.box('plaster',s*(W/2+1.3),2.4,.83,.5,.12,.02,0,{c:CHALK}));}   /* on the cairn's face: its course at 2.4 m is r 1.2 x 0.686 */
   /* the boom: a juniper pole on a pivot post, its butt weighted with stones, chained to the far cairn */
   out.push(P.box('poplar',-W/2-.1,0,0,.3,1.4,.3,0),P.box('poplar',.6,1.3,0,W+2.4,.22,.22,0,{c:'#6a5038'}));
   out.push(P.box('basalt',-W/2-1.1,1.0,0,.8,.6,.6,0,{c:STONE}));
   for(let i=0;i<6;i++)out.push(P.box('salvage',W/2+.2+i*.12,1.32-.05*Math.sin(i/5*PI),0,.12,.05,.05,0,{c:IRON}));
   for(let i=0;i<W;i+=1.2)out.push(P.box('plaster',-W/2+.6+i,1.52,0,.5,.01,.23,0,{c:i%2.4<1.2?CHALK:'#e8e0d0'}));
   /* the tally hut by the near cairn, its door toward the road */
   const hx=-W/2-4.6,hz=-3.4;out.push(P.box('basalt',hx,0,hz,3.0,2.3,2.6,0,{c:STONE}),P.hip('turf',hx,2.3,hz,3.6,1.0,3.2,0));
   out.push(P.box('hl:wood',hx+1.0,0,hz+1.31,.9,1.85,.06,0,{c:'#5a4632'}),P.box('plaster',hx-.6,1.3,hz+1.31,.5,.3,.02,0,{c:CHALK}));
   /* the steelyard: a gallows of poles, a bronze beam, a bale on the hook and its counterpoise */
   const sx=W/2+4.0,sz=-2.4;
   for(const s of[-1,1])out.push(P.box('poplar',sx+s*1.1,0,sz,.18,3.2,.18,0));
   out.push(P.box('poplar',sx,3.1,sz,2.6,.18,.18,0),P.box('salvage',sx,2.5,sz,.04,.6,.04,0,{c:IRON}));
   out.push(P.box('brass',sx+.2,2.42,sz,1.8,.08,.08,0),P.cyl('brass',sx+.95,1.9,sz,.22,.32,0));
   out.push(P.box('salvage',sx-.5,1.8,sz,.04,.62,.04,0,{c:IRON}),P.box('felt',sx-.5,1.15,sz,.7,.62,.55,0,{c:SILK[0]}),P.box('plaster',sx-.5,1.77,sz,.72,.02,.12,0,{c:CHALK}));
   return{out,w:W+14,d:9};},
  arrears(seed,o){const out=[],n=Math.max(0,o.tallies==null?60:o.tallies|0),W=12,H=6;
   out.push(P.box('basalt',0,0,-.9,W+2,H+1.5,1.6,0,{c:'#6a655e'}),P.box('basalt',0,.3,-.05,W,H,.12,0,{c:'#a39d92'}));   /* the dressed face */
   if(!o.washed){const per=Math.floor((W-1)/.11/1.15);let i=0,row=0;
    while(i<n&&row<Math.floor((H-.8)/.45)){const y=.8+row*.45;
     for(let k=0;k<per&&i<n;k++,i++){const x=-W/2+.5+k*.11+Math.floor(k/10)*.14;out.push(P.box('plaster',x,y,.02,.035,.32,.02,0,{c:CHALK}));
      if(k%10===9)out.push(P.box('plaster',x-.5,y+.14,.03,1.04,.035,.02,0,{c:CHALK}));}
     row++;}}
   else out.push(P.box('plaster',0,.8,.03,W-1,H-1.2,.01,0,{c:'#b8a89a'}));   /* washed: a pale smear where the tallies were */
   out.push(P.box('poplar',W/2-1.2,0,.9,.07,4.6,.07,0,{rx:-.2}),P.box('poplar',W/2-.7,0,.9,.07,4.6,.07,0,{rx:-.2}));
   for(let y=.4;y<4.3;y+=.35)out.push(P.box('poplar',W/2-.95,y,.9-y*.2,.55,.04,.05,0));
   return{out,w:W+3,d:4,counts:{tallies:o.washed?0:n}};},
  disc(seed,o){const out=[],n=Math.max(2,o.members==null?40:o.members|0),right=!!o.upright;
   for(const s of[-1,1]){const x=s*1.6;out.push(P.box('hl:wood',x,0,0,.45,3.4,.45,0,{c:'#5a4632'}),P.box('basalt',x,0,0,.9,.4,.9,0,{c:STONE}));}
   out.push(P.box('hl:wood',0,3.2,0,4.0,.3,.35,0,{c:'#4a3a2a'}));
   const per=Math.ceil(n/2);
   for(let i=0;i<n;i++){const s=i<per?-1:1,k=i<per?i:i-per,rows=Math.ceil(per/2),col=k%2,row=Math.floor(k/2),x=s*1.6+(col?.11:-.11),y=.7+row*(2.4/Math.max(1,rows));
    out.push(P.cyl('brass',x,y,.24,.18,.03,0,{rx:PI/2}),P.box('dark',x,right?y+.06:y-.06,.27,.03,.03,.01,0,{c:'#3a2a1a'}));}
   return{out,w:5,d:2,counts:{discs:n,upright:right}};},
  duel(seed,o){const out=[],R=5;
   out.push(P.cyl('basalt',0,0,0,2*R,.06,0,{c:'#9a958c'}));
   for(let i=0;i<28;i++){const a=i/28*2*PI;out.push(P.box('basalt',Math.sin(a)*(R+.25),0,Math.cos(a)*(R+.25),.7,.35,.4,a,{c:'#7a766f'}));}
   for(let i=0;i<36;i++){const a=i/36*2*PI;out.push(P.box('plaster',Math.sin(a)*(R-.4),.06,Math.cos(a)*(R-.4),.82,.01,.06,a,{c:CHALK}));}
   out.push(P.box('hl:wood',0,0,-R-1.6,4.4,.45,.45,0,{c:'#5a4632'}),P.box('hl:wood',0,0,R+1.6,4.4,.45,.45,0,{c:'#5a4632'}));
   return{out,w:2*R+2,d:2*R+4.2};},
  yield(seed,o){const out=[];cairn(out,0,0,.9,2.2);out.push(P.box('plaster',0,1.2,.75,.3,.3,.02,0,{c:CHALK}));
   out.push(P.box('poplar',-1.9,0,0,.16,2.2,.16,0),P.box('poplar',-1.9,2.0,0,1.4,.1,.1,0));
   for(let i=0;i<4;i++)out.push(P.box('felt',-2.4+i*.33,1.2,0,.14,.7,.14,0,{c:SILK[(i+seed)%SILK.length]}));   /* the skeins */
   out.push(P.box('hl:wood',1.9,0,0,1.4,1.1,.4,0,{c:'#5a4632'}));
   for(let i=0;i<4;i++)out.push(P.box('salvage',1.4+i*.32,.5,.22,.05,.95,.02,0,{c:'#8a8a8a'}));   /* the blades */
   return{out,w:5.4,d:2.4};},
  foundry(seed,o){const out=[];
   out.push(P.cyl('adobe',-1.6,0,0,1.5,2.4,0,{c:'#a07a58'}),P.cyl('adobe',-1.6,2.4,0,.6,1.6,0,{c:'#8a6a4a'}),P.box('orange',-1.6,.4,.72,.3,.3,.06,0));
   out.push(P.box('felt',-.4,0,.3,.9,.6,.6,0,{c:'#5a4030'}));   /* the bellows */
   out.push(P.box('basalt',.9,0,1.0,2.2,.25,1.6,0,{c:'#5a5048'}),P.box('dung',.9,.25,1.0,1.8,.02,1.2,0,{c:'#2a2420'}));   /* the casting pit's rim and sand */
   for(let i=0;i<3;i++)out.push(P.box('adobe',.3+i*.6,.27,1.0,.4,.12,.25,0,{c:'#8a6a4a'}));
   /* the anvil under a lean-to of poles and tarp */
   for(const [x,z] of[[1.8,-1.4],[3.8,-1.4],[1.8,.2],[3.8,.2]])out.push(P.box('poplar',x,0,z,.14,z<0?2.6:2.0,.14,0));
   out.push(P.box('tarp',2.8,2.3,-.6,2.6,.04,2.0,0,{rx:.29,c:'#4a4436'}));
   out.push(P.box('hl:logs',2.8,0,-.6,.5,.6,.5,0),P.box('salvage',2.8,.6,-.6,.6,.25,.22,0,{c:IRON}));
   return{out,w:7,d:4.4};},
  gun(seed,o){const out=[];
   for(const s of[-1,1])out.push(P.box('basalt',s*2.1,0,1.2,2.6,1.3,1.2,0,{c:STONE}));
   out.push(P.box('basalt',0,0,1.2,1.6,.6,1.2,0,{c:STONE}));
   out.push(P.box('hl:wood',0,.4,-.3,.7,.3,1.8,0,{c:'#5a4632'}));
   for(const s of[-1,1])out.push(P.cyl('hl:wood',s*.45,.55,-.3,1.1,.1,PI/2,{rx:PI/2,c:'#4a3a2a'}));
   out.push(P.cyl('brass',0,.95,-.9,.3,1.9,0,{rx:PI/2}));   /* the bronze barrel, pointing down the gorge */
   out.push(P.box('hl:wood',0,.35,-2.7,1.0,.6,1.0,0,{c:'#5a4632'}));   /* the limber */
   for(const s of[-1,1])out.push(P.cyl('hl:wood',s*.6,.5,-2.7,1.0,.1,PI/2,{rx:PI/2,c:'#4a3a2a'}));
   return{out,w:7.6,d:5.4};},
  bell(seed,o){const out=[],h=3.0;
   for(let i=0;i<3;i++){const a=i/3*2*PI;out.push(P.box('poplar',Math.sin(a)*.9,0,Math.cos(a)*.9,.12,h+.2,.12,a,{rx:-.29}));}
   out.push(P.cyl('brass',0,h-1.1,0,.55,.5,0),P.cyl('brass',0,h-.65,0,.35,.25,0),P.box('salvage',0,h-.4,0,.04,.4,.04,0,{c:IRON}));
   return{out,w:2.6,d:2.6};},
  booth(seed,o){const out=[];
   for(const [x,z] of[[-1.6,-1.2],[1.6,-1.2],[-1.6,1.2],[1.6,1.2]])out.push(P.box('poplar',x,0,z,.12,z<0?2.6:2.2,.12,0));
   out.push(P.box('tarp',0,2.42,0,3.6,.04,2.8,0,{rx:-.16,c:'#7a3a2a'}));
   out.push(P.box('hl:wood',0,0,.8,3.0,.95,.6,0,{c:'#6a5038'}),P.box('brass',-.8,.95,.8,.5,.06,.3,0),P.box('salvage',.9,0,-.6,.6,.45,.45,0,{c:IRON}));
   for(let i=0;i<3;i++)out.push(P.box('felt',-1.1+i*.75,0,-.8,.6,.5,.55,0,{c:SILK[(i+2)%SILK.length]}));
   return{out,w:4.2,d:3.4};},
  barmkin(seed,o){const out=[],W=o.w==null?18:o.w,D=o.d==null?12:o.d,h=1.8,t=.7,gate=3.2;
   const wall=(x,z,w,d)=>out.push(P.box('basalt',x,0,z,w,h,d,0,{c:STONE}));
   wall(0,-D/2+t/2,W,t);wall(-W/2+t/2,0,t,D-2*t);wall(W/2-t/2,0,t,D-2*t);
   const g=(W-gate)/2;wall(-W/2+g/2,D/2-t/2,g,t);wall(W/2-g/2,D/2-t/2,g,t);
   for(const s of[-1,1])out.push(P.box('basalt',s*(gate/2+.25),0,D/2-t/2,.6,2.4,.9,0,{c:'#7a766f'}));
   out.push(P.box('poplar',0,0,-D/2+2.2,.16,1.4,.16,0),P.box('poplar',0,1.3,-D/2+2.2,W-3,.06,.06,0));
   for(const s of[-1,1])out.push(P.box('poplar',s*(W/2-1.5),0,-D/2+2.2,.16,1.4,.16,0));
   out.push(P.box('hl:wood',W/2-2.4,0,D/2-2.4,1.6,.5,.5,0,{c:'#5a4632'}));   /* the trough */
   return{out,w:W,d:D,counts:{mounts:o.mounts==null?0:o.mounts}};},
  tent(seed,o){const out=[],L=o.len==null?4.2:o.len,S=3.2,H=2.2,ang=Math.atan(H/(S/2)),sl=Math.hypot(S/2,H);
   if(o.struck){out.push(P.box('felt',0,0,0,1.6,.5,.9,0,{c:FELT}),P.box('poplar',0,.5,0,2.6,.1,.1,0));return{out,w:2.8,d:1.2};}
   for(const s of[-1,1])out.push(P.box('felt',0,H/2-.04,s*S/4,L,.06,sl,0,{rx:s*ang,c:FELT}),P.box('felt',0,.02,s*(S/2-.02),L,.16,.05,0,{c:GREEN}));
   /* the ends, shut; the front flap with its red-chalk smear and a silk patch */
   for(const s of[-1,1])out.push(P.hip('felt',s*(L/2-.02),0,0,.05,H,S,0,{c:FELT}));
   out.push(P.box('plaster',L/2+.03,.9,.2,.02,.5,.18,0,{c:CHALK}),P.box('felt',L/2+.03,.5,-.6,.02,.4,.4,0,{c:SILK[seed%SILK.length]}));
   for(const s of[-1,1])out.push(P.box('poplar',s*(L/2+.05),0,0,.07,H+.35,.07,0));
   out.push(P.box('poplar',0,H,0,L+.3,.06,.06,0));
   /* the fir upside down on the gable */
   out.push(P.hip('hl:wood',L/2+.06,1.75,0,.04,.32,.3,0,{rx:PI,c:GREEN}));
   for(const s of[-1,1])for(const e of[-1,1])out.push(P.box('poplar',e*(L/2+.5),0,s*(S/2+.4),.05,.3,.05,0));
   return{out,w:L+1.4,d:S+1.2};},
  lookout(seed,o){const out=[];cairn(out,0,0,.8,1.6);out.push(P.box('plaster',0,1.0,.66,.4,.12,.02,0,{c:CHALK}));
   out.push(P.box('poplar',.9,0,0,.1,1.5,.1,0),P.cyl('brass',.9,1.3,.12,.12,.4,0,{rx:1.2}));
   return{out,w:2.6,d:2.0};},
  kitchen(seed,o){const out=[];
   for(let i=0;i<10;i++){const a=i/10*2*PI;out.push(P.box('basalt',Math.sin(a)*.8,0,Math.cos(a)*.8,.35,.25,.3,a,{c:'#5a5048'}));}
   out.push(P.box('dung',0,0,0,1.0,.08,1.0,0,{c:'#2a2420'}),P.box('orange',0,.08,0,.4,.25,.4,0));
   for(let i=0;i<3;i++){const a=i/3*2*PI;out.push(P.box('poplar',Math.sin(a)*.7,0,Math.cos(a)*.7,.06,1.7,.06,a,{rx:-.4}));}
   out.push(P.cyl('salvage',0,.55,0,.5,.4,0,{c:IRON}),P.box('hl:wood',0,0,1.9,2.4,.45,.4,0,{c:'#5a4632'}));
   return{out,w:3.2,d:4.4};},
  picket(seed,o){const out=[],L=o.len==null?10:o.len;
   for(const s of[-1,1])out.push(P.box('poplar',s*L/2,0,0,.16,1.4,.16,0));out.push(P.box('poplar',0,1.25,0,L,.04,.04,0));
   return{out,w:L+1,d:3};},
  store(seed,o){const out=[],F=fill(o.goods||[],o.density),W=o.w==null?10:o.w;let x=-W/2+.4,z=-1.2,row=0,counts={};
   /* each good in its own rank, each unit full size; a rank runs along x and wraps */
   for(const f of F){counts[f.good]={n:f.n,container:f.container,cap:Math.round(f.cap),kg:Math.round(f.kg)};
    const C=CONTAINERS[f.container],step=C.w+.08,stack=f.container==='sack'||f.container==='bale'||f.container==='crate'?2:1;
    for(let i=0;i<f.n;i++){const lvl=i%stack,j=Math.floor(i/stack);
     if(lvl===0&&x+step>W/2){x=-W/2+.4;z+=(C.d||C.w)+.25;row++;}
     unit(out,f.container,x+C.w/2,lvl*C.h,z,0,f.good,i);if(lvl===stack-1||i===f.n-1)x+=step;}
    x+=.4;}
   /* the board floor the goods stand on, kept off the wet ground (it stays when the store is looted bare) */
   const D=Math.max(3,z+3.6);out.unshift(P.box('hl:wood',0,0,-1.2+(D-3)/2-.4,W-.2,.08,D-1.2,0,{c:'#6a5238'}));
   return{out,w:W,d:D,counts};},
  vault(seed,o){const out=[],W=7;
   out.push(P.box('basalt',0,0,-1.6,W+2,4.4,3.2,0,{c:'#6a655e'}),P.box('basalt',-W/2+.4,0,.1,1.2,3.6,.6,0,{c:'#6a655e'}),P.box('basalt',W/2-.4,0,.1,1.2,3.6,.6,0,{c:'#6a655e'}));
   out.push(P.box('hl:wood',0,0,.12,1.3,2.1,.08,0,{c:'#4a3a2a'}),P.box('salvage',0,1.0,.18,1.3,.06,.04,0,{c:IRON}),P.box('salvage',0,1.6,.18,1.3,.06,.04,0,{c:IRON}));
   out.push(P.box('plaster',.95,1.4,.01,.3,.3,.02,0,{c:CHALK}));   /* chalked on the rock face by the door (the face is z 0) */
   const F=fill([{good:'silver',kg:o.kg==null?150:o.kg}]),n=F[0].n;
   for(let i=0;i<n;i++)unit(out,'strongbox',-W/2+1.8+(i%6)*.52,.0+Math.floor(i/6)*.3,1.0,0,'silver',i);
   return{out,w:W+2,d:4.6,counts:{silver:{n,container:'strongbox',kg:o.kg==null?150:o.kg}}};}
 };
 const KINDS=Object.keys(PIECES);
 function piece(kind,seed,o){
  const f=PIECES[kind];if(!f)throw new Error('RVCODE: no piece '+kind);
  const r=f(seed>>>0,o||{});
  return{kind,prims:r.out,lot:{w:Math.round(r.w*100)/100,d:Math.round(r.d*100)/100},tris:NB.tris(r.out),counts:r.counts||null,
   leaves:r.out.filter(p=>p.leaf).length};
 }
 return{piece,KINDS,CONTAINERS,HOLDER,DENSITY,fill,CHALK};
})();
if(typeof module!=='undefined')module.exports=RVCODE;
