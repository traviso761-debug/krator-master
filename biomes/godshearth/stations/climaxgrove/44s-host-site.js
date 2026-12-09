// ================================================================= HOST — GODSHEARTH, STATION 2, THE CLIMAX GROVE (`climaxgrove`; PLAN.md section 7)
// Site 5.1 px 836,1388 (3,740 m, 1.00 atm, mean +6.5 degC): where intersecting ring-fracture solfatara fissures merge thermal discs into a continuous
// Climax Cathedral Hearth Forest (10-22 m Caldera Dress & Multi-Pipe Cathedral Organ-Hearths), flanked by vitreous flow-banded `obsidian-pancake` coulee
// ridges, boiling sapphire solfatara cauldrons ringed by Boil Cups, and a dormant geyserite sinter cone encircled by opalized Bobby-Sock ghost-hearth walk rings.
const GH_DATUM=3740;
const GH_VENT=(kind,near)=>{const L=GH_MODEL.vents.filter(v=>v.kind===kind).sort((a,b)=>Math.hypot(a.x-near[0],a.z-near[1])-Math.hypot(b.x-near[0],b.z-near[1]));
 if(!L.length)throw new Error('Godshearth climaxgrove: no '+kind+' vent on the model near '+near);return L[0];};
const GH_LINE_V=GH_VENT('fumarole',[0,0]);
const GH_VLINE_CLIP=[[-780,-780],[0,0],[820,820]];
const GH_MH=(x,z)=>{const M=GH_MODEL,n=2*M.R+1,u=clamp(x/M.cell+M.R,0,n-1.001),v=clamp(z/M.cell+M.R,0,n-1.001),i=Math.floor(u),j=Math.floor(v),fu=u-i,fv=v-j,h=M.h;
 return (h[j*n+i]*(1-fu)*(1-fv)+h[j*n+i+1]*fu*(1-fv)+h[(j+1)*n+i]*(1-fu)*fv+h[(j+1)*n+i+1]*fu*fv)-(GH_DATUM-M.datum);};
const GH_MWET=(x,z)=>{const M=GH_MODEL,n=2*M.R+1,i=Math.round(clamp(x/M.cell+M.R,0,n-1)),j=Math.round(clamp(z/M.cell+M.R,0,n-1));return M.wet[j*n+i]===1;};
const GH_DORMANT={x:-310,z:250,r:46,h:8.5,name:'A dormant geyserite sinter cone in concentric rings of opalized bobby-sock ghost stalks'};

function ghLand(x,z){
 const n=fbm(x*.0018+2.1,z*.0018-1.4,8202,3)-.5,n2=fbm(x*.009,z*.009,8203,2)-.5;
 // Broad thermal trough along the NW-SE fault diagonal, flanked by stepped obsidian-pancake coulee lobes SW and NE
 const diag=Math.abs(x-z)*0.7071;
 const couleeW=smooth(240,760,diag)*(26+18*fbm(x*.0034,z*.0034,8205,3));
 const stepC=Math.floor(couleeW*.38)/.38;
 const coneD=Math.hypot(x-GH_DORMANT.x,z-GH_DORMANT.z);
 const cone=GH_DORMANT.h*Math.exp(-(coneD*coneD)/(GH_DORMANT.r*GH_DORMANT.r*1.1))-1.8*Math.exp(-(coneD*coneD)/120);
 return 1.2+5.5*n+.65*n2+couleeW*.72+stepC*.28+Math.max(0,cone);
}

function ghMeadow(x,z){
 const g=GEYSER.at(x,z);
 if(g.spring>0||g.sinter>.15||g.film>.1||g.acid>.1||g.mud>.05||g.dead>.2)return 0;
 if(Math.hypot(x-GH_DORMANT.x,z-GH_DORMANT.z)<36)return 0;
 const t=Math.max(g.T,typeof GH_HEAT==='function'?GH_HEAT(x,z):STATION_SITE.amb);
 if(t>12)return 0;
 return FIELD.slope(x,z)>.55?0:smooth(12,9,t);
}

