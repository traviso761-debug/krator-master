// ================================================================= HOST — GODSHEARTH, STATION 3, THE NORTH WALL (`amberheadwall`; PLAN.md section 7)
// Site 5.1 px 848,1375 (4,120 m slump bench, 0.96 atm, Dwb +4 degC): the caldera's northern ring-fault collapse scarp exposing stepped titanium-basalt
// (`tibasalt`) flows interleaved with blazing "Pele's Amber" orange volcanic glass-bead horizons and ochre palagonite, cut by a glacial meltwater gully
// waterfall plunging into steaming cliff-foot jade-iron travertine pools and a hardy ring-fault Climax Hearth grove.
const GH_DATUM=4120;
const GH_MH=(x,z)=>{const M=GH_MODEL,n=2*M.R+1,u=clamp(x/M.cell+M.R,0,n-1.001),v=clamp(z/M.cell+M.R,0,n-1.001),i=Math.floor(u),j=Math.floor(v),fu=u-i,fv=v-j,h=M.h;
 return (h[j*n+i]*(1-fu)*(1-fv)+h[j*n+i+1]*fu*(1-fv)+h[(j+1)*n+i]*(1-fu)*fv+h[(j+1)*n+i+1]*fu*fv)-(GH_DATUM-M.datum);};
const GH_MWET=(x,z)=>{const M=GH_MODEL,n=2*M.R+1,i=Math.round(clamp(x/M.cell+M.R,0,n-1)),j=Math.round(clamp(z/M.cell+M.R,0,n-1));return M.wet[j*n+i]===1;};
const GH_RING_LINE=[[-520,-195],[-40,-165],[490,-205]];

// Stepped cliff-foot travertine mixing pools fed by the meltwater waterfall + ring-fault hot springs
const GH_POOLS=[
 {x:-12,z:-205,r:32,y:5.2,name:'Cliff-foot plunge cauldron (meltwater meeting 88 degC ring-fault vents)'},
 {x:8,z:-128,r:28,y:3.4,name:'Upper jade-iron travertine mixing basin'},
 {x:-18,z:-58,r:25,y:1.8,name:'Lower Pele\'s-Amber travertine gour'}
];

function ghWallScarp(x,z){
 // Ring-fault headwall rises sharply north of z = -230 (`z` negative = north)
 const wallZ=-235+38*Math.sin(x*.0028+.4)+22*(fbm(x*.006,1.7,8301,2)-.5);
 const into=Math.max(0,wallZ-z);
 if(into<=0)return 0;
 const raw=Math.min(340,into*.44+28*smooth(15,95,into)+36*smooth(140,290,into));
 // Stepped tibasalt & Pele's-Amber flow ledges + central meltwater gully notch around x ~ -12
 const stepH=18,st=Math.floor(raw/stepH)*stepH+stepH*smooth(.18,.82,(raw%stepH)/stepH);
 const gulX=-12+24*Math.sin(z*.005);
 const gully=1-.48*Math.exp(-((x-gulX)*(x-gulX))/(2600+into*5.5));
 const ribs=9*(fbm(x*.011,z*.008,8302,3)-.5)*smooth(20,120,into);
 return (mix(raw,st,.62)+ribs)*gully;
}

function ghLand(x,z){
 const n=fbm(x*.0019-1.2,z*.0019+3.1,8303,3)-.5,n2=fbm(x*.009,z*.009,8304,2)-.5;
 let h=1.0+4.8*n+.6*n2-z*.006+ghWallScarp(x,z);
 for(let i=0;i<GH_POOLS.length;i++){
  const p=GH_POOLS[i],d=Math.hypot(x-p.x,z-p.z);
  if(d<p.r+12){
   const apron=smooth(p.r+12,p.r+2,d);
   h=Math.max(h,mix(h,p.y+.32,apron));
   if(d<p.r+1.6)h=Math.min(h,p.y-.85+.72*smooth(p.r-2.5,p.r+1.5,d));
  }
 }
 return h;
}

