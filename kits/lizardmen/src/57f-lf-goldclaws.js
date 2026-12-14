// prefix: lf
// ================================================================= THE GOLDCLAWS: BF-13's guerrilla camp (kits/lizardmen/PLAN-GOLDCLAWS.md)
// A Lizardman detachment sent from Komodo to take Xanadu's gold off the Gihon road (Travis, 2026-12-14). Their HQ fills the
// shared outlaw HQ's slots (core/camp/52-camp-outlaw-hq.js) with these pieces; cages, fence, tribute and mounts are absent
// (no captives, no trade, no toll, on foot), the larder, the cache and the carrying frames stand in their places. The camp
// is silent like every Lizardman camp: no fire anywhere (the mending bench is cold), no banners, drums or signals.
// Every opening has a leaf: the tents' cut doors get a hide flap (lfFlap), the gate a lacquered valve leaf (lzLeaf).
// Frame: origin on the ground at the piece's centre, +z its front.
/* a hide flap over a cone tent's triangular door (57-lc-camp.js lcSkin: radius R, height h, bulge b; the door dh high, dw
   wide at the foot), laid a hand proud of the skin and toggled shut with a bronze pin, so the door is never a black hole */
function lfFlap(R,h,dh,dw,b,o){o=o||{};const off=o.off==null?.05:o.off;
 psurf(o.mk||'hide',(u,v)=>{const y=dh*1.04*v,hw=dw*.56*(1-v),x=(u-.5)*2*hw,r=lcSkinR(R,h,y,b)+off;return [x,y,Math.sqrt(Math.max(.01,r*r-x*x))];},6,6,o.col||P('hideD'),{});
 const yp=dh*.45,rp=lcSkinR(R,h,yp,b)+off+.03;cyl('bronzeC',0,yp,rp,.035,.07,P('bronze'),8);}
/* the bronze gorget of the Recurrent Interdictor: a collar arc with a leiwen band of n teeth, ONE MISSING at the same place
   in every body (the flaw the same mind casts each time: PLAN-GOLDCLAWS.md 1.4) */
function lfGorget(r,n,gap){for(let i=0;i<n;i++){if(i===gap)continue;const a=-1.1+2.2*i/(n-1);
  WX(Math.sin(a)*r,0,Math.cos(a)*r,a,0,0,()=>{box('bronze',0,-.05,0,.09,.1,.04,P('bronze'));box('bronze',-.025,.02,.02,.04,.04,.02,P('verd'));});}
 tube('bronze',t=>{const a=-1.15+2.3*t;return [Math.sin(a)*(r+.01),-.07,Math.cos(a)*(r+.01)];},()=>[.018,.018],18,6,P('bronze'),{caps:true});}
/* a squared spiral of n points from the centre, each leg 1.25x the last, turned 105 degrees (the leiwen at camp scale) */
function lfSpiral(n,L0){const pts=[];let x=0,z=0,a=0,L=L0;for(let i=0;i<n;i++){x+=Math.sin(a)*L;z+=Math.cos(a)*L;pts.push([x,z]);a+=105*PI/180;L*=1.25;}
 /* centred on its bounding box */
 const xs=pts.map(p=>p[0]),zs=pts.map(p=>p[1]),cx=(Math.min(...xs)+Math.max(...xs))/2,cz=(Math.min(...zs)+Math.max(...zs))/2;return pts.map(p=>[p[0]-cx,p[1]-cz]);}
/* ---------------------------------------------------------------- beds: the lying-up coil */
defBuilding({key:'lf-coil',name:'Lying-up coil',seed:7431,caste:'all',cut:false,w:80,d:62,h:11,budget:700000,
 tags:{types:['dwelling-multi','military'],wealth:'poor',role:'dwelling'},
 note:"the Goldclaws' beds: nine tents on a squared spiral (each leg 1.25x the last, turned 105 degrees) winding in to a bare basking stone: seven Line warriors' hide tents and two Bulwarks' pole-and-shield tents, every door turned to the centre and hung with a hide flap; no fire, no banner",
 build(o){const pts=lfSpiral(9,10),cx=pts.reduce((s,p)=>s+p[0],0)/9,cz=pts.reduce((s,p)=>s+p[1],0)/9;
  box('basalt',cx,0,cz,2.2,.35,1.6,P('basaltD'));     /* the bare basking stone the coil winds in to */
  pts.forEach((p,i)=>{const x=p[0],z=p[1],ry=Math.atan2(cx-x,cz-z),key=i===4||i===8?'lc-shield':'lc-hide';
   place(key,x,z,ry,{y:.1});
   W(x,.1,z,ry,()=>{if(key==='lc-hide'){const dh=lzDoorH(4);lfFlap(3.2,4.6,dh,+(dh*LZ_DW).toFixed(2),-.07);}
    else{const dh=lzDoorH(6);lfFlap(4.6,7.2,dh,+(dh*LZ_DW).toFixed(2),.06);}});});
  door(0,0,28,0,4);}});