const STATION_SITE={
 region:'Godshearth: the climax hearth forest & obsidian coulee (station 2, ideal type)',
 fieldName:'The climax grove solfatara cauldrons',px:[836,1388],
 sky:{px:564,py:1058,pressure:1.00,humidity:.44,clouds:.25},amb:6.5,seed:82,wind:[-.7,.35],
 haze:0xd4c8c0,fog:.000075,cold:.28,wet:.42,climate:{cold:true},skyGround:0x36342a,uplandH:45,
 field:{x:-230,z:-160,r:195,e:.82},
 land:ghLand,
 waterH:(x,z)=>-1e9,
 sink:(x,z)=>Math.abs(x)>1280||Math.abs(z)>1280,
 far:{label:'The upper caldera floor and obsidian coulees; the 3.6 km west ring-fault headwall beyond',haze:[184,178,176],
  h:(x,z)=>{const r=Math.max(Math.abs(x),Math.abs(z)),k=smooth(3200,6800,r);return mix(ghLand(x,z),GH_MH(x,z),k);},
  color:(x,z,y)=>{const L=a=>a.map(v=>Math.pow(v/255,2.2)),m=(a,b,t)=>a.map((v,i)=>v+(b[i]-v)*t),n=clamp(fbm(x*.003,z*.003,8204,2),0,1);
   let c=m(L([98,100,58]),L([118,110,68]),n);c=m(c,L([54,50,52]),smooth(180,750,y));c=m(c,L([36,34,38]),smooth(750,1500,y));
   return m(c,L([234,240,246]),smooth(2350,2900,y)*(.75+.25*n));}},
 thermal:()=>FIELD_SPEC({seed:82,r:190,e:.82,amb:6.5,
  geysers:{n:4,H:[14,36],period:[2400,18000],dur:[120,840],kinds:['cone','fountain','cone'],names:['The grove chimney geyser','The cauldron fountain']},spouters:4,
  springs:{n:12,r:[3.5,10.5],temp:[.52,1],big:26,minerals:['sulfur','sinter','iron','sinter'],names:['The boiling solfatara cauldron']},
  acid:{n:2,r:62,mud:8,fumaroles:12},fumaroles:{n:5},runLen:340}),
 passes:[],floor:false,
 flora:{yareta:{cell:9.5,R:1250,accept:(x,z)=>ghMeadow(x,z)*.18}},
 take:{build:'godshearth',hour:19.25,guards:false,title:'Krator biome — Godshearth: the climax hearth forest & obsidian coulee (station 2)',
  types:{'hearths/field':'pass','field/flora':'pass','godshearth/turf':'pass','godshearth/climax':'pass'},
  exportProfile:['registry','items','buckets','materials','textures','terrain','stage','atmos','water'],
  hint:"Godshearth, station 2 (3,740 m, 1.00 atm): where intersecting ring-fracture solfatara fissures merge thermal discs into a continuous Climax Cathedral Hearth Forest (10-22 m 5-stage Caldera Hearths and Multi-Pipe Cathedral Organ-Hearths), framed by vitreous obsidian-pancake coulee ridges, boiling sapphire cauldrons ringed by Boil Cups, and a dormant sinter cone in concentric rings of opalized Bobby-Sock ghost stalks.",
  plant:it=>GHTURF.plantOfItem(it)||(typeof HEARTH!=='undefined'?HEARTH.plantOfItem(it):null),
  views:()=>{const s=biggest(LAYOUT.springs,'r'),T=(window._climax&&window._climax.trees)||[];
   const org=T.filter(t=>t.H>16).sort((a,b)=>Math.hypot(a.x-110,a.z-110)-Math.hypot(b.x-110,b.z-110))[0]||{x:110,y:terrainH(110,110),z:110,H:18};
   return{
    'The climax cathedral hearth forest':[48,terrainH(48,24)+14,24,225,terrainH(225,195)+11,195],
    'A cathedral organ-hearth elder':[org.x+16,org.y+3.4,org.z+13,org.x,org.y+org.H*.68,org.z],
    'The boiling solfatara cauldron':[s.x+s.r+38,s.level+34,s.z+s.r+34,s.x,s.level+2,s.z],
    'Dormant cone & opalized bobby-sock rings':[GH_DORMANT.x+118,terrainH(GH_DORMANT.x+118,GH_DORMANT.z-88)+18,GH_DORMANT.z-88,GH_DORMANT.x,terrainH(GH_DORMANT.x,GH_DORMANT.z)+4,GH_DORMANT.z],
    'Obsidian-pancake coulee & west headwall':[240,terrainH(240,180)+24,180,-900,180,-380],
    'Endemic fauna: hearth-stalker & frost-trunkers':(function(){const p=(window._fauna&&window._fauna.bySpeciesPos&&window._fauna.bySpeciesPos['hearth-stalker'])||[org.x+14,org.y,org.z+12];return[p[0]+8.5,terrainH(p[0]+8.5,p[2]+7.5)+3.2,p[2]+7.5,p[0],p[1]+.8,p[2]];})(),
    'From above':[920,760,960,0,10,0]
   };},
  erupt:{'The climax cathedral hearth forest':'g0','The boiling solfatara cauldron':'g1'},
  checks:(add,P)=>{const F=window._field||{trees:[],counts:{}};
   add('the merged climax grove placed across all 5 hearth stages with cathedral organ-hearths, boil cups, shade caps & bobby-sock rings',GHC.climax(window._climax));
   add('endemic & caldera fauna across all 7 species in strict thermal niches + KHAZ hunter territories',GHC.fauna());
   add('hearth trees strictly on 25-60 degC thermal ground (KTHERM)',GHC.trees(F.trees));
   add('the ember mat strictly on 60-95 degC fissure aprons',GHC.ember(P));
   add('the scale model\'s station-2 grove vent line drives the KTHERM field',GHC.vents());
   add('the 3.6 km ring-fault caldera walls stand over 5.5 km in >= 3 quarters',GHC.walls());},
  negatives:(add)=>{
   add('missing veteran organ-hearths',GHC.climax({stages:{seedling:4,sapling:4,juvenile:4,mature:4,veteran:0},siphonOrgans:0,boilCups:5,shadeCaps:5,brimstoneLilies:5,bobbySocks:5}));
   add('missing fin-owl thermal glider',GHC.fauna({animals:[{key:'fin-mouse',nicheTemp:36}],byKey:{'fin-mouse':2,'fin-owl':0,'hearth-stalker':1,'sinter-strider':2,'frost-trunker':4,'cinder-crawler':2,'cavern-leaper':2},hunters:1,missing:[]}));
   add('a hearth tree on cold meadow',GHC.trees([{x:-900,z:900,heat:6.5}]));
   add('an ember mat on cold ground',GHC.ember([[-900,0,900,'biome:hember']]));
   add('missing model vent record',GHC.vents([]));
   add('flat walls',GHC.walls({tris:5000,top:[0,1,2,3].map(()=>({abs:3800,km:20,deg:.1}))}));}}
};

