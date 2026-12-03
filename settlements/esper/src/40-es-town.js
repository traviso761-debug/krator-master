// ================================================================= ESPER — the town and caravan stop (records; draws nothing)
// [G data] Stage E0 (settlements/esper/PLAN.md section 4): the walled town of about 800 on the Bruk cedra's terrace, laid out
// on core/city (one instance, KCITY.create, rand 'krand') and built from the Dasri and Iziz Vernacular kits. Nothing here
// touches the browser: bake_esper.js runs it in node and writes godot/data/esper/esper-laid.json, which Godot builds.
//
// THE FRAME   metres east (x) and south (z) of Esper's pin (scale model px 1037,1085), the frame of godot/data/esper/
//             ground.json; the city's raster is centred on the market (CENTRE) as core/city wants, and the records come back
//             in the pin's frame.
// THE ZONE    an irregular oval on the terrace (ZONE): the wall runs round it. Off it inside: nothing; outside: the fields,
//             the gardens (the burnt band north-east), the caravan halt, the watch-tower on the rise.
// THE STREETS three avenues from the market to the three gates (north: the serai and the track to the Yuni road; river: the
//             south-west, down to the valley track; east: the gardens), core/city's steps 6-12 for the rest.
// THE QUARTERS by place (rules.wealth and the civic `near` scorers): the serai quarter at the north gate, the market in the
//             middle, the Izani reeve's quarter east on the higher ground, the old Dasri village south and west, the works
//             south-east by the tanks' outfall.
// THE RAIDS   the wall is built on the raiders' side (north and east) and scaffolded on the other two; the outer gardens
//             north-east are burnt; the serai's east range is fired (a flag on its lot). Records only: the sim reads them.
//
// ES_TOWN.make({dims, ground}) -> {lots, ways, wall, gates, fields, extras, census, notes}: dims(key, v) -> {w, d, h} the
// kits' boxes (kits/kits-manifest.json in node), ground(x, z) the baked heights. Every record keyed by a stable id 'es.*'.
var ES_TOWN=(function(){
 const CENTRE=[0,-20],RX=215,RZ=185;
 /* the wall's line: an oval of 430 x 370 m, its radius wobbling by place (seeded, the same everywhere), every 6 degrees */
 const ZONE=(()=>{const out=[];for(let i=0;i<60;i++){const a=i/60*2*Math.PI,w=1+.055*Math.sin(3*a+.7)+.035*Math.cos(5*a+1.9);
   out.push([CENTRE[0]+RX*w*Math.cos(a),CENTRE[1]+RZ*w*Math.sin(a)]);}return out;})();
 /* the gates: where the avenues cross the wall (angle from the centre, x east, z south) */
 const GATES=[{id:'es.gate.north',name:'the North Gate',ang:-Math.PI/2,to:'north',role:'serai'},
  {id:'es.gate.river',name:'the River Gate',ang:Math.PI*0.70,to:'valley',role:'river'},
  {id:'es.gate.east',name:'the Garden Gate',ang:-0.12,to:'gardens',role:'gardens'}];
 /* the people a building holds (households over or beside their trade; PLAN.md section 4: about 720 permanent) */
 const PEOPLE={ds_vil_house_poor:4,ds_vil_house_mid:6,ds_vil_house_elder:10,vern_house_poor_c:4,vern_house_mid_a:6,vern_house_mid_b:6,
  vern_house_rich_a:12,ds_jabal_souq_row:5,vern_shops:5,vern_tavern:6,vern_workshop_a:4,vern_workshop_b:4,vern_tannery:5,
  ds_vil_potter_kiln:3,vern_smithy:4,vern_weaver:5,vern_farmhouse:9,ds_jabal_caravanserai:14,vern_caravanserai:10,vern_market:2,
  vern_provisioner:4,vern_bakery:4,ds_jabal_brazier:4,ds_vil_saqiya_well:0,vern_watch_house:4,vern_scribe:3,vern_mill:3,
  ds_vil_compound:3,vern_pens:2,ds_vil_granary:0,vern_silos:0,ds_jabal_bazaar_gate:0,ds_vil_watch_post:0,ds_jabal_hammam_cistern:3,
  ds_vil_shade_loggia:0,vern_apothecary:3,vern_butcher:4,ds_jabal_spice_khan:5};
 const VACANT=.5;
 /* a town of 800 keeps yards and gardens behind its houses: no side-street lots or alleys (Strongbow's rule) */
 const SKIP=['side-street lots, alley entrances','alleys and alley lots'];
 const tune=()=>({
  cell:2.5,rasterHalf:300,maxSlope:.22,exact:true,
  width:{avenue:8,main:6,side:4.5,alley:3,highway:9,lane:3.5},
  lot:{side:2.2,setback:1.4,rear:2.4,inset:1,step:3},
  classes:{manor:[['vern_house_rich_a',0]],rich:[['ds_vil_house_elder',0],['vern_house_mid_b',0]],
   middle:[['ds_vil_house_mid',0],['vern_house_mid_a',0],['vern_house_mid_b',0],['ds_vil_house_mid',0]],
   poor:[['ds_vil_house_poor',0],['ds_vil_house_poor',0],['vern_house_poor_c',0]],
   shop:[['ds_jabal_souq_row',0],['vern_shops',0]],tavern:[['vern_tavern',0]],
   industrial:[['vern_workshop_a',0],['vern_workshop_b',0],['ds_vil_potter_kiln',0]],farm:[['vern_farmhouse',0]]},
  fallback:{manor:'rich',rich:'middle',middle:'poor',shop:'middle',tavern:'shop',industrial:'poor',poor:null,farm:null},
  civic:[{key:'ds_jabal_caravanserai',v:0,near:'north'},{key:'vern_caravanserai',v:0,near:'northwest'},
   {key:'ds_vil_compound',v:0,near:'north'},{key:'vern_pens',v:0,near:'northeast'},{key:'vern_market',v:0,near:'centre'},
   {key:'ds_vil_saqiya_well',v:0,near:'centre'},{key:'vern_provisioner',v:0,near:'centre'},{key:'vern_bakery',v:0,near:'centre'},
   {key:'ds_jabal_brazier',v:0,near:'centre'},{key:'ds_jabal_spice_khan',v:0,near:'centre'},
   {key:'vern_house_rich_a',v:0,near:'east'},{key:'vern_watch_house',v:0,near:'east'},{key:'vern_scribe',v:0,near:'east'},
   {key:'vern_apothecary',v:0,near:'east'},{key:'ds_jabal_hammam_cistern',v:0,near:'centre'},
   {key:'vern_tannery',v:0,near:'southeast'},{key:'vern_weaver',v:0,near:'southeast'},{key:'vern_smithy',v:0,near:'north'},
   {key:'vern_butcher',v:0,near:'southeast'},{key:'vern_mill',v:0,near:'tanks'},{key:'ds_vil_granary',v:0,near:'southwest'},
   {key:'vern_silos',v:0,near:'north'},{key:'ds_vil_shade_loggia',v:0,near:'southwest'},{key:'vern_tavern',v:0,near:'north'}],
  civicSpacing:28,civicJitter:10,
  voidMax:30,voidIters:12,voidBatch:8,sideSpacing:38,sideMax:150,alleyFrac:.2,blindMax:60,interiorDepth:8,interiorRounds:2,
  avenueSnap:28,ringGap:6,verge:4,reach:250,centre:[0,0],mapHalf:300,
  plazaArt:{rich:[],middle:[],poor:[],commerce:[]}});
 const hypot=Math.hypot;
 /* the wall's point at angle a: the MIDDLE of the run there (a gate stands in one run, never on the joint of two) */
 const onWall=a=>{let best=null,bd=1e9;
  for(let i=0;i<ZONE.length;i++){const p=ZONE[i],q=ZONE[(i+1)%ZONE.length],m=[(p[0]+q[0])/2,(p[1]+q[1])/2],pa=Math.atan2(m[1]-CENTRE[1],m[0]-CENTRE[0]),
   d=Math.abs(Math.atan2(Math.sin(pa-a),Math.cos(pa-a)));if(d<bd){bd=d;best=m;}}return best;};
 /* the wall is built where it faces the raiders (north-west round to south-east by the north and east: angles -2.6 .. 0.55)
    and scaffolded elsewhere */
 const builtAt=a=>{const t=Math.atan2(Math.sin(a),Math.cos(a));return t>-2.97&&t<0.62;};
 /* the raiders' side, by a point in the pin's frame: the arc the wall is built on (north and east) */
 const raiderSide=(x,z)=>builtAt(Math.atan2(z-CENTRE[1],x-CENTRE[0]));
 /* a box's corners (ry the core/city way) and a separating-axis test, to drop the few lots core/city lays a hand's breadth into a
    neighbour on a bend (its own note: two on a bend may cross by decimetres) */
 /* ry is a rotation about +y as three.js and Godot take it (core/city 52-city-host-buildings.js: setFromAxisAngle(y, ry)): local x
    (the frontage, w) to (cos, -sin), local z (toward the street, d) to (sin, cos) */
 const cornersOf=r=>{const c=Math.cos(r.ry),s=Math.sin(r.ry),hw=r.w/2,hd=r.d/2;return [[-hw,-hd],[hw,-hd],[hw,hd],[-hw,hd]].map(([u,v])=>[r.x+u*c+v*s,r.z-u*s+v*c]);};
 const crosses=(A,B)=>{const ax=P=>[0,1].map(i=>{const dx=P[i+1][0]-P[i][0],dz=P[i+1][1]-P[i][1],l=hypot(dx,dz)||1;return [-dz/l,dx/l];});
  for(const a of ax(A).concat(ax(B))){const pa=A.map(p=>p[0]*a[0]+p[1]*a[1]),pb=B.map(p=>p[0]*a[0]+p[1]*a[1]);if(Math.max(...pa)<Math.min(...pb)+.25||Math.max(...pb)<Math.min(...pa)+.25)return false;}return true;};
 function make(o){
  const toL=(x,z)=>[x-CENTRE[0],z-CENTRE[1]],toW=(u,v)=>[u+CENTRE[0],v+CENTRE[1]];
  const groundL=(u,v)=>o.ground(u+CENTRE[0],v+CENTRE[1]);
  const zoneL=ZONE.map(p=>toL(p[0],p[1]));
  const gates=GATES.map(g=>{const w=onWall(g.ang);return Object.assign({},g,{x:w[0],z:w[1]});});
  const gateL=g=>toL(g.x,g.z);
  /* the avenues: market to each gate, bent a little (two interior points) so the streets are not ruled lines */
  const avenue=g=>{const p=gateL(g),m=[0,0],k1=[p[0]*.35+p[1]*.06,p[1]*.35-p[0]*.06],k2=[p[0]*.7-p[1]*.04,p[1]*.7+p[0]*.04];
   const end=[p[0]*1.02,p[1]*1.02];return [m,k1,k2,end];};
  const notes=[];
  const steps=[
   {name:'the site and its ground',run(){const R=SL.R=new Raster(TUNE.rasterHalf,TUNE.cell);R.occ.fill(OCC.OUT);
    PLAN.site=[{id:0,name:'Esper inside the wall',role:'zone',poly:zoneL}];PLAN.zone=zoneL;
    const land=KCITY.site.zoneRaster(R,zoneL,{dry:-1e9,maxSlope:TUNE.maxSlope,h:groundL});
    /* the market square kept open (the refugees' tents stand in its lee) */
    const sq=[];for(let i=0;i<20;i++){const a=i/20*2*Math.PI;sq.push([30*Math.cos(a),24*Math.sin(a)]);}R.stampPoly(sq,OCC.HARD,-1);
    /* a 9 m strip inside the wall: the wall walk and its stairs */
    const inner=zoneL.map(p=>{const l=hypot(p[0],p[1]);return [p[0]*(l-9)/l,p[1]*(l-9)/l];});
    for(let i=0;i<zoneL.length;i++){const a=zoneL[i],b=zoneL[(i+1)%zoneL.length],c=inner[(i+1)%zoneL.length],d=inner[i];R.stampPoly([a,b,c,d],OCC.HARD,-1);}
    SL.minSpacing=KCITY.site.minSpacing();SL.note(0,'the oval inside the wall, '+land+' cells');}},
   {name:'landmarks',run(){SL.note(1,'the market square at the centre');}},
   {name:'districts',run(){SL.note(2,'the quarters are by place (rules), not districts');}},
   {name:'avenues',run(){for(const g of gates)SL.addWay('avenue',avenue(g),3,{tag:g.name});SL.note(3,'three avenues to three gates');}},
   {name:'highways',run(){SL.note(4,'the tracks begin at the gates (ground.json tracks)');}},
   {name:'the wall and its gates',run(){PLAN.gates=gates.map(g=>({id:g.id,x:gateL(g)[0],z:gateL(g)[1]}));SL.note(5,'the wall is records (ES_TOWN.wall), its gates on the avenues');}}
  ].concat(KCITY.defaultSteps().slice(6).filter(st=>SKIP.indexOf(st.name)<0));
  const ang=p=>Math.atan2(p[1],p[0]),rOf=p=>hypot(p[0],p[1]);
  const at=(x,z)=>toL(x,z);
  const P={north:at(0,-170),northwest:at(-95,-150),northeast:at(95,-150),centre:[0,0],east:at(150,-30),southeast:at(110,100),
   southwest:at(-125,85),tanks:at(-150,-150)};
  const rules={
   /* rich on the east rise, middling at the centre and north, poor in the old village south-west */
   wealth:p=>{const w=toW(p[0],p[1]),e=clamp((w[0]+120)/420,0,1),sw=clamp((-w[0]+w[1]+60)/360,0,1);
    return clamp(.45+.4*e-.32*sw+.06*slFbm(p[0]/60+3,p[1]/60-1,2),0,1);},
   vacant:(p,rs)=>rs.chance(VACANT),
   near:Object.fromEntries(Object.entries(P).map(([k,q])=>[k,c=>hypot(c.p[0]-q[0],c.p[1]-q[1])]))};
  const Ci=KCITY.create({name:'esper',tune:tune(),seed:o.seed==null?20261129:o.seed,rand:'krand',index:{order:'insertion'},
   ground:{h:groundL},kit:{dims:o.dims},rules,steps});
  Ci.run();
  const PL=Ci.plan;
  const all=PL.lots.filter(L=>L.died==null&&L.bo&&L.key).map((L,n)=>{const w=toW(L.x,L.z);
   return {id:'es.lot.'+n,key:L.key,v:L.v|0,cls:L.cls,civic:!!L.civic,x:w[0],z:w[1],y:groundL(L.x,L.z),ry:L.ry,w:L.w,d:L.d,h:L.h,
    people:PEOPLE[L.key]==null?4:PEOPLE[L.key]};});
  /* keep each lot unless it crosses one kept before it (civic lots first: core/city placed them first) */
  const lots=[],dropped=[],kc=[];
  for(const r of all){const C=cornersOf(r);let hit=null;for(let i=0;i<lots.length;i++)if(hypot(lots[i].x-r.x,lots[i].z-r.z)<(r.w+r.d+lots[i].w+lots[i].d)/2&&crosses(C,kc[i])){hit=lots[i].id;break;}
   if(hit)dropped.push({id:r.id,key:r.key,why:'crosses '+hit});else{lots.push(r);kc.push(C);}}
  /* the serai's east range is fired (the third raid): a flag on the lot the sim and the builder read */
  const serai=lots.find(L=>L.key==='ds_jabal_caravanserai');if(serai)serai.damage={kind:'fired',part:'east range',raid:3};
  const ways=PL.ways.filter(w=>w.died==null).map(w=>({id:'es.way.'+w.id,cls:w.cls,w:w.w,tag:w.tag||'',pts:w.pts.map(p=>toW(p[0],p[1]))}));
  /* the wall: the zone's ring in runs between the gates, each run's stretches built or scaffolded */
  const ring=ZONE.concat([ZONE[0]]),wall=[];
  for(let i=0;i<ring.length-1;i++){const a=ring[i],b=ring[i+1],mid=[(a[0]+b[0])/2,(a[1]+b[1])/2],am=Math.atan2(mid[1]-CENTRE[1],mid[0]-CENTRE[0]);
   const gate=gates.find(g=>hypot(g.x-mid[0],g.z-mid[1])<2);
   wall.push({id:'es.wall.'+i,a:a.slice(),b:b.slice(),built:builtAt(am),gate:gate?gate.id:null,
    ya:o.ground(a[0],a[1]),yb:o.ground(b[0],b[1])});}
  const towers=ZONE.filter((p,i)=>i%6===3).map((p,i)=>({id:'es.tower.'+i,x:p[0],z:p[1],y:o.ground(p[0],p[1]),
   built:builtAt(Math.atan2(p[1]-CENTRE[1],p[0]-CENTRE[0]))}));
  /* outside: the gardens and fields, in rings of plots round the wall where the ground is under the leat (the leat stands at
     about 774 m at the tanks), the burnt band north-east (the second raid); every plot a stable id */
  /* a plot is watered when the leat (ground.json) can reach it by gravity: its ground at least 0.6 m under the leat's water at
     the leat's nearest point (the channels run off the leat downhill), or under the tanks' outfall for the plots south of town */
  const leat=o.leat||[],tracks=o.tracks||[];
  const leatAt=(x,z)=>{let bd=1e18,lv=-1e9;for(const p of leat){const d=hypot(p[0]-x,p[1]-z);if(d<bd){bd=d;lv=p[2];}}return lv;};
  const nearTrack=(x,z)=>tracks.some(T=>{for(let i=1;i<T.length;i++){const a=T[i-1],b=T[i],dx=b[0]-a[0],dz=b[1]-a[1],l2=dx*dx+dz*dz||1e-9,
   t=Math.max(0,Math.min(1,((x-a[0])*dx+(z-a[1])*dz)/l2));if(hypot(x-a[0]-t*dx,z-a[1]-t*dz)<24)return true;}return false;});
  const hj=(i,k,s)=>{let h=(i*73856093^k*19349663^s*83492791)>>>0;h=Math.imul(h^(h>>>13),1274126177)>>>0;return ((h^(h>>>16))&0xffff)/65535;};
  const fields=[];let fi=0;
  for(let ring2=0;ring2<4;ring2++){const r0=1.13+ring2*.2+.03*hj(ring2,0,1);
   for(let k=0;k<36;k++){const a=(k+.35*(hj(ring2,k,2)-.5))/36*2*Math.PI,w=1+.055*Math.sin(3*a+.7)+.035*Math.cos(5*a+1.9);
    const cx=CENTRE[0]+RX*w*r0*Math.cos(a),cz=CENTRE[1]+RZ*w*r0*Math.sin(a);
    const gh=o.ground(cx,cz);if(gh>leatAt(cx,cz)-.6)continue;   /* the leat cannot reach it: no garden */
    if(gates.some(g=>hypot(g.x-cx,g.z-cz)<40)||nearTrack(cx,cz))continue;
    const t=Math.atan2(Math.sin(a),Math.cos(a)),burnt=ring2>0&&t>-1.3&&t<0.15;
    const crop=ring2===0?'dates':ring2===1?(k%3?'dates':'fodder'):(k%2?'grain':'fodder');
    fields.push({id:'es.field.'+(fi++),x:cx,z:cz,y:gh,ry:-a+Math.PI/2+.22*(hj(ring2,k,3)-.5),w:30+14*hj(ring2,k,4),d:24+10*hj(ring2,k,5),crop,burnt});}}
  /* the extras: the caravan halt outside the north gate, the refugees' tents in the market's lee, the watch-tower on the rise,
     the tanks at the leat's end */
  const north=gates[0];
  const extras=[{id:'es.halt',kind:'halt',key:'tn-camp-halt',x:north.x+18,z:north.z-70,ry:0},
   {id:'es.tanks',kind:'tanks',x:-260,z:-300,r:16,note:'the leat ends here: ground.json leat.tank'},
   {id:'es.rise.tower',kind:'watch',key:'ds_vil_watch_post',x:2043,z:-4009,ry:0,note:'the +121 m rise 4.5 km NNE'}];
  for(let i=0;i<9;i++){const a=Math.PI*.15+i*.21;extras.push({id:'es.refugee.'+i,kind:'refugee-tent',key:i%3?'tent-bayt-small':'tent-hide-wedge',
   x:CENTRE[0]+38*Math.cos(a),z:CENTRE[1]+31*Math.sin(a),ry:a+Math.PI/2,people:5});}
  for(const e of extras)e.y=o.ground(e.x,e.z);
  const census={buildings:lots.length,people:0,byKey:{},refugees:extras.filter(e=>e.kind==='refugee-tent').reduce((n,e)=>n+e.people,0)};
  for(const L of lots){census.people+=L.people;census.byKey[L.key]=(census.byKey[L.key]||0)+1;}
  census.permanent=census.people+census.refugees;
  return {lots,ways,wall,towers,gates:gates.map(g=>({id:g.id,name:g.name,x:g.x,z:g.z,y:o.ground(g.x,g.z),to:g.to,role:g.role})),
   fields,extras,census,dropped,notes:PL.notes||notes,centre:CENTRE,zone:ZONE};
 }
 return {make,PEOPLE,ZONE,GATES,CENTRE,raiderSide};
})();
