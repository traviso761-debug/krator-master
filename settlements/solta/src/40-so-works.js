// ================================================================= SOLTA — the Train of Jabal's salt works (records; draws nothing)
// [G data] Stage S0 (settlements/solta/PLAN.md section 4): the works yard on the rise, laid on core/city (one instance,
// KCITY.create, rand 'krand') from the Dasri kit, and the works outside it (the pans' sheds, wells and ricks, the loading
// yard, the quarry) as records at the places the ground bake gives (godot/data/solta/ground.json: the pans are earthworks,
// so the ground bake lays them). Nothing here touches the browser: bake_solta.js runs it in node and writes
// godot/data/solta/solta-laid.json, which Godot builds.
//
// THE FRAME   metres east (x) and south (z) of the works yard (scale model px 1169,1149), the frame of ground.json.
// THE ZONE    an oval round the yard's pad (ZONE); the yard is unwalled: the qasr and its burj are the only defence.
// THE STREETS three avenues from the cistern to the three ways out: the pans (south-west), the loading yard on the
//             highway (south), the quarry (east); core/city's steps 6-12 for the rest.
// THE PARTS   by place (the civic `near` scorers): the qasr on the rise's crown north-east, the barracks west toward the
//             pans, the sheds and the warehouse south on the track, the kilns east (downwind), the cistern in the middle.
//
// SO_WORKS.make({dims, ground, meta}) -> {lots, ways, extras, census, notes}: dims(key, v) -> {w, d, h} the kit's boxes,
// ground(x, z) the baked heights, meta the ground bake's ground.json. Every record keyed by a stable id 'so.*'.
var SO_WORKS=(function(){
 const CENTRE=[0,0],RX=150,RZ=125;
 const ZONE=(()=>{const out=[];for(let i=0;i<60;i++){const a=i/60*2*Math.PI,w=1+.05*Math.sin(3*a+1.3)+.03*Math.cos(5*a+.4);
   out.push([CENTRE[0]+RX*w*Math.cos(a),CENTRE[1]+RZ*w*Math.sin(a)]);}return out;})();
 /* the ways out (angle from the centre, x east, z south): where the avenues leave the zone */
 const EXITS=[{id:'so.exit.pans',name:'the pans road',ang:Math.PI*0.62,to:'pans'},
  {id:'so.exit.loading',name:'the salt road',ang:Math.PI*0.42,to:'loading'},
  {id:'so.exit.quarry',name:'the quarry track',ang:0.0,to:'quarry'}];
 /* the people a building holds (PLAN.md section 4: 220 in the works' households, 30 in the qasr, 150 seasonal rakers) */
 const PEOPLE={ds_vil_house_poor:4,ds_vil_house_mid:6,ds_vil_house_elder:10,ds_vil_oasis_qasr:30,ds_jabal_caravanserai:60,
  ds_vil_shade_loggia:10,ds_jabal_salt_warehouse:0,ds_vil_granary:0,ds_vil_potter_kiln:2,ds_jabal_hammam_cistern:3,
  ds_vil_compound:4,ds_vil_watch_post:0,ds_jabal_souq_row:2,ds_jabal_brazier:2};
 /* the seasonal: the barracks' people are the Train's rakers, here days 300-90 only (the sim reads it) */
 const SEASONAL={ds_jabal_caravanserai:true,ds_vil_shade_loggia:true};
 /* a works yard of 220 keeps its yards, stacks and beasts' pens between the houses: most of what core/city would lay as
    houses is left open */
 const VACANT=.62;
 const SKIP=['side-street lots, alley entrances','alleys and alley lots'];
 const tune=()=>({
  cell:2.5,rasterHalf:260,maxSlope:.2,exact:true,
  width:{avenue:9,main:6,side:4.5,alley:3,highway:9,lane:3.5},
  lot:{side:2.4,setback:1.6,rear:2.6,inset:1,step:3},
  classes:{manor:[['ds_vil_house_elder',0]],rich:[['ds_vil_house_elder',0],['ds_vil_house_mid',0]],
   middle:[['ds_vil_house_mid',0],['ds_vil_house_mid',0],['ds_vil_house_poor',0]],
   poor:[['ds_vil_house_poor',0],['ds_vil_house_poor',0],['ds_vil_house_mid',0]],
   /* the Train's own store and cookhouse are the civic ones: what core/city would make shops are houses here */
   shop:[['ds_vil_house_poor',0]],tavern:[['ds_vil_house_mid',0]],
   industrial:[['ds_vil_potter_kiln',0],['ds_vil_compound',0]],farm:[['ds_vil_compound',0]]},
  fallback:{manor:'rich',rich:'middle',middle:'poor',shop:'middle',tavern:'shop',industrial:'poor',poor:null,farm:null},
  civic:[{key:'ds_vil_oasis_qasr',v:0,near:'crown'},{key:'ds_vil_watch_post',v:0,near:'crown'},
   {key:'ds_jabal_hammam_cistern',v:0,near:'centre'},
   {key:'ds_jabal_caravanserai',v:0,near:'west'},{key:'ds_jabal_caravanserai',v:0,near:'southwest'},
   {key:'ds_vil_shade_loggia',v:0,near:'west'},{key:'ds_vil_shade_loggia',v:0,near:'southwest'},{key:'ds_vil_shade_loggia',v:0,near:'west'},
   {key:'ds_jabal_salt_warehouse',v:0,near:'south'},{key:'ds_jabal_salt_warehouse',v:0,near:'south'},
   {key:'ds_vil_granary',v:0,near:'south'},{key:'ds_vil_granary',v:0,near:'centre'},
   {key:'ds_vil_potter_kiln',v:0,near:'east'},{key:'ds_vil_potter_kiln',v:0,near:'east'},{key:'ds_vil_potter_kiln',v:0,near:'east'},
   {key:'ds_vil_compound',v:0,near:'southeast'},{key:'ds_jabal_brazier',v:0,near:'centre'},{key:'ds_jabal_souq_row',v:0,near:'centre'}],
  civicSpacing:22,civicJitter:8,
  voidMax:30,voidIters:12,voidBatch:8,sideSpacing:36,sideMax:140,alleyFrac:.2,blindMax:60,interiorDepth:8,interiorRounds:2,
  avenueSnap:26,ringGap:6,verge:4,reach:220,centre:[0,0],mapHalf:260,
  plazaArt:{rich:[],middle:[],poor:[],commerce:[]}});
 const hypot=Math.hypot;
 const onZone=a=>{let best=null,bd=1e9;
  for(let i=0;i<ZONE.length;i++){const p=ZONE[i],q=ZONE[(i+1)%ZONE.length],m=[(p[0]+q[0])/2,(p[1]+q[1])/2],pa=Math.atan2(m[1]-CENTRE[1],m[0]-CENTRE[0]),
   d=Math.abs(Math.atan2(Math.sin(pa-a),Math.cos(pa-a)));if(d<bd){bd=d;best=m;}}return best;};
 /* ry about +y as Godot takes it (core/city 52-city-host-buildings.js); the box's corners and a separating-axis test (Esper's) */
 const cornersOf=r=>{const c=Math.cos(r.ry),s=Math.sin(r.ry),hw=r.w/2,hd=r.d/2;return [[-hw,-hd],[hw,-hd],[hw,hd],[-hw,hd]].map(([u,v])=>[r.x+u*c+v*s,r.z-u*s+v*c]);};
 const crosses=(A,B)=>{const ax=P=>[0,1].map(i=>{const dx=P[i+1][0]-P[i][0],dz=P[i+1][1]-P[i][1],l=hypot(dx,dz)||1;return [-dz/l,dx/l];});
  for(const a of ax(A).concat(ax(B))){const pa=A.map(p=>p[0]*a[0]+p[1]*a[1]),pb=B.map(p=>p[0]*a[0]+p[1]*a[1]);if(Math.max(...pa)<Math.min(...pb)+.25||Math.max(...pb)<Math.min(...pa)+.25)return false;}return true;};
 /* an integer hash in [0, 1) (no Math.sin hashes: CLAUDE.md) */
 const hj=(i,k,s)=>{let h=(i*73856093^k*19349663^s*83492791)>>>0;h=Math.imul(h^(h>>>13),1274126177)>>>0;return ((h^(h>>>16))&0xffff)/65535;};
 function make(o){
  const groundL=(u,v)=>o.ground(u+CENTRE[0],v+CENTRE[1]);
  const exits=EXITS.map(g=>{const w=onZone(g.ang);return Object.assign({},g,{x:w[0],z:w[1]});});
  const avenue=g=>{const p=[g.x,g.z],k1=[p[0]*.35+p[1]*.05,p[1]*.35-p[0]*.05],k2=[p[0]*.7-p[1]*.03,p[1]*.7+p[0]*.03];
   return [[0,0],k1,k2,[p[0]*1.04,p[1]*1.04]];};
  const steps=[
   {name:'the site and its ground',run(){const R=SL.R=new Raster(TUNE.rasterHalf,TUNE.cell);R.occ.fill(OCC.OUT);
    PLAN.site=[{id:0,name:'the works yard',role:'zone',poly:ZONE}];PLAN.zone=ZONE;
    const land=KCITY.site.zoneRaster(R,ZONE,{dry:-1e9,maxSlope:TUNE.maxSlope,h:groundL});
    /* the cistern's paved apron kept open: its catchment (the roofs feed it too) */
    const ap=[];for(let i=0;i<20;i++){const a=i/20*2*Math.PI;ap.push([34*Math.cos(a),26*Math.sin(a)]);}R.stampPoly(ap,OCC.HARD,-1);
    SL.minSpacing=KCITY.site.minSpacing();SL.note(0,'the oval round the yard, '+land+' cells');}},
   {name:'landmarks',run(){SL.note(1,'the cistern and its apron at the centre');}},
   {name:'districts',run(){SL.note(2,'the parts are by place (rules), not districts');}},
   {name:'avenues',run(){for(const g of exits)SL.addWay('avenue',avenue(g),3,{tag:g.name});SL.note(3,'three avenues to the three ways out');}},
   {name:'highways',run(){SL.note(4,'the tracks begin at the ways out (ground.json tracks)');}},
   {name:'the wall and its gates',run(){PLAN.gates=exits.map(g=>({id:g.id,x:g.x,z:g.z}));SL.note(5,'no wall: the qasr is the defence');}}
  ].concat(KCITY.defaultSteps().slice(6).filter(st=>SKIP.indexOf(st.name)<0));
  const P={crown:[80,-60],centre:[0,0],west:[-105,-10],southwest:[-80,70],south:[10,95],east:[112,10],southeast:[80,78]};
  const rules={
   /* the clerks and the foremen nearer the qasr; the carters and the kiln men south and east */
   wealth:p=>clamp(.42+.35*clamp((p[0]-p[1]+40)/320,0,1)+.05*slFbm(p[0]/60+7,p[1]/60-2,2),0,1),
   vacant:(p,rs)=>rs.chance(VACANT),
   near:Object.fromEntries(Object.entries(P).map(([k,q])=>[k,c=>hypot(c.p[0]-q[0],c.p[1]-q[1])]))};
  const Ci=KCITY.create({name:'solta',tune:tune(),seed:o.seed==null?20261130:o.seed,rand:'krand',index:{order:'insertion'},
   ground:{h:groundL},kit:{dims:o.dims},rules,steps});
  Ci.run();
  const PL=Ci.plan;
  const all=PL.lots.filter(L=>L.died==null&&L.bo&&L.key).map((L,n)=>({id:'so.lot.'+n,key:L.key,v:L.v|0,cls:L.cls,civic:!!L.civic,
   x:L.x+CENTRE[0],z:L.z+CENTRE[1],y:groundL(L.x,L.z),ry:L.ry,w:L.w,d:L.d,h:L.h,people:PEOPLE[L.key]==null?4:PEOPLE[L.key],
   seasonal:!!SEASONAL[L.key]}));
  const lots=[],dropped=[],kc=[];
  for(const r of all){const C=cornersOf(r);let hit=null;for(let i=0;i<lots.length;i++)if(hypot(lots[i].x-r.x,lots[i].z-r.z)<(r.w+r.d+lots[i].w+lots[i].d)/2&&crosses(C,kc[i])){hit=lots[i].id;break;}
   if(hit)dropped.push({id:r.id,key:r.key,why:'crosses '+hit});else{lots.push(r);kc.push(C);}}
  /* the roles the sim reads: the barracks, the qasr, the sheds, the kilns, the cistern */
  const ROLE={ds_vil_oasis_qasr:'qasr',ds_vil_watch_post:'burj',ds_jabal_caravanserai:'barracks',ds_vil_shade_loggia:'barracks',
   ds_jabal_salt_warehouse:'warehouse',ds_vil_granary:'granary',ds_vil_potter_kiln:'kiln',ds_jabal_hammam_cistern:'cistern',
   ds_vil_compound:'pens',ds_jabal_souq_row:'stalls',ds_jabal_brazier:'cookhouse'};
  for(const L of lots)L.role=ROLE[L.key]||(L.people>0?'house':'');
  /* the two warehouses: the first the halite's, the second the gypsum's */
  lots.filter(L=>L.key==='ds_jabal_salt_warehouse').forEach((L,i)=>{L.holds=i===0?'salt':'gypsum';});
  const ways=PL.ways.filter(w=>w.died==null).map(w=>({id:'so.way.'+w.id,cls:w.cls,w:w.w,tag:w.tag||'',pts:w.pts.map(p=>[p[0]+CENTRE[0],p[1]+CENTRE[1]])}));
  /* OUTSIDE (the ground bake's places): the pans' sheds at the causeway's east head, the brine wells' saqiyas, the ricks
     on the causeway, the loading yard on the highway, the quarry's shed and face */
  const M=o.meta,pans=M.pans,cz=(pans.causeway[0]+pans.causeway[1])/2,fx1=pans.field[2];
  const extras=[];
  extras.push({id:'so.pans.shed.0',kind:'salt-shed',key:'ds_vil_salt_shed',x:fx1+30,z:cz-14,ry:Math.PI/2,role:'pan-shed'});
  extras.push({id:'so.pans.shed.1',kind:'salt-shed',key:'ds_vil_salt_shed',x:fx1+30,z:cz+14,ry:Math.PI/2,role:'pan-shed'});
  extras.push({id:'so.pans.loggia',kind:'shade',key:'ds_vil_shade_loggia',x:fx1+52,z:cz,ry:Math.PI/2,role:'pan-shade'});
  /* the brine wells: Godot puts the Dasri saqiya rig on each (krator/hero_station_rig.gd, dasri_saqiya_salt_rake_rig), not a kit piece */
  for(const w of pans.wells)extras.push({id:w.id,kind:'brine-well',station:'dasri_saqiya_salt_rake_rig',x:w.x,z:w.z-4,ry:0,feeds:w.feeds,role:'well'});
  /* the ricks: conical heaps of raked salt along the causeway's two shoulders, one by each crystalliser's gate */
  const crys=pans.ponds.filter(p=>p.role==='crystalliser');
  for(const p of crys){if(p.row!==1&&p.row!==2)continue;const x=(p.x0+p.x1)/2+(hj(p.col,p.row,7)-.5)*30,side=p.row===1?-1:1;
   extras.push({id:'so.rick.'+p.id.slice(8),kind:'rick',x,z:cz+side*4.2,r:2.2+1.3*hj(p.col,p.row,8),h:1.6+.9*hj(p.col,p.row,9),pond:p.id});}
  extras.push({id:'so.loading.pens',kind:'pens',key:'ds_vil_compound',x:M.loading.x,z:M.loading.z-34,ry:0,role:'loading'});
  extras.push({id:'so.loading.store',kind:'store',key:'ds_vil_granary',x:M.loading.x+30,z:M.loading.z-30,ry:0,role:'loading'});
  extras.push({id:'so.loading.yard',kind:'loading-yard',x:M.loading.x,z:M.loading.z-12,w:56,d:22,role:'loading',
   ports:[{to:'trade.solta.jabal',bearing:90},{to:'trade.solta.arcology',bearing:270}]});
  extras.push({id:'so.quarry.face',kind:'quarry-face',x:M.quarry.x,z:M.quarry.z,w:60,d:18,depth:6,ry:-.35,ore:'halite',role:'quarry'});
  extras.push({id:'so.quarry.shed',kind:'shed',key:'ds_vil_salt_shed',x:M.quarry.x-70,z:M.quarry.z+26,ry:-.35,role:'quarry'});
  for(const e of extras)e.y=o.ground(e.x,e.z);
  const census={buildings:lots.length,people:0,seasonal:0,byKey:{},byRole:{}};
  for(const L of lots){if(L.seasonal)census.seasonal+=L.people;else census.people+=L.people;census.byKey[L.key]=(census.byKey[L.key]||0)+1;
   if(L.role)census.byRole[L.role]=(census.byRole[L.role]||0)+L.people;}
  census.total=census.people+census.seasonal;
  return {lots,ways,exits:exits.map(g=>({id:g.id,name:g.name,x:g.x,z:g.z,y:o.ground(g.x,g.z),to:g.to})),
   extras,census,dropped,notes:PL.notes||[],centre:CENTRE,zone:ZONE};
 }
 return {make,PEOPLE,ZONE,EXITS,CENTRE};
})();
