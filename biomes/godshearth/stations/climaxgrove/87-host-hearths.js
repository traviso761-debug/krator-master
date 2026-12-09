// ================================================================= HOST — Climax Grove build & checks (`climaxgrove`; PLAN.md sections 4, 7)
function STATION_BUILD(){
 if(typeof HEARTH==='undefined'||!HEARTH.layout)return null;
 const q=new URLSearchParams(location.search),Q=q.has('q')?+q.get('q'):1;
 const mask=(x,z)=>{const g=GEYSER.at(x,z);if(g.spring>0||g.sinter>.25||g.acid>.22||g.film>.3||g.mud>.1)return 0;
  if(GEYSER.blocked&&GEYSER.blocked(x,z,2))return 0;return BIO.mask(x,z);};
 HEARTH.parts('rim');
 let F=null,D=null;BIO.cur='hearths/field';
 try{
  F=HEARTH.layout({therm:THERM_F,at:[0,0],R:960,dress:'rim',seed:KRAND.hash(8230,836,1388),toward:{az:22,alt:50},ground:terrainH,mask,q:Q*.12});
  D=HEARTH.layout({therm:THERM_F,at:[GH_DORMANT.x,GH_DORMANT.z],R:125,dress:'rim',seed:KRAND.hash(8231,836,1388),ground:terrainH,mask,deadRings:[38,118],q:Q*.35});
 }catch(e){reportErr('hearths: '+e.stack);}
 BIO.cur='godshearth/turf';
 try{window._turf=GHTURF.place({at:[0,0],R:1220,cell:3.4,accept:(x,z)=>ghMeadow(x,z)*.48,q:Q});}catch(e){reportErr('turf: '+e.stack);}
 BIO.cur='godshearth/climax';
 try{
  window._climax=GHTURF.placeClimax({
   at:[0,0],R:980,seed:KRAND.hash(8235,836,1388),q:Q,treeCell:12.4,density:1.05,
   heat:GH_HEAT,mask,water:waterH,toward:{az:22,alt:50},
   springs:GEYSER.R?GEYSER.R.springs:[],
   deadCenters:[{x:GH_DORMANT.x,z:GH_DORMANT.z,r0:34,r1:116,n:76}],
   obsidianZones:[
    {name:'South-west obsidian-pancake coulee carapace',x:-520,z:460,r:230,e:.75,n:28,w0:14,w1:34,hMul:.26},
    {name:'North-east vitreous obsidian cryptodome escarpment',x:520,z:-440,r:230,e:.78,n:26,w0:14,w1:34,hMul:.26},
    {name:'Dormant sinter-cone breach obsidian blocks',x:GH_DORMANT.x-62,z:GH_DORMANT.z+50,r:68,e:.85,n:10,w0:8,w1:18,hMul:.28}
   ],
   fumaroles:GH_FUM.concat((GEYSER.R&&GEYSER.R.fumaroles)||[])
  });
 }catch(e){reportErr('climax: '+e.stack);}
 BIO.cur=null;
 REGISTER({name:GH_DORMANT.name,x:GH_DORMANT.x,z:GH_DORMANT.z,y:terrainH(GH_DORMANT.x,GH_DORMANT.z)-3,r:120,h:24});
 const allTrees=(F?F.trees:[]).concat((window._climax&&window._climax.trees)||[]);
 allTrees.forEach(T=>OBSTACLES.push({x:T.x,z:T.z,r:T.r+.6,y0:T.y-1,y1:T.y+T.H+2}));
 window._field=F?{trees:allTrees,counts:Object.assign({},F.counts,{dead:(F.counts.dead||0)+(D?D.counts.dead:0)})}:null;
 return window._field;
}

const GHC={
 climax:c=>{if(!c||!c.stages)return{ok:false,detail:'no climax pass'};
  const stg=['seedling','sapling','juvenile','mature','veteran'],miss=stg.filter(k=>!(c.stages[k]>0));
  const ok=!miss.length&&c.siphonOrgans>=6&&c.boilCups>0&&c.shadeCaps>0&&c.brimstoneLilies>0&&c.bobbySocks>=20;
  return{ok,detail:miss.length?'missing: '+miss.join(', '):'stages '+stg.map(k=>k+':'+c.stages[k]).join(' ')+', organs '+c.siphonOrgans+', boilCups '+c.boilCups+', bobbySocks '+c.bobbySocks};},
 trees:T=>{const bad=T.filter(t=>{const v=t.heat!=null?t.heat:GH_HEAT(t.x,t.z);return v<25||v>60;});return{ok:T.length>0&&!bad.length,detail:bad.length?bad.length+' trees off 25-60 degC':T.length+' hearth trees on 25-60 degC'};},
 ember:P=>{const E=P.filter(p=>p[3]==='biome:hember'),bad=E.filter(p=>{const v=GH_HEAT(p[0],p[2]);return v<58||v>97;});return{ok:E.length>0&&!bad.length,detail:bad.length?bad.length+' off 60-95 degC':E.length+' ember mats on 60-95 degC'};},
 vents:V=>{const L=V||GH_MODEL.vents,hit=L.some(v=>v.kind==='fumarole'&&/grove/.test(v.name));return{ok:hit,detail:hit?'station-2 grove vent line loaded from scale model 5.1':'missing station-2 vent line'};},
 walls:W=>{const w=W||window._walls;if(!w)return{ok:false,detail:'no walls'};const hi=w.top.filter(t=>t.abs>5500).length;
  return{ok:w.tris>1000&&hi>=3&&w.top.every(t=>t.deg<18),detail:w.top.map((t,i)=>['E-S','S-W','W-N','N-E'][i]+' '+t.abs+' m').join('; ')};}
};
