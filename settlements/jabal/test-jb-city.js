// node settlements/jabal/test-jb-city.js: Jabal on core/city (settlements/jabal/PLAN.md section 7), each check with a negative
// (tools/ktest.js): no two lots overlap and none stands in a street, none on the wall's line or the citadel's ring, every lot on
// the ground the bake made and none on the river's flood side of the levee, the quarters each in its place, the gates in the
// wall and on the ground bake's roads, the civic programme placed (the Rock-Palace in the citadel, the mosque by the souq, the
// funduqs by Bab al-Jabal, the Train's serai in the yards), the gardens clear, the census the blueprint's by district, the wall
// formula the ground bake's; the same records twice and the baked file fresh.
'use strict';
const fs=require('fs'),path=require('path');
const T=require('../../tools/ktest.js')(__filename);
const L=require('./jb-load.js');
const X=L.make(),M=L.META;
const hyp=Math.hypot,corners=JB_CITY.cornersOf,sat=JB_CITY.crosses;
const overlaps=lots=>{const out=[],C=lots.map(corners);for(let i=0;i<lots.length;i++)for(let j=i+1;j<lots.length;j++)
  if(hyp(lots[i].x-lots[j].x,lots[i].z-lots[j].z)<(lots[i].w+lots[i].d+lots[j].w+lots[j].d)/2&&sat(C[i],C[j],.25))out.push([lots[i].id,lots[j].id]);return out;};
const segD=(x,z,a,b)=>{const dx=b[0]-a[0],dz=b[1]-a[1],l2=dx*dx+dz*dz||1e-9,t=Math.max(0,Math.min(1,((x-a[0])*dx+(z-a[1])*dz)/l2));return hyp(x-a[0]-t*dx,z-a[1]-t*dz);};
const toLine=(x,z,P)=>{let d=1e9;for(let i=1;i<P.length;i++)d=Math.min(d,segD(x,z,P[i-1],P[i]));return d;};
const ALL=X.lots.concat(X.extras.filter(e=>e.w!=null&&e.people!=null));
const keyOf=r=>r.key||r.native;
const streets=X.ways;

// 1. no overlaps; no lot in a street
{const ov=overlaps(ALL);
 T.ok('no two of Jabal\'s '+ALL.length+' lots overlap ('+X.dropped.length+' dropped)',ov.length===0&&X.dropped.length<=20,ov.slice(0,6).map(p=>p.join(' x ')).join(', '));
 const a=X.lots[40];
 T.neg('a lot laid over another is caught',lots=>overlaps(lots).length===0,ALL.concat([Object.assign({},a,{id:a.id+'.dup',x:a.x+1})]),ALL);
 const inStreet=lots=>lots.filter(r=>corners(r).concat([[r.x,r.z]]).some(p=>streets.some(w=>toLine(p[0],p[1],w.pts)<w.w/2-.3)));
 const bad=inStreet(ALL);
 T.ok('no lot stands in a street ('+streets.length+' ways)',bad.length===0,bad.slice(0,4).map(r=>r.id).join(', '));
 const av=streets.find(w=>w.cls==='avenue'),mid=av.pts[1];
 T.neg('a lot set down on an avenue is caught',lots=>inStreet(lots).length===0,[Object.assign({},a,{x:mid[0],z:mid[1]})],[a]);}

// 2. the wall's line and the citadel's ring are clear, and the wall is the ground bake's
{const runs=X.wall.map(r=>[r.a,r.b]);
 const pts=r=>{const C=corners(r),o=[[r.x,r.z]];for(let i=0;i<4;i++){const a=C[i],b=C[(i+1)%4];for(let t=0;t<1;t+=.25)o.push([a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t]);}return o;};
 const onWall=lots=>lots.filter(r=>pts(r).some(p=>runs.some(s=>segD(p[0],p[1],s[0],s[1])<2.5)));
 const bad=onWall(ALL);
 T.ok('no lot stands on the wall or the citadel\'s ring ('+runs.length+' runs)',bad.length===0,bad.slice(0,4).map(r=>r.id).join(', '));
 const w0=X.wall[10];
 const sm=X.lots.find(r=>!r.civic);
 T.neg('a lot on the wall is caught',lots=>onWall(lots).length===0,[Object.assign({},sm,{x:w0.a[0],z:w0.a[1]})],[sm]);
 const same=(W,C)=>W.rx===600&&W.rzn===390&&W.rzs===450&&
  Math.abs(C.x-JB_CITY.CITADEL[0])<1e-6&&Math.abs(C.z-JB_CITY.CITADEL[1])<1e-6;
 T.ok('the wall and the citadel are the ground bake\'s (ground.json wall, citadel)',same(M.wall,M.citadel),JSON.stringify(M.wall)+' '+JSON.stringify(M.citadel));
 T.neg('a wall moved in the bake is caught',W=>same(W,M.citadel),Object.assign({},M.wall,{rx:640}),M.wall);}

