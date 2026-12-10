/* ================================================================= NORTH BASIN: the boat graveyard (NBGRAVE)
   [G data]: plain records and pure functions on core/rand (KRAND), order-free; no three.js, no DOM. Travis (2026-12-09): "use
   the dambasins hulks to design a boat graveyard". The lake's working boats (biomes/dambasins/src/50-db-wrecks.js, DBW: trawler,
   coaster, barge, tug, whole, snapped, in pieces or half sunk) left where the water left them, after the Aral Sea's ship
   cemeteries: the boats grounded line by line on the strandlines as the lake shrank, the oldest lines (nearest the old shore)
   the most broken and the deepest in the silt, the newest still whole; the dredged channel to the old port lined with the hulls
   that were moored there when it ran dry; and at the channel's head the breakers' yard, where the whole hulls were dragged
   together and the free town of Boatmurder lives in them (kits/dilihan/extra/88v-dil-boatmurder.js fits the town into that
   pile and its ring of settlers; this module keeps the field clear of it).

   NBGRAVE.graveyard(o) -> {id, seed, field: [wreck], lines: [{z, age}], channel: {x, z0, z1, w}, clear: {x, z, r}, census}
     o: {seed, clear: {x, z, r} the town's ground (default the origin, 240 m), x0, x1, z0, z1 the field (default -420..420,
     -360..440: the old water at +z), spacing [min, max] along a line (default 42..84 m)}
     wreck: a DBW record ({id, kind, state, x, z, h, heading, L, B, H, bury, list, snap, gap, turn, rot, seed}), so the page
     draws each with DBW.draw and Godot reads the same list. heading: the bow's direction (sin h, cos h).
   NBGRAVE.check(G) -> faults: a wreck on the town's ground, two wrecks on one another, a wreck outside the field. */
