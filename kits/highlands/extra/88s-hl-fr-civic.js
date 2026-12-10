/* ================================================================= HIGHLANDS FRONTIER: the civic buildings (HLFRCIVIC)
   [G data]: plain records in, NBHULK.P primitives out; no three.js, no DOM. kits/highlands/PLAN-FRONTIER.md section 6 and step
   HF3: the four fixed plans a frontier settlement shares.
     waystation   a rich dvor in Iziz trim (its post veranda on the road) with a Jimjam brick stove stack, and a stable range
                  of stalls under one reed roof along the yard's west side, for the old Izani road's carts
     muster       a Free Clan company's koshki tower and its low range, the bell on its frame and the flagstaff in front
     shrine       the shrine grove: the Pantheon's carved pillars and split basalt columns in a ring round a kapliczka, the
                  poplars planted round it
     mill         the post mill: the trestle on a basalt plinth, the body on its post, four sails, the tail pole; the
                  basin's wind (median 228 W/m2) turns it
   The two buildings with rooms are HLFR_MOD houses (88p) chosen by a search in seed order, so their rooms, walls, doors and
   furnishing are the homesteads' (88q, 88r, 94f); the grove and the mill are open structures, with no rooms (a mill body's
   floor is a work platform reached by its ladder, kits/interiors/sets/README.md: "skip").
     HLFRCIVIC.civic(kind, seed) -> {kind, seed, key, house: HLFR_MOD record | null, lot: {w, d}, shift: {x, z}}
     HLFRCIVIC.plan(C) -> {prims, lot: {x0, x1, z0, z1}, tris, leaves, cuts, house}    HLFRCIVIC.KINDS, HLFRCIVIC.LOT */
