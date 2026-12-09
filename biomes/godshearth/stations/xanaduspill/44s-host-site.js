// ================================================================= HOST — GODSHEARTH, STATION 4, THE SPILLWAY (`xanaduspill`; PLAN.md section 7)
// Site 5.1 px 845,1422 (3,380 m breach gorge, 1.05 atm, Cwb +8.5 degC): the incised outlet gorge cut through tibasalt, Pele's-Amber glass horizons,
// and obsidian-pancake sills toward the 1.4 km cataract drop into the Vale of Xanadu. Six stepped emerald-turquoise hydrothermal pools cascade south
// between steaming gorge-bench solfatara fissures, roiling acid mud-cauldrons, pyrite-encrusted sulfide chimneys, and gorge-ledge Climax Hearths.
const GH_DATUM=3380;
const GH_MH=(x,z)=>{const M=GH_MODEL,n=2*M.R+1,u=clamp(x/M.cell+M.R,0,n-1.001),v=clamp(z/M.cell+M.R,0,n-1.001),i=Math.floor(u),j=Math.floor(v),fu=u-i,fv=v-j,h=M.h;
 return (h[j*n+i]*(1-fu)*(1-fv)+h[j*n+i+1]*fu*(1-fv)+h[(j+1)*n+i]*(1-fu)*fv+h[(j+1)*n+i+1]*fu*fv)-(GH_DATUM-M.datum);};
const GH_MWET=(x,z)=>{const M=GH_MODEL,n=2*M.R+1,i=Math.round(clamp(x/M.cell+M.R,0,n-1)),j=Math.round(clamp(z/M.cell+M.R,0,n-1));return M.wet[j*n+i]===1;};

const gorgeX=z=>38*Math.sin(z*.0032+.5)+18*Math.cos(z*.0071-.8);
const GH_SPILL_POOLS=[
 {z:-360,r:34,y:16.5,name:'Spillway head thermal pool'},
 {z:-210,r:36,y:12.0,name:'Upper breach emerald pool'},
 {z:-65,r:38,y:7.4,name:'Solfatara gorge cauldron pool'},
 {z:85,r:36,y:2.8,name:'Obsidian-bench cataract basin'},
 {z:235,r:40,y:-2.2,name:'Lower sulfur-terrace plunge pool'},
 {z:395,r:44,y:-7.8,name:'Xanadu brink threshold basin'}
].map(p=>Object.assign(p,{x:gorgeX(p.z)}));

const GH_EAST_LINE=[[135,-380],[158,-60],[142,290]];
const GH_WEST_LINE=[[-145,-310],[-162,40],[-138,340]];

function ghGorgeWalls(x,z){
 const cx=gorgeX(z),lat=Math.abs(x-cx);
 // Broad inner thermal bench (`lat` 48..210 m), then towering 135 m stepped tibasalt & amber-bead gorge walls (`lat > 210 m`)
 const bench=smooth(42,105,lat)*8.5;
 const wallIn=Math.max(0,lat-205);
 const raw=Math.min(148,wallIn*.42+22*smooth(12,75,wallIn));
 const stepH=15,st=Math.floor(raw/stepH)*stepH+stepH*smooth(.18,.82,(raw%stepH)/stepH);
 const slopeSouth=-z*.026;
 return slopeSouth+bench+mix(raw,st,.65)+5*(fbm(x*.009,z*.009,8402,3)-.5)*smooth(10,90,wallIn);
}

function ghLand(x,z){
 const n=fbm(x*.002+1.4,z*.002-2.2,8403,3)-.5,n2=fbm(x*.01,z*.01,8404,2)-.5;
 let h=4.5+3.8*n+.55*n2+ghGorgeWalls(x,z);
 for(let i=0;i<GH_SPILL_POOLS.length;i++){
  const p=GH_SPILL_POOLS[i],d=Math.hypot(x-p.x,z-p.z);
  if(d<p.r+14){
   const apr=smooth(p.r+14,p.r+2,d);
   h=Math.max(h,mix(h,p.y+.34,apr));
   if(d<p.r+1.8)h=Math.min(h,p.y-1.15+.95*smooth(p.r-3,p.r+1.7,d));
  }
 }
 return h;
}

