// ================================================================= HOST — GODSHEARTH, STATION 1, THE HOT LAKE (`prismbasin`; PLAN.md section 7, 2026-11-09)
// A geyser field on Godshearth's floor (the geyser kit's field stage, read in place: STATION_SITE is its contract, stations/field/45-host-stage.js), with
// the Hearths on KTHERM's heat (47b, 87) and the hot lake (89w).
// THE SITE ON SCALE MODEL 5.1 (PLAN.md sections 1 and 3, read 2026-11-09): the caldera floor on the hot lake's east shore. The plan's pin is 844,1394
// (3,645 m), with the lake "from about 4 km west"; this page's middle is moved 4 km west onto the shore, 842,1394 (old canvas 570,1064), so the lake fills
// the west of the page. The lake: level 3,642 m, bed 3,636 m, 18 cells (~72 km2), centre 839,1394, class WH; the floor round it 3,645-3,740 m, flat
// (median slope 0.8 deg), 1.01 atm. The walls stand 40-90 km off (west 7.9 km high, north 7.6 km, the east rim 5.9 km): out of the far field's 14 km.
// THE AIR: the owner's climate (2026-11-09; PLAN.md section 3), not the model's forced Cfb: the floor's mean +7 degC (warm month +15, cold -2), 16-18 degC
// between day and night, nights to -10 degC in the cold month; 750-925 mm, most of it in summer afternoon storms, so the nights are clear. Cwb (Lhasa's).
// The model holds it since scale model 5.1 edit 1 (f1d1501cf, tools/scale-model/edit_511.py: the floor 7.0 degC, 15/-2, days 24, nights -10).
// THE PAGE (x east, z south, y up in metres over the LAKE'S LEVEL, 3,642 m; TERR.R 1400, the field stage's):
//   THE LAKE      west of a wandering shore at x ~ -350, shelving to 9 m in 500 m; past the square the far field carries it 10 km west, flat and painted
//   THE FIELD     the lake's sinter shore: a geyser field in an ellipse just inland (geysers, a great prismatic spring, hot pools, an acid field, the
//                 fumaroles; the kit's sinter, run-off and mats), on the frost-hardy turf of the floor
//   THE GROVE     a vent line running north-east across the floor 500 m inland (KTHERM, 47b): the hearth trees on its 25-60 degC ground, merging into a
//                 grove along it, the ember mat on its hottest ground, coal moss, stokers at the edge, tallow on the stalks (87)
//   THE DEAD      a dead spring south-east, its vent gone cold: rings of dead stalks standing where the heat was (the plan's ghost rings)
//   THE TERRACES  south of the field, a spring's sinter mound with eight rimstone pools stepping down 6 m to the lake (WATER.terraces, 89w; the
//                 plan's "terraces stepping down to the lake", Mammoth's and Pamukkale's travertine on Earth)
//   THE MEADOW    the floor's frost turf between (75b, on the ground's turf paint) and hard cushions on it (the geyser field stage's FIELDFLORA: yareta),
//                 off the warm ground, the sinter, the run-off and the beach
const GH_LAKE={level:0,abs:3642,name:'The hot lake (Godshearth; its name is the owner\'s: PLAN.md section 9)'};
// the shore: x of the waterline at z, wandering 90 m on a long wave and 40 m on core/rand's noise
const shoreX=z=>-350+90*Math.sin(z*.0021+1.1)+40*(fbm(3.1,z*.0017,8101,2)-.5);
// the lake's west shore, past the square (the lake is ~10 km across on the model)
const westX=z=>-10400+600*Math.sin(z*.0004+.3);
// THE MODEL'S VENTS (scale model 5.1 edit 2, tools/scale-model/edit_512.py; read at build time into GH_MODEL, 44r): the grove's vent line, the shore's
// geyser field and the lake's vents are records on the model, in the page's metres here; a missing one is an error, not a guess
const GH_VENT=(kind,near)=>{const L=GH_MODEL.vents.filter(v=>v.kind===kind).sort((a,b)=>Math.hypot(a.x-near[0],a.z-near[1])-Math.hypot(b.x-near[0],b.z-near[1]));
 if(!L.length)throw new Error('Godshearth: no '+kind+' vent on the model near '+near);return L[0];};
const GH_LINE_V=GH_VENT('fumarole',[600,-400]),GH_FIELD_V=GH_VENT('geyser',[0,0]),GH_SHORE_V=GH_VENT('spring',[-700,-400]),
 GH_BED_V=GH_MODEL.vents.find(v=>v.kind==='spring'&&v!==GH_SHORE_V)||null;
