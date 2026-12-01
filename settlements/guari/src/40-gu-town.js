// ================================================================= GUARI: the capital of the Four Benches (records; draws nothing)
// [G data] Stage G6a (settlements/guari/PLAN.md sections 3-4): the Guari's capital of about 8,400 on the puna's basin, laid out on
// core/city (one instance, KCITY.create, rand 'krand') and drawn in Godot by the kit's native builders (godot/guari/gu_arch.gd).
// Nothing here touches the browser: bake_guari.js runs it in node and writes godot/data/guari/guari-laid.json.
//
// THE FRAME   metres east (x) and south (z) of Guari's seat (scale model px 1095,911), the frame of godot/data/guari/ground.json;
//             core/city's raster is centred on the plaza (CENTRE), and the records come back in the seat's frame.
// THE ZONE    an irregular oval round the plaza (ZONE): the town's edge. No wall: an Andean town of walled compounds.
// THE PLAZA   open, 120 x 90 m, with the huaca on its west side facing east over it (toward the Apu), and the Four Benches'
//             halls on its north (two), east and south sides, fronting it. Stamped hard: core/city lays nothing there.
// THE ROADS   four avenues from the plaza's sides to the zone's edge: north (Kallpamarca, the Apu's Pasture), east (Chakipunku),
//             south (Qoripata, the Izani road), west (down toward Viejo); core/city's steps 6-12 for the rest.
// THE QUARTERS each a bench's, between the roads (north-east Hatun Puna, south-east Chaki Punku, south-west Qollana Guari,
//             north-west Hanan Tiguantin); the lords' compounds near the plaza, the commoners' outward (rules.wealth).
// THE TOLLHOUSE the Izani tollhouse on the south road at the town's edge.
//
// GU_TOWN.make({dims, ground}) -> {lots, fixed, ways, extras, census, notes}: dims(key) the builders' footprints, ground(x, z)
// the baked heights. Every record keyed by a stable id 'gu.*'.
var GU_TOWN=(function(){
 const CENTRE=[0,0],RX=478,RZ=412;
 const hypot=Math.hypot;
 /* the town's edge: an oval of 800 x 690 m, its radius wobbling by place (the same everywhere), every 6 degrees */
 const ZONE=(()=>{const out=[];for(let i=0;i<60;i++){const a=i/60*2*Math.PI,w=1+.06*Math.sin(3*a+1.1)+.04*Math.cos(5*a+.4);
   out.push([CENTRE[0]+RX*w*Math.cos(a),CENTRE[1]+RZ*w*Math.sin(a)]);}return out;})();
 const PLAZA={hx:60,hz:45};
 /* the fixed pieces, in the seat's frame (yaw: local +z, the front, to (sin yaw, cos yaw)) */
 const FIXED=[
  {id:'gu.huaca',kind:'platform',x:-96.3,z:0,yaw:Math.PI/2,hx:36,hz:31,panel:'qori apu'},
  {id:'gu.hall.hanan-tiguantin',kind:'hall',bench:'Hanan Tiguantin',x:-32,z:-54.9,yaw:0,hx:10,hz:8},
  {id:'gu.hall.hatun-puna',kind:'hall',bench:'Hatun Puna',x:32,z:-54.9,yaw:0,hx:10,hz:8},
  {id:'gu.hall.chaki-punku',kind:'hall',bench:'Chaki Punku',x:68.9,z:0,yaw:-Math.PI/2,hx:10,hz:8},
  {id:'gu.hall.qollana-guari',kind:'hall',bench:'Qollana Guari',x:0,z:54.9,yaw:Math.PI,hx:10,hz:8}];
 /* the roads: the plaza's side to the zone's edge, by angle (x east, z south) */
 const ROADS=[{id:'gu.road.north',name:'the north road',ang:-Math.PI/2,from:[0,-PLAZA.hz],to:'Kallpamarca'},
  {id:'gu.road.east',name:'the east road',ang:0,from:[PLAZA.hx,22],to:'Chakipunku'},
  {id:'gu.road.south',name:'the south road',ang:Math.PI/2,from:[22,PLAZA.hz],to:'Qoripata'},
  {id:'gu.road.west',name:'the west road',ang:Math.PI,from:[-60,-38],to:'Tiguantin Viejo'}];
 /* the compounds: core/city's classes to the canchas; their people */
 const PEOPLE={gu_cancha_lord:22,gu_cancha_mid:14,gu_cancha_small:9};
 const BENCH=(x,z)=>{const a=Math.atan2(z-CENTRE[1],x-CENTRE[0]);return a<-Math.PI/2?'Hanan Tiguantin':a<0?'Hatun Puna':a<Math.PI/2?'Chaki Punku':'Qollana Guari';};
 const VACANT=.04;
 const tune=()=>({
  cell:2.5,rasterHalf:540,maxSlope:.16,exact:true,
  width:{avenue:9,main:6,side:4.5,alley:3,highway:9,lane:3.5},
  lot:{side:1.6,setback:1.0,rear:1.6,inset:1,step:3},
  classes:{manor:[['gu_cancha_lord',0]],rich:[['gu_cancha_lord',0],['gu_cancha_mid',0]],
   middle:[['gu_cancha_mid',0],['gu_cancha_mid',0],['gu_cancha_small',0]],
   poor:[['gu_cancha_small',0],['gu_cancha_small',0],['gu_cancha_mid',0]],
   shop:[['gu_cancha_small',0]],tavern:[['gu_cancha_small',0]],industrial:[['gu_cancha_small',0]],farm:[['gu_cancha_small',0]]},
  fallback:{manor:'rich',rich:'middle',middle:'poor',shop:'poor',tavern:'poor',industrial:'poor',poor:null,farm:null},
  civic:['ne','se','sw','nw'].flatMap(q=>Array.from({length:6},()=>({key:'gu_cancha_lord',v:0,near:q}))),civicSpacing:30,civicJitter:12,
  voidMax:30,voidIters:14,voidBatch:8,sideSpacing:36,sideMax:220,alleyFrac:.15,blindMax:60,interiorDepth:8,interiorRounds:2,
  avenueSnap:28,ringGap:6,verge:3,reach:520,centre:[0,0],mapHalf:540,
  plazaArt:{rich:[],middle:[],poor:[],commerce:[]}});
 /* the zone's point at angle a: the middle of the run nearest that angle */
 const onEdge=a=>{let best=null,bd=1e9;
  for(let i=0;i<ZONE.length;i++){const p=ZONE[i],q=ZONE[(i+1)%ZONE.length],m=[(p[0]+q[0])/2,(p[1]+q[1])/2],pa=Math.atan2(m[1]-CENTRE[1],m[0]-CENTRE[0]),
   d=Math.abs(Math.atan2(Math.sin(pa-a),Math.cos(pa-a)));if(d<bd){bd=d;best=m;}}return best;};
 /* a box's corners (ry as three.js and Godot take it: local x, the frontage w, to (cos, -sin); local z, the depth d toward the
    street, to (sin, cos)) and a separating-axis test (core/city lays two on a bend a hand's breadth into each other: drop one) */
 const cornersOf=r=>{const c=Math.cos(r.ry),s=Math.sin(r.ry),hw=r.w/2,hd=r.d/2;return [[-hw,-hd],[hw,-hd],[hw,hd],[-hw,hd]].map(([u,v])=>[r.x+u*c+v*s,r.z-u*s+v*c]);};
 const crosses=(A,B)=>{const ax=P=>[0,1].map(i=>{const dx=P[i+1][0]-P[i][0],dz=P[i+1][1]-P[i][1],l=hypot(dx,dz)||1;return [-dz/l,dx/l];});
  for(const a of ax(A).concat(ax(B))){const pa=A.map(p=>p[0]*a[0]+p[1]*a[1]),pb=B.map(p=>p[0]*a[0]+p[1]*a[1]);if(Math.max(...pa)<Math.min(...pb)+.25||Math.max(...pb)<Math.min(...pa)+.25)return false;}return true;};
 const fixedBox=f=>({x:f.x,z:f.z,ry:f.yaw,w:2*f.hx,d:2*f.hz});
 function make(o){
  const toL=(x,z)=>[x-CENTRE[0],z-CENTRE[1]],toW=(u,v)=>[u+CENTRE[0],v+CENTRE[1]];
  const groundL=(u,v)=>o.ground(u+CENTRE[0],v+CENTRE[1]);
  const zoneL=ZONE.map(p=>toL(p[0],p[1]));
  const roads=ROADS.map(r=>{const e=onEdge(r.ang);return Object.assign({},r,{x:e[0],z:e[1]});});
  /* an avenue: the plaza's side to the edge, bent a little (two interior points) so the roads are not ruled lines */
  const avenue=r=>{const a=toL(r.from[0],r.from[1]),b=toL(r.x,r.z),dx=b[0]-a[0],dz=b[1]-a[1];
   return [a,[a[0]+dx*.35+dz*.05,a[1]+dz*.35-dx*.05],[a[0]+dx*.7-dz*.04,a[1]+dz*.7+dx*.04],[a[0]+dx*1.02,a[1]+dz*1.02]];};
  const notes=[];
  const steps=[
   {name:'the site and its ground',run(){const R=SL.R=new Raster(TUNE.rasterHalf,TUNE.cell);R.occ.fill(OCC.OUT);
    PLAN.site=[{id:0,name:'Guari',role:'zone',poly:zoneL}];PLAN.zone=zoneL;
    const land=KCITY.site.zoneRaster(R,zoneL,{dry:-1e9,maxSlope:TUNE.maxSlope,h:groundL});
    /* the plaza kept open, and the huaca's and the halls' ground (2 m round each) */
    const px=PLAZA.hx+3,pz=PLAZA.hz+3;
    R.stampPoly([[-px,-pz],[px,-pz],[px,pz],[-px,pz]].map(p=>toL(p[0],p[1])),OCC.HARD,-1);
    for(const f of FIXED){const C=cornersOf(Object.assign(fixedBox(f),{w:2*f.hx+4,d:2*f.hz+4}));R.stampPoly(C.map(p=>toL(p[0],p[1])),OCC.HARD,-1);}
    SL.minSpacing=KCITY.site.minSpacing();SL.note(0,'the oval round the plaza, '+land+' cells');}},
   {name:'landmarks',run(){SL.note(1,'the plaza, the huaca, the Four Benches\' halls (fixed)');}},
   {name:'districts',run(){SL.note(2,'the quarters are the benches\', by angle from the plaza');}},
   {name:'avenues',run(){for(const r of roads)SL.addWay('avenue',avenue(r),3,{tag:r.name});SL.note(3,'four roads from the plaza');}},
   {name:'highways',run(){SL.note(4,'the roads out begin at the town\'s edge (G6c)');}},
   {name:'the wall and its gates',run(){PLAN.gates=roads.map(r=>({id:r.id,x:toL(r.x,r.z)[0],z:toL(r.x,r.z)[1]}));SL.note(5,'no wall: the roads\' ends are the gates');}}
  ].concat(KCITY.defaultSteps().slice(6));
  const rules={
   /* rich by the plaza, poorer outward; a little noise so the rings are not rings */
   wealth:p=>{const w=toW(p[0],p[1]),r=hypot(w[0]/RX,w[1]/RZ);return clamp(1.08-1.0*r+.08*slFbm(p[0]/70+2,p[1]/70-3,2),0,1);},
   vacant:(p,rs)=>rs.chance(VACANT),
   /* the lords' compounds by quarter: each bench's lords near the plaza on its own side */
   near:Object.fromEntries(Object.entries({ne:[95,-95],se:[105,90],sw:[-80,105],nw:[-95,-100]}).map(([k,q])=>[k,c=>hypot(c.p[0]-q[0],c.p[1]-q[1])]))};
  const Ci=KCITY.create({name:'guari',tune:tune(),seed:o.seed==null?20261201:o.seed,rand:'krand',index:{order:'insertion'},
   ground:{h:groundL},kit:{dims:o.dims},rules,steps});
  Ci.run();
  const PL=Ci.plan;
  const all=PL.lots.filter(L=>L.died==null&&L.bo&&L.key).map((L,n)=>{const w=toW(L.x,L.z);
   return {id:'gu.lot.'+n,kind:'cancha',key:L.key,v:L.key.replace('gu_cancha_',''),cls:L.cls,x:w[0],z:w[1],y:groundL(L.x,L.z),ry:L.ry,
    w:L.w,d:L.d,people:PEOPLE[L.key]==null?9:PEOPLE[L.key],bench:BENCH(w[0],w[1])};});
  /* keep each lot unless it crosses one kept before it or a fixed piece */
  const lots=[],dropped=[],kc=FIXED.map(f=>cornersOf(fixedBox(f))),kid=FIXED.map(f=>f.id);
  /* the raster lays at its cell's grain: a compound with a corner past the town's edge is dropped (records keep the edge exact) */
  const inZone=p=>{let c=false;for(let i=0,j=ZONE.length-1;i<ZONE.length;j=i++){const a=ZONE[i],b=ZONE[j];
   if((a[1]>p[1])!==(b[1]>p[1])&&p[0]<(b[0]-a[0])*(p[1]-a[1])/((b[1]-a[1])||1e-9)+a[0])c=!c;}return c;};
  for(const r of all){const C=cornersOf(r);let hit=C.every(inZone)?null:'the edge of the town';
   for(let i=0;i<kc.length&&!hit;i++){const k=kc[i];const cx=(k[0][0]+k[2][0])/2,cz=(k[0][1]+k[2][1])/2;
    if(hypot(cx-r.x,cz-r.z)<(r.w+r.d)/2+80&&crosses(C,k)){hit=kid[i];break;}}
   if(hit)dropped.push({id:r.id,key:r.key,why:'crosses '+hit});else{lots.push(r);kc.push(C);kid.push(r.id);}}
  const ways=PL.ways.filter(w=>w.died==null).map(w=>({id:'gu.way.'+w.id,cls:w.cls,w:w.w,tag:w.tag||'',pts:w.pts.map(p=>toW(p[0],p[1]))}));
  const fixed=FIXED.map(f=>Object.assign({},f,{y:o.ground(f.x,f.z)}));
  /* the Izani tollhouse: beside the south road at the town's edge, its front on the road */
  const S=roads.find(r=>r.id==='gu.road.south');
  const extras=[{id:'gu.tollhouse',kind:'tollhouse',x:S.x-16,z:S.z-14,yaw:Math.PI/2,hx:7,hz:5}];
  for(const e of extras)e.y=o.ground(e.x,e.z);
  /* an extra crossing a lot takes the lot's place (the tollhouse is the town's, the compound gives way) */
  for(const e of extras){const C=cornersOf(fixedBox(e));for(let i=lots.length-1;i>=0;i--)if(hypot(lots[i].x-e.x,lots[i].z-e.z)<60&&crosses(C,cornersOf(lots[i]))){
   dropped.push({id:lots[i].id,key:lots[i].key,why:'gives way to '+e.id});lots.splice(i,1);}}
  const census={buildings:lots.length,people:0,byKey:{},byBench:{}};
  for(const L of lots){census.people+=L.people;census.byKey[L.key]=(census.byKey[L.key]||0)+1;census.byBench[L.bench]=(census.byBench[L.bench]||0)+L.people;}
  return {lots,fixed,ways,extras,census,dropped,notes:PL.notes||notes,centre:CENTRE,zone:ZONE,plaza:PLAZA,
   roads:roads.map(r=>({id:r.id,name:r.name,x:r.x,z:r.z,y:o.ground(r.x,r.z),to:r.to}))};
 }
 return {make,PEOPLE,ZONE,ROADS,FIXED,CENTRE,PLAZA};
})();