function ghMeadow(x,z){
 const g=GEYSER.at(x,z);
 if(g.spring>0||g.sinter>.15||g.film>.1||g.acid>.1||g.mud>.05||g.dead>.2)return 0;
 if(ghWallScarp(x,z)>14)return 0;
 for(let i=0;i<GH_POOLS.length;i++){const p=GH_POOLS[i];if(Math.hypot(x-p.x,z-p.z)<p.r+10)return 0;}
 const t=Math.max(g.T,typeof GH_HEAT==='function'?GH_HEAT(x,z):STATION_SITE.amb);
 if(t>11)return 0;
 return FIELD.slope(x,z)>.52?0:smooth(11,7.5,t);
}

const STATION_SITE={
 region:'Godshearth: the north ring-fault tibasalt & Pele\'s-Amber headwall (station 3, ideal type)',
 fieldName:'The ring-fault slump bench thermal apron',px:[848,1375],
 sky:{px:576,py:1045,pressure:0.96,humidity:.40,clouds:.22},amb:4.0,seed:83,wind:[.2,.85],
 haze:0xcad2dc,fog:.000068,cold:.42,wet:.38,climate:{cold:true},skyGround:0x34322c,uplandH:55,
 field:{x:40,z:110,r:290,e:.78},
 land:ghLand,
 waterH:(x,z)=>{for(let i=0;i<GH_POOLS.length;i++){const p=GH_POOLS[i];if(Math.hypot(x-p.x,z-p.z)<=p.r)return p.y;}return -1e9;},
 sink:(x,z)=>z>1280||Math.abs(x)>1280,
 far:{label:'The Godthrone\'s 7.6 km north ring-fault scarp above and the steaming caldera basin below',haze:[180,188,198],
  h:(x,z)=>{const r=Math.max(Math.abs(x),Math.abs(z)),k=smooth(3200,6800,r);return mix(ghLand(x,z),GH_MH(x,z),k);},
  color:(x,z,y)=>{const L=a=>a.map(v=>Math.pow(v/255,2.2)),m=(a,b,t)=>a.map((v,i)=>v+(b[i]-v)*t),n=clamp(fbm(x*.003,z*.003,8305,2),0,1);
   let c=m(L([94,96,56]),L([112,102,68]),n);c=m(c,L([42,38,40]),smooth(80,450,y));
   c=m(c,L([208,104,34]),.45*smooth(120,900,y)*smooth(.65,.92,Math.abs(Math.sin(y/65))));
   return m(c,L([236,242,248]),smooth(1750,2350,y)*(.75+.25*n));}},
 thermal:()=>FIELD_SPEC({seed:83,r:280,e:.78,amb:4.0,
  geysers:{n:4,H:[12,32],period:[2400,18000],dur:[100,780],kinds:['cone','fountain','cone'],names:['The bench cone geyser','The headwall fountain']},spouters:3,
  springs:{n:10,r:[3.0,8.5],temp:[.48,1],big:24,minerals:['iron','sinter','sulfur','sinter'],names:['The jade-iron bench spring']},
  acid:{n:1,r:62,mud:5,fumaroles:9},fumaroles:{n:5},runLen:420}),
 passes:[],floor:false,
 flora:{yareta:{cell:7.5,R:1200,accept:(x,z)=>ghMeadow(x,z)*.28}},
 take:{build:'godshearth',hour:15.6,guards:false,title:'Krator biome — Godshearth: the north ring-fault headwall (station 3)',
  types:{'hearths/field':'pass','field/flora':'pass','godshearth/turf':'pass','godshearth/climax':'pass'},
  exportProfile:['registry','items','buckets','materials','textures','terrain','stage','atmos','water'],
  hint:"Godshearth, station 3 (4,120 m slump bench, 0.96 atm, Dwb +4 °C): the northern ring-fault collapse scarp rising toward the Godthrone's 7.6 km ice cap. Stepped black titanium-basalt flows interleaved with blazing Pele's-Amber orange volcanic glass-bead horizons, a glacial meltwater waterfall plunging into steaming cliff-foot jade-iron travertine pools, Boil Cups, and hardy 5-stage Climax Hearths along the ring-fault fissure.",
  plant:it=>GHTURF.plantOfItem(it)||(typeof HEARTH!=='undefined'?HEARTH.plantOfItem(it):null),
  views:()=>({
   'Pele\'s-Amber headwall & steaming plunge pools':[145,terrainH(145,75)+22,75,-20,52,-310],
   'Ring-fault climax hearths below the scarp':[-185,terrainH(-185,-55)+16,-55,40,34,-240],
   'Cliff-foot waterfall & jade-iron pools':[68,terrainH(68,-75)+14,-75,-12,12,-215],
   'Slump-bench geyser field looking south':[-90,terrainH(-90,-140)+28,-140,40,2,140],
   'Frost-trunker herd below the headwall':(function(){const p=(window._fauna&&window._fauna.bySpeciesPos&&window._fauna.bySpeciesPos['frost-trunker'])||[-80,terrainH(-80,40),40];return[p[0]+14,terrainH(p[0]+14,p[2]+12)+4.5,p[2]+12,p[0],p[1]+1.2,p[2]];})(),
   'From above':[780,680,760,0,40,-160]
  }),
  erupt:{'Pele\'s-Amber headwall & steaming plunge pools':'g0','Slump-bench geyser field looking south':'g0'},
  checks:(add,P)=>{const F=window._field||{trees:[],counts:{}};
   add('ring-fault climax hearths across all 5 stages with boil cups, shade caps & brimstone lilies',GHC.climax(window._climax));
   add('endemic & caldera fauna across all 7 species in strict thermal niches + KHAZ hunter territories',GHC.fauna());
   add('hearth trees strictly on 25-60 degC ring-fault ground',GHC.trees(F.trees));
   add('the ring-fault headwall rises > 220 m above the slump bench on the northern scarp',GHC.scarp());
   add('cliff-foot meltwater waterfall & 3 stepped mixing pools drawn',{ok:!!(window._water&&window._water.pools===3),detail:'3 cliff-foot mixing pools + headwall waterfall'});
   add('the caldera\'s outer walls rise > 5.5 km from the model',GHC.walls());},
  negatives:(add)=>{
   add('missing sapling stage',GHC.climax({stages:{seedling:3,sapling:0,juvenile:3,mature:3,veteran:3},siphonOrgans:2,boilCups:5,shadeCaps:4,brimstoneLilies:5,bobbySocks:5}));
   add('cinder-crawler on frozen scree',GHC.fauna({animals:[{key:'cinder-crawler',nicheTemp:4}],byKey:{'fin-mouse':2,'fin-owl':2,'hearth-stalker':1,'sinter-strider':2,'frost-trunker':4,'cinder-crawler':2,'cavern-leaper':2},hunters:1,missing:[]}));
   add('a hearth tree on frozen scree',GHC.trees([{x:0,z:-600,heat:2}]));
   add('flat northern scarp',GHC.scarp(12));
   add('flat walls',GHC.walls({tris:5000,top:[0,1,2,3].map(()=>({abs:4200,km:20,deg:.1}))}));}}
};