const HLFRCIVIC=(function(){
 'use strict';
 const NB=typeof NBHULK!=='undefined'?NBHULK:require('../../north-basin/src/40-nb-hulk-record.js');
 const M=typeof HLFR_MOD!=='undefined'?HLFR_MOD:require('./88p-hl-fr-mod-record.js');
 const PL=typeof HLFRPLAN!=='undefined'?HLFRPLAN:require('./88q-hl-fr-mod-plan.js');
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const P=NB.P,PI=Math.PI,r3=x=>Math.round(x*1000)/1000,u=(s,n)=>NB.u(s,n,0);
 const KINDS=['waystation','muster','shrine','mill'];
 /* the lots: a house's (rich, 30 x 28) widened for what the civic plan adds; the open structures' own */
 const LOT={waystation:{w:40,d:28},muster:{w:30,d:34},shrine:{w:18,d:18},mill:{w:14,d:14}};
 const CAP=24000;
 /* the house of a civic plan: the first in seed order that is what the plan needs */
 const WANT={
  waystation:{o:{wealth:'rich',lean:'iziz',occupant:'farmer'},ok:H=>H.frame.kind==='dvor'&&Object.values(H.slots).includes('dr_veranda')&&Object.values(H.slots).includes('fl_stack')},
  muster:{o:{wealth:'rich',occupant:'veteran',ground:'basalt'},ok:H=>H.frame.kind==='koshki'&&H.frame.cells.length>=3}
 };
 function civic(kind,seed){
  if(KINDS.indexOf(kind)<0)throw new Error('HLFRCIVIC.civic: no kind '+kind);
  seed=seed>>>0;const C={kind,seed,key:'hl_fr_civic_'+kind+'@'+seed,house:null,lot:Object.assign({},LOT[kind]),shift:{x:0,z:0}};
  const W=WANT[kind];
  if(W){for(let i=0;i<4000&&!C.house;i++){const H=M.house(Object.assign({seed:KMH.seedFor(seed,KINDS.indexOf(kind),i)},W.o));if(W.ok(H))C.house=H;}
   if(!C.house)throw new Error('HLFRCIVIC.civic: no '+kind+' house in 4000 seeds');
   /* the house's lot sits east (waystation) or north (muster) in the civic lot */
   C.shift=kind==='waystation'?{x:(C.lot.w-C.house.lot.w)/2,z:0}:{x:0,z:-(C.lot.d-C.house.lot.d)/2};}
  return C;
 }
 function moved(ps,dx,dz){for(const p of ps){p.x=r3(p.x+dx);p.z=r3(p.z+dz);}return ps;}
 /* a pitched roof over w x d at y, ridge along x (thin slabs, the homesteads' roofs) */
 function roof(m,x,y,z,w,d,deg,out){const half=d/2+.3,a=deg*PI/180,rise=half*Math.tan(a),sl=Math.hypot(half,rise);
  for(const s of[-1,1])out.push(P.box(m,x,y+rise/2-.08,z+s*half/2,w+.4,.16,sl,0,{rx:s*a}));return y+rise;}
 const DRAW={
  waystation(C,L,out){   /* the stable range: stalls under a reed roof along the west side, open to the yard */
   const x0=L.x0+.8,x1=x0+4.2,z0=L.z0+2,z1=L.z1-3,h=2.4;
   for(let z=z0;z<=z1+1e-6;z+=(z1-z0)/6){out.push(P.box('poplar',x1-.1,0,z,.18,h,.18,0),P.box('poplar',x0+.1,0,z,.18,h+.6,.18,0));
    if(z<z1-1e-6)out.push(P.box('hl:wood',(x0+x1)/2-.4,0,z+.04,3.2,1.4,.08,0,{c:'#6a5038'}));}
   out.push(P.box('rammed',x0,0,(z0+z1)/2,.4,h+.6,z1-z0,0));
   out.push(P.box('reed',(x0+x1)/2,h+.3,(z0+z1)/2,5.0,.16,z1-z0+.6,0,{rx:0}),P.box('reed',(x0+x1)/2,h+.46,(z0+z1)/2,4.2,.14,z1-z0+.4,0));
   for(let z=z0+1.2;z<z1;z+=2.6)out.push(P.box('poplar',x1+.6,0,z,1.8,.5,.5,0,{c:'#5a4632'}));   /* the troughs */
   /* the waystation's board on the road */
   out.push(P.box('poplar',L.x1-3,0,L.z1-.9,.16,2.6,.16,0),P.box('hl:woodV',L.x1-3,2.0,L.z1-.82,1.6,.6,.06,0,{c:'#d9772e'}));
  },
  muster(C,L,out){   /* the bell on its frame and the flagstaff, in front of the gate */
   const z=L.z1-2.2;
   for(const s of[-1,1])out.push(P.box('basalt',-4+s*.9,0,z,.35,3.2,.35,0,{c:'#77726a'}));
   out.push(P.box('hl:logs',-4,3.2,z,2.4,.3,.3,0),P.cyl('brass',-4,2.3,z,.7,.8,0),P.hip('hl:shingle',-4,3.5,z,2.8,.7,1.0,0));
   out.push(P.cyl('poplar',4,0,z,.16,8,0),P.box('orange',4.55,6.9,z,1.1,.7,.03,0,{c:'#9a3426'}));
   out.push(P.box('rammed',0,0,L.z1-3.4,14,.05,4.8,0,{c:'#8a7a60'}));   /* the drill ground, beaten earth */
  },
  shrine(C,L,out){
   const s=C.seed,n=8,R=4.6;
   for(let i=0;i<n;i++){const a=i*2*PI/n+PI/n,x=R*Math.sin(a),z=R*Math.cos(a);
    if(i%2){out.push(P.box('basalt',x,0,z,.5,2.6+.6*u(s,'col'+i),.5,a+PI/6,{c:'#77726a'}));continue;}
    out.push(P.box('hl:woodV',x,0,z,.34,2.9,.34,a,{c:'#7a5a3a'}),P.box('hl:woodV',x,2.9,z,.5,.3,.5,a,{c:'#c89a40'}),P.hip('hl:shingle',x,3.2,z,.7,.4,.7,a));}
   /* the kapliczka: a stone foot, the post, the little roofed house of the image */
   out.push(P.box('basalt',0,0,0,1.4,.5,1.4,0,{c:'#8a857c'}),P.box('hl:woodV',0,.5,0,.3,1.6,.3,0),P.box('hl:wood',0,2.1,0,.8,.8,.6,0,{c:'#7a5a3a'}),
    P.hip('hl:shingle',0,2.9,0,1.2,.7,1.0,0),P.box('orange',0,2.25,.31,.4,.5,.02,0,{c:'#c89a40'}));
   for(let i=0;i<10;i++){const a=i*2*PI/10,x=7.4*Math.sin(a),z=7.4*Math.cos(a);   /* the poplars round the grove */
    out.push(P.cyl('poplar',x,0,z,.3,2.4,0),P.cyl('turf',x,2.4,z,1.1,4.2+1.2*u(s,'pop'+i),0,{c:'#5a6a2c'}));}
   out.push(P.cyl('rammed',0,0,0,10.4,.04,0,{c:'#8a7a60'}));
  },
  mill(C,L,out){
   const ry=(u(C.seed,'wind')-.5)*.6,h=4.2;   /* the mill faces the prevailing wind, within a few degrees */
   out.push(P.box('basalt',0,0,0,3.6,.6,3.6,0,{c:'#8a857c'}));
   for(const [dx,dz] of[[-1,0],[1,0],[0,-1],[0,1]]){const q=P.at(0,0,dx*1.6,dz*1.6,PI/4);out.push(P.box('poplar',q[0],.6,q[1],.22,2.2,.22,0));}
   out.push(P.box('hl:logs',0,.6,0,3.4,.3,.3,PI/4),P.box('hl:logs',0,.6,0,3.4,.3,.3,-PI/4),P.cyl('hl:logs',0,.6,0,.5,h-.6,0));
   /* the body: a boarded box on the post, its roof, the ladder and tail pole behind */
   out.push(P.box('hl:wood',0,h,0,2.6,3.2,3.4,ry,{c:'#8a7050'}),P.hip('hl:shingle',0,h+3.2,0,2.9,1.2,3.7,ry));
   /* the tail pole from the ground behind, leaning up to the body (turning the mill to the wind), and the steps beside it */
   const tail=P.at(0,0,0,-3.0,ry),step=P.at(0,0,.9,-2.6,ry);
   out.push(P.box('poplar',tail[0],0,tail[1],.2,4.6,.2,ry,{rx:.55}),P.box('hl:wood',step[0],0,step[1],.7,3.4,.08,ry,{rx:.5,c:'#6a5038'}));
   /* the four sails on the windshaft, a cross in the face's plane */
   const f=P.at(0,0,0,1.9,ry),hub=h+2.2;out.push(P.cyl('hl:logs',f[0],hub-.25,f[1],.5,.5,ry,{rx:PI/2}));
   const s1=P.at(f[0],f[1],0,.25,ry);out.push(P.box('hl:wood',s1[0],hub-5.2,s1[1],.9,10.4,.06,ry,{c:'#d8cdb0'}));
   const s2=P.at(f[0],f[1],0,.3,ry);out.push(P.box('hl:wood',s2[0],hub-.45,s2[1],10.4,.9,.06,ry,{c:'#d8cdb0'}));
  }
 };
 function plan(C){
  const L={x0:-C.lot.w/2,x1:C.lot.w/2,z0:-C.lot.d/2,z1:C.lot.d/2};let base={prims:[],leaves:[],cuts:[]};
  if(C.house){base=PL.plan(C.house);moved(base.prims,C.shift.x,C.shift.z);}
  const out=base.prims.slice(),extra=[];DRAW[C.kind](C,L,extra);
  for(const p of extra)if(p.y<0)p.y=0;
  out.push(...extra);
  return{prims:out,lot:L,tris:NB.tris(out),leaves:out.filter(p=>p.leaf),cuts:base.cuts,house:C.house};
 }
 return{civic,plan,KINDS,LOT,CAP};
})();
if(typeof module!=='undefined')module.exports=HLFRCIVIC;
