// node settlements/eidolon/test-eid-town.js: Eidolon on core/city and its faubourg on core/camp (settlements/eidolon/PLAN.md
// section 8, the E1 checks), each check with a negative (tools/ktest.js): no two lots overlap and none stands in a street,
// none in the Citadel's pit or glacis, the trench or on the curtain's line; the curtain closed with its four gates on their
// faces and on the avenues, the gates turned to the roads (the owner, 2026-12-21); the civic anchors placed in their quarters;
// the quarters' kit mixes; the faubourg's tents clear of each other and of the road; the census the tune's (the owner's
// split); the curtain the ground bake's; the same records twice and the baked file fresh.
'use strict';
const fs=require('fs'),path=require('path');
const T=require('../../tools/ktest.js')(__filename);
const L=require('./eid-load.js');
const X=L.make(),M=L.META;
const hyp=Math.hypot,corners=EID_TOWN.cornersOf,sat=EID_TOWN.crosses;
const overlaps=lots=>{const out=[],C=lots.map(corners);for(let i=0;i<lots.length;i++)for(let j=i+1;j<lots.length;j++)
  if(hyp(lots[i].x-lots[j].x,lots[i].z-lots[j].z)<(lots[i].w+lots[i].d+lots[j].w+lots[j].d)/2&&sat(C[i],C[j],.25))out.push([lots[i].id,lots[j].id]);return out;};
const segD=(x,z,a,b)=>{const dx=b[0]-a[0],dz=b[1]-a[1],l2=dx*dx+dz*dz||1e-9,t=Math.max(0,Math.min(1,((x-a[0])*dx+(z-a[1])*dz)/l2));return hyp(x-a[0]-t*dx,z-a[1]-t*dz);};
const toLine=(x,z,P)=>{let d=1e9;for(let i=1;i<P.length;i++)d=Math.min(d,segD(x,z,P[i-1],P[i]));return d;};
const OCT=EID_TOWN.OCT,faces=OCT.map((p,i)=>[p,OCT[(i+1)%8]]);

// 1. no overlaps among the town's lots, the curtain's pieces kept apart from them; no lot in a street
{const ov=overlaps(X.lots);
 T.ok('no two of Eidolon\'s '+X.lots.length+' lots overlap ('+X.dropped.length+' dropped)',ov.length===0&&X.dropped.length<=40,ov.slice(0,6).map(p=>p.join(' x ')).join(', '));
 const a=X.lots[60];
 T.neg('a lot laid over another is caught',lots=>overlaps(lots).length===0,X.lots.concat([Object.assign({},a,{id:a.id+'.dup',x:a.x+1})]),X.lots);
 const inStreet=lots=>lots.filter(r=>corners(r).concat([[r.x,r.z]]).some(p=>X.ways.some(w=>toLine(p[0],p[1],w.pts)<w.w/2-.3)));
 const bad=inStreet(X.lots);
 T.ok('no lot stands in a street ('+X.ways.length+' ways)',bad.length===0,bad.slice(0,4).map(r=>r.id).join(', '));
 const av=X.ways.find(w=>w.cls==='avenue'),mid=av.pts[2];
 T.neg('a lot set down on an avenue is caught',lots=>inStreet(lots).length===0,[Object.assign({},a,{x:mid[0],z:mid[1]})],[a]);}

// 2. the Citadel, the trench and the curtain's line held open
{const bad=lots=>lots.filter(r=>corners(r).some(p=>EID_TOWN.glacisR(p[0],p[1])<EID_TOWN.GLACIS||(Math.abs(p[0]-EID_TOWN.TRENCH_X)<13&&Math.abs(p[1])<330)||
  faces.some(f=>segD(p[0],p[1],f[0],f[1])<8)));
 const B=bad(X.lots);
 T.ok('no lot in the Citadel\'s glacis, the trench or on the curtain',B.length===0,B.slice(0,4).map(r=>r.id).join(', '));
 T.neg('a lot in the pit is caught',lots=>bad(lots).length===0,[Object.assign({},X.lots[0],{x:20,z:20})],[X.lots[0]]);}

