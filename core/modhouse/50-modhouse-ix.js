/* ================================================================= CORE: a shared interior helper for modular houses (KMODHOUSE.ix; PROPOSALS.md P5)
   [G data], opt-in. Every spec wrote the same interior code (bodies from storeys, a ground door at the door slot, a programme by
   wealth, stairs, the roof stair) and the same bugs came back in each (a door off its outline, a programme too big for its
   floor, an unreached room). A kit that opts in writes only what is its own: where a slot stands and what a part opens into.
   The item is a kits/interiors set item (kits/interiors/sets/README.md), as each spec's interior(H, E) returns today.

     KMODHOUSE.ix.levels(storeys, slab)        [{h}]: each storey's planned height, its floor at the drawn storey's floor
       storeys [{y, h}] bottom up; a storey's height runs to the next one's floor less the slab (the top one is its own h)
     KMODHOUSE.ix.body(o)                       one body: {id, poly, y, levels, wall, slab, roof, inset, doors: [], program: []}
       o: id ('house'), w, d, cx, cz (or poly), storeys [{y, h}], wall (0.4), slab (0.25), roof ('flat'), inset (true)
     KMODHOUSE.ix.onOutline(body, at, o)        a door's point snapped onto the body's outline, kept o.corner (0.6) m off a corner
     KMODHOUSE.ix.doors(H, body, o)             the doors the slots open: {doors, balconies, work}
       o.openOf(part, slot, H) -> null | {to: 'street' | 'shop' | 'workshop' | 'balcony' | 'yard', w}
       o.at(slot, H) -> {at: [x, z], level}    where the slot stands (the kit's frame; the helper snaps it onto the outline)
       a ground street door is a body door; a shop or workshop door is a street door whose room is the ground's work room
       (doors.work: 'shop' | 'workshop'); a yard door is to:'street' with its id '<H.id>.yard'; a balcony is to:'balcony' at its level
     KMODHOUSE.ix.program(H, table, o)          [[kinds a storey]]: the programme by wealth, order-free (world, seed, storey)
       table {<wealth>: {ground: [[kinds, w]...], upper: [[kinds, w]...], top?: [...], one?: [...] (a one-storey house)}}
       o: areas [m2 a storey], minArea (9: a storey keeps as many rooms as it has room for), work ('shop' | 'workshop': it heads
       the ground, the ground's home rooms move up a storey when the ground cannot hold both; a one-storey house keeps a cottage)
     KMODHOUSE.ix.roofAccess(E, item, spots, apply)   the first spot whose item E.fits (the planner, by the page's fit hook);
       apply(item, spot) -> a new item; none fits: the item with roofStair closed (a shut hut), never a stair that does not plan
     KMODHOUSE.ix.item(H, o)                    the set item: {key, set, name, culture, wealth, types, lot, bodies, rooms: [],
                                                units, residence, house}; o: key, set, culture, bodies, wealth01 ({poor: .2, ...})
     KMODHOUSE.ix.check(item)                   what is wrong before planning: a door off its outline, a body with no street door
                                                on its ground storey, a storey programme its area cannot hold: [] when sound (a body's flat
                                                list of kinds is one storey: KMODHOUSE.ix.storeysOfProgram) */
