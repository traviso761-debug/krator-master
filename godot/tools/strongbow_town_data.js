// node godot/tools/strongbow_town_data.js: Strongbow's town as the page lays it (settlements/strongbow/src/40-sb-town.js, the same
// call as export-walk.js), written to godot/strongbow/sb_town.json for strongbow/sb_human.gd: every house's plot and every street,
// in the PAGE's frame (floor y 0, face foot z 0), so a host that stands the design at another scale can keep the houses at human size.
//   lots:   [id, key, x, z, ry, w, d, y, civic, ring]  (front = local +z)
//   ways:   [w, x0, z0, x1, z1, ...]  (the streets, simplified to 0.5 m)
//   line:   the derelict line's bed [w, x0, z0, ...]
//   extras: the plaza's gate, shrine and pavilion: [id, x, z, w, d, y] (grown about their own middles)
'use strict';
const fs=require('fs'),path=require('path'),vm=require('vm');
const ROOT=path.join(__dirname,'..','..'),OUT=path.join(ROOT,'godot','strongbow','sb_town.json');
const {L,P}=require(path.join(ROOT,'settlements','strongbow','test-sb-rooms.js'));
const load=f=>vm.runInThisContext(fs.readFileSync(path.join(ROOT,f),'utf8'),{filename:f});
['core/space/20-core-space.js'].concat(fs.readdirSync(path.join(ROOT,'core','city')).filter(f=>/^\d\d-city-.*\.js$/.test(f)&&!/host/.test(f)).sort().map(f=>'core/city/'+f),
 ['kits/crops/src/10-crop-core.js','kits/crops/src/20-crop-records.js','kits/crops/src/40-crop-query.js','settlements/strongbow/src/40-sb-town.js']).forEach(load);
const DIMS={};
for(const f of ['kits/xanadu/src/87u-xs-build.js','kits/xanadu/src/87v-xs-poor.js'])
 for(const m of fs.readFileSync(path.join(ROOT,f),'utf8').matchAll(/XA\.def\(\{key:'(xa_scrap_[a-z_]+)'.*?,w:([\d.]+),d:([\d.]+),h:([\d.]+)/g))DIMS[m[1]]={w:+m[2],d:+m[3],h:+m[4]};
const T=global.SB_TOWN.make({layout:L,plan:P,dims:(k,v)=>DIMS[k]?{key:k,v:v||0,w:DIMS[k].w,d:DIMS[k].d,h:DIMS[k].h}:null});
const r2=x=>Math.round(x*100)/100,r4=x=>Math.round(x*1e4)/1e4;
const rdp=(p,e)=>{if(p.length<3)return p.slice();const a=p[0],b=p[p.length-1],l=Math.hypot(b[0]-a[0],b[1]-a[1])||1e-9;let m=0,k=0;
 for(let i=1;i<p.length-1;i++){const d=Math.abs((p[i][0]-a[0])*(b[1]-a[1])-(p[i][1]-a[1])*(b[0]-a[0]))/l;if(d>m){m=d;k=i;}}
 return m>e?rdp(p.slice(0,k+1),e).slice(0,-1).concat(rdp(p.slice(k),e)):[a,b];};
const flat=p=>p.reduce((o,q)=>(o.push(r2(q[0]),r2(q[q.length-1])),o),[]);
const part={};for(const p of L.parts)part[p.id]=p;
const extra=(id,w,d)=>{const s=part[id].shape,c=s[0]==='box'?[(s[1]+s[2])/2,(s[3]+s[4])/2]:[s[1],s[2]];return [id,r2(c[0]),r2(c[1]),w,d,part[id].y];};
const out={format:'strongbow-town',from:'settlements/strongbow/src/40-sb-town.js (node godot/tools/strongbow_town_data.js)',
 lots:T.lots.map(q=>[q.id,q.key,r2(q.x),r2(q.z),r4(q.ry),q.w,q.d,r2(q.y),q.civic?1:0,q.ring]),
 ways:T.ways.map(w=>[w.w].concat(flat(rdp(w.pts,.5)))),
 line:[P.line.w].concat(flat(P.line.pts)),
 extras:[extra('sb.plaza.gate',24,44),extra('sb.plaza.shrine',30,24),extra('sb.plaza.pavilion',34,34)]};
fs.writeFileSync(OUT,'{\n'+Object.keys(out).map(k=>JSON.stringify(k)+':'+(Array.isArray(out[k])&&Array.isArray(out[k][0])?'[\n'+out[k].map(r=>JSON.stringify(r)).join(',\n')+'\n]':JSON.stringify(out[k]))).join(',\n')+'\n}\n');
console.log('lots',out.lots.length,'ways',out.ways.length,'segments',out.ways.reduce((a,w)=>a+(w.length-3)/2,0),'line',JSON.stringify(out.line),'extras',JSON.stringify(out.extras),fs.statSync(OUT).size,'bytes');