/* ---------------------------------------------------------------- boss: the Interdictor's seat */
defBuilding({key:'lf-seat',name:"Interdictor's seat",seed:7432,caste:5,cut:false,w:11,d:12,h:12,budget:90000,
 tags:{types:['dwelling-single','military'],wealth:'rich',role:'dwelling'},
 note:"the Recurrent Interdictor's tent (an Interpreters' tent, its door flapped) and before it, on a five-legged bone stand, the bronze gorget whose leiwen band lacks one tooth at the same place in every incarnation: when it is seen again, the Goldclaws are back",
 build(o){place('lc-seer',0,-1,0,{y:.05});
  W(0,.05,-1,0,()=>{const dh=lzDoorH(5);lfFlap(2.9,8,dh,+(dh*LZ_DW).toFixed(2),.14,{col:P('hideD')});});
  W(0,0,3.6,0,()=>{for(let i=0;i<5;i++){const a=i*TAU/5;beam('bones',[Math.sin(a)*.45,0,Math.cos(a)*.45],[Math.sin(a)*.1,1.35,Math.cos(a)*.1],.04,P('boneO'),true,6);}
   ring('bones',0,1.35,0,.14,.03,P('boneO'),0,0,0,10);W(0,1.62,0,PI,()=>lfGorget(.24,13,7));});
  door(0,0,4.6,0,2);}});
/* ---------------------------------------------------------------- vault: the laying floor */
defBuilding({key:'lf-weighfloor',name:'Laying floor',seed:7433,caste:'all',cut:false,w:12,d:12,h:6,budget:120000,
 tags:{types:['military','industry'],wealth:'middle',role:'store',job:'warehousing'},
 note:"where the Xanadui gold is laid out by weight before the season's Coil carry to the east reliquary: a squared spiral of fitted basalt slabs under a hide canopy on five bone posts, each train's lot in a bronze-bound reed tray (the gold, 19.3 t a cubic metre, fills a tray by weight long before its volume), an oracle bone pegged beside each lot with the train's weight scratched on it",
 build(o){box('earthR',0,0,0,10.4,.08,10.4,P('earthP'));
  const pts=lfSpiral(9,.95);
  let prev=pts[0];pts.forEach((p,i)=>{const x=p[0],z=p[1],dx=x-prev[0],dz=z-prev[1],L=Math.hypot(dx,dz),ry=Math.atan2(dx,dz);
   box('basalt',(x+prev[0])/2,.08,(z+prev[1])/2,.86,.1,Math.max(.86,L+.86),P(i%3?'basalt':'basaltD'),ry);prev=[x,z];
   if(Math.hypot(x,z)<4.2){W(x,.18,z,ry,()=>{box('reed',0,0,0,.62,.07,.42,P('reed'));ring('bronzeC',0,.07,0,.33,.012,P('bronze'),0,0,0,4);
     const n=1+(i%5);for(let k=0;k<n;k++)box('brass',-.18+(k%3)*.18,.07+Math.floor(k/3)*.05,-.06+(k%2)*.12,.15,.045,.07,jc(0xd2a744,.04));
     WX(.42,0,0,0,0,-.25,()=>{beam('bones',[0,0,0],[0,.5,0],.015,P('boneO'),true,5);box('bone',-.05,.42,0,.1,.16,.012,P('bone'));});});}});
  for(let i=0;i<5;i++){const a=(i+.5)*TAU/5;beam('bones',[Math.sin(a)*4.8,0,Math.cos(a)*4.8],[Math.sin(a)*4.6,3.5,Math.cos(a)*4.6],.09,P('boneO'),true,7);}
  psurf('hide',(u,v)=>{const a=u*TAU,r=4.9*(1-v);return [Math.sin(a)*r,3.3+1.5*Math.sin(v*PI/2),Math.cos(a)*r];},20,5,P('hide'),{flip:true});
  door(0,0,5.4,0,2.4);}});