function ghMeadow(x,z){
 const g=GEYSER.at(x,z);
 if(g.spring>0||g.sinter>.15||g.film>.1||g.acid>.1||g.mud>.05||g.dead>.2)return 0;
 const lat=Math.abs(x-gorgeX(z));
 if(lat<54||(lat>210&&lat<480&&FIELD.slope(x,z)>.45))return 0;
 for(let i=0;i<GH_SPILL_POOLS.length;i++){const p=GH_SPILL_POOLS[i];if(Math.hypot(x-p.x,z-p.z)<p.r+10)return 0;}
 const t=Math.max(g.T,typeof GH_HEAT==='function'?GH_HEAT(x,z):STATION_SITE.amb);
 if(t>13)return 0;
 return FIELD.slope(x,z)>.52?0:smooth(13,9.5,t);
}

const STATION_SITE={
 region:'Godshearth: the spillway breach gorge & mud-cauldron cataract (station 4, ideal type)',
 fieldName:'The spillway gorge acid cauldrons & sinter benches',px:[845,1422],
 sky:{px:573,py:1092,pressure:1.05,humidity:.50,clouds:.26},amb:8.5,seed:84,wind:[.15,.9],
 haze:0xcfd4d8,fog:.000075,cold:.18,wet:.50,climate:{cold:true},skyGround:0x38362c,uplandH:50,
 field:{x:70,z:-20,r:260,e:.95},
 land:ghLand,
 waterH:(x,z)=>{for(let i=0;i<GH_SPILL_POOLS.length;i++){const p=GH_SPILL_POOLS[i];if(Math.hypot(x-p.x,z-p.z)<=p.r)return p.y;}return -1e9;},
 sink:(x,z)=>z>1280||Math.abs(x-gorgeX(z))<44,
 far:{label:'The spillway breach gorge dropping south toward the 1.4 km Xanadu cataract',haze:[184,190,196],
  h:(x,z)=>{const r=Math.max(Math.abs(x),Math.abs(z)),k=smooth(3200,6800,r);return mix(ghLand(x,z),GH_MH(x,z),k);},
  color:(x,z,y)=>{const L=a=>a.map(v=>Math.pow(v/255,2.2)),m=(a,b,t)=>a.map((v,i)=>v+(b[i]-v)*t),n=clamp(fbm(x*.003,z*.003,8405,2),0,1);
   let c=m(L([96,104,56]),L([118,110,66]),n);c=m(c,L([44,40,42]),smooth(60,380,y));
   c=m(c,L([212,106,34]),.45*smooth(70,650,y)*smooth(.65,.92,Math.abs(Math.sin(y/55))));
   return m(c,L([236,242,248]),smooth(2400,3000,y)*(.75+.25*n));}},
 thermal:()=>FIELD_SPEC({seed:84,r:250,e:.95,amb:8.5,
  geysers:{n:4,H:[14,38],period:[2400,16000],dur:[110,820],kinds:['cone','fountain','cone'],names:['The gorge-ledge geyser','The cataract spouter']},spouters:4,
  springs:{n:11,r:[3.0,8.5],temp:[.50,1],big:22,minerals:['sulfur','iron','sinter','sulfur'],names:['The acid-brim cauldron']},
  acid:{n:2,r:76,mud:10,fumaroles:14},fumaroles:{n:6},runLen:380}),
 passes:[],floor:false,
 flora:{yareta:{cell:9,R:1200,accept:(x,z)=>ghMeadow(x,z)*.20}},
 take:{build:'godshearth',hour:16.2,guards:false,title:'Krator biome — Godshearth: the spillway breach gorge (station 4)',
  types:{'hearths/field':'pass','field/flora':'pass','godshearth/turf':'pass','godshearth/climax':'pass'},
  exportProfile:['registry','items','buckets','materials','textures','terrain','stage','atmos','water'],
  hint:"Godshearth, station 4 (3,380 m breach gorge, 1.05 atm, Cwb +8.5 °C): the incised outlet gorge descending south toward the 1.4 km cataract drop into the Vale of Xanadu. Six stepped emerald-turquoise hydrothermal cataract pools cascade between 135 m stratified tibasalt and Pele's-Amber gorge walls, flanked by roiling acid mud-cauldrons, sulfide chimneys, Boil Cups, and 5-stage Climax Hearths along the gorge-bench fissures.",
  plant:it=>GHTURF.plantOfItem(it)||(typeof HEARTH!=='undefined'?HEARTH.plantOfItem(it):null),
  views:()=>({
   'Spillway cataract pools & stratified gorge':[-95,terrainH(-95,-265)+28,-265,12,2,120],
   'Gorge-bench climax hearths & mud cauldrons':[185,terrainH(185,110)+18,110,45,6,-60],
   'Looking up the stepped mineral cataract':[72,terrainH(72,330)+20,330,-8,10,-120],
   'Xanadu brink overlook south':[115,terrainH(115,210)+26,210,0,-25,780],
   'Sinter-striders & gorge fauna':(function(){const p=(window._fauna&&window._fauna.bySpeciesPos&&window._fauna.bySpeciesPos['sinter-strider'])||[12,8,-65];return[p[0]+12,terrainH(p[0]+12,p[2]-10)+4.5,p[2]-10,p[0],p[1]+1.0,p[2]];})(),
   'From above':[720,640,740,0,0,0]
  }),
  erupt:{'Spillway cataract pools & stratified gorge':'g0','Gorge-bench climax hearths & mud cauldrons':'g0'},
  checks:(add,P)=>{const F=window._field||{trees:[],counts:{}};
   add('gorge-bench climax hearths across all 5 stages with organ-hearths, boil cups, shade caps & brimstone lilies',GHC.climax(window._climax));
   add('endemic & caldera fauna across all 7 species in strict thermal niches + KHAZ hunter territories',GHC.fauna());
   add('hearth trees strictly on 25-60 degC gorge-bench ground',GHC.trees(F.trees));
   add('all 6 stepped spillway cataract pools descend monotonically north-to-south',GHC.pools());
   add('incised gorge walls rise > 110 m above the cataract floor',GHC.gorge());
   add('outer caldera & Godthrone walls stand > 5.5 km from the model',GHC.walls());},
  negatives:(add)=>{
   add('missing juvenile stage',GHC.climax({stages:{seedling:4,sapling:4,juvenile:0,mature:4,veteran:4},siphonOrgans:3,boilCups:6,shadeCaps:5,brimstoneLilies:6,bobbySocks:6}));
   add('fin-mouse on cold gorge rim',GHC.fauna({animals:[{key:'fin-mouse',nicheTemp:9}],byKey:{'fin-mouse':2,'fin-owl':2,'hearth-stalker':1,'sinter-strider':2,'frost-trunker':4,'cinder-crawler':2,'cavern-leaper':2},hunters:1,missing:[]}));
   add('a hearth tree on cold rim rock',GHC.trees([{x:450,z:0,heat:8}]));
   add('inverted cataract pools',GHC.pools(25));
   add('flat gorge walls',GHC.gorge(15));
   add('flat outer walls',GHC.walls({tris:5000,top:[0,1,2,3].map(()=>({abs:3600,km:20,deg:.1}))}));}}
};