// the model's heights round the site (2 km cells, metres over the lake's level) and its water, bilinear and nearest
const GH_MH=(x,z)=>{const M=GH_MODEL,n=2*M.R+1,u=clamp(x/M.cell+M.R,0,n-1.001),v=clamp(z/M.cell+M.R,0,n-1.001),i=Math.floor(u),j=Math.floor(v),fu=u-i,fv=v-j,h=M.h;
 return h[j*n+i]*(1-fu)*(1-fv)+h[j*n+i+1]*fu*(1-fv)+h[(j+1)*n+i]*(1-fu)*fv+h[(j+1)*n+i+1]*fu*fv;};
const GH_MWET=(x,z)=>{const M=GH_MODEL,n=2*M.R+1,i=Math.round(clamp(x/M.cell+M.R,0,n-1)),j=Math.round(clamp(z/M.cell+M.R,0,n-1));return M.wet[j*n+i]===1;};
// the vent line the hearth grove follows (47b: the model's), and the dead spring's cold vent
const GH_VLINE=GH_LINE_V.pts,GH_DEAD={x:640,z:640,name:'A dead spring (its vent gone cold; rings of dead stalks where the heat was)'};
// the meadow's ground (75: FIELDFLORA's accept): 1 on the cool floor, 0 on ground over 12 degC (KTHERM's discs, the geyser kit's warm ground), the
// sinter, the run-off's film, the acid ground, the springs, the beach and the steep
function ghMeadow(x,z){const g=GEYSER.at(x,z);if(g.spring>0||g.sinter>.15||g.film>.1||g.acid>.1||g.mud>.05||g.dead>.2)return 0;if(x<shoreX(z)+40)return 0;{const q=GH_TER.at(x,z);if(q.s>-65&&q.s<GH_TER.L+36&&Math.abs(q.a)<GH_TER.w/2+46)return 0;}
 const t=Math.max(g.T,typeof GH_HEAT==='function'?GH_HEAT(x,z):STATION_SITE.amb);if(t>12)return 0;return FIELD.slope(x,z)>.6?0:smooth(12,9,t);}
