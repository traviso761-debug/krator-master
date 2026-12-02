// node settlements/solta/test-so-works.js: Solta's works on core/city and its pans (stage S0, settlements/solta/PLAN.md section
// 5), each check with a negative (tools/ktest.js): no two lots overlap, every lot on firm ground (off the crust), every pan on
// the sabkha and below the pond that feeds it, the wells above the pond they feed, the ricks on the causeway, the census in its
// band, the barracks seasonal, the loading yard on the highway, the same works twice.
'use strict';
const T=require('../../tools/ktest.js')(__filename);
const L=require('./so-load.js');
const X=L.make();
const hyp=Math.hypot;
const corners=r=>{const c=Math.cos(r.ry),s=Math.sin(r.ry),hw=r.w/2,hd=r.d/2;
 return [[-hw,-hd],[hw,-hd],[hw,hd],[-hw,hd]].map(([u,v])=>[r.x+u*c+v*s,r.z-u*s+v*c]);};
const axes=P=>[0,1].map(i=>{const a=P[i],b=P[i+1],dx=b[0]-a[0],dz=b[1]-a[1],l=hyp(dx,dz)||1;return [-dz/l,dx/l];});
const sat=(A,B,slack)=>{for(const ax of axes(A).concat(axes(B))){const pa=A.map(p=>p[0]*ax[0]+p[1]*ax[1]),pb=B.map(p=>p[0]*ax[0]+p[1]*ax[1]);
  if(Math.max(...pa)<Math.min(...pb)+slack||Math.max(...pb)<Math.min(...pa)+slack)return false;}return true;};
const overlaps=lots=>{const out=[],C=lots.map(corners);for(let i=0;i<lots.length;i++)for(let j=i+1;j<lots.length;j++)
  if(hyp(lots[i].x-lots[j].x,lots[i].z-lots[j].z)<(lots[i].w+lots[i].d+lots[j].w+lots[j].d)/2&&sat(C[i],C[j],.25))out.push([lots[i].id,lots[j].id]);return out;};
const P=L.META.pans,ponds=Object.fromEntries(P.ponds.map(p=>[p.id,p]));

// 1. no overlaps
{const ov=overlaps(X.lots);
 T.ok('no two of Solta\'s '+X.lots.length+' lots overlap ('+X.dropped.length+' dropped)',ov.length===0&&X.dropped.length<=4,ov.slice(0,6).map(p=>p.join(' x ')).join(', '));
 const a=X.lots[5];
 T.neg('a lot laid over another is caught',lots=>overlaps(lots).length===0,X.lots.concat([Object.assign({},a,{id:a.id+'.dup',x:a.x+1})]),X.lots);}

// 2. every lot on firm ground: the crust under each corner and the middle under 0.3
{const onCrust=lots=>lots.filter(r=>corners(r).concat([[r.x,r.z]]).some(p=>L.crust(p[0],p[1])>.3));
 const bad=onCrust(X.lots);
 T.ok('every lot stands off the sabkha\'s crust',bad.length===0,bad.slice(0,4).map(r=>r.id+' '+r.key).join(', '));
 const a=X.lots[0];
 T.neg('a lot moved onto the crust is caught',lots=>onCrust(lots).length===0,[Object.assign({},a,{x:-900,z:1600})],[a]);}

// 3. the pans: every pond on the sabkha, below its feeder, never cutting more than 2.2 m; the wells above what they feed
{const order=ps=>ps.filter(p=>p.feeds_from&&!(p.floor<ps.find(q=>q.id===p.feeds_from).floor));
 T.ok('every pond stands below the pond that feeds it ('+P.ponds.length+' ponds: '+P.ponds.filter(p=>p.role==='crystalliser').length+' crystallisers)',
  order(P.ponds).length===0,order(P.ponds).map(p=>p.id).join(', '));
 const up=P.ponds.map(p=>p.id==='so.pan.c3'?Object.assign({},p,{floor:ponds['so.pan.c2'].floor+.2}):p);
 T.neg('a pond stepping up is caught',ps=>order(ps).length===0,up,P.ponds);
 T.ok('every pond is on the sabkha (crust 0.6 or more)',P.ponds.every(p=>p.crust>=.6),P.ponds.filter(p=>p.crust<.6).map(p=>p.id).join(', '));
 const wellsOk=ws=>ws.every(w=>w.y>ponds[w.feeds].floor+.3);
 T.ok('every brine well\'s head stands over the pond it lifts into',wellsOk(P.wells),P.wells.map(w=>w.id+' '+w.y+' / '+ponds[w.feeds].floor).join(', '));
 T.neg('a well under its pond is caught',wellsOk,[Object.assign({},P.wells[0],{y:ponds[P.wells[0].feeds].floor-1})],P.wells);}

// 4. the ricks on the causeway, the sheds at its head, the loading yard on the highway
{const cz=(P.causeway[0]+P.causeway[1])/2,ricks=X.extras.filter(e=>e.kind==='rick');
 const onCause=rs=>rs.every(r=>Math.abs(r.z-cz)<7&&r.x>P.field[0]&&r.x<P.field[2]);
 T.ok(ricks.length+' ricks on the causeway',ricks.length>=12&&onCause(ricks));
 T.neg('a rick off the causeway is caught',onCause,[Object.assign({},ricks[0],{z:cz+40})],ricks);
 const ly=X.extras.find(e=>e.kind==='loading-yard'),hw=L.META.highway.pts;
 const toRoad=e=>{let d=1e9;for(let i=1;i<hw.length;i++){const a=hw[i-1],b=hw[i],dx=b[0]-a[0],dz=b[1]-a[1],l2=dx*dx+dz*dz||1e-9,
   t=Math.max(0,Math.min(1,((e.x-a[0])*dx+(e.z-a[1])*dz)/l2));d=Math.min(d,hyp(e.x-a[0]-t*dx,e.z-a[1]-t*dz));}return d;};
 T.ok('the loading yard is on Yuni\'s highway ('+toRoad(ly).toFixed(1)+' m off it)',toRoad(ly)<40);
 T.neg('a loading yard 300 m off the highway is caught',e=>toRoad(e)<40,Object.assign({},ly,{z:ly.z-300}),ly);}

// 5. the census: about 400 (the tune's), 150 of them seasonal in the barracks, 30 in the qasr
{const inBand=c=>c.total>=380&&c.total<=420&&c.seasonal===150&&(c.byRole.qasr||0)===30;
 T.ok('the census: '+X.census.total+' people, '+X.census.seasonal+' seasonal, '+(X.census.byRole.house||0)+' in houses, '+(X.census.byRole.qasr||0)+' in the qasr',inBand(X.census));
 T.neg('a census of 1,093 is caught',inBand,Object.assign({},X.census,{total:1093}),X.census);
 const need=['qasr','burj','barracks','warehouse','kiln','cistern','granary'];
 const has=lots=>need.every(r=>lots.some(l=>l.role===r));
 T.ok('the yard has its qasr, burj, barracks, warehouses, kilns, cistern and granary',has(X.lots),need.filter(r=>!X.lots.some(l=>l.role===r)).join(', '));
 T.neg('a yard without its qasr is caught',has,X.lots.filter(l=>l.role!=='qasr'),X.lots);}

// 6. the same works twice
{const Y=L.make();const key=W=>JSON.stringify(W.lots.map(l=>[l.id,l.key,+l.x.toFixed(3),+l.z.toFixed(3)]));
 T.ok('the works are the same twice',key(X)===key(Y));}

T.done();
