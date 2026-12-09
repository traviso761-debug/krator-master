// ================================================================= HOST — Amber Headwall build & checks (`amberheadwall`; PLAN.md section 7)
const GH_DEAD_BENCH={x:-340,z:190,name:'An extinct slump-bench sinter spring in opalized bobby-sock rings'};
function STATION_BUILD(){
 if(typeof HEARTH==='undefined'||!HEARTH.layout)return null;
 const q=new URLSearchParams(location.search),Q=q.has('q')?+q.get('q'):1;
 const mask=(x,z)=>{const g=GEYSER.at(x,z);if(g.spring>0||g.sinter>.25||g.acid>.2||g.film>.3||g.mud>.1||ghWallScarp(x,z)>16)return 0;
  for(let i=0;i<GH_POOLS.length;i++){const p=GH_POOLS[i];if(Math.hypot(x-p.x,z-p.z)<p.r+4)return 0;}
  if(GEYSER.blocked&&GEYSER.blocked(x,z,2))return 0;return BIO.mask(x,z);};
 HEARTH.parts('rim');
 let F=null,D=null;BIO.cur='hearths/field';
 try{
  F=HEARTH.layout({therm:THERM_F,at:[0,-185],R:680,dress:'rim',seed:KRAND.hash(8330,848,1375),toward:{az:0,alt:48},ground:terrainH,mask,q:Q*.14});
  D=HEARTH.layout({therm:THERM_F,at:[GH_DEAD_BENCH.x,GH_DEAD_BENCH.z],R:85,dress:'rim',seed:KRAND.hash(8331,848,1375),ground:terrainH,mask,deadRings:[24,78],q:Q*.35});
 }catch(e){reportErr('hearths: '+e.stack);}
 BIO.cur='godshearth/turf';
 try{window._turf=GHTURF.place({at:[0,120],R:1180,cell:3.4,accept:(x,z)=>ghMeadow(x,z)*.48,q:Q});}catch(e){reportErr('turf: '+e.stack);}
 BIO.cur='godshearth/climax';
 try{
  const poolBasins=GH_POOLS.map(p=>{const poly=[];for(let k=0;k<28;k++){const a=k/28*TAU;poly.push([p.x+Math.cos(a)*p.r,p.z+Math.sin(a)*p.r]);}return{y:p.y,poly};});
  window._climax=GHTURF.placeClimax({
   at:[0,-80],R:880,seed:KRAND.hash(8335,848,1375),q:Q,treeCell:9.8,density:1.22,
   heat:GH_HEAT,mask,water:waterH,toward:{az:0,alt:48},
   springs:GEYSER.R?GEYSER.R.springs:[],
   terraceBasins:poolBasins,
   deadCenters:[{x:GH_DEAD_BENCH.x,z:GH_DEAD_BENCH.z,r0:22,r1:76,n:44}],
   obsidianZones:[
    {name:'West ring-fault tibasalt talus & block apron',kind:'tibasalt',x:-260,z:-245,r:165,e:.55,n:24,w0:10,w1:26,hMul:.34},
    {name:'East ring-fault tibasalt & obsidian dike buttress',kind:'tibasalt',x:270,z:-255,r:170,e:.55,n:24,w0:10,w1:28,hMul:.34}
   ],
   fumaroles:GH_FUM.concat((GEYSER.R&&GEYSER.R.fumaroles)||[])
  });
 }catch(e){reportErr('climax: '+e.stack);}
 BIO.cur=null;
 REGISTER({name:GH_DEAD_BENCH.name,x:GH_DEAD_BENCH.x,z:GH_DEAD_BENCH.z,y:terrainH(GH_DEAD_BENCH.x,GH_DEAD_BENCH.z)-2,r:82,h:18});
 REGISTER({name:'The northern ring-fault tibasalt & Pele\'s-Amber collapse scarp',x:0,z:-680,y:0,r:620,h:360});
 const allTrees=(F?F.trees:[]).concat((window._climax&&window._climax.trees)||[]);
 allTrees.forEach(T=>OBSTACLES.push({x:T.x,z:T.z,r:T.r+.6,y0:T.y-1,y1:T.y+T.H+2}));
 window._field=F?{trees:allTrees,counts:Object.assign({},F.counts,{dead:(F.counts.dead||0)+(D?D.counts.dead:0)})}:null;
 return window._field;
}

const GHC={
 climax:c=>{if(!c||!c.stages)return{ok:false,detail:'no climax pass'};
  const stg=['seedling','sapling','juvenile','mature','veteran'],miss=stg.filter(k=>!(c.stages[k]>0));
  const ok=!miss.length&&c.siphonOrgans>0&&c.boilCups>0&&c.shadeCaps>0&&c.brimstoneLilies>0&&c.bobbySocks>0;
  return{ok,detail:miss.length?'missing: '+miss.join(', '):'stages '+stg.map(k=>k+':'+c.stages[k]).join(' ')+', organs '+c.siphonOrgans+', boilCups '+c.boilCups};},
 trees:T=>{const bad=T.filter(t=>{const v=t.heat!=null?t.heat:GH_HEAT(t.x,t.z);return v<25||v>60;});return{ok:T.length>0&&!bad.length,detail:bad.length?bad.length+' trees off 25-60 degC':T.length+' hearth trees on 25-60 degC'};},
 scarp:hOverride=>{const topH=hOverride==null?(terrainH(-140,-980)-terrainH(-140,80)):hOverride;return{ok:topH>220,detail:'northern ring-fault scarp relief '+topH.toFixed(0)+' m over slump bench'};},
 walls:W=>{const w=W||window._walls;if(!w)return{ok:false,detail:'no walls'};const hi=w.top.filter(t=>t.abs>5500).length;
  return{ok:w.tris>1000&&hi>=2&&w.top.every(t=>t.deg<22),detail:w.top.map((t,i)=>['E-S','S-W','W-N','N-E'][i]+' '+t.abs+' m').join('; ')};}
};