// THE TERRACES: Mammoth / Pamukkale-style multi-lobed crescentic travertine / silica-sinter rimstone basins (gours) stepping down
// from the spring (A) to the lake shore (B): 8 primary meandering scalloped fan-basins at `levels` plus 10 staggered lateral
// flanking gour lobes, each surrounded by a submerged sinter shelf (so 2 m terrain triangles never notch the curved water rims)
// and a raised cream-ochre rimstone dam lip; `GHC.terr()`'s centerline beds and left-rim crests stay exact.
const GH_TER=(function(){const A=[-60,540],z1=575,B=[shoreX(z1)-4,z1],dx=B[0]-A[0],dz=B[1]-A[1],L=Math.hypot(dx,dz),ux=dx/L,uz=dz/L;
 const levels=[6.4,5.6,4.8,4.0,3.2,2.4,1.6,.9],n=levels.length,riser=2.2,w=22,tl=(L-(n-1)*riser)/n;
 const at=(x,z)=>{const rx=x-A[0],rz=z-A[1];return{s:rx*ux+rz*uz,a:-rx*uz+rz*ux};};
 const toXZ=(s,a)=>[A[0]+ux*s-uz*a,A[1]+uz*s+ux*a];
 const lv=s=>{const k=Math.max(0,Math.min(L,s)),i=Math.min(n-1,Math.floor(k/(tl+riser))),o=k-i*(tl+riser);
  return o<=tl||i===n-1?{y:levels[i],tread:true,i}:{y:mix(levels[i],levels[i+1],(o-tl)/riser),tread:false,i};};
 const acM=[-.6,2.4,-1.1,2.9,-1.2,2.2,-.8,1.9],wLM=[6.6,8.8,6.2,9.2,6.1,8.6,6.4,8.4],wRM=[11.5,9.8,13.4,10.6,14.2,11.2,13.0,10.4];
 const raw=[];
 for(let i=0;i<n;i++){const sc=i*(tl+riser)+tl*.48;
  raw.push({id:i,main:true,sc,ac:acM[i],rsB:tl*.52,rsF:tl*.60,wL:wLM[i],wR:wRM[i],bow:2.6+(i%3)*.5,y:levels[i],ph:i*1.91+.4});}
 // Staggered lateral travertine gour lobes on right (+a) and outer-left (a < -16, clear of GHC.terr's a = -12.5 rim check)
 const sides=[[0.85,15.5,7.2,5.6,7.4,6.05],[1.65,-22.2,6.8,6.4,5.6,5.22],[2.15,17.8,8.0,6.2,8.2,5.15],
  [2.95,15.0,6.8,5.4,7.0,4.42],[3.55,-23.0,7.4,6.8,5.8,3.62],[4.20,18.4,8.2,6.4,8.4,3.55],
  [4.85,-22.4,6.8,6.2,5.6,2.78],[5.40,16.2,7.6,5.8,7.8,2.72],[6.15,17.0,7.2,5.6,7.4,1.95],[6.75,-21.8,6.4,6.0,5.2,1.22]];
 sides.forEach((S,k)=>{raw.push({id:n+k,main:false,sc:S[0]*(tl+riser)+tl*.5,ac:S[1],rsB:S[2]*.92,rsF:S[2]*1.08,wL:S[3],wR:S[4],bow:1.9,y:S[5],ph:k*2.37+1.1});});
 const rawRad=(b,ang)=>{const cs=Math.cos(ang),sn=Math.sin(ang),rs=cs>=0?b.rsF:b.rsB,ra=sn>=0?b.wR:b.wL;
  const base=1/Math.hypot(cs/rs,sn/ra);
  const bowK=1+.13*Math.max(0,cs)*(1-sn*sn*.65);
  const scal=1+.065*Math.sin(3*ang+b.ph)+.042*Math.cos(5*ang-b.ph*1.3)+.024*Math.sin(8*ang+b.ph*.7);
  return base*bowK*scal;};
 const insideRaw=(b,s,a)=>{const ds=s-b.sc-b.bow*.18,da=a-b.ac,r=Math.hypot(ds,da);if(r<1e-6)return -b.rsF;const ang=Math.atan2(da,ds);return r-rawRad(b,ang);};
 // Clip each basin's star radius cleanly outside strictly higher basins so lower pools crescent around upper rimstone dams!
 const NSEG=56;
 const basins=raw.map(b=>{const cx=b.sc+b.bow*.18,ca=b.ac,rad=new Float32Array(NSEG);
  for(let k=0;k<NSEG;k++){const ang=k/NSEG*TAU,cs=Math.cos(ang),sn=Math.sin(ang);let rMax=rawRad(b,ang);
   for(let j=0;j<raw.length;j++){const hi=raw[j];if(hi.y<=b.y+.02)continue;
    for(let stp=2.0;stp<=rMax;stp+=.6){if(insideRaw(hi,cx+cs*stp,ca+sn*stp)<1.25){rMax=Math.min(rMax,Math.max(1.8,stp-.35));break;}}}
   rad[k]=rMax;}
  // 3-tap circular smooth on rad[] so clipped crescents have smooth rounded shoulders
  const srad=new Float32Array(NSEG);
  for(let k=0;k<NSEG;k++)srad[k]=.25*rad[(k+NSEG-1)%NSEG]+.5*rad[k]+.25*rad[(k+1)%NSEG];
  const poly=[];for(let k=0;k<NSEG;k++){const ang=k/NSEG*TAU;poly.push(toXZ(cx+Math.cos(ang)*srad[k],ca+Math.sin(ang)*srad[k]));}
  return Object.assign({},b,{cx,ca,rad:srad,poly});});
 const radInterp=(b,ang)=>{let u=(ang/TAU)*NSEG;u-=Math.floor(u/NSEG)*NSEG;const i0=Math.floor(u)%NSEG,i1=(i0+1)%NSEG,f=u-Math.floor(u);return b.rad[i0]*(1-f)+b.rad[i1]*f;};
 const basinDist=(b,s,a)=>{const ds=s-b.cx,da=a-b.ca,r=Math.hypot(ds,da);if(r<1e-6)return -b.rad[0];return r-radInterp(b,Math.atan2(da,ds));};
 // Sorted highest-level first so upper rimstone dams take precedence over lower pools
 const sorted=basins.slice().sort((p,q)=>q.y-p.y);
 const poolAt=(s,a)=>{for(let i=0;i<sorted.length;i++){const b=sorted[i],d=basinDist(b,s,a);if(d<=0)return b;}return null;};
 return{A,B,L,ux,uz,toXZ,levels,riser,w,tl,at,lv,basins,sorted,basinDist,poolAt,name:'The terrace spring\'s rimstone pools (sinter, stepping down to the lake)'};})();
