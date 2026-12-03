// node settlements/esper/test-es-town.js: Esper's layout on core/city (stage E0, settlements/esper/PLAN.md section 5), each check
// with a negative (tools/ktest.js): no two lots overlap, every lot inside the wall and off the streets, every lot on ground it
// can stand on, every gate on an avenue, the wall built on the raiders' side, the census in its band, the serai's fired range,
// the burnt gardens north-east only, the fields outside the wall and under the leat, the same town twice.
'use strict';
const T=require('../../tools/ktest.js')(__filename);
const L=require('./es-load.js');
const X=L.make();
const hyp=Math.hypot;
/* a lot's corners in the pin's frame: ry a rotation about +y as three.js and Godot take it (local x to (cos, -sin), z to (sin, cos)) */
const corners=r=>{const c=Math.cos(r.ry),s=Math.sin(r.ry),hw=r.w/2,hd=r.d/2;
 return [[-hw,-hd],[hw,-hd],[hw,hd],[-hw,hd]].map(([u,v])=>[r.x+u*c+v*s,r.z-u*s+v*c]);};
const axes=P=>[0,1].map(i=>{const a=P[i],b=P[i+1],dx=b[0]-a[0],dz=b[1]-a[1],l=hyp(dx,dz)||1;return [-dz/l,dx/l];});
const sat=(A,B,slack)=>{for(const ax of axes(A).concat(axes(B))){const pa=A.map(p=>p[0]*ax[0]+p[1]*ax[1]),pb=B.map(p=>p[0]*ax[0]+p[1]*ax[1]);
  if(Math.max(...pa)<Math.min(...pb)+slack||Math.max(...pb)<Math.min(...pa)+slack)return false;}return true;};
const overlaps=lots=>{const out=[],C=lots.map(corners);for(let i=0;i<lots.length;i++)for(let j=i+1;j<lots.length;j++)
  if(hyp(lots[i].x-lots[j].x,lots[i].z-lots[j].z)<(lots[i].w+lots[i].d+lots[j].w+lots[j].d)/2&&sat(C[i],C[j],.25))out.push([lots[i].id,lots[j].id]);return out;};
const inPoly=(p,P)=>{let c=false;for(let i=0,j=P.length-1;i<P.length;j=i++){const a=P[i],b=P[j];
  if((a[1]>p[1])!==(b[1]>p[1])&&p[0]<(b[0]-a[0])*(p[1]-a[1])/((b[1]-a[1])||1e-9)+a[0])c=!c;}return c;};
const segD=(p,a,b)=>{const dx=b[0]-a[0],dz=b[1]-a[1],l2=dx*dx+dz*dz||1e-9,t=Math.max(0,Math.min(1,((p[0]-a[0])*dx+(p[1]-a[1])*dz)/l2));return hyp(p[0]-a[0]-t*dx,p[1]-a[1]-t*dz);};

// 1. no overlaps
{const ov=overlaps(X.lots);
 T.ok('no two of Esper\'s '+X.lots.length+' lots overlap ('+X.dropped.length+' dropped for crossing a neighbour)',ov.length===0&&X.dropped.length<=8,ov.slice(0,6).map(p=>p.join(' x ')).join(', '));
 const a=X.lots[5],dup=Object.assign({},a,{id:a.id+'.dup',x:a.x+1});
 T.neg('a lot laid one metre off another is caught',ls=>overlaps(ls).length===0,X.lots.concat([dup]),X.lots);}
// 2. inside the wall, off the streets (a lot's corners inside the zone; its box clear of every way's carriageway)
{const off=lots=>lots.filter(r=>!corners(r).every(p=>inPoly(p,X.zone))||X.ways.some(w=>{
   for(let i=1;i<w.pts.length;i++)if(segD([r.x,r.z],w.pts[i-1],w.pts[i])<w.w/2+Math.min(r.w,r.d)/2-1.2)return true;return false;}));
 const bad=off(X.lots);
 T.ok('every lot inside the wall and off the carriageways',bad.length===0,bad.slice(0,6).map(r=>r.id+' '+r.key).join(', '));
 T.neg('a lot set down on the market avenue is caught',ls=>off(ls).length===0,X.lots.concat([Object.assign({},X.lots[0],{id:'x',x:X.ways[0].pts[1][0],z:X.ways[0].pts[1][1]})]),X.lots);}
// 3. the ground: no lot's corners more than 2.2 m apart in height (the kits' plinths and core/city's pads take it)
{const span=r=>{const h=corners(r).map(p=>L.ground(p[0],p[1]));return Math.max(...h)-Math.min(...h);};
 const steep=X.lots.filter(r=>span(r)>2.2),worst=Math.max(...X.lots.map(span));
 T.ok('every lot stands on ground it can take (corner spread at most 2.2 m; worst '+worst.toFixed(2)+' m)',steep.length===0,steep.map(r=>r.id).join(', '));
 T.neg('a lot on the wall\'s steep outer bank is caught',ls=>ls.every(r=>span(r)<=2.2),[Object.assign({},X.lots[0],{w:120,d:120})],X.lots);}