/* ---------------------------------------------------------------- store: the granary baskets */
defBuilding({key:'lf-granary',name:'Basket granary',seed:7434,caste:3,cut:false,w:8,d:6,h:4,budget:50000,
 tags:{types:['military','farm'],wealth:'poor',role:'store',job:'warehousing'},
 note:"what Komodo sends up the Coil spur: grain, dried fish and dried meat in five tall reed baskets on three-legged bone stilts, each lidded with a lashed hide cap; the camp keeps no water store, its shelf has a stream",
 build(o){for(let i=0;i<5;i++){const x=-3+1.5*i,z=(i%2)*.7-.35;W(x,0,z,i*.7,()=>{
   for(let k=0;k<3;k++){const a=k*TAU/3;beam('bones',[Math.sin(a)*.62,0,Math.cos(a)*.62],[Math.sin(a)*.42,.9,Math.cos(a)*.42],.045,P('boneO'),true,5);}
   cyl('reed',0,.9,0,.6,1.5,P(i%2?'reed':'reedL'),14,.52);ring('rope',0,1.35,0,.58,.025,P('reedD'),0,0,0,14);
   cone('hide',0,2.38,0,.58,.42,P('hideP'),12);ring('rope',0,2.42,0,.56,.02,P('reedD'),0,0,0,14);});}
  door(0,0,2.4,0,2);}});
/* ---------------------------------------------------------------- forge: the cold mending bench */
defBuilding({key:'lf-mend',name:'Mending bench',seed:7435,caste:2,cut:false,w:7,d:6,h:4,budget:50000,
 tags:{types:['military','industry'],wealth:'middle',role:'workshop',job:'smithing'},
 note:"the Makers' bench: no hearth (the camp lights no fire), so nothing is cast here; bronze blades are re-hafted with sinew and lacquer, hide is stitched, bone is fitted; a basalt slab on stones, lacquer pots, sinew coils, a rack of ge blades, under a hide awning on three bone posts",
 build(o){box('basalt',0,0,-.6,.5,.5,.5,P('basaltD'));box('basalt',-1.3,0,-.6,.5,.5,.5,P('basaltD'));box('basalt',1.3,0,-.6,.5,.5,.5,P('basaltD'));
  box('basalt',0,.5,-.6,3.4,.16,.9,P('basalt'));
  for(let i=0;i<3;i++)cyl('lacq',-1.2+i*.5,.66,-.75,.11,.18,P(i===1?'oxblood':'lacq'),10);
  for(let i=0;i<3;i++)ring('rope',.4+i*.32,.7,-.5,.1,.03,P('hideP'),0,PI/2,0,10);
  box('bronze',1.1,.66,-.55,.5,.02,.12,P('bronze'),.3);
  W(0,0,-1.9,0,()=>{beam('bones',[-1.4,0,0],[-1.4,1.6,0],.05,P('boneO'),true,5);beam('bones',[1.4,0,0],[1.4,1.6,0],.05,P('boneO'),true,5);beam('bones',[-1.5,1.6,0],[1.5,1.6,0],.05,P('boneO'),true,5);
   for(let i=0;i<5;i++)W(-1.1+i*.55,1.55,0,0,()=>{beam('cane',[0,0,0],[0,-1.1,.05],.02,P('cane'),true,5);box('bronze',-.03,-1.4,.03,.06,.32,.012,P('bronze'));});});
  const posts=[[-2.6,1.4],[2.6,1.4],[0,-2.6]];posts.forEach(p=>beam('bones',[p[0],0,p[1]],[p[0]*.95,2.8,p[1]*.95],.07,P('boneO'),true,6));
  psurf('hide',(u,v)=>{const a=posts[0],b=posts[1],c=posts[2],x=lerp(lerp(a[0],b[0],u),c[0],v),z=lerp(lerp(a[1],b[1],u),c[1],v);return [x*.98,2.7+.25*Math.sin(u*PI)*Math.sin(v*PI)-.2*v,z*.98];},6,6,P('hideP'),{flip:true});
  door(0,0,2.2,0,2);}});
