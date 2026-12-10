/* ================================================================= DILIHAN FRONTIER: Boatmurder and the wreck camps (DLFBM)
   [G data]: plain records and pure functions; draws only through core/rand (KRAND), order-free. kits/dilihan/PLAN-FRONTIER.md
   section 8, step D5. Boatmurder: an anarchic free town of about 2,000 in the pile of boats at the east breach's mouth, under an
   elected Admiral who takes the title tongue in cheek, and more and more the Hull-Breakers' (BF-01), to many settlers'
   consternation.

   The page sets the town in the boat graveyard's breakers' yard (kits/north-basin/src/42-nb-graveyard.js, NBGRAVE, keeps the
   field clear of it). The kit does not place hulks. DLFBM.town takes a pile of hulk records {id, kind, L, B, H, x, z, heading} (heading: the bow's
   direction, (sin h, cos h), as biomes/dambasins' graveyard pile records them) and fits the town into it:
     rooms     in each hulk's hold, level over level on the module along the keel (two abreast in a wide hull), and shacks on
               its deck; each a household, a store, a mess or a still; each with its faction
     decks     a hulk is a quarter, called a deck (the naval joke), with its breakerShare: how many of its rooms the Breakers hold
     gangways  plank bridges deck to deck, the pile joined into one town (a spanning tree over the hulks and every short gap)
     admiralty the biggest hulk's deck: the assembly under its awning, the Admiral's cabin, the pass-token office (the Breakers'
               "Dry-Dock Tonnage Dues"), the bell
     gate      the "harbour" where the road meets the pile: a ramp up to the nearest deck and the harbourmaster's toll house
     houses    settlers' frontier houses (DLFMOD options) round the pile's foot, each free or BF-01 by its quarter's share
     census    households and people
   DLFBM.standInPile(seed) is a small pile of lake boats for the frontier page's view; the town proper takes the graveyard
   station's pile (biomes/dambasins/targets/graveyard/89z-rows.js), whose ships are the Ancient Port kit's (a later step).
   DLFBM.wreckCamp(seed, o): a Hull-Breaker outpost of 12 to 30 on a road: one or two hulk steads, claims, a toll house.
   DLFBM.check(T) lists what is wrong with a town: rooms outside their hulks, gangways that do not join two decks, unreached
   hulks, houses on the pile or on each other. */