// 3. the ground: every lot within the near grid, above the Bowl's floor, none past the levee on the river's side
{const lv=M.levee.pts,a=lv[0],b=lv[lv.length-1],side=(x,z)=>Math.sign((b[0]-a[0])*(z-a[1])-(b[1]-a[1])*(x-a[0]));
 const s0=side(0,0);
 const bad=lots=>lots.filter(r=>!(Math.abs(r.x)<M.near.half&&Math.abs(r.z)<M.near.half)||!(r.y>-1215)||side(r.x,r.z)!==s0);
 const B=bad(ALL);
 T.ok('every lot on the near ground, above -1,215 m and on the city\'s side of the levee',B.length===0,B.slice(0,4).map(r=>r.id+' '+r.y).join(', '));
 const m=lv[Math.floor(lv.length/2)],dx=m[0],dz=m[1],l=hyp(dx,dz);
 T.neg('a lot past the levee is caught',lots=>bad(lots).length===0,[Object.assign({},X.lots[0],{x:dx/l*(l+300),z:dz/l*(l+300)})],[X.lots[0]]);}

// 4. the quarters in their places
{const Q=JB_CITY.quarter,wrong=lots=>lots.filter(r=>r.district!==Q(r.x,r.z));
 const B=wrong(X.lots),cq=X.lots.filter(r=>!r.civic&&String(r.cls).split('.')[0]!==r.district);
 T.ok('every house in its quarter by place, '+cq.length+' built to a neighbouring quarter\'s table',B.length===0&&cq.length<=X.lots.length*.03,B.length+' off: '+B.slice(0,4).map(r=>r.id+' '+r.district+'/'+Q(r.x,r.z)).join(', '));
 const r0=X.lots.find(r=>r.district==='tower'&&!r.civic);
 T.neg('a tower-house set down in the citadel is caught',lots=>wrong(lots).length===0,[Object.assign({},r0,{x:JB_CITY.CITADEL[0],z:JB_CITY.CITADEL[1]})],[r0]);
 const fab=d=>{const k={};for(const r of X.lots)if(r.district===d)k[r.key.split('_')[1]]=(k[r.key.split('_')[1]]||0)+1;return k;};
 const t=fab('tower'),y=fab('yards');
 T.ok('the walled city is the urban register, the yards the village register',(t.jabal||0)>(t.vil||0)*10&&(y.vil||0)>(y.jabal||0),JSON.stringify({tower:t,yards:y}));}

// 5. the gates: in the wall, on an avenue, at a road of the ground bake
{const gate=X.gates.filter(g=>g.id!=='jb.gate.citadel'),av=streets.filter(w=>w.cls==='avenue');
 const tr=M.tracks||{},gateOk=g=>X.wall.some(r=>r.gate===g.id)&&av.some(w=>toLine(g.x,g.z,w.pts)<4)&&(tr[g.to]?toLine(g.x,g.z,tr[g.to])<80:true);
 T.ok('the three gates in the wall, on the avenues, at the bake\'s roads',gate.length===3&&gate.every(gateOk),gate.map(g=>g.name+':'+gateOk(g)).join(', '));
 T.neg('a gate moved off its avenue is caught',gateOk,Object.assign({},gate[0],{x:gate[0].x+60}),gate[0]);
 T.ok('the citadel gate in the citadel\'s ring',X.wall.some(r=>r.gate==='jb.gate.citadel'));}