/* ---------------------------------------------------------------- lookouts: the canopy perch */
defBuilding({key:'lf-perch',name:'Canopy perch',seed:7436,caste:4,cut:false,w:6,d:6,h:11,budget:40000,
 tags:{types:['military'],wealth:'poor',role:'watch'},
 note:"a watcher's perch on a tripod of three hexapod leg-bones lashed at a collar 7 m up, a reed floor ringed by a low reed screen, a bone ladder; it watches the Gihon road and signals nothing: the band knows what the watcher sees",
 build(o){const H=7;for(let k=0;k<3;k++){const a=k*TAU/3;beam('bones',[Math.sin(a)*2,0,Math.cos(a)*2],[Math.sin(a)*.35,H+.3,Math.cos(a)*.35],.12,P('boneO'),true,7);}
  ring('rope',0,H-.3,0,.5,.05,P('reedD'),0,0,0,10);
  cyl('reed',0,H,0,1.45,.12,P('reedL'),16);cyl('reed',0,H+.12,0,1.45,.85,P('reed'),18,1.5,true);
  for(let i=0;i<9;i++){const y=.4+i*(H-.6)/9;beam('bones',[-.25,y,1.95-y*.23],[.25,y,1.95-y*.23],.03,P('bone'),true,5);}
  beam('bones',[-.28,0,2.05],[-.28,H,.35],.04,P('boneO'),true,5);beam('bones',[.28,0,2.05],[.28,H,.35],.04,P('boneO'),true,5);
  door(0,0,2.2,0,1);}});
/* ---------------------------------------------------------------- gate: the bone gate in the thorn screen */
defBuilding({key:'lf-gate',name:'Thorn gate',seed:7437,caste:6,cut:false,w:26,d:4,h:7,budget:90000,
 tags:{types:['military','infrastructure'],wealth:'poor',role:'gate'},
 note:"the way into the shelf: two runs of cane stakes woven with thorn either side of a triangular gate of three great bones, sized for a Bulwark, closed by a lacquered valve leaf that swings; no tower, no horn",
 build(o){const dh=lzDoorH(6),dw=+(dh*LZ_DW).toFixed(2);
  for(const s of [-1,1])for(let i=0;i<23;i++){const x=s*(dw/2+.9+i*.46),hh=2.2+.25*Math.sin(i*1.7);
   cyl('cane',x,0,(i%2)*.18,.05,hh,P('cane'),6);if(i%2)for(let k=0;k<3;k++){const y=.6+k*.6;beam('bones',[x,y,(i%2)*.18],[x+.12,y+.08,.45],.02,P('boneD'),true,4);}}
  for(const s of [-1,1])for(let k=0;k<3;k++)beam('reed',[s*(dw/2+.9),.5+k*.7,.08],[s*(dw/2+.9+22*.46),.5+k*.7,.08],.03,P('reedD'),true,4);
  beam('bones',[-dw/2-.25,0,0],[0,dh+.55,0],.16,P('boneO'),true,8);beam('bones',[dw/2+.25,0,0],[0,dh+.55,0],.16,P('boneO'),true,8);
  beam('bones',[-dw/2-.6,.05,0],[dw/2+.6,.05,0],.12,P('boneO'),true,7);
  lzLeaf(0,0,.02,0,dw,dh,{mk:'lacq'});lzThreshold(0,.3,0,dw);
  door(0,0,.3,0,dw);}});
/* ---------------------------------------------------------------- mounts, absent: the carrying frames */
defBuilding({key:'lf-haulrack',name:'Carrying-frame rack',seed:7438,caste:3,cut:false,w:9,d:3,h:3.2,budget:40000,
 tags:{types:['military'],wealth:'poor',role:'store'},
 note:"the Goldclaws go on foot: no pen and no picket line. The Drovers carry the bars away on bone-and-cane back frames, seven racked on a bone rail between two posts, hide straps hanging",
 build(o){for(const s of [-1,1])beam('bones',[s*3.8,0,0],[s*3.8,2.4,0],.09,P('boneO'),true,6);beam('bones',[-3.9,2.3,0],[3.9,2.3,0],.07,P('boneO'),true,6);
  for(let i=0;i<7;i++)W(-3+i,0,.05,0,()=>{beam('bones',[-.22,.25,0],[-.15,2.25,.04],.03,P('bone'),true,5);beam('bones',[.22,.25,0],[.15,2.25,.04],.03,P('bone'),true,5);
   for(let k=0;k<5;k++)beam('cane',[-.21+k*.005,.5+k*.35,.02],[.21-k*.005,.5+k*.35,.02],.018,P('cane'),true,4);
   for(const s of [-1,1])beam('hide',[s*.12,2.1,.05],[s*.15,1.1,.18],.025,P('hideD'),true,4);});
  door(0,0,1.2,0,2);}});
