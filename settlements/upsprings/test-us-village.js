// node settlements/upsprings/test-us-village.js: Upsprings (settlements/upsprings/PLAN.md sections 3-4), each check with a
// negative (tools/ktest.js): the census 330-430; every building a Yuni kit piece (none a pending box), none overlapping, none
// on the runnel or in the spring's pool; the spring within 200 m of the yard... of its wall; the muster yard and its gate gun,
// the well-house at the spring; every lane end on a way or a building's front; the runnel falls; the same records twice
// and the baked file fresh.
'use strict';
const path=require('path');
const T=require('../../tools/ktest.js')(__filename);
const L=require('./us-load.js');
const X=L.make(),M=L.META,U=US_VILLAGE,hyp=Math.hypot;
const cross=(A,B)=>{for(const Q of [A,B])for(let i=0;i<4;i++){const a=Q[i],b=Q[(i+1)%4],nx=-(b[1]-a[1]),nz=b[0]-a[0];let a0=1e9,a1=-1e9,b0=1e9,b1=-1e9;
  for(const p of A){const d=p[0]*nx+p[1]*nz;a0=Math.min(a0,d);a1=Math.max(a1,d);}for(const p of B){const d=p[0]*nx+p[1]*nz;b0=Math.min(b0,d);b1=Math.max(b1,d);}if(a1<b0+.01||b1<a0+.01)return false;}return true;};

// 1. the census and the kit
{const band=c=>c.people>=330&&c.people<=430;
 T.ok('the census: '+X.census.people+' people in '+X.census.households+' households',band(X.census));
 T.neg('a village of 700 is caught',band,{people:700},X.census);
 const yuni=ls=>ls.every(l=>L.KIT[l.key]==='yuni');
 T.ok('every building a Yuni kit piece ('+X.lots.length+')',yuni(X.lots));
 T.neg('a pending box is caught',yuni,X.lots.concat([Object.assign({},X.lots[9],{key:'mid_washed_house'})]),X.lots);}

// 2. apart, off the runnel and the pool
{const ov=ls=>{const K=ls.map(U.cornersOf),o=[];for(let i=0;i<ls.length;i++)for(let j=i+1;j<ls.length;j++)if(hyp(ls[i].x-ls[j].x,ls[i].z-ls[j].z)<(ls[i].w+ls[i].d+ls[j].w+ls[j].d)/2&&cross(K[i],K[j]))o.push(ls[i].id+' x '+ls[j].id);return o;};
 const o=ov(X.lots);
 T.ok('no two buildings overlap',o.length===0,o.slice(0,4).join(', '));
 T.neg('a building over the caravanserai is caught',ls=>ov(ls).length===0,X.lots.concat([Object.assign({},X.lots[20],{id:'dup',x:X.lots[0].x,z:X.lots[0].z})]),X.lots);
 const wet=ls=>ls.filter(l=>U.cornersOf(l).concat([[l.x,l.z]]).some(c=>U.toLine(c[0],c[1],M.runnel)<2||hyp(c[0]-M.spring.x,c[1]-M.spring.z)<M.spring.pool_r+1));
 const B=wet(X.lots);
 T.ok('no building on the runnel or in the pool',B.length===0,B.map(l=>l.id).join(', '));
 T.neg('a house in the pool is caught',ls=>wet(ls).length===0,[Object.assign({},X.lots[30],{x:M.spring.x,z:M.spring.z})],[X.lots[30]]);}

// 3. the muster yard, its gun and the spring
{const s=X.lots.find(l=>l.role==='muster-yard'),wh=X.lots.find(l=>l.role==='well-house'),gun=X.extras.find(e=>e.kind==='gate-gun');
 const near=(sp,yd)=>Math.max(0,hyp(sp.x-yd.x,sp.z-yd.z)-Math.max(yd.w,yd.d)/2)<200;
 T.ok('the spring is within 200 m of the muster yard ('+Math.round(hyp(M.spring.x-s.x,M.spring.z-s.z)-Math.max(s.w,s.d)/2)+' m from its wall)',near(M.spring,s));
 T.neg('a spring 2 km off is caught',sp=>near(sp,s),{x:2000,z:0},M.spring);
 T.ok('the caravanserai, the well-house at the spring, the gate gun beside the yard\'s gate',s.key==='trade_caravanserai'&&wh&&hyp(wh.x-M.spring.x,wh.z-M.spring.z)<30&&gun&&hyp(gun.x,gun.z)<25);
 const falls=P=>P.every((p,i)=>i===0||p[2]<P[i-1][2]);
 T.ok('the runnel falls every point',falls(M.runnel));
 T.neg('a runnel that climbs is caught',falls,M.runnel.concat([[0,0,9999]]),M.runnel);}

// 4. every lane end on a way or at the village's fronts (core/hamlet's lanes join the main lane or end at the green's houses)
{const ends=ls=>ls.filter(l=>[l.pts[0],l.pts[l.pts.length-1]].some(e=>!X.lanes.some(m=>m!==l&&U.toLine(e[0],e[1],m.pts)<m.w)&&
   U.toLine(e[0],e[1],M.tracks.valley)>12&&!X.lots.some(q=>hyp(q.x-e[0],q.z-e[1])<(q.w+q.d)/2+14)&&hyp(e[0]-X.lanes[0].pts[0][0],e[1]-X.lanes[0].pts[0][1])>1));
 const E=ends(X.lanes);
 T.ok('every lane end on a way, the valley road or a building\'s front ('+X.lanes.length+' lanes)',E.length===0,E.map(l=>l.id).join(', '));
 T.neg('a lane ending in the open is caught',ls=>ends(ls).length===0,X.lanes.concat([{id:'stray',w:6,pts:[[1500,1500],[1600,1500]]}]),X.lanes);}

// 5. the same records twice; the baked file fresh
{const Y=L.make(),k=Z=>JSON.stringify(Z.lots.map(l=>[l.id,l.key,l.x,l.z]));
 T.ok('the same records twice',k(X)===k(Y));
 const cp=require('child_process').spawnSync(process.execPath,[path.join(__dirname,'bake_upsprings.js'),'--check'],{encoding:'utf8'});
 T.ok('godot/data/upsprings/upsprings-laid.json is fresh',cp.status===0,(cp.stdout||'')+(cp.stderr||''));}
T.done();