function ghTer(x,z,h){const q=GH_TER.at(x,z),aa=Math.abs(q.a);if(q.s<-72||q.s>GH_TER.L+44||aa>68)return h;
 const v=GH_TER.lv(q.s),end=smooth(-72,-8,q.s)*smooth(GH_TER.L+44,GH_TER.L+4,q.s);
 // Broad convex travertine apron dome beneath all basins
 const apronW=28,domeY=v.y+.24-Math.max(0,aa-11)*.085-Math.max(0,-q.s)*.055;
 let out=Math.max(h,mix(h,domeY,end*smooth(66,apronW,aa)));
 // Carve each scalloped basin bed + 2.3 m submerged anti-aliasing shelf + raised +0.34 m travertine rimstone dam lip!
 const S=GH_TER.sorted;
 for(let i=0;i<S.length;i++){const b=S[i];if(Math.abs(q.s-b.cx)>b.rsF+8||Math.abs(q.a-b.ca)>Math.max(b.wL,b.wR)+8)continue;
  const d=GH_TER.basinDist(b,q.s,q.a);
  if(d<2.35){
   const shelf=b.y-.65+.56*smooth(.2,2.30,d);
   return Math.min(out,shelf);
  }
  if(d<6.2){
   const lipW=smooth(2.35,3.25,d)*(1-smooth(4.3,6.2,d));
   out=Math.max(out,mix(out,b.y+.34,lipW*end));
  }}
 return out;}
function ghLand(x,z){return ghTer(x,z,ghLand0(x,z));}
function ghLand0(x,z){const d=x-shoreX(z),n=fbm(x*.0016+4,z*.0016-2,8102,3)-.5,n2=fbm(x*.008,z*.008,8103,2)-.5;
 if(d>=0){
  let h=.3+d*.0042+3*smooth(40,520,d)+6*n*smooth(80,600,d)+.5*n2*smooth(0,60,d)+.004*Math.max(0,Math.abs(z)-3000);
  /* Intracaldera resurgent obsidian-pancake coulee benches & fault ridges inland (east of x > 860, keeping shore cold-air pools & terraces untouched) */
  const domeNE=Math.exp(-((x-1080)*(x-1080)+(z+640)*(z+640))/190000);
  const domeSE=Math.exp(-((x-1040)*(x-1040)+(z-480)*(z-480))/175000);
  const rimBench=smooth(920,1360,x)*(18+14*fbm(x*.0032,z*.0032,8106,3));
  const stepF=Math.floor((domeNE*34+domeSE*26)*0.45)/0.45;
  h+=domeNE*30+domeSE*24+stepF*.16+rimBench;
  return h;
 }
 const w=x-westX(z);   /* the lake: shelving fast at the shore, then a flat bed at about 6-9 m; up again at its west shore */
 if(w>0)return .3+Math.max(-9.3,d*.02)+.6*n2*smooth(-40,0,d);
 return .3+Math.min(-w*.004,40)+.004*Math.max(0,Math.abs(z)-3000);}