const GH_TURF=new THREE.Color(.37,.42,.22),GH_TURF2=new THREE.Color(.49,.45,.25),GH_COAL=new THREE.Color(.075,.072,.078),GH_SULFUR=new THREE.Color(.88,.74,.16),GH_OBSID=new THREE.Color(.10,.095,.115);
const STATION_GROUND={
 patches:[{name:'The climax grove & solfatara cauldrons',x0:-560,z0:-560,x1:560,z1:560,cs:2,tol:.04,fine:true}],
 paint:(x,z,y,g,c,GA,slope)=>{
  const diag=Math.abs(x-z)*0.7071,coneD=Math.hypot(x-GH_DORMANT.x,z-GH_DORMANT.z);
  let prFilm=0,prHeat=0,prDx=GA.dx,prDz=GA.dz;
  const SP=LAYOUT.springs||[];
  for(let i=0;i<SP.length;i++){
   const sp=SP[i],dx=x-sp.x,dz=z-sp.z,dist=Math.hypot(dx,dz),reach=sp.r*1.8+18;
   if(dist>sp.r*.92&&dist<sp.r+reach){
    const ang=Math.atan2(dz,dx),tend=.55+.45*Math.sin(ang*7+i*1.9)*.6+.45*fbm(x*.035+i,z*.035-i,8214,2);
    const u=(dist-sp.r)/(reach*Math.max(.35,tend));
    if(u<1){const w=(1-smooth(.35,1,u))*smooth(0,.08,u);if(w>prFilm){prFilm=w;prHeat=clamp((sp.temp==null?.8:sp.temp)*(.56-.48*u),.04,.54);prDx=dx/(dist||1)*.5+.5;prDz=dz/(dist||1)*.5+.5;}}
   }
  }
  const deadCone=smooth(68,18,coneD),obsid=Math.max(smooth(.38,.70,slope),smooth(320,620,diag)*.78);
  const t=typeof GH_HEAT==='function'?GH_HEAT(x,z):STATION_SITE.amb,warm=smooth(14,28,t),sulf=smooth(58,84,t)*(1-g.spring);
  const turf=clamp((1-obsid)*(1-deadCone)*(1-g.sinter)*(1-g.acid)*(1-g.mud)*(1-g.spring)*(1-warm),0,1);
  const sw=clamp(fbm(x*.006,z*.006,8209,2)*1.3-.15,0,1);
  c.lerp(GH_TURF.clone().lerp(GH_TURF2,sw),turf*.82);
  c.lerp(GH_OBSID,obsid*.88);
  c.lerp(GH_COAL,warm*(1-g.spring)*.86);
  c.lerp(GH_SULFUR,sulf*.76);
  if(prFilm>GA.film){GA.film=prFilm;GA.heat=Math.max(GA.heat,prHeat);GA.dx=prDx;GA.dz=prDz;}
  GA.dead=Math.max(GA.dead||0,deadCone*.85);GA.sinter=Math.max(GA.sinter||0,deadCone*.65);
  GA.rock=Math.max(GA.rock||0,obsid);GA.vent=Math.max(GA.vent||0,sulf*.88);
  GA.r=c.r;GA.g=c.g;GA.b=c.b;GA.grass=Math.max(GA.grass||0,turf);
 },
 layers:[['litter','0.45'],['grass','grass*0.92','mix(vec3(1.0),base*3.1,0.38)','turf'],
  ['moss','grass*smoothstep(0.03,0.09,heat)*(1.0-smoothstep(0.2,0.32,heat))*0.85'],['rock','rock'],['sand','sand','mix(vec3(1.0),base*3.0,0.6)','bead sand'],
  ['sinter','dead*0.8','vec3(0.88,0.86,0.82)','dead sinter'],['sinter','sin_','mix(vec3(0.84,0.82,0.78),vec3(1.04,1.01,0.96),_sk)'],
  ['clay','acid*0.9','mix(vec3(1.0),base*1.45,0.62)'],['mud','mud*0.95']],
 mats:'vec3 c=vec3(0.54,0.18,0.07);c=mix(c,vec3(0.92,0.38,0.07),smoothstep(0.08,0.19,h));c=mix(c,vec3(0.98,0.64,0.09),smoothstep(0.22,0.34,h));c=mix(c,vec3(0.95,0.84,0.18),smoothstep(0.37,0.46,h));c=mix(c,vec3(0.26,0.82,0.52),smoothstep(0.48,0.54,h));c=mix(c,vec3(0.18,0.80,0.86),smoothstep(0.54,0.59,h));return pow(c,vec3(2.2));'
};