/* ---------------------------------------------------------------- cages, absent: the field larder */
defBuilding({key:'lf-larder',name:'Field larder',seed:7439,caste:3,cut:false,w:11,d:6,h:4.6,budget:80000,
 tags:{types:['industry'],wealth:'poor',role:'workshop',job:'tanning'},
 note:"they take no captives (LORE 6.20). The trains' donkeys and the dead of both sides are matter: three hide frames, a rail of carcasses on hooks sorted by part, a bin of bone for the bone hall's stock; drawn dried and brown, orderly, no splatter (DESIGN.md section 5)",
 build(o){box('earthR',0,0,0,10,.06,4.6,P('earthP'));
  for(let i=0;i<3;i++)ltHideFrame(-3.6+i*1.8,-1.2,0,1.5,2.2);
  for(const s of [-1,1])beam('bones',[s*1.2+2.4,0,.6],[s*1.2+2.4,3.1,.6],.08,P('boneO'),true,6);beam('bones',[1.1,3,.6],[3.7,3,.6],.06,P('boneO'),true,6);
  for(let i=0;i<5;i++)ltCarcass(1.5+i*.45,3,.6,i*.4,.62,{skull:i%2===0});
  ltBoneBin(2.4,-1.4,0,2,1);
  door(0,0,2.3,0,2);}});
/* ---------------------------------------------------------------- tribute, absent: the Coil cache */
defBuilding({key:'lf-cache',name:'Coil cache',seed:7440,caste:3,cut:false,w:4,d:4,h:3,budget:30000,
 tags:{types:['military','infrastructure'],wealth:'poor',role:'store',job:'warehousing'},
 note:"no toll and no tribute post: where a haul waits for the season's carry, a pit lined with basalt under a lacquered hide lid on a bone frame, a stake beside it carrying a spiral of glyphs (what is in it, read inward; when it goes, read outward)",
 build(o){for(let i=0;i<9;i++){const a=i*TAU/9;box('basalt',Math.sin(a)*1.05,0,Math.cos(a)*1.05,.6,.3,.34,P('basaltD'),a);}
  cyl('plain',0,.02,0,.92,.06,P('earth'),18);
  for(let k=0;k<3;k++){const a=k*TAU/3+.3;beam('bones',[Math.sin(a)*1,.3,Math.cos(a)*1],[0,.95,0],.04,P('boneO'),true,5);}
  cone('lacq',0,.3,0,1.08,.62,P('lacq'),18);
  W(1.55,0,.6,-.4,()=>{beam('bones',[0,0,0],[0,2.2,0],.05,P('boneO'),true,6);W(0,1.2,.05,0,()=>lzGlyphSpiral(.6,.8,{mk:'bronze',turns:3,sheet:false}));});
  door(0,0,1.5,0,1.4);}});
