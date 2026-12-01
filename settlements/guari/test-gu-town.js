// node settlements/guari/test-gu-town.js: Guari's layout on core/city (stage G6a, settlements/guari/PLAN.md section 5), each check
// with a negative (tools/ktest.js): no two lots cross (nor a fixed piece), every lot inside the town and off the roads, every lot
// on ground it can stand on, the plaza open, every road reaching the plaza, the lords by the plaza in every quarter, the
// census in its band, the same town twice.
'use strict';
const T=require('../../tools/ktest.js')(__filename);
const L=require('./gu-load.js');
const X=L.make();
const hyp=Math.hypot;
/* a box's corners in the seat's frame: ry a rotation about +y as three.js and Godot take it (local x to (cos, -sin), z to (sin, cos)) */
const corners=r=>{const ry=r.ry==null?r.yaw:r.ry,w=r.w==null?2*r.hx:r.w,d=r.d==null?2*r.hz:r.d,c=Math.cos(ry),s=Math.sin(ry),hw=w/2,hd=d/2;
 return [[-hw,-hd],[hw,-hd],[hw,hd],[-hw,hd]].map(([u,v])=>[r.x+u*c+v*s,r.z-u*s+v*c]);};
const axes=P=>[0,1].map(i=>{const a=P[i],b=P[i+1],dx=b[0]-a[0],dz=b[1]-a[1],l=hyp(dx,dz)||1;return [-dz/l,dx/l];});
const sat=(A,B,slack)=>{for(const ax of axes(A).concat(axes(B))){const pa=A.map(p=>p[0]*ax[0]+p[1]*ax[1]),pb=B.map(p=>p[0]*ax[0]+p[1]*ax[1]);
  if(Math.max(...pa)<Math.min(...pb)+slack||Math.max(...pb)<Math.min(...pa)+slack)return false;}return true;};
const crossings=rs=>{const out=[],C=rs.map(corners);for(let i=0;i<rs.length;i++)for(let j=i+1;j<rs.length;j++)
  if(hyp(rs[i].x-rs[j].x,rs[i].z-rs[j].z)<90&&sat(C[i],C[j],.25))out.push([rs[i].id,rs[j].id]);return out;};
const inPoly=(p,P)=>{let c=false;for(let i=0,j=P.length-1;i<P.length;j=i++){const a=P[i],b=P[j];
  if((a[1]>p[1])!==(b[1]>p[1])&&p[0]<(b[0]-a[0])*(p[1]-a[1])/((b[1]-a[1])||1e-9)+a[0])c=!c;}return c;};
const segD=(p,a,b)=>{const dx=b[0]-a[0],dz=b[1]-a[1],l2=dx*dx+dz*dz||1e-9,t=Math.max(0,Math.min(1,((p[0]-a[0])*dx+(p[1]-a[1])*dz)/l2));return hyp(p[0]-a[0]-t*dx,p[1]-a[1]-t*dz);};
const pieces=X.lots.concat(X.fixed,X.extras);
const hypot2=(p,q)=>q?hyp(p[0]-q.x,p[1]-q.z):1e9;

// 1. nothing crosses: the compounds, the huaca, the halls, the tollhouse
{const cr=crossings(pieces);
 T.ok('no two of Guari\'s '+pieces.length+' pieces cross ('+X.dropped.length+' compounds dropped)',cr.length===0&&X.dropped.length<=10,cr.slice(0,6).map(p=>p.join(' x ')).join(', '));
 const a=X.lots[7],dup=Object.assign({},a,{id:a.id+'.dup',x:a.x+1.5});
 T.neg('a compound laid 1.5 m off another is caught',rs=>crossings(rs).length===0,pieces.concat([dup]),pieces);}
// 2. inside the town, off the roads (a compound's corners inside the zone; its box clear of every way's carriageway)
{const off=rs=>rs.filter(r=>!corners(r).every(p=>inPoly(p,X.zone))||X.ways.some(w=>{
   for(let i=1;i<w.pts.length;i++)if(segD([r.x,r.z],w.pts[i-1],w.pts[i])<w.w/2+Math.min(r.w,r.d)/2-1.2)return true;return false;}));
 const bad=off(X.lots);
 T.ok('every compound inside the town and off the roads',bad.length===0,bad.slice(0,6).map(r=>r.id).join(', '));
 const w=X.ways[0],p=w.pts[1];
 T.neg('a compound on a road is caught',rs=>off(rs).length===0,X.lots.concat([Object.assign({},X.lots[0],{id:'gu.bad',x:p[0],z:p[1]})]),X.lots);}