const DLFBM=(function(){
 'use strict';
 const KR=()=>{if(typeof KRAND==='undefined')throw new Error('DLFBM: core/rand (KRAND) is not loaded');return KRAND;};
 const D=()=>{if(typeof DLFMOD!=='undefined')return DLFMOD;return require('./88s-dil-frontier-record.js');};
 const u=(seed,name,salt)=>{const K=KR();return K.unit(K.hash(K.child(seed>>>0,name),salt==null?0:salt));};
 const r2=x=>Math.round(x*100)/100,MOD=.6,LEVEL=2.4,FLOOR0=.6;
 /* the lake boats (biomes/dambasins 50-db-wrecks.js KINDS): length, beam, depth */
 const BOATS={coaster:{L:[48,82],B:[9,13],H:[6,8]},trawler:{L:[24,42],B:[6.5,9],H:[4,5.5]},barge:{L:[30,60],B:[8,12],H:[3,4]},tug:{L:[18,28],B:[6,8],H:[3.5,4.5]}};
 const lerp=(a,b,t)=>a+(b-a)*t;
 /* a hull's footprint as disks down its keel, for clearance */
 function disks(h,pad){const n=Math.max(3,Math.ceil(h.L/(h.B*.9))),o=[],fx=Math.sin(h.heading),fz=Math.cos(h.heading);
  for(let k=0;k<n;k++){const t=(k+.5)/n-.5;o.push([h.x+fx*h.L*t*.94,h.z+fz*h.L*t*.94,h.B*.5+(pad==null?1:pad)]);}return o;}
 const hit=(A,B)=>A.some(a=>B.some(b=>Math.hypot(a[0]-b[0],a[1]-b[1])<a[2]+b[2]));
 /* a point along a hull: t from the stern (-.5) to the bow (.5), s across (port -1 .. starboard 1, of the half beam) */
 function along(h,t,s){const fx=Math.sin(h.heading),fz=Math.cos(h.heading);return[h.x+fx*h.L*t+fz*s*h.B/2,h.z+fz*h.L*t-fx*s*h.B/2];}

 /* ---- a stand-in pile for the view: lake boats jammed together, each clear of the ones placed before it */
 function standInPile(seed,n){seed=seed>>>0;n=n==null?38:n;const rMax=17*Math.sqrt(n);const out=[];const K=KR();
  const MIX=[['coaster',4],['trawler',3],['barge',2],['tug',1]];
  for(let i=0;i<n*8&&out.length<n;i++){const s=K.hash(seed,i,1);
   let t=u(s,'kind')*10,kind='coaster';for(const m of MIX){if(t<m[1]){kind=m[0];break;}t-=m[1];}
   const B0=BOATS[kind],h={id:'hulk-'+out.length,kind,L:r2(lerp(B0.L[0],B0.L[1],u(s,'L'))),B:r2(lerp(B0.B[0],B0.B[1],u(s,'B'))),H:r2(lerp(B0.H[0],B0.H[1],u(s,'H')))};
   for(let tr=0;tr<40;tr++){const q=K.hash(s,tr,7),r=out.length?lerp(8,rMax,Math.sqrt(u(q,'r'))):0,a=u(q,'a')*Math.PI*2;
    Object.assign(h,{x:r2(Math.cos(a)*r),z:r2(Math.sin(a)*r*.8),heading:r2((u(q,'h')-.5)*Math.PI*1.2)});
    if(out.every(o=>!hit(disks(o,1.5),disks(h,1.5)))){out.push(Object.assign({},h));break;}}}
  return out;}

 /* ---- the rooms of one hulk */
 const USE_HOLD=[['dwelling',16],['store',3],['mess',1],['still',1]];
 function pick(seed,name,list){let s=0;for(const e of list)s+=e[1];let a=u(seed,name)*s;for(const e of list){if(a<e[1])return e[0];a-=e[1];}return list[list.length-1][0];}
 function hulkRooms(h,seed,share,adm){const out=[],K=KR();
  const levels=Math.max(1,Math.floor((h.H-FLOOR0-.4)/LEVEL)),abreast=h.B>=10?2:1,t0=-.36,t1=.36,usable=(t1-t0)*h.L;
  for(let lv=0;lv<levels;lv++){let x=0,k=0;
   while(x<usable-3.6){const s=K.hash(seed,lv,k),len=Math.min(usable-x,MOD*Math.round(lerp(4.8,7.2,u(s,'len'))/MOD));if(len<3.6)break;
    for(let side=0;side<abreast;side++){const q=K.hash(s,side),t=t0+(x+len/2)/h.L,sAcross=abreast===2?(side?.45:-.45):0;
     const [cx,cz]=along(h,t,sAcross),use=pick(q,'use',USE_HOLD),bf=u(q,'bf')<share;
     out.push({id:h.id+'.L'+lv+'.'+k+(abreast===2?(side?'s':'p'):''),hulk:h.id,level:lv,deck:false,x:r2(cx),z:r2(cz),y:r2(FLOOR0+lv*LEVEL),
      t:r2(t),s:sAcross,len:r2(len),w:r2(h.B*(abreast===2?.38:.72)),h:LEVEL-.2,heading:h.heading,
      use:use==='still'&&!bf?'store':use,faction:bf?'BF-01':'free',households:use==='dwelling'?1:0});}
    x+=len;k++;}}
  /* the deck: shacks on it (and on the admiralty's, the assembly, the Admiral's cabin and the pass office) */
  if(adm){const spec=[['assembly',10.8,.62,0,'free'],['admiralCabin',4.8,.4,.28,'free'],['passOffice',3.6,.4,-.3,'BF-01']];
   for(const [use,len,w,t,fac] of spec){const [cx,cz]=along(h,t,0);
    out.push({id:h.id+'.deck.'+use,hulk:h.id,level:levels,deck:true,x:r2(cx),z:r2(cz),y:h.H,t,s:0,len,w:r2(h.B*w),h:2.6,heading:h.heading,use,faction:fac,households:use==='admiralCabin'?1:0});}}
  else{const n=1+Math.floor(u(seed,'shacks')*3);
   for(let i=0;i<n;i++){const q=KR().hash(seed,'deck',i),t=r2(lerp(-.3,.3,(i+.5)/n)),sA=(u(q,'s')-.5)*.6,[cx,cz]=along(h,t,sA),bf=u(q,'bf')<share;
    out.push({id:h.id+'.deck.'+i,hulk:h.id,level:levels,deck:true,x:r2(cx),z:r2(cz),y:h.H,t,s:r2(sA),len:3.6,w:3.0,h:2.4,heading:h.heading,
     use:'dwelling',faction:bf?'BF-01':'free',households:1});}}
  return out;}

 /* ---- the gangways: a spanning tree over the hulks by the gap between their decks, and every gap under 6 m */
 function gap(a,b){let best=null;for(let i=0;i<=8;i++)for(let j=0;j<=8;j++){const ta=-.4+.8*i/8,tb=-.4+.8*j/8;
   const pa=along(a,ta,0),pb=along(b,tb,0),d=Math.hypot(pa[0]-pb[0],pa[1]-pb[1])-(a.B+b.B)/2*.9;
   if(!best||d<best.d)best={d,ta,tb};}return best;}
 function gangwayOf(a,b,g,id){const pa=along(a,g.ta,0),pb=along(b,g.tb,0);
  /* each end at the deck edge on the side facing the other hull (across the keel, so it never runs past a bow) */
  const side=(h,px,pz)=>{const fx=Math.sin(h.heading),fz=Math.cos(h.heading),ls=(px-h.x)*fz-(pz-h.z)*fx;return ls<0?-.9:.9;};
  const ea=along(a,g.ta,side(a,pb[0],pb[1])),eb=along(b,g.tb,side(b,pa[0],pa[1]));
  return{id,a:a.id,b:b.id,from:[r2(ea[0]),a.H,r2(ea[1])],to:[r2(eb[0]),b.H,r2(eb[1])],len:r2(Math.hypot(eb[0]-ea[0],eb[1]-ea[1],b.H-a.H))};}
 function gangways(pile){if(pile.length<2)return[];const G=[],inT=new Set([pile[0].id]),pairs={};
  const key=(a,b)=>a.id<b.id?a.id+'|'+b.id:b.id+'|'+a.id;
  for(const a of pile)for(const b of pile)if(a.id<b.id)pairs[key(a,b)]=gap(a,b);
  while(inT.size<pile.length){let best=null;
   for(const a of pile)if(inT.has(a.id))for(const b of pile)if(!inT.has(b.id)){const g=pairs[key(a,b)];if(!best||g.d<best.g.d)best={a,b,g};}
   inT.add(best.b.id);const lo=best.a.id<best.b.id?best.a:best.b,hi=lo===best.a?best.b:best.a;   /* a pair's gap is measured lower id first */
   G.push(gangwayOf(lo,hi,best.g,'gw-'+G.length));}
  for(const a of pile)for(const b of pile)if(a.id<b.id){const g=pairs[key(a,b)];
   if(g.d<6&&!G.some(x=>x.a===a.id&&x.b===b.id))G.push(gangwayOf(a,b,g,'gw-'+G.length));}
  return G;}

 /* ---- the town */
 /* with no pile given, the stand-in pile grows by four hulks until the town holds about o.people (default 2,000, Travis
    2026-12-09) */
 function town(o){o=o||{};if(!o.pile){const want=o.people==null?2000:o.people;let T=null;
   for(let n=30;n<=70;n+=4){T=town(Object.assign({},o,{pile:standInPile(o.seed==null?1:o.seed,n),standIn:n}));if(T.census.pop>=want*.95)break;}
   return T;}
  const seed=(o.seed==null?1:o.seed)>>>0,pile=o.pile.map(h=>Object.assign({},h));
  const base=o.breakerShare==null?.55:+o.breakerShare,K=KR();
  const adm=pile.reduce((m,h)=>!m||h.L*h.B>m.L*m.B?h:m,null);
  const decks=pile.map((h,i)=>({id:'deck-'+i,hulk:h.id,name:['Foredeck','Quarterdeck','Orlop','Poop','Spar','Gun','Lower','Boat','Hurricane','Weather'][i%10]+' Deck',
   breakerShare:h===adm?.3:r2(Math.max(0,Math.min(1,base+(u(K.hash(seed,i),'share')-.5)*.6)))}));
  const rooms=[];pile.forEach((h,i)=>rooms.push(...hulkRooms(h,K.hash(seed,'hulk',i),decks[i].breakerShare,h===adm)));
  const G=gangways(pile);
  /* the gate: where the road (from -z) meets the pile, a ramp to the nearest hulk's deck, the toll house beside it */
  let near=null;for(const h of pile)for(let i=0;i<=8;i++){const p=along(h,-.4+.8*i/8,0);if(!near||p[1]<near.p[1])near={h,p,t:-.4+.8*i/8};}
  const cx=pile.reduce((a,h)=>a+h.x,0)/pile.length,cz=pile.reduce((a,h)=>a+h.z,0)/pile.length;
  const R=pile.reduce((m,h)=>Math.max(m,Math.hypot(h.x-cx,h.z-cz)+h.L/2),0);
  const gate={x:r2(near.p[0]),z:r2(near.p[1]-near.h.B/2-14),ry:0,ramp:{from:[r2(near.p[0]),0,r2(near.p[1]-near.h.B/2-10)],to:[r2(near.p[0]),near.h.H,r2(near.p[1]-near.h.B*.45)],hulk:near.h.id}};
  /* the settlers' houses round the pile's foot */
  const nH=o.houses==null?48:o.houses,houses=[],D0=D();
  for(let i=0;i<nH;i++){const q=K.hash(seed,'house',i);
   for(let tr=0;tr<12;tr++){const a=(i+.5)/nH*Math.PI*2+(u(q,'a',tr)-.5)*.4,r=R+16+(i%2)*22+tr*3;
    const x=r2(cx+Math.cos(a)*r),z=r2(cz+Math.sin(a)*r);if(Math.hypot(x-gate.x,z-gate.z)<18)continue;
    const share=r2(base*.8),bf=u(q,'bf')<share*.7;
    const opts={wealth:pick(q,'w',[['poor',6],['middle',3],['rich',1]]),seed:K.hash(q,'seed'),occupant:pick(q,'occ',[['breaker',4],['fisher',2],['farmer',1],['burner',1]]),
     site:'bed',nearBed:true,faction:bf?'BF-01':'free',breakerShare:bf?0:share};
    const Hs=D0.house(opts),ry=r2(Math.atan2(cx-x,cz-z)),rad=Math.hypot(Hs.lot.w,Hs.lot.d)/2;
    const clash=houses.some(p=>Math.hypot(p.x-x,p.z-z)<p.r+rad)||pile.some(h=>disks(h,rad+2).some(d=>Math.hypot(d[0]-x,d[1]-z)<d[2]));
    if(clash)continue;houses.push({id:'bm-house-'+i,opts,x,z,ry,r:r2(rad),faction:opts.faction});break;}}
  const hh=rooms.reduce((a,r)=>a+r.households,0)+houses.length,bfh=rooms.filter(r=>r.faction==='BF-01').reduce((a,r)=>a+r.households,0)+houses.filter(h=>h.faction==='BF-01').length;
  return{id:'boatmurder@'+seed,seed,pile,decks,rooms,gangways:G,admiralty:{hulk:adm.id,rooms:rooms.filter(r=>r.hulk===adm.id&&r.deck).map(r=>r.id)},gate,houses,
   centre:[r2(cx),r2(cz)],radius:r2(R),census:{households:hh,pop:hh*5,breakerHouseholds:bfh,breakerShare:hh?r2(bfh/hh):0}};}

 /* ---- the checks */
 function check(T){const bad=[],by={};for(const h of T.pile)by[h.id]=h;
  for(const r of T.rooms){const h=by[r.hulk];if(!h){bad.push(r.id+' in no hulk');continue;}
   const fx=Math.sin(h.heading),fz=Math.cos(h.heading),dx=r.x-h.x,dz=r.z-h.z,lt=dx*fx+dz*fz,ls=dx*fz-dz*fx;
   if(Math.abs(lt)+r.len/2>h.L*.42+1e-6||Math.abs(ls)+r.w/2>h.B/2+1e-6)bad.push(r.id+' outside its hull');
   if(!r.deck&&r.y+r.h>h.H+1e-6)bad.push(r.id+' above the deck');}
  for(const g of T.gangways){const a=by[g.a],b=by[g.b];if(!a||!b){bad.push(g.id+' joins no deck');continue;}
   for(const [h,p] of[[a,g.from],[b,g.to]]){const fx=Math.sin(h.heading),fz=Math.cos(h.heading),dx=p[0]-h.x,dz=p[2]-h.z;
    if(Math.abs(dx*fx+dz*fz)>h.L/2+1e-6||Math.abs(dx*fz-dz*fx)>h.B/2+1e-6||Math.abs(p[1]-h.H)>1e-6)bad.push(g.id+' does not land on '+h.id+"'s deck");}}
  /* every hulk reached from the gate's hulk over the gangways */
  const seen=new Set([T.gate.ramp.hulk]);let grew=true;while(grew){grew=false;for(const g of T.gangways){const A=seen.has(g.a),B=seen.has(g.b);if(A!==B){seen.add(g.a);seen.add(g.b);grew=true;}}}
  for(const h of T.pile)if(!seen.has(h.id))bad.push(h.id+' not reached from the gate');
  for(let i=0;i<T.houses.length;i++)for(let j=i+1;j<T.houses.length;j++){const a=T.houses[i],b=T.houses[j];if(Math.hypot(a.x-b.x,a.z-b.z)<a.r+b.r)bad.push(a.id+' on '+b.id);}
  for(const p of T.houses)for(const h of T.pile)if(disks(h,p.r).some(d=>Math.hypot(d[0]-p.x,d[1]-p.z)<d[2]))bad.push(p.id+' on '+h.id);
  return bad;}

 /* ---- a wreck camp: a Hull-Breaker outpost of 12 to 30 on a road (+z the road), its toll house at the gate */
 function wreckCamp(seed,o){o=o||{};seed=seed>>>0;const K=KR(),D0=D(),out=[];
  const nh=1+(u(seed,'nh')<.5?1:0),nc=2+Math.floor(u(seed,'nc')*3);let x=0;
  for(let i=0;i<nh+nc;i++){const q=K.hash(seed,'camp',i),hulk=i<nh;
   let H=null;for(let k=0;k<200&&!H;k++){const c=D0.house({wealth:hulk?'poor':'poor',seed:K.hash(q,k),occupant:hulk?'outlaw':pick(q,'occ',[['breaker',2],['outlaw',1]]),
     site:'strand',nearBed:true,faction:'BF-01'});if(c.frame.kind===(hulk?'hulkStead':'claim'))H=c;}
   if(!H)continue;out.push({id:'camp-'+i,house:H,x:r2(x+H.lot.w/2),z:0,ry:0});x+=H.lot.w+1.2;}
  /* the toll house: the first hulk stead's annex (the harbourmaster's) */
  const first=out.find(p=>p.house.frame.kind==='hulkStead');
  if(first){const n=Object.keys(first.house.slots).filter(k=>k.startsWith('ann.')).length;first.house=D0.edit(first.house,{slot:'ann.'+n,part:'tollHouse'});}
  const cx=x/2;out.forEach(p=>{p.x=r2(p.x-cx);});
  const people=Math.max(12,Math.min(30,out.reduce((a,p)=>a+(p.house.frame.kind==='hulkStead'?8:4),0)));
  return{id:'wreckcamp@'+seed,seed,houses:out,width:r2(x),census:{people,faction:'BF-01'}};}

 /* ---- the plan: a town or a camp as NBHULK primitives (kits/north-basin/src/40-nb-hulk-record.js), for 88u to draw; the
    houses through DLFPLAN (88t), turned and placed. Plain data: a Godot importer reads the same list. */
 function place(ps,x,z,ry){const NB=typeof NBHULK!=='undefined'?NBHULK:require('../../north-basin/src/40-nb-hulk-record.js');
  return ps.map(p=>{const q=Object.assign({},p),[px,pz]=NB.P.at(x,z,p.x,p.z,ry);q.x=r2(px);q.z=r2(pz);q.ry=r2(p.ry+ry);return q;});}
 function planTown(T){const NB=typeof NBHULK!=='undefined'?NBHULK:require('../../north-basin/src/40-nb-hulk-record.js'),P=NB.P,
   PL=typeof DLFPLAN!=='undefined'?DLFPLAN:require('./88t-dil-frontier-plan.js'),D0=D(),out=[],by={};
  for(const h of T.pile){by[h.id]=h;
   out.push(P.hullCut('salvage',h.x,-.4,h.z,r2(h.L*.96),{kind:h.kind,srcL:h.L,beam:h.B,depth:h.H,cut:[.02,.98]},r2(h.heading-Math.PI/2)));}
  const outward=(h,sd)=>{const fx=Math.sin(h.heading),fz=Math.cos(h.heading);return sd>0?Math.atan2(fz,-fx):Math.atan2(-fz,fx);};
  T.rooms.forEach((r,i)=>{const h=by[r.hulk],bf=r.faction==='BF-01';
   if(r.deck){const m=r.use==='assembly'?'brick':bf?'salvage':'reed';
    out.push(P.box(m,r.x,r.y-.4,r.z,r.w,r.h+.4,r.len,r.heading,bf?{c:'#7a5a48'}:null));
    if(r.use==='assembly')out.push(P.box('orange',r.x,r.y+r.h+.5,r.z,r.w+1.2,.03,r.len+1.2,r.heading),
     ...['-1','1'].map(sd=>{const [px,pz]=along(h,r.t+(+sd)*r.len/h.L*.55,0);return P.box('poplar',px,r.y,pz,.12,r.h+.6,.12,0);}));
    const sd=r.s>=0?1:-1,[fx,fz]=along(h,r.t,r.s+sd*r.w/h.B),a={x:fx,y:r.y,z:fz,ry:outward(h,sd)};
    if(bf){const [ex,ez]=P.at(a.x,a.z,.4,.2,a.ry);out.push(P.box('poplar',ex,a.y,ez,.07,3.2,.07,0),P.box('tarp',ex,a.y+2.5,ez,.9,.6,.02,a.ry,{c:'#2c1c1a'}),
     P.cyl('glass',a.x,a.y+2.0,a.z,.14,.22,0,{c:'#ffb050'}));}
    if(r.use==='admiralCabin')out.push(P.box('orange',a.x,a.y+r.h-.3,a.z,r.w*.8,.3,.05,a.ry));
    if(r.use==='assembly'){const [bx,bz]=along(h,r.t+r.len/h.L*.6,.3);out.push(P.box('poplar',bx,r.y,bz,.14,2.6,.14,0),P.dome('brass',bx,r.y+2.1,bz,.45,.5));}
    return;}
   /* a hold room shows as an opening in the plating on its side: a ship's scuttle, or a gun port where the Breakers hold it */
   const sd=r.s!==0?(r.s>0?1:-1):(i%2?1:-1),[px,pz]=along(h,r.t,sd*.97),ry=outward(h,sd);
   if(bf)out.push(P.box('dark',px,r.y+1.0,pz,.55,.42,.1,ry));else out.push(...NB.part('porthole',{at:{x:px,y:r.y+1.3,z:pz,ry}}));});
  for(const g of T.gangways){const dx=g.to[0]-g.from[0],dy=g.to[1]-g.from[1],dz=g.to[2]-g.from[2],hd=Math.hypot(dx,dz)||1e-3;
   out.push(P.box('timber',(g.from[0]+g.to[0])/2,(g.from[1]+g.to[1])/2,(g.from[2]+g.to[2])/2,.9,.08,Math.hypot(hd,dy),Math.atan2(dx,dz),{rx:-Math.atan2(dy,hd)}));}
  {const R=T.gate.ramp,dx=R.to[0]-R.from[0],dy=R.to[1]-R.from[1],dz=R.to[2]-R.from[2],hd=Math.hypot(dx,dz)||1e-3;
   out.push(P.box('timber',(R.from[0]+R.to[0])/2,dy/2,(R.from[2]+R.to[2])/2,1.4,.1,Math.hypot(hd,dy),Math.atan2(dx,dz),{rx:-Math.atan2(dy,hd)}));
   out.push(...NB.part('wheelhouse',{at:{x:T.gate.x+4,y:0,z:T.gate.z,ry:0},w:3.2,d:2.4}),P.box('poplar',T.gate.x-2,0,T.gate.z+1.5,.16,1.1,.16,0),
    P.box('poplar',T.gate.x,1.0,T.gate.z+1.5,4.2,.1,.1,0,{c:'#2a2422'}));}
  for(const p of T.houses)out.push(...place(PL.plan(D0.house(p.opts)).prims,p.x,p.z,p.ry));
  return{prims:out,tris:NB.tris(out)};}
 function planCamp(C){const NB=typeof NBHULK!=='undefined'?NBHULK:require('../../north-basin/src/40-nb-hulk-record.js'),
   PL=typeof DLFPLAN!=='undefined'?DLFPLAN:require('./88t-dil-frontier-plan.js'),out=[];
  for(const p of C.houses)out.push(...place(PL.plan(p.house).prims,p.x,p.z,p.ry));
  return{prims:out,tris:NB.tris(out)};}

 return{BOATS,standInPile,town,check,wreckCamp,disks,along,place,planTown,planCamp};
})();
if(typeof module!=='undefined')module.exports=DLFBM;