const STATION_SITE={region:'Godshearth: the hot lake\'s sinter shore (station 1, ideal type)',fieldName:'The hot lake\'s sinter shore',px:[842,1394],
 sky:{px:570,py:1064,pressure:1.01,humidity:.45,clouds:.3},amb:7,seed:81,wind:[-.8,.3],   /* the night's katabatic drains toward the lake; by day the lake breeze */
 haze:0xc8d0d8,fog:.00007,   /* a clear high basin: the walls 40-100 km off show through (89y) */
 cold:.25,wet:.45,climate:{cold:true},skyGround:0x3a3a2e,uplandH:30,
 field:{x:GH_FIELD_V.x,z:GH_FIELD_V.z,r:430,e:.72},   /* the model's geyser field record (5.1 edit 2) */
 land:ghLand,
 waterH:(x,z)=>{const q=GH_TER.at(x,z);if(q.s>-25&&q.s<GH_TER.L+25&&Math.abs(q.a)<42){const bp=GH_TER.poolAt(q.s,q.a);if(bp)return bp.y;}   /* the scalloped rimstone pools */
  if(x>shoreX(z)+80)return -1e9;return ghLand(x,z)<GH_LAKE.level+.2?GH_LAKE.level:-1e9;},
 sink:(x,z)=>x<shoreX(z)+4,   /* the run-off ends in the lake */
 far:{label:'The caldera floor and the hot lake (Godshearth); the walls 40-90 km off, past the haze',haze:[176,184,192],
  /* the page's land near the square, the model's heights past ~5 km (2 km cells, bilinear); the lake flat where the model has water */
  h:(x,z)=>{const r=Math.max(Math.abs(x),Math.abs(z)),k=smooth(3500,7000,r),d=x-shoreX(z),w=x-westX(z),lake=k<.5?(d<-40&&w>0):GH_MWET(x,z);
   if(lake)return GH_LAKE.level-.25;return mix(ghLand(x,z),Math.max(GH_LAKE.level+.3,GH_MH(x,z)),k);},
  color:(x,z,y,q)=>{const L=a=>a.map(v=>Math.pow(v/255,2.2)),m=(a,b,t)=>a.map((v,i)=>v+(b[i]-v)*t),n=clamp(fbm(x*.003,z*.003,8104,2),0,1);
   if(y<GH_LAKE.level)return m(L([52,104,110]),L([70,126,128]),n);   /* the lake past the square: its colour, no surface */
   let c=m(L([96,92,60]),L([112,108,70]),n);c=m(c,L([82,76,64]),smooth(300,900,y));c=m(c,L([60,58,60]),smooth(900,1600,y));   /* turf, the benches' scree, tibasalt */
   return m(c,L([226,232,238]),smooth(2500,3000,y)*(.75+.25*n));}},   /* the ice over ~6.2 km (the plan's EF) */
 thermal:()=>FIELD_SPEC({seed:81,r:430,e:.72,amb:7,
  geysers:{n:6,H:[12,40],period:[2400,21600],dur:[110,900],kinds:['cone','fountain','cone'],names:['The shore geyser (a cone geyser)','The lake fountain (a fountain geyser)']},spouters:4,
  springs:{n:16,r:[3.0,9.0],temp:[.45,1],big:42,minerals:['sinter','sinter','iron','sulfur'],names:['The great prismatic spring on the lake\'s shore (TBD)']},
  acid:{n:1,r:82,mud:7,fumaroles:12},fumaroles:{n:5},runLen:590}),
 passes:[],floor:false,   /* none of the geyser kit's hot-country trees or floor: the floor is the high meadow's turf (75b); its life is the Hearths' (87) */
 /* the yareta cushions (the field stage's FIELDFLORA); the geyser kit's ichu is pale straw on the library (st.ichu), white dots on this dark turf */
 flora:{yareta:{cell:9,R:1250,accept:(x,z)=>ghMeadow(x,z)*.16}},
 take:{build:'godshearth',hour:15,guards:false,title:'Krator biome — Godshearth: the hot lake & Grand Prismatic basin (station 1)',
  types:{'hearths/field':'pass','field/flora':'pass','godshearth/turf':'pass','godshearth/climax':'pass'},
  exportProfile:['registry','items','buckets','materials','textures','terrain','stage','atmos','water'],
  hint:"Godshearth, station 1: the hot lake's east shore on the caldera floor (3,642 m, 1.01 atm: sea-level air inside walls 3-4 km high). Mild days, frosty nights (mean +7 °C; 24 °C summer days, -10 °C winter nights). A Grand Prismatic geyser field on the sinter shore ringed by Boil Cups and Brimstone-Lilies, Mammoth travertine terraces stepping into the steaming lake, and inland the 5-stage Climax Caldera Hearth & Cathedral Organ-Hearth forest along a 92 °C sulfur fissure over obsidian-pancake coulees. Try #hour=22 (the fans open) (ideal type)",
  plant:it=>GHTURF.plantOfItem(it)||(typeof HEARTH!=='undefined'?HEARTH.plantOfItem(it):null),
  views:()=>{const g=biggest(LAYOUT.geysers.filter(q=>q.kind!=='spouter'),'H'),s=biggest(LAYOUT.springs,'r'),CT=(window._climax&&window._climax.trees)||[],T=(window._field&&window._field.trees)||[],m=GH_VLINE[1];
   const pool=CT.filter(t=>t.H>14).length?CT.filter(t=>t.H>14):T;
   const near=pool.slice().sort((a,b)=>Math.hypot(a.x-m[0],a.z-m[1])-Math.hypot(b.x-m[0],b.z-m[1]))[0]||{x:m[0],z:m[1],y:terrainH(m[0],m[1]),H:15};
   return{'The hot lake\'s shore':[365,68,360,-20,4,95],'The great prismatic spring':[s.x+s.r+54,s.level+58,s.z+s.r+48,s.x,s.level,s.z],
    'The shore geyser':fieldView(g.x,g.z,.9,g.H*2.4+46,6,g.H*.45),'The hearth grove on the vent line':[m[0]-115,terrainH(m[0]-115,m[1]+95)+16,m[1]+95,m[0]+25,terrainH(m[0],m[1])+9,m[1]-35],
    'A hearth tree':[near.x+16,near.y+3.4,near.z+13,near.x,near.y+Math.max(7,near.H*.68),near.z],'Ghost rings round the dead spring':fieldView(GH_DEAD.x,GH_DEAD.z,2.6,125,6,2),
    'The terraces down to the lake':(function(){const T=GH_TER,cx=T.A[0]+48,cz=T.A[1]-34,tx=T.A[0]+(T.B[0]-T.A[0])*.58,tz=T.A[1]+(T.B[1]-T.A[1])*.58;return[cx,terrainH(cx,cz)+24,cz,tx,T.lv(T.L*.58).y,tz];})(),
    'Endemic fauna: hearth-stalker & fin-owls':(function(){const p=(window._fauna&&window._fauna.bySpeciesPos&&window._fauna.bySpeciesPos['hearth-stalker'])||[near.x+14,near.y,near.z+12];return[p[0]+8.5,terrainH(p[0]+8.5,p[2]+7.5)+3.2,p[2]+7.5,p[0],p[1]+.8,p[2]];})(),
    'Sinter-striders wading the terraces':(function(){const p=(window._fauna&&window._fauna.bySpeciesPos&&window._fauna.bySpeciesPos['sinter-strider'])||[GH_TER.A[0]+20,2,GH_TER.A[1]+10];return[p[0]+10,terrainH(p[0]+10,p[2]-9)+4.2,p[2]-9,p[0],p[1]+.9,p[2]];})(),
    'The west wall across the lake':(function(){const x=shoreX(-200)+30;return[x,terrainH(x,-200)+5,-200,-14000,700,-1500];})(),
    'Across the lake':[-85,18,165,-420,1,40],'From above':[1100,900,1300,100,0,-100]};},
  erupt:{'The shore geyser':'g0','The hot lake\'s shore':'g0'},
  checks:(add,P)=>{const F=window._field||{trees:[],counts:{}};
   add('the grove placed: hearth trees, fans, ember mat, coal moss, stokers, tallow, dead stalks',GHC.field(F.counts));
   add('the climax caldera guild: all 5 hearth growth stages, organ-hearths, boil cups, shade caps, brimstone lilies, bobby-sock rings',GHC.climax(window._climax));
   add('endemic & caldera fauna: fin-mouse, fin-owl, hearth-stalker (KHAZ hunter), sinter-strider, frost-trunker, cinder-crawler & cavern-leaper in thermal niches',GHC.fauna());
   add('hearth trees on 25-60 degC ground only (KTHERM)',GHC.trees(F.trees));
   add('the ember mat on 60-95 degC ground only',GHC.ember(P));
   add('no hearth tree in a spring, on the sinter or in the lake',GHC.wet(F.trees));
   add('the engine: open at night, shut at noon, open in an eclipse (HEARTH.work)',GHC.work());
   add('the meadow\'s turf and cushions off the warm ground, the sinter, the springs and the beach',GHC.meadow(P));
   add('the air: frost on a winter night, mild by day, the cold-air pools colder (KHAZ temperature)',GHC.air());
   add('the terraces: every pool on its tread, each lower than the last, the land holding it',GHC.terr());
   add('the vents are the scale model\'s records (5.1 edit 2): the grove\'s line, the geyser field, the lake\'s',GHC.vents());
   add('the lake\'s shore vents: hot water over them, steaming (the model\'s record, KTHERM)',GHC.lake());
   add('the night wind drains down to the lake on a clear night, the lake breeze back by day (core/atmos katabatic)',GHC.wind());
   add('hoar frost on a clear winter dawn, none in the afternoon or under cloud',GHC.frost());
   add('the caldera\'s walls from the model\'s heights, 3 of 4 quarters over 5.5 km',GHC.walls());
   add('the hot lake drawn, its level the model\'s 3,642 m',{ok:!!(window._water&&window._water.lake),detail:window._water&&window._water.lake?'a still WATER.open at 3,642 m over the shore\'s west':'no lake'});},
  negatives:(add,P)=>{add('no stokers',GHC.field(Object.assign({},(window._field||{}).counts,{stoker:0})));
   add('missing climax veteran stage',GHC.climax({stages:{seedling:4,sapling:4,juvenile:4,mature:4,veteran:0},siphonOrgans:0,boilCups:8,shadeCaps:6,brimstoneLilies:8,bobbySocks:8}));
   add('hearth-stalker on frozen meadow',GHC.fauna({animals:[{key:'hearth-stalker',nicheTemp:4}],byKey:{'fin-mouse':2,'fin-owl':2,'hearth-stalker':1,'sinter-strider':2,'frost-trunker':4,'cinder-crawler':2,'cavern-leaper':2},hunters:1,missing:[]}));
   add('frost-trunker on scalding vent',GHC.fauna({animals:[{key:'frost-trunker',nicheTemp:72}],byKey:{'fin-mouse':2,'fin-owl':2,'hearth-stalker':1,'sinter-strider':2,'frost-trunker':4,'cinder-crawler':2,'cavern-leaper':2},hunters:1,missing:[]}));
   add('a hearth tree on cold ground',GHC.trees([{x:-900,z:900,heat:7}]));add('an ember mat on cool ground',GHC.ember([[-900,0,900,'biome:hember']]));
   add('a tuft of turf on the vent line',GHC.meadow([[GH_VLINE[1][0],0,GH_VLINE[1][1],'biome:gturf']]));add('a terrace pool over its rim',GHC.terr(1.5));add('an air with no night',GHC.air(()=>12));
   add('no vent records',GHC.vents([]));add('a cold lake vent',GHC.lake(12));add('a wind that never turns',GHC.wind(()=>[.3,.15]));
   add('frost at noon',GHC.frost(()=>.3));add('flat walls',GHC.walls({tris:5000,top:[0,1,2,3].map(()=>({abs:3700,km:20,deg:.1}))}));
   const s=LAYOUT.springs[0];add('a hearth tree in the great spring',GHC.wet([{x:s.x,z:s.z}]));add('an engine open at noon',GHC.work(()=>1));}}};
