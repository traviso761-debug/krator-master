// ================================================================= HOST — Spillway Gorge build & checks (`xanaduspill`; PLAN.md section 7)
const GH_DEAD_GORGE={x:-155,z:-430,name:'An extinct gorge-shoulder vent ringed by opalized bobby-sock stalks'};
function STATION_BUILD(){
 if(typeof HEARTH==='undefined'||!HEARTH.layout)return null;
 const q=new URLSearchParams(location.search),Q=q.has('q')?+q.get('q'):1;
 const mask=(x,z)=>{const g=GEYSER.at(x,z);if(g.spring>0||g.sinter>.25||g.acid>.22||g.film>.3||g.mud>.1)return 0;
  const lat=Math.abs(x-gorgeX(z));if(lat<48||lat>225)return 0;
  for(let i=0;i<GH_SPILL_POOLS.length;i++){const p=GH_SPILL_POOLS[i];if(Math.hypot(x-p.x,z-p.z)<p.r+6)return 0;}
  if(GEYSER.blocked&&GEYSER.blocked(x,z,2))return 0;return BIO.mask(x,z);};
 HEARTH.parts('rim');
 let F=null,D=null;BIO.cur='hearths/field';
 try{
  F=HEARTH.layout({therm:THERM_F,at:[0,0],R:580,dress:'rim',seed:KRAND.hash(8430,845,1422),toward:{az:0,alt:56},ground:terrainH,mask,q:Q*.14});
  D=HEARTH.layout({therm:THERM_F,at:[GH_DEAD_GORGE.x,GH_DEAD_GORGE.z],R:75,dress:'rim',seed:KRAND.hash(8431,845,1422),ground:terrainH,mask,deadRings:[18,62],q:Q*.35});
 }catch(e){reportErr('hearths: '+e.stack);}
 BIO.cur='godshearth/turf';
 try{window._turf=GHTURF.place({at:[0,0],R:1180,cell:3.4,accept:(x,z)=>ghMeadow(x,z)*.48,q:Q});}catch(e){reportErr('turf: '+e.stack);}
 BIO.cur='godshearth/climax';
 try{
  const poolBasins=GH_SPILL_POOLS.map(p=>{const poly=[];for(let k=0;k<28;k++){const a=k/28*TAU;poly.push([p.x+Math.cos(a)*p.r,p.z+Math.sin(a)*p.r]);}return{y:p.y,poly};});
  window._climax=GHTURF.placeClimax({
   at:[0,0],R:680,seed:KRAND.hash(8435,845,1422),q:Q,treeCell:9.8,density:1.25,
   heat:GH_HEAT,mask,water:waterH,toward:{az:0,alt:56},
   springs:GEYSER.R?GEYSER.R.springs:[],
   terraceBasins:poolBasins,
   deadCenters:[{x:GH_DEAD_GORGE.x,z:GH_DEAD_GORGE.z,r0:16,r1:58,n:38}],
   obsidianZones:[
    {name:'East gorge obsidian-pancake sill buttress',x:215,z:-120,r:130,e:1.6,n:22,w0:10,w1:26,hMul:.32},
    {name:'West gorge tibasalt & obsidian palisade toe',kind:'tibasalt',x:-215,z:90,r:130,e:1.6,n:22,w0:10,w1:26,hMul:.32}
   ],
   fumaroles:GH_FUM.concat((GEYSER.R&&GEYSER.R.fumaroles)||[])
  });
 }catch(e){reportErr('climax: '+e.stack);}
 BIO.cur=null;
 REGISTER({name:GH_DEAD_GORGE.name,x:GH_DEAD_GORGE.x,z:GH_DEAD_GORGE.z,y:terrainH(GH_DEAD_GORGE.x,GH_DEAD_GORGE.z)-2,r:68,h:18});
 REGISTER({name:'The spillway breach gorge walls (tibasalt & Pele\'s-Amber strata)',x:0,z:0,y:-20,r:680,h:210});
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
 pools:lift=>{const u=lift||0,bad=[];for(let i=0;i<GH_SPILL_POOLS.length;i++){const p=GH_SPILL_POOLS[i],y=p.y+(i===3?u:0);
  if(y<=terrainH(p.x,p.z)+.2||(i&&y>=GH_SPILL_POOLS[i-1].y))bad.push(i);}
  return{ok:!bad.length,detail:bad.length?'bad pools: '+bad.join(', '):GH_SPILL_POOLS.length+' stepped cataract pools ('+GH_SPILL_POOLS[0].y+' -> '+GH_SPILL_POOLS[GH_SPILL_POOLS.length-1].y+' m)'};},
 gorge:hOverride=>{const dH=hOverride==null?(terrainH(520,0)-terrainH(gorgeX(0),0)):hOverride;return{ok:dH>110,detail:'incised gorge wall relief '+dH.toFixed(0)+' m'};},
 walls:W=>{const w=W||window._walls;if(!w)return{ok:false,detail:'no walls'};const hi=w.top.filter(t=>t.abs>5500).length;
  return{ok:w.tris>1000&&hi>=2&&w.top.every(t=>t.deg<18),detail:w.top.map((t,i)=>['E-S','S-W','W-N','N-E'][i]+' '+t.abs+' m').join('; ')};}
};
