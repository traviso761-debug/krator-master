#!/usr/bin/env node
// node kits/ancients/targets/sanctum/test-sanctum.js — the Sanctum's plan, in node (no browser): it is [G data], so it
// must run here as it runs in the page, and as a Godot port would read it. The owner's form (2026-10-22) is the spec,
// with the solid a three-tiered six-pointed star (the owner, 2026-12-08). Negatives are pairs: a fault and its fix.
'use strict';
const fs=require('fs'),path=require('path'),vm=require('vm');
const T=require('../../../../tools/ktest.js')(__filename);
const ROOT=path.join(__dirname,'..','..','..','..');
const ctx=vm.createContext({Math,Object,Array,JSON,Set});
for(const f of ['core/rand/08-core-rand.js','kits/ancients/targets/sanctum/8ar0-sanctum-plan.js'])
 vm.runInContext(fs.readFileSync(path.join(ROOT,f),'utf8'),ctx,{filename:f});
const C=vm.runInContext('SANCTUM',ctx),D=C.DIM,P=C.plan(),PI=Math.PI,nT=D.TIERS.length;
const pip=(x,z,p)=>{let c=false;for(let i=0,j=p.length-1;i<p.length;j=i++){if((p[i][1]>z)!==(p[j][1]>z)&&x<(p[j][0]-p[i][0])*(z-p[i][1])/(p[j][1]-p[i][1])+p[i][0])c=!c;}return c;};
const hexOf=A=>C.hex(A.c[0],A.c[1],A.R,A.th+PI/6);
/* a measure of DIM set for one call and put back: what the negatives turn */
const withDim=(set,fn)=>{const old=set();try{return fn();}finally{old();}};

T.ok('the plan is deterministic',JSON.stringify(P)===JSON.stringify(C.plan()));
T.ok('another seed moves the garden',JSON.stringify(P)!==JSON.stringify(C.plan({seed:1})));

/* ---- the mass: between Plymouth's 45.8 Mm3 and Hexahedron's (two pyramids of 480 and 320 m on a 1 km triangle, about 85) ---- */
const massOK=v=>v>45.8e6&&v<85e6;
T.ok('the volume is between Plymouth and Hexahedron',massOK(P.vol),(P.vol/1e6).toFixed(1)+' Mm3');
T.neg('a true hexagram (valleys at 0.577) would be under Plymouth\'s mass: the star is held at 0.70',
 q=>withDim(()=>{const o=D.STAR.q;D.STAR.q=q;return()=>{D.STAR.q=o;};},()=>massOK(C.volume())),1/Math.sqrt(3),.7);
T.ok('the solid is most of the mass',C.solidVolume()>P.vol/2,Math.round(100*C.solidVolume()/P.vol)+'%');
T.ok('the podium is six storeys',D.YP===6*D.SH);
T.ok('the stalk is a sixth of the podium\'s width',Math.abs(D.RK/D.RP-1/6)<1e-9);
T.ok('the solid is two thirds of the podium\'s width',Math.abs(D.RS/D.RP-2/3)<1e-9);

/* ---- the star ---- */
const prows=P.faces.filter(f=>f.kind==='prow'),seams=P.faces.filter(f=>f.kind==='seam'),walls=P.faces.filter(f=>f.kind==='wall');
T.ok('three tiers, each of 24 points: six prows, six seams, twelve walls',P.tiers.length===3&&P.tiers.every(t=>t.pts.length===24)&&
 prows.length===18&&seams.length===18&&walls.length===36);
const dirOf=f=>Math.atan2(f.a[1]+f.b[1],f.a[0]+f.b[0]),near=(a,b)=>Math.abs(Math.atan2(Math.sin(a-b),Math.cos(a-b)))<1e-9;
T.ok('every point of the star stands over the middle of a face of the podium (over a gate)',prows.every(f=>near(dirOf(f),C.FACE_P(f.point))));
T.ok('every valley of the star faces a corner of the podium (a ministry)',seams.every(f=>near(dirOf(f),C.FACE_S((f.point+1)%6))));
T.ok('it is a star: its valleys stand well inside its points',P.tiers.every(t=>{const r=t.pts.map(q=>Math.hypot(q[0],q[1]));
 return Math.min(...r)<.75*Math.max(...r);}));