const GH_TURF=new THREE.Color(.36,.40,.22),GH_TURF2=new THREE.Color(.48,.44,.26),GH_TIBAS=new THREE.Color(.11,.105,.12),GH_AMBER=new THREE.Color(.82,.36,.09),GH_PALAG=new THREE.Color(.64,.44,.16),GH_SNOW=new THREE.Color(.88,.91,.95),GH_COAL=new THREE.Color(.08,.075,.08),GH_SULFUR=new THREE.Color(.86,.74,.16);
const STATION_GROUND={
 patches:[{name:'The ring-fault slump bench & cliff-foot pools',x0:-560,z0:-420,x1:560,z1:480,cs:2,tol:.04,fine:true}],
 paint:(x,z,y,g,c,GA,slope)=>{
  const scarpH=ghWallScarp(x,z),onWall=smooth(6,28,scarpH);
  let prFilm=0,prHeat=0,prDx=GA.dx,prDz=GA.dz;
  const SP=LAYOUT.springs||[];
  for(let i=0;i<SP.length;i++){
   const sp=SP[i],dx=x-sp.x,dz=z-sp.z,dist=Math.hypot(dx,dz),reach=sp.r*1.8+18;
   if(dist>sp.r*.92&&dist<sp.r+reach){
    const ang=Math.atan2(dz,dx),tend=.55+.45*Math.sin(ang*7+i*1.9)*.6+.45*fbm(x*.035+i,z*.035-i,8314,2);
    const u=(dist-sp.r)/(reach*Math.max(.35,tend));
    if(u<1){const w=(1-smooth(.35,1,u))*smooth(0,.08,u);if(w>prFilm){prFilm=w;prHeat=clamp((sp.temp==null?.8:sp.temp)*(.56-.48*u),.04,.54);prDx=dx/(dist||1)*.5+.5;prDz=dz/(dist||1)*.5+.5;}}
   }
  }
  const rock=Math.max(smooth(.36,.68,slope),onWall),t=typeof GH_HEAT==='function'?GH_HEAT(x,z):STATION_SITE.amb;
  const warm=smooth(13,28,t)*(1-onWall*.7),sulf=smooth(56,82,t)*(1-g.spring);
  let ter=0;for(let i=0;i<GH_POOLS.length;i++){const p=GH_POOLS[i];ter=Math.max(ter,smooth(p.r+14,p.r+1,Math.hypot(x-p.x,z-p.z)));}
  const turf=clamp((1-rock)*(1-ter)*(1-g.sinter)*(1-g.acid)*(1-g.mud)*(1-g.spring)*(1-warm),0,1);
  const sw=clamp(fbm(x*.006,z*.006,8309,2)*1.3-.15,0,1);
  c.lerp(GH_TURF.clone().lerp(GH_TURF2,sw),turf*.82);
  if(rock>.02){
   /* Stratified black tibasalt flows interleaved with blazing Pele's-Amber orange glass-bead horizons & ochre palagonite */
   const warp=5.5*fbm(x*.007,z*.007,8311,2);
   const yh=y+warp,b1=smooth(.70,.93,Math.abs(Math.sin(yh*.19))),b2=smooth(.76,.96,Math.abs(Math.sin(yh*.43+1.2)));
   const wallC=GH_TIBAS.clone().lerp(GH_PALAG,b2*.58).lerp(GH_AMBER,b1*.88);
   const snowCap=smooth(195,265,scarpH)*(1-smooth(.48,.78,slope));
   wallC.lerp(GH_SNOW,snowCap*.82);
   c.lerp(wallC,rock*.94);
  }
  c.lerp(GH_COAL,warm*(1-g.spring)*.84);
  c.lerp(GH_SULFUR,sulf*.74);
  if(prFilm>GA.film){GA.film=prFilm;GA.heat=Math.max(GA.heat,prHeat);GA.dx=prDx;GA.dz=prDz;}
  GA.terr=Math.max(GA.terr||0,ter*.94);GA.sinter=Math.max(GA.sinter||0,ter*.55);
  GA.rock=Math.max(GA.rock||0,rock*(1-onWall*.55));GA.sand=Math.max(GA.sand||0,onWall*.75);GA.vent=Math.max(GA.vent||0,sulf*.85);
  GA.r=c.r;GA.g=c.g;GA.b=c.b;GA.grass=Math.max(GA.grass||0,turf);
 },
 layers:[['litter','0.42'],['grass','grass*0.92','mix(vec3(1.0),base*3.1,0.38)','turf'],
  ['moss','grass*smoothstep(0.03,0.09,heat)*(1.0-smoothstep(0.2,0.32,heat))*0.85'],['rock','rock','mix(vec3(1.0),base*3.4,0.75)'],['sand','sand','base*5.2','amber strata'],
  ['sinter','dead*0.75','vec3(0.86,0.84,0.80)','dead sinter'],['sinter','sin_','mix(vec3(0.84,0.82,0.78),vec3(1.04,1.01,0.96),_sk)'],
  ['clay','acid*0.9','mix(vec3(1.0),base*1.45,0.62)'],['mud','mud*0.95']],
 mats:'vec3 c=vec3(0.54,0.18,0.07);c=mix(c,vec3(0.92,0.38,0.07),smoothstep(0.08,0.19,h));c=mix(c,vec3(0.98,0.64,0.09),smoothstep(0.22,0.34,h));c=mix(c,vec3(0.95,0.84,0.18),smoothstep(0.37,0.46,h));c=mix(c,vec3(0.26,0.82,0.52),smoothstep(0.48,0.54,h));c=mix(c,vec3(0.18,0.80,0.86),smoothstep(0.54,0.59,h));return pow(c,vec3(2.2));'
};