// 6. the civic programme
{const has=(key,where,r)=>ALL.some(q=>(q.key||q.native)===key&&q.civic&&hyp(q.x-where[0],q.z-where[1])<r);
 const want=[['ds_jabal_rock_palace',JB_CITY.CITADEL,JB_CITY.CITADEL?100:0],['jb_mosque',[0,0],200],['jb_barracks',JB_CITY.CITADEL,140],
  ['ds_jabal_hammam_cistern',[0,0],260],['ds_jabal_caravanserai',[X.gates[0].x,X.gates[0].z],380]];
 const miss=want.filter(w=>!has(w[0],w[1],w[2]));
 T.ok('the Rock-Palace in the citadel, the mosque and the hammam by the souq, the funduqs by Bab al-Jabal',miss.length===0,miss.map(w=>w[0]).join(', '));
 T.neg('a palace outside the citadel is caught',w=>has(w[0],w[1],w[2]),['ds_jabal_rock_palace',[900,900],100],want[0]);
 T.ok('the Train\'s serai in the yards',ALL.some(q=>q.role==='train-serai'&&q.district==='yards'));
 T.ok('two birkas and the market pitch and the bridge as extras',X.extras.filter(e=>e.kind==='birka').length===2&&X.extras.some(e=>e.kind==='market-pitch')&&X.extras.some(e=>e.kind==='bridge'));}

// 6b. the souq's stalls: in the open square, clear of the avenues and of each other
{const S=X.extras.filter(e=>e.kind==='stall'),inSq=s=>Math.pow(s.x/42.5,2)+Math.pow(s.z/34,2)<1;
 const bad=ss=>ss.filter((s,i)=>!inSq(s)||streets.some(w=>toLine(s.x,s.z,w.pts)<w.w/2+2)||ss.some((q,j)=>j!==i&&hyp(q.x-s.x,q.z-s.z)<2.6));
 T.ok(S.length+' stalls in the souq, clear of the avenues and of each other',S.length>=24&&bad(S).length===0,bad(S).slice(0,4).map(s=>s.id).join(', '));
 T.neg('a stall on an avenue is caught',ss=>bad(ss).length===0,[Object.assign({},S[0],{x:0,z:0})],[S[0]]);
 T.ok('every stall has a good',S.every(s=>typeof s.good==='string'&&s.good.length>0));}

// 7. the gardens clear of the lots and the ways
{const F=X.fields,C=ALL.map(corners);
 const hit=fs=>fs.filter(f=>ALL.some((r,i)=>hyp(r.x-f.x,r.z-f.z)<(r.w+r.d+f.w+f.d)/2&&sat(corners(f),C[i],-1))||streets.some(w=>toLine(f.x,f.z,w.pts)<w.w/2+2));
 const B=hit(F);
 T.ok(F.length+' date gardens, clear of the lots and the ways',F.length>=120&&B.length===0,B.slice(0,4).map(f=>f.id).join(', '));
 T.neg('a garden laid over a house is caught',fs=>hit(fs).length===0,[Object.assign({},F[0],{x:X.lots[5].x,z:X.lots[5].z})],[F[0]]);}

// 8. the census: the blueprint's by district (PLAN.md section 3), 15,000 in all
{const C=X.census,off=c=>Object.keys(JB_CITY.WANT).filter(d=>Math.abs((c.byDistrict[d]||0)-JB_CITY.WANT[d])>2);
 T.ok('the census is the blueprint\'s ('+C.people+', room for '+C.holds+')',C.people>=14990&&C.people<=15010&&off(C).length===0,JSON.stringify(C.byDistrict));
 T.neg('a district short of its people is caught',c=>off(c).length===0,Object.assign({},C,{byDistrict:Object.assign({},C.byDistrict,{souq:900})}),C);
 T.ok('every district can hold its people',Object.keys(JB_CITY.WANT).every(d=>X.lots.concat(X.extras).filter(r=>r.district===d).reduce((s,r)=>s+(r.holds||0),0)>=JB_CITY.WANT[d]));}

// 9. the same records twice; the baked file fresh
{const Y=L.make(),key=Z=>JSON.stringify([Z.lots.map(r=>[r.id,r.key,r.x,r.z,r.ry]),Z.ways.length,Z.census.people]);
 T.ok('the same records twice',key(X)===key(Y));
 const cp=require('child_process').spawnSync(process.execPath,[path.join(__dirname,'bake_jabal.js'),'--check'],{encoding:'utf8'});
 T.ok('godot/data/jabal/jabal-laid.json is fresh',cp.status===0,(cp.stdout||'')+(cp.stderr||''));}
T.done();