T.ok('every face\'s normal is a unit vector pointing out',P.faces.every(f=>Math.abs(Math.hypot(f.n[0],f.n[1])-1)<1e-9&&f.n[0]*(f.a[0]+f.b[0])+f.n[1]*(f.a[1]+f.b[1])>0));
const stepsBack=()=>{for(let i=1;i<nT;i++)if(!C.outline(i).every(q=>C.inSolid(q[0],q[1],8,i-1)))return false;return true;};
T.ok('every tier steps back at least 8 m from the one below: terraces',stepsBack());
T.neg('a tier as wide as the one below leaves no terrace',
 R=>withDim(()=>{const o=D.TIERS[1][0];D.TIERS[1][0]=R;return()=>{D.TIERS[1][0]=o;};},stepsBack),D.TIERS[0][0],D.TIERS[1][0]);
T.ok('the tiers stack from the stalk\'s top to the roof',P.tiers[0].y0===D.YS0&&P.tiers[nT-1].y1===D.YS1&&P.tiers.every((t,i)=>!i||t.y0===P.tiers[i-1].y1));
T.ok('every band and window hangs on a long wall',P.bands.concat(P.windows).every(b=>P.faces[b.face].kind==='wall'));
T.ok('a wall\'s windows fit it, with a pier between',P.windows.every(w=>w.n*(w.w+3)<P.faces[w.face].L&&w.h>12));
T.ok('a band at every sixth storey of every wall, none at a tier\'s foot or top',P.bands.every(b=>{const f=P.faces[b.face];return b.y>f.y0&&b.y<f.y1&&(b.y-f.y0)%D.BAND===0;}));

/* ---- the podium ---- */
T.ok('six gates, six atria, six light wells',P.gates.length===6&&P.atria.length===6&&P.wells.length===6);
T.ok('a face sculpture over every gate',P.add.filter(a=>a.kind==='head'&&/gate/.test(a.id)).length===6);
const open=A=>hexOf(A).every(q=>!C.inSolid(q[0],q[1],0));
T.ok('every atrium is open to the sky (outside the star\'s plan)',P.atria.every(open));
T.neg('an atrium drawn in under a point of the star is not open to the sky',r=>open({c:[0,r],R:D.ATR,th:PI/2}),240,D.ATC);
const apP=D.RP*Math.cos(PI/6);
T.ok('every gate\'s passage runs from the face to its atrium',P.atria.every(A=>Math.abs(D.ATC+D.ATR*Math.cos(PI/6)+D.GATED-apP)<.5));

/* ---- the wells ---- */
const wellIn=W=>hexOf(W).every(q=>C.inSolid(q[0],q[1],10,nT-1));
T.ok('every light well is inside the top tier with 10 m of wall to spare (so inside every tier)',P.wells.every(wellIn));
T.neg('a well where the hexagon\'s stood (150 m out) breaks the star\'s valley',r=>wellIn({c:[r,0],R:D.WR,th:0}),150,D.WC);
const cap=C.star12(0,0,D.CAP.R,D.STAR.a0,D.STAR.q);
T.ok('no well over the stalk or its corbel',P.wells.every(W=>hexOf(W).every(q=>!pip(q[0],q[1],cap))));

/* ---- the roof and the points ---- */
const starAt=c=>C.star12(c.c[0],c.c[1],c.R0+1,c.th,c.q);
T.ok('six towers on the roof, a point of each outward, inside its edge',P.corners.length===6&&P.corners.every(c=>starAt(c).every(q=>C.inSolid(q[0],q[1],1,nT-1))));
T.ok('six pinnacles on the upper terrace: on the middle tier, clear of the top one',P.pinnacles.length===6&&
 P.pinnacles.every(c=>starAt(c).every(q=>C.inSolid(q[0],q[1],1,nT-2)&&!C.inSolid(q[0],q[1],-1,nT-1))));
const prowHeads=P.add.filter(a=>a.prow);
T.ok('six gold faces on the lower terrace, each over its gate',prowHeads.length===6&&prowHeads.every((h,k)=>h.metal==='gold'&&h.at[1]===P.tiers[1].y0&&
 C.inSolid(h.at[0],h.at[2],5,0)&&!C.inSolid(h.at[0],h.at[2],-5,1)&&near(Math.atan2(h.at[2],h.at[0]),C.FACE_P(k))));
