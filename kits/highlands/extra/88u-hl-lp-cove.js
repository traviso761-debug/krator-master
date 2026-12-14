/* ================================================================= LAKE PIRATES: the coves (LPCOVE)
   [G data]: plain records in, plain placements out; no three.js, no DOM. PLAN-LAKE-REAVERS.md step L4 and
   PLAN-BARGEWRECKERS.md step D4. A faction's cove record (core/camp/53, KCAMP.pirateCove, with the faction's options from
   core/camp/pirates/54, KCAMP.lakePirates) filled with this kit's pieces (88s, LPPIECE) and houses (LRMOD, BWMOD) and laid
   out as drawn: the record's strand order kept, each slot a row of what fills it at its real size, the hazard gap kept
   between the hazard rows and the beds.
   The cove's frame: the waterline at z = 0, the strand up toward -z, the lake toward +z, x across; a piece's or a house's
   +z faces the water.
     LPCOVE.cove(faction, o) -> {faction, rec, items:[{id, slot, kind 'piece'|'house', key, x, z, ry, w, d, foot, piece |
                                  house}], lot:{x0, x1, z0, z1}, shore:{x0, x1}, posts}
       faction 'PF-07' (the Lake Reavers) | 'PF-08' (the Bargewreckers); o as KCAMP.pirateCove (id, world, stage ...)
     LPCOVE.audit(C) -> [fault...]: no two items overlap; the hazard rows clear the beds and the boss by the slot's gap; the
       boss 15 m from the water; a berth for every hull; the store's containers hold its goods; the afloat pieces afloat
     LPCOVE.SITES   the map's sites (px on the scale model): the coves and the skiff posts
     LPCOVE.posts(faction, world) -> the skiff posts: {id, px, py, census} each a band of the faction's row (8-16) */
