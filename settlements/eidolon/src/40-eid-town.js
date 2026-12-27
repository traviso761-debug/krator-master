// ================================================================= EIDOLON — the Legion's town round the Citadel (records; draws nothing)
// [G data] settlements/eidolon/PLAN.md sections 3-4 and 8: the walled town of 6,200 round the refurbished Arckibuz, laid out
// on core/city (one instance, KCITY.create, rand 'krand') in the three vassal kits of the Iziz contract (kits/iziz-vernacular
// vern_*, kits/talia tal_*, kits/pylon pyl_*, each quarter its own mix), its curtain the Talia kit's wall, towers and gates
// as kit pieces, and the Godsgate faubourg of 1,300 outside the south gate pitched by core/camp (KCAMP.tentProgram,
// KCAMP.pitch) in the Tents kit. Nothing here touches the browser: bake_eidolon.js runs it in node and writes
// godot/data/eidolon/eidolon-laid.json, which Godot builds; the Citadel itself is arckibuz.glb (its 1,660 and the Sealed
// Wing's 840 are counted with it, not laid here).
//
// THE FRAME    the Citadel's axes (godot/data/eidolon/ground.json: turned 24 deg from the map's), metres east (x) and south
//              (z) of its centre; the rim's datum is the town's ground.
// THE CITADEL  the pit (228 m square) and its glacis, the five garden bastions to 245 m: held open (no lot), the Glacis
//              Ring round them.
// THE CURTAIN  an octagon 1,180 x 1,040 m, its corners cut 150 m (CURTAIN, the ground bake's), drawn in tal_wall runs with a
//              tal_wall_tower at each corner and between; four gates (the owner, 2026-12-21: turned to the roads): the Iziz
//              Gate in the NW corner's face, the Yuni Gate in the SE corner's, the Iron Gate W, the Godsgate S on the trench.
// THE QUARTERS by place (EID_TOWN.quarter): praetorium (Q1, W), castra (Q2, NW), forge (Q3, SW), serai (Q4, E), bazaar
//              (Q5, N and S of the Citadel), drovers (Q6, the NE and SE corners).
//
// EID_TOWN.make({dims, ground, meta}) -> {lots, ways, curtain, gates, camps, extras, census, dropped, notes}: dims(key, v) ->
// {w, d, h} any of the three kits' boxes or the Tents kit's, ground(x, z) the baked heights, meta ground.json.
var EID_TOWN=(function(){
 const CURTAIN={hx:590,hz:520,cut:150};
 const OCT=(()=>{const {hx,hz,cut:c}=CURTAIN;return [[-hx+c,-hz],[hx-c,-hz],[hx,-hz+c],[hx,hz-c],[hx-c,hz],[-hx+c,hz],[-hx,hz-c],[-hx,-hz+c]];})();
 const GLACIS=245,GRING=262,TRENCH_X=154;
 const GATES=[
  {id:'eid.gate.iziz',name:'the Iziz Gate',x:-CURTAIN.hx+CURTAIN.cut/2,z:-CURTAIN.hz+CURTAIN.cut/2,to:'iziz'},
  {id:'eid.gate.yuni',name:'the Yuni Gate',x:CURTAIN.hx-CURTAIN.cut/2,z:CURTAIN.hz-CURTAIN.cut/2,to:'yuni'},
  {id:'eid.gate.iron',name:'the Iron Gate',x:-CURTAIN.hx,z:0,to:'iron'},
  {id:'eid.gate.godsgate',name:'the Godsgate',x:TRENCH_X,z:CURTAIN.hz,to:'godsgate'}];
 const hypot=Math.hypot;
 const inPoly=(x,z,P)=>{let c=false;for(let i=0,j=P.length-1;i<P.length;j=i++){const a=P[i],b=P[j];if((a[1]>z)!==(b[1]>z)&&x<(b[0]-a[0])*(z-a[1])/(b[1]-a[1])+a[0])c=!c;}return c;};
 const segD=(x,z,a,b)=>{const dx=b[0]-a[0],dz=b[1]-a[1],l2=dx*dx+dz*dz||1e-9,t=Math.max(0,Math.min(1,((x-a[0])*dx+(z-a[1])*dz)/l2));return hypot(x-a[0]-t*dx,z-a[1]-t*dz);};
 const glacisR=(x,z)=>Math.max(Math.abs(x),Math.abs(z),hypot(x*.92,z*.92));
 const quarter=(x,z)=>{
  if(x>200)return Math.abs(z)<320?'serai':'drovers';
  if(x<-160)return z<-220?'castra':z>180?'forge':'praetorium';
  return 'bazaar';};
 const QUARTERS=['praetorium','castra','forge','serai','bazaar','drovers'];
 /* the blueprint's census by quarter (PLAN.md 3.3) */
 const WANT={praetorium:750,castra:1350,forge:1450,serai:1100,bazaar:1150,drovers:400};
 const FAUBOURG=1300,CITADEL_PEOPLE=1660+840;
 /* what a piece can hold: a house by its floor (a poor one 12 m2 a head, a middling 16, a rich 26), a barracks its cohort,
    a trade or civic building its keepers */
 const HOLDS={vern_barracks:240,vern_governor_palace:60,tal_governor_palace:80,pyl_governor_palace:80,vern_hospital:30,tal_caravanserai:40,
  vern_caravanserai:36,tal_inn:24,vern_tavern:10,vern_watch_house:6,pyl_watch:8,vern_mustering_ground:0,tal_fountain:0,vern_well_house:0,vern_pens:0,
  tal_wall:0,tal_wall_tower:4,tal_east_gate:8};
 const holds=(key,w,d)=>{if(HOLDS[key]!=null)return HOLDS[key];
  if(/house|villa|palazzo|tenement|stack|row|cells|terrace|block|pod|_dz_/.test(key)){const a=w*d,k=/rich|villa|palazzo/.test(key)?26:/mid|loggia|jharokha|dome/.test(key)?16:12;return Math.max(4,Math.round(a/k*1.6));}
  return Math.max(2,Math.round(w*d/90));};
 const VACANT={praetorium:.14,castra:.1,forge:.12,serai:.12,bazaar:.08,drovers:.22};
 const Q=(q,o)=>Object.fromEntries(Object.entries(o).map(([k,v])=>[q+'.'+k,v.map(key=>[key,0])]));
 /* each quarter's mix (PLAN.md 3.3: Q1 65/25/10 vernacular/talia/pylon ... Q6 45/45/10 pylon/vernacular/talia), drawn by the
    number of entries each kit has in a class's list */
 const CLASSES=Object.assign(
  {manor:[['vern_house_rich_a',0]],rich:[['vern_house_mid_c',0]],middle:[['vern_house_mid_a',0],['vern_house_mid_b',0]],
   poor:[['vern_house_poor_a',0],['vern_house_poor_b',0]],shop:[['vern_shops',0]],tavern:[['vern_tavern',0]],industrial:[['vern_workshop_a',0]],farm:[['vern_farmhouse',0]]},
  Q('praetorium',{manor:['vern_house_rich_a','vern_house_rich_b','tal_palazzo','tal_peristyle_villa','vern_house_rich_a','vern_house_rich_b','tal_palazzo','pyl_neo_villa'],
   rich:['vern_house_mid_c','vern_house_rich_b','tal_jharokha_house','tal_loggia_house','vern_house_mid_c','vern_merchant_tower','pyl_folk_villa'],
   middle:['vern_house_mid_a','vern_house_mid_b','vern_house_mid_c','tal_loggia_house','tal_dome_house','vern_house_mid_b','pyl_vault_house'],
   poor:['vern_house_poor_a','vern_house_poor_c','tal_cube_house','vern_house_poor_b'],shop:['vern_scribe','vern_apothecary','tal_shop_arcade'],
   tavern:['vern_tavern'],industrial:['vern_tailor','vern_scribe']}),
  Q('castra',{manor:['vern_house_rich_b','vern_house_mid_c'],rich:['vern_house_mid_c','vern_house_mid_b','pyl_block'],
   middle:['vern_house_mid_a','vern_house_mid_b','vern_house_mid_a','pyl_terrace','tal_tenement','vern_house_mid_b','pyl_block'],
   poor:['vern_house_poor_a','vern_house_poor_b','vern_house_poor_c','pyl_tank_house','vern_house_poor_a','pyl_pod_stack','tal_lane_row'],
   shop:['vern_provisioner','vern_shops'],tavern:['vern_tavern'],industrial:['vern_smithy','vern_workshop_a','vern_workshop_b','pyl_workshop']}),
  Q('forge',{manor:['pyl_neo_villa','vern_house_rich_a'],rich:['pyl_folk_villa','pyl_vault_house','vern_house_mid_c'],
   middle:['pyl_vault_house','pyl_folk_house','pyl_terrace','vern_house_mid_a','pyl_block','vern_house_mid_b'],
   poor:['pyl_tank_house','pyl_folk_house','pyl_ring_house','vern_house_poor_a','pyl_pod_stack','vern_house_poor_b'],
   shop:['pyl_scrap_exchange','vern_tinker'],tavern:['vern_tavern'],
   industrial:['pyl_workshop','pyl_smelter','pyl_breakers_floor','pyl_sorting_shed','vern_workshop_b','pyl_scrap_yard','vern_glassworks']}),
  Q('serai',{manor:['tal_palazzo','tal_peristyle_villa','vern_house_rich_a'],rich:['tal_jharokha_house','tal_palazzo','vern_factor_house','pyl_neo_villa'],
   middle:['tal_loggia_house','tal_arcade_block','tal_dome_house','tal_tenement','tal_loggia_house','pyl_vault_house','tal_hill_stack','vern_house_mid_a'],
   poor:['tal_cube_house','tal_lane_row','tal_tenement','tal_cube_house','vern_house_poor_a','pyl_tank_house'],
   shop:['tal_shop_arcade','tal_shop_arcade','tal_press','vern_shops'],tavern:['tal_inn','vern_tavern'],industrial:['tal_warehouse','tal_press','tal_warehouse','vern_warehouse']}),
  Q('bazaar',{manor:['tal_palazzo','vern_house_rich_b','pyl_hex_villa'],rich:['tal_jharokha_house','tal_arcade_block','vern_merchant_tower','pyl_folk_villa'],
   middle:['tal_arcade_block','tal_loggia_house','vern_house_mid_a','vern_house_mid_b','tal_dome_house','pyl_block','vern_shops'],
   poor:['tal_lane_row','tal_cube_house','vern_house_poor_b','pyl_hex_cells','vern_house_poor_c'],
   shop:['tal_shop_arcade','vern_shops','pyl_bazaar_lane','tal_shop_arcade','vern_bakery','vern_butcher','vern_apothecary','tal_press'],
   tavern:['vern_tavern','tal_inn'],industrial:['vern_weaver','vern_tinker','vern_tailor','pyl_workshop']}),
  Q('drovers',{manor:['vern_house_mid_c','pyl_folk_villa'],rich:['vern_house_mid_b','pyl_vault_house'],
   middle:['vern_house_mid_a','pyl_folk_house','pyl_ring_house','vern_house_poor_c'],
   poor:['pyl_pod_stack','pyl_ring_house','pyl_hex_cells','vern_house_poor_a','vern_house_poor_b','vern_house_poor_c','tal_cube_house','pyl_tank_house'],
   shop:['vern_provisioner'],tavern:['vern_tavern'],industrial:['vern_byre','vern_pens','pyl_workshop','vern_tannery']}));
 const FALLBACK=(()=>{const base={manor:'rich',rich:'middle',middle:'poor',shop:'middle',tavern:'shop',industrial:'poor',poor:null,farm:null},out=Object.assign({},base);
  for(const q of QUARTERS)for(const k of Object.keys(base))if(k!=='farm')out[q+'.'+k]=base[k]==null?null:q+'.'+base[k];return out;})();
 /* the civic programme by quarter (PLAN.md 3.3's anchors) */
 const CIVIC=[
  ['vern_hospital','praetorium'],['tal_bath','praetorium'],['tal_chapel','praetorium'],['tal_palazzo','praetorium'],
  ['vern_barracks','castra'],['vern_barracks','castra'],['vern_barracks','castra'],['pyl_watch','castra'],
  ['vern_watch_house','castra'],['vern_smithy','castra'],['vern_guard_tower','castra'],
  ['pyl_smelter','forge'],['pyl_smelter','forge'],['pyl_salvagers_guild','forge'],
  ['pyl_assay_office','forge'],['pyl_workshop','forge'],['pyl_tank_farm','forge'],['vern_salvage_yard','forge'],
  
  ['tal_warehouse','serai'],['tal_warehouse','serai'],['tal_warehouse','serai'],['tal_inn','serai'],['vern_tavern','serai'],
  ['tal_agora_stoa','bourse'],['tal_shop_arcade','bourse'],['tal_shop_arcade','bazaarn'],['pyl_bazaar_lane','bourse'],
  ['pyl_bazaar_lane','bazaarn'],['vern_market','bazaarn'],['vern_shops','bazaarn'],['vern_shops','bourse'],['tal_fountain','bourse'],
  ['vern_well_house','droversse'],['vern_well_house','droversne'],['vern_pens','droversse'],['vern_pens','droversne'],['pyl_clinic','drovers'],['pyl_cult_shrine','forge']];
 /* the great anchors are set by hand on ground held for them (core/city's civic pass sets a lot before the streets, and a later
    street can cut it): the Praetorium facing the Citadel, the mech paddock inside the Iziz Road, the Forgemasters' hall and the
    crawler depot in the forge, the customs house at the trench's north head, the four caravanserais either side of the serai
    street, the bourse on its axis */
 const HAND=[['vern_governor_palace',-360,-50,Math.PI/2],['vern_mustering_ground',-430,-320,0],['vern_forgemasters_hall',-400,385,Math.PI/2],
  ['pyl_crawler_depot',-490,400,Math.PI/2],['tal_customs_house',215,-312,-Math.PI/2],['tal_caravanserai',330,-200,0],['tal_caravanserai',450,-200,0],
  ['tal_caravanserai',330,170,Math.PI],['tal_caravanserai',450,170,Math.PI],['tal_bourse',60,372,Math.PI]];
 const P={praetorium:[-340,-20],castra:[-360,-360],paddock:[-420,-300],forge:[-380,330],customs:[TRENCH_X+60,-300],serai:[390,-60],
  bourse:[40,360],bazaarn:[0,-380],drovers:[450,-420],droversse:[430,420],droversne:[440,-430]};
 const tune=()=>({
  cell:2.5,rasterHalf:720,maxSlope:.2,exact:true,
  width:{avenue:14,main:9,side:6,alley:4,highway:22,lane:4},
  lot:{side:1.4,setback:1,rear:2,inset:1,step:3},
  classes:CLASSES,fallback:FALLBACK,
  civic:CIVIC.map(([key,near])=>({key,v:0,near})),
  civicSpacing:24,civicJitter:10,
  voidMax:36,voidIters:14,voidBatch:8,sideSpacing:42,sideMax:160,alleyFrac:.25,blindMax:70,interiorDepth:8,interiorRounds:2,
  avenueSnap:30,ringGap:8,verge:4,reach:900,centre:[0,0],mapHalf:720,
  plazaArt:{rich:[],middle:[],poor:[],commerce:[]}});
 const cornersOf=r=>{const c=Math.cos(r.ry),s=Math.sin(r.ry),hw=r.w/2,hd=r.d/2;return [[-hw,-hd],[hw,-hd],[hw,hd],[-hw,hd]].map(([u,v])=>[r.x+u*c+v*s,r.z-u*s+v*c]);};
 const crosses=(A,B,slack)=>{const ax=P=>[0,1].map(i=>{const dx=P[i+1][0]-P[i][0],dz=P[i+1][1]-P[i][1],l=hypot(dx,dz)||1;return [-dz/l,dx/l];});
  for(const a of ax(A).concat(ax(B))){const pa=A.map(p=>p[0]*a[0]+p[1]*a[1]),pb=B.map(p=>p[0]*a[0]+p[1]*a[1]);if(Math.max(...pa)<Math.min(...pb)+slack||Math.max(...pb)<Math.min(...pa)+slack)return false;}return true;};
 const shrink=(P,k)=>P.map(p=>{const l=hypot(p[0],p[1]);return [p[0]*(l-k)/l,p[1]*(l-k)/l];});
 function make(o){
  const g=(x,z)=>o.ground(x,z);
  const ZONE=shrink(OCT,6);
  const hand=HAND.map(([key,x,z,ry],i)=>{const D=o.dims(key,0);return {id:'eid.lot.hand.'+i,key,v:0,cls:'civic',civic:true,x,z,ry,w:D.w,d:D.d,h:D.h};});
  const steps=[
   {name:'the site and its ground',run(){const R=SL.R=new Raster(TUNE.rasterHalf,TUNE.cell);R.occ.fill(OCC.OUT);
    PLAN.site=[{id:0,name:'Eidolon inside its curtain',role:'zone',poly:ZONE}];PLAN.zone=ZONE;
    const land=KCITY.site.zoneRaster(R,ZONE,{dry:-1e9,maxSlope:TUNE.maxSlope,h:g});
    /* the Citadel's pit, its glacis and garden bastions held open, and the trench */
    const n=48,gl=[];for(let i=0;i<n;i++){const a=2*Math.PI*i/n,c=Math.cos(a),s=Math.sin(a),r=GLACIS/Math.max(Math.abs(c),Math.abs(s),.92);gl.push([r*c,r*s]);}
    R.stampPoly(gl,OCC.HARD,-1);
    R.stampPoly([[TRENCH_X-16,-330],[TRENCH_X+16,-330],[TRENCH_X+16,330],[TRENCH_X-16,330]],OCC.HARD,-1);
    /* the curtain's line held open 14 m inside (the wall walk's stairs and the towers) */
    const inner=shrink(OCT,22);for(let i=0;i<8;i++){const j=(i+1)%8;R.stampPoly([OCT[i],OCT[j],inner[j],inner[i]],OCC.HARD,-1);}
    for(const H of hand){const c=Math.cos(H.ry),s=Math.sin(H.ry),hw=H.w/2+3,hd=H.d/2+3;
     R.stampPoly([[-hw,-hd],[hw,-hd],[hw,hd],[-hw,hd]].map(([u,v])=>[H.x+u*c+v*s,H.z-u*s+v*c]),OCC.HARD,-1);}
    SL.minSpacing=KCITY.site.minSpacing();SL.note(0,'the town inside the curtain, '+land+' cells; the Citadel and the trench held open');}},
   {name:'landmarks',run(){SL.note(1,'the Citadel at the centre (arckibuz.glb)');}},
   {name:'districts',run(){SL.note(2,'the quarters are by place (EID_TOWN.quarter)');}},
   {name:'avenues',run(){
    /* the Glacis Ring */
    const ring=[];for(let i=0;i<=48;i++){const a=2*Math.PI*i/48,c=Math.cos(a),s=Math.sin(a),r=GRING/Math.max(Math.abs(c),Math.abs(s),.92);ring.push([r*c,r*s]);}
    SL.addWay('avenue',ring,3,{tag:'the Circuit'});
    /* the King's Trench: from the north caravan plaza down the trench and out the Godsgate; its north end bends NW to the Iziz Gate */
    const gI=GATES[0],gY=GATES[1],gW=GATES[2],gS=GATES[3];
    SL.addWay('highway',[[TRENCH_X,-330],[TRENCH_X,0],[TRENCH_X,330],[gS.x,gS.z],[gS.x,gS.z+40]],3,{tag:'the King\'s Trench'});
    SL.addWay('avenue',[[TRENCH_X,-330],[-80,-400],[-330,-430],[gI.x,gI.z],[gI.x-30,gI.z-30]],3,{tag:'the Iziz Road'});
    /* the Yuni Way from the south caravan plaza to the Yuni Gate */
    SL.addWay('avenue',[[TRENCH_X,300],[330,330],[gY.x,gY.z],[gY.x+30,gY.z+30]],3,{tag:'the Yuni Way'});
    /* the Legion Way west from the Circuit to the Iron Gate */
    SL.addWay('avenue',[[-GRING,0],[-420,0],[gW.x,0],[gW.x-40,0]],3,{tag:'the Legion Way'});
    /* the South Bridge Way to the bourse's cross-axis, and that axis */
    SL.addWay('main',[[0,GRING],[0,300],[0,440]],3,{tag:'the South Bridge Way'});
    SL.addWay('main',[[-420,300],[0,300],[TRENCH_X,300]],3,{tag:'the bourse axis'});
    SL.addWay('main',[[TRENCH_X,-60],[400,-60],[560,-60]],3,{tag:'the serai street'});
    SL.addWay('main',[[-GRING*0.7,-GRING],[-300,-470]],3,{tag:'the castra street'});
    SL.note(3,'the Circuit, the King\'s Trench, the Iziz Road, the Yuni Way, the Legion Way, the South Bridge Way');}},
   {name:'highways',run(){SL.note(4,'the roads begin at the gates (ground.json tracks)');}},
   {name:'the curtain and its gates',run(){PLAN.gates=GATES.map(q=>({id:q.id,x:q.x,z:q.z}));SL.note(5,'the curtain is kit pieces (EID_TOWN.curtain)');}}
  ].concat(KCITY.defaultSteps().slice(6));
  const W0={praetorium:.8,castra:.4,forge:.3,serai:.6,bazaar:.55,drovers:.15};
  const wealth=p=>clamp(W0[quarter(p[0],p[1])]+.15*slFbm(p[0]/80+5,p[1]/80-2,2)-.05,0,1);
  const draw=(rs,Wt)=>{let t=0;for(const k in Wt)t+=Wt[k];let x=rs.rnd()*t;for(const k in Wt){x-=Wt[k];if(x<=0)return k;}return Object.keys(Wt)[0];};
  const chooser=kind=>(p,rs)=>{const q=quarter(p[0],p[1]),W=wealth(p);let cls;
   if(kind==='avenue'||kind==='highway')cls=W>.65?draw(rs,{rich:.4,manor:.2,shop:.3,tavern:.1}):draw(rs,{middle:.35,shop:.4,industrial:.15,tavern:.1});
   else if(kind==='main')cls=W>.65?draw(rs,{rich:.4,manor:.1,middle:.35,shop:.15}):W>.35?draw(rs,{middle:.5,poor:.2,shop:.2,industrial:.1}):draw(rs,{middle:.3,poor:.45,industrial:.25});
   else if(kind==='side')cls=W>.65?draw(rs,{rich:.3,middle:.6,shop:.1}):W>.35?draw(rs,{middle:.5,poor:.4,industrial:.1}):draw(rs,{middle:.2,poor:.6,industrial:.2});
   else cls=W>.5?draw(rs,{middle:.6,poor:.3,industrial:.1}):draw(rs,{poor:.7,middle:.15,industrial:.15});
   return q+'.'+cls;};
  const rules={wealth,choosers:{avenue:chooser('avenue'),highway:chooser('highway'),main:chooser('main'),side:chooser('side'),alley:chooser('alley')},
   vacant:(p,rs)=>rs.chance(VACANT[quarter(p[0],p[1])]),
   near:Object.fromEntries(Object.entries(P).map(([k,q])=>[k,c=>hypot(c.p[0]-q[0],c.p[1]-q[1])]))};
  const Ci=KCITY.create({name:'eidolon',tune:tune(),seed:o.seed==null?20261222:o.seed,rand:'krand',index:{order:'insertion'},
   ground:{h:g},kit:{dims:o.dims},rules,steps});
  Ci.run();
  const PL=Ci.plan;
  const all=PL.lots.filter(L=>L.died==null&&L.bo&&L.key).map((L,n)=>({id:'eid.lot.'+n,key:L.key,v:L.v|0,cls:L.cls,civic:!!L.civic,x:L.x,z:L.z,
   y:g(L.x,L.z),ry:L.ry,w:L.w,d:L.d,h:L.h,district:quarter(L.x,L.z)}));
  for(const H of hand.slice().reverse())all.unshift(Object.assign({y:g(H.x,H.z),district:quarter(H.x,H.z)},H));
  const lots=[],dropped=[],kc=[];
  for(const r of all){const C=cornersOf(r);let hit=null;for(let i=0;i<lots.length;i++)if(hypot(lots[i].x-r.x,lots[i].z-r.z)<(r.w+r.d+lots[i].w+lots[i].d)/2&&crosses(C,kc[i],.25)){hit=lots[i].id;break;}
   if(!hit&&!C.every(p=>inPoly(p[0],p[1],shrink(OCT,16))))hit='the curtain';
   if(!hit&&C.some(p=>glacisR(p[0],p[1])<GLACIS))hit='the glacis';
   if(hit)dropped.push({id:r.id,key:r.key,why:'crosses '+hit});else{lots.push(r);kc.push(C);}}
  const ways=PL.ways.filter(w=>w.died==null).map(w=>({id:'eid.way.'+w.id,cls:w.cls,w:w.w,tag:w.tag||'',pts:w.pts.map(p=>p.slice())}));
  for(let i=lots.length-1;i>=0;i--){const r=lots[i],C=kc[i].concat([[r.x,r.z]]),R=hypot(r.w,r.d)/2;let hit=null;
   for(const w of ways){for(let k=1;k<w.pts.length&&!hit;k++){const a=w.pts[k-1],b=w.pts[k];if(segD(r.x,r.z,a,b)>R+w.w/2)continue;
     if(C.some(p=>segD(p[0],p[1],a,b)<w.w/2-.3))hit=w.id;}if(hit)break;}
   if(hit){dropped.push({id:r.id,key:r.key,why:'stands in '+hit});lots.splice(i,1);kc.splice(i,1);}}
  /* the census by quarter: what each lot can hold, filled in lot order to the blueprint's figure, the remainder carried */
  {const raw={};for(const L of lots){L.holds=holds(L.key,L.w,L.d);raw[L.district]=(raw[L.district]||0)+L.holds;}
   const carry={};for(const L of lots){const k=raw[L.district]>0?Math.min(1,WANT[L.district]/raw[L.district]):0,f=L.holds*k+(carry[L.district]||0),n=Math.floor(f);carry[L.district]=f-n;L.people=n;}}
  const ROLE={vern_governor_palace:'praetorium',vern_barracks:'barracks',vern_mustering_ground:'mech-paddock',tal_customs_house:'customs',tal_caravanserai:'caravanserai',
   tal_bourse:'bourse',vern_forgemasters_hall:'forgemasters',pyl_crawler_depot:'crawler-depot',pyl_salvagers_guild:'salvagers',vern_hospital:'infirmary',tal_bath:'bath',
   vern_well_house:'standpipe',tal_fountain:'fountain',pyl_smelter:'smelter',tal_warehouse:'bonded-store',vern_market:'market'};
  for(const L of lots)if(L.civic&&ROLE[L.key])L.role=ROLE[L.key];
  /* the curtain: tal_wall pieces along each face (12 m each, overlapping where a face is not a whole number of them),
     a tal_wall_tower at every corner and every ~130 m, a tal_east_gate at each gate with the wall broken for it */
  const curtain=[];let cw=0,ct=0;
  for(let i=0;i<8;i++){const a=OCT[i],b=OCT[(i+1)%8],L=hypot(b[0]-a[0],b[1]-a[1]),ux=(b[0]-a[0])/L,uz=(b[1]-a[1])/L;
   /* each piece's front (local +z) faces out of the town, its local +x along the face: (uz, -ux) is the outward normal of
      the octagon as it is listed (the north face first, west to east) */
   const face=Math.atan2(uz,-ux);
   const gate=GATES.find(q=>segD(q.x,q.z,a,b)<1);
   const tw=Math.max(1,Math.round(L/130));
   for(let k=0;k<tw;k++){const t=k/tw,x=a[0]+(b[0]-a[0])*t,z=a[1]+(b[1]-a[1])*t;curtain.push({id:'eid.ctower.'+(ct++),key:'tal_wall_tower',v:0,x,z,ry:face,w:8,d:8,role:'tower'});}
   const n=Math.ceil((L-8)/12),step=(L-8)/n;
   for(let k=0;k<n;k++){const s=4+step*(k+.5),x=a[0]+ux*s,z=a[1]+uz*s;
    if(gate&&hypot(gate.x-x,gate.z-z)<16)continue;
    curtain.push({id:'eid.wall.'+(cw++),key:'tal_wall',v:0,x,z,ry:face,w:12,d:4,role:'wall'});}
   /* the wall closed up to the gate-house's flanks: a piece each side, butting its 20 m front */
   if(gate)for(const sg of [-1,1])curtain.push({id:'eid.wall.'+(cw++),key:'tal_wall',v:0,x:gate.x+ux*16*sg,z:gate.z+uz*16*sg,ry:face,w:12,d:4,role:'wall'});
   if(gate)curtain.push({id:gate.id,key:'tal_east_gate',v:0,x:gate.x,z:gate.z,ry:face,w:20,d:10,role:'gate'});}
  for(const c of curtain){c.y=g(c.x,c.z);c.cls='curtain';c.civic=true;c.district='curtain';c.people=0;c.holds=0;}
  /* the Godsgate faubourg: camps of the drovers' and carriers' bands outside the south gate, either side of the road, each a
     ring pitched by core/camp in the Tents kit, the camps on a grid 140 m apart (a ring is ~100 m across), the road's 60 m kept clear */
  const camps=[],tents=[],short=[];
  {const cultures=['desert','yuni','dalab','desert','fellgangs','yuni','desert','freeclans','dalab','yuni'];
   const tdims=KCAMP.tentDims(o.dims);
   const sites=[];for(let j=0;j<3;j++)for(let i=-2;i<=2;i++){if(i===0)continue;sites.push([TRENCH_X+i*140-Math.sign(i)*40,CURTAIN.hz+130+j*140]);}
   let ppl=0,ci=0;
   for(const s of sites){if(ppl>=FAUBOURG)break;const cul=cultures[ci%cultures.length],hh=14+(ci*7)%9;
    const pr=KCAMP.tentProgram({id:'eid.camp.'+ci,culture:cul,households:hh,sleeping:2,council:false,trades:ci%3===0?['smith']:[],supply:1,guard:1,mess:1,stable:1,latrine:1});
    const way=[TRENCH_X-s[0],CURTAIN.hz-s[1]];
    const C=KCAMP.pitch({id:'eid.camp.'+ci,world:20261222,culture:pr.culture,program:pr.program,site:{x:s[0],z:s[1]},way,dims:tdims,
     ground:{ok:(x,z)=>Math.abs(x-TRENCH_X)>18&&Math.abs(g(x,z)-g(s[0],s[1]))<6}});
    const cen=KCAMP.census({culture:pr.culture,program:pr.program,id:'eid.camp.'+ci,world:20261222});
    const people=cen&&Array.isArray(cen.people)?cen.people.length:hh*7;
    camps.push({id:'eid.camp.'+ci,culture:cul,x:s[0],z:s[1],y:g(s[0],s[1]),households:hh,people,tents:(C.records||[]).length});
    for(const r of (C.records||[])){const q=KCAMP.tentParse(r.key);tents.push({id:r.id,key:q.key,v:r.v|0,x:r.x,z:r.z,y:g(r.x,r.z),ry:r.ry,w:r.w,d:r.d,camp:'eid.camp.'+ci,role:q.role,kind:r.kind});}
    for(const id of (C.short||[]))short.push(id);
    ppl+=people;ci++;}}
  /* the garrison parked (PLAN.md 4.1; no patrols: that is the sim's): the walkers on the mech paddock, a scorpio on the NW and
     the SW bastion noses, the Lancer six-wheeler at the trench's north ramp by the customs house, a caravan truck in
     each caravanserai's court; each a vehicles-pack prototype ('<collection>:<key>#<v>'), standing on the ground under it */
  const garrison=[];
  {const pad=hand.find(h=>h.key==='vern_mustering_ground'),at=(id,proto,x,z,ry)=>garrison.push({id,proto,x,z,y:g(x,z),ry});
   ['mechs:iz_castra#0','mechs:iz_centurion#0','mechs:iz_turris#0','mechs:iz_centurion#0','mechs:iz_castra#0'].forEach((pr,i)=>
    at('eid.mech.paddock.'+i,pr,pad.x-16+i*8,pad.z+(i%2?4:-4),Math.PI));
   at('eid.mech.bastion.nw','mechs:iz_scorpio#0',-172,-172,Math.atan2(-1,-1));
   at('eid.mech.bastion.sw','mechs:iz_scorpio#0',-172,172,Math.atan2(-1,1));
   at('eid.veh.lancer','motor-vehicles:iz_six_wheeler#0',TRENCH_X,-300,0);
   hand.filter(h=>h.key==='tal_caravanserai').forEach((h,i)=>at('eid.veh.truck.'+i,'motor-vehicles:ab_caravan_truck#0',h.x,h.z,h.ry+Math.PI/2));}
  const census={walled:0,holds:0,byDistrict:{},want:WANT,faubourg:camps.reduce((s,c)=>s+c.people,0),citadel:CITADEL_PEOPLE,byKey:{}};
  for(const L of lots){census.walled+=L.people;census.holds+=L.holds;census.byDistrict[L.district]=(census.byDistrict[L.district]||0)+L.people;census.byKey[L.key]=(census.byKey[L.key]||0)+1;}
  census.town=census.walled+census.faubourg+census.citadel;
  return {lots,ways,curtain,garrison,gates:GATES.map(q=>Object.assign({},q,{y:g(q.x,q.z)})),camps,tents,short,census,dropped,notes:PL.notes||[],centre:[0,0],curtainPoly:OCT,zone:ZONE};
 }
 return {make,CURTAIN,OCT,GATES,GLACIS,TRENCH_X,quarter,QUARTERS,WANT,FAUBOURG,cornersOf,crosses,glacisR,holds};
})();