// THE GROUND (84, the field stage's STATION_GROUND): rich Lhasa-caldera golden-sage Kobresia meadow, fiery Pele's-Amber orange & black glass-bead beach,
// obsidian-velvet coal-moss discs with canary-yellow & sienna native-sulfur fumarole collars, opaline white geyserite sinter aprons, and full Grand Prismatic
// thermophile bacterial mat streamers (cinnabar -> blazing carotene-tangerine -> saffron-gold -> emerald-cyan, 0 extra WebGL samplers).
const GH_TURF=new THREE.Color(.38,.43,.22),GH_TURF2=new THREE.Color(.50,.46,.25),GH_BEAD=new THREE.Color(.62,.32,.11),GH_COAL=new THREE.Color(.08,.075,.08),GH_SULFUR=new THREE.Color(.84,.72,.16),GH_OBSID=new THREE.Color(.12,.11,.13);
const STATION_GROUND={
 patches:[{name:'The hot lake\'s sinter shore',x0:-536,z0:-296,x1:616,z1:536,cs:2,tol:.04,fine:true},
  {name:'The terraces',x0:Math.floor(Math.min(GH_TER.A[0],GH_TER.B[0])-88),z0:456,x1:Math.ceil(Math.max(GH_TER.A[0],GH_TER.B[0])+88),z1:Math.ceil(Math.max(GH_TER.A[1],GH_TER.B[1])+84),cs:1,tol:.03,fine:true}],
 paint:(x,z,y,g,c,GA,slope)=>{const tq=GH_TER.at(x,z),terLob=16*(fbm(x*.032+3.1,z*.032-1.7,8117,3)-.5)+7*Math.sin(tq.s*.09)+8*(fbm(x*.011-1.2,z*.011+2.4,8119,2)-.5),terA=Math.max(0,Math.abs(tq.a)+terLob),ter=smooth(48,16,terA)*smooth(-58,-10,tq.s+terLob*.5)*smooth(GH_TER.L+38,GH_TER.L,tq.s-terLob*.4);g=ter>0?Object.assign({},g,{terr:Math.max(g.terr||0,ter),sinter:Math.max(g.sinter,ter*.65)}):g;const d=x-shoreX(z),beach=smooth(78,6,d)*(1-g.sinter)*(1-g.terr)*(1-g.spring),t=typeof GH_HEAT==='function'?GH_HEAT(x,z):STATION_SITE.amb;
  /* Wide dendritic Grand Prismatic thermophile bacterial outflow aprons radiating around every hot spring & down the travertine terrace flanks */
  let prFilm=0,prHeat=0,prDx=GA.dx,prDz=GA.dz;
  const SP=LAYOUT.springs||[];
  for(let i=0;i<SP.length;i++){
   const sp=SP[i],dx=x-sp.x,dz=z-sp.z,dist=Math.hypot(dx,dz);
   const reach=sp.r*1.85+22;
   if(dist>sp.r*.92&&dist<sp.r+reach){
    const ang=Math.atan2(dz,dx),tend=.55+.45*Math.sin(ang*7+i*1.9)*.6+.45*fbm(x*.035+i,z*.035-i,8114,2);
    const u=(dist-sp.r)/(reach*Math.max(.35,tend));
    if(u<1){
     const w=(1-smooth(.35,1,u))*smooth(0,.08,u);
     if(w>prFilm){prFilm=w;prHeat=clamp((sp.temp==null?.8:sp.temp)*(.56-.48*u),0.04,0.54);prDx=dx/(dist||1)*.5+.5;prDz=dz/(dist||1)*.5+.5;}
    }
   }
  }
  if(ter>.12&&tq.s>-8&&tq.s<GH_TER.L+18){
   const flank=smooth(8,26,Math.abs(tq.a))*(1-smooth(30,44,Math.abs(tq.a)));
   if(flank*.75>prFilm){prFilm=flank*.75;prHeat=clamp(.44-.28*(tq.s/Math.max(1,GH_TER.L)),.08,.48);}
  }
  const rock=Math.max(smooth(.42,.74,slope),smooth(940,1180,x)*.65),warm=smooth(14,30,t),sulf=smooth(56,82,t)*(1-g.spring);
  const turf=clamp((1-rock)*(1-beach)*(1-g.sinter)*(1-g.acid)*(1-g.mud)*(1-g.terr)*(1-g.spring)*(1-warm),0,1);
  const swale=clamp(fbm(x*.006+1.7,z*.006-2.3,8109,2)*1.3-.15,0,1);
  c.lerp(GH_TURF.clone().lerp(GH_TURF2,swale),turf*.82);
  c.lerp(GH_BEAD,beach*.92);
  c.lerp(GH_OBSID,rock*.82);
  c.lerp(GH_COAL,warm*(1-g.spring)*.84);
  c.lerp(GH_SULFUR,sulf*.72);
  if(prFilm>GA.film){GA.film=prFilm;GA.heat=Math.max(GA.heat,prHeat);GA.dx=prDx;GA.dz=prDz;}
  GA.terr=Math.max(GA.terr||0,ter*.96);GA.sinter=Math.max(GA.sinter||0,ter*.52);GA.rock=Math.max(GA.rock||0,rock);GA.vent=Math.max(GA.vent||0,sulf*.85);
  GA.r=c.r;GA.g=c.g;GA.b=c.b;GA.grass=Math.max(GA.grass||0,turf);GA.sand=Math.max(GA.sand||0,beach);},
 layers:[['litter','0.45'],['grass','grass*0.92','mix(vec3(1.0),base*3.1,0.38)','turf'],
  ['moss','grass*smoothstep(0.03,0.09,heat)*(1.0-smoothstep(0.2,0.32,heat))*0.85'],['rock','rock'],['sand','sand','vec3(2.4,1.22,0.44)+base*3.4','bead sand'],
  ['sinter','dead*0.75','vec3(0.86,0.84,0.80)','dead sinter'],['sinter','sin_','mix(vec3(0.84,0.82,0.78),vec3(1.04,1.01,0.96),_sk)'],
  ['clay','acid*0.9','mix(vec3(1.0),base*1.45,0.62)'],['mud','mud*0.95']],
 mats:'vec3 c=vec3(0.54,0.18,0.07);c=mix(c,vec3(0.92,0.38,0.07),smoothstep(0.08,0.19,h));c=mix(c,vec3(0.98,0.64,0.09),smoothstep(0.22,0.34,h));c=mix(c,vec3(0.95,0.84,0.18),smoothstep(0.37,0.46,h));c=mix(c,vec3(0.26,0.82,0.52),smoothstep(0.48,0.54,h));c=mix(c,vec3(0.18,0.80,0.86),smoothstep(0.54,0.59,h));return pow(c,vec3(2.2));'};
