// ================================================================= JABAL — the Sheikhdom's seat (records; draws nothing)
// [G data] settlements/jabal/PLAN.md sections 3-4: the walled city of 15,000 on the fan's rise above the Hmm delta, laid out on
// core/city (one instance, KCITY.create, rand 'krand') and built from the Dasri kit's urban register (kits/dasri ds_jabal_*,
// with its village register for the yards and the river quarter). Nothing here touches the browser: bake_jabal.js runs it in
// node and writes godot/data/jabal/jabal-laid.json, which Godot builds.
//
// THE FRAME    metres east (x) and south (z) of the souq (scale model px 1224.665,1150.75), the frame of
//              godot/data/jabal/ground.json; the pin is at (670, -3500).
// THE WALL     an egg 1,440 m east to west, 470 m deep north of the souq and 540 m south (the same formula as
//              tools/bake_ground.py wall_r: the test holds them together), round the upper city and the souq; three gates:
//              Bab al-Jabal NW (the salt road), Bab al-Nahr NE (the causeway to the Hmm bridge), the postern S (the fan).
//              THE CITADEL on the rise's crown inside the wall's south-west, its own ring and its own gate.
// THE ZONE     the wall's egg and three lobes outside it, joined by the outer road: the Train's yards NW outside Bab al-Jabal,
//              the river quarter SE toward the levee, the kilns NE outside Bab al-Nahr. The wall's line is held open (no lot
//              stands on it) and crossed only at the gates.
// THE QUARTERS by place (JB_CITY.quarter): citadel, souq, upper (the rise's north face), tower (the tower-house quarters),
//              yards, river, kilns; each has its own class tables.
//
// JB_CITY.make({dims, ground, meta}) -> {lots, ways, wall, towers, gates, fields, extras, census, notes}: dims(key, v) ->
// {w, d, h} the kit's boxes (kits/kits-manifest.json in node; the native pieces' boxes added by jb-load.js), ground(x, z) the
// baked heights, meta the ground bake's ground.json. Every record keyed by a stable id 'jb.*'.
var JB_CITY=(function(){
 const WRX=600,WRZN=390,WRZS=450,NW=96;
 const CITADEL=[-300,330],CIT_R=85;
 /* the wall's radius at bearing a (x east, z south): tools/bake_ground.py wall_r */
 const wallR=a=>{const w=1+.04*Math.sin(3*a+1.1)+.025*Math.cos(5*a+.4),rz=Math.sin(a)<0?WRZN:WRZS;return w*WRX*rz/Math.hypot(rz*Math.cos(a),WRX*Math.sin(a));};
 const WALL=(()=>{const out=[];for(let i=0;i<NW;i++){const a=2*Math.PI*i/NW,r=wallR(a);out.push([r*Math.cos(a),r*Math.sin(a)]);}return out;})();
 /* the lobes outside the wall: bearing, reach past the wall (m), spread (rad) */
 const LOBES={yards:{a:-2.36,add:260,s:.22},river:{a:.86,add:340,s:.11},kilns:{a:-.62,add:160,s:.14}};
 const OUTER=60;                     /* the outer road's band all round the wall */
 const angD=(a,b)=>Math.abs(Math.atan2(Math.sin(a-b),Math.cos(a-b)));
 const lobe=a=>{let m=0;for(const k in LOBES){const L=LOBES[k];m=Math.max(m,L.add*Math.exp(-.5*Math.pow(angD(a,L.a)/L.s,2)));}return m;};
 const ZONE=(()=>{const out=[];for(let i=0;i<128;i++){const a=2*Math.PI*i/128,r=wallR(a)+OUTER+lobe(a);out.push([r*Math.cos(a),r*Math.sin(a)]);}return out;})();
 /* the gates: where the avenues cross the wall (bearing from the souq) */
 const GATES=[{id:'jb.gate.jabal',name:'Bab al-Jabal',ang:-2.36,to:'jabal',role:'serai',port:{bearing:310,trade:['trade.solta.jabal','trade.jabal.mantis']}},
  {id:'jb.gate.nahr',name:'Bab al-Nahr',ang:-.80,to:'nahr',role:'fields'},
  {id:'jb.gate.postern',name:'the postern',ang:1.75,to:'postern',role:'fields'}];
 const rOf=(x,z)=>Math.hypot(x,z)/wallR(Math.atan2(z,x));
 const quarter=(x,z)=>{
  if(Math.hypot(x-CITADEL[0],z-CITADEL[1])<CIT_R+12)return 'citadel';
  const a=Math.atan2(z,x);
  if(rOf(x,z)>1){let best='yards',bd=9;for(const k in LOBES){const d=angD(a,LOBES[k].a)/LOBES[k].s;if(d<bd){bd=d;best=k;}}return best;}
  if(Math.hypot(x,z)<190)return 'souq';
  if(Math.hypot(x-CITADEL[0],z-CITADEL[1])<300&&z>-50)return 'upper';
  return 'tower';};
 const QUARTERS=['citadel','souq','upper','tower','yards','river','kilns'];
 /* the blueprint's census by district (openworld/catch-bowl/PLAN-BLUEPRINTS.md section 2) */
 const WANT={citadel:800,upper:2000,souq:1500,tower:8500,yards:1400,river:500,kilns:300};
 /* the people a building holds: a tower-house a household a floor-pair, the rich ones their servants and clerks (Mantis's
    figures for the same pieces, so the Bowl's two Dasri cities count alike) */
 const PEOPLE={ds_jabal_house_poor:14,ds_jabal_house_mid:20,ds_jabal_house_rich:28,ds_jabal_corner_tower:22,ds_jabal_mansion_stepped:36,
  ds_jabal_souq_row:8,ds_jabal_bakery:6,ds_jabal_brazier:6,ds_jabal_weaver_dyer:10,ds_jabal_spice_khan:8,ds_jabal_caravanserai:24,
  ds_jabal_salt_warehouse:2,ds_jabal_hammam_cistern:4,ds_jabal_call_tower:2,ds_jabal_rock_palace:90,ds_jabal_bazaar_gate:4,
  ds_mod_jabal_poor:16,ds_mod_jabal_mid:22,ds_mod_jabal_rich:30,ds_mod_vil_poor:9,ds_mod_vil_mid:13,ds_mod_vil_rich:18,ds_mod_caravan_mix:20,
  ds_vil_house_poor:8,ds_vil_house_mid:12,ds_vil_house_elder:18,ds_vil_compound:16,ds_vil_granary:0,ds_vil_shade_loggia:0,
  ds_vil_saqiya_well:0,ds_vil_salt_shed:4,ds_vil_potter_kiln:5,ds_vil_watch_post:2,ds_vil_oasis_qasr:30,
  jb_mosque:2,jb_birka:0,jb_barracks:60};
 /* the native pieces (godot/jabal: no kit piece exists; the owner, 2026-12-21): their boxes, which jb-load.js adds to dims */
 const NATIVE={jb_mosque:{w:40,d:34,h:9},jb_birka:{w:28,d:20,h:1},jb_barracks:{w:30,d:14,h:7}};
 const VACANT={citadel:.1,souq:.06,upper:.2,tower:.08,yards:.22,river:.24,kilns:.35};
 /* the Dasri kit's modular houses (ds_mod_*, 24 seeds a piece) are left out, as in Esper and Mantis: their seeds would
    put 120 prototypes and 700 MB in Jabal's subset pack */
 const Q=(q,o)=>Object.fromEntries(Object.entries(o).map(([k,v])=>[q+'.'+k,v.map(key=>[key,0])]));
 const CLASSES=Object.assign(
  /* the standard names are the tower quarters' (core/city reads 'middle' for its spacing rule and 'rich' for a civic lot's fallback) */
  {manor:[['ds_jabal_house_rich',0]],rich:[['ds_jabal_house_mid',0],['ds_jabal_corner_tower',0]],
   middle:[['ds_jabal_house_mid',0],['ds_jabal_house_poor',0]],
   poor:[['ds_jabal_house_poor',0],['ds_jabal_house_poor',1]],
   shop:[['ds_jabal_souq_row',0],['ds_jabal_bakery',0]],tavern:[['ds_jabal_brazier',0]],
   industrial:[['ds_jabal_weaver_dyer',0],['ds_jabal_brazier',0]],farm:[['ds_vil_compound',0]]},
  Q('tower',{manor:['ds_jabal_house_rich','ds_jabal_corner_tower'],rich:['ds_jabal_house_mid','ds_jabal_corner_tower'],
   middle:['ds_jabal_house_mid','ds_jabal_house_poor','ds_jabal_house_mid'],
   poor:['ds_jabal_house_poor','ds_jabal_house_poor'],
   shop:['ds_jabal_souq_row','ds_jabal_bakery'],tavern:['ds_jabal_brazier'],industrial:['ds_jabal_weaver_dyer','ds_jabal_weaver_dyer','ds_jabal_brazier']}),
  Q('souq',{manor:['ds_jabal_house_rich','ds_jabal_spice_khan'],rich:['ds_jabal_souq_row','ds_jabal_house_mid'],
   middle:['ds_jabal_souq_row','ds_jabal_house_mid','ds_jabal_bakery'],poor:['ds_jabal_souq_row','ds_jabal_house_poor'],
   shop:['ds_jabal_souq_row','ds_jabal_souq_row','ds_jabal_bakery'],tavern:['ds_jabal_brazier'],industrial:['ds_jabal_weaver_dyer','ds_jabal_brazier']}),
  Q('upper',{manor:['ds_jabal_mansion_stepped','ds_jabal_house_rich'],rich:['ds_jabal_house_rich','ds_jabal_mansion_stepped'],
   middle:['ds_jabal_house_mid','ds_jabal_house_rich'],poor:['ds_jabal_house_mid','ds_jabal_house_poor'],
   shop:['ds_jabal_spice_khan','ds_jabal_souq_row'],tavern:['ds_jabal_brazier'],industrial:['ds_jabal_house_mid']}),
  Q('citadel',{manor:['ds_jabal_corner_tower'],rich:['ds_jabal_corner_tower','ds_jabal_house_rich'],middle:['ds_jabal_house_mid'],
   poor:['ds_jabal_house_mid'],shop:['ds_jabal_house_mid'],tavern:['ds_jabal_bakery'],industrial:['ds_jabal_brazier']}),
  Q('yards',{manor:['ds_vil_house_elder'],rich:['ds_vil_house_elder','ds_vil_house_mid'],
   middle:['ds_vil_house_mid','ds_vil_compound'],poor:['ds_vil_house_poor','ds_vil_house_poor'],
   shop:['ds_jabal_souq_row','ds_jabal_brazier'],tavern:['ds_jabal_brazier'],industrial:['ds_vil_compound','ds_jabal_salt_warehouse','ds_vil_compound','ds_vil_granary']}),
  Q('river',{manor:['ds_vil_house_elder'],rich:['ds_vil_house_elder','ds_vil_house_mid'],middle:['ds_vil_house_mid','ds_vil_house_poor'],
   poor:['ds_vil_house_poor','ds_vil_house_poor','ds_vil_house_mid'],shop:['ds_jabal_weaver_dyer'],tavern:['ds_jabal_brazier'],
   industrial:['ds_jabal_weaver_dyer','ds_vil_compound','ds_vil_shade_loggia']}),
  Q('kilns',{manor:['ds_vil_potter_kiln'],rich:['ds_vil_potter_kiln','ds_vil_compound'],middle:['ds_vil_potter_kiln','ds_vil_shade_loggia'],
   poor:['ds_vil_potter_kiln','ds_vil_compound'],shop:['ds_vil_shade_loggia'],tavern:['ds_vil_potter_kiln'],industrial:['ds_vil_potter_kiln','ds_vil_compound','ds_vil_shade_loggia']}));
 const FALLBACK=(()=>{const base={manor:'rich',rich:'middle',middle:'poor',shop:'middle',tavern:'shop',industrial:'poor',poor:null,farm:null},out=Object.assign({},base);
  for(const q of QUARTERS)for(const k of Object.keys(base))if(k!=='farm')out[q+'.'+k]=base[k]==null?null:q+'.'+base[k];return out;})();
 const tune=()=>({
  cell:2.5,rasterHalf:1400,maxSlope:.24,exact:true,
  width:{avenue:8,main:5.5,side:4,alley:2.6,highway:9,lane:3.5},
  lot:{side:1.2,setback:.8,rear:1.6,inset:1,step:3},
  classes:CLASSES,fallback:FALLBACK,
  civic:[
   /* the citadel (the Rock-Palace and the guard's barracks are set by hand: JB_CITY.make HAND), its towers and the call tower; the guard's barracks */
   {key:'ds_jabal_call_tower',v:0,near:'citadel'},
   {key:'ds_jabal_corner_tower',v:0,near:'citadel'},{key:'ds_jabal_corner_tower',v:0,near:'citadel'},
   /* the souq: the mosque and its call tower, the hammam over its birka, the souq rows, the samsarah, the bakers and the smiths */
   {key:'jb_mosque',v:0,near:'souq'},{key:'ds_jabal_call_tower',v:0,near:'mosque'},{key:'ds_jabal_hammam_cistern',v:0,near:'souq'},
   {key:'ds_jabal_souq_row',v:0,near:'souq'},{key:'ds_jabal_souq_row',v:0,near:'souq'},{key:'ds_jabal_souq_row',v:0,near:'souq'},
   {key:'ds_jabal_souq_row',v:0,near:'souq'},{key:'ds_jabal_souq_row',v:0,near:'souq'},{key:'ds_jabal_souq_row',v:0,near:'souq'},
   {key:'ds_jabal_spice_khan',v:0,near:'upper'},{key:'ds_jabal_bakery',v:0,near:'souq'},{key:'ds_jabal_brazier',v:0,near:'souq'},
   /* inside Bab al-Jabal: the two funduqs and the Train's wakala */
   {key:'ds_jabal_caravanserai',v:0,near:'funduq'},{key:'ds_jabal_caravanserai',v:0,near:'funduq'},{key:'ds_jabal_salt_warehouse',v:0,near:'funduq'},
   /* the birkas at the rise's foot (the city's own catchment), a second hammam in the tower quarters */
   {key:'jb_birka',v:0,near:'birkaw'},{key:'jb_birka',v:0,near:'birkae'},{key:'ds_jabal_hammam_cistern',v:0,near:'towere'},
   {key:'ds_jabal_call_tower',v:0,near:'towere'},{key:'ds_jabal_call_tower',v:0,near:'towerw'},
   /* the Train's yards: its caravanserai, the salt stores, the pens, the granary for the beasts' fodder */
   {key:'ds_jabal_caravanserai',v:0,near:'yards'},{key:'ds_jabal_salt_warehouse',v:0,near:'yards'},{key:'ds_jabal_salt_warehouse',v:0,near:'yards'},
   {key:'ds_vil_compound',v:0,near:'yards'},{key:'ds_vil_compound',v:0,near:'yards'},{key:'ds_vil_granary',v:0,near:'yards'},
   /* the river quarter: the intakes' saqiyas, the dyers' and tanners' loggias */
   {key:'ds_vil_saqiya_well',v:0,near:'river'},{key:'ds_vil_saqiya_well',v:0,near:'river'},{key:'ds_vil_shade_loggia',v:0,near:'river'},
   /* the kilns outside Bab al-Nahr: the brick-fields */
   {key:'ds_vil_potter_kiln',v:0,near:'kilns'},{key:'ds_vil_potter_kiln',v:0,near:'kilns'},{key:'ds_vil_potter_kiln',v:0,near:'kilns'}],
  civicSpacing:20,civicJitter:8,
  voidMax:30,voidIters:14,voidBatch:8,sideSpacing:30,sideMax:140,alleyFrac:.3,blindMax:60,interiorDepth:7,interiorRounds:2,
  avenueSnap:26,ringGap:6,verge:4,reach:1300,centre:[0,0],mapHalf:1400,
  plazaArt:{rich:[],middle:[],poor:[],commerce:[]}});
 const hypot=Math.hypot;
 const onWall=a=>{let best=null,bd=1e9;
  for(let i=0;i<WALL.length;i++){const p=WALL[i],q=WALL[(i+1)%WALL.length],m=[(p[0]+q[0])/2,(p[1]+q[1])/2],d=angD(Math.atan2(m[1],m[0]),a);if(d<bd){bd=d;best=m;}}return best;};
 const cornersOf=r=>{const c=Math.cos(r.ry),s=Math.sin(r.ry),hw=r.w/2,hd=r.d/2;return [[-hw,-hd],[hw,-hd],[hw,hd],[-hw,hd]].map(([u,v])=>[r.x+u*c+v*s,r.z-u*s+v*c]);};
 const crosses=(A,B,slack)=>{const ax=P=>[0,1].map(i=>{const dx=P[i+1][0]-P[i][0],dz=P[i+1][1]-P[i][1],l=hypot(dx,dz)||1;return [-dz/l,dx/l];});
  for(const a of ax(A).concat(ax(B))){const pa=A.map(p=>p[0]*a[0]+p[1]*a[1]),pb=B.map(p=>p[0]*a[0]+p[1]*a[1]);if(Math.max(...pa)<Math.min(...pb)+slack||Math.max(...pb)<Math.min(...pa)+slack)return false;}return true;};
 const hj=(i,k,s)=>{let h=(i*73856093^k*19349663^s*83492791)>>>0;h=Math.imul(h^(h>>>13),1274126177)>>>0;return ((h^(h>>>16))&0xffff)/65535;};
 const segD=(x,z,a,b)=>{const dx=b[0]-a[0],dz=b[1]-a[1],l2=dx*dx+dz*dz||1e-9,t=Math.max(0,Math.min(1,((x-a[0])*dx+(z-a[1])*dz)/l2));return hypot(x-a[0]-t*dx,z-a[1]-t*dz);};
 const ring=(c,r,n)=>{const out=[];for(let i=0;i<n;i++){const a=2*Math.PI*i/n;out.push([c[0]+r*Math.cos(a),c[1]+r*Math.sin(a)]);}return out;};
 function make(o){
  const groundL=(x,z)=>o.ground(x,z);
  const gates=GATES.map(g=>{const w=onWall(g.ang);return Object.assign({},g,{x:w[0],z:w[1]});});
  /* the citadel's ring and its gate, facing the souq (north-east) */
  const CR=ring(CITADEL,CIT_R,24),citGateAng=Math.atan2(-CITADEL[1],-CITADEL[0]);
  const citGate=(()=>{let best=0,bd=9;for(let i=0;i<CR.length;i++){const p=CR[i],q=CR[(i+1)%CR.length],m=[(p[0]+q[0])/2,(p[1]+q[1])/2],
   d=angD(Math.atan2(m[1]-CITADEL[1],m[0]-CITADEL[0]),citGateAng);if(d<bd){bd=d;best=i;}}const p=CR[best],q=CR[(best+1)%CR.length];
   return {i:best,x:(p[0]+q[0])/2,z:(p[1]+q[1])/2};})();
  /* the avenues: the souq to each gate and on out to the zone's edge (the yards' and the kilns' avenues), bent a little */
  /* the Rock-Palace at the back of the citadel, its front (local +z) toward the citadel gate */
  /* and the guard's barracks along the citadel's north-west side, its front onto the citadel's court */
  const HAND=(()=>{const ux=citGate.x-CITADEL[0],uz=citGate.z-CITADEL[1],l=hypot(ux,uz),fx=ux/l,fz=uz/l,ry=Math.atan2(fx,fz);
   const at=(key,id,cls,along,side,turn)=>{const dm=o.dims(key,0);return {id,key,cls,x:CITADEL[0]+fx*along-fz*side,z:CITADEL[1]+fz*along+fx*side,ry:ry+turn,w:dm.w,d:dm.d,h:dm.h};};
   return [at('ds_jabal_rock_palace','jb.lot.palace','citadel.manor',-24,0,0),at('jb_barracks','jb.lot.barracks','citadel.rich',8,-44,-Math.PI/2)];})();
  const out=(g,k)=>{const r=hypot(g.x,g.z);return [g.x/r*(r+k),g.z/r*(r+k)];};
  const thru=(g,k)=>bend([0,0],[g.x,g.z]).concat([out(g,k)]);
  const bend=(a,b)=>{const k1=[a[0]+(b[0]-a[0])*.35+(b[1]-a[1])*.06,a[1]+(b[1]-a[1])*.35-(b[0]-a[0])*.06],k2=[a[0]+(b[0]-a[0])*.7-(b[1]-a[1])*.04,a[1]+(b[1]-a[1])*.7+(b[0]-a[0])*.04];return [a,k1,k2,b];};
  const gJ=gates[0],gN=gates[1],gP=gates[2];
  const steps=[
   {name:'the site and its ground',run(){const R=SL.R=new Raster(TUNE.rasterHalf,TUNE.cell);R.occ.fill(OCC.OUT);
    PLAN.site=[{id:0,name:'Jabal and its suburbs',role:'zone',poly:ZONE}];PLAN.zone=ZONE;
    const land=KCITY.site.zoneRaster(R,ZONE,{dry:-1e9,maxSlope:TUNE.maxSlope,h:groundL});
    /* the souq's square kept open */
    R.stampPoly(ring([0,0],34,24).map(p=>[p[0]*1.25,p[1]]),OCC.HARD,-1);
    /* the wall's line held open (6 m outside, 9 m inside: the wall walk's stairs), save the gates' gaps */
    const gaps=gates.map(g=>[g.x,g.z]);
    const inner=WALL.map(p=>{const l=hypot(p[0],p[1]);return [p[0]*(l-9)/l,p[1]*(l-9)/l];}),outer=WALL.map(p=>{const l=hypot(p[0],p[1]);return [p[0]*(l+6)/l,p[1]*(l+6)/l];});
    for(let i=0;i<WALL.length;i++){const j=(i+1)%WALL.length,m=[(WALL[i][0]+WALL[j][0])/2,(WALL[i][1]+WALL[j][1])/2];
     if(gaps.some(g=>hypot(g[0]-m[0],g[1]-m[1])<3))continue;R.stampPoly([outer[i],outer[j],inner[j],inner[i]],OCC.HARD,-1);}
    /* outside the wall, the band is the outer road's and the glacis: held open save in the three suburbs */
    {const n=256;for(let i=0;i<n;i++){const a0=2*Math.PI*i/n,a1=2*Math.PI*(i+1)/n;if(lobe((a0+a1)/2)>40)continue;
     const r=(a,k)=>[k*Math.cos(a),k*Math.sin(a)];R.stampPoly([r(a0,wallR(a0)+6),r(a1,wallR(a1)+6),r(a1,wallR(a1)+OUTER+lobe(a1)+4),r(a0,wallR(a0)+OUTER+lobe(a0)+4)],OCC.HARD,-1);}}
    /* the citadel's ring held open likewise, and its gate's gap */
    for(let i=0;i<CR.length;i++){if(i===citGate.i)continue;const j=(i+1)%CR.length,f=r=>p=>{const dx=p[0]-CITADEL[0],dz=p[1]-CITADEL[1],l=hypot(dx,dz);return [CITADEL[0]+dx*(l+r)/l,CITADEL[1]+dz*(l+r)/l];};
     R.stampPoly([f(5)(CR[i]),f(5)(CR[j]),f(-7)(CR[j]),f(-7)(CR[i])],OCC.HARD,-1);}
    for(const H of HAND){const c=Math.cos(H.ry),s=Math.sin(H.ry),hw=H.w/2+3,hd=H.d/2+3;
     R.stampPoly([[-hw,-hd],[hw,-hd],[hw,hd],[-hw,hd]].map(([u,v])=>[H.x+u*c+v*s,H.z-u*s+v*c]),OCC.HARD,-1);}
    SL.minSpacing=KCITY.site.minSpacing();SL.note(0,'the egg inside the wall and its three suburbs, '+land+' cells');}},
   {name:'landmarks',run(){SL.note(1,'the souq at the centre, the citadel on the rise');}},
   {name:'districts',run(){SL.note(2,'the quarters are by place (JB_CITY.quarter), each with its own class tables');}},
   {name:'avenues',run(){
    SL.addWay('avenue',thru(gJ,LOBES.yards.add+OUTER-30),3,{tag:gJ.name});
    SL.addWay('avenue',thru(gN,LOBES.kilns.add+OUTER-30),3,{tag:gN.name});
    SL.addWay('avenue',thru(gP,OUTER-12),3,{tag:gP.name});
    SL.addWay('avenue',bend([0,0],[citGate.x,citGate.z]),3,{tag:'the citadel way'});
    /* the outer road round the wall, 32 m out, the suburbs on it */
    const OR=[];for(let i=0;i<=96;i++){const a=2*Math.PI*i/96,r=wallR(a)+32;OR.push([r*Math.cos(a),r*Math.sin(a)]);}
    SL.addWay('avenue',OR,3,{tag:'the outer road',closed:false});
    /* the river quarter's street from the outer road down to the levee */
    const ra=LOBES.river.a,r0=wallR(ra)+32;SL.addWay('main',[[r0*Math.cos(ra),r0*Math.sin(ra)],[(r0+LOBES.river.add+OUTER-40)*Math.cos(ra),(r0+LOBES.river.add+OUTER-40)*Math.sin(ra)]],3,{tag:'the river street'});
    SL.note(3,'three gates, the citadel way, the outer road and the river street');}},
   {name:'highways',run(){SL.note(4,'the roads begin at the gates (ground.json tracks)');}},
   {name:'the wall and its gates',run(){PLAN.gates=gates.map(g=>({id:g.id,x:g.x,z:g.z}));SL.note(5,'the wall is records (JB_CITY.wall)');}}
  ].concat(KCITY.defaultSteps().slice(6));
  const P={citadel:CITADEL,souq:[0,0],mosque:[30,-40],upper:[-210,190],funduq:[gJ.x*.72,gJ.z*.72],birkaw:[-400,90],birkae:[-120,270],
   towere:[350,30],towerw:[-360,-130],yards:out(gJ,150),river:[(wallR(LOBES.river.a)+330)*Math.cos(LOBES.river.a),(wallR(LOBES.river.a)+330)*Math.sin(LOBES.river.a)],
   kilns:out(gN,110)};
  const WBASE={citadel:.85,upper:.78,souq:.55,tower:.36,yards:.3,river:.2,kilns:.1};
  const wealth=p=>clamp(WBASE[quarter(p[0],p[1])]+.12*slFbm(p[0]/70+3,p[1]/70-1,2)-.06,0,1);
  const draw=(rs,W)=>{let t=0;for(const k in W)t+=W[k];let x=rs.rnd()*t;for(const k in W){x-=W[k];if(x<=0)return k;}return Object.keys(W)[0];};
  const chooser=kind=>(p,rs)=>{const q=quarter(p[0],p[1]),W=wealth(p);let cls;
   if(q==='kilns')cls=draw(rs,{industrial:.7,poor:.3});
   else if(kind==='avenue')cls=W>.7?draw(rs,{rich:.5,manor:.2,middle:.15,shop:.15}):W>.42?draw(rs,{rich:.2,middle:.4,shop:.34,tavern:.06}):draw(rs,{middle:.45,poor:.3,shop:.25});
   else if(kind==='main')cls=W>.7?draw(rs,{rich:.42,manor:.12,middle:.34,shop:.08,tavern:.04}):W>.42?draw(rs,{rich:.12,middle:.5,poor:.2,shop:.12,tavern:.03,industrial:.03}):
    draw(rs,{middle:.32,poor:.5,shop:.06,industrial:.12});
   else if(kind==='side')cls=W>.7?draw(rs,{rich:.3,middle:.55,poor:.1,shop:.05}):W>.42?draw(rs,{middle:.48,poor:.42,shop:.04,industrial:.06}):draw(rs,{middle:.24,poor:.64,industrial:.12});
   else cls=W>.6?draw(rs,{middle:.6,poor:.3,industrial:.1}):draw(rs,{poor:.72,middle:.16,industrial:.12});
   return q+'.'+cls;};
  const rules={wealth,choosers:{avenue:chooser('avenue'),main:chooser('main'),side:chooser('side'),alley:chooser('alley')},
   vacant:(p,rs)=>{const q=quarter(p[0],p[1]),V=o.vacant||{};return rs.chance(V[q]!=null?V[q]:VACANT[q]);},
   near:Object.fromEntries(Object.entries(P).map(([k,q])=>[k,c=>hypot(c.p[0]-q[0],c.p[1]-q[1])]))};
  const Ci=KCITY.create({name:'jabal',tune:tune(),seed:o.seed==null?20261221:o.seed,rand:'krand',index:{order:'insertion'},
   ground:{h:groundL},kit:{dims:o.dims},rules,steps});
  Ci.run();
  const PL=Ci.plan;
  const all=PL.lots.filter(L=>L.died==null&&L.bo&&L.key).map((L,n)=>({id:'jb.lot.'+n,key:L.key,v:L.v|0,cls:L.cls,civic:!!L.civic,x:L.x,z:L.z,
   y:groundL(L.x,L.z),ry:L.ry,w:L.w,d:L.d,h:L.h,people:PEOPLE[L.key]==null?8:PEOPLE[L.key],
   district:quarter(L.x,L.z)}));
  for(const H of HAND.slice().reverse())all.unshift(Object.assign({v:0,civic:true,y:groundL(H.x,H.z),people:PEOPLE[H.key],district:'citadel'},H));
  /* keep each lot unless it crosses one kept before it (civic lots first), stands in a street, or reaches the wall's line */
  const lots=[],dropped=[],kc=[];
  for(const r of all){const C=cornersOf(r);let hit=null;for(let i=0;i<lots.length;i++)if(hypot(lots[i].x-r.x,lots[i].z-r.z)<(r.w+r.d+lots[i].w+lots[i].d)/2&&crosses(C,kc[i],.25)){hit=lots[i].id;break;}
   if(hit)dropped.push({id:r.id,key:r.key,why:'crosses '+hit});else{lots.push(r);kc.push(C);}}
  const ways=PL.ways.filter(w=>w.died==null).map(w=>({id:'jb.way.'+w.id,cls:w.cls,w:w.w,tag:w.tag||'',pts:w.pts.map(p=>p.slice())}));
  const wallSegs=[];for(let i=0;i<WALL.length;i++)wallSegs.push([WALL[i],WALL[(i+1)%WALL.length]]);
  for(let i=0;i<CR.length;i++)wallSegs.push([CR[i],CR[(i+1)%CR.length]]);
  for(let i=lots.length-1;i>=0;i--){const r=lots[i],C=kc[i].concat([[r.x,r.z]]),R=hypot(r.w,r.d)/2;let hit=null;
   for(const w of ways){for(let k=1;k<w.pts.length&&!hit;k++){const a=w.pts[k-1],b=w.pts[k];if(segD(r.x,r.z,a,b)>R+w.w/2)continue;
     if(C.some(p=>segD(p[0],p[1],a,b)<w.w/2-.3))hit=w.id;}if(hit)break;}
   if(!hit)for(const s of wallSegs){if(segD(r.x,r.z,s[0],s[1])>R+3)continue;if(C.some(p=>segD(p[0],p[1],s[0],s[1])<2.6)){hit='the wall';break;}
    /* a corner on the far side of the wall from the centre */
   }
   if(hit){dropped.push({id:r.id,key:r.key,why:'stands in '+hit});lots.splice(i,1);kc.splice(i,1);}}
  /* the roles the sim will read */
  const ROLE={ds_jabal_rock_palace:'palace',ds_jabal_caravanserai:'funduq',ds_jabal_salt_warehouse:'wakala',ds_jabal_spice_khan:'samsarah',
   ds_jabal_hammam_cistern:'hammam',ds_jabal_call_tower:'call-tower',jb_mosque:'mosque',jb_birka:'birka',jb_barracks:'barracks',
   ds_vil_saqiya_well:'intake',ds_vil_potter_kiln:'kiln',ds_jabal_weaver_dyer:'cloth',ds_jabal_brazier:'smith',ds_vil_compound:'pens'};
  for(const L of lots){const r=ROLE[L.key];if(r&&(L.civic||r==='cloth'||r==='smith'||r==='kiln'))L.role=r;
   if(L.civic&&L.district==='yards'&&L.key==='ds_jabal_caravanserai')L.role='train-serai';}
  /* the native pieces go to extras (Godot draws them: godot/jabal/jb_works.gd), the kit's to lots */
  const extras=[],kitLots=[];
  for(const L of lots){if(NATIVE[L.key])extras.push({id:L.id,key:undefined,native:L.key,civic:true,kind:L.key.slice(3),x:L.x,z:L.z,y:L.y,ry:L.ry,w:L.w,d:L.d,people:L.people,district:L.district,role:L.role||null});else kitLots.push(L);}
  /* the wall: the egg in runs, a gate in the run each gate stands in; the citadel's ring (its first run breaks the chain) */
  const wall=[];
  for(let i=0;i<WALL.length;i++){const a=WALL[i],b=WALL[(i+1)%WALL.length],m=[(a[0]+b[0])/2,(a[1]+b[1])/2],g=gates.find(q=>hypot(q.x-m[0],q.z-m[1])<2);
   wall.push({id:'jb.wall.'+i,a:a.slice(),b:b.slice(),built:true,gate:g?g.id:null,ya:o.ground(a[0],a[1]),yb:o.ground(b[0],b[1])});}
  for(let i=0;i<CR.length;i++){const a=CR[i],b=CR[(i+1)%CR.length];
   wall.push(Object.assign({id:'jb.citwall.'+i,a:a.slice(),b:b.slice(),built:true,gate:i===citGate.i?'jb.gate.citadel':null,ya:o.ground(a[0],a[1]),yb:o.ground(b[0],b[1])},i===0?{brk:true}:{}));}
  /* the towers: the kit's corner tower every sixth run of the wall (none at a gate), the call tower at the citadel's corners */
  const towers=[];
  WALL.forEach((p,i)=>{if(i%6!==3)return;if(gates.some(g=>hypot(g.x-p[0],g.z-p[1])<30))return;
   towers.push({id:'jb.tower.'+towers.length,x:p[0],z:p[1],y:o.ground(p[0],p[1]),built:true,key:'ds_jabal_corner_tower',w:9.6,d:9.6});});
  CR.forEach((p,i)=>{if(i%6!==0)return;towers.push({id:'jb.tower.c'+i,x:p[0],z:p[1],y:o.ground(p[0],p[1]),built:true,key:'ds_jabal_corner_tower',w:9.6,d:9.6,
   from:CITADEL.slice()});});
  /* the date gardens: on the levee's dry side between the river quarter and the levee, a grid of 30 x 22 m beds clear of the
     lots and ways, and of the river and levee (ground.json levee) */
  const M=o.meta,fields=[];
  {const lv=(M.levee&&M.levee.pts)||[],ra=LOBES.river.a,ux=Math.cos(ra),uz=Math.sin(ra),vx=-uz,vz=ux,FW=30,FD=22;let fi=0;
   const wsamp=[];for(const w of ways)for(let k=1;k<w.pts.length;k++){const a=w.pts[k-1],b=w.pts[k],n=Math.max(1,Math.ceil(hypot(b[0]-a[0],b[1]-a[1])/3));
    for(let t=0;t<=n;t++)wsamp.push([a[0]+(b[0]-a[0])*t/n,a[1]+(b[1]-a[1])*t/n,w.w/2+1.2]);}
   const r0=wallR(ra);
   for(let i=-11;i<=11;i++)for(let j=0;j<14;j++){const along=r0+90+j*(FD+4)+Math.floor(j/3)*6,side=i*(FW+3)+Math.floor((i+20)/4)*7;
    const x=ux*along+vx*side,z=uz*along+vz*side;
    const f={i,j,x,z,ry:Math.atan2(ux,uz),w:FW,d:FD};
    /* the levee's line and 30 m of berm beside it are not gardens; nor is anything past it */
    let dl=1e9;for(let k=1;k<lv.length;k++)dl=Math.min(dl,segD(x,z,lv[k-1],lv[k]));
    if(dl<40)continue;
    if(lv.length>1){const a=lv[0],b=lv[lv.length-1],cr=(b[0]-a[0])*(z-a[1])-(b[1]-a[1])*(x-a[0]),c0=(b[0]-a[0])*(0-a[1])-(b[1]-a[1])*(0-a[0]);if(Math.sign(cr)!==Math.sign(c0))continue;}
    if(rOf(x,z)<1.12)continue;
    if(hypot(x,z)>r0+1500)continue;
    const C=cornersOf(f);
    if(wsamp.some(q=>hypot(q[0]-x,q[1]-z)<hypot(FW,FD)/2+q[2]&&C.some(c=>hypot(c[0]-q[0],c[1]-q[1])<q[2]+2)))continue;
    if(lots.some((L,k)=>hypot(L.x-x,L.z-z)<(L.w+L.d+FW+FD)/2&&crosses(C,kc[k],-1.5)))continue;
    if(fields.some(g=>hypot(g.x-x,g.z-z)<Math.min(FW,FD)))continue;
    const u=hj(Math.floor((i+20)/4),Math.floor(j/3),31);
    fields.push({id:'jb.field.'+(fi++),x,z,y:o.ground(x,z),ry:f.ry,w:FW,d:FD,crop:u<.72?'dates':u<.9?'figs':'kitchen',burnt:false});}}
  /* the souq's stalls in its open square (42.5 x 34 m, held open above): an outer ring facing in and an inner ring facing
     out, a 7 m aisle between, none within 3 m of an avenue's edge; each a 3.4 x 2.4 m stall with its good on the counter
     (drawn by jabal/jb_works.gd as real cargo: KratorItemCatalog.instantiate_cargo) */
  const SQ=[42.5,34],STALL={w:3.4,d:2.4},GOODS=['fruit','salt','incense','cloth','cotton','saffron','coffee','copper','wool','honey','tools','sugar','tea','clothes'];
  {let si=0;for(const ring of [{k:.86,face:-1,step:4.4},{k:.5,face:1,step:4.4}]){
    const a=SQ[0]*ring.k,b=SQ[1]*ring.k,per=Math.PI*(3*(a+b)-Math.sqrt((3*a+b)*(a+3*b))),n=Math.floor(per/ring.step);
    for(let i=0;i<n;i++){const t=2*Math.PI*(i+.5)/n,x=a*Math.cos(t),z=b*Math.sin(t),r=hypot(x,z),fx=ring.face*x/r,fz=ring.face*z/r;
     if(ways.some(w=>{for(let k=1;k<w.pts.length;k++)if(segD(x,z,w.pts[k-1],w.pts[k])<w.w/2+3+STALL.w/2)return true;return false;}))continue;
     extras.push({id:'jb.stall.'+si,kind:'stall',x,z,y:o.ground(x,z),ry:Math.atan2(fx,fz),w:STALL.w,d:STALL.d,
      good:GOODS[Math.floor(hj(si,7,53)*GOODS.length)%GOODS.length],district:'souq'});si++;}}}
  /* the bands' market pitch WSW of the city, and the Hmm bridge (ground.json) as extras for the native builders */
  extras.push({id:'jb.market',kind:'market-pitch',x:-2600,z:-700,y:o.ground(-2600,-700),r:180});
  if(M.bridge)extras.push(Object.assign({id:'jb.bridge',kind:'bridge'},M.bridge));
  /* the census by district: the kit's per-piece figures are what a piece can hold; a district's lots hold its blueprint census
     (PLAN.md section 3), so each district's dwellings are filled to that figure, in lot order, with the remainder carried.
     A lot keeps 'holds' (what it could take) beside 'people' (who live there): the difference is the city's room to grow. */
  {const raw={};for(const L of lots)raw[L.district]=(raw[L.district]||0)+L.people;
   const carry={};for(const L of lots){L.holds=L.people;const k=raw[L.district]>0?Math.min(1,(WANT[L.district]||0)/raw[L.district]):0;
    const f=L.people*k+(carry[L.district]||0),n=Math.floor(f);carry[L.district]=f-n;L.people=n;}
   for(const e of extras)if(e.people!=null){const L=lots.find(q=>q.id===e.id);if(L){e.people=L.people;e.holds=L.holds;}}}
  const census={buildings:kitLots.length+extras.filter(e=>e.people!=null).length,people:0,holds:0,byKey:{},byDistrict:{},want:WANT};
  for(const L of lots){census.people+=L.people;census.holds+=L.holds;census.byKey[L.key]=(census.byKey[L.key]||0)+1;census.byDistrict[L.district]=(census.byDistrict[L.district]||0)+L.people;}
  return {lots:kitLots,ways,wall,towers,gates:gates.map(g=>({id:g.id,name:g.name,x:g.x,z:g.z,y:o.ground(g.x,g.z),to:g.to,role:g.role,port:g.port||null}))
   .concat([{id:'jb.gate.citadel',name:'the citadel gate',x:citGate.x,z:citGate.z,y:o.ground(citGate.x,citGate.z),to:'citadel',role:'citadel',from:CITADEL.slice()}]),
   fields,extras,census,dropped,notes:PL.notes||[],centre:[0,0],wallPoly:WALL,zone:ZONE,citadel:{x:CITADEL[0],z:CITADEL[1],r:CIT_R}};
 }
 return {make,PEOPLE,NATIVE,WALL,ZONE,GATES,CITADEL,LOBES,quarter,QUARTERS,WANT,VACANT,cornersOf,crosses,wallR};
})();