const GH_TURF=new THREE.Color(.39,.44,.22),GH_TURF2=new THREE.Color(.52,.47,.25),GH_TIBAS=new THREE.Color(.11,.105,.12),GH_AMBER=new THREE.Color(.84,.38,.10),GH_PALAG=new THREE.Color(.66,.46,.17),GH_COAL=new THREE.Color(.08,.075,.08),GH_SULFUR=new THREE.Color(.88,.75,.16);
const STATION_GROUND={
 patches:[{name:'The spillway breach gorge & cataract pools',x0:-480,z0:-520,x1:480,z1:520,cs:2,tol:.04,fine:true}],
 paint:(x,z,y,g,c,GA,slope)=>{
  const lat=Math.abs(x-gorgeX(z)),onWall=smooth(195,245,lat);
  let prFilm=0,prHeat=0,prDx=GA.dx,prDz=GA.dz;
  const SP=LAYOUT.springs||[];
  for(let i=0;i<SP.length;i++){
   const sp=SP[i],dx=x-sp.x,dz=z-sp.z,dist=Math.hypot(dx,dz),reach=sp.r*1.8+18;
   if(dist>sp.r*.92&&dist<sp.r+reach){
    const ang=Math.atan2(dz,dx),tend=.55+.45*Math.sin(ang*7+i*1.9)*.6+.45*fbm(x*.035+i,z*.035-i,8414,2);
    const u=(dist-sp.r)/(reach*Math.max(.35,tend));
    if(u<1){const w=(1-smooth(.35,1,u))*smooth(0,.08,u);if(w>prFilm){prFilm=w;prHeat=clamp((sp.temp==null?.8:sp.temp)*(.56-.48*u),.04,.54);prDx=dx/(dist||1)*.5+.5;prDz=dz/(dist||1)*.5+.5;}}
   }
  }
  const rock=Math.max(smooth(.36,.68,slope),onWall),t=typeof GH_HEAT==='function'?GH_HEAT(x,z):STATION_SITE.amb;
  const warm=smooth(14,29,t)*(1-onWall*.75),sulf=smooth(56,82,t)*(1-g.spring);
  let ter=smooth(58,28,lat);
  for(let i=0;i<GH_SPILL_POOLS.length;i++){const p=GH_SPILL_POOLS[i];ter=Math.max(ter,smooth(p.r+14,p.r+1,Math.hypot(x-p.x,z-p.z)));}
  const turf=clamp((1-rock)*(1-ter)*(1-g.sinter)*(1-g.acid)*(1-g.mud)*(1-g.spring)*(1-warm),0,1);
  const sw=clamp(fbm(x*.006,z*.006,8409,2)*1.3-.15,0,1);
  c.lerp(GH_TURF.clone().lerp(GH_TURF2,sw),turf*.82);
  if(rock>.02){
   const warp=5.0*fbm(x*.008,z*.008,8411,2),yh=y+warp;
   const b1=smooth(.68,.92,Math.abs(Math.sin(yh*.21))),b2=smooth(.74,.95,Math.abs(Math.sin(yh*.47+1.1)));
   const wallC=GH_TIBAS.clone().lerp(GH_PALAG,b2*.56).lerp(GH_AMBER,b1*.86);
   c.lerp(wallC,rock*.94);
  }
  c.lerp(GH_COAL,warm*(1-g.spring)*.84);
  c.lerp(GH_SULFUR,sulf*.75);
  if(prFilm>GA.film){GA.film=prFilm;GA.heat=Math.max(GA.heat,prHeat);GA.dx=prDx;GA.dz=prDz;}
  GA.terr=Math.max(GA.terr||0,ter*.92);GA.sinter=Math.max(GA.sinter||0,ter*.52);
  GA.rock=Math.max(GA.rock||0,rock*(1-onWall*.55));GA.sand=Math.max(GA.sand||0,onWall*.75);GA.vent=Math.max(GA.vent||0,sulf*.86);
  GA.r=c.r;GA.g=c.g;GA.b=c.b;GA.grass=Math.max(GA.grass||0,turf);
 },
 layers:[['litter','0.42'],['grass','grass*0.92','mix(vec3(1.0),base*3.1,0.38)','turf'],
  ['moss','grass*smoothstep(0.03,0.09,heat)*(1.0-smoothstep(0.2,0.32,heat))*0.85'],['rock','rock','mix(vec3(1.0),base*3.4,0.75)'],['sand','sand','base*5.2','amber strata'],
  ['sinter','dead*0.75','vec3(0.86,0.84,0.80)','dead sinter'],['sinter','sin_','mix(vec3(0.84,0.82,0.78),vec3(1.04,1.01,0.96),_sk)'],
  ['clay','acid*0.9','mix(vec3(1.0),base*1.45,0.62)'],['mud','mud*0.95']],
 mats:'vec3 c=vec3(0.54,0.18,0.07);c=mix(c,vec3(0.92,0.38,0.07),smoothstep(0.08,0.19,h));c=mix(c,vec3(0.98,0.64,0.09),smoothstep(0.22,0.34,h));c=mix(c,vec3(0.95,0.84,0.18),smoothstep(0.37,0.46,h));c=mix(c,vec3(0.26,0.82,0.52),smoothstep(0.48,0.54,h));c=mix(c,vec3(0.18,0.80,0.86),smoothstep(0.54,0.59,h));return pow(c,vec3(2.2));'
};
