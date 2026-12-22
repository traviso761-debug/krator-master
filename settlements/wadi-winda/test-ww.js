// node settlements/wadi-winda/test-ww.js: W5's village (settlements/wadi-winda/PLAN.md sections 2-4), each check with a negative
// (tools/ktest.js): the census 400-500; every building a Dasri piece, none overlapping, none in the river or below its flood
// line, none on the leat; the leat falls every metre and the gardens lie below its water; the well-head over the flood; the
// same records twice and the baked file fresh.
'use strict';
const path=require('path');
const T=require('../../tools/ktest.js')(__filename);
const L=require('./ww-load.js');
const X=L.make(),M=L.META,W=WW_VILLAGE;
const hyp=Math.hypot,river=M.streams_lines[0].pts,leat=M.leat_line.pts;
const bedAt=(x,z)=>{let best=1e9,y=0;for(let i=1;i<river.length;i++){const d=W.segD(x,z,river[i-1],river[i]);if(d<best){best=d;y=river[i][2];}}return {d:best,y};};

// 1. the census and the kit
{const band=c=>c.people>=400&&c.people<=500;
 T.ok('the census: '+X.census.people+' people in '+X.census.households+' households',band(X.census));
 T.neg('a village of 900 is caught',band,{people:900},X.census);
 const dasri=ls=>ls.every(l=>L.KIT[l.key]==='dasri');
 T.ok('every building a Dasri piece ('+X.lots.length+')',dasri(X.lots));
 T.neg('a foreign piece is caught',dasri,X.lots.concat([Object.assign({},X.lots[0],{key:'vern_house_poor_a'})]),X.lots);}

// 2. the buildings: apart, out of the river and its flood, off the leat
{const ov=ls=>{const K=ls.map(W.cornersOf);const out=[];for(let i=0;i<ls.length;i++)for(let j=i+1;j<ls.length;j++)if(hyp(ls[i].x-ls[j].x,ls[i].z-ls[j].z)<(ls[i].w+ls[i].d+ls[j].w+ls[j].d)/2){
   if(RG_cross(K[i],K[j]))out.push(ls[i].id+' x '+ls[j].id);}return out;};
 function RG_cross(A,B){for(const Q of [A,B])for(let i=0;i<4;i++){const a=Q[i],b=Q[(i+1)%4],nx=-(b[1]-a[1]),nz=b[0]-a[0];let a0=1e9,a1=-1e9,b0=1e9,b1=-1e9;
   for(const p of A){const d=p[0]*nx+p[1]*nz;a0=Math.min(a0,d);a1=Math.max(a1,d);}for(const p of B){const d=p[0]*nx+p[1]*nz;b0=Math.min(b0,d);b1=Math.max(b1,d);}if(a1<b0+.01||b1<a0+.01)return false;}return true;}
 const o=ov(X.lots);
 T.ok('no two buildings overlap',o.length===0,o.slice(0,4).join(', '));
 T.neg('a building over another is caught',ls=>ov(ls).length===0,X.lots.concat([Object.assign({},X.lots[5],{id:'dup',x:X.lots[5].x+1})]),X.lots);
 const wet=ls=>ls.filter(l=>W.cornersOf(l).some(c=>{const b=bedAt(c[0],c[1]);return b.d<20||L.ground(c[0],c[1])<b.y+M.flood_m||W.toLine(c[0],c[1],leat)<4;}));
 const B=wet(X.lots);
 T.ok('no building in the river, below its flood line or on the leat',B.length===0,B.map(l=>l.id).join(', '));
 const r=river[Math.floor(river.length/2)];
 T.neg('a house in the river is caught',ls=>wet(ls).length===0,[Object.assign({},X.lots[0],{x:r[0],z:r[1]})],[X.lots[0]]);}

// 3. the water: the leat falls every metre; every garden bed lies under the leat's water; the well-head over the flood
{const falls=P=>P.every((p,i)=>i===0||p[2]<P[i-1][2]);
 T.ok('the leat falls along all its '+leat.length+' points ('+leat[0][2]+' to '+leat[leat.length-1][2]+' m)',falls(leat));
 T.neg('a leat that climbs is caught',falls,leat.concat([[0,0,leat[leat.length-1][2]+1]]),leat);
 const under=fs=>fs.every(f=>{let best=1e9,ly=0;for(let k=1;k<leat.length;k++){const d=W.segD(f.x,f.z,leat[k-1],leat[k]);if(d<best){best=d;ly=leat[k][2];}}
   return W.cornersOf(f).every(c=>L.ground(c[0],c[1])<ly);});
 T.ok(X.fields.length+' garden beds, every one under the leat\'s water',X.fields.length>=20&&under(X.fields));
 T.neg('a bed above the leat is caught',under,[Object.assign({},X.fields[0],{x:0,z:0})],[X.fields[0]]);
 const b0=bedAt(0,0);
 T.ok('the well-head stands '+(M.datum_m-b0.y).toFixed(1)+' m over the river ('+b0.d.toFixed(0)+' m off)',M.datum_m>b0.y+M.flood_m+2&&b0.d<2000);}

// 4. the same records twice; the baked file fresh
{const Y=L.make(),k=Z=>JSON.stringify([Z.lots.map(l=>[l.id,l.key,l.x,l.z]),Z.fields.length]);
 T.ok('the same records twice',k(X)===k(Y));
 const cp=require('child_process').spawnSync(process.execPath,[path.join(__dirname,'bake_ww.js'),'--check'],{encoding:'utf8'});
 T.ok('godot/data/wadi-winda/wadi-winda-laid.json is fresh',cp.status===0,(cp.stdout||'')+(cp.stderr||''));}
// the roads out keep clear: no building on a track's first 400 m (the green, where they meet, excepted)
{const sg=(x,z,a,b)=>{const dx=b[0]-a[0],dz=b[1]-a[1],l2=dx*dx+dz*dz||1e-9,t=Math.max(0,Math.min(1,((x-a[0])*dx+(z-a[1])*dz)/l2));return Math.hypot(x-a[0]-t*dx,z-a[1]-t*dz);};
 const onRoads=ls=>ls.filter(q=>Math.hypot(q.x,q.z)>30&&Object.values(M.tracks).some(t0=>{const t=t0.slice(0,13);for(let i=1;i<t.length;i++)if(sg(q.x,q.z,t[i-1],t[i])<Math.max(q.w,q.d)/2+1)return true;return false;}));
 const R=onRoads(X.lots);
 T.ok('no building stands on a road out ('+Object.keys(M.tracks).length+' tracks)',R.length===0,R.slice(0,4).map(q=>q.id).join(', '));
 const t1=M.tracks.pin[4];
 T.neg('a compound on the pin road is caught',ls=>onRoads(ls).length===0,X.lots.concat([Object.assign({},X.lots[5],{id:'onroad',x:t1[0],z:t1[1]})]),X.lots);}
T.done();