// 3. on ground it can stand on: the relief under a compound (25 points) under 3.2 m, so its floor and its gate's ramp stay low
{const relief=r=>{let lo=1e9,hi=-1e9;const c=Math.cos(r.ry),s=Math.sin(r.ry);
   for(let i=-2;i<=2;i++)for(let j=-2;j<=2;j++){const u=r.w/4*i,v=r.d/4*j,h=L.ground(r.x+u*c+v*s,r.z-u*s+v*c);lo=Math.min(lo,h);hi=Math.max(hi,h);}return hi-lo;};
 const steep=rs=>rs.filter(r=>relief(r)>3.2);
 const worst=X.lots.reduce((m,r)=>Math.max(m,relief(r)),0);
 T.ok('every compound on ground under 3.2 m of relief (the worst '+worst.toFixed(2)+' m)',steep(X.lots).length===0,steep(X.lots).slice(0,6).map(r=>r.id).join(', '));
 let far=null;for(let x=600;x<2400&&!far;x+=40)for(let z=-2000;z<2000&&!far;z+=40){const r={x,z,ry:0,w:28,d:22};if(relief(r)>3.2)far=r;}
 T.neg('a compound on the blocks\' slope is caught',rs=>steep(rs).length===0,X.lots.concat([Object.assign({},X.lots[0],far,{id:'gu.steep'})]),X.lots);}
// 4. the plaza open: no compound's corner inside it
{const P=X.plaza,inPlaza=rs=>rs.filter(r=>corners(r).some(q=>Math.abs(q[0]-X.centre[0])<P.hx&&Math.abs(q[1]-X.centre[1])<P.hz));
 T.ok('the plaza ('+2*P.hx+' x '+2*P.hz+' m) is open',inPlaza(X.lots).length===0,inPlaza(X.lots).map(r=>r.id).join(', '));
 T.neg('a compound in the plaza is caught',rs=>inPlaza(rs).length===0,X.lots.concat([Object.assign({},X.lots[0],{id:'gu.inplaza',x:10,z:5})]),X.lots);}
// 5. every road reaches the plaza: its avenue starts on the plaza's edge and ends at the town's edge
{const avs=X.ways.filter(w=>w.cls==='avenue');
 const reach=ws=>X.roads.every(r=>ws.some(w=>{const a=w.pts[0],b=w.pts[w.pts.length-1];
   const onPlaza=Math.abs(a[0])<=X.plaza.hx+1&&Math.abs(a[1])<=X.plaza.hz+1;return onPlaza&&hyp(b[0]-r.x,b[1]-r.z)<40;}));
 T.ok('all four roads run from the plaza to the town\'s edge ('+avs.length+' avenues)',reach(avs));
 T.neg('a road that stops short is caught',reach,avs.map(w=>w.tag===X.roads[0].name?Object.assign({},w,{pts:w.pts.slice(0,2)}):w),avs);}
// 6. the lords by the plaza, in every quarter
{const lords=rs=>rs.filter(r=>r.key==='gu_cancha_lord');
 const byQ=rs=>{const q={};for(const r of lords(rs))q[r.bench]=(q[r.bench]||0)+1;return q;};
 const near=rs=>{const ls=lords(rs);return ls.length>0&&ls.reduce((n,r)=>n+hyp(r.x,r.z),0)/ls.length<220;};
 const q=byQ(X.lots),ok4=rs=>Object.keys(byQ(rs)).length===4&&Object.values(byQ(rs)).every(n=>n>=3);
 T.ok('the lords\' compounds by the plaza in all four quarters ('+JSON.stringify(q)+')',ok4(X.lots)&&near(X.lots));
 T.neg('a town whose lords are all in one quarter is caught',ok4,X.lots.map(r=>r.key==='gu_cancha_lord'?Object.assign({},r,{bench:'Hatun Puna'}):r),X.lots);}