T.ok('no tower over a well',P.corners.every(c=>P.wells.every(W=>Math.hypot(c.c[0]-W.c[0],c.c[1]-W.c[1])>W.R+c.R0)));
const sp=P.tower.tiers;
T.ok('the spire: two stars, the lower turned against the solid, the upper standing wholly on it',sp.length===2&&near(sp[0].a0,C.FACE_S(0))&&near(sp[1].a0,D.STAR.a0)&&
 C.star12(0,0,sp[1].R0,sp[1].a0,P.tower.q).every(q=>pip(q[0]*.999,q[1]*.999,C.star12(0,0,sp[0].R1,sp[0].a0,P.tower.q)))&&sp[1].y1-P.tower.y0===P.tower.h);
T.ok('the spire stands clear of the wells',P.wells.every(W=>Math.hypot(W.c[0],W.c[1])-W.R>P.tower.R0+10));

/* ---- the Six Ministries, the courts ---- */
T.ok('six ministries, each its own',P.ministries.length===6&&new Set(P.ministries.map(M=>M.name)).size===6);
const minStar=M=>C.star12(M.c[0],M.c[1],M.tiers[0].R0,M.th,M.q);
T.ok('every ministry is a star on a corner of the podium, a point outward, inside its faces',P.ministries.every((M,k)=>near(M.th,k*PI/3)&&near(Math.atan2(M.c[1],M.c[0]),M.th)&&
 minStar(M).every(q=>C.inHex(q[0],q[1],0,0,D.RP-2,PI/6))));
T.ok('every ministry stands in a bay of the star, clear of the solid',P.ministries.every(M=>minStar(M).every(q=>!C.inSolid(q[0],q[1],-10))));
T.ok('twelve garden courts, open to the sky, inside the podium',P.courts.length===12&&P.courts.every(A=>hexOf(A).every(q=>!C.inSolid(q[0],q[1],0)&&C.inHex(q[0],q[1],0,0,D.RP-6,PI/6))));
const sep=(a,b,ra,rb)=>Math.hypot(a[0]-b[0],a[1]-b[1])>ra+rb;
T.ok('no court touches an atrium or a ministry',P.courts.every(A=>P.atria.every(B=>sep(A.c,B.c,A.R,B.R))&&P.ministries.every(M=>sep(A.c,M.c,A.R,M.tiers[0].R0))));

/* ---- the dressing ---- */
const line=P.add.filter(a=>a.line);
T.ok('the podium is lined with heads',line.length>=120,String(line.length));
T.ok('no head stands over a gate',line.every(h=>P.gates.every(g=>Math.hypot(h.at[0]-g.r*Math.cos(g.th),h.at[2]-g.r*Math.sin(g.th))>D.HEAD.clear-2)));
const trees=P.add.filter(a=>a.kind==='tree');
T.ok('the garden, the terraces and the podium are planted',trees.length>300&&['garden','terrace','podium'].every(w=>trees.some(t=>t.id.indexOf(w)>=0)),String(trees.length));
T.ok('no tree in a well',trees.every(t=>!P.wells.some(W=>C.inHex(t.at[0],t.at[2],W.c[0],W.c[1],W.R,W.th))));
T.ok('no tree in an atrium or a court',trees.filter(t=>t.at[1]===D.YP).every(t=>!P.atria.concat(P.courts).some(A=>C.inHex(t.at[0],t.at[2],A.c[0],A.c[1],A.R,A.th))));
T.ok('every terrace tree stands on its terrace: on the tier below, outside the tier above',trees.filter(t=>/terrace/.test(t.id)).every(t=>{
 const i=P.tiers.findIndex(x=>x.y1===t.at[1]);return i>=0&&i<nT-1&&C.inSolid(t.at[0],t.at[2],1,i)&&!C.inSolid(t.at[0],t.at[2],-1,i+1);}));
T.ok('every roof tree stands on the top tier',trees.filter(t=>/garden/.test(t.id)).every(t=>t.at[1]===D.YS1&&C.inSolid(t.at[0],t.at[2],5,nT-1)));
const ids=new Set();let dup=0,bad=0;
for(const a of P.add.concat(P.gates,P.atria,P.courts,P.ministries,P.wells,P.tiers,P.faces,P.terraces,P.bands,P.windows,P.corners,P.pinnacles)){if(ids.has(a.id))dup++;ids.add(a.id);if(a.at&&a.at.some(v=>!isFinite(v)))bad++;}
T.ok('ids unique, positions finite',dup===0&&bad===0,ids.size+' ids');
T.done();