// 3. the curtain: closed, its four gates on their faces, the gates on the avenues and at the bake's roads
{const walls=X.curtain.filter(c=>c.key==='tal_wall'),towers=X.curtain.filter(c=>c.key==='tal_wall_tower'),gates=X.curtain.filter(c=>c.key==='tal_east_gate');
 const gap=f=>{const L0=hyp(f[1][0]-f[0][0],f[1][1]-f[0][1]);let cov=0;for(let s=6;s<L0-6;s+=2){const p=[f[0][0]+(f[1][0]-f[0][0])*s/L0,f[0][1]+(f[1][1]-f[0][1])*s/L0];
   if(X.curtain.some(c=>hyp(c.x-p[0],c.z-p[1])<c.w/2+.5))cov++;else return p;}return null;};
 const open=faces.map(gap).filter(Boolean);
 T.ok('the curtain is closed: '+walls.length+' wall pieces, '+towers.length+' towers, '+gates.length+' gates',open.length===0&&gates.length===4&&towers.length>=8,JSON.stringify(open.slice(0,3)));
 const w0=walls[5],less=X.curtain.filter(c=>c!==w0);
 T.neg('a wall piece taken out is caught',C=>{const s=X.curtain;X.curtain=C;const o=faces.map(gap).filter(Boolean);X.curtain=s;return o.length===0;},less,X.curtain);
 const tr=M.tracks,av=X.ways.filter(w=>w.cls==='avenue'||w.cls==='highway');
 const gateOk=g=>av.some(w=>toLine(g.x,g.z,w.pts)<6)&&toLine(g.x,g.z,tr[g.to])<70;
 T.ok('every gate on an avenue and at its road (the Iziz Gate NW, the Yuni Gate SE, the Iron Gate W, the Godsgate S)',X.gates.every(gateOk)&&
  X.gates[0].x<0&&X.gates[0].z<0&&X.gates[1].x>0&&X.gates[1].z>0&&X.gates[2].z===0&&X.gates[3].z>0,X.gates.map(g=>g.name+':'+gateOk(g)).join(', '));
 T.neg('a gate off its avenue is caught',gateOk,Object.assign({},X.gates[2],{z:200}),X.gates[2]);
 const same=C=>C.hx===EID_TOWN.CURTAIN.hx&&C.hz===EID_TOWN.CURTAIN.hz&&C.cut===EID_TOWN.CURTAIN.cut;
 T.ok('the curtain is the ground bake\'s',same(M.curtain));
 T.neg('a curtain moved in the bake is caught',same,Object.assign({},M.curtain,{hx:600}),M.curtain);}

// 4. the civic anchors in their quarters
{const where={vern_governor_palace:'praetorium',vern_barracks:'castra',vern_mustering_ground:'castra',vern_forgemasters_hall:'forge',pyl_crawler_depot:'forge',
  tal_caravanserai:'serai',tal_customs_house:null,tal_bourse:'bazaar'};
 const miss=lots=>Object.entries(where).filter(([k,q])=>!lots.some(r=>r.key===k&&r.civic&&(q==null||r.district===q)));
 const m=miss(X.lots);
 T.ok('the Praetorium, the barracks and the mech paddock, the Forgemasters and the depot, the caravanserais, the customs house and the bourse placed',m.length===0,m.map(e=>e[0]).join(', '));
 T.neg('a palace outside its quarter is caught',lots=>miss(lots).length===0,X.lots.map(r=>r.key==='vern_governor_palace'?Object.assign({},r,{district:'forge'}):r),X.lots);
 T.ok('three barracks and at least three caravanserais',X.lots.filter(r=>r.key==='vern_barracks').length===3&&X.lots.filter(r=>r.key==='tal_caravanserai').length>=3);}