// 7. the census: about 8,400
{const band=c=>c.people>=8000&&c.people<=8800;
 T.ok('the census: '+X.census.people+' people in '+X.census.buildings+' compounds (8,000-8,800)',band(X.census),JSON.stringify(X.census.byKey));
 T.neg('a census of 5,900 is caught',band,{people:5900},X.census);}
// 9. the blocks filled (G6b: the cancha lanes): the compounds cover at least 35 % of the town's ground
{const area=P=>{let a=0;for(let i=0,j=P.length-1;i<P.length;j=i++)a+=(P[j][0]+P[i][0])*(P[j][1]-P[i][1]);return Math.abs(a)/2;};
 const cover=rs=>rs.reduce((n,r)=>n+r.w*r.d,0)/area(X.zone);
 const dense=rs=>cover(rs)>=0.35;
 T.ok('the blocks are filled: compounds cover '+(100*cover(X.lots)).toFixed(1)+' % of the town ('+X.ways.filter(w=>w.cls==='lane').length+' cancha lanes)',dense(X.lots));
 T.neg('a town with every other compound gone is caught',dense,X.lots.filter((r,i)=>i%2===0),X.lots);}
// 10. the canals fall by gravity: along each chain the water never rises, and stands 0.25-1.6 m over the ground at each segment
{const chains=cs=>{const m={};for(const c of cs)(m[c.canal]=m[c.canal]||[]).push(c);return Object.values(m);};
 const bad=cs=>{const out=[];for(const ch of chains(cs)){for(let i=1;i<ch.length;i++)if(ch[i].level>ch[i-1].level+1e-6)out.push(ch[i].id+' rises');
   for(const c of ch){const clr=c.level-L.ground(c.x,c.z);if(clr<0.25||clr>1.6)out.push(c.id+' water '+clr.toFixed(2)+' m over the ground');}}return out;};
 const n=chains(X.canals).length;
 T.ok('the '+n+' canals ('+X.canals.length+' segments) fall by gravity, their water on the ground\'s shoulder',n>=1&&bad(X.canals).length===0,bad(X.canals).slice(0,4).join(', '));
 const up=X.canals.map((c,i)=>i===5?Object.assign({},c,{level:c.level+2}):c);
 T.neg('a canal whose water climbs is caught',cs=>bad(cs).length===0,up,X.canals);}
// 11. every terrace flight under its canal: the ground at its top below the canal's water at the nearest segment
{const under=ts=>ts.filter(t=>{const cs=X.canals.filter(c=>c.canal===t.canal);let best=null,bd=1e9;for(const c of cs){const d=hyp(c.x-t.x,c.z-t.z);if(d<bd){bd=d;best=c;}}
   const n=[Math.sin(t.yaw),Math.cos(t.yaw)],top=[t.x-n[0]*t.steps*t.tread,t.z-n[1]*t.steps*t.tread];return !best||L.ground(top[0],top[1])>best.level;});
 T.ok('the '+X.terraces.length+' terrace flights stand under their canals\' water',X.terraces.length>=6&&under(X.terraces).length===0,under(X.terraces).map(t=>t.id).join(', '));
 T.neg('a flight tied to the lower canal, its top above that water, is caught',ts=>under(ts).length===0,X.terraces.map(t=>t===X.terraces.find(u=>u.canal!==X.canals[0].canal)?Object.assign({},t,{canal:X.canals[0].canal}):t),X.terraces);}
// 12. outside the town: the storehouses, the terraces and the canals stand off its compounds
{const outs=X.stores.concat(X.terraces,X.canals.filter(c=>c.canal!=='gu.canal.spring'));
 const inTown=rs=>rs.filter(r=>inPoly([r.x,r.z],X.zone));
 T.ok('the '+X.stores.length+' storehouses, the terraces and the canals stand outside the town',X.stores.length>=24&&inTown(outs).length===0,inTown(outs).map(r=>r.id).join(', '));
 T.neg('a storehouse in the town is caught',rs=>inTown(rs).length===0,outs.concat([Object.assign({},X.stores[0],{id:'gu.in',x:30,z:80})]),outs);}