/* ---------------------------------------------------------------- the sub-camps: the ambush blind */
defBuilding({key:'lf-blind',name:'Ambush blind',seed:7441,caste:4,cut:false,w:6.4,d:4.4,h:3,budget:40000,
 tags:{types:['military'],wealth:'poor',role:'watch'},
 note:"a lying-up blind by the road below sea level: seven bone ribs, reed and hide laid over them, the front a hide sheet with a flap tied down; low enough to vanish into the undergrowth; nothing burns",
 build(o){const L=5,R=1.7;for(let i=0;i<7;i++){const z=-L/2+L*i/6;tube('bones',t=>{const a=PI*(t*.96+.02);return [Math.cos(a)*R,Math.sin(a)*R*1.05,z];},()=>[.05,.05],10,5,P('boneO'),{caps:true});}
  psurf('reed',(u,v)=>{const a=PI*(u*.96+.02);return [Math.cos(a)*(R+.06),Math.sin(a)*(R+.06)*1.05,-L/2-.1+(L+.2)*v];},10,6,P('reedD'),{});
  psurf('hide',(u,v)=>{const a=PI*(.15+u*.5);return [Math.cos(a)*(R+.1),Math.sin(a)*(R+.1)*1.05,-L/2+(L)*v];},5,5,P('hide'),{});
  psurf('hide',(u,v)=>{const a=PI*(u*.96+.02),r=(R+.02)*v;return [Math.cos(a)*r,Math.sin(a)*r*1.05,L/2+.02];},10,3,P('hideP'),{flip:true});
  W(0,0,L/2+.05,0,()=>{psurf('hide',(u,v)=>[(u-.5)*1.2*(1-v),.02+1.35*v,.03+.02*Math.sin(u*PI)],4,4,P('hideD'),{});cyl('bronzeC',0,.6,.06,.03,.06,P('bronze'),8);});
  door(0,0,L/2+.1,0,1.2);}});
/* ---------------------------------------------------------------- the whole HQ, laid from its record (core/camp KCAMP.goldclaws.hq) */
/* the first incarnation of the Goldclaws as Komodo sends it (KCAMP.detachment of the world seed 20261117), its HQ laid on open
   ground by the shared outlaw HQ (core/camp/52: no cages, fence, toll or mounts; every slot sized to hold its piece whole) and
   each slot filled with its lf piece, its door turned to the yard. The kit page alone loads core/camp (build.py CAMP_FILES):
   on a settlement's page this draws only the marker stone. */
function lfHQ(){if(typeof KCAMP==='undefined'||!KCAMP.goldclaws||!KCAMP.detachment)return null;
 const D=KCAMP.detachment({id:'goldclaws',world:20261117,name:'the Goldclaws',faction:'BF-13',prey:{roads:['road.sw-gh'],goods:['gold'],past:.5},
  leader:{id:'recurrent-interdictor',caste:'interpreter'},sites:[{id:'shelf',x:942,z:1623}]});
 D.hoard.now.gold=120;D.hoard.taken.gold=120;
 return KCAMP.goldclaws.hq({detachment:D,site:{form:'open',x:0,z:0,wind:[0,-1]}});}
defBuilding({key:'lf-hq',name:'The Goldclaws HQ',seed:7442,caste:'all',cut:false,w:250,d:250,h:12,budget:1400000,
 tags:{types:['military'],wealth:'middle',role:'dwelling'},
 note:"the Goldclaws' HQ on the ravine shelf as its record lays it: 66 by caste (one Interpreter, the Recurrent Interdictor), the lying-up coil, the Interdictor's seat, the laying floor with 120 kg of gold on its trays, the basket granary, the cold mending bench, the thorn gate, the larder, the cache and the haul racks round a bare yard, perches on the downwind side; no cage, no fence, no toll cairn, no pen",
 build(o){const H=lfHQ();
  if(!H||H.error){box('basalt',0,0,0,2.2,.35,1.6,P('basaltD'));door(0,0,1,0,1);return;}
  const L=H.slots.filter(s=>s.at&&s.at.r>0&&s.fill&&s.fill.key).map(s=>({key:s.fill.key,x:s.at.x,z:s.at.z,r:s.at.r}));
  /* the perches (the record's count) on the downwind rim of the yard */
  const nl=(H.slots.find(s=>s.kind==='lookouts')||{need:{n:2}}).need.n;
  for(let i=0;i<nl;i++){const a=PI*(-.25+.5*(nl>1?i/(nl-1):.5));L.push({key:'lf-perch',x:Math.sin(a)*24,z:-Math.cos(a)*24,r:4.3});}
  let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;L.forEach(s=>{x0=Math.min(x0,s.x-s.r);x1=Math.max(x1,s.x+s.r);z0=Math.min(z0,s.z-s.r);z1=Math.max(z1,s.z+s.r);});
  const cx=(x0+x1)/2,cz=(z0+z1)/2;
  L.forEach(s=>place(s.key,s.x-cx,s.z-cz,Math.atan2(-s.x,-s.z),{y:0}));
  box('basalt',-cx,0,-cz,2.2,.35,1.6,P('basaltD'));     /* the yard's basking stone */
  door(-cx,0,-cz+3,0,2);}});