// 4. every gate on an avenue, and on the wall
{const onAv=gs=>gs.every(g=>X.ways.some(w=>w.cls==='avenue'&&hyp(w.pts[w.pts.length-1][0]-g.x,w.pts[w.pts.length-1][1]-g.z)<14));
 T.ok('each of the three gates ends an avenue',onAv(X.gates)&&X.gates.length===3,X.gates.map(g=>g.name).join(', '));
 T.neg('a gate with no street to it is caught',onAv,X.gates.concat([{name:'nowhere',x:999,z:999}]),X.gates);}
// 5. the wall built on the raiders' side (north and east), scaffolded on the other two
{const side=w=>{const m=[(w.a[0]+w.b[0])/2,(w.a[1]+w.b[1])/2];return ES_TOWN.raiderSide(m[0],m[1])?'raiders':'other';};
 const share=ws=>{const r=ws.filter(w=>side(w)==='raiders'),o=ws.filter(w=>side(w)==='other');
  return {r:r.filter(w=>w.built).length/r.length,o:o.filter(w=>w.built).length/o.length};};
 const s=share(X.wall);
 T.ok('the wall is built where it faces the raiders ('+(s.r*100).toFixed(0)+' % built north and east, '+(s.o*100).toFixed(0)+' % south and west)',s.r>.95&&s.o<.05);
 T.neg('a wall built evenly all round has not answered the raids',ws=>{const q=share(ws);return q.r>.95&&q.o<.05;},X.wall.map(w=>Object.assign({},w,{built:true})),X.wall);}
// 6. the census: 700-900 permanent (the houses' households and the refugees), every lot with its people
{const c=X.census;
 T.ok('Esper holds '+c.permanent+' permanent people ('+c.people+' in houses, '+c.refugees+' refugees in tents) in '+c.buildings+' buildings',c.permanent>=700&&c.permanent<=900);
 T.neg('a town of 3,400 is not the owner\'s 500-1000',n=>n>=700&&n<=900,3410,c.permanent);}
// 7. the raids on the ground: the serai's east range fired, the burnt gardens all north-east
{const serai=X.lots.find(r=>r.key==='ds_jabal_caravanserai'),burnt=X.fields.filter(f=>f.burnt);
 const ne=f=>f.x-X.centre[0]>-60&&f.z-X.centre[1]<40;
 T.ok('the serai\'s east range is fired and '+burnt.length+' garden plots are burnt, every one on the raiders\' side',!!(serai&&serai.damage)&&burnt.length>=6&&burnt.every(ne));
 T.neg('a burnt plot by the river gate is not where the raiders came',fs=>fs.filter(f=>f.burnt).every(ne),X.fields.concat([{burnt:true,x:-200,z:200}]),X.fields);}
// 8. the fields outside the wall and watered from the leat by gravity (each plot under the leat's water at its nearest point)
{const LV=L.META.leat.pts,lv=(x,z)=>{let b=1e18,v=0;for(const p of LV){const d=hyp(p[0]-x,p[1]-z);if(d<b){b=d;v=p[2];}}return v;};
 const out=fs=>fs.every(f=>!inPoly([f.x,f.z],X.zone)&&L.ground(f.x,f.z)<=lv(f.x,f.z)-.5);
 T.ok(X.fields.length+' plots, all outside the wall and below the leat',out(X.fields)&&X.fields.length>=60);
 T.neg('a plot above the leat has no water',out,X.fields.concat([{x:0,z:-900}]),X.fields);}
// 10. every house faces a street: its front (local +z) within 45 degrees of the way toward its nearest street
{const near=(x,z)=>{let b=1e9,q=null;for(const w of X.ways)for(let i=1;i<w.pts.length;i++){const a=w.pts[i-1],c=w.pts[i],dx=c[0]-a[0],dz=c[1]-a[1],l2=dx*dx+dz*dz||1e-9,
   t=Math.max(0,Math.min(1,((x-a[0])*dx+(z-a[1])*dz)/l2)),px=a[0]+t*dx,pz=a[1]+t*dz,d=hyp(x-px,z-pz);if(d<b){b=d;q=[px-x,pz-z];}}return q;};
 const facing=ls=>ls.filter(r=>{const q=near(r.x,r.z),l=hyp(q[0],q[1])||1;return (Math.sin(r.ry)*q[0]+Math.cos(r.ry)*q[1])/l>.7;}).length/ls.length;
 const f=facing(X.lots);
 T.ok('the buildings face their streets ('+(f*100).toFixed(0)+' % within 45 degrees)',f>.9);
 T.neg('a town turned half round has its backs to its streets',ls=>facing(ls)>.9,X.lots.map(r=>Object.assign({},r,{ry:r.ry+Math.PI})),X.lots);}
// 9. the same town twice
{const a=JSON.stringify(L.make()),b=JSON.stringify(L.make());
 T.ok('the same town twice (deterministic, '+(a.length>>10)+' KB)',a===b);
 T.neg('a town made with another seed is another town',s=>s===a,JSON.stringify(L.make({seed:7})),b);}
T.done();