// 13. the town's water (the owner, 2026-12-01: "add the spring"): the bake's spring above the plaza, its canal from the
// spring-house to the plaza's basin, and a bridge wherever a street meets the road the canal runs down
{const sp=(L.META.springs||[])[0],W=X.spring;
 const fed=w=>{if(!w||!sp)return false;const c=X.canals.filter(q=>q.canal==='gu.canal.spring'),a=c[0],z=c[c.length-1];
   return sp.y>L.ground(0,0)+15&&hyp(a.x-w.house.x,a.z-w.house.z)<12&&hyp(z.x-w.basin.x,z.z-w.basin.z)<12&&w.basin.level<a.level&&w.basin.level>L.ground(w.basin.x,w.basin.z)+0.2;};
 const br=X.canals.filter(c=>c.bridge).length;
 T.ok('the spring ('+(sp?(sp.y-L.ground(0,0)).toFixed(1):'?')+' m over the plaza) feeds the basin on the plaza by its canal, '+br+' bridges where the streets meet the road',fed(W)&&br>=3);
 T.neg('a basin set above its spring is caught',fed,W&&Object.assign({},W,{basin:Object.assign({},W.basin,{level:W.basin.level+60})}),W);}
// 14. the roads out (G6c, core/world's ROADS): every road routed from its end at the town's edge, never steeper than its 10 %;
// the south road reaches Qoripata, the others run to the bake's edge on the line to their towns
const C=L.country(X);
{const bad=rs=>rs.filter(r=>r.error||!r.pts||r.pts.length<10||r.maxGrade>0.101||hypot2(r.pts[0],X.roads.find(q=>q.id===r.from))>1||
   (r.reaches?hyp(r.pts[r.pts.length-1][0]-4000,r.pts[r.pts.length-1][1]-16000)>400:hyp(r.pts[r.pts.length-1][0],r.pts[r.pts.length-1][1])<30000));
 T.ok('the four roads out are routed at 10 % at most ('+C.roads.map(r=>r.to+' '+(r.length_m/1000).toFixed(1)+' km').join(', ')+'), the south road reaching Qoripata',
  C.roads.length===4&&bad(C.roads).length===0&&C.roads.some(r=>r.reaches),bad(C.roads).map(r=>r.id+(r.error?' '+r.error:'')).join(', '));
 T.neg('a road that stops 5 km out is caught',rs=>bad(rs).length===0,C.roads.map((r,i)=>i===0?Object.assign({},r,{pts:r.pts.filter(p=>hyp(p[0],p[1])<5000)}):r),C.roads);}
// 15. the hamlets (core/hamlet, the Guari's row): four, 1.5 km apart, nothing of one crossing another or a road out
{const ok4=hs=>hs.filter(h=>!h.error).length===4&&hs.every(h=>h.error||hs.every(g=>g===h||g.error||hyp(g.site.x-h.site.x,g.site.z-h.site.z)>=1500));
 const recs=hs=>[].concat(...hs.filter(h=>!h.error).map(h=>h.records));
 const onRoad=rs=>rs.filter(r=>C.roads.some(R=>R.pts&&R.pts.some((p,i)=>i>0&&segD([r.x,r.z],R.pts[i-1],p)<Math.min(r.w,r.d)/2+3)));
 const cr=crossings(recs(C.hamlets));
 T.ok('four hamlets ('+C.hamlets.map(h=>h.focus+' '+(h.people||0)).join(', ')+'; '+C.census.people+' people), 1.5 km apart, none crossing another or a road',
  ok4(C.hamlets)&&cr.length===0&&onRoad(recs(C.hamlets)).length===0,cr.slice(0,3).map(p=>p.join(' x ')).concat(onRoad(recs(C.hamlets)).slice(0,3).map(r=>r.id+' on a road')).join(', '));
 T.neg('two hamlets laid on one site are caught',ok4,C.hamlets.map((h,i)=>i===1&&!h.error?Object.assign({},h,{site:Object.assign({},C.hamlets[0].site)}):h),C.hamlets);}
// 8. the same town twice (core/rand: the plan is a function of its seed)
{const Y=L.make(),key=t=>JSON.stringify(t.lots.map(r=>[r.id,r.key,Math.round(r.x*100),Math.round(r.z*100)]));
 T.ok('the same seed lays the same town',key(X)===key(Y));
 T.neg('another seed is told apart',a=>key(a)===key(X),L.make({seed:7}),Y);}
T.done();
