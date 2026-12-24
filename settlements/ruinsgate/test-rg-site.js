// node settlements/ruinsgate/test-rg-site.js: Ruinsgate's records (settlements/ruinsgate/PLAN.md sections 2-4), each check with a
// negative (tools/ktest.js): every piece and tent on the bench, level and clear of the ruin's footprint and of each other; the
// census the tune's 450 by its four parts; the cisterns on their shelves and enough for 200,000 l a day for three weeks; the
// overlook at its ley record's px; the bench's cut and fill balanced; the same records twice and the baked file fresh.
'use strict';
const path=require('path');
const T=require('../../tools/ktest.js')(__filename);
const L=require('./rg-load.js');
const X=L.make(),M=L.META,D=M.datum_m,B=M.bench;
const all=X.lots.concat(X.tents),C=R=>R.map(RG_SITE.corners);

// 1. on the bench, level, east of the ruin, none overlapping
{const off=R=>R.filter(r=>RG_SITE.corners(r).some(p=>p[0]<240||p[0]>B.x1-4||Math.abs(p[1])>B.hz-4||Math.abs(L.ground(p[0],p[1])-D)>0.6));
 const o=off(all);
 T.ok('all '+all.length+' pieces and tents stand on the bench, east of the ruin',o.length===0,o.slice(0,4).map(r=>r.id).join(', '));
 T.neg('a tent in the ruin is caught',R=>off(R).length===0,[Object.assign({},X.tents[0],{x:150})],[X.tents[0]]);
 const ov=R=>{const K=C(R);let n=0;for(let i=0;i<R.length;i++)for(let j=i+1;j<R.length;j++)if(RG_SITE.crosses(K[i],K[j],.2))n++;return n;};
 T.ok('no two overlap, none short',ov(all)===0&&X.short.length===0,String(X.short));
 T.neg('a tent on another is caught',R=>ov(R)===0,X.tents.concat([Object.assign({},X.tents[2],{id:'dup',x:X.tents[2].x+.5})]),X.tents);}

// 2. the census: the tune's 450 (divers 180, the post and the water board 60, muster hands 80, families 130)
{const cenOk=c=>c.total===450&&Math.abs(c.divers-180)<=3&&c.post===60&&c.muster===80&&c.families===130;
 T.ok('the census: '+JSON.stringify(X.census),cenOk(X.census));
 T.neg('a camp of 220 divers is caught',cenOk,Object.assign({},X.census,{divers:220,total:490}),X.census);
 const roles=['post','water-board','serai','salvage'];
 T.ok('the post, the water board, the caravanserai and the salvage yards are placed',roles.every(r=>X.lots.some(q=>q.role===r)));}

// 3. the cisterns: on their shelves (level under each tank), above the cut, three weeks of 200,000 l a day
{const lev=cs=>cs.filter(c=>{const hs=[[-1,-1],[1,-1],[1,1],[-1,1]].map(([a,b])=>L.ground(c.x+a*c.w/2,c.z+b*c.d/2));return Math.max(...hs)-Math.min(...hs)>0.8||c.z<B.hz;});
 const bad=lev(X.cisterns);
 T.ok(X.cisterns.length+' covered tanks level on their shelves above the cut ('+Math.round(X.cistern_litres/1e6*10)/10+' Ml)',bad.length===0&&X.cistern_litres>=21*200000,bad.map(c=>c.id).join(', '));
 T.neg('a tank on the cut face is caught',cs=>lev(cs).length===0,[Object.assign({},X.cisterns[0],{z:B.hz+8})],[X.cisterns[0]]);}

// 4. the overlook at its ley record's px (openworld/ley_lines_scope.json mg_ruinsgate_overlook: 972,1184)
{const megOk=m=>Math.abs(m.x-(972-M.px[0])*M.m_per_px)<1&&Math.abs(m.z-(1184-M.px[1])*M.m_per_px)<1&&m.sil==='labyrinth_cubes'&&m.state==='ruined';
 T.ok('the overlook megalith at px 972,1184, ruined labyrinth cubes',megOk(X.megalith));
 T.neg('an overlook moved is caught',megOk,Object.assign({},X.megalith,{x:0}),X.megalith);}

// 5. the bench's earthworks: the cut fills the fill within 10 %
{const earthOk=b=>Math.abs(b.cut_m3-b.fill_m3)<=0.1*Math.max(b.cut_m3,b.fill_m3);
 T.ok('the bench\'s cut ('+B.cut_m3+' m3) and fill ('+B.fill_m3+' m3) balance',earthOk(B));
 T.neg('a bench short of fill is caught',earthOk,Object.assign({},B,{fill_m3:B.cut_m3*0.5}),B);}

// 6. the same records twice; the baked file fresh
{const Y=L.make(),k=Z=>JSON.stringify([Z.lots,Z.tents.map(t=>[t.id,t.x,t.z]),Z.cisterns.length]);
 T.ok('the same records twice',k(X)===k(Y));
 const cp=require('child_process').spawnSync(process.execPath,[path.join(__dirname,'bake_ruinsgate.js'),'--check'],{encoding:'utf8'});
 T.ok('godot/data/ruinsgate/ruinsgate-laid.json is fresh',cp.status===0,(cp.stdout||'')+(cp.stderr||''));}
T.done();
