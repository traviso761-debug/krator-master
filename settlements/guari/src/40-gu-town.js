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
 const CENTRE=[0,0],RX=412,RZ=355;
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
  width:{avenue:9,main:5,side:3.6,alley:3,highway:9,lane:3.2},
  lot:{side:1.6,setback:1.0,rear:1.6,inset:1,step:3},
  classes:{manor:[['gu_cancha_lord',0]],rich:[['gu_cancha_lord',0],['gu_cancha_mid',0]],
   middle:[['gu_cancha_mid',0],['gu_cancha_mid',0],['gu_cancha_small',0]],
   poor:[['gu_cancha_small',0],['gu_cancha_small',0],['gu_cancha_mid',0]],
   shop:[['gu_cancha_small',0]],tavern:[['gu_cancha_small',0]],industrial:[['gu_cancha_small',0]],farm:[['gu_cancha_small',0]]},
  fallback:{manor:'rich',rich:'middle',middle:'poor',shop:'poor',tavern:'poor',industrial:'poor',poor:null,farm:null},
  civic:['ne','se','sw','nw'].flatMap(q=>Array.from({length:6},()=>({key:'gu_cancha_lord',v:0,near:q}))),civicSpacing:30,civicJitter:12,
  voidMax:70,voidIters:14,voidBatch:8,sideSpacing:130,sideMax:220,alleyFrac:.15,blindMax:60,interiorDepth:8,interiorRounds:2,
  avenueSnap:28,ringGap:6,verge:1,reach:520,centre:[0,0],mapHalf:540,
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
  ].concat(KCITY.defaultSteps().slice(6)).concat([
   /* THE CANCHA LANES (G6b): the streets' passes line the blocks and leave their middles open (18 ha built of 62). An Andean
      town reaches its inner compounds by narrow lanes: where a void stands (a point with 11 m of free ground every way), a
      lane runs from the nearest way through it and on until it meets something built, knocking out the frontage it must
      cross (core/city's rule 8), and both its sides are lined with compounds. Rounds until no void is left. */
   {name:'lanes into the blocks',run(){
    const R=SL.R,rs=SL.stream(1300001),live=()=>PLAN.lots.filter(L=>L.died==null).length,n0=live(),half=TUNE.width.lane/2+.4;
    const free=(x,z)=>{const i=R.ix(x),j=R.ix(z);return i>=0&&j>=0&&i<R.n&&j<R.n&&R.occ[j*R.n+i]===OCC.FREE;};
    const voidAt=(x,z,r)=>{if(!free(x,z))return false;for(let k=0;k<8;k++){const a=k*Math.PI/4;if(!free(x+Math.cos(a)*r,z+Math.sin(a)*r))return false;}return true;};
    /* a lane may cross streets, verges and lots (which it knocks out), never the plaza, a civic lot, a green or the zone's edge */
    const passable=(a,b)=>{let ok=true;R.eachNearSeg(a,b,half,k=>{const o=R.occ[k];if(o!==OCC.FREE&&o!==OCC.STREET&&o!==OCC.LOT&&o!==OCC.VERGE)ok=false;});return ok;};
    let lanes=0;const VOID_R=9;
    for(let round=0;round<3;round++){
     const cands=[];
     for(let x=-RX*1.12;x<=RX*1.12;x+=10)for(let z=-RZ*1.12;z<=RZ*1.12;z+=10)if(voidAt(x,z,VOID_R))cands.push([x,z,rs.rnd()]);
     cands.sort((a,b)=>a[2]-b[2]);
     for(const c of cands){
      if(!voidAt(c[0],c[1],VOID_R))continue;
      const q=KCITY.site.nearestWay([c[0],c[1]]);if(!q||q.d>90)continue;
      const L=Math.hypot(c[0]-q.p[0],c[1]-q.p[1]),d=[(c[0]-q.p[0])/L,(c[1]-q.p[1])/L];
      let t=L;
      while(t<110){let stop=false;R.eachNearSeg([q.p[0]+d[0]*t,q.p[1]+d[1]*t],[q.p[0]+d[0]*(t+2.5),q.p[1]+d[1]*(t+2.5)],half,k=>{if(R.occ[k]!==OCC.FREE)stop=true;});
       if(stop)break;t+=2.5;}
      if(t-L<10)continue;
      const pts=[q.p.slice(),[q.p[0]+d[0]*t,q.p[1]+d[1]*t]];
      if(!passable(pts[0],pts[1]))continue;
      const w=SL.addWay('lane',pts,13,{tag:'cancha lane'});lanes++;
      [-1,1].forEach(side=>SL.lineLots(w,side,SL.choosers.alley,13));}}
    SL.note(13,lanes+' lanes into the blocks, '+(live()-n0)+' compounds more');}}]);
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
  const out=outside(o,roads,ways);
  return {lots,fixed,ways,extras,census,dropped,notes:PL.notes||notes,centre:CENTRE,zone:ZONE,plaza:PLAZA,
   canals:out.canals,terraces:out.terraces,stores:out.stores,spring:out.spring,
   roads:roads.map(r=>({id:r.id,name:r.name,x:r.x,z:r.z,y:o.ground(r.x,r.z),to:r.to}))};
 }
 /* ---------------------------------------------------------------- OUTSIDE THE TOWN (G6b)
    THE CANALS   the water is where the bake put it: no stream and no wet ground stands above the town (the nearest stream runs
                 973 m south-west, 110 m under the plaza), so the canals tap the streams near the basin upstream (a weir lifts
                 the water into the channel) and run along the contour with a fall of 3 mm a metre: a stone channel standing on
                 the ground, its water 0.35 to 1.4 m over the ground under it, traced 6 m a step, a chain of segments each with
                 its water's level
    THE TERRACES flights hung below a canal on the slope, their top tread under its water, every 48 m along it
    THE STORES   rows of qollqa (round stone storehouses) along the contour on the rise north of the town, their doors to it */
 function outside(o,roads,ways){
  const G=o.ground,canals=[],terraces=[],stores=[];
  const lakeAt=(x,z)=>(o.lakes||[]).some(L=>x>L.box[0]-40&&x<L.box[2]+40&&z>L.box[1]-40&&z<L.box[3]+40);
  /* the zone's own measure: under 1 inside the town's edge */
  const zoneR=(x,z)=>{const a=Math.atan2(z-CENTRE[1],x-CENTRE[0]),w=1+.06*Math.sin(3*a+1.1)+.04*Math.cos(5*a+.4);return hypot((x-CENTRE[0])/(RX*w),(z-CENTRE[1])/(RZ*w));};
  const grad=(x,z)=>{const e=4;return [(G(x+e,z)-G(x-e,z))/(2*e),(G(x,z+e)-G(x,z-e))/(2*e)];};
  const unit=v=>{const l=hypot(v[0],v[1])||1;return [v[0]/l,v[1]/l];};
  const nearRoad=(x,z,r)=>roads.some(R=>{const e=[R.x,R.z],f=[R.x*1.6,R.z*1.6],dx=f[0]-e[0],dz=f[1]-e[1],l2=dx*dx+dz*dz,
   t=Math.max(0,Math.min(1,((x-e[0])*dx+(z-e[1])*dz)/l2));return hypot(x-e[0]-t*dx,z-e[1]-t*dz)<r;});
  /* a canal from a tap, along the contour one way (sgn), each step the turn that keeps its water nearest 0.6 m over the ground */
  const trace=(p0,sgn)=>{const g0=unit(grad(p0[0],p0[1]));let p=p0.slice(),d=[-g0[1]*sgn,g0[0]*sgn],lv=G(p[0],p[1])+0.5;const pts=[[p[0],p[1],lv]];
   for(let k=0;k<130;k++){let best=null;
    for(let a=-0.5;a<=0.5001;a+=0.1){const c=Math.cos(a),s=Math.sin(a),dd=[d[0]*c-d[1]*s,d[0]*s+d[1]*c],q=[p[0]+dd[0]*6,p[1]+dd[1]*6],lq=lv-0.018,clr=lq-G(q[0],q[1]);
     if(clr<0.35||clr>1.4||lakeAt(q[0],q[1])||zoneR(q[0],q[1])<1.1||nearRoad(q[0],q[1],14))continue;
     const sc=Math.abs(clr-0.6)+Math.abs(a)*0.6;if(!best||sc<best.sc)best={sc,q,dd,lq};}
    if(!best)break;p=best.q;d=best.dd;lv=best.lq;pts.push([p[0],p[1],lv]);}
   return pts;};
  /* the streams that come within 2 km of the seat: each tapped where it stands highest within 2.5 km, traced both ways, the
     longer kept (and only if it runs 120 m) */
  let ci=0,ti=0;
  for(const S of (o.streams||[])){
   const P=S.pts||[];let near=1e9;for(const p of P)near=Math.min(near,hypot(p[0]-CENTRE[0],p[1]-CENTRE[1]));if(near>2000)continue;
   let tap=null;for(const p of P){const r=hypot(p[0],p[1]);if(r<500||r>2500)continue;if(!tap||G(p[0],p[1])>G(tap[0],tap[1]))tap=p;}
   if(!tap)continue;
   const A=trace(tap,1),B=trace(tap,-1),C=A.length>=B.length?A:B;
   if(C.length<21)continue;
   const id='gu.canal.'+(ci++);
   /* the chain in segments of two steps (12 m), each its own record, 0.6 m overlapping the next */
   for(let i=0;i+2<C.length;i+=2){const a=C[i],b=C[i+2],dx=b[0]-a[0],dz=b[1]-a[1],len=hypot(dx,dz);
    canals.push({id:id+'.'+(i/2),canal:id,kind:'canal',x:(a[0]+b[0])/2,z:(a[1]+b[1])/2,yaw:Math.atan2(-dz,dx),len:len+0.6,level:(a[2]+b[2])/2,w:1.1});}
   /* the terraces below it: every 48 m, a flight of five falling away from the canal down the slope, kept where the ground
      under it falls 2.5 to 9 m, clear of the others, the town and the roads */
   for(let i=4;i<C.length;i+=8){const c=C[i],g=grad(c[0],c[1]),n=unit([-g[0],-g[1]]),L=5*5.5;
    const o2=[c[0]+n[0]*(L+2.5),c[1]+n[1]*(L+2.5)],top=G(c[0]+n[0]*2.5,c[1]+n[1]*2.5),fall=top-G(o2[0],o2[1]);
    if(fall<2.5||fall>9||zoneR(o2[0],o2[1])<1.12||nearRoad(o2[0],o2[1],30)||lakeAt(o2[0],o2[1]))continue;
    if(terraces.some(t=>hypot(t.x-o2[0],t.z-o2[1])<40))continue;
    terraces.push({id:'gu.terraces.'+(ti++),kind:'terraces',x:o2[0],z:o2[1],yaw:Math.atan2(n[0],n[1]),w:30,steps:5,tread:5.5,rise:1.3,canal:id});}}
  /* THE SPRING'S CANAL (the owner, 2026-12-01: "add the spring"; the bake's spring, ground.json springs): from the spring-house
     at the foot of the block face north of the town, straight to the north road's end, then down the middle of the road (as the
     Inca street canals run: a lane each side to the compounds' gates; a slab bridge with its ramps where a street meets the
     road) to the basin on the plaza's north side. Its water 0.6 m over the ground where the
     ground falls fast, falling at least 1 cm a 6 m step where it does not; never rising. The spring-house and the basin are its
     records */
  const sp=(o.springs||[])[0];let spring=null,basin=null,line=[];
  const north=(ways||[]).find(w=>w.cls==='avenue'&&w.tag==='the north road');
  if(sp&&north){
   const av=north.pts.slice().reverse(),side=[];
   for(let i=0;i<av.length;i++){const a=av[Math.max(0,i-1)],b=av[Math.min(av.length-1,i+1)],t=unit([b[0]-a[0],b[1]-a[1]]),n=[-t[1],t[0]];
    side.push(av[i].slice());}
   basin={id:'gu.basin',kind:'basin',x:side[side.length-1][0],z:-PLAZA.hz+5,yaw:0,hx:5.5,hz:3.6};
   /* the canal begins past the spring-house's trough, 4.4 m down the slope from the outlet */
   const pts=[[sp.x+sp.down[0]*4.4,sp.z+sp.down[1]*4.4]].concat(side.slice(0,-1),[[basin.x,basin.z-3.6]]);
   for(let i=1;i<pts.length;i++){const a=pts[i-1],b=pts[i],L=hypot(b[0]-a[0],b[1]-a[1]),n=Math.max(1,Math.round(L/6));
    for(let k=(i===1?0:1);k<=n;k++)line.push([a[0]+(b[0]-a[0])*k/n,a[1]+(b[1]-a[1])*k/n]);}
   let lv=G(sp.x,sp.z)+0.3;const lvs=[];
   for(const q of line){lv=Math.min(lv-0.01,G(q[0],q[1])+0.6);lvs.push(lv);}
   for(let i=0;i+2<line.length;i+=2){const a=line[i],b=line[i+2],dx=b[0]-a[0],dz=b[1]-a[1],len=hypot(dx,dz);
    canals.push({id:'gu.canal.spring.'+(i/2),canal:'gu.canal.spring',kind:'canal',x:(a[0]+b[0])/2,z:(a[1]+b[1])/2,yaw:Math.atan2(-dz,dx),len:len+0.6,level:(lvs[i]+lvs[i+2])/2,w:0.9});}
   /* the bridges: where a street ends on the road (its first or last point within 2.5 m of the canal's line), the segment there */
   for(const c of canals)if(c.canal==='gu.canal.spring'&&(ways||[]).some(w=>w!==north&&[w.pts[0],w.pts[w.pts.length-1]].some(q=>{
    const u=(q[0]-c.x)*Math.cos(c.yaw)-(q[1]-c.z)*Math.sin(c.yaw),v=(q[0]-c.x)*Math.sin(c.yaw)+(q[1]-c.z)*Math.cos(c.yaw);
    return Math.abs(u)<c.len/2&&Math.abs(v)<2.5;})))c.bridge=true;
   const last=canals[canals.length-1];
   basin.level=last.level-0.1;
   spring={id:'gu.springhouse',kind:'springhouse',x:sp.x,z:sp.z,yaw:Math.atan2(sp.down[0],sp.down[1]),level:G(sp.x,sp.z)+0.3,flow_ls:sp.flow_ls};}
  const nearSpringCanal=(x,z,r)=>{for(let i=1;i<line.length;i++){const a=line[i-1],b=line[i],dx=b[0]-a[0],dz=b[1]-a[1],l2=dx*dx+dz*dz||1e-9,
   t=Math.max(0,Math.min(1,((x-a[0])*dx+(z-a[1])*dz)/l2));if(hypot(x-a[0]-t*dx,z-a[1]-t*dz)<r)return true;}return spring!=null&&hypot(x-spring.x,z-spring.z)<r+6;};
  /* the storehouses: four rows on the rise north of the town, 9 m apart along the contour */
  let si=0;
  for(let row=0;row<4;row++)for(let a=-2.55;a<=-0.6;a+=0.0001){
   const rho=1.09+0.03*row,w=1+.06*Math.sin(3*a+1.1)+.04*Math.cos(5*a+.4),x=CENTRE[0]+RX*w*rho*Math.cos(a),z=CENTRE[1]+RZ*w*rho*Math.sin(a);
   const step=9/(hypot(RX,RZ)*0.75*w*rho);
   const sl=hypot(...grad(x,z));
   if(sl>0.03&&sl<0.3&&G(x,z)>G(0,0)+4&&!nearRoad(x,z,16)&&!nearSpringCanal(x,z,7)&&!lakeAt(x,z)&&stores.length<72)
    stores.push({id:'gu.qollqa.'+(si++),kind:'qollqa',x,z,yaw:Math.atan2(CENTRE[0]-x,CENTRE[1]-z)});
   a+=step-0.0001;}
  for(const r of canals.concat(terraces,stores,spring?[spring,basin]:[]))r.y=G(r.x,r.z);
  return {canals,terraces,stores,spring:spring?{house:spring,basin}:null};
 }
 return {make,PEOPLE,ZONE,ROADS,FIXED,CENTRE,PLAZA};
})();