(function(){
 'use strict';
 const nz=(x,d)=>x==null?d:x;
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('./10-core-modhouse.js');
 const{r2,r3,rect}=KMH;
 const WEALTH01={poor:.2,middle:.5,rich:.8};
 function levels(st,slab){slab=slab==null?.25:slab;return st.map((s,i)=>({h:r2(i+1<st.length?st[i+1].y-s.y-slab:s.h)}));}
 function body(o){const st=o.storeys||[{y:0,h:3}];
  return{id:o.id||'house',poly:o.poly||rect(o.w,o.d,nz(o.cx,0),nz(o.cz,0)),y:st[0].y,levels:levels(st,o.slab),wall:o.wall==null?.4:o.wall,
   slab:o.slab==null?.25:o.slab,roof:o.roof||'flat',inset:o.inset==null?true:o.inset,doors:[],program:[]};}
 function bbox(B){const xs=B.poly.map(p=>p[0]),zs=B.poly.map(p=>p[1]);return[Math.min(...xs),Math.max(...xs),Math.min(...zs),Math.max(...zs)];}
 /* snap onto the nearest edge of the body's box (the bodies the helper makes are boxes), off the corners */
 function onOutline(B,at,o){const c=o&&o.corner!=null?o.corner:.6,[x0,x1,z0,z1]=bbox(B),x=at[0],z=at[1];
  const cl=(v,a,b)=>Math.max(a+c,Math.min(b-c,v));
  const e=[[Math.abs(z-z1),'s'],[Math.abs(z-z0),'n'],[Math.abs(x-x0),'w'],[Math.abs(x-x1),'e']].sort((a,b)=>a[0]-b[0])[0][1];
  return e==='s'?[r3(cl(x,x0,x1)),r3(z1)]:e==='n'?[r3(cl(x,x0,x1)),r3(z0)]:e==='w'?[r3(x0),r3(cl(z,z0,z1))]:[r3(x1),r3(cl(z,z0,z1))];}
 function offOutline(B,at){const[x0,x1,z0,z1]=bbox(B),x=at[0],z=at[1];
  const inX=x>=x0-1e-6&&x<=x1+1e-6,inZ=z>=z0-1e-6&&z<=z1+1e-6,ex=Math.min(Math.abs(x-x0),Math.abs(x-x1)),ez=Math.min(Math.abs(z-z0),Math.abs(z-z1));
  return inX&&inZ?Math.min(ex,ez):inZ?ex:inX?ez:Math.hypot(ex,ez);}
 function doors(H,B,o){const out={doors:[],balconies:[],work:null};
  for(const slot of Object.keys(H.slots).sort()){const op=o.openOf(H.slots[slot],slot,H);if(!op)continue;const s=o.at(slot,H);if(!s)continue;
   const w=nz(op.w,.95);
   if(op.to==='balcony'){out.balconies.push({slot,level:s.level,at:[r3(s.at[0]),r3(s.at[1])],w,to:'balcony'});continue;}
   if((s.level|0)!==0)continue;
   const at=onOutline(B,s.at,{corner:Math.max(.6,w/2+.1)});
   if(op.to==='yard'){out.doors.push({at,w,to:'street',id:H.id+'.yard'});continue;}
   if(op.to==='shop'||op.to==='workshop')out.work=out.work||op.to;
   out.doors.push({at,w,slot});}
  /* the street door first: the planner's first door takes the first room */
  out.doors.sort((a,b)=>(a.id?1:0)-(b.id?1:0));
  return out;}
 function program(H,table,o){o=o||{};const T=table[H.wealth];if(!T)throw new Error('KMODHOUSE.ix.program: no table for '+H.wealth);
  const n=o.storeys||(o.areas?o.areas.length:H.frame.storeys),minA=nz(o.minArea,9),P=[];
  const pick=(i,L)=>KMH.pickW(KRANDK().hash(H.world|0,H.seed,i+1),'ix.storey',L).slice();
  for(let i=0;i<n;i++){const L=n===1&&T.one?T.one:i===0?T.ground:i===n-1&&T.top?T.top:T.upper;P.push(pick(i,L));}
  if(o.work){if(n===1){P[0]=['cottage',o.work];}
   else{const home=P[0];P[0]=[o.work].concat(home.filter(k=>k==='store'||k==='kitchen').slice(0,1));
    const moved=home.filter(k=>k!=='store'&&k!=='kitchen');if(moved.length&&P[1].indexOf('living')<0&&P[1].indexOf('cottage')<0)P[1]=['cottage'].concat(P[1].slice(1));}}
  if(o.areas)for(let i=0;i<n;i++){const cap=Math.max(1,Math.floor(o.areas[i]/minA));if(P[i].length>cap)P[i]=P[i].slice(0,cap);}
  return P;}
 const KRANDK=()=>typeof KRAND!=='undefined'?KRAND:globalThis.KRAND;
 function roofAccess(E,item,spots,apply){for(const sp of spots){const it=apply(KMH.clone(item),sp);if(E.fits(it))return it;}
  const it=KMH.clone(item);it.roofStair=false;it.hut={closed:true};return it;}
 function item(H,o){o=o||{};const W=o.wealth01||WEALTH01;
  return{key:o.key||(o.set||'mod')+'@'+H.seed,set:o.set||'mod',name:o.name||('Modular house, '+H.wealth+' ('+H.frame.kind+')'),culture:o.culture||'generic',
   wealth:W[H.wealth]==null?.5:W[H.wealth],types:o.types||['single-family dwelling'],lot:[H.lot.w,H.lot.d],bodies:o.bodies,rooms:[],
   units:nz(o.units,1),residence:o.residence==null?true:o.residence,house:H.id,balconies:o.balconies||[]};}
 /* a programme is [[kinds] a storey]; a flat list of kinds (a one-level body's, as Shumari and Zeijani write it) is one storey */
 function storeysOfProgram(P){P=P||[];return P.length&&P.every(x=>typeof x==='string')?[P]:P;}
 function check(it){const bad=[];
  for(const B of it.bodies||[]){
   for(const d of B.doors||[]){const off=offOutline(B,d.at);if(off>.01)bad.push(B.id+': a door '+off.toFixed(2)+' m off its outline');}
   if(!(B.doors||[]).some(d=>d.to==null||d.to==='street'))bad.push(B.id+': no street door');
   const[x0,x1,z0,z1]=bbox(B),a=(x1-x0-2*(nz(B.wall,0)))*(z1-z0-2*(nz(B.wall,0)));
   const PG=storeysOfProgram(B.program);
   PG.forEach((L,i)=>{if(L.length*6>a)bad.push(B.id+': storey '+i+' holds '+L.length+' rooms in '+a.toFixed(1)+' m2');});
   if(PG.length!==(B.levels||[]).length)bad.push(B.id+': '+(B.program||[]).length+' storeys of programme for '+(B.levels||[]).length+' levels');}
  return bad;}
 KMH.ix={levels,body,onOutline,offOutline,doors,program,roofAccess,item,check,storeysOfProgram,WEALTH01};
 if(typeof module!=='undefined')module.exports=KMH;
})();