const NBGRAVE=(function(){
 'use strict';
 const KR=()=>{if(typeof KRAND==='undefined')throw new Error('NBGRAVE: core/rand (KRAND) is not loaded');return KRAND;};
 const u=(h,k)=>{const K=KR();return K.unit(K.hash(h,k));};
 const lerp=(a,b,t)=>a+(b-a)*t,r2=x=>Math.round(x*100)/100;
 /* the kinds' sizes and how common each is: DBW's table (50-db-wrecks.js KINDS), copied so this runs without the page */
 const KINDS={trawler:{L:[24,42],B:[6.5,9],H:[4,5.5],w:4},coaster:{L:[48,82],B:[9,13],H:[6,8],w:3},barge:{L:[30,60],B:[8,12],H:[3,4],w:2},
  tug:{L:[18,28],B:[6,8],H:[3.5,4.5],w:1}};
 const pickW=(list,t)=>{let s=0;for(const e of list)s+=e[1];let a=t*s;for(const e of list){if(a<e[1])return e[0];a-=e[1];}return list[list.length-1][0];};
 const KW=Object.keys(KINDS).map(k=>[k,KINDS[k].w]);
 /* the state by a line's age (0 the newest, 1 the oldest): the old lines broken up and sunk, the new ones whole */
 const stateMix=age=>[['whole',lerp(.6,.12,age)],['snapped',.22],['pieces',lerp(.06,.3,age)],['buried',lerp(.1,.4,age)]];
 /* a hull as disks along its keel (for spacing) */
 function disks(w,pad){const n=Math.max(3,Math.ceil(w.L/(w.B*.9))),o=[],fx=Math.sin(w.heading),fz=Math.cos(w.heading),
   ext=w.state==='snapped'?w.gap/2:w.state==='pieces'?w.L*.35:0;
  for(let i=0;i<n;i++){const t=(i+.5)/n-.5,a=t*(w.L+2*ext);o.push([w.x+fx*a,w.z+fz*a,w.B*.6+pad]);}return o;}
 const hit=(A,B)=>A.some(a=>B.some(b=>Math.hypot(a[0]-b[0],a[1]-b[1])<a[2]+b[2]));
 function wreck(h,id,kind,state,x,z,heading){const K=KINDS[kind];
  return{id,kind,state,x:r2(x),z:r2(z),h:0,heading:r2(heading),L:r2(lerp(K.L[0],K.L[1],u(h,7))),B:r2(lerp(K.B[0],K.B[1],u(h,8))),H:r2(lerp(K.H[0],K.H[1],u(h,9))),
   bury:r2(state==='buried'?lerp(.5,.78,u(h,10)):state==='pieces'?lerp(.3,.55,u(h,10)):lerp(.04,.24,u(h,10))),
   list:r2((state==='buried'?lerp(.15,.42,u(h,11)):lerp(.04,.22,u(h,11)))*(u(h,12)<.5?-1:1)),
   snap:r2(lerp(.38,.62,u(h,13))),gap:r2(lerp(3,18,u(h,14))),turn:r2((u(h,15)-.5)*.9),rot:r2(lerp(.05,.2,u(h,16))),seed:h};}

 function graveyard(o){o=o||{};const K=KR(),seed=(o.seed==null?1:o.seed)>>>0;
  const clear=Object.assign({x:0,z:0,r:240},o.clear||{}),x0=o.x0==null?-420:o.x0,x1=o.x1==null?420:o.x1,z0=o.z0==null?-360:o.z0,z1=o.z1==null?440:o.z1;
  const sp=o.spacing||[42,84],field=[],placed=[];
  const fits=w=>{const D=disks(w,3);if(D.some(d=>Math.hypot(d[0]-clear.x,d[1]-clear.z)<clear.r+d[2]))return false;
   if(D.some(d=>d[0]<x0||d[0]>x1||d[1]<z0||d[1]>z1))return false;return !placed.some(P=>hit(P,D));};
  const put=w=>{if(!fits(w))return false;placed.push(disks(w,3));field.push(w);return true;};
  /* the channel: from the town's water side to the old lake, its banks lined with the hulls moored there, bows along it */
  const channel={x:clear.x,z0:clear.z+clear.r*.8,z1:z1,w:28};
  for(const side of[-1,1])for(let i=0,z=channel.z0+18;z<channel.z1-20;i++){const h=K.hash(seed,'channel',side,i);
   const kind=pickW(KW,u(h,4)),state=pickW([['whole',.7],['snapped',.2],['buried',.1]],u(h,5));
   const w=wreck(h,'grave:ch:'+(side<0?'w':'e')+':'+i,kind,state,0,0,u(h,6)<.5?0:Math.PI);
   w.x=r2(channel.x+side*(channel.w/2+w.B*.6+lerp(0,4,u(h,17))));w.z=r2(z+w.L/2);put(w);z+=w.L+lerp(6,20,u(h,18));}
  /* the strandlines: the oldest nearest the old shore (-z), each grounded boat bow to the water or lying along the line */
  const lines=[];const NL=o.lines==null?6:o.lines;
  for(let k=0;k<NL;k++){const z=lerp(z0+40,z1-60,k/(NL-1)),age=1-k/(NL-1);lines.push({z:r2(z),age:r2(age)});
   for(let i=0,x=x0+lerp(10,40,u(K.hash(seed,'line',k),1));x<x1-10;i++){const h=K.hash(seed,'line',k,i);
    const kind=pickW(KW,u(h,4)),state=pickW(stateMix(age),u(h,5)),along=u(h,3)<.3;
    const hd=along?(u(h,6)<.5?Math.PI/2:-Math.PI/2)+(u(h,19)-.5)*.4:(u(h,6)-.5)*1.0;
    const w=wreck(h,'grave:l'+k+':'+i,kind,state,x,z+(u(h,2)-.5)*36,hd);
    if(Math.abs(w.x-channel.x)<channel.w/2+w.L*.6&&w.z>channel.z0-10){x+=lerp(sp[0],sp[1],u(h,1));continue;}   // the channel kept open
    put(w);x+=lerp(sp[0],sp[1],u(h,1));}}
  const n={};for(const w of field)n[w.state]=(n[w.state]||0)+1;
  return{id:'graveyard@'+seed,seed,field,lines,channel,clear,census:{wrecks:field.length,byState:n}};}

 function check(G){const out=[],D=G.field.map(w=>disks(w,0));
  G.field.forEach((w,i)=>{if(D[i].some(d=>Math.hypot(d[0]-G.clear.x,d[1]-G.clear.z)<G.clear.r))out.push(w.id+' on the town\'s ground');
   for(let j=i+1;j<G.field.length;j++)if(hit(D[i],D[j]))out.push(w.id+' on '+G.field[j].id);});
  return out;}
 return{KINDS,graveyard,check,disks};
})();
if(typeof module!=='undefined')module.exports=NBGRAVE;