// 5. the quarters' kit mixes (PLAN.md 3.3): the castra Iziz, the forge Pylon, the serai Talia
{const mix=q=>{const k={};let n=0;for(const r of X.lots)if(r.district===q){const kit=L.KIT[r.key];k[kit]=(k[kit]||0)+1;n++;}for(const x in k)k[x]=k[x]/n;return k;};
 const mixOk=m=>(m.castra['iziz-vernacular']||0)>.5&&(m.forge.pylon||0)>.4&&(m.serai.talia||0)>.45;
 const m={castra:mix('castra'),forge:mix('forge'),serai:mix('serai')};
 T.ok('each quarter its own kit mix',mixOk(m),JSON.stringify(m));
 T.neg('a forge of Iziz houses is caught',mixOk,Object.assign({},m,{forge:{'iziz-vernacular':1}}),m);}

// 6. the faubourg: tents clear of each other and of the road, outside the curtain, south of the Godsgate
{const ov=overlaps(X.tents),road=X.tents.filter(t=>Math.abs(t.x-EID_TOWN.TRENCH_X)<16),out=X.tents.filter(t=>!(t.z>EID_TOWN.CURTAIN.hz+20));
 T.ok(X.tents.length+' tents in '+X.camps.length+' camps, none overlapping, none on the road or inside the curtain',ov.length===0&&road.length===0&&out.length===0&&X.short.length===0,
  JSON.stringify({ov:ov.length,road:road.length,out:out.length,short:X.short.length}));
 T.neg('a tent pitched over another is caught',ts=>overlaps(ts).length===0,X.tents.concat([Object.assign({},X.tents[3],{id:'dup',x:X.tents[3].x+.5})]),X.tents);}

// 7. the census: the walled town the blueprint's by quarter, the faubourg ~1,300, the town ~10,000 (the owner, 2026-12-21)
{const C=X.census,off=c=>Object.keys(EID_TOWN.WANT).filter(d=>Math.abs((c.byDistrict[d]||0)-EID_TOWN.WANT[d])>2);
 const band=c=>c.walled>=6190&&c.walled<=6210&&c.faubourg>=1250&&c.faubourg<=1450&&c.town>=9900&&c.town<=10200&&c.citadel===2500;
 T.ok('the census: '+C.walled+' walled, '+C.faubourg+' in the faubourg, '+C.citadel+' in the Citadel, '+C.town+' in all',band(C)&&off(C).length===0,JSON.stringify(C.byDistrict));
 T.neg('a town short of its faubourg is caught',band,Object.assign({},C,{faubourg:400,town:9100}),C);
 T.ok('the walled town can hold its people (room for '+C.holds+')',C.holds>=C.walled);}

// 7b. the garrison parked clear of the buildings (the paddock's walkers on the paddock), the scorpios on the glacis
{const near=(v,r)=>hyp(v.x-r.x,v.z-r.z)<(r.w+r.d)/2+3;
 const clash=G=>G.filter(v=>X.lots.some(r=>r.key!=='vern_mustering_ground'&&!(r.key==='tal_caravanserai'&&/truck/.test(v.id))&&near(v,r)&&EID_TOWN.cornersOf(r).length&&sat(corners(Object.assign({w:5,d:5,ry:v.ry},v)),corners(r),.1)));
 const B=clash(X.garrison);
 T.ok(X.garrison.length+' walkers and vehicles parked, none in a building (the trucks in the caravanserais\' courts)',X.garrison.length>=12&&B.length===0,B.map(v=>v.id).join(', '));
 const h=X.lots.find(r=>r.key==='vern_barracks');
 T.neg('a walker parked in a barracks is caught',G=>clash(G).length===0,[Object.assign({},X.garrison[0],{x:h.x,z:h.z})],[X.garrison[0]]);}

// 8. the same records twice; the baked file fresh
{const Y=L.make(),key=Z=>JSON.stringify([Z.lots.map(r=>[r.id,r.key,r.x,r.z,r.ry]),Z.tents.length,Z.census.town]);
 T.ok('the same records twice',key(X)===key(Y));
 const cp=require('child_process').spawnSync(process.execPath,[path.join(__dirname,'bake_eidolon.js'),'--check'],{encoding:'utf8'});
 T.ok('godot/data/eidolon/eidolon-laid.json is fresh',cp.status===0,(cp.stdout||'')+(cp.stderr||''));}
T.done();