const LPCOVE=(function(){
 'use strict';
 const PC=typeof LPPIECE!=='undefined'?LPPIECE:require('./88s-hl-lp-pieces.js');
 const LR=typeof LRMOD!=='undefined'?LRMOD:require('./88p-hl-lr-mod-record.js');
 const BW=typeof BWMOD!=='undefined'?BWMOD:require('./88p-hl-bw-mod-record.js');
 const r2=x=>Math.round(x*100)/100;
 const SITES={
  'PF-07':{name:'the Lake Reavers\' cove, Lake Serai',px:875,py:417,lake:'Lake Serai (the Soda Lake, lbl 54, -60 m)',
   posts:[{id:'lr-post-a',px:907,py:482,where:'the Lifeline narrows'},{id:'lr-post-b',px:817,py:459,where:'off Serai\'s delta'}]},
  'PF-08':{name:'the Bargewreckers\' hamlet, Jimjam\'s Lake',px:641,py:596,lake:'Jimjam\'s Lake (lbl 77, +430 m)',
   posts:[{id:'bw-post-a',px:654,py:573,where:'below Broadknuckle'},{id:'bw-post-b',px:599,py:562,where:'the west reeds'}]}
 };
 const FACT={'PF-07':()=>KCAMP.lakePirates.LAKE_REAVERS,'PF-08':()=>KCAMP.lakePirates.BARGEWRECKERS};
 /* the house kinds that sleep the beds, each with what it sleeps */
 const LR_BEDS=[['bothy',4],['sodahouse',6]],BW_BEDS=[['poor',4],['middle',6]];
 const KH=(w,a,b)=>KRAND.hash(KCAMP.seedOf(w,'lpcove'),a,b);

 function lrHouse(frame,seed,stage){const X=LR.house({frame,seed,stage});return{kind:'house',key:'lr_'+frame,house:X,w:X.base.lot.w,d:X.base.lot.d,beds:frame==='oarhall'?10:frame==='bothy'?4:6};}
 function bwHouse(wealth,seed,stage,masked){const X=BW.house({wealth,seed,stage,masked});return{kind:'house',key:'bw_'+wealth,house:X,w:X.base.lot.w,d:X.base.lot.d,beds:wealth==='rich'?8:wealth==='poor'?4:6};}
 function pc(key,o){const R=PC.piece(key,o);return{kind:'piece',key,piece:R,w:R.w,d:R.d,foot:R.foot,beds:R.beds||0};}

 /* what fills a slot, drawn: a list of items (pieces or houses) */
 function fillOf(F,rec,s,o,w){
  const pf=F.faction,stage=rec.stage,masked=!!rec.masked,show=k=>masked&&s.face?s.face.key:k,base={stage,seed:KH(w,s.kind.length,7)};
  const goods=s.need.goods||null;
  if(pf==='PF-07'){
   switch(s.kind){
    case 'gate':return[pc('lr_landing',base)];
    case 'mounts':{const H=rec.hulls,out=[];for(const h of H){if(h.kind==='lr_lighter')out.push(pc('lr_mooring',Object.assign({hulls:[h]},base)));else out.push(pc('lr_naust',Object.assign({hulls:[h]},base)));}
     if(!out.length)out.push(pc('lr_naust',Object.assign({hulls:[]},base)));return out;}
    case 'store':return[pc('lr_tenthshed',Object.assign({goods},base))];
    case 'cages':return[pc('lr_hostagehulk',Object.assign({captives:Math.max(2,s.need.captives)},base))];
    case 'fence':return[pc('lr_wardbooth',base)];
    case 'forge':return[pc('lr_discfoundry',base)];
    case 'tribute':return[pc('lr_wardpost',base)];
    case 'lookouts':return[pc('lr_mastlook',base),lrHouse('stubtower',KH(w,3,1),stage)];
    case 'boss':return[lrHouse('oarhall',KH(w,1,1),stage)];
    case 'vault':return[];   /* a room: the cellar under the oar-hall (the boss's house) */
    case 'beds':{const n=stage==='shattered'?36:s.need.beds,out=[];let b=0,i=0;while(b<n){const k=LR_BEDS[i%2];const it=lrHouse(k[0],KH(w,2,i),stage);out.push(it);b+=it.beds;i++;}return out;}
    default:return[pc(s.kind,base)];
   }
  }
  switch(s.kind){
   case 'gate':return[pc('bw_jetty',base)];
   case 'mounts':return[pc('bw_reedberth',Object.assign({hulls:rec.hulls,unmasked:!masked},base))];
   case 'store':return[pc('bw_saltshed',Object.assign({goods},base))];
   case 'cages':return[pc(show('bw_sinkpen'),Object.assign({captives:Math.max(2,s.need.captives)},base))];
   case 'fence':return[pc('bw_breakyard',base)];
   case 'forge':return[pc(show('bw_smokeforge'),base)];
   case 'tribute':return[pc('bw_tells',base)];
   case 'lookouts':return[pc(show('bw_belfry'),base)];
   case 'boss':return[bwHouse('rich',KH(w,1,1),stage,masked)];   /* Brann Twice-Turned's house, the Lake-Speaker's */
   case 'vault':return[pc(show('bw_cellarvault'),base)];
   case 'beds':{const n=stage==='shattered'?36:s.need.beds,out=[];let b=0,i=0;while(b<n){const k=BW_BEDS[i%2];const it=bwHouse(k[0],KH(w,2,i),stage,masked);out.push(it);b+=it.beds;i++;}return out;}
   case 'bw_armsloft':return[pc(show('bw_armsloft'),base)];
   default:return[pc(s.kind,base)];
  }
 }

 function cove(faction,o){
  o=o||{};const F=FACT[faction]();const world=o.world==null?0:o.world;
  const rec=KCAMP.lakePirates.cove(F,Object.assign({id:o.id||faction.toLowerCase()+'-cove',world,stage:o.stage||'established',
   site:{x:0,z:0,axis:[0,-1],width:60,wind:[0,-1]}},o));
  const items=[],by={};for(const s of rec.slots)by[s.kind]=s;
  const add=(it,slot,x,z)=>{it.slot=slot.kind;it.id=rec.id+':'+slot.kind+'.'+items.filter(q=>q.slot===slot.kind).length;it.x=r2(x);it.z=r2(z);it.ry=0;items.push(it);};
  const fills={};for(const s of rec.slots)fills[s.kind]=fillOf(F,rec,s,o,world);
  /* the waterline row: the landing in the middle, the berths along the shore beside it */
  const shore=[fills.gate[0]].concat(fills.mounts);let x=-shore.reduce((a,it)=>a+it.w+2,-2)/2;
  for(const it of shore){const sl=it===fills.gate[0]?by.gate:by.mounts,afloat=it.piece&&it.piece.afloat;
   add(it,sl,x+it.w/2,afloat?it.d/2-1:-it.d/2+(it.key==='lr_naust'?2.2:it.key==='lr_landing'?3:0));x+=it.w+2;}
  const shoreX={x0:-x,x1:x};
  /* the fence beside the landing, landward of the berths */
  let z=-Math.max(6,...shore.filter(it=>!(it.piece&&it.piece.afloat)).map(it=>-(it.z-it.d/2)))-2;
  /* up the strand in the record's order: every slot on the spine but the gate and the berths */
  const spine=rec.slots.filter(s=>s.at&&s.at.side===0&&s.at.s1>0&&s.kind!=='gate'&&s.kind!=='mounts').sort((a,b)=>a.at.s0-b.at.s0);
  const gap=rec.slots.reduce((m,s)=>s.hazard?Math.max(m,s.hazard.gap||0):m,0);
  let prevHaz=false,first=true;const WMAX=110;
  const fence=fills.fence[0];add(fence,by.fence,x+fence.w/2+2,-fence.d/2-1);
  for(const s of spine){const its=fills[s.kind];if(!its||!its.length)continue;const haz=!!s.hazard;
   if(!first&&haz!==prevHaz)z-=gap;first=false;prevHaz=haz;
   /* rows across, at most WMAX wide */
   let row=[],rw=0;const flush=()=>{if(!row.length)return;const D=Math.max(...row.map(it=>it.d));let xx=-rw/2;
    for(const it of row){add(it,s,xx+it.w/2,z-D/2);xx+=it.w+2;}z-=D+2;row=[];rw=0;};
   for(const it of its){if(rw+it.w>WMAX)flush();row.push(it);rw+=it.w+(row.length>1?2:0);}
   flush();}
  const zBack=z;
  /* afloat: the tribute post on its skerry off the landing's flank, the cages moored off */
  const T=fills.tribute[0];add(T,by.tribute,shoreX.x0+T.w/2-4,Math.max(36,T.d/2+30));
  if(by.cages.at.s1<=0){const C=fills.cages[0];add(C,by.cages,shoreX.x1-C.w/2+4,Math.max(60,C.d/2+48));}
  /* the lookouts on the flanks: the first by the water, the second (the stub tower) mid-strand */
  const lw=Math.max(...items.map(it=>Math.abs(it.x)+it.w/2));
  fills.lookouts.forEach((it,i)=>add(it,by.lookouts,(i?1:-1)*(lw+it.w/2+3),i?zBack*.45:-it.d/2-2));
  let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;for(const it of items){x0=Math.min(x0,it.x-it.w/2);x1=Math.max(x1,it.x+it.w/2);z0=Math.min(z0,it.z-it.d/2);z1=Math.max(z1,it.z+it.d/2);}
  return{faction,site:SITES[faction],rec,items,lot:{x0:r2(x0-3),x1:r2(x1+3),z0:r2(z0-3),z1:r2(z1+3)},shore:shoreX,gap};
 }

 const rectOf=it=>{const f=it.foot||{x0:-it.w/2,x1:it.w/2,z0:-it.d/2,z1:it.d/2};return{x0:it.x+f.x0,x1:it.x+f.x1,z0:it.z+f.z0,z1:it.z+f.z1};};
 function audit(C){
  const f=[],R=C.items.map(rectOf);
  for(let i=0;i<R.length;i++)for(let j=i+1;j<R.length;j++){const a=R[i],b=R[j];
   if(a.x0<b.x1-.01&&b.x0<a.x1-.01&&a.z0<b.z1-.01&&b.z0<a.z1-.01)f.push('overlap: '+C.items[i].id+' and '+C.items[j].id);}
  const live=C.items.filter(it=>it.slot==='beds'||it.slot==='boss'),haz=C.items.filter(it=>{const s=C.rec.slots.find(q=>q.kind===it.slot);return s&&s.hazard;});
  for(const h of haz){const s=C.rec.slots.find(q=>q.kind===h.slot),a=rectOf(h);
   for(const b of live){const r=rectOf(b),d=Math.max(a.z0-r.z1,r.z0-a.z1,a.x0-r.x1,r.x0-a.x1);
    if(d<s.hazard.gap-1e-6)f.push('hazard: '+h.id+' is '+d.toFixed(1)+' m from '+b.id+', under '+s.hazard.gap);}}
  for(const b of C.items.filter(it=>it.slot==='boss'))if(rectOf(b).z1>-15)f.push('the boss\'s house is '+(-rectOf(b).z1).toFixed(1)+' m from the water');
  const berthed=[].concat(...C.items.filter(it=>it.piece&&it.piece.hulls).map(it=>it.piece.hulls));
  for(const h of C.rec.hulls)if(berthed.indexOf(h.id)<0)f.push('hull '+h.id+' has no berth');
  const st=C.items.find(it=>it.slot==='store'),ss=C.rec.slots.find(q=>q.kind==='store');
  if(st&&ss&&ss.need.goods){const H=KCAMP.outlawHQ.holds(ss.need.goods,st.piece.containers||[]);for(const x of H.over)f.push('store: '+x.kg.toFixed(0)+' kg of '+x.good+' in containers for '+x.cap.toFixed(0));}
  for(const it of C.items)if(it.piece&&it.piece.afloat&&rectOf(it).z1<=0)f.push(it.id+' is afloat on dry land');
  return f;
 }
 function posts(faction,world){
  const S=SITES[faction],row=faction==='PF-07'?'lake_reavers':'bargewreckers',C=KCAMP.CULTURES[row];
  return S.posts.map(p=>Object.assign({},p,{row,census:KCAMP.census({id:p.id,world:world==null?0:world,culture:row,program:C.program})}));
 }
 /* a skiff post drawn: the row's band (core/camp 50, KCAMP.outlawCamp) camped out of sight of the barge lane behind a
    shingle spit, two of its idle hands on the spit's crest as lookouts, its skiff at the water before the camp. The post's
    frame is the cove's (waterline z = 0, the lake toward +z); the lane runs across the lake LANE m out. The ground is
    flat but for the spit (a shingle bank SPIT.h high, SPIT.d deep, its crest SPIT.z inland) and the old lake terraces
    stepping up inland from BLUFF.z (BLUFF.step m deep, BLUFF.slope rise a metre): post.ground(x, z) is the height
    outlawCamp was given, and the drawer raises a lookout onto it. */
 const LANE=160,SPIT={z:-14,h:4,d:14},BLUFF={z:-90,slope:.15,step:4};
 const POSTKEY={'PF-07':{chief:'lr_posttent',tent:'lr_felttent',cache:'lr_postcache',berth:'lr_skiffberth',look:'lr_postlook',hull:['lr_lyeboat',16,3.4],good:['tar',100,1000]},
  'PF-08':{chief:'bw_posthut',tent:'bw_reedhut',cache:'bw_postcache',berth:'bw_reedberth',look:'bw_postlook',hull:['bw_uska',11,2.4],good:['fish',120,600]}};
 function post(faction,i,o){
  o=o||{};const S=SITES[faction],P=S.posts[i==null?0:i],K=POSTKEY[faction],row=faction==='PF-07'?'lake_reavers':'bargewreckers';
  const world=o.world==null?0:o.world,pre=row==='lake_reavers'?'lr_':'bw_',L=o.spit==null?360:o.spit;
  const ground=(x,z)=>{if(z>0)return 0;if(z<BLUFF.z)return Math.ceil((BLUFF.z-z)/BLUFF.step)*BLUFF.step*BLUFF.slope;const t=(z-SPIT.z)/(SPIT.d/2);return Math.abs(x)<L/2&&Math.abs(t)<1?SPIT.h*Math.sqrt(1-t*t):0;};
  const map={},sz={};map[pre+'post_chief']=K.chief;map[pre+'post_tent']=K.tent;map[pre+'post_cache']=K.cache;map[pre+'post_berth']=K.berth;
  for(const k in map){const R=PC.piece(map[k],{hulls:[]});sz[k]={w:R.w,d:R.d,h:3};}
  const OC=KCAMP.outlawCamp({id:P.id,world,culture:row,road:[[-300,LANE],[300,LANE]],ground:{h:ground,ok:(x,z)=>z<-6&&z>BLUFF.z-60&&Math.abs(x)<L/2-6},
   box:{x0:-100,z0:SPIT.z-120,x1:100,z1:SPIT.z},dims:k=>sz[k]||null,lookouts:2});
  const out={faction,post:P,row,id:P.id,where:P.where,camp:OC,items:[],spit:{len:L,z:SPIT.z,h:SPIT.h,d:SPIT.d},bluff:BLUFF,lane:LANE,ground};
  if(OC.error){out.error=OC.error;return out;}
  const n=OC.census.people.length,goods=[{good:'water',kg:n*20,density:1000},{good:'grain',kg:n*8,density:750},{good:K.good[0],kg:K.good[1],density:K.good[2]}];
  const hull={id:P.id+'.skiff',kind:K.hull[0],len:K.hull[1],beam:K.hull[2]};
  for(const r of OC.camp.records){const key=map[r.key];if(!key)continue;
   if(key===K.berth)continue;   /* the berth is pitched at the water, not in the ring (below) */
   const R=PC.piece(key,{goods:key===K.cache?goods:null,seed:KH(world,r.id.length,3)});
   out.items.push({id:r.id,rec:r.key,kind:'piece',key,piece:R,x:r2(r.x),z:r2(r.z),y:r2(ground(r.x,r.z)),ry:r.ry||0,w:R.w,d:R.d,foot:R.foot});}
  const B=PC.piece(K.berth,{hulls:[hull],unmasked:false});
  out.items.push({id:P.id+':berth',rec:pre+'post_berth',kind:'piece',key:K.berth,piece:B,x:r2(OC.site.x),z:r2(B.d/2-1),y:0,ry:0,w:B.w,d:B.d,foot:B.foot});
  OC.lookouts.forEach((Lk,j)=>{const R=PC.piece(K.look,{});out.items.push({id:Lk.id,rec:'lookout',kind:'piece',key:K.look,piece:R,x:r2(Lk.x),z:r2(Lk.z),y:r2(ground(Lk.x,Lk.z)),ry:0,w:R.w,d:R.d,foot:R.foot,sees:Lk.sees});});
  if(faction==='PF-07'){const T=PC.piece('lr_wardpost',{});out.items.push({id:P.id+':wardpost',rec:'tribute',kind:'piece',key:'lr_wardpost',piece:T,x:r2(OC.site.x+B.w+8),z:30,y:0,ry:0,w:T.w,d:T.d,foot:T.foot});}
  out.goods=goods;out.hulls=[hull];out.census=OC.census;
  let x0=-L/2,x1=L/2,z0=SPIT.z-SPIT.d/2,z1=0;for(const it of out.items){const r=rectTurned(it);x0=Math.min(x0,r.x0);x1=Math.max(x1,r.x1);z0=Math.min(z0,r.z0);z1=Math.max(z1,r.z1);}
  out.lot={x0:r2(x0-3),x1:r2(x1+3),z0:r2(z0-3),z1:r2(z1+3)};
  return out;
 }
 /* an item's footprint turned by its ry (the ring's tents face the hearth) */
 function rectTurned(it){const f=it.foot||{x0:-it.w/2,x1:it.w/2,z0:-it.d/2,z1:it.d/2},c=Math.abs(Math.cos(it.ry||0)),s=Math.abs(Math.sin(it.ry||0));
  const hw=(f.x1-f.x0)/2,hd=(f.z1-f.z0)/2,cx=(f.x0+f.x1)/2,cz=(f.z0+f.z1)/2,ex=c*hw+s*hd,ez=s*hw+c*hd;
  const X=it.x+cx*Math.cos(it.ry||0)+cz*Math.sin(it.ry||0),Z=it.z-cx*Math.sin(it.ry||0)+cz*Math.cos(it.ry||0);
  return{x0:X-ex,x1:X+ex,z0:Z-ez,z1:Z+ez};}
 /* a post's faults: the band out of its row's range, an item over another, the berth not afloat, a hull with no berth,
    the cache short of its goods, a tent pitched in sight of the lane (its top over the spit's line from the lane) */
 function auditPost(Q){
  const f=[];if(Q.error)return['no post: '+Q.error];
  const n=Q.census.people.length,band=KCAMP.CULTURES[Q.row].band;if(n<band[0]||n>band[1])f.push('band '+n+' outside '+band.join('-'));
  const R=Q.items.map(rectTurned);
  for(let i=0;i<R.length;i++)for(let j=i+1;j<R.length;j++){const a=R[i],b=R[j];
   if(a.x0<b.x1-.01&&b.x0<a.x1-.01&&a.z0<b.z1-.01&&b.z0<a.z1-.01)f.push('overlap: '+Q.items[i].id+' and '+Q.items[j].id);}
  const berth=Q.items.find(it=>it.rec.slice(-10)==='post_berth');
  if(!berth||R[Q.items.indexOf(berth)].z1<=0)f.push('the berth is not afloat');
  for(const h of Q.hulls)if(!berth||(berth.piece.hulls||[]).indexOf(h.id)<0)f.push('hull '+h.id+' has no berth');
  const ca=Q.items.find(it=>/post_cache$/.test(it.rec));
  if(!ca)f.push('no cache');else{const H=KCAMP.outlawHQ.holds(Q.goods,ca.piece.containers||[]);for(const x of H.over)f.push('cache: '+x.kg.toFixed(0)+' kg of '+x.good+' in containers for '+x.cap.toFixed(0));}
  for(const it of Q.items)if(/post_(chief|tent)$/.test(it.rec)){const top=3,dz=Q.lane-it.z,zs=Q.spit.z,eye=1.6;
   const line=eye+(top-eye)*(Q.lane-zs)/dz;   /* the sight line's height over the spit's crest */
   if(Math.abs(it.x)>Q.spit.len/2||rectTurned(it).z1>zs-Q.spit.d/2||line>Q.spit.h)f.push(it.id+' is in sight of the lane');}
  return f;
 }
 return{cove,audit,posts,post,auditPost,SITES,rectOf,rectTurned};
})();
if(typeof module!=='undefined')module.exports=LPCOVE;
