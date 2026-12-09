// ================================================================= HOST — God's Hearth endemic & resident caldera fauna (PLAN.md section 4; biomes/hearths/PLAN.md section 8)
// Places, registers (core/tags `life` + KHAZ `hunter` ambush territories), draws, and animates all 7 thermosynthetic & caldera hexapod species:
//   ENDEMIC TO THE HEARTHS & CALDERA:
//     fin-mouse      (Thermomys ceravorax)    six-limbed stalk-climber foraging golden tallow wax on 25-58 degC Hearth trunks & crowns
//     fin-owl        (Radiopteryx calderae)   six-limbed thermal-plume glider soaring in banked kettles on warm updrafts over groves & springs
//     hearth-stalker (Pyropardus caminorum)   coal-obsidian & copper-seamed six-limbed ambush predator on 20-42 degC coal-moss aprons (KHAZ hunter)
//     sinter-strider (Geyseropus grallator)   stilt-legged geyserite-stockinged hexapod wader of 28-52 degC rimstone gours & warm lake shoals
//   RESIDENT CALDERA HEXAPODS (PLAN.md section 4):
//     frost-trunker  shaggy wool-insulated plateau hexapod grazing < 18 degC Kobresia frost-turf & gathering along mild 16-26 degC disc edges
//     cinder-crawler flat heat-shielded hexapod scavenging 52-92 degC native-sulfur fumarole collars & ember-mat margins
//     cavern-leaper  agile crane-hind-legged rock hexapod on obsidian-pancake coulee crags, tibasalt talus, and spillway gorge ledges
// ?fauna=0 disables fauna.
const GH_FAUNA=(function(){
 const Q=new URLSearchParams(location.search);
 const SKEY=typeof GH_STATION!=='undefined'?GH_STATION:'prismbasin';
 const out={land:'godshearth.'+SKEY,station:SKEY,groups:0,animals:0,drawn:0,hunters:0,byKey:{},byRole:{},keys:[],missing:[]};
 if(Q.get('fauna')==='0'||typeof FAUNALANDS==='undefined'||typeof KratorFauna==='undefined'){out.off=true;return out;}

 const ALL_KEYS=['fin-mouse','fin-owl','hearth-stalker','sinter-strider','frost-trunker','cinder-crawler','cavern-leaper'];
 FAUNALANDS.land(out.land,{
  biome:'godshearth',
  scale:[0.94,1.12],
  include:ALL_KEYS,
  role:{
   'frost-trunker':'grazer','cavern-leaper':'grazer','fin-mouse':'grazer',
   'hearth-stalker':'predator','cinder-crawler':'predator',
   'fin-owl':'flyer','sinter-strider':'water'
  },
  weight:{
   'frost-trunker':2.4,'fin-mouse':1.8,'cavern-leaper':1.3,
   'hearth-stalker':1.2,'cinder-crawler':1.5,
   'fin-owl':2.0,'sinter-strider':2.0
  },
  density:{grazer:0.85,predator:0.38,flyer:0.48,water:0.42},
  maxGroup:8,
  note:'God\'s Hearth endemic thermosynthetic hexapods and caldera herds'
 });

 const heatAt=(x,z)=>{
  const h1=typeof GH_HEAT==='function'?GH_HEAT(x,z):STATION_SITE.amb;
  const g=typeof GEYSER!=='undefined'&&GEYSER.at?GEYSER.at(x,z):null;
  const h2=g&&g.T!=null?g.T:STATION_SITE.amb;
  return Math.max(h1,h2);
 };
 const slopeAt=(x,z)=>typeof FIELD!=='undefined'&&FIELD.slope?FIELD.slope(x,z):0;
 const springAt=(x,z)=>{
  const g=typeof GEYSER!=='undefined'&&GEYSER.at?GEYSER.at(x,z):null;
  return g&&g.spring>0;
 };
 const dryAt=(x,z)=>!springAt(x,z)&&waterH(x,z)<=terrainH(x,z)-0.08;
 const inTerrace=(x,z)=>{
  if(typeof GH_TER==='undefined'||!GH_TER.basins)return null;
  for(let i=0;i<GH_TER.basins.length;i++){
   const b=GH_TER.basins[i],c=GH_TER.toXZ(b.cx,b.ca);
   if(Math.hypot(x-c[0],z-c[1])<7.5)return b;
  }
  return null;
 };
 const shallowWarmAt=(x,z)=>{
  const tb=inTerrace(x,z);
  if(tb)return{ok:true,y:Math.max(terrainH(x,z),tb.y-0.28)};
  const wy=waterH(x,z),gy=terrainH(x,z),d=wy-gy;
  if(d>=0.04&&d<=0.82&&!springAt(x,z))return{ok:true,y:wy-Math.min(0.32,d*0.75)};
  const g=typeof GEYSER!=='undefined'&&GEYSER.at?GEYSER.at(x,z):null;
  const film=g&&g.film!=null?g.film:0;
  if(dryAt(x,z)&&film>0.22&&slopeAt(x,z)<0.26){
   const ht=heatAt(x,z);
   if(ht>=22&&ht<=56)return{ok:true,y:gy};
  }
  return{ok:false,y:gy};
 };

 const where=(role,x,z,key)=>{
  if(Math.abs(x)>1120||Math.abs(z)>1120)return false;
  const ht=heatAt(x,z),sl=slopeAt(x,z);
  if(key==='frost-trunker')return dryAt(x,z)&&sl<0.34&&ht<25.5;
  if(key==='cavern-leaper')return dryAt(x,z)&&ht<44&&(sl>0.18||terrainH(x,z)>9.5);
  if(key==='fin-mouse')return dryAt(x,z)&&ht>=25&&ht<=58.5&&sl<0.45;
  if(key==='hearth-stalker')return dryAt(x,z)&&ht>=19.5&&ht<=43.5&&sl<0.34;
  if(key==='cinder-crawler')return dryAt(x,z)&&ht>=51.5&&ht<=93&&sl<0.44;
  if(key==='fin-owl'){
   const g=typeof GEYSER!=='undefined'&&GEYSER.at?GEYSER.at(x,z):null;
   const sin=g&&g.sinter!=null?g.sinter:0;
   return ht>=20||sin>0.18;
  }
  if(key==='sinter-strider')return shallowWarmAt(x,z).ok;
  return false;
 };

 const heightFn=(role,x,z,key,gy,u)=>{
  if(key==='fin-owl')return Math.max(gy,waterH(x,z))+15+24*u;
  if(key==='sinter-strider')return shallowWarmAt(x,z).y;
  return gy;
 };

 const cat=FAUNALANDS.catalog(KratorFauna.list().map(e=>KratorFauna.entry(e.key)));
 const byCat={};cat.forEach(c=>{byCat[c.key]=c;});
 const worldSeed=8800+(STATION_SITE.seed==null?81:STATION_SITE.seed);
 const plan=FAUNALANDS.plan({
  world:worldSeed,land:out.land,catalog:cat,
  box:[-1080,-1080,1080,1080],cell:460,
  ground:terrainH,where,height:heightFn
 });

 // Helper to append curated deterministic ecological showcase groups directly into `plan` before registration & draw
 const pushGroup=(key,role,cx,cz,cy,members,mode)=>{
  const c=byCat[key];if(!c||!members.length)return null;
  const gIdx=plan.groups.length;
  const G={gid:'hero,'+SKEY+','+key+','+gIdx,key,role,at:[cx,cy,cz],r:18,n:0,scale:1,mode:mode||'idle',animals:[]};
  members.forEach((m,mi)=>{
   const sc=m.scale==null?1:m.scale;
   const sd=KRAND.hash(worldSeed,gIdx+17,mi+3,0x4748);
   const aRec={
    key,name:c.name,role,group:gIdx,
    at:[m.x,m.y,m.z],ry:m.ry==null?0:m.ry,scale:sc,
    size:[c.size[0]*sc,c.size[1]*sc,c.size[2]*sc],
    mode:m.mode||(mode||'idle'),
    phase:10*KRAND.unit(sd),
    seed:(sd>>>0)%99999+1,
    variant:(sd>>>0)%c.variants,
    orbit:m.orbit||null,
    climbTree:m.climbTree||false,
    nicheTemp:m.temp==null?heatAt(m.x,m.z):m.temp
   };
   plan.animals.push(aRec);
   G.animals.push(plan.animals.length-1);
  });
  G.n=G.animals.length;
  plan.groups.push(G);
  return G;
 };

 // Find best ecological anchor spots on this station so every station showcases all 7 caldera species in their exact thermal niche!
 const climaxTrees=(window._climax&&window._climax.trees)||[];
 const fieldTrees=(window._field&&window._field.trees)||[];
 const allTrees=climaxTrees.length?climaxTrees:fieldTrees;
 const tallTrees=allTrees.filter(t=>t.H>10&&t.heat>=26&&t.heat<=57);
 const pickTrees=(tallTrees.length?tallTrees:allTrees).slice(0,8);

 // 1. FIN-MOUSE colonies clinging nose-up (`climb` gait) to fluted veteran Hearth trunks beside golden tallow wax
 if(pickTrees.length){
  const fmMembers=[];
  const t0=pickTrees[0];
  for(let ti=0;ti<Math.min(4,pickTrees.length);ti++){
   const tr=pickTrees[ti],nOn=1+(ti%2);
   for(let k=0;k<nOn;k++){
    const u1=KRAND.unit(KRAND.hash(worldSeed+101,ti,k)),u2=KRAND.unit(KRAND.hash(worldSeed+102,ti,k));
    const ang=u1*TAU,rad=Math.max(0.32,(tr.r==null?0.65:tr.r)*0.44);
    const climbY=tr.y+1.4+Math.min(4.2,(tr.H==null?10:tr.H)*0.34)*u2;
    fmMembers.push({
     x:tr.x+Math.cos(ang)*rad,y:climbY,z:tr.z+Math.sin(ang)*rad,
     ry:ang+Math.PI,scale:0.92+0.22*u2,mode:'climb',climbTree:true,
     temp:clamp(tr.heat==null?heatAt(tr.x,tr.z):tr.heat,26,57)
    });
   }
  }
  pushGroup('fin-mouse','grazer',t0.x,t0.z,t0.y+2.2,fmMembers,'climb');
 }

 // 2. FIN-OWL thermal-plume kettles wheeling in 3D banked orbits over the Hearth grove & hot springs
 const plumeCenters=[];
 if(pickTrees.length)plumeCenters.push({x:pickTrees[0].x,z:pickTrees[0].z,baseY:pickTrees[0].y+18});
 if(typeof LAYOUT!=='undefined'&&LAYOUT.springs&&LAYOUT.springs.length){
  const sp=LAYOUT.springs.slice().sort((a,b)=>b.r-a.r)[0];
  plumeCenters.push({x:sp.x,z:sp.z,baseY:sp.level+20});
 }
 plumeCenters.forEach((pc,pi)=>{
  const owls=[];
  const nOwl=3;
  for(let k=0;k<nOwl;k++){
   const u=KRAND.unit(KRAND.hash(worldSeed+201,pi,k));
   const ang=k/nOwl*TAU+u*0.5,orbR=14+14*u,alt=pc.baseY+10*KRAND.unit(KRAND.hash(worldSeed+202,pi,k));
   const dir=k%2===0?1:-1,spd=0.17+0.07*u;
   owls.push({
    x:pc.x+Math.cos(ang)*orbR,y:alt,z:pc.z+Math.sin(ang)*orbR,
    ry:ang+(dir>0?Math.PI*0.5:-Math.PI*0.5),scale:0.95+0.25*u,mode:'fly',
    orbit:{cx:pc.x,cz:pc.z,y:alt,r:orbR,a0:ang,omega:spd*dir,bank:-0.34*dir},
    temp:36
   });
  }
  pushGroup('fin-owl','flyer',pc.x,pc.z,pc.baseY,owls,'fly');
 });

 // 3. HEARTH-STALKER ambushers on 20-42 degC coal-moss aprons + KHAZ `hunter` predator hazard records!
 const findSpot=(pred,nearX,nearZ,maxR,step)=>{
  for(let r=12;r<=maxR;r+=step){
   const nA=Math.max(12,Math.round(TAU*r/step));
   for(let k=0;k<nA;k++){
    const a=k/nA*TAU+0.37*(r/step),x=nearX+Math.cos(a)*r,z=nearZ+Math.sin(a)*r;
    if(Math.abs(x)<1060&&Math.abs(z)<1060&&pred(x,z))return[x,z];
   }
  }
  return null;
 };
 const groveRef=pickTrees.length?[pickTrees[0].x,pickTrees[0].z]:[STATION_SITE.field.x,STATION_SITE.field.z];
 const stalkerAnchors=[];
 const stSpot1=findSpot((x,z)=>dryAt(x,z)&&slopeAt(x,z)<0.28&&heatAt(x,z)>=21&&heatAt(x,z)<=40,groveRef[0],groveRef[1],520,14);
 if(stSpot1)stalkerAnchors.push(stSpot1);
 const stSpot2=findSpot((x,z)=>dryAt(x,z)&&slopeAt(x,z)<0.28&&heatAt(x,z)>=21&&heatAt(x,z)<=40&&(!stSpot1||Math.hypot(x-stSpot1[0],z-stSpot1[1])>95),groveRef[0]+80,groveRef[1]-70,640,16);
 if(stSpot2)stalkerAnchors.push(stSpot2);

 stalkerAnchors.forEach((sp,si)=>{
  const sy=terrainH(sp[0],sp[1]),yaw=KRAND.unit(KRAND.hash(worldSeed+301,si,1))*TAU;
  pushGroup('hearth-stalker','predator',sp[0],sp[1],sy,[
   {x:sp[0],y:sy,z:sp[1],ry:yaw,scale:1.05+0.12*si,mode:si===0?'rest':'idle'}
  ],'idle');
  // Register KHAZ `hunter` ambush territory on core/tags (and REG when static plants share the coal-moss apron)
  if(typeof KHAZ!=='undefined'&&KHAZ.PREDATOR){
   const hz=KHAZ.PREDATOR.lair(16,{fauna:['hearth-stalker'],count:1,danger:0.88,note:'warm coal-moss ambush apron held by a Hearth-stalker'});
   const T0=BIO.tagReg();
   if(T0)T0.add({'class':'feature',kind:'predator-lair',key:'hearth_stalker_lair_'+si,
    name:'A Hearth-stalker\'s coal-moss ambush apron (20-40 degC; gnawed frost-trunker bones in the stoker ring)',
    at:[sp[0],sy,sp[1]],r:16,h:6,
    tags:{hazard:hz,life:{species:'hearth-stalker',kit:'biomes/godshearth',role:'predator',den:true}}});
   out.hunters++;
  }
 });

 // 4. FROST-TRUNKER herd on the cool < 18 degC Kobresia frost-meadow just outside the warm grove
 const ftSpot=findSpot((x,z)=>dryAt(x,z)&&slopeAt(x,z)<0.24&&heatAt(x,z)<17.5&&ghMeadow(x,z)>0.15,groveRef[0],groveRef[1],680,18)
  ||findSpot((x,z)=>dryAt(x,z)&&slopeAt(x,z)<0.28&&heatAt(x,z)<20,0,0,760,20);
 if(ftSpot){
  const herd=[];
  const hYaw=KRAND.unit(KRAND.hash(worldSeed+401,1,1))*TAU;
  for(let k=0;k<7;k++){
   const u1=KRAND.unit(KRAND.hash(worldSeed+402,k,1)),u2=KRAND.unit(KRAND.hash(worldSeed+402,k,2));
   const a=k/7*TAU+u1*0.4,rr=k===0?0:4.5+9.5*u2;
   const hx=ftSpot[0]+Math.cos(a)*rr,hz=ftSpot[1]+Math.sin(a)*rr;
   if(!dryAt(hx,hz)||heatAt(hx,hz)>=25)continue;
   const isCalf=k>=5;
   herd.push({x:hx,y:terrainH(hx,hz),z:hz,ry:hYaw+(u1-0.5)*0.9,scale:isCalf?0.62:0.96+0.18*u2,mode:k%3===1?'walk':'graze'});
  }
  if(herd.length)pushGroup('frost-trunker','grazer',ftSpot[0],ftSpot[1],terrainH(ftSpot[0],ftSpot[1]),herd,'graze');
 }

 // 5. CINDER-CRAWLER cluster on 55-90 degC fumarole & sulfur-crust margins
 const ccRef=(typeof GH_FUM!=='undefined'&&GH_FUM.length)?[GH_FUM[0].x,GH_FUM[0].z]:groveRef;
 const ccSpot=findSpot((x,z)=>dryAt(x,z)&&slopeAt(x,z)<0.38&&heatAt(x,z)>=54&&heatAt(x,z)<=91,ccRef[0],ccRef[1],560,8);
 if(ccSpot){
  const crawlers=[];
  for(let k=0;k<4;k++){
   const a=k/4*TAU+0.3,rr=k===0?0:2.2+2.4*(k%2),cx2=ccSpot[0]+Math.cos(a)*rr,cz2=ccSpot[1]+Math.sin(a)*rr;
   const ht2=heatAt(cx2,cz2);
   if(dryAt(cx2,cz2)&&ht2>=51.5&&ht2<=93){
    crawlers.push({x:cx2,y:terrainH(cx2,cz2),z:cz2,ry:a+1.2,scale:0.92+0.18*(k%3)*0.5,mode:k%2===0?'walk':'graze'});
   }
  }
  if(crawlers.length)pushGroup('cinder-crawler','predator',ccSpot[0],ccSpot[1],terrainH(ccSpot[0],ccSpot[1]),crawlers,'walk');
 }

 // 6. SINTER-STRIDER wading flock in Mammoth travertine terraces, mixing gours, or warm spring run-off aprons
 const ssMembers=[];
 if(typeof GH_TER!=='undefined'&&GH_TER.basins&&GH_TER.basins.length){
  for(let bi=2;bi<Math.min(9,GH_TER.basins.length);bi++){
   const b=GH_TER.basins[bi],c=GH_TER.toXZ(b.cx,b.ca);
   const u=KRAND.unit(KRAND.hash(worldSeed+601,bi,1));
   const sx=c[0]+(u-0.5)*3.2,sz=c[1]+(KRAND.unit(KRAND.hash(worldSeed+602,bi,2))-0.5)*3.2;
   ssMembers.push({x:sx,y:Math.max(terrainH(sx,sz),b.y-0.28),z:sz,ry:u*TAU,scale:0.92+0.18*u,mode:bi%2===0?'graze':'walk',temp:38});
  }
 }else{
  const wSpot=findSpot((x,z)=>shallowWarmAt(x,z).ok,STATION_SITE.field.x,STATION_SITE.field.z,650,10);
  if(wSpot){
   for(let k=0;k<5;k++){
    const a=k/5*TAU,rr=k===0?0:2.8+2.2*(k%2),wx=wSpot[0]+Math.cos(a)*rr,wz=wSpot[1]+Math.sin(a)*rr;
    const sw=shallowWarmAt(wx,wz);
    if(sw.ok)ssMembers.push({x:wx,y:sw.y,z:wz,ry:a+0.8,scale:0.94+0.14*(k%2),mode:k%2===0?'graze':'walk',temp:36});
   }
  }
 }
 if(ssMembers.length)pushGroup('sinter-strider','water',ssMembers[0].x,ssMembers[0].z,ssMembers[0].y,ssMembers,'graze');

 // 7. CAVERN-LEAPER rock colony on obsidian-pancake coulees, ring-fault tibasalt talus, or spillway gorge benches
 const clSpot=findSpot((x,z)=>dryAt(x,z)&&heatAt(x,z)<40&&(slopeAt(x,z)>0.20||terrainH(x,z)>11),0,0,980,22);
 if(clSpot){
  const leapers=[];
  for(let k=0;k<4;k++){
   const a=k/4*TAU+0.4,rr=k===0?0:3.5+2.5*k,lx=clSpot[0]+Math.cos(a)*rr,lz=clSpot[1]+Math.sin(a)*rr;
   if(dryAt(lx,lz)&&heatAt(lx,lz)<44)leapers.push({x:lx,y:terrainH(lx,lz),z:lz,ry:a+Math.PI*0.6,scale:0.90+0.16*(k%3)*0.5,mode:k===0?'idle':'graze'});
  }
  if(leapers.length)pushGroup('cavern-leaper','grazer',clSpot[0],clSpot[1],terrainH(clSpot[0],clSpot[1]),leapers,'idle');
 }

 // Register all groups & individual hexapods in core/tags BEFORE drawing
 const T=BIO.tagReg();
 if(T)FAUNALANDS.register(T,plan,{frag:'biomes/godshearth/src/89z-host-fauna.js'});

 out.groups=plan.groups.length;
 out.animals=plan.animals.length;
 out.missing=plan.missing;
 plan.animals.forEach(a=>{
  out.byRole[a.role]=(out.byRole[a.role]==null?0:out.byRole[a.role])+1;
  out.byKey[a.key]=(out.byKey[a.key]==null?0:out.byKey[a.key])+1;
  if(a.nicheTemp==null)a.nicheTemp=heatAt(a.at[0],a.at[2]);
 });
 out.keys=Object.keys(out.byKey).sort();

 const D=FAUNALANDS.draw(KratorFauna,scene,plan,{err:reportErr});
 out.drawn=D.list.length;
 const NICHE_LABEL={
  'fin-mouse':' (endemic Hearth stalk-climber & tallow-forager, 25-58 °C)',
  'fin-owl':' (endemic six-limbed thermal-plume glider)',
  'hearth-stalker':' (endemic coal-moss ambush predator, 20-42 °C)',
  'sinter-strider':' (endemic geyserite-legged rimstone & hot-shoal wader)',
  'frost-trunker':' (caldera Kobresia frost-meadow hexapod grazer)',
  'cinder-crawler':' (fumarole & sulfur-margin armored hexapod, 55-90 °C)',
  'cavern-leaper':' (obsidian-coulee & ring-fault fissure hexapod)'
 };
 D.list.forEach(it=>{
  it.g.userData.inspectLabel=it.a.name+(NICHE_LABEL[it.a.key]||'');
  if(it.a.climbTree)it.g.rotation.order='YXZ';
 });

 const R2=220*220;
 const cam0=camera.position;
 for(let i=0;i<D.list.length;i++){const g=D.list[i].g,dx=g.position.x-cam0.x,dz=g.position.z-cam0.z;g.visible=dx*dx+dz*dz<R2;}
 tick((dt,t)=>{
  const c=camera.position;
  for(let i=0;i<D.list.length;i++){
   const it=D.list[i],a=it.a,g=it.g;
   if(a.orbit){
    const o=a.orbit,ang=o.a0+t*o.omega;
    const ox=o.cx+Math.cos(ang)*o.r,oz=o.cz+Math.sin(ang)*o.r;
    const oy=o.y+1.6*Math.sin(t*0.65+a.phase);
    g.position.set(ox,oy,oz);
    g.rotation.order='YXZ';
    g.rotation.y=ang+(o.omega>0?Math.PI*0.5:-Math.PI*0.5)+Math.PI*0.5;
    g.rotation.z=o.bank;
    g.rotation.x=0.06*Math.cos(t*0.65+a.phase);
   }
   const dx=g.position.x-c.x,dz=g.position.z-c.z;
   g.visible=dx*dx+dz*dz<R2;
  }
  D.tick(t);
 });

 out.plan=plan;
 out.bySpeciesPos={};
 plan.animals.forEach(a=>{if(!out.bySpeciesPos[a.key])out.bySpeciesPos[a.key]=a.at.slice();});
 return out;
})();
window._fauna={
 land:GH_FAUNA.land,station:GH_FAUNA.station,groups:GH_FAUNA.groups,animals:GH_FAUNA.animals,
 drawn:GH_FAUNA.drawn,hunters:GH_FAUNA.hunters,byRole:GH_FAUNA.byRole,byKey:GH_FAUNA.byKey,
 keys:GH_FAUNA.keys,missing:GH_FAUNA.missing,bySpeciesPos:GH_FAUNA.bySpeciesPos
};
// Hook late-added fauna materials into ATMOS height fog so lit meshes never draw unhooked in caldera mist
if(typeof ATMOS!=='undefined'&&ATMOS.heightFogScene&&ATMOS.U&&ATMOS.U.fogH){
 window._fauna.hfogLate=ATMOS.heightFogScene(scene);
}
// Attach thermal-niche & endemic-roster verification helper onto GHC for every station's take.checks & take.negatives
if(typeof GHC!=='undefined'){
 GHC.fauna=f=>{
  const F=f||(GH_FAUNA&&GH_FAUNA.plan?{animals:GH_FAUNA.plan.animals,byKey:GH_FAUNA.byKey,hunters:GH_FAUNA.hunters,missing:GH_FAUNA.missing}:null);
  if(!F||!F.animals||!F.animals.length)return{ok:false,detail:'no caldera fauna placed'};
  const need=['fin-mouse','fin-owl','hearth-stalker','sinter-strider','frost-trunker','cinder-crawler','cavern-leaper'];
  const miss=need.filter(k=>!(F.byKey&&F.byKey[k]>0));
  if(miss.length)return{ok:false,detail:'missing species: '+miss.join(', ')};
  if(F.missing&&F.missing.length)return{ok:false,detail:'unresolved catalog keys: '+F.missing.join(', ')};
  const badStalker=F.animals.filter(a=>a.key==='hearth-stalker'&&(a.nicheTemp<18||a.nicheTemp>46));
  const badMouse=F.animals.filter(a=>a.key==='fin-mouse'&&(a.nicheTemp<24||a.nicheTemp>60));
  const badTrunker=F.animals.filter(a=>a.key==='frost-trunker'&&a.nicheTemp>27);
  const badCrawler=F.animals.filter(a=>a.key==='cinder-crawler'&&(a.nicheTemp<50||a.nicheTemp>95));
  if(badStalker.length)return{ok:false,detail:badStalker.length+' hearth-stalker(s) off 18-46 degC coal-moss'};
  if(badMouse.length)return{ok:false,detail:badMouse.length+' fin-mouse off 24-60 degC Hearth zone'};
  if(badTrunker.length)return{ok:false,detail:badTrunker.length+' frost-trunker(s) on scalding >27 degC ground'};
  if(badCrawler.length)return{ok:false,detail:badCrawler.length+' cinder-crawler(s) off 50-95 degC hot margin'};
  if(!(F.hunters>0))return{ok:false,detail:'no KHAZ hunter ambush territory registered for hearth-stalker'};
  return{ok:true,detail:F.animals.length+' caldera hexapods across 7 species ('+need.map(k=>k+':'+F.byKey[k]).join(' ')+'), '+F.hunters+' KHAZ hunter territories'};
 };
}
